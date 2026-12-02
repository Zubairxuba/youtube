-- Director (server): runs every shot's setup/run at its exact start time. Starts when workspace attribute Go (server time) is set.
-- Optional attribute From (seconds) starts the timeline part-way, for recording one part at a time.
local RS = game:GetService("ReplicatedStorage")
local K = require(RS.Kit)
local T = require(RS.Timeline)
-- hands-free start: the recorder writes roblox/go.txt ("go <from>") on the local bridge once it is filming
task.spawn(function()
	local HS = game:GetService("HttpService")
	while not workspace:GetAttribute("Go") do
		local ok, body = pcall(HS.GetAsync, HS, "http://127.0.0.1:8765/roblox/go.txt?" .. os.clock())
		if ok and body:match("^go") then
			workspace:SetAttribute("From", tonumber(body:match("^go%s+([%d%.]+)")) or 0)
			workspace:SetAttribute("Go", workspace:GetServerTimeNow() + 1.5)
		end
		task.wait(0.3)
	end
end)

-- camera QA log: DirectorCam sends one line per shot; it is written to projects/<Project>/qa/camlog.txt on the bridge
-- (Studio's output window truncates long logs). workspace attribute Project = the project folder name.
local slog   -- server QA lines (overlap, sliding) go into the same camera log
do
	local HS = game:GetService("HttpService")
	local CamLog = RS:FindFirstChild("CamLog") or Instance.new("RemoteEvent")
	CamLog.Name = "CamLog"; CamLog.Parent = RS
	local buf, dirty = {}, false
	CamLog.OnServerEvent:Connect(function(_, s) if type(s) == "string" then table.insert(buf, s); dirty = true end end)
	slog = function(s) print(s); table.insert(buf, s); dirty = true end
	task.spawn(function()
		while true do
			task.wait(1.5)
			local proj = workspace:GetAttribute("Project")
			if dirty and proj then
				dirty = false
				pcall(HS.PostAsync, HS, "http://127.0.0.1:8765/projects/" .. proj .. "/qa/camlog.txt", table.concat(buf, "\n") .. "\n", Enum.HttpContentType.TextPlain)
			end
		end
	end)
end

local SPEC = {}
for _, m in ipairs(RS.Parts:GetChildren()) do
	local ok, part = pcall(require, m)
	if ok then for line, spec in pairs(part) do SPEC[line] = spec end else warn("part failed: " .. m.Name .. " " .. tostring(part)) end
end

K.closeBy = {}   -- line -> actors framed close/extreme in it (Kit skips arm-raising acting for them)
for line, spec in pairs(SPEC) do
	for _, b in ipairs(type(line) == "number" and spec.beats or {}) do
		if (b.frame == "close" or b.frame == "extreme") and b.actor then K.closeBy[line] = K.closeBy[line] or {}; K.closeBy[line][b.actor] = true end
	end
end

local shown = {}   -- actors named in a beat = speaking or foreground: big head and bold face; the rest keep normal heads
for line, spec in pairs(SPEC) do
	for _, b in ipairs(type(line) == "number" and spec.beats or {}) do
		if b.actor then shown[b.actor] = true end
		for _, n in ipairs(b.actors or {}) do shown[n] = true end
	end
end
K.setHeads(shown)

if SPEC.SET_KEEP then K.declutter(SPEC.SET_KEEP) end   -- story-first set: only what this video needs

for _, m in ipairs(workspace.Cast:GetChildren()) do
	local root = m:FindFirstChild("HumanoidRootPart")
	if root then root.Anchored = true end   -- parked actors stay anchored; K.place makes them physical when a scene uses them
	K.anim(m.Name, "idle", 0)
end
if K.actor("Milo") then K.castShadow("Milo", false) end -- Milo never has a shadow (he is not in every cast)

-- FR (user 2026-11-27): no actor inside furniture or walls; no body moving while the legs stand still
local said = {}
local function overlapCheck()
	local op = OverlapParams.new(); op.FilterType = Enum.RaycastFilterType.Include; op.FilterDescendantsInstances = {workspace.Set}
	for _, m in ipairs(workspace.Cast:GetChildren()) do
		local r, hum = m:FindFirstChild("HumanoidRootPart"), m:FindFirstChildOfClass("Humanoid")
		if r and hum and not r.Anchored and not m:GetAttribute("Float") then   -- placed actors; seated ones are anchored (a seat is contact by design)
			local feet = r.Position.Y - r.Size.Y / 2 - hum.HipHeight
			for _, limb in ipairs(m:GetChildren()) do
				if limb:IsA("MeshPart") or limb.Name:find("Torso") then
					for _, h in ipairs(workspace:GetPartsInPart(limb, op)) do
						local c, s = h.CFrame, h.Size
						local top = h.Position.Y + (math.abs(c.RightVector.Y) * s.X + math.abs(c.UpVector.Y) * s.Y + math.abs(c.LookVector.Y) * s.Z) / 2
						local key = K.line .. m.Name .. h:GetFullName()
						if h.Transparency < 0.9 and top > feet + 0.4 and not said[key] then
							said[key] = true
							slog(string.format("[OVERLAP] line %d %s %s in %s", K.line, m.Name, limb.Name, h:GetFullName()))
						end
					end
				end
			end
		end
	end
end
do
	local last, acc, told = {}, {}, {}
	game:GetService("RunService").Heartbeat:Connect(function(dt)
		if not workspace:GetAttribute("Go") or dt <= 0 then return end
		for _, m in ipairs(workspace.Cast:GetChildren()) do
			local r = m:FindFirstChild("HumanoidRootPart")
			if r then
				local p, q = r.Position, last[m]; last[m] = p
				if q then
					local d = Vector3.new(p.X - q.X, 0, p.Z - q.Z).Magnitude
					local sliding = d < 2 and d / dt > 0.7 and not m:GetAttribute("Walking") and not m:GetAttribute("Float")   -- d >= 2: a re-place at a cut
					acc[m] = sliding and (acc[m] or 0) + dt or 0
					if acc[m] > 0.25 and told[m] ~= K.line then told[m] = K.line; slog(string.format("[SLIDE] line %d %s moves without walking", K.line, m.Name)) end
				end
			end
		end
	end)
end

workspace:GetAttributeChangedSignal("Go"):Connect(function()
	local go = workspace:GetAttribute("Go")
	local from = workspace:GetAttribute("From") or 0
	local now = function() return workspace:GetServerTimeNow() - go + from end -- story time
	local first = true
	for _, s in ipairs(T.shots) do
		local spec = SPEC[s.line]
		if spec and s.stop > from and s.start <= (workspace:GetAttribute("Until") or math.huge) then   -- Until: review stills run one line
			local S = {line = s.line, dur = s.stop - s.start, say0 = s.sayStart - s.start, say1 = s.sayEnd - s.start}
			function S.ev(id) return T.ev[id] - s.start end           -- event time, relative to this shot
			function S.beat(k)   -- start of this line's k-th beat (camera cut), relative to the shot; past the last beat = line end
				for _, b in ipairs(T.beats or {}) do if b.line == s.line and b.k == k then return b.start - s.start end end
				return s.stop - s.start
			end
			function S.now() return now() - s.start end
			function S.waitUntil(rel) local d = s.start + rel - now(); if d > 0 then task.wait(d) end end
			function S.at(rel, fn) task.delay(math.max(0, s.start + rel - now()), fn) end
			local function stage()
				K.line = s.line
				if spec.look then K.look(spec.look, spec.blend) end   -- spec.blend = seconds to melt from the previous mood (nil = instant)
				if spec.clock then K.setTime(spec.clock) end
				local c0 = os.clock()
				if spec.setup then local ok, e = pcall(spec.setup, K, S); if not ok then warn("setup " .. s.line .. ": " .. e) end end
				slog(string.format("[SETUP] %d %.3fs", s.line, os.clock() - c0))   -- setup cost (STAGELATE hunt, 2026-11-30)
				workspace:SetAttribute("Staged", s.line)   -- Q1 (2026-11-27): replicates after setup's changes; DirectorCam waits for it
				task.delay(0.6, overlapCheck)
				task.delay(math.max(0.8, s.stop - now() - 0.2), overlapCheck)
			end
			local function start()
				if spec.run then task.spawn(function() local ok, e = pcall(spec.run, K, S); if not ok then warn("run " .. s.line .. ": " .. e) end end) end
			end
			if first then   -- Q0: the first line is set during the black lead-in, so the video never opens on an unset scene
				first = false
				task.spawn(stage)
				task.delay(math.max(0, s.start - now()), start)
			else
				task.delay(math.max(0, s.start - now()), function() stage(); start() end)
			end
		end
	end
end)
