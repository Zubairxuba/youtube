-- DirectorCam v2 (client): one camera per ~1.2 s beat, computed as a pure function of the timeline clock
-- (server time since Go = the clock that draws the white sync flash), so every retake is identical and stays in
-- sync with the voice. Bound to the render step right after Roblox's camera so the default camera never wins a frame.
local RS = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local SG = game:GetService("StarterGui")
local Lighting = game:GetService("Lighting")
SG:SetCoreGuiEnabled(Enum.CoreGuiType.All, false)
for _ = 1, 20 do if pcall(SG.SetCore, SG, "TopbarEnabled", false) then break end task.wait(0.1) end
pcall(function() game:GetService("TextChatService").ChatWindowConfiguration.Enabled = false end)
game:GetService("UserInputService").MouseIconEnabled = false

local T = require(RS:WaitForChild("Timeline"))
local SPEC = {}
for _, m in ipairs(RS:WaitForChild("Parts"):GetChildren()) do
	local ok, part = pcall(require, m)
	if ok then for line, spec in pairs(part) do SPEC[line] = spec end end
end
if SPEC.CLIENT then task.spawn(SPEC.CLIENT) end   -- a part's own client effect (The Carousel: the spinning ride)
local cam = workspace.CurrentCamera
local KitC = require(RS:WaitForChild("Kit"))
KitC.clientFaces()
KitC.clientBelt()
KitC.clientPoses()   -- story poses + breathing (Kit POSE LIBRARY)
-- IMPROVEMENT 2026-11-23: preload every drawn face, so the first shot with a new face never shows the previous one (a frown on the pale kid's grin)
task.spawn(function()
	local list = {}
	for _, id in pairs(KitC.FACE_IMG) do local d = Instance.new("Decal"); d.Texture = "rbxassetid://" .. id; list[#list + 1] = d end
	-- 2026-11-30 (The Secret Santa): a clip played for the first time showed the rest pose for ~2 s on the client: preload every body clip
	for _, id in pairs(KitC.ANIM) do if type(id) == "number" then local a = Instance.new("Animation"); a.AnimationId = "rbxassetid://" .. id; list[#list + 1] = a end end
	pcall(function() game:GetService("ContentProvider"):PreloadAsync(list) end)
end)
-- backlog W (2026-11-26): keep every drawn face resident (a face used for the first time rendered blank): 2 px images in the far left corner, outside 9:16
do
	local g = Instance.new("ScreenGui"); g.Name = "FaceKeep"; g.IgnoreGuiInset = true; g.ResetOnSpawn = false
	local i = 0
	local keep = {}
	for _, id in pairs(KitC.FACE_IMG) do keep[#keep + 1] = id end
	local bf = RS:FindFirstChild("BoldFace")   -- mouth atlases too: frame 1 showed no mouth on a fresh Play
	for _, id in pairs(bf and require(bf).MOUTHS or {}) do keep[#keep + 1] = id end
	for _, id in ipairs(keep) do
		local im = Instance.new("ImageLabel"); im.Size = UDim2.fromOffset(2, 2); im.Position = UDim2.new(0, 0, 1, -3 - i * 3); im.BackgroundTransparency = 1
		im.ImageTransparency = 0.97; im.Image = "rbxassetid://" .. id; im.Parent = g; i += 1
	end
	g.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")
end
local Framer = require(RS:WaitForChild("Framer"))
local CamLog = RS:WaitForChild("CamLog", 10)
local function log(s) print(s); if CamLog then CamLog:FireServer(s) end end

-- soft fill light that rides with the camera (film-set bounce) so faces in backlit shots read
local fill = Instance.new("Part"); fill.Name = "CamFill"; fill.Anchored = true; fill.CanCollide = false; fill.CanQuery = false; fill.Transparency = 1; fill.Size = Vector3.new(0.2, 0.2, 0.2); fill.Parent = workspace
local fl = Instance.new("PointLight"); fl.Range = 12; fl.Brightness = 0.8; fl.Color = Color3.fromRGB(255, 214, 180); fl.Shadows = false; fl.Parent = fill
-- depth of field: only on over-the-shoulder shots (the near shoulder goes soft)
-- foreground layer: a soft-focus bar at the edge of the 9:16 strip, riding in front of the lens (GreenBroRants hedges/fences/lockers). CanQuery=false: occlusion rays never see it.
local fgp = Instance.new("Part"); fgp.Name = "CamFG"; fgp.Anchored = true; fgp.CanCollide = false; fgp.CanQuery = false; fgp.CanTouch = false; fgp.CastShadow = false
fgp.Material = Enum.Material.SmoothPlastic; fgp.Size = Vector3.new(0.22, 4, 0.2); fgp.Transparency = 1; fgp.Parent = workspace
local dof = Lighting:FindFirstChildOfClass("DepthOfFieldEffect") or Instance.new("DepthOfFieldEffect", Lighting)
dof.Enabled = false
-- sync flash: black before the story, ONE white flash from t=-0.5 to -0.4 (the recorder finds it to line up frames)
local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.DisplayOrder = 100; gui.ResetOnSpawn = false
local cover = Instance.new("Frame"); cover.Size = UDim2.fromScale(1, 1); cover.BorderSizePixel = 0; cover.BackgroundColor3 = Color3.new(0, 0, 0); cover.Parent = gui
gui.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")
-- polaroid border for "photo" beats (polaroid = true), sized to the 9:16 strip
local pol = Instance.new("Frame"); pol.AnchorPoint = Vector2.new(0.5, 0.5); pol.Position = UDim2.fromScale(0.5, 0.5); pol.Size = UDim2.fromScale(1, 1)
pol.BackgroundTransparency = 1; pol.Visible = false; pol.Parent = gui
local ar = Instance.new("UIAspectRatioConstraint"); ar.AspectRatio = 9 / 16; ar.Parent = pol
for _, r in ipairs({{0, 0, 1, 0.06}, {0, 0.80, 1, 0.20}, {0, 0, 0.07, 1}, {0.93, 0, 0.07, 1}}) do
	local e = Instance.new("Frame"); e.BorderSizePixel = 0; e.BackgroundColor3 = Color3.fromRGB(246, 244, 238)
	e.Position = UDim2.fromScale(r[1], r[2]); e.Size = UDim2.fromScale(r[3], r[4]); e.Parent = pol
end

------------------------------------------------------------------------------------------------ hand-made keyframes (legacy wide establishing; also the WORKFLOW 5.0.1 linear opener)
local function point(p)
	if typeof(p) == "Vector3" then return p end
	if type(p) == "function" then return p() end   -- B3: a key that follows a moving set
	local m = Framer.actorModel(p.actor)
	return (m and m:GetPivot().Position or Vector3.zero) + (p.off or Vector3.zero)
end
local function sample(keys, u)
	if #keys == 1 or u <= keys[1][1] then local k = keys[1]; return point(k[2]), point(k[3]), k[4] or 50 end
	for i = 1, #keys - 1 do
		local a, b = keys[i], keys[i + 1]
		if u <= b[1] then
			local f = (u - a[1]) / math.max(b[1] - a[1], 1e-3)
			local x = keys.ease and Framer.sine(f) or f   -- constant speed, already moving on frame 1 (WORKFLOW §5.1); keys.ease = settle on purpose
			return point(a[2]):Lerp(point(b[2]), x), point(a[3]):Lerp(point(b[3]), x), (a[4] or 50) + ((b[4] or 50) - (a[4] or 50)) * x
		end
	end
	local k = keys[#keys]; return point(k[2]), point(k[3]), k[4] or 50
end

------------------------------------------------------------------------------------------------ story beats -> automatic angle + move
local SCARY = {boom = true, stinger = true, drop = true}
local scares = {}
for _, e in ipairs(T.evs or {}) do if SCARY[e.sound] then table.insert(scares, e.t) end end
local function scareIn(a, b) for _, x in ipairs(scares) do if x >= a and x < b then return x end end end
-- KIT IDEAS A1 (docs/KIT_IDEAS.md, 2026-12-05): the reference kit crash-zooms on ~25% of shots, on every hit word. Ours only punched
-- on boom/stinger/drop (2 of 19 hits in A Name By Sunset). Every hit sound now gets the existing snap_zoom; beat TYPES are unchanged.
local HIT = {boom = true, stinger = true, drop = true, stinger_soft = true, bang = true, glass = true, dong = true, creak = true, knock1 = true, thud = true}
local hits = {}
for _, e in ipairs(T.evs or {}) do if HIT[e.sound] and e.t > 0.3 then table.insert(hits, e.t) end end
local function hitIn(a, b) for _, x in ipairs(hits) do if x >= a and x < b then return x end end end
local NLINES = #T.shots

local function beatType(b, spec, c)
	if c.beat or spec.beat then return c.beat or spec.beat end
	if b.line == 1 then return "hook" end
	if (c.frame == "insert") or c.at then return "clue" end
	if scareIn(b.start, b.stop + 0.35) then return "scare" end
	if b.line > NLINES - 4 then return "ending" end
	local s = T.shots[b.line]
	if s and s.text and s.text:find('"') then return "dialogue" end
	return "plan"
end

local BUDGET = {n = 0, tight = 0, persons = 0}   -- tight-shot budget: close-ups <= ~35% of all shots (camera v4)

local function choose(b, spec, c)
	local bt = beatType(b, spec, c)
	local c0 = c
	do   -- TIGHT-SHOT BUDGET (Picture Day was 41% close/extreme): hook/scare/twist/ending keep their close-ups, the rest drop to medium when over budget
		local sz0 = Framer.effectiveSize(c)
		BUDGET.n = BUDGET.n + 1
		if (sz0 == "close" or sz0 == "extreme") and not c.actors then
			if not (bt == "scare" or bt == "twist" or bt == "hook" or bt == "ending") and BUDGET.tight + 1 > 0.35 * BUDGET.n then c = table.clone(c); c.frame = "medium"
			else BUDGET.tight = BUDGET.tight + 1 end
		end
	end
	local d = Framer.describe(c)
	local ctx = {line = b.line, dur = b.stop - b.start, partner = d.partner}
	if c ~= c0 then ctx.c = c end
	-- CAM v4 (WORKFLOW §5): level, one side, and every shot moves (a push-in; one punch on the scare). move = "static" in a beat = hold still.
	local angle = type(c.angle) == "string" and c.angle or nil
	if type(c.angle) == "number" then ctx.yaw = c.angle; ctx.yawExact = true end   -- explicit yaw: kept exactly (presets only set height/roll)
	if not angle then
		if c.height == "low" then angle = "low"
		elseif c.height == "high" or c.height == "top" then angle = "high"
		elseif type(c.height) == "number" then ctx.dy = c.height end
	end
	ctx.angle = angle or "eye_level"
	ctx.side = (ctx.yaw and ctx.yaw < 0) and -1 or 1
	local move, s = c.move, c.move_strength
	if not move and type(c.push) == "number" and c.push > 0 then move, s = "push_in", c.push end
	if move == "static" then move = "hold" end
	if not move then move = ((bt == "scare" and scareIn(b.start + 0.15, b.stop)) or (c.frame ~= "insert" and hitIn(b.start + 0.15, b.stop - 0.1))) and "snap_zoom" or "push_in"
		if move == "push_in" and not s and c.frame ~= "insert" then   -- user 2026-12-07: not only zoom in/out: every second plain shot arcs round its subject (alternating left/right)
			local n = (tonumber(b.line) or 0) * 3 + (tonumber(b.k) or 0)
			if n % 2 == 1 then move, s = "orbit", (n % 4 == 1) and 10 or -10 end
		end
	end   -- inserts aim at fixed marks: a prop that falls on the hit leaves them empty
	if (bt == "scare" or bt == "twist") and not c.actors and not c.react then   -- §5.4: scare and twist close-ups fill the frame
		local sz = Framer.effectiveSize(c)
		if sz == "close" or sz == "extreme" then c = table.clone(c); c.react = true; ctx.c = c end
	end
	if move == "snap_zoom" then ctx.snapAt = scareIn(b.start + 0.15, b.stop) or (c.frame ~= "insert" and hitIn(b.start + 0.15, b.stop - 0.1)) or (b.start + (b.stop - b.start) * 0.5) end
	if move == "push_in" and not s then s = math.clamp(0.07 * ctx.dur, 0.05, 0.10) end   -- about 7% closer a second, 5-10% a shot (camera_grammar.md §0)
	ctx.move, ctx.s = move, s
	-- KIT IDEAS A4: every planned shot gets the (small, deterministic) handheld sway unless a beat says handheld = false
	ctx.handheld = c.handheld ~= false
	return ctx, bt
end

------------------------------------------------------------------------------------------------ face rack
-- BLANK FACE FIX (user 2026-11-27: Mom's face was blank for about a second, then appeared): a drawn face used for the first time
-- is not on the graphics card yet, even after PreloadAsync. Every face (plus each actor's current one) rides the camera as small
-- 3D tiles in the LEFT margin of the landscape viewport, outside the 9:16 strip that becomes the video, so all stay resident.
local rack = Instance.new("Model"); rack.Name = "FaceRack"; rack.Parent = workspace
local tiles = {}
local function addTile(tex)
	if tiles[tex] then return end
	local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false
	p.Size = Vector3.new(0.2, 0.2, 0.05); p.Color = Color3.fromRGB(230, 200, 170); p.Parent = rack
	local d = Instance.new("Decal"); d.Face = Enum.NormalId.Front; d.Texture = tex; d.Parent = p
	tiles[tex] = p
end
for _, id in pairs(KitC.FACE_IMG) do addTile("rbxassetid://" .. id) end
local boldC = game:GetService("ReplicatedStorage"):FindFirstChild("BoldFace")   -- the mouth atlases too: a first use showed no mouth
for _, id in pairs(boldC and require(boldC).MOUTHS or {}) do addTile("rbxassetid://" .. id) end
local function placeRack(cf, fov)
	local vs = cam.ViewportSize
	local aspect = vs.X / math.max(vs.Y, 1)
	local d = 3
	local halfH = math.tan(math.rad(fov / 2)) * d
	local list = {}
	for _, m in ipairs(workspace.Cast:GetChildren()) do   -- faces set by a line (custom ids too) join the rack as soon as they appear
		local f = m:FindFirstChild("ClassicHead") and m.ClassicHead:FindFirstChild("face")
		if f and f.Texture ~= "" then addTile(f.Texture) end
	end
	for _, p in pairs(tiles) do list[#list + 1] = p end
	if aspect < 1.0 then for _, p in ipairs(list) do p.CFrame = CFrame.new(0, -500, 0) end return end
	local x0 = -halfH * (0.5625 + aspect) / 2            -- halfway between the strip edge and the viewport edge
	local size = halfH * 0.11
	for i, p in ipairs(list) do
		local col, row = (i - 1) % 4, math.floor((i - 1) / 4)
		p.Size = Vector3.new(size, size, 0.02)
		p.CFrame = cf * CFrame.new(x0 + (col - 1.5) * size * 1.15, halfH * 0.8 - row * size * 1.15, -d) * CFrame.Angles(0, math.pi, 0)
	end
end

------------------------------------------------------------------------------------------------ the render step
-- FACE ROOM (user 2026-11-27: "camera is too close to face"): in EVERY shot, auto or hand-placed, a head WITH its hat or hair in the 9:16
-- strip never fills more than this share of the frame height. Too close = pull the camera back; widen the lens only where a wall stops it.
local MAX_HEAD = 0.40   -- WORKFLOW §5.4
-- rem = how far a push-in still has to travel: the guard limits the END of the push, so the push stays visible (2026-11-27: it froze close-ups)
local function faceRoom(cf, fov, rem)
	local tanHalf, back, heads = math.tan(math.rad(fov / 2)), 0, {}
	for _, m in ipairs(workspace.Cast:GetChildren()) do
		local h = m:FindFirstChild("ClassicHead")
		if h then
			local rel = cf:PointToObjectSpace(h.Position)
			local d = -rel.Z
			if d > 0.5 and math.abs(rel.X) < d * tanHalf * 0.5625 and math.abs(rel.Y) < d * tanHalf then
				local need = Framer.headSpan(m, h) / (2 * MAX_HEAD)   -- half the frame height, in studs, at the head
				heads[#heads + 1] = {d = d, need = need}
				back = math.max(back, need / tanHalf - (d - (rem or 0)))
			end
		end
	end
	if back <= 0 then return cf, fov end
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = {workspace.Cast, workspace:FindFirstChild("FX")}
	local hit = workspace:Raycast(cf.Position, -cf.LookVector * (back + 0.5), rp)
	if hit then back = math.clamp((hit.Position - cf.Position).Magnitude - 0.5, 0, back) end
	for _, e in ipairs(heads) do fov = math.max(fov, math.deg(2 * math.atan(e.need / (e.d + back)))) end
	return cf + -cf.LookVector * back, math.min(fov, 75)
end
-- CHAR (user 2026-11-29): reaction close-up (`react = true` on a beat, scare and twist only): same angle as planned, the head with its hat
-- fills REACT_HEAD of the frame height, pushing from the first value to the second (§5.4: 50-65%).
local REACT_HEAD = {0.52, 0.60}
local function reactFrame(cf, fov, name, u)
	local m = name and Framer.actorModel(name)
	local h = m and m:FindFirstChild("ClassicHead")
	if not h then return cf, fov end
	local span = Framer.headSpan(m, h)
	local mid = h.Position + Vector3.new(0, span / 2 - h.Size.Y / 2, 0)
	local share = REACT_HEAD[1] + (REACT_HEAD[2] - REACT_HEAD[1]) * u
	local d = span / (2 * share * math.tan(math.rad(fov / 2)))
	local dir = (cf.Position - mid) * Vector3.new(1, 0.35, 1)   -- flattened: near eye level
	local aim = mid - Vector3.new(0, span * 0.12, 0)
	return CFrame.lookAt(aim + dir.Unit * d, aim), fov
end
-- screen y (0 = top edge) of the highest head top among the shot's actors, from the current camera; 9 = no actor
local function headTop(plan)
	local y = 9
	for _, n in ipairs(plan.c.actors or {plan.c.focus or plan.c.actor}) do
		local m = Framer.actorModel(n)
		if m then
			local hd = m:FindFirstChild("Head")
			y = math.min(y, cam:WorldToViewportPoint(Framer.info(m).head + Vector3.new(0, hd and hd.Size.Y / 2 or 0.6, 0)).Y / cam.ViewportSize.Y)
		end
	end
	return y
end
local cur = nil   -- {key, plan or pseudo (checked hand keys), c, bt, peak, prev, m}
local function timedPlan(key, c, ctx)   -- a slow search stalls the cut frame: the log says which and how long
	local t0 = os.clock()
	local p = Framer.plan(c, ctx)
	local ms = (os.clock() - t0) * 1000
	if ms > 5 then log(string.format("[PLANMS] %s %.1f", key, ms)) end
	return p
end
local vpLogged = false
local function finish(shot)
	if not shot then return end
	local p = shot.plan or shot.pseudo
	local clear = shot.inside and 0 or 1
	if not p then
		if shot.bt == "keys" then log(string.format("[CAMKEY] %s clear=%d", shot.key, clear)) end   -- hand keys naming no subject: nothing to measure
		return
	end
	if not shot.m then shot.m = Framer.measure(cam, p) end
	shot.htop = shot.htop or headTop(p)   -- very short shots: measure on their last frame
	local m = shot.m
	local who = shot.c.focus or shot.c.actor or (shot.c.actors and shot.c.actors[1]) or (shot.c.at and "at") or "-"
	log((shot.c.react and "[REACT] " or "") .. string.format("[CAMQA] %s %s %s angle=%s move=%s beat=%s fov=%.0f dist=%.1f frac=%.2f face=%.3f nx=%.2f ny=%.2f safe916=%d ok169=%d occ=%s seen=%s vpeak=%.1f capped=%d pushes=%d blocked=%s htop=%.2f yaw=%.0f head=%.3f clear=%d",
		shot.key, p.size, tostring(who), p.angle, p.move, shot.bt, p.vfov, p.dist or 0, m and m.frac or -1, m and m.face or -1,
		m and m.nx or -1, m and m.ny or -1, (m and m.safe916) and 1 or 0, (m and m.ok169) and 1 or 0,
		table.concat(p.occ or {"?", "?", "?"}, "/"), table.concat({(shot.occR or {})[1] or "?", (shot.occR or {})[2] or "?", (shot.occR or {})[3] or "?"}, "/"), shot.peak or 0, p.capped and 1 or 0, shot.pushes or 0, tostring(p.blocked), shot.htop, p.yaw or 0, m and m.head or -1, clear))
end

-- camera v4: hand keys that name a subject (actor / actors / focus) get the planned shots' checks before they are shown.
-- Returns the QA stand-in for the shot and, if a key fails, why. Walkers can only be checked where they are now.
local function checkKeys(c)
	local size = Framer.effectiveSize(c)
	local sub = Framer._subject(c, size)
	if not sub then return nil end
	local pseudo = {c = c, size = size, angle = "keys", move = "keys", sub0 = sub, vfov = c[1][4] or 50}
	if c.trust then return pseudo end   -- hand-verified on a still (the check runs before line 1's actors settle)
	local why
	for _, u in ipairs(sub.walking and {0} or {0, 0.5, 1}) do
		local pos, look, fov = sample(c, u)
		cam.CFrame = CFrame.lookAt(pos, look); cam.FieldOfView = fov
		local m = Framer.measure(cam, pseudo)
		if Framer.inside(pos) then why = "inside"
		elseif not m or not m.safe916 then why = "cut-off"
		elseif m.nx < 0.3 or m.nx > 0.7 then why = "off-centre"
		elseif Framer.seen(cam, pseudo) == "X" then why = "blocked" end
		if why then break end
	end
	return pseudo, why
end

-- crowd declutter: a walker (W#) inside the lens, or standing in the sight line to the beat's actor, is hidden on this client only (the take records it)
local hidden = {}
local function declutter(cf, look, who)
	local cast = workspace:FindFirstChild("Cast"); if not cast then return end
	local C = cf.Position; local ray = look - C; local L = math.max(ray.Magnitude, 0.01); local dir = ray / L
	for _, m in ipairs(cast:GetChildren()) do
		if m:IsA("Model") and m.Name:match("^W%d+$") and m.PrimaryPart then
			local d = m.PrimaryPart.Position - C; local along = d:Dot(dir)
			local hide = d.Magnitude < 6 or (who ~= nil and along > 0 and along < L - 1 and (d - dir * along).Magnitude < 2.6)
			if hidden[m] ~= hide then
				hidden[m] = hide
				for _, p in ipairs(m:GetDescendants()) do
					if p:IsA("BasePart") then p.LocalTransparencyModifier = hide and 1 or 0 end
					if p:IsA("Decal") then p.Transparency = (hide or p.Parent:FindFirstChild("BoldPlate")) and 1 or 0 end   -- a hidden walker's drawn face floated in the sky (take 3)
					if p:IsA("SurfaceGui") then p.Enabled = not hide end   -- same for the bold face plate
				end
			end
		end
	end
end

local function onRender(dt)
	if workspace:GetAttribute("FreeCam") then cover.Visible = false; return end   -- build tests: leave the camera to whoever sets it
	cam.CameraType = Enum.CameraType.Scriptable
	if not vpLogged and cam.ViewportSize.Y > 50 then vpLogged = true; log(string.format("[CAMVP] %d %d", cam.ViewportSize.X, cam.ViewportSize.Y)) end
	local go = workspace:GetAttribute("Go")
	local from = workspace:GetAttribute("From") or 0
	local t = go and (workspace:GetServerTimeNow() - go + from) or from
	local hold = workspace:GetAttribute("Hold"); if hold then t = math.min(t, hold) end   -- review stills: freeze the camera on one moment
	t = workspace:GetAttribute("ClockT") or t   -- B3: the motion script already read the clock for this frame
	if not go or t < from then
		cur = nil   -- never plan during the black lead-in: the scene isn't staged yet
		cover.Visible = true
		-- ONE white flash 0.5 s before the (partial) start: the recorder lines up frames on it (story time = from)
		cover.BackgroundColor3 = (go and t - from >= -0.5 and t - from < -0.4) and Color3.new(1, 1, 1) or Color3.new(0, 0, 0)
		return
	end
	cover.Visible = false
	local list = T.beats or T.shots
	local b = list[#list]
	for _, s in ipairs(list) do if t < s.stop then b = s; break end end
	if t >= T.END and cur and not cur.done then finish(cur); cur.done = true end
	local spec = SPEC[b.line]
	if not spec then return end
	local c
	if spec.beats and #spec.beats > 0 then c = spec.beats[((b.k or 1) - 1) % #spec.beats + 1] else c = spec.cam end
	if not c then return end
	pol.Visible = c.polaroid == true
	local u = math.clamp((t - b.start) / (b.stop - b.start), 0, 1)
	local key = b.line .. "." .. (b.k or 1)

	-- CUT: a new beat starts on this frame. Plan it now; no blend from the previous shot.
	if not cur or cur.key ~= key then
		finish(cur)
		cur = {key = key, c = c, peak = 0}
		-- Q1 (2026-11-27): a line's first cut can render before the server's setup has replicated (stale frames at the cut)
		cur.waitStage = not spec.nowait and (b.k or 1) == 1 and workspace:GetAttribute("Staged") ~= b.line   -- nowait: a Part with no server staging (B3)
		if not c[1] and (c.frame or c.at or c.focus) then
			local ctx, bt = choose(b, spec, c)
			cur.bt, cur.ctx = bt, ctx
			cur.plan = timedPlan(key, ctx.c or c, ctx)
			cur.c = ctx.c or c   -- what is really filmed (budget downgrade, auto react)
			-- foreground layer (explicit `fg` on a beat only; see note below)
			local sz = Framer.effectiveSize(ctx.c or c)
			if sz ~= "insert" then BUDGET.persons = BUDGET.persons + 1 end
			cur.fg = c.fg
			-- (auto foreground OFF 2026-11-23: Roblox near-blur does not soften a bar this close to the lens, so it read as a flat green slab; explicit `fg` per beat still works)
			cur.fgSide = (BUDGET.persons % 8 < 4) and -1 or 1
			-- FACE CHECK (2026-11-23, blank-head hunt): log any actor in this shot whose drawn face is missing/hidden or whose real Head shows
			local cc3 = ctx.c or c
			for _, n in ipairs(cc3.actors or {cc3.actor or cc3.focus}) do
				local m = n and Framer.actorModel(n)
				local ch = m and m:FindFirstChild("ClassicHead")
				local hd = m and m:FindFirstChild("Head")
				if m and not ch then if hd and hd.Transparency > 0.5 then log(string.format("[FACECHK] %s %s no ClassicHead and Head invisible (T=%.1f)", key, n, hd.Transparency)) end
				elseif ch then
					local f = ch:FindFirstChild("face")
					if not f or f.Texture == "" or f.Transparency > 0.5 or ch.Transparency > 0.5 or (hd and hd.Transparency < 1) then
						log(string.format("[FACECHK] %s %s tex=%s ftr=%.1f chtr=%.1f headtr=%.1f", key, n, f and f.Texture or "nil", f and f.Transparency or -1, ch.Transparency, hd and hd.Transparency or -1))
					end
				end
			end
		else
			cur.bt = "keys"
			local a, z = c[1], c[#c]
			cur.still = not c.hold and point(a[2]) == point(z[2]) and point(a[3]) == point(z[3]) and (a[4] or 50) == (z[4] or 50)
		end
	end

	if cur.waitStage then   -- Q0: never show a plan made before the actors were in place
		local staged = workspace:GetAttribute("Staged") == b.line
		if not staged and t - b.start <= 0.6 then return end   -- keep the previous picture
		cur.waitStage = false
		if staged and cur.plan then
			local ctx = cur.ctx
			if ctx._axKey then Framer.axes[ctx._axKey] = ctx._axPrev; ctx._axKey, ctx._axPrev = nil, nil end
			ctx.partner = Framer.describe(ctx.c or c).partner
			cur.plan = timedPlan(key, ctx.c or c, ctx) or cur.plan
		end
		log(string.format(staged and "[REPLAN] %s cut=%.3f t=%.3f" or "[STAGELATE] %s cut=%.3f t=%.3f", key, b.start, t))   -- assemble.py freezes REPLAN frames out
	end

	if cur.bt == "keys" and not cur.keyChecked then
		cur.keyChecked = true
		if c.actor or c.actors or c.focus then
			local pseudo, why = checkKeys(c)
			if why then   -- fall back to the planner for the same subject
				local c2 = {frame = c.frame or "medium", actor = c.actor, actors = c.actors, focus = c.focus, react = c.react}
				local ctx, bt = choose(b, spec, c2)
				cur.c, cur.bt, cur.ctx = ctx.c or c2, bt, ctx
				cur.plan = timedPlan(key, cur.c, ctx)
				log(string.format("[KEYFAIL] %s %s", key, why))
			else
				cur.pseudo = pseudo
			end
		end
	end

	local pos, look, fov, roll
	if cur.plan then
		pos, look, fov, roll = Framer.eval(cur.plan, u, t, dt)
		if cur.plan.replanned then
			cur.plan.replanned = nil; cur.prev = nil
			log(string.format("[REPLAN] %s cut=%.3f t=%.3f", key, b.start, t))
		end
		if cur.plan.jumped then cur.plan.jumped = nil; cur.prev = nil; log(string.format("[JUMP] %s t=%.3f", key, t)) end
	else
		pos, look, fov = sample(c, u)
		if cur.still then pos = pos:Lerp(look, 0.07 * u) end   -- a one-position hand key still pushes in (§5.1)
	end
	if not pos then return end
	local cf = CFrame.lookAt(pos, look)
	if roll and roll ~= 0 then cf = cf * CFrame.Angles(0, 0, math.rad(roll)) end
	if cur.plan and cur.plan.ctx.handheld then   -- optional handheld sway (deterministic: noise of the timeline clock)
		local a = (type(c.shake) == "number" and c.shake) or (c.react and 0.0035) or 0.002   -- a third less sway (backlog Y: picture too busy); reactions shake a bit more
		cf = cf * CFrame.Angles(math.noise(t * 1.7, 1.3) * a, math.noise(t * 1.7, 7.1) * a, 0)
	end
	local planned = cf.Position
	cf = Framer.safe(cf, cur.plan and cur.plan.partner, SPEC.CALM and cur.bt == "keys")
	if (cf.Position - planned).Magnitude > 0.05 then cur.pushes = (cur.pushes or 0) + 1 end
	local rem = 0
	local mp = cur.plan
	if mp and mp.dist and mp.s then   -- rem = how much farther than the closest point of this move the camera is right now
		local snap = mp.ctx.snapAt
		local now = (Framer.moveAt(mp.move, mp.s, u, t, snap))
		local first = (Framer.moveAt(mp.move, mp.s, 0, 0, snap))
		local last = (Framer.moveAt(mp.move, mp.s, 1, (snap or t) + 1, snap))
		rem = mp.dist * math.max(now - math.min(first, last), 0)
	elseif cur.still then
		rem = (planned - look).Magnitude * 0.07 * (1 - u)
	end
	if cur.c.react then cf, fov = reactFrame(cf, fov, cur.c.actor or cur.c.focus, u)
	else cf, fov = faceRoom(cf, fov, rem) end
	cam.CFrame = cf
	declutter(cf, look, cur.c.actor and not tostring(cur.c.actor):match("^W%d+$") and cur.c.actor or nil)
	cam.Focus = CFrame.new(look)   -- docs: Scriptable cameras must set Focus or lights far from it may not render
	cam.FieldOfView = fov
	placeRack(cf, fov)
	fill.CFrame = cf * CFrame.new(0.8, 0.6, -1.2)
	local tightShot = cur.plan and (cur.plan.size == "close" or cur.plan.size == "extreme")
	local lookFill = Lighting:GetAttribute("Fill")   -- fairground looks set their own face light (night faces must read)
	fl.Brightness = lookFill or math.max(tightShot and 0.55 or 0, math.clamp((Lighting.Brightness - 1.4) / 1.8, 0, 1) * 0.8)   -- close-ups keep a readable face in dark moods (2026-11-23: Leo's smile went black)   -- fill follows the look: day 0.8, golden 0.5, dusk ~0, night 0 (no glowing faces)
	local pl = cur.plan
	if pl and pl.dof then
		dof.Enabled = true; dof.FocusDistance = pl.dof; dof.InFocusRadius = 4; dof.NearIntensity = 0.75; dof.FarIntensity = 0.05
	elseif pl and (pl.size == "close" or pl.size == "extreme" or pl.size == "insert") then
		-- look test 2026-11-23: tight shots keep the subject sharp and melt the background (the Blender look)
		local fd = math.max(1.5, (cf.Position - look).Magnitude)
		dof.Enabled = true; dof.FocusDistance = fd; dof.InFocusRadius = math.max(1.2, fd * 0.3); dof.NearIntensity = 0.6; dof.FarIntensity = 0.55
	else
		dof.Enabled = false
	end
	if cur.fg then
		local f = type(cur.fg) == "table" and cur.fg or {}
		local d0 = 1.1
		local half = math.tan(math.rad(fov / 2)) * d0 * 0.5625   -- half width of the 9:16 strip at that distance
		fgp.Color = f.color or Color3.fromRGB(52, 92, 58); fgp.Size = Vector3.new(f.w or 0.22, 4, 0.2)
		fgp.CFrame = cf * CFrame.new((f.side or cur.fgSide or -1) * (half - 0.04), -0.15, -d0); fgp.Transparency = 0
		if not dof.Enabled then dof.Enabled = true; dof.FocusDistance = math.max(2, (cf.Position - look).Magnitude); dof.InFocusRadius = 1.5; dof.NearIntensity = 0.7; dof.FarIntensity = 0.1 end
	else
		fgp.Transparency = 1
	end

	-- measured camera speed RELATIVE to the subject (following a walker isn't a whip); cut frames and snap punches excluded
	local rel = planned - look
	if cur.prev and dt > 0 then
		local snapping = (cur.plan and cur.plan.move == "snap_zoom" and cur.plan.ctx.snapAt and t >= cur.plan.ctx.snapAt - 0.04 and t < cur.plan.ctx.snapAt + 0.2)
			or (cur.plan and cur.plan.move == "tilt_up")   -- a tilt-up reveal pans fast on purpose
		if not snapping then cur.peak = math.max(cur.peak, (rel - cur.prev).Magnitude / dt) end
	end
	cur.prev = rel
	local qp = cur.plan or cur.pseudo
	if u >= 0.5 and not cur.m and qp then cur.m = Framer.measure(cam, qp); cur.htop = headTop(qp) end
	cur.occR = cur.occR or {}
	for k, uu in ipairs({0.12, 0.5, 0.88}) do   -- runtime clearance and visibility at start / mid / end, from the real camera
		if u >= uu and not cur.occR[k] then
			cur.occR[k] = qp and Framer.seen(cam, qp) or "ok"
			local wall = Framer.inside(cf.Position, 0.2)
			if wall then cur.inside = true; log(string.format("[CLIP] %s inside %s", key, wall:GetFullName())) end
			if cur.occR[k] == "X" then log(string.format("[BLOCKER] %s %s by %s", key, k, tostring(Framer.blocker))) end
		end
	end
end

Run:BindToRenderStep("DirectorCam", Enum.RenderPriority.Camera.Value + 1, onRender)
-- Face plates float in front of the head (BoldFace), so seen from the side the eyes, brows and mouth stick out past the head's edge (user 2026-12-07).
-- Hide a plate when the camera is more than ~44 degrees off the face (user 2026-12-07: still stuck out at 50-60); show it again inside ~39 degrees (hysteresis, no flicker). Walkers hidden by declutter stay hidden.
local faceOn = {}
local function edgeFaces()
	local cast = workspace:FindFirstChild("Cast"); if not cast then return end
	local C = cam.CFrame.Position
	for _, m in ipairs(cast:GetChildren()) do
		local head = m:IsA("Model") and m:FindFirstChild("Head")
		local pl = head and head:FindFirstChild("BoldPlate"); local g = pl and pl:FindFirstChild("Bold")
		if g and not hidden[m] then
			local d = (-head.CFrame.LookVector):Dot((C - head.Position).Unit)
			local on = faceOn[g]; if on == nil then on = true end
			if on and d < 0.72 then on = false elseif not on and d > 0.78 then on = true end
			if faceOn[g] ~= on or g.Enabled ~= on then faceOn[g] = on; g.Enabled = on end
		end
	end
end
Run:BindToRenderStep("DirectorCamFaces", Enum.RenderPriority.Camera.Value + 2, edgeFaces)

