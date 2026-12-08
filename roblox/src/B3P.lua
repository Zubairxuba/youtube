-- B3 "Keep Pushing" world (look test 2026-12-08). Edit mode: require(mod:Clone()).build() -> workspace.Set.B3P
-- Road coords: s = studs up the slope, x = across (screen left is +x when looking uphill), h = studs above the road.
-- Needs ServerStorage.B3Assets (free store models, scripts and sounds already removed; ids in reference/ride_format_2026-12-08.md).
local V3, C3, CF, rad = Vector3.new, Color3.fromRGB, CFrame.new, math.rad
local Lighting = game:GetService("Lighting")
local P = {}
P.O = V3(0, 200, 6000)
P.A = rad(13)
P.TOP = 520
P.REAL_ROWS = 24
P.R = 18 -- stone radius
local SA, CA = math.sin(P.A), math.cos(P.A)
function P.at(s, x, h) h = h or 0; return P.O + V3(x or 0, s * SA + h * CA, s * CA - h * SA) end
local function slope(s, x, h) return CF(P.at(s, x, h)) * CFrame.Angles(-P.A, 0, 0) end

local rng
local function part(parent, size, cf, color, mat, name)
	local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.Size = size; p.CFrame = cf; p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic; p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	p.Name = name or "P"; p.Parent = parent
	return p
end
local function blob(parent, size, cf, color, mat, name) -- squashed sphere
	local p = part(parent, size, cf, color, mat, name)
	local m = Instance.new("SpecialMesh"); m.MeshType = Enum.MeshType.Sphere; m.Parent = p
	return p
end
local function group(parent, name) local m = Instance.new("Model"); m.Name = name; m.Parent = parent; return m end
-- a stored asset, scaled to `width` studs across, standing with its lowest point on `pos`
local function asset(parent, code, width, pos, yaw, sink)
	local m = game:GetService("ServerStorage").B3Assets[code]:Clone()
	local _, sz = m:GetBoundingBox()
	m:ScaleTo(m:GetScale() * width / math.max(sz.X, sz.Z))
	m:PivotTo(m:GetPivot() * CFrame.Angles(0, rad(yaw or 0), 0))
	local cf, sz2 = m:GetBoundingBox()
	m:PivotTo(m:GetPivot() + (pos + V3(0, sz2.Y / 2 - (sink or 0), 0) - cf.Position))
	m.Parent = parent
	return m
end

---------------------------------------------------------------- land
local function land(root)
	local g = group(root, "Land")
	local len, mid = P.TOP + 200, (P.TOP - 200) / 2
	part(g, V3(44, 8, len), slope(mid, 0, -4), C3(176, 138, 92), Enum.Material.Ground, "Road")
	for _, side in ipairs({-1, 1}) do
		part(g, V3(96, 8, len), slope(mid, side * 70, -4.4), C3(104, 148, 72), Enum.Material.Grass, "Meadow")
		part(g, V3(150, 10, len), slope(mid, side * 118, -4.4) * CFrame.Angles(0, 0, rad(-38 * side)) * CF(side * 75, -3, 0), C3(112, 100, 92), Enum.Material.Rock, "Side")
	end
	-- the sharp edge at the top, and the cliff under it
	local top = P.at(P.TOP, 0, 0)
	part(g, V3(260, 210, 10), CF(top + V3(0, -106, -4)), C3(104, 92, 86), Enum.Material.Rock, "Cliff")
	for i = -6, 6 do
		part(g, V3(rng:NextInteger(10, 20), rng:NextInteger(3, 6), 7), CF(top + V3(i * 19, -3, 0)) * CFrame.Angles(rad(rng:NextInteger(-8, 8)), 0, rad(rng:NextInteger(-12, 12))), C3(128, 112, 100), Enum.Material.Slate, "Lip")
	end
	for _, side in ipairs({-1, 1}) do
		part(g, V3(7, 34, 7), CF(P.at(P.TOP - 8, side * 28) + V3(0, 16, 0)) * CFrame.Angles(0, rad(side * 20), rad(side * 4)), C3(120, 106, 98), Enum.Material.Slate, "Pillar")
		part(g, V3(0.7, 12, 0.7), CF(P.at(P.TOP - 8, side * 28) + V3(0, 39, 0)), C3(96, 66, 42), Enum.Material.Wood, "Pole")
		part(g, V3(9, 5, 0.3), CF(P.at(P.TOP - 8, side * 28) + V3(side * 4.8, 42, 0)), C3(214, 52, 44), Enum.Material.Fabric, "Flag")
	end
	for s = -150, P.TOP - 40, 26 do
		for _, side in ipairs({-1, 1}) do
			asset(g, "R14", rng:NextInteger(9, 15), P.at(s + rng:NextInteger(-6, 6), side * rng:NextInteger(26, 30)), rng:NextInteger(0, 359), 1)
		end
	end
	for _ = 1, 150 do
		local side = rng:NextInteger(0, 1) * 2 - 1
		asset(g, rng:NextInteger(0, 1) == 0 and "N2" or "N3", rng:NextInteger(9, 18), P.at(rng:NextInteger(-150, P.TOP - 25), side * rng:NextInteger(38, 112)), rng:NextInteger(0, 359), 1.5)
	end
	-- the pushers' own houses at the foot
	for i, v in ipairs({{-90, 46}, {-40, -52}, {20, 66}, {60, -72}}) do asset(g, "T12", 22, P.at(v[1], v[2], -1), i * 90 + 45, 1) end
	for _, side in ipairs({-1, 1}) do asset(g, "T13", 1.8, P.at(P.TOP - 22, side * 19), 0, 0.5).Name = "TopLamp" end
	for s = -60, P.TOP - 30, 64 do
		local l = asset(g, "T13", 1.6, P.at(s, 23), 0, 0.5)
		l.Name = "Lamp"
	end
end

local function backdrop(root)
	local g = group(root, "Far")
	-- x, z (from origin), width, base height
	for _, v in ipairs({{420, 120, 360, -90}, {-430, 180, 400, -90}, {520, 470, 520, -110}, {-540, 520, 560, -110}, {440, -200, 380, -90}, {-460, -180, 420, -90}}) do
		asset(g, "R1", v[3], P.O + V3(v[1], v[4], v[2]), rng:NextInteger(0, 359))
	end
	for _ = 1, 14 do
		asset(g, "N25", rng:NextInteger(60, 140), P.O + V3(rng:NextInteger(-550, 550), rng:NextInteger(170, 300), rng:NextInteger(150, 900)), rng:NextInteger(0, 359))
	end
end

-- the town on the other side, far below the edge
local function town(root)
	local g = group(root, "Town")
	local edgeZ = P.at(P.TOP, 0, 0).Z
	local y = P.O.Y + 40
	part(g, V3(800, 4, 640), CF(0, y - 2, edgeZ + 320), C3(52, 74, 58), Enum.Material.Grass, "TownGround")
	part(g, V3(16, 0.6, 600), CF(0, y + 0.3, edgeZ + 320), C3(84, 76, 70), Enum.Material.Cobblestone, "Street")
	local warm = {C3(255, 205, 110), C3(255, 170, 80), C3(255, 232, 160)}
	local function window(pos, size)
		local w = part(g, V3(size, size * 1.2, size), CF(pos), warm[rng:NextInteger(1, 3)], Enum.Material.Neon, "Window")
		w.CastShadow = false
	end
	for ix = -4, 4 do
		for iz = 1, 7 do
			local pos = V3(ix * 54 + rng:NextInteger(-12, 12) + (ix == 0 and 30 or 0), y, edgeZ + 30 + iz * 56 + rng:NextInteger(-12, 12))
			asset(g, "T12", rng:NextInteger(22, 30), pos, rng:NextInteger(0, 3) * 90)
			for _ = 1, 5 do window(pos + V3(rng:NextInteger(-12, 12), rng:NextInteger(4, 18), -rng:NextInteger(12, 16)), 3) end
		end
	end
	for _ = 1, 220 do window(V3(rng:NextInteger(-360, 360), y + rng:NextInteger(1, 3), edgeZ + rng:NextInteger(40, 600)), 2.2) end
	for i = 1, 12 do
		local anchor = part(g, V3(1, 1, 1), CF(rng:NextInteger(-200, 200), y + 22, edgeZ + 40 + i * 36), C3(0, 0, 0), nil, "Glow")
		anchor.Transparency = 1
		local l = Instance.new("PointLight"); l.Color = C3(255, 180, 90); l.Range = 60; l.Brightness = 3; l.Parent = anchor
	end
end

---------------------------------------------------------------- the stone
local function stone(root, s)
	local g = group(root, "Stone")
	local m = asset(g, "R27", P.R * 2, V3(0, 0, 0), 25)
	local rock = m:FindFirstChildWhichIsA("MeshPart", true)
	rock.CFrame = slope(s, 0, P.R - 0.5) * CFrame.Angles(0, rad(25), 0)
	rock.Color = C3(138, 126, 118); rock.CanQuery = true; rock.Name = "Rock"
	g.PrimaryPart = rock
	local params = RaycastParams.new(); params.FilterType = Enum.RaycastFilterType.Include; params.FilterDescendantsInstances = {rock}
	local up = (P.at(1, 0, 0) - P.at(0, 0, 0))
	-- a frame on the downhill face at (x, h), its front (-z) along the rock's own normal; `sink` studs into the rock
	local function skin(x, h, sink)
		local from = P.at(s - 45, x, h)
		local hit = workspace:Raycast(from, up * 60, params)
		local pos = hit and hit.Position or P.at(s - math.sqrt(math.max(P.R * P.R - (h - P.R) ^ 2 - x * x, 1)), x, h)
		local out = (pos - P.at(s, 0, P.R - 0.5)).Unit -- the sphere normal: smoother than one facet of the mesh
		return CFrame.lookAt(pos - out * (sink or 0), pos + out)
	end
	local dark, amber = C3(34, 26, 26), C3(255, 138, 12)
	for _, side in ipairs({-1, 1}) do
		local at = skin(side * 1.8, 11, 0.55)
		blob(g, V3(3.6, 2.7, 1.6), at, dark, Enum.Material.Slate, "Socket")
		blob(g, V3(2.8, 1.85, 1.2), at * CF(0, -0.1, -0.5), amber, Enum.Material.Neon, "Eye")
		blob(g, V3(0.55, 1.6, 0.4), at * CF(-side * 0.15, -0.15, -1.05), C3(12, 8, 8), nil, "Pupil")
		blob(g, V3(4.4, 1.4, 2.2), at * CF(0, 1.4, -0.1) * CFrame.Angles(0, 0, rad(side * -17)), C3(106, 92, 86), Enum.Material.Rock, "Brow")
		local glow = Instance.new("PointLight"); glow.Color = amber; glow.Range = 9; glow.Brightness = 1.4; glow.Parent = g:FindFirstChild("Pupil")
	end
	-- cracked mouth: overlapping dark segments set in the surface, with stone fangs
	for i = -5, 5 do
		local at = skin(i * 0.8, 6.3 + (i % 2) * 0.3 - math.abs(i) * 0.1, 0.25)
		blob(g, V3(2.7, 1.25 - math.abs(i) * 0.13, 1.1), at * CFrame.Angles(0, 0, rad((i % 2 == 0) and 10 or -10)), dark, Enum.Material.Slate, "Mouth")
		if i % 2 == 1 and math.abs(i) < 5 then
			for _, half in ipairs({0, 180}) do -- two wedges back to back = one downward fang
				local w = Instance.new("WedgePart"); w.Anchored = true; w.Size = V3(0.3, 0.8, 0.28); w.Color = C3(214, 200, 178); w.Material = Enum.Material.Slate
				w.CFrame = at * CF(0, 0.1, -0.45) * CFrame.Angles(0, rad(90 + half), 0) * CFrame.Angles(rad(180), 0, 0) * CF(0, 0, -0.14); w.Name = "Fang"; w.Parent = g
			end
		end
	end
	return g
end

---------------------------------------------------------------- people
-- cast clones are posed by forward kinematics (their joints are AnimationConstraints, which do not move parts in Edit)
local function pose(m, rootCF, angles)
	local joints, skeleton = {}, {}
	local hrp = m.HumanoidRootPart
	skeleton[hrp] = true
	for _, j in ipairs(m:GetDescendants()) do
		if j:IsA("AnimationConstraint") then
			local a0, a1 = j.Attachment0, j.Attachment1
			table.insert(joints, {p0 = a0.Parent, p1 = a1.Parent, c0 = a0.CFrame, c1 = a1.CFrame, name = j.Name})
			skeleton[a1.Parent] = true
		end
	end
	local extras = {}
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") and not skeleton[d] then
			local best, bd
			local w = d:FindFirstChildOfClass("WeldConstraint")
			if w and w.Part0 and skeleton[w.Part0] then best = w.Part0 end
			if not best and (d.Name == "BoldPlate" or d.Parent.Name == "ClassicHead") then best = m.Head end
			if not best and d.Parent:IsA("Accessory") then best = m.Head end
			if not best then
				for p in pairs(skeleton) do local k = (p.Position - d.Position).Magnitude; if not bd or k < bd then best, bd = p, k end end
			end
			table.insert(extras, {d, best, best.CFrame:ToObjectSpace(d.CFrame)})
		end
	end
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then d.Anchored = true end
		if d:IsA("AnimationConstraint") or d:IsA("WeldConstraint") or d:IsA("RigidConstraint") or d:IsA("Weld") then d:Destroy() end
	end
	hrp.CFrame = rootCF
	local done = {[hrp] = true}
	for _ = 1, 8 do
		for _, j in ipairs(joints) do
			if done[j.p0] and not done[j.p1] then
				j.p1.CFrame = j.p0.CFrame * j.c0 * (angles[j.name] or CF()) * j.c1:Inverse()
				done[j.p1] = true
			end
		end
	end
	for _, e in ipairs(extras) do e[1].CFrame = e[2].CFrame * e[3] end
end
local function A(x, y, z) return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0)) end
local PUSH = {Waist = A(-14), Neck = A(10), LeftShoulder = A(112, 0, -8), RightShoulder = A(112, 0, 8), LeftElbow = A(18), RightElbow = A(18),
	LeftHip = A(28), LeftKnee = A(-30), RightHip = A(-16)}

local function person(parent, name, ground, faceZ, angles, face, newName)
	local src = workspace.Cast:FindFirstChild(name)
	local m = src:Clone(); m.Name = newName or name
	local hrp = m.HumanoidRootPart
	local lo = math.huge
	for _, d in ipairs(src:GetDescendants()) do
		if d:IsA("BasePart") and (d.Name == "LeftFoot" or d.Name == "RightFoot") then lo = math.min(lo, d.Position.Y - d.Size.Y / 2) end
	end
	local height = src.HumanoidRootPart.Position.Y - lo
	local pos = ground + V3(0, height - 0.1, 0)
	m.Parent = parent
	if name == "Sam" then require(game:GetService("ReplicatedStorage").Kit:Clone()).heroLook(m) end
	local hum = m:FindFirstChildOfClass("Humanoid"); if hum then hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end
	pose(m, CFrame.lookAt(pos, pos + V3(0, 0, faceZ)), angles)
	for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" and d.Name ~= "Head" and d.Transparency == 1 and d.Name == "NeckFill" then d.Transparency = 0 end end
	local ch = m:FindFirstChild("ClassicHead")
	if ch and face then
		local bf = require(game:GetService("ReplicatedStorage").BoldFace:Clone())
		local preset = bf.PRESETS[face] and face or bf.MAP[face]
		if preset then bf.apply(ch, preset, 0) end
	end
	return m
end
local function actor(parent, name, s, x, faceUp, angles, face, newName)
	return person(parent, name, P.at(s, x, 0), faceUp and 1 or -1, angles, face, newName)
end

-- a posed crowd extra never moves its joints: drop the rig machinery (about 200 instances each), pin every part
local DEAD = {"Constraint", "NoCollisionConstraint", "Animator", "Animation", "WrapTarget", "FaceControls", "HumanoidDescription", "ValueBase", "LuaSourceContainer", "Status"}
local function lighten(m)
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = true, false, false, false
		else
			for _, c in ipairs(DEAD) do
				if d:IsA(c) then d:Destroy() break end
			end
		end
	end
	local h = m:FindFirstChildOfClass("Humanoid")
	if h then h.EvaluateStateMachine = false end
end

-- cheap blocky stand-in, seen mostly from behind: the crowd beyond the first row
local SHIRTS = {C3(214, 74, 66), C3(62, 118, 200), C3(238, 178, 50), C3(86, 156, 92), C3(142, 90, 180), C3(232, 126, 52), C3(66, 164, 170), C3(228, 108, 148), C3(230, 230, 224), C3(70, 80, 104)}
local SKIN = {C3(255, 204, 153), C3(234, 184, 146), C3(204, 142, 105), C3(124, 80, 56)}
local HAIR = {C3(58, 40, 28), C3(30, 26, 26), C3(150, 96, 48), C3(214, 170, 82)}
local function standIn(parent, pos, arm)
	arm = arm or -112
	local m = group(parent, "Standin")
	local base = CF(pos)
	local shirt, skin = SHIRTS[rng:NextInteger(1, #SHIRTS)], SKIN[rng:NextInteger(1, #SKIN)]
	local pants = C3(40 + rng:NextInteger(0, 40), 44 + rng:NextInteger(0, 30), 70 + rng:NextInteger(0, 50))
	local step = rng:NextInteger(-24, 24)
	for i, side in ipairs({-0.5, 0.5}) do
		part(m, V3(0.95, 2, 0.95), base * CF(side, 2, 0) * A((i == 1 and 1 or -1) * step) * CF(0, -1, 0), pants)
	end
	local torso = base * CF(0, 2, 0) * A(14) -- lean forward (+z is uphill here)
	part(m, V3(2, 2, 1), torso * CF(0, 1, 0), shirt)
	for _, side in ipairs({-1.45, 1.45}) do
		part(m, V3(0.85, 2, 0.85), torso * CF(side, 1.7, 0) * A(arm + rng:NextInteger(-10, 10)) * CF(0, -0.85, 0), shirt)
		part(m, V3(0.8, 0.45, 0.8), torso * CF(side, 1.7, 0) * A(arm) * CF(0, -2.05, 0), skin)
	end
	local head = part(m, V3(1.5, 1.5, 1.5), torso * CF(0, 2.75, 0.1), skin)
	local mesh = Instance.new("SpecialMesh"); mesh.MeshType = Enum.MeshType.Head; mesh.Scale = V3(1.15, 1.15, 1.15); mesh.Parent = head
	local hc = HAIR[rng:NextInteger(1, #HAIR)]
	part(m, V3(1.7, 0.6, 1.7), head.CFrame * CF(0, 0.72, -0.05), hc)
	part(m, V3(1.7, 1.2, 0.35), head.CFrame * CF(0, 0.15, -0.8), hc)
	return m
end

local function crew(root, s)
	local g = group(root, "Crew")
	local extras = {"OK1", "OK2", "OK3", "OK4", "OK5", "OK6", "OK7", "OK8", "OK9", "OK10"}
	local n = 0
	for _, x in ipairs({-10.5, -7, 3.6, 7.2, 10.8}) do
		n += 1
		actor(g, extras[n], s - 15.2, x, true, PUSH, nil, "Pusher" .. n)
	end
	actor(g, "Dad", s - 15, -3.4, true, PUSH, "angry")
	-- real avatars in every row up to P.REAL_ROWS (block stand-ins beyond); one name per look. Lower it if a take stutters
	local back = {"Kid1", "Leo", "Kid2", "Mom", "Kid3", "Dottie", "Kid4", "Rosie", "Kid5", "Ava", "Kid6", "Whip", "Mia", "Zest", "Axer2", "Mayor"}
	local used = 0
	for row = 1, 24 do
		for col = -5, 5 do
			local rs = s - 18 - row * 4.3 + rng:NextNumber(-1.8, 1.8)
			local x = col * 3.7 + rng:NextNumber(-1.2, 1.2) + (row % 2) * 1.2
			-- keep the lane clear where the hero stands and the first camera sits
			if not (rs > s - 36 and math.abs(x) < 4.5) and rng:NextNumber() > 0.08 then
				local name = row <= P.REAL_ROWS and back[used % #back + 1]
				if name and workspace.Cast:FindFirstChild(name) then
					used += 1
					local step = table.clone(PUSH); step.LeftHip = A(rng:NextInteger(-18, 30)); step.RightHip = A(rng:NextInteger(-18, 30))
					lighten(actor(g, name, rs, x, true, step, nil, "Row" .. used))
				else
					standIn(g, P.at(rs, x, 0))
				end
			end
		end
	end
	-- Sam, back to the stone, face to the camera
	actor(g, "Sam", s - 23, 0, false, {Waist = A(4), Neck = A(-16), LeftShoulder = A(34, 0, -42), RightShoulder = A(34, 0, 42), LeftElbow = A(50), RightElbow = A(50)}, "scared")
	local juno = actor(g, "Juno", s - 22, 8.5, false, {LeftShoulder = A(62, 0, 14), RightShoulder = A(62, 0, -14), LeftElbow = A(40), RightElbow = A(40)}, nil)
	-- the baby: pale block, red swaddle band, two dot eyes; big enough to read on a phone
	local baby = group(g, "Baby")
	local block = part(baby, V3(2.0, 1.4, 1.3), juno.UpperTorso.CFrame * CF(0, -0.15, -1.25), C3(226, 174, 108), Enum.Material.Wood, "BabyBlock")
	baby.PrimaryPart = block
	part(baby, V3(2.08, 0.55, 1.38), block.CFrame * CF(0, -0.4, 0), C3(216, 48, 52), Enum.Material.Fabric, "Swaddle")
	for _, x in ipairs({-0.4, 0.4}) do
		blob(baby, V3(0.3, 0.3, 0.12), block.CFrame * CF(x, 0.3, -0.66), C3(20, 14, 10), nil, "Dot")
	end
	blob(baby, V3(0.34, 0.12, 0.1), block.CFrame * CF(0, 0.03, -0.66), C3(120, 40, 40), nil, "Smile")
	-- the log pile Sam raids (grey mesh: paint it)
	local pile = asset(g, "G16", 7, P.at(s - 24, -15), 80, 0.2)
	pile.Name = "LogPile"
	for _, d in ipairs(pile:GetDescendants()) do if d:IsA("BasePart") then d.Color = C3(150, 102, 60); d.Material = Enum.Material.Wood end end
	return g
end

-- the rule in the world: a game-style sign just above the hero's head in shot 1. P.SIGN = "gold" | "danger" | "stone"
P.SIGN = "gold"
local SIGNS = {
	gold = {boards = {C3(112, 70, 40), C3(132, 86, 48), C3(102, 62, 36)}, mat = Enum.Material.Wood, frame = C3(58, 36, 24),
		corner = C3(70, 68, 76), stud = C3(242, 190, 72), studMat = Enum.Material.Metal, top = C3(255, 244, 160), bottom = C3(255, 146, 24), edge = C3(52, 20, 4)},
	danger = {boards = {C3(172, 32, 28), C3(188, 40, 32), C3(160, 28, 26)}, mat = Enum.Material.SmoothPlastic, frame = C3(246, 196, 28),
		corner = C3(30, 28, 32), stud = C3(220, 224, 232), studMat = Enum.Material.Metal, top = C3(255, 255, 255), bottom = C3(255, 220, 200), edge = C3(64, 0, 0)},
	stone = {boards = {C3(76, 70, 80), C3(86, 80, 90), C3(68, 62, 72)}, mat = Enum.Material.Slate, frame = C3(46, 40, 50),
		corner = C3(34, 30, 38), stud = C3(255, 150, 36), studMat = Enum.Material.Neon, top = C3(255, 226, 100), bottom = C3(255, 92, 16), edge = C3(30, 6, 0)},
}
local function board(parent, at, text)
	local k = SIGNS[P.SIGN]
	local g = group(parent, "Sign")
	local W, H = 3.2, 1.3 -- leaves a margin in 9:16 for the push-in
	local function bit(size, x, y, z, color, mat, name) return part(g, size, at * CF(x, y, z), color, mat, name) end
	for i, color in ipairs(k.boards) do bit(V3(W, H / 3 - 0.025, 0.2), 0, (2 - i) * H / 3, 0, color, k.mat, "Board") end
	for _, y in ipairs({-H / 2, H / 2}) do bit(V3(W + 0.2, 0.15, 0.32), 0, y, 0, k.frame, k.mat, "Rail") end
	for _, x in ipairs({-W / 2, W / 2}) do
		bit(V3(0.15, H, 0.32), x, 0, 0, k.frame, k.mat, "Rail")
		for _, y in ipairs({-H / 2, H / 2}) do
			bit(V3(0.34, 0.3, 0.38), x, y, 0, k.corner, Enum.Material.Metal, "Corner")
			local stud = bit(V3(0.15, 0.15, 0.15), x, y, -0.21, k.stud, k.studMat, "Stud")
			stud.Shape = Enum.PartType.Ball
		end
	end
	bit(V3(0.3, 4, 0.2), 0, -2.65, 0.2, k.frame, Enum.Material.Wood, "Post") -- one post, behind his head: two ended in his hands
	local face = bit(V3(W - 0.2, H - 0.14, 0.02), 0, 0, -0.13, k.frame, Enum.Material.SmoothPlastic, "Face")
	face.Transparency = 1
	local gui = Instance.new("SurfaceGui"); gui.Face = Enum.NormalId.Front; gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; gui.PixelsPerStud = 100; gui.LightInfluence = 0; gui.Parent = face
	local function label(color, drop)
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(0.94, 0.94); t.Position = UDim2.new(0.03, 0, 0.03, drop); t.BackgroundTransparency = 1
		t.Text = text; t.TextColor3 = color; t.TextScaled = true; t.Font = Enum.Font.LuckiestGuy; t.Parent = gui
		local o = Instance.new("UIStroke"); o.Color = k.edge; o.Thickness = 5; o.Parent = t
		return t
	end
	label(k.edge, 7).ZIndex = 1 -- drop shadow
	local t = label(C3(255, 255, 255), 0); t.ZIndex = 2
	local grad = Instance.new("UIGradient"); grad.Rotation = 90; grad.Color = ColorSequence.new(k.top, k.bottom); grad.Parent = t
	return g
end
local function sign(parent, s)
	local _, c, look = P.shot(1) -- shot 1 is framed at s = 220
	board(parent, CF((CFrame.lookAt(c, look) * CF(0, 1.28, -7)).Position + (P.at(s, 0, 0) - P.at(220, 0, 0))), "KEEP\nPUSHING")
end

---------------------------------------------------------------- light and shots
P.LOOKS = {
	morning = {clock = 9.4, bright = 2.7, exp = 0, amb = {122, 122, 138}, out = {148, 148, 166}, atm = {0.3, 0.25, {200, 222, 245}, {150, 175, 214}, 1.4}, cc = {0.14, 0.22, {255, 250, 242}}, clouds = 0.55, cloud = {255, 255, 255}},
	dusk = {clock = 17.7, bright = 3.0, exp = 0.34, amb = {150, 114, 140}, out = {186, 136, 150}, atm = {0.3, 0.1, {255, 158, 122}, {108, 72, 170}, 1.9}, cc = {0.18, 0.3, {255, 238, 232}}, clouds = 0.6, cloud = {255, 170, 150}},
	night = {clock = 0.0, bright = 3.0, exp = 0.85, amb = {150, 150, 205}, out = {170, 178, 236}, atm = {0.22, 0.2, {70, 92, 170}, {34, 34, 92}, 1}, cc = {0.16, 0.2, {232, 236, 255}}, clouds = 0.3, cloud = {255, 255, 255}},
}
-- the place's own lighting is kept before the first look and put back by restore()
function P.restore() -- call before any save
	local stash = game:GetService("ServerStorage"):FindFirstChild("LightingStash")
	if not stash then return false end
	for k, v in pairs(stash:GetAttributes()) do Lighting[k] = v end
	for _, c in ipairs(stash:GetChildren()) do
		local home = c:IsA("Clouds") and workspace.Terrain or Lighting
		local old = home:FindFirstChild(c.Name); if old then old:Destroy() end
		c:Clone().Parent = home
	end
	stash:Destroy()
	return true
end
local function keep()
	local SS = game:GetService("ServerStorage")
	if SS:FindFirstChild("LightingStash") then return end
	local stash = Instance.new("Folder"); stash.Name = "LightingStash"
	for _, k in ipairs({"ClockTime", "Brightness", "Ambient", "OutdoorAmbient", "ExposureCompensation"}) do stash:SetAttribute(k, Lighting[k]) end
	for _, c in ipairs(Lighting:GetChildren()) do c:Clone().Parent = stash end
	local cl = workspace.Terrain:FindFirstChildOfClass("Clouds"); if cl then cl:Clone().Parent = stash end
	stash.Parent = SS
end
function P.light(name)
	keep()
	local k = P.LOOKS[name]
	local sky = Lighting:FindFirstChildOfClass("Sky"); if sky then sky.CelestialBodiesShown = name == "night" end
	local function c(t) return C3(t[1], t[2], t[3]) end
	Lighting.ClockTime = k.clock; Lighting.Brightness = k.bright; Lighting.ExposureCompensation = k.exp
	Lighting.Ambient = c(k.amb); Lighting.OutdoorAmbient = c(k.out)
	local a = Lighting.Atmosphere
	a.Density, a.Offset, a.Color, a.Decay, a.Haze = k.atm[1], k.atm[2], c(k.atm[3]), c(k.atm[4]), k.atm[5]
	local cc = Lighting.ColorCorrection
	cc.Contrast, cc.Saturation, cc.TintColor, cc.Brightness = k.cc[1], k.cc[2], c(k.cc[3]), 0
	local cl = workspace.Terrain:FindFirstChildOfClass("Clouds")
	if cl then cl.Cover = k.clouds; cl.Density = 0.5; cl.Color = c(k.cloud) end
end

-- move the stone and everyone pushing it to s studs up the road
function P.moveTo(s)
	local root = workspace.Set.B3P
	local d = P.at(s, 0, 0) - P.at(root:GetAttribute("S"), 0, 0)
	for _, n in ipairs({"Stone", "Crew"}) do root[n]:PivotTo(root[n]:GetPivot() + d) end
	root:SetAttribute("S", s)
end

-- stills: {stone position, camera position, look-at, vertical fov, light}
function P.shot(n)
	local T = P.TOP
	if n == 1 then local s = 220; return s, P.at(s - 28.4, 0, 4.7), P.at(s - 23, 0, 5.4), 56, "morning" end
	if n == 2 then local s = 220; return s, P.at(s - 128, 6, 46), P.at(s - 10, -1, 9), 52, "morning" end
	if n == 3 then local s = T - 80; return s, P.at(s - 68, 8, 22), P.at(s, 0, 19), 54, "dusk" end
	local s = T - 14; local c = P.at(T - 80, 8, 75); return s, c, c + V3(0, -61, 200), 62, "night"
end

P.kit = {part = part, blob = blob, group = group, asset = asset, person = person, lighten = lighten, board = board,
	standIn = function(parent, pos, arm, r) rng = r; return standIn(parent, pos, arm) end} -- shared with the other B3 sets

function P.build(s)
	rng = Random.new(7)
	s = s or 220
	local set = workspace:FindFirstChild("Set")
	local old = set:FindFirstChild("B3P"); if old then old:Destroy() end
	local root = group(set, "B3P")
	root:SetAttribute("S", s)
	land(root); backdrop(root); town(root); stone(root, s); crew(root, s); sign(root.Crew, s)
	return #root:GetDescendants()
end
return P
