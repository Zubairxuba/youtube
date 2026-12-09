-- B3UM: motion for Keep Pulling (set B3U on the B3P road). CLIENT ONLY. A pure function of story time (stills and retakes match).
-- Story data: projects/keep-pulling/Part.lua. Rigs and the clock come from B3A; face plates from B3D; everything is placed with A3.put / A3.flush.
-- The crowd, knot and lane ropes never walk: they lean and heave in place, and jump as one block when the story cuts to the square.
local RS = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local A3 = require(RS:WaitForChild("B3A"))
local U = require(RS:WaitForChild("B3U"))
local L3 = require(RS:WaitForChild("B3P"))
local D = require(RS:WaitForChild("B3D")) -- D.face: one drawn plate per mood
local T = require(RS:WaitForChild("Timeline"))
local V3, CF, rad, sin, abs = Vector3.new, CFrame.new, math.rad, math.sin, math.abs
local function ang(x, y, z) return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0)) end
local GONE = CF(0, -4000, 0)
local B = {t = 0, sunS = U.S}
local story, root
local put = A3.put
local function roadD(ds) return L3.at(ds, 0, 0) - L3.at(0, 0, 0) end

-- a path = {{t0, t1, v0, v1, "smooth"|"in"|"lin"}, ...}: holds the last value, blends inside a row; t0 == t1 is a jump
local function path(list, t)
	local v = list[1][3]
	for _, r in ipairs(list) do
		if t >= r[2] then v = r[4]
		elseif t >= r[1] then
			local u = (t - r[1]) / (r[2] - r[1])
			if r[5] == "in" then u = u * u elseif r[5] ~= "lin" then u = u * u * (3 - 2 * u) end
			return r[3] + (r[4] - r[3]) * u
		else return v end
	end
	return v
end
B.path = path

---------------------------------------------------------------- faces: every one drawn once, then only moved
local faces = {}
local function addFaces(name, head, moods)
	local f = {head = head, plates = {}}
	for mood in pairs(moods) do f.plates[mood] = D.face(head, mood) end
	faces[name] = f
end
local function showFace(name, headCF, mood)
	local f = faces[name]
	local seen = headCF.LookVector:Dot((workspace.CurrentCamera.CFrame.Position - headCF.Position).Unit)
	f.seen = seen > (f.seen and 0.45 or 0.52)
	for m, rec in pairs(f.plates) do
		if m == mood and f.seen then put(rec.plate, headCF * rec.offset)
		else put(rec.plate, headCF * CF(0, 0, 0.02) * rec.offset.Rotation) end
	end
end

---------------------------------------------------------------- the sun, ropes, crowd, props: parts and their rest poses
local sunParts, ropeKeep, oakRing, roofFlames, stars, crowd, heroes, lanes = {}, {}, {}, {}, {}, {}, {}, {}
local tie0, knot0
local rods = {}  -- MainA, MainB
local smoke, goo, axe = {}, {}, {}
local function mkBlob(color, mat, parent)
	local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false
	p.Color = color; p.Material = mat or Enum.Material.SmoothPlastic; p.Size = V3(1, 1, 1); p.Name = "Fx"
	local m = Instance.new("SpecialMesh"); m.MeshType = Enum.MeshType.Sphere; m.Parent = p
	p.CFrame = GONE; p.Parent = parent
	return p
end
local function setRod(rod, a, b)
	local len = (b - a).Magnitude
	rod.Size = V3(len, rod.Size.Y, rod.Size.Z)
	put(rod, CFrame.lookAt((a + b) / 2, b) * ang(0, 90, 0))
end

local function sunStep(t)
	local s = path(story.sunS, t)
	B.sunS = s
	local m = path(story.mouth, t)
	local away = s <= story.sunGone
	local d = roadD(s - U.S) + V3(0, story.bob and story.bob(t) or 0, 0)
	B.sunD = d
	local jaw = m * 7
	for i, r in ipairs(sunParts) do
		if away then put(r.p, GONE)
		else
			local cf = r.cf
			if r.kind == "low" then cf = cf * CF(0, -jaw, 0)
			elseif r.kind == "mouth" then cf = cf * CF(0, -jaw / 2, 0); r.p.Size = r.size * V3(1, 1 + 0.9 * m, 1)
			elseif r.kind == "flame" then r.p.Size = V3(r.size.X, r.size.Y, r.size.Z * (1 + 0.14 * sin(t * 7 + i * 1.7))) end
			put(r.p, cf + d)
		end
	end
end

local function ropeStep(t, dc)
	local d = B.sunD
	local tie = tie0 + (d or V3())
	local knot = t >= story.jumpAt and B.oakEnd or knot0 + dc
	local Tc = story.cutAt
	local a1, b1, a2, b2
	if t < Tc then
		local p = tie:Lerp(knot, U.CUTF)
		a1, b1, a2, b2 = tie, p, p, knot
	else
		-- frozen at the cut: the sun's piece stays with the sun, the crowd's piece drops to the ground
		local tc = tie0 + roadD(path(story.sunS, Tc) - U.S)
		local kc = Tc >= story.jumpAt and B.oakEnd or knot0 + roadD(path(story.crowdDs, Tc))
		local p = tc:Lerp(kc, U.CUTF)
		a1, b1 = tie, tie + (p - tc)
		local fall = math.min(1, (t - Tc) / 0.45)
		a2, b2 = p - V3(0, (p.Y - kc.Y) * fall * fall, 0), knot
	end
	setRod(rods.MainA, a1, b1); setRod(rods.MainB, a2, b2)
end

local function crowdStep(t)
	local ds = path(story.crowdDs, t) + path(story.lurch, t)
	local dc = roadD(ds)
	local heave, back, laugh = path(story.heave, t), path(story.back, t), path(story.laugh, t)
	for _, c in ipairs(crowd) do
		local sw = 0.5 + 0.5 * sin(t * 3.0 + c.phase)
		local phi = rad(11) * heave * sw + rad(back)
		local F = CF(c.feet + dc + V3(0, laugh * 0.5 * abs(sin(t * 9 + c.phase)), 0)) * CFrame.Angles(phi, 0, 0)
		for _, b in ipairs(c.bits) do put(b[1], F * b[2]) end
	end
	for _, r in ipairs(ropeKeep) do put(r.p, t >= story.jumpAt and GONE or r.cf + dc) end
	return dc
end

local function fxStep(t)
	-- the rope smokes, Sam's shoes bubble, the roofs burn, the oak rope appears, the stars come out
	local smoking = t >= story.smokeAt and t < story.jumpAt
	for i, p in ipairs(smoke) do
		if smoking then
			local rise = (t * 5 + i * 2.4) % 13
			local base = (B.sunD and tie0 + B.sunD or tie0):Lerp(knot0 + roadD(path(story.crowdDs, t)), 0.3 + 0.07 * (i % 6))
			p.Size = V3(1, 1, 1) * (2 + rise * 0.45); p.Transparency = 0.35 + rise / 22
			put(p, CF(base + V3((i % 3 - 1) * 1.5, rise, 0)))
		else put(p, GONE) end
	end
	local sam = A3.rigs.Sam
	local melting = t >= story.meltAt
	for i, p in ipairs(goo) do
		if melting and sam and sam.world then
			local foot = sam.world[sam.m[(i % 2 == 0) and "LeftFoot" or "RightFoot"]].Position
			local g = math.min(1, (t - story.meltAt) / 1.2)
			p.Size = V3(1.6, 0.5 + 0.5 * g, 1.6) * (0.6 + 0.5 * g); p.Transparency = 0
			put(p, CF(foot + V3((i - 2.5) * 0.35, -0.9 + 0.35 * g, (i % 2) * 0.4)))
		else put(p, GONE) end
	end
	for i, r in ipairs(roofFlames) do
		if t >= story.fireAt and t < story.fireOut then
			r.p.Size = V3(5, 10 * (1 + 0.3 * sin(t * 9 + i * 2.1)), 5)
			put(r.p, r.cf * CF(0, 1.2 * sin(t * 8 + i), 0))
		else put(r.p, GONE) end
	end
	for _, r in ipairs(oakRing) do put(r.p, t >= story.oakAt and r.cf or GONE) end
	local up = t >= story.starsAt
	for _, r in ipairs(stars) do put(r.p, up and r.cf or GONE) end
end

local function axeStep(t)
	local show = t >= story.axeFrom
	local own = (t >= story.axeToSam) and "Sam" or "Grandpa"
	local r = A3.rigs[own]
	if show and r and r.world then
		local hand = r.world[r.m.RightHand]
		local sway = (own == "Grandpa" and t < story.axeToSam) and 0.35 * sin(t * 12) or 0
		local cf = hand * CF(0, -0.5, -0.4 + sway) * (story.axeRot or ang(0, 0, 0))
		put(axe.handle, cf * ang(0, 0, 0))
		put(axe.blade, cf * CF(0.9, -2.2, 0))
	else put(axe.handle, GONE); put(axe.blade, GONE) end
end

---------------------------------------------------------------- Sam, Dad, Grandpa: B3A.drive on the road, face plates moved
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
function B.hand(name, side) return A3.hand(name, side) end
-- the sun's centre now, plus a road-frame offset (across, up, uphill)
function B.sun(x, h, ds) return L3.at(B.sunS + (ds or 0), x or 0, U.R + (h or 0)) end
function B.cutPoint() -- where the axe lands on the rope
	local tc = tie0 + roadD(U.S_END - U.S)
	return tc:Lerp(B.oakEnd, U.CUTF)
end

---------------------------------------------------------------- one frame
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
	local name
	for _, k in ipairs(story.light) do if t >= k[1] then name = k.look end end
	if name ~= B.look then
		B.look = name
		L3.light(name)
		Lighting:SetAttribute("Fill", story.fill[name])
	end
	A3.begin()
	sunStep(t)
	local dc = crowdStep(t)
	for _, h in pairs(heroes) do heroStep(h, t) end
	ropeStep(t, dc)
	fxStep(t)
	axeStep(t)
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
	local a = 0.02
	for _, k in ipairs(story.shakes) do
		if t >= k[1] and t < k[1] + k[3] then a += k[2] * (1 - (t - k[1]) / k[3]) end
	end
	B.shake = V3(math.noise(t * 11, 1.5), math.noise(t * 11, 7.5), math.noise(t * 11, 3.5)) * a
end

local function warmFont()
	local g = Instance.new("ScreenGui"); g.Name = "FontWarm"; g.ResetOnSpawn = false
	local t = Instance.new("TextLabel"); t.Font = Enum.Font.LuckiestGuy; t.Text = "NEVER LET GO OF THE ROPE DAYS WITHOUT NIGHT 0123456789"; t.Size = UDim2.fromOffset(200, 40)
	t.BackgroundTransparency = 1; t.TextTransparency = 0.999; t.Parent = g
	g.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
	pcall(function() game:GetService("ContentProvider"):PreloadAsync({t}) end)
end

function B.start(s)
	story = s
	root = workspace:WaitForChild("Set"):WaitForChild("B3U", 30)
	assert(root, "B3UM: workspace.Set.B3U is missing (build it in Edit)")
	task.wait(1)
	warmFont()
	pcall(function() require(RS.BoldFace).preload() end)
	A3.setStory(s)
	task.spawn(function() -- the Director hangs a year-counter pill on every actor's wrist; this video has none
		while true do
			for _, d in ipairs(workspace:GetDescendants()) do if d.Name == "NC_Tag" then d:Destroy() end end
			task.wait(0.5)
		end
	end)
	for _, keys in pairs(s.actors) do A3.prepare(keys); A3.snap(keys, T.beats) end
	-- looks: the approved dark needs a thin haze (0.3 turned the wall blue)
	local function haze(n, d) L3.LOOKS[n].atm[1] = d end
	haze("morning", 0.12); haze("dusk", 0.14); haze("night", 0.12)
	L3.LOOKS.noon = {clock = 12.6, bright = 3.0, exp = 0.1, amb = {128, 128, 140}, out = {152, 152, 168}, atm = {0.12, 0.2, {206, 226, 246}, {160, 184, 220}, 1.2}, cc = {0.12, 0.2, {255, 250, 244}}, clouds = 0.45, cloud = {255, 255, 255}}
	-- the sun
	for _, d in ipairs(root.Sun:GetDescendants()) do
		if d:IsA("BasePart") then
			local kind = (d.Name == "FangLow" and "low") or ((d.Name == "Mouth" or d.Name == "MouthGlow") and "mouth") or (d.Name == "Flame" and "flame") or "rigid"
			sunParts[#sunParts + 1] = {p = d, cf = d.CFrame, size = d.Size, kind = kind}
			d.CanQuery = false
		end
	end
	-- ropes: the two main pieces are resized every frame; the rest move with the crowd
	local ropes = root.Ropes
	for _, d in ipairs(ropes:GetChildren()) do
		if d.Name == "MainA" or d.Name == "MainB" then rods[d.Name] = d
		else ropeKeep[#ropeKeep + 1] = {p = d, cf = d.CFrame} end
	end
	local function ends(rod) local h = rod.Size.X / 2; local c = rod.CFrame; return c.Position - c.RightVector * h, c.Position + c.RightVector * h end
	-- built with lookAt(mid, b) * A(0, 90, 0): +X of the part points to -Z of the lookAt frame, i.e. toward the end b
	local aS, aE = ends(rods.MainA); local bS, bE = ends(rods.MainB)
	tie0, knot0 = aS, bE
	B.oakEnd = L3.at(U.SQ - 3.9, 0, 9) -- the rope's end on the oak's ring
	-- the crowd: whole bodies, leaning about their feet
	for i, m in ipairs(root.Crowd:GetChildren()) do
		local list, lo, sx, sz, n = {}, math.huge, 0, 0, 0
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("BasePart") then list[#list + 1] = d; lo = math.min(lo, d.Position.Y - d.Size.Y / 2); sx += d.Position.X; sz += d.Position.Z; n += 1; d.CanQuery = false end
		end
		local feet = V3(sx / n, lo, sz / n)
		local F = CF(feet)
		local c = {feet = feet, bits = {}, phase = i * 1.73}
		for _, d in ipairs(list) do c.bits[#c.bits + 1] = {d, F:ToObjectSpace(d.CFrame)} end
		crowd[#crowd + 1] = c
	end
	for _, d in ipairs(root.Square:GetDescendants()) do
		if d:IsA("BasePart") then
			if d.Name == "RoofFlame" then roofFlames[#roofFlames + 1] = {p = d, cf = d.CFrame}
			elseif d.Name == "OakRing" then oakRing[#oakRing + 1] = {p = d, cf = d.CFrame} end
			d.CanQuery = false
		end
	end
	for _, d in ipairs(root.Dark:GetChildren()) do if d.Name == "Star" then stars[#stars + 1] = {p = d, cf = d.CFrame} end end
	-- fx parts made once
	local fx = Instance.new("Folder"); fx.Name = "Fx"; fx.Parent = root
	for i = 1, 14 do smoke[i] = mkBlob(Color3.fromRGB(72, 66, 64), nil, fx) end
	for i = 1, 4 do goo[i] = mkBlob(Color3.fromRGB(20, 16, 14), nil, fx) end
	axe.handle = mkBlob(Color3.fromRGB(110, 70, 40), Enum.Material.Wood, fx); axe.handle.Size = V3(0.5, 5.2, 0.5); axe.handle:FindFirstChildOfClass("SpecialMesh").MeshType = Enum.MeshType.Cylinder
	axe.blade = mkBlob(Color3.fromRGB(190, 196, 206), Enum.Material.Metal, fx); axe.blade.Size = V3(0.3, 1.6, 1.9); axe.blade:FindFirstChildOfClass("SpecialMesh").MeshType = Enum.MeshType.Brick
	-- the three actors
	for name, keys in pairs(s.actors) do
		local m = root.Heroes:WaitForChild(name)
		local ch = m:FindFirstChild("ClassicHead")
		local old = ch and ch:FindFirstChild("BoldPlate"); if old then old:Destroy() end
		local rig = A3.add(m)
		for _, x in ipairs(rig.extras) do if x[1] == ch then rig.classic = x[3] end end
		assert(rig.classic, "B3UM: no classic head on " .. name)
		local moods = {}
		for _, k in ipairs(keys) do if k.mood then moods[k.mood] = true end end
		addFaces(name, ch, moods)
		heroes[name] = {name = name, keys = keys, rig = rig, phase = #name * 0.9}
	end
	step()
	B.ready = true
	Run:BindToRenderStep("B3UM", Enum.RenderPriority.Camera.Value, step)
	print(string.format("[B3UM] ready: %d crowd, %d sun parts, tie %s knot %s", #crowd, #sunParts, tostring(tie0), tostring(knot0)))
end
return B
