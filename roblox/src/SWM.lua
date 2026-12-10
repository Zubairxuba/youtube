-- SWM: motion for Keep Sweeping (set SW). CLIENT ONLY. A pure function of story time (stills and retakes match).
-- Story data: projects/keep-sweeping/Part.lua. Rigs and the clock come from B3A (placement replaced by the room frame); faces from B3D.
-- Actors: key lists {t, x, z, h, yaw, pose, mood}. Bunny: key list {t, x, z, y, s, flat, yaw, teeth, open, ear, calm, vis}. Props: name -> function(t) -> CFrame|nil [, size scale].
local RS = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local A3 = require(RS:WaitForChild("B3A"))
local SW = require(RS:WaitForChild("SW"))
local D = require(RS:WaitForChild("B3D"))
local T = require(RS:WaitForChild("Timeline"))
local V3, CF, rad, sin, cos, abs = Vector3.new, CFrame.new, math.rad, math.sin, math.cos, math.abs
local function ang(x, y, z) return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0)) end
local GONE = CF(0, -4000, 0)
local O = SW.O
local B = {t = 0}
local story, root
local put = A3.put

-- room placement for the B3A rigs (feet at O + (x, h, z), facing +z at yaw 0)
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
local bun = {}       -- parts {p, off (local to BunnyRoot), size, kind}
local pool = {}
local heroes = {}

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
	-- Sofa is a model of the set (moved by a jolt function)
	local sofa = root:FindFirstChild("Sofa")
	if sofa then
		local prim = sofa:FindFirstChildWhichIsA("BasePart"); local base = prim.CFrame
		local rec = {parts = {}, prim = prim, fn = story.props.Sofa, rest = base}
		for _, d in ipairs(sofa:GetDescendants()) do if d:IsA("BasePart") then rec.parts[#rec.parts + 1] = {p = d, off = base:ToObjectSpace(d.CFrame), size = d.Size}; d.CanQuery = false end end
		props.Sofa = rec
	end
	local bm = root.Bunny
	local rootCF = bm.BunnyRoot.CFrame
	for _, d in ipairs(bm:GetChildren()) do
		if d:IsA("BasePart") and d.Name ~= "BunnyRoot" then
			bun[#bun + 1] = {p = d, off = rootCF:ToObjectSpace(d.CFrame), size = d.Size, kind = d:GetAttribute("k") or d.Name, color = d.Color}
			d.CanQuery = false
		end
	end
	bm.BunnyRoot.CFrame = GONE
	local fx = Instance.new("Folder"); fx.Name = "Fx"; fx.Parent = root
	for i = 1, 90 do
		local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false
		p.Size = V3(1, 1, 1); p.Name = "Fx"; p.CFrame = GONE
		local m = Instance.new("SpecialMesh"); m.MeshType = Enum.MeshType.Sphere; m.Parent = p
		p.Parent = fx; pool[i] = p
	end
end

local function propStep(t)
	for name, rec in pairs(props) do
		local cf, scale
		if rec.fn then cf, scale = rec.fn(t) elseif name == "Sofa" then cf = rec.rest end
		if not cf then
			for _, e in ipairs(rec.parts) do put(e.p, GONE) end
		else
			if name == "Sofa" and rec.fn then cf = CF(cf.Position) * rec.rest end -- the function returns an offset
			for _, e in ipairs(rec.parts) do
				if scale then e.p.Size = e.size * scale end
				put(e.p, cf * e.off)
			end
		end
	end
end

local function bunnyStep(t)
	local keys = story.bunny
	local function f(n) return A3.val(keys, t, n) end
	local vis = f("vis")
	if vis < 0.5 then for _, e in ipairs(bun) do put(e.p, GONE) end return end
	local S, flat = f("s") * (1 + 0.02 * sin(t * 4)), f("flat")
	local k = V3(S * (1 + 0.7 * flat), S * (1 - 0.88 * flat), S * f("sz") * (1 + 0.7 * flat))
	local base = CF(O + V3(f("x"), f("y"), f("z"))) * ang(0, f("yaw") + 180) -- front (-Z) toward the camera
	local teeth, open, ear, calm = f("teeth"), f("open"), f("ear"), f("calm")
	B.bunnyPos = O + V3(f("x"), f("y") + 1.2 * S, f("z"))
	for _, e in ipairs(bun) do
		local kind, off, size = e.kind, e.off, e.size
		local hide = false
		if kind == "Tooth" or kind == "Tooth2" then size = size * V3(1, teeth, 1); hide = teeth < 0.08
		elseif kind == "Mouth" then size = size * V3(1, math.max(open, 0.01), 1); hide = open < 0.08
		elseif kind == "Eye" then e.p.Color = Color3.fromRGB(255, 30, 24):Lerp(Color3.fromRGB(34, 22, 20), calm) end
		if kind == "Ear" or kind == "EarIn" then
			local pv = V3(off.X, 2.55, -0.55)
			off = CF(pv) * ang(ear) * CF(-pv) * off
		end
		if hide then put(e.p, GONE)
		else
			e.p.Size = size * k
			put(e.p, base * CF(off.Position * k) * off.Rotation)
		end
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
				put(pool[n], CF(O + p))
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
	propStep(t); bunnyStep(t); fxStep(t)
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
	local a = 0.015
	for _, k in ipairs(story.shakes) do
		if t >= k[1] and t < k[1] + k[3] then a += k[2] * (1 - (t - k[1]) / k[3]) end
	end
	B.shake = V3(math.noise(t * 11, 1.5), math.noise(t * 11, 7.5), math.noise(t * 11, 3.5)) * a
end

function B.start(s)
	story = s
	root = workspace:WaitForChild("Set"):WaitForChild("SW", 30)
	assert(root, "SWM: workspace.Set.SW is missing (build it in Edit)")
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
	A3.prepare(s.bunny); A3.prepare(s.light); A3.snap(s.bunny, T.beats)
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
						local d = math.sqrt((xi - A3.val(kj, t, "x")) ^ 2 + (zi - A3.val(kj, t, "z")) ^ 2)
						if d < 2.5 then bad += 1; print(string.format("[OVERLAP] %d.%d t=%.2f %s/%s %.1f apart", bt.line, bt.k, t, names[i], names[j], d)) end
					end
					if A3.val(s.bunny, t, "vis") > 0.5 and A3.val(s.bunny, t, "y") > -3.2 then
						local S = A3.val(s.bunny, t, "s")
						local bx, bz = A3.val(s.bunny, t, "x"), A3.val(s.bunny, t, "z")
						local rx, rz = 1.15 * S + 1.0, 1.2 * S * A3.val(s.bunny, t, "sz") + 1.0
						if A3.val(s.bunny, t, "y") < 3 and math.abs(xi - bx) < rx and math.abs(zi - bz) < rz then
							bad += 1; print(string.format("[OVERLAP] %d.%d t=%.2f %s/bunny", bt.line, bt.k, t, names[i]))
						end
					end
				end
			end
		end
		print("[SWM] overlap check: " .. bad .. " problems")
	end
	for name, keys in pairs(s.actors) do
		local m = root.Heroes:WaitForChild(name)
		local ch = m:FindFirstChild("ClassicHead")
		local old = ch and ch:FindFirstChild("BoldPlate"); if old then old:Destroy() end
		local rig = A3.add(m)
		for _, x in ipairs(rig.extras) do if x[1] == ch then rig.classic = x[3] end end
		assert(rig.classic, "SWM: no classic head on " .. name)
		local moods = {}
		for _, k in ipairs(keys) do if k.mood then moods[k.mood] = true end end
		addFaces(name, ch, moods)
		heroes[name] = {name = name, keys = keys, rig = rig, phase = #name * 0.9}
	end
	local cc = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
	if not cc then cc = Instance.new("ColorCorrectionEffect"); cc.Parent = Lighting end
	local at = Lighting:FindFirstChildOfClass("Atmosphere")
	if not at then at = Instance.new("Atmosphere"); at.Parent = Lighting end
	Lighting.ClockTime = 15; Lighting.GlobalShadows = true
	Lighting:SetAttribute("Fill", s.fill or 0.6)
	step()
	B.ready = true
	Run:BindToRenderStep("SWM", Enum.RenderPriority.Camera.Value, step)
	print("[SWM] ready")
end
return B
