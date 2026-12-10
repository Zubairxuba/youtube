-- SHM: motion for Keep Shoveling (set SH). CLIENT ONLY. A pure function of story time (stills and retakes match). Copy of SWM.
-- Story data: projects/keep-shoveling/Part.lua. Rigs and the clock come from B3A (placement replaced by the street frame); faces from B3D.
-- Actors: key lists {t, x, z, h, yaw, pose, mood, walk}. Drift: story.drift(t) -> {x, z, s, sy, open, blink, yaw, vis}.
-- Giant: story.giant(t) -> {x, z, yaw, arm, lean, legL, legR, brow, yawn, tilt, vis}. Props: name -> function(t) -> CFrame|nil [, size scale].
-- Flights: story.flights = {{t0, dur, from, to, h, size, n}} snow chunks on parabolas (from/to world points).
local RS = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local A3 = require(RS:WaitForChild("B3A"))
local SH = require(RS:WaitForChild("SH"))
local D = require(RS:WaitForChild("B3D"))
local T = require(RS:WaitForChild("Timeline"))
local V3, CF, rad, sin, cos, abs = Vector3.new, CFrame.new, math.rad, math.sin, math.cos, math.abs
local function ang(x, y, z) return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0)) end
local GONE = CF(0, -4000, 0)
local O = SH.O
local B = {t = 0}
local story, root
local put = A3.put

-- street placement for the B3A rigs (feet at O + (x, h, z), facing +z at yaw 0)
A3.place = function(f, step)
	local walk = f("walk") or 0
	local feet = O + V3(f("x") or 0, (f("h") or 0) + abs(step) * 0.14 * walk, f("z") or 0)
	return CFrame.lookAt(feet, feet + V3(0, 0, 1)) * ang(0, f("yaw") or 0)
end

---------------------------------------------------------------- faces
local faces = {}
local function addFaces(name, head, moods)
	local f = {head = head, plates = {}}
	for mood in pairs(moods) do f.plates[mood] = D.face(head, mood) end
	faces[name] = f
end
local function showFace(name, headCF, mood)
	local f = faces[name]
	local seen = headCF.LookVector:Dot((workspace.CurrentCamera.CFrame.Position - headCF.Position).Unit)
	f.seen = seen > (f.seen and 0.2 or 0.3)
	for m, rec in pairs(f.plates) do
		if m == mood and f.seen then put(rec.plate, headCF * rec.offset)
		else put(rec.plate, headCF * CF(0, 0, 0.02) * rec.offset.Rotation) end
	end
end

---------------------------------------------------------------- props (generic) and the bunny
local props = {}     -- name = {fn, parts = {{p, off, size}}, prim}
local drift = {}     -- parts {p, off (local to DriftRoot), size, kind}
local giant = {}     -- parts {p, off (local to GiantRoot), size, kind}
local pool = {}
local heroes = {}
local chains = {}   -- folder "Chain_<name>": parts with attribute i, placed one by one by story.chains[name](t, i, baseCF) -> CFrame|nil

local function setupProps()
	for _, m in ipairs(root.Props:GetChildren()) do
		local list = m:GetChildren()
		local prim
		for _, d in ipairs(list) do if d:IsA("BasePart") then prim = d break end end
		local rec = {parts = {}, prim = prim, fn = story.props[m.Name]}
		local base = prim.CFrame
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("BasePart") then rec.parts[#rec.parts + 1] = {p = d, off = base:ToObjectSpace(d.CFrame), size = d.Size}; d.CanQuery = false end
		end
		props[m.Name] = rec
	end
	for _, spec in ipairs({{"Drift", "DriftRoot", drift}, {"Giant", "GiantRoot", giant}}) do
		local m = root[spec[1]]
		local rootCF = m[spec[2]].CFrame
		for _, d in ipairs(m:GetChildren()) do
			if d:IsA("BasePart") and d.Name ~= spec[2] then
				spec[3][#spec[3] + 1] = {p = d, off = rootCF:ToObjectSpace(d.CFrame), size = d.Size, kind = d:GetAttribute("k") or d.Name}
				d.CanQuery = false
			end
		end
		m[spec[2]].CFrame = GONE
	end
	for _, f in ipairs(root:GetChildren()) do
		if f.Name:sub(1, 6) == "Chain_" then
			local list = {}
			for _, p in ipairs(f:GetChildren()) do list[p:GetAttribute("i")] = {p = p, base = p.CFrame}; p.CanQuery = false end
			chains[f.Name:sub(7)] = list
		end
	end
	local fx = Instance.new("Folder"); fx.Name = "Fx"; fx.Parent = root
	for i = 1, 160 do
		local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false
		p.Size = V3(1, 1, 1); p.Name = "Fx"; p.CFrame = GONE
		local m = Instance.new("SpecialMesh"); m.MeshType = Enum.MeshType.Sphere; m.Parent = p
		p.Parent = fx; pool[i] = p
	end
end

local function propStep(t)
	for name, rec in pairs(props) do
		local cf, scale
		if rec.fn then cf, scale = rec.fn(t) end
		if not cf then
			for _, e in ipairs(rec.parts) do put(e.p, GONE) end
		else
			for _, e in ipairs(rec.parts) do
				if scale then e.p.Size = e.size * scale end
				put(e.p, cf * e.off)
			end
		end
	end
end

local function chainStep(t)
	for name, list in pairs(chains) do
		local fn = story.chains and story.chains[name]
		for i, e in ipairs(list) do put(e.p, fn and fn(t, i, e.base) or GONE) end
	end
end

local function driftStep(t)
	local d = story.drift(t)
	if not d or (d.vis or 1) < 0.5 then for _, e in ipairs(drift) do put(e.p, GONE) end return end
	local S = d.s * (1 + 0.015 * sin(t * 3))
	local k = V3(S, S * (d.sy or 1), S)
	local base = CF(O + V3(d.x, 0, d.z)) * ang(0, d.yaw or 0)
	B.driftPos = O + V3(d.x, 1.05 * k.Y, d.z)
	for _, e in ipairs(drift) do
		local size = e.size
		if e.kind == "Mouth" then size = size * V3(1, 1 + 4 * (d.open or 0), 1)
		elseif e.kind == "Eye" then size = size * V3(1, math.max(0.08, 1 - (d.blink or 0)), 1) end
		e.p.Size = size * k
		put(e.p, base * CF(e.off.Position * k) * e.off.Rotation)
	end
end

-- the giant's joints (local giant space, front +Z): hips, shoulders, neck
local HIP, SHOULDER, NECK = V3(0, 14, 0), V3(0, 25, 0), V3(0, 27.6, 0)
local function about(pv, rot) return CF(pv) * rot * CF(-pv) end
local function giantStep(t)
	local g = story.giant(t)
	if not g or (g.vis or 1) < 0.5 then for _, e in ipairs(giant) do put(e.p, GONE) end return end
	local base = CF(O + V3(g.x, (g.y or SH.TOP), g.z)) * ang(0, g.yaw or 0)
	B.giantHead = (base * CF(0, 31, 0)).Position
	local upper = about(HIP, ang(g.lean or 0))
	local arms = upper * about(SHOULDER, ang(-(g.arm or 0)))
	local head = upper * about(NECK, ang(-(g.tilt or 0)))
	for _, e in ipairs(giant) do
		local kind, off, size = e.kind, e.off, e.size
		local m
		if kind == "LegL" then m = about(V3(-2.4, 14, 0), ang(g.legL or 0))
		elseif kind == "LegR" then m = about(V3(2.4, 14, 0), ang(g.legR or 0))
		elseif kind == "ArmL" or kind == "ArmR" or kind == "Shovel" then m = arms
		elseif kind == "Head" or kind == "Hat" or kind == "Nose" or kind == "Eye" then m = head
		elseif kind == "BrowL" then m = head * about(off.Position, ang(0, 0, -(g.brow or 0)))
		elseif kind == "BrowR" then m = head * about(off.Position, ang(0, 0, g.brow or 0))
		elseif kind == "Mouth" then m = head; size = size * V3(1 - 0.3 * (g.yawn or 0), 1 + 5 * (g.yawn or 0), 1)
		else m = upper end
		e.p.Size = size
		put(e.p, base * m * off)
	end
end

local function fxStep(t)
	local n = 0
	for _, b in ipairs(story.bursts) do
		local u = t - b[1]
		if u >= 0 and u < b.dur then
			for i = 1, b.n do
				n += 1
				if n > #pool then break end
				local a = i * 2.399 + b[1]
				local sp = b.spd * (0.45 + ((i * 37) % 10) / 14)
				local lift = (b.up or 4) * (0.5 + ((i * 53) % 10) / 12)
				local p = b.at + V3(cos(a) * sp * u, lift * u - 5.5 * u * u * (b.g or 1), sin(a) * sp * u * (b.zs or 1))
				pool[n].Size = V3(1, 1, 1) * b.size * (1 - 0.5 * u / b.dur) * (0.6 + ((i * 29) % 10) / 16)
				pool[n].Color = b.color; pool[n].Transparency = b.tr or 0
				put(pool[n], CF(p)) -- b.at is a world point (SWM added O twice: its bursts were never seen)
			end
		end
	end
	for _, f in ipairs(story.flights or {}) do
		local u0 = (t - f[1]) / f[2]
		for i = 1, f.n or 1 do
			local u = u0 - (i - 1) * 0.06
			if u >= 0 and u < 1 then
				n += 1
				if n > #pool then break end
				local j = V3(((i * 37) % 7 - 3) * 0.6, 0, ((i * 53) % 7 - 3) * 0.6) * (f.spread or 1)
				local p = f.from:Lerp(f.to + j, u) + V3(0, 4 * (f.h or 10) * u * (1 - u), 0)
				pool[n].Size = V3(1, 0.8, 1) * (f.size or 1.5) * (0.7 + ((i * 29) % 10) / 20)
				pool[n].Color = Color3.fromRGB(240, 243, 250); pool[n].Transparency = 0
				put(pool[n], CF(p))
			end
		end
	end
	for i = n + 1, #pool do put(pool[i], GONE) end
end

local function lightStep(t)
	local function f(n) return A3.val(story.light, t, n) end
	Lighting.Brightness = f("br"); Lighting.ExposureCompensation = f("ex")
	local amb = Color3.fromRGB(f("ar"), f("ag"), f("ab")); Lighting.Ambient = amb; Lighting.OutdoorAmbient = amb
	local cc = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
	if cc then cc.TintColor = Color3.fromRGB(f("tr"), f("tg"), f("tb")); cc.Saturation = f("sat"); cc.Contrast = f("con"); cc.Brightness = f("cb") end
	local at = Lighting:FindFirstChildOfClass("Atmosphere")
	local cl = workspace.Terrain:FindFirstChildOfClass("Clouds")
	if cl and story.light[1].cl then cl.Cover = f("cl"); cl.Density = 0.75; cl.Color = Color3.fromRGB(196, 200, 208) end
	Lighting.ClockTime = story.light[1].ck and f("ck") or 13                   -- optional per-key clock (Keep Whistling: night / morning)
	if at then at.Density = f("ad"); at.Color = Color3.fromRGB(f("dr"), f("dg"), f("db")); at.Haze = f("hz"); at.Offset = 0; at.Decay = Color3.fromRGB(120, 110, 100) end
end

local function heroStep(h, t)
	A3.drive(h.rig, h.keys, t, h.phase)
	local r = h.rig
	local a2, b2, u2 = A3.span(h.keys, t + 0.1)
	showFace(h.name, r.world[r.head] * r.classic, (u2 < 1 and a2.mood) or b2.mood)
end
function B.head(name)
	local r = A3.rigs[name]
	return r and r.world and r.world[r.head].Position or r.head.Position
end
function B.handCF(name, side)
	local r = A3.rigs[name]; if not r then return CF() end
	local h = r.m[(side or "Right") .. "Hand"]
	return r.world and r.world[h] or h.CFrame
end
function B.root(name)
	local r = A3.rigs[name]
	return r and r.world and r.world[r.m.HumanoidRootPart] or CF()
end
B.O = O

-- contact check (v6, user 2026-12-10 "characters and assets should not overlap"): during a run, every 0.1 s of story time,
-- every shown prop part and every on-stage body part is tested against the other bodies; story.contactOK(a, b, t) whitelists grips.
local OP = OverlapParams.new(); OP.FilterType = Enum.RaycastFilterType.Include
local SP = OverlapParams.new(); SP.FilterType = Enum.RaycastFilterType.Include
local setList
local contactLast, contactN = -1, 0
local function contactStep(t)
	if t - contactLast < 0.1 and t >= contactLast then return end
	contactLast = t
	local onStage = {}
	for n, h in pairs(heroes) do
		local m = root.Heroes[n]
		if m.HumanoidRootPart.Position.Y > O.Y - 10 then onStage[n] = m end
	end
	local function test(part, label, models)
		if part.Transparency >= 0.99 or (part.Position - O).Magnitude > 600 then return end
		local list = {}
		for _, m in pairs(models) do list[#list + 1] = m end
		if #list == 0 then return end
		OP.FilterDescendantsInstances = list
		for _, hit in ipairs(workspace:GetPartsInPart(part, OP)) do
			if hit.Transparency < 0.99 and hit.Name ~= "HumanoidRootPart" then
				local m = hit; while m.Parent ~= root.Heroes do m = m.Parent end
				local who = m.Name .. "." .. hit.Name
				if not (story.contactOK and story.contactOK(label, who, t)) and contactN < 300 then
					contactN += 1; print(string.format("[CONTACT] t=%.2f %s / %s", t, label, who))
				end
			end
		end
	end
	for name, rec in pairs(props) do
		for _, e in ipairs(rec.parts) do test(e.p, name .. "." .. e.p.Name, onStage) end
	end
	-- props listed in story.setCheck against the set itself (houses, church, lamps, fences, trees); ground is not a hit
	if story.setCheck then
		if not setList then
			setList = {}
			for _, c in ipairs(root:GetChildren()) do
				if c.Name ~= "Heroes" and c.Name ~= "Props" and c.Name:sub(1, 6) ~= "Chain_" then   -- moving chains are not set
					for _, d in ipairs(c:IsA("BasePart") and {c} or c:GetDescendants()) do
						if d:IsA("BasePart") and d.Transparency < 0.99 then d.CanQuery = true; setList[#setList + 1] = d end   -- client copy only: lets the QA query see it
					end
				end
			end
			SP.FilterDescendantsInstances = setList
		end
		for _, name in ipairs(story.setCheck) do
			local rec = props[name]
			for _, e in ipairs(rec and rec.parts or {}) do
				if e.p.Transparency < 0.99 and (e.p.Position - O).Magnitude < 600 then
					for _, hit in ipairs(workspace:GetPartsInPart(e.p, SP)) do
						local top = hit.Position.Y + hit.Size.Y / 2
						if top > O.Y + 0.5 and hit.Size.X < 150 and hit.Size.Z < 150 and not (story.setOK and story.setOK(name, hit, t)) and contactN < 300 then
							contactN += 1; print(string.format("[SETHIT] t=%.2f %s / %s.%s", t, name, hit.Parent.Name, hit.Name))
						end
					end
				end
			end
		end
	end
	for name, list in pairs(chains) do
		for _, e in ipairs(list) do test(e.p, name .. ".seg", onStage) end
	end
	for _, name in ipairs(story.setCheckChains or {}) do                        -- chains against the set (lamps vs houses, fences, cars)
		for _, e in ipairs(chains[name] or {}) do
			if setList and e.p.Transparency < 0.99 and (e.p.Position - O).Magnitude < 600 then
				for _, hit in ipairs(workspace:GetPartsInPart(e.p, SP)) do
					local top = hit.Position.Y + hit.Size.Y / 2
					if top > O.Y + 0.5 and hit.Size.X < 150 and hit.Size.Z < 150 and not (story.setOK and story.setOK(name .. "." .. e.p.Name, hit, t)) and contactN < 300 then
						contactN += 1; print(string.format("[SETHIT] t=%.2f %s.%s / %s.%s", t, name, e.p.Name, hit.Parent.Name, hit.Name))
					end
				end
			end
		end
	end
	local done = {}
	for n, m in pairs(onStage) do
		done[n] = true
		local others = {}
		for n2, m2 in pairs(onStage) do if not done[n2] then others[n2] = m2 end end
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then test(d, n .. "." .. d.Name, others) end
		end
	end
end

local function step()
	local raw = A3.now()
	workspace:SetAttribute("ClockT", raw)
	local t = math.max(0, raw)
	B.t = t; A3.t = t
	local cam = workspace.CurrentCamera
	local warm = story.warm and (not workspace:GetAttribute("Go") or raw < (workspace:GetAttribute("From") or 0))
	if warm then
		local pos, look, fov = story.warm()
		cam.CFrame = CFrame.lookAt(pos, look); cam.FieldOfView = fov
	end
	lightStep(t)
	A3.begin()
	for _, h in pairs(heroes) do heroStep(h, t) end
	propStep(t); chainStep(t); driftStep(t); giantStep(t); fxStep(t)
	if warm then
		local i = 0
		for _, f in pairs(faces) do
			for _, rec in pairs(f.plates) do
				put(rec.plate, cam.CFrame * CF(-6 + (i % 9) * 1.5, 2.2 - math.floor(i / 9) * 2, -7) * ang(0, 180))
				i += 1
			end
		end
	end
	A3.flush()
	if not warm and workspace:GetAttribute("Go") then contactStep(t) end
	local a = 0.015
	for _, k in ipairs(story.shakes) do
		if t >= k[1] and t < k[1] + k[3] then a += k[2] * (1 - (t - k[1]) / k[3]) end
	end
	B.shake = V3(math.noise(t * 11, 1.5), math.noise(t * 11, 7.5), math.noise(t * 11, 3.5)) * a
end

function B.start(s)
	story = s
	root = workspace:WaitForChild("Set"):WaitForChild("SH", 30)
	assert(root, "SHM: workspace.Set.SH is missing (build it in Edit)")
	task.wait(1)
	pcall(function() require(RS.BoldFace).preload() end)
	A3.setStory(s)
	task.spawn(function() -- the Director hangs a counter pill on every actor's wrist; this video has none
		while true do
			for _, d in ipairs(workspace:GetDescendants()) do if d.Name == "NC_Tag" then d:Destroy() end end
			task.wait(0.5)
		end
	end)
	for _, keys in pairs(s.actors) do A3.prepare(keys); A3.snap(keys, T.beats) end
	A3.prepare(s.light)
	setupProps()
	-- self-check: nobody inside anybody else at any beat start or middle (people >= 2.5 studs apart, bunny by its size)
	do
		local bad = 0
		for _, bt in ipairs(T.beats) do
			for _, t in ipairs({bt.start + 0.05, (bt.start + bt.stop) / 2, bt.stop - 0.05}) do
				local names = {}
				for n in pairs(s.actors) do names[#names + 1] = n end
				for i = 1, #names do
					local ki = s.actors[names[i]]
					local xi, zi = A3.val(ki, t, "x"), A3.val(ki, t, "z")
					for j = i + 1, #names do
						local kj = s.actors[names[j]]
						local off = (A3.val(ki, t, "h") or 0) < -10 or (A3.val(kj, t, "h") or 0) < -10   -- parked under the snow (v6): not on stage
						local d = off and 99 or math.sqrt((xi - A3.val(kj, t, "x")) ^ 2 + (zi - A3.val(kj, t, "z")) ^ 2)
						if d < 2.5 then bad += 1; print(string.format("[OVERLAP] %d.%d t=%.2f %s/%s %.1f apart", bt.line, bt.k, t, names[i], names[j], d)) end
					end
					local d = s.drift(t)
					if d and (d.vis or 1) > 0.5 then
						local r = 1.3 * d.s + 0.6
						if math.abs(xi - d.x) < r and math.abs(zi - d.z) < 1.0 * d.s + 0.6 then
							bad += 1; print(string.format("[OVERLAP] %d.%d t=%.2f %s/drift", bt.line, bt.k, t, names[i]))
						end
					end
				end
			end
		end
		print("[SHM] overlap check: " .. bad .. " problems")
	end
	for name, keys in pairs(s.actors) do
		local m = root.Heroes:WaitForChild(name)
		local ch = m:FindFirstChild("ClassicHead")
		local old = ch and ch:FindFirstChild("BoldPlate"); if old then old:Destroy() end
		local rig = A3.add(m)
		for _, x in ipairs(rig.extras) do if x[1] == ch then rig.classic = x[3] end end
		assert(rig.classic, "SHM: no classic head on " .. name)
		local moods = {}
		for _, k in ipairs(keys) do if k.mood then moods[k.mood] = true end end
		addFaces(name, ch, moods)
		heroes[name] = {name = name, keys = keys, rig = rig, phase = #name * 0.9}
	end
	local cc = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
	if not cc then cc = Instance.new("ColorCorrectionEffect"); cc.Parent = Lighting end
	local at = Lighting:FindFirstChildOfClass("Atmosphere")
	if not at then at = Instance.new("Atmosphere"); at.Parent = Lighting end
	if s.light[1].cl and not workspace.Terrain:FindFirstChildOfClass("Clouds") then Instance.new("Clouds").Parent = workspace.Terrain end
	Lighting.ClockTime = 13; Lighting.GlobalShadows = true
	Lighting:SetAttribute("Fill", s.fill or 0.6)
	step()
	B.ready = true
	Run:BindToRenderStep("SHM", Enum.RenderPriority.Camera.Value, step)
	print("[SHM] ready")
end
return B
