-- B3 "Keep Rocking" world (look test 2026-12-09). Edit mode: require(mod:Clone()).build() -> workspace.Set.B3R
-- Coords from P.O (centre of the square, ground): +z = toward the haulers and the first camera, x = across (screen right is +x).
-- Needs ReplicatedStorage.B3P (shared helpers, sign, lighting), ReplicatedStorage.BoldFace and ServerStorage.B3Assets.
local V3, C3, CF, rad = Vector3.new, Color3.fromRGB, CFrame.new, math.rad
local RS = game:GetService("ReplicatedStorage")
local B = require(RS.B3P:Clone())
local K = B.kit
local BF = require(RS.BoldFace:Clone())
local part, blob, group, asset = K.part, K.blob, K.group, K.asset
local function A(x, y, z) return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0)) end
local P = {}
BF.PRESETS.sleep = {eye = {w = 62, h = 66, pupil = 34, lid = 0}, brow = {ang = -8, y = 30, len = 70}, mouth = {"O", 0.42}}
BF.PRESETS.joy = {eye = {w = 72, h = 82, pupil = 44, lid = 0}, brow = {ang = -14, y = 22, len = 80}, mouth = {"D", 1.2}}
P.O = V3(-5000, 200, 6000)
function P.at(x, y, z) return P.O + V3(x, y, z) end
local rng

local WOOD, WOOD2, CREAM = C3(190, 118, 62), C3(150, 90, 48), C3(250, 232, 196)
local SKIN, BLUSH, BLUE = C3(255, 204, 160), C3(250, 150, 140), C3(108, 184, 240)
local BONNET = C3(150, 208, 250)
local ROPE, ROPE2 = C3(226, 190, 126), C3(168, 128, 76)

local function ball(parent, d, pos, color, mat, name)
	local p = part(parent, V3(d, d, d), CF(pos), color, mat, name); p.Shape = Enum.PartType.Ball
	return p
end
-- a cylinder from a to b
local function rod(parent, a, b, d, color, mat, name)
	local c = part(parent, V3((b - a).Magnitude, d, d), CFrame.lookAt((a + b) / 2, b) * A(0, 90, 0), color, mat, name)
	c.Shape = Enum.PartType.Cylinder; c.CanQuery = false
	return c
end
local function capsule(parent, a, b, d, color, name)
	rod(parent, a, b, d, color, nil, name); ball(parent, d, a, color, nil, name); ball(parent, d, b, color, nil, name)
end

---------------------------------------------------------------- town
local WALLS = {C3(250, 226, 188), C3(240, 186, 150), C3(200, 220, 232), C3(250, 214, 130), C3(206, 228, 190)}
local ROOFS = {C3(176, 72, 58), C3(138, 66, 62), C3(112, 82, 108), C3(190, 100, 56)}
local function gable(parent, cf, w, h, d, color) -- ridge along the house's depth
	for _, half in ipairs({90, -90}) do
		local wdg = Instance.new("WedgePart"); wdg.Anchored = true; wdg.CanCollide = false; wdg.Size = V3(d, h, w / 2); wdg.Color = color; wdg.Material = Enum.Material.Slate
		wdg.CFrame = cf * A(0, half) * CF(0, h / 2, -w / 4); wdg.Name = "Roof"; wdg.Parent = parent
	end
end
-- front of the house is its local +z
local function house(parent, cf, n)
	local g = group(parent, "House")
	local wall, roof = WALLS[n % #WALLS + 1], ROOFS[n % #ROOFS + 1]
	local w, h, d = 17, 15 + (n % 3) * 2, 13
	part(g, V3(w, h, d), cf * CF(0, h / 2, 0), wall, Enum.Material.Plaster, "Wall")
	gable(g, cf * CF(0, h, 0), w + 2, 7, d + 2, roof)
	part(g, V3(2.4, 6, 2.4), cf * CF(w / 4, h + 5, -2), C3(150, 96, 80), Enum.Material.Brick, "Chimney")
	part(g, V3(4.6, 7.6, 0.4), cf * CF(0, 3.8, d / 2), CREAM, nil, "DoorFrame")
	part(g, V3(3.8, 7, 0.5), cf * CF(0, 3.5, d / 2 + 0.1), WOOD2, Enum.Material.WoodPlanks, "Door")
	for _, v in ipairs({{-5.6, 4}, {5.6, 4}, {-5.6, 11}, {0, 11}, {5.6, 11}}) do
		part(g, V3(3.8, 4.2, 0.3), cf * CF(v[1], v[2], d / 2), CREAM, nil, "Frame")
		part(g, V3(3.1, 3.5, 0.4), cf * CF(v[1], v[2], d / 2 + 0.1), C3(96, 140, 176), Enum.Material.Glass, "Pane")
		part(g, V3(0.25, 3.5, 0.5), cf * CF(v[1], v[2], d / 2 + 0.12), CREAM, nil, "Bar")
		part(g, V3(3.1, 0.25, 0.5), cf * CF(v[1], v[2], d / 2 + 0.12), CREAM, nil, "Bar")
	end
end

local function church(parent, cf)
	local g = group(parent, "Church")
	local stone, roof = C3(224, 212, 196), C3(112, 82, 108)
	part(g, V3(22, 20, 28), cf * CF(0, 10, -12), stone, Enum.Material.Limestone, "Nave")
	gable(g, cf * CF(0, 20, -12), 24, 9, 30, roof)
	part(g, V3(11, 34, 11), cf * CF(0, 17, 5), stone, Enum.Material.Limestone, "Tower")
	for i = 0, 5 do
		local s = 11.5 - i * 1.9
		part(g, V3(s, 2.4, s), cf * CF(0, 35 + i * 2.3, 5), roof, Enum.Material.Slate, "Spire")
	end
	part(g, V3(0.5, 3.4, 0.5), cf * CF(0, 50, 5), C3(250, 200, 80), Enum.Material.Metal, "Cross")
	part(g, V3(2, 0.5, 0.5), cf * CF(0, 50.6, 5), C3(250, 200, 80), Enum.Material.Metal, "Cross")
	local face = part(g, V3(0.4, 5.6, 5.6), cf * CF(0, 27, 10.6) * A(0, 90), CREAM, nil, "Clock"); face.Shape = Enum.PartType.Cylinder
	part(g, V3(0.3, 2.2, 0.2), cf * CF(0, 27.9, 10.9), C3(40, 30, 30), nil, "Hand")
	part(g, V3(1.6, 0.3, 0.2), cf * CF(0.6, 27, 10.9), C3(40, 30, 30), nil, "Hand")
	part(g, V3(5, 9, 0.5), cf * CF(0, 4.5, 10.6), WOOD2, Enum.Material.WoodPlanks, "Door")
	for _, y in ipairs({15, 20}) do part(g, V3(2.4, 3.4, 0.5), cf * CF(0, y, 10.6), C3(96, 140, 176), Enum.Material.Glass, "Pane") end
end

-- the house beside the cradle: no taller than the baby's fist, its door shorter than the fist
local function cottage(parent, cf)
	local g = group(parent, "NearHouse")
	part(g, V3(13, 8.4, 10), cf * CF(0, 4.2, 0), WALLS[2], Enum.Material.Plaster, "Wall")
	gable(g, cf * CF(0, 8.4, 0), 14.4, 4, 11.4, ROOFS[1])
	part(g, V3(2, 3.4, 2), cf * CF(3.6, 11, -1.5), C3(150, 96, 80), Enum.Material.Brick, "Chimney")
	part(g, V3(4.2, 6.6, 0.4), cf * CF(-3, 3.3, 5), CREAM, nil, "DoorFrame")
	part(g, V3(3.4, 6.1, 0.5), cf * CF(-3, 3.05, 5.1), WOOD2, Enum.Material.WoodPlanks, "Door")
	part(g, V3(3.8, 3.8, 0.3), cf * CF(3, 4.4, 5), CREAM, nil, "Frame")
	part(g, V3(3.1, 3.1, 0.4), cf * CF(3, 4.4, 5.1), C3(96, 140, 176), Enum.Material.Glass, "Pane")
	part(g, V3(0.25, 3.1, 0.5), cf * CF(3, 4.4, 5.12), CREAM, nil, "Bar")
	part(g, V3(2.6, 1.9, 0.4), cf * CF(0, 10.1, 5.75), C3(96, 140, 176), Enum.Material.Glass, "Pane") -- in the gable
	part(g, V3(1.9, 1.6, 0.4), cf * CF(-3, 4.7, 5.35), C3(96, 140, 176), Enum.Material.Glass, "Pane") -- in the door
end

local function town(root)
	local g = group(root, "Land")
	part(g, V3(1500, 4, 1500), CF(P.at(0, -2.4, 40)), C3(112, 164, 78), Enum.Material.Grass, "Grass")
	part(g, V3(150, 1, 300), CF(P.at(0, -0.5, 60)), C3(188, 164, 140), Enum.Material.Cobblestone, "Square")
	local t = group(root, "Town")
	local n = 0
	for z = -44, 190, 20 do
		for _, side in ipairs({-1, 1}) do
			n += 1
			house(t, CF(P.at(side * (63 + (n % 3) * 2), 0, z)) * A(0, -side * 90), n + (side > 0 and 2 or 0))
		end
	end
	for _, x in ipairs({-66, -22, 40, 62}) do n += 1; house(t, CF(P.at(x, 0, -76 - n % 2 * 6)), n) end
	church(t, CF(P.at(-44, 0, -54)))
	cottage(t, CF(P.at(42, 0, 24)))
	for _, z in ipairs({-20, 40, 100, 160}) do
		for _, side in ipairs({-1, 1}) do asset(t, "T13", 1.7, P.at(side * 47, 0, z), 0, 0.2).Name = "Lamp" end
	end
	local f = group(root, "Far")
	for _, v in ipairs({{-90, -330, 380}, {250, -380, 440}, {-420, -120, 400}, {430, -80, 420}, {-440, 260, 420}, {440, 280, 400}, {0, -620, 560}, {-200, 520, 460}, {260, 500, 440}}) do
		asset(f, "R1", v[3], P.at(v[1], -70, v[2]), rng:NextInteger(0, 359))
	end
	for _ = 1, 90 do
		local x, z = rng:NextInteger(-190, 190), rng:NextInteger(-220, 260)
		if math.abs(x) > 84 or z < -100 then asset(f, rng:NextInteger(0, 1) == 0 and "N2" or "N3", rng:NextInteger(9, 17), P.at(x, 0, z), rng:NextInteger(0, 359), 1.5) end
	end
	for _ = 1, 16 do
		asset(f, "N25", rng:NextInteger(60, 130), P.at(rng:NextInteger(-480, 480), rng:NextInteger(170, 310), rng:NextInteger(-750, 200)), rng:NextInteger(0, 359))
	end
end

-- windows lit and lamps on at night
function P.windows(lit)
	for _, d in ipairs(workspace.Set.B3R.Town:GetDescendants()) do
		if d.Name == "Pane" then
			d.Material = lit and Enum.Material.Neon or Enum.Material.Glass
			d.Color = lit and C3(255, 190, 96) or C3(96, 140, 176)
		elseif d.Name == "Glow" then
			d:Destroy()
		end
	end
	if not lit then return end
	for _, z in ipairs({-20, 40, 100, 160}) do
		for _, side in ipairs({-1, 1}) do
			local a = part(workspace.Set.B3R.Town, V3(1, 1, 1), CF(P.at(side * 44, 10, z)), CREAM, nil, "Glow"); a.Transparency = 1; a.CanQuery = false
			local l = Instance.new("PointLight"); l.Color = C3(255, 180, 96); l.Range = 55; l.Brightness = 1.6; l.Parent = a
		end
	end
	for _, v in ipairs({{-16, 18, 50}, {16, 30, 40}}) do -- warm light on the baby's face and the front haulers
		local a = part(workspace.Set.B3R.Town, V3(1, 1, 1), CF(P.at(v[1], v[2], v[3])), CREAM, nil, "Glow"); a.Transparency = 1; a.CanQuery = false
		local l = Instance.new("PointLight"); l.Color = C3(255, 196, 140); l.Range = 48; l.Brightness = 0.7; l.Parent = a
	end
end

---------------------------------------------------------------- cradle
P.ARC = 40 -- rocker radius; the cradle rolls about a line this high
P.L, P.D, P.FLOOR, P.RIM = 70, 34, 8, 21
-- frame of the cradle: tilt > 0 tips it toward the haulers, lift raises it off the ground
function P.frame(tilt, lift)
	local piv = P.at(0, P.ARC + (lift or 0), 0)
	return CF(piv) * A(tilt or 0) * CF(0, -P.ARC, 0)
end

local function cradle(parent, f)
	local g = group(parent, "Cradle")
	local L, D, lo, hi = P.L, P.D, P.FLOOR, P.RIM
	local function bit(size, x, y, z, color, mat, name) return part(g, size, f * CF(x, y, z), color, mat or Enum.Material.WoodPlanks, name) end
	bit(V3(L, 1.4, D), 0, lo, 0, WOOD2, nil, "Floor")
	for _, z in ipairs({-D / 2, D / 2}) do
		bit(V3(L, hi - lo, 1.6), 0, (lo + hi) / 2, z, WOOD, nil, "Side")
		rod(g, (f * CF(-L / 2, hi, z)).Position, (f * CF(L / 2, hi, z)).Position, 2.8, CREAM, nil, "Rim")
		for x = -L / 2 + 5, L / 2 - 5, 10 do bit(V3(1.2, hi - lo - 2, 0.5), x, (lo + hi) / 2, z + (z > 0 and 1 or -1) * 0.9, CREAM, Enum.Material.SmoothPlastic, "Slat") end
	end
	for _, x in ipairs({-L / 2, L / 2}) do
		bit(V3(1.8, hi - lo + 8, D), x, (lo + hi) / 2 + 4, 0, WOOD, nil, "End")
		local top = part(g, V3(1.8, 20, 20), f * CF(x, hi + 7, 0), WOOD, Enum.Material.Wood, "Crest"); top.Shape = Enum.PartType.Cylinder
		for _, z in ipairs({-D / 2, D / 2}) do
			rod(g, (f * CF(x, lo - 3, z)).Position, (f * CF(x, hi + 9, z)).Position, 3, WOOD2, Enum.Material.Wood, "Post")
			ball(g, 4.6, (f * CF(x, hi + 10, z)).Position, CREAM, nil, "Knob")
		end
		-- the curved rocker under this end
		local prev
		for a = -32, 32, 4 do
			local p = (f * CF(x, P.ARC - math.cos(rad(a)) * (P.ARC - 1.6), math.sin(rad(a)) * (P.ARC - 1.6))).Position
			if prev then rod(g, prev, p, 3.2, WOOD2, Enum.Material.Wood, "Rocker") end
			ball(g, 3.2, p, WOOD2, Enum.Material.Wood, "Rocker")
			prev = p
		end
		for _, z in ipairs({-9, 9}) do rod(g, (f * CF(x, 2.6, z)).Position, (f * CF(x, lo, z)).Position, 2.2, WOOD2, Enum.Material.Wood, "Strut") end
	end
	bit(V3(L - 3, 3, D - 3), 0, lo + 2, 0, CREAM, Enum.Material.Fabric, "Mattress")
	return g
end

-- the rule, painted on the cradle's own near side
local function sign(parent, f)
	local s = K.board(parent, f * CF(0, 16, P.D / 2 + 2.2) * A(0, 180), "KEEP\nROCKING")
	s.Post:Destroy()
	s:ScaleTo(5.4)
	return s
end

---------------------------------------------------------------- the baby
-- a fist: knuckles up, fingers pointing along cf's -z; curl 0 = open hand, 1 = shut
local function fist(parent, cf, s, curl)
	local g = group(parent, "Fist")
	local function at(x, y, z) return (cf * CF(x * s, y * s, z * s)).Position end
	blob(g, V3(11.5, 8, 9.5) * s, cf * CF(0, 0, 0.5 * s), SKIN, nil, "Palm")
	for i, x in ipairs({-3.9, -1.3, 1.3, 3.9}) do
		local base, mid = V3(x, 1, -3.4), nil
		mid = base + (CFrame.Angles(rad(-65 * curl), 0, 0).LookVector) * 3.6
		local tip = mid + (CFrame.Angles(rad(-175 * curl), 0, 0).LookVector) * (3.2 - (i == 4 and 0.6 or 0))
		capsule(g, at(base.X, base.Y, base.Z), at(mid.X, mid.Y, mid.Z), 2.9 * s, SKIN, "Finger")
		capsule(g, at(mid.X, mid.Y, mid.Z), at(tip.X, tip.Y, tip.Z), 2.7 * s, SKIN, "Finger")
	end
	local tx = curl > 0.5 and -1.6 or -8
	capsule(g, at(-4.6, -1, 0.5), at(-6.4, -2.2, -2.8), 3.4 * s, SKIN, "Thumb")
	capsule(g, at(-6.4, -2.2, -2.8), at(tx, -3.4, -4.6), 3 * s, SKIN, "Thumb")
	return g
end

P.HEAD = 21 -- size of the baby's head, in cast-head units
-- soft brown brows and rosy cheeks (BoldFace.apply clears the gui, so this runs after every apply)
local function babyStyle(gui)
	for _, d in ipairs(gui:GetDescendants()) do
		if d.Name:match("^Brow") then d.BackgroundColor3 = C3(150, 100, 60); d.Size = UDim2.fromOffset(d.Size.X.Offset * 0.7, 8) end
	end
	for _, x in ipairs({80, 320}) do
		local c = Instance.new("Frame"); c.Name = "Cheek"; c.AnchorPoint = Vector2.new(0.5, 0.5); c.Position = UDim2.fromOffset(x, 196)
		c.Size = UDim2.fromOffset(64, 40); c.BackgroundColor3 = BLUSH; c.BackgroundTransparency = 0.35; c.BorderSizePixel = 0; c.ZIndex = 0; c.Parent = gui
		local u = Instance.new("UICorner"); u.CornerRadius = UDim.new(0.5, 0); u.Parent = c
	end
end
local function pacifier(parent, cf)
	local g = group(parent, "Paci")
	local k = P.HEAD
	local at = cf * CF(0, -0.23 * k, -0.64 * k)
	local disc = part(g, V3(0.05 * k, 0.3 * k, 0.3 * k), at * A(0, 90, 0), C3(96, 206, 196), nil, "Pacifier"); disc.Shape = Enum.PartType.Cylinder
	ball(g, 0.12 * k, (at * CF(0, 0, -0.04 * k)).Position, C3(255, 196, 80), nil, "Pacifier")
	local prev
	for a = -80, 80, 20 do
		local p = (at * CF(math.sin(rad(a)) * 0.09 * k, -math.cos(rad(a)) * 0.09 * k - 0.01 * k, -0.1 * k)).Position
		if prev then capsule(g, prev, p, 0.035 * k, C3(255, 196, 80), "Pacifier") end
		prev = p
	end
	return g
end

-- a face made once on its own plate; the motion script only MOVES plates, so nothing is ever redrawn mid-take
-- returns {plate, gui, offset from the head when shown}
function P.face(head, preset, isBaby)
	local old = head:FindFirstChild("BoldPlate"); if old then old:Destroy() end
	BF.apply(head, preset, 0)
	local pl = head.BoldPlate
	local gui = pl.Bold
	if isBaby then babyStyle(gui) end
	if preset == "sleep" then BF.setBlink(head, true) end
	for _, w in ipairs(pl:GetChildren()) do if w:IsA("WeldConstraint") then w:Destroy() end end
	pl.Anchored = true; pl.Name = "Face_" .. preset
	return {plate = pl, gui = gui, offset = head.CFrame:ToObjectSpace(pl.CFrame)}
end
P.preloadFaces = BF.preload

-- head at local `pos` of frame f, looking toward +z; face = BoldFace preset, "asleep" shuts the eyes
local function head(parent, cf, face, asleep, open)
	local g = group(parent, "BabyHead")
	local k = P.HEAD
	local h = part(g, V3(1.83, 0.87, 0.96) * k, cf, SKIN, nil, "Head")
	local m = Instance.new("SpecialMesh"); m.MeshType = Enum.MeshType.Head; m.Scale = V3(1.25, 1.25, 1.25); m.Parent = h
	if face then
		BF.apply(h, face, open or 0)
		if asleep then BF.setBlink(h, true) end
		babyStyle(h.BoldPlate.Bold)
		for _, d in ipairs(h:GetChildren()) do if d:IsA("BasePart") then d.Anchored = true end end
	end
	if asleep then pacifier(g, cf) end
	-- bonnet: a cap over the back of the head and a frill around the face
	blob(g, V3(1.3, 1.24, 0.86) * k, cf * CF(0, 0.06 * k, 0.24 * k), BONNET, Enum.Material.Fabric, "Bonnet")
	for a = -126, 126, 14 do
		ball(g, 0.15 * k, (cf * CF(math.sin(rad(a)) * 0.63 * k, math.cos(rad(a)) * 0.61 * k + 0.03 * k, -0.08 * k)).Position, CREAM, Enum.Material.Fabric, "Frill")
	end
	-- one curl of hair poking out
	local prev
	for i = 0, 9 do
		local a = rad(i * 32)
		local rr = 0.11 * k * (1 - i * 0.07)
		local p = (cf * CF(math.sin(a) * rr, 0.6 * k - math.cos(a) * rr * 0.8, -0.34 * k)).Position
		if prev then capsule(g, prev, p, (0.065 - i * 0.003) * k, C3(200, 130, 56), "Curl") end
		prev = p
	end
	return g
end

-- pose: head/headLook (local), hands = {{local pos, curl, pitch, yaw}, ...}, face, asleep, open
local function baby(parent, f, pose)
	local g = group(parent, "Baby")
	local function at(v) return (f * CF(v)).Position end
	local hp = at(pose.head)
	head(g, CFrame.lookAt(hp, at(pose.head + pose.look)) * A(0, 0, pose.roll or 0), pose.face, pose.asleep, pose.open)
	local chest = pose.head + V3(0, -15, -9)
	blob(g, V3(27, 22, 22), f * CF(chest), BLUE, Enum.Material.Fabric, "Body")
	blob(g, V3(24, 15, 22), f * CF(chest + V3(8, -5, -6)), BLUE, Enum.Material.Fabric, "Tummy")
	blob(g, V3(18, 13, 17), f * CF(V3(19, P.FLOOR + 7, -3)), C3(252, 252, 250), Enum.Material.Fabric, "Nappy")
	for _, z in ipairs({-9, 5}) do -- chubby legs, feet toward the +x end
		local a, b = V3(22, P.FLOOR + 6, z * 0.6), V3(30, P.FLOOR + 12 + (pose.kick and (z > 0 and 9 or -2) or 0), z)
		capsule(g, at(a), at(b), 7.5, SKIN, "Leg")
		blob(g, V3(8, 9.5, 7), f * CF(b + V3(1, 2.5, 0)), SKIN, nil, "Foot")
	end
	-- bib under the chin
	local bib = pose.head + V3(0, -13.5, 2.4)
	blob(g, V3(15, 9, 2.4), f * CF(bib) * A(-12), CREAM, Enum.Material.Fabric, "Bib")
	blob(g, V3(4, 4, 1), f * CF(bib + V3(0, -0.6, 1.3)), C3(232, 84, 80), nil, "Spot")
	for i, h in ipairs(pose.hands) do
		local side = i == 1 and -1 or 1
		local sh = chest + V3(side * 11, 5, 3)
		-- h.world: the hand is given on the ground, not in the cradle's tilted frame
		local hand = h.world and P.at(h[1].X, h[1].Y, h[1].Z) or at(h[1])
		local el = (at(sh) + hand) / 2 + V3(side * 4, h.world and 1 or 1.5, 0)
		capsule(g, at(sh), el, 9, BLUE, "Arm")
		if h.world then
			local wrist = hand:Lerp(el, 0.16)
			capsule(g, el, wrist, 9, BLUE, "Arm")
			capsule(g, wrist, wrist:Lerp(el, 0.04), 10.4, CREAM, "Cuff")
		else
			capsule(g, el, hand, 7, SKIN, "Arm")
		end
		fist(g, CF(hand) * (h.world and CFrame.identity or f.Rotation) * A(h[3] or 0, h[4] or 0, 0), h.world and 1.3 or 1, h[2])
	end
	return g
end

local function bottle(parent, cf)
	local g = group(parent, "Bottle")
	local function cyl(d, len, y, color, mat, alpha)
		local c = part(g, V3(len, d, d), cf * CF(0, y, 0) * A(0, 0, 90), color, mat, "Bottle"); c.Shape = Enum.PartType.Cylinder; c.Transparency = alpha or 0
	end
	cyl(8, 11, 5.5, C3(255, 252, 240)) -- milk
	cyl(8.4, 15, 7.5, C3(190, 232, 250), Enum.Material.Glass, 0.55)
	cyl(9, 2.4, 16, C3(240, 96, 90))
	cyl(5, 2, 18, C3(250, 184, 120))
	blob(g, V3(3.4, 4.4, 3.4), cf * CF(0, 20.4, 0), C3(250, 184, 120), nil, "Teat")
end

---------------------------------------------------------------- ropes and people
-- hauling a rope over the right shoulder, leaning away from the cradle
local PULL = {Waist = A(-18), Neck = A(14), RightShoulder = A(78, 0, -8), RightElbow = A(112), LeftShoulder = A(72, 0, 34), LeftElbow = A(62),
	LeftHip = A(36), LeftKnee = A(-34), RightHip = A(-24), RightKnee = A(-8)}
P.LANES = {-30, -22.5, -15, -7.5, 0, 7.5, 15, 22.5, 30}
local LOW = {[4] = true, [5] = true, [6] = true} -- the middle ropes are tied under the sign, not on the rim
P.START, P.STEP, P.ROWS = 40, 3.5, 33 -- 9 x 33 = the three hundred
P.REAL_ROWS = 20 -- real avatars up to this row, block stand-ins beyond
P.ROPE_Y = 4.5
P.SAM = V3(0, 0, 68)
local LOOKS_OF = {"Kid1", "Leo", "Kid2", "Dottie", "Kid3", "Rosie", "Kid4", "Ava", "Kid5", "Whip", "Kid6", "Mia", "Zest", "Axer2", "Mayor", "Dad"}

-- each rope: from the cradle's rim down to hand height, then level along its haulers
local function ropes(parent, f, sam, drop) -- sam: pose Sam's own rope runs through his hands
	local g = group(parent, "Ropes")
	for li, x in ipairs(P.LANES) do
		if drop and drop[li] then continue end -- slipped: not drawn
		local top = (f * CF(x, LOW[li] and P.FLOOR + 1.5 or P.RIM + 0.6, P.D / 2 + 1.2)).Position
		local mine = sam and math.abs(x - P.SAM.X) < 2
		local knee = P.at(x - 1.05, P.ROPE_Y, P.START - 1)
		local far = mine and P.at(x - 1.3, P.ROPE_Y - 0.1, P.SAM.Z) or P.at(x - 1.05, P.ROPE_Y, P.START + P.ROWS * P.STEP)
		rod(g, top, knee, 0.75, ROPE, Enum.Material.Fabric, "Rope")
		rod(g, knee, far, 0.75, ROPE, Enum.Material.Fabric, "Rope")
		ball(g, 2.4, top, ROPE2, Enum.Material.Fabric, "Knot")
		for z = P.START, mine and P.SAM.Z or P.START + 36, 1.1 do ball(g, 0.82, P.at(x - 1.05, P.ROPE_Y, z), ROPE2, Enum.Material.Fabric, "Twist") end
		if mine then
			-- over the shoulder into the right fist, then hanging: nothing crosses the face
			local r = sam.RightHand.Position
			capsule(g, far, r, 0.55, ROPE, "Grip")
			capsule(g, r, r + V3(-0.15, -2, 0.35), 0.55, ROPE, "Tail")
			for _, seg in ipairs({{far, r}, {r, r + V3(-0.15, -2, 0.35)}}) do -- the twist, so it reads as rope and not a stick
				local along = seg[2] - seg[1]
				for d = 0.1, along.Magnitude, 0.3 do
					local at = seg[1] + along.Unit * d
					rod(g, at - along.Unit * 0.05, at + along.Unit * 0.05, 0.6, ROPE2, Enum.Material.Fabric, "Twist")
				end
			end
		end
	end
end

local function standInFace(m)
	local head
	for _, d in ipairs(m:GetChildren()) do if d:FindFirstChildOfClass("SpecialMesh") then head = d end end
	for _, x in ipairs({-0.3, 0.3}) do
		part(m, V3(0.22, 0.32, 0.1), head.CFrame * CF(x, 0.08, 0.84), C3(24, 18, 16), nil, "Eye")
	end
	part(m, V3(0.5, 0.14, 0.1), head.CFrame * CF(0, -0.36, 0.8), C3(90, 40, 36), nil, "Mouth")
end

local function crowd(root)
	local g = group(root, "Crowd")
	local r = Random.new(5)
	local used = 0
	for li, x in ipairs(P.LANES) do
		for row = 0, P.ROWS - 1 do
			local z = P.START + 2 + row * P.STEP + r:NextNumber(-0.5, 0.5) + (li % 2) * 1.2
			-- keep the first camera's lane clear
			if not (math.abs(x - P.SAM.X) < 4 and z > P.SAM.Z - 4.5 and z < P.SAM.Z + 13) then
				local pose = table.clone(PULL); pose.LeftHip = A(r:NextInteger(14, 44)); pose.RightHip = A(r:NextInteger(-30, -8))
				local m
				if row < P.REAL_ROWS then
					used += 1
					m = K.person(g, LOOKS_OF[(used + li) % #LOOKS_OF + 1], P.at(x, 0, z), 1, pose, row < 8 and (r:NextInteger(0, 1) == 0 and "worried" or "determined") or nil, "Row" .. used)
					K.lighten(m)
				else
					m = K.standIn(g, P.at(x, 0, z), -84, r)
					standInFace(m)
				end
				m:SetAttribute("Lane", li); m:SetAttribute("Row", row)
			end
		end
	end
	return g
end

local function turn(m, yaw)
	local at = CF(m.HumanoidRootPart.Position)
	m:PivotTo(at * A(0, yaw) * at:Inverse() * m:GetPivot())
	return m
end

---------------------------------------------------------------- light and stills
P.restore = B.restore -- call before any save
-- {tilt, lift, light, camera, look-at, fov, baby pose, heroes}
local function stageData(n)
	if n == 1 then -- the opening: Sam hauls, the baby's face and fist hang over the edge
		return {tilt = 9, lift = 0, light = "morning",
			cam = P.SAM + V3(0.3, 5.5, 5.8), look = P.SAM + V3(0, 6.2, 0), fov = 64,
			baby = {head = V3(0, 37, 11), look = V3(0, -0.28, 1), roll = -7, face = "neutral", asleep = true,
				hands = {{V3(-18, 22, 18), 0.8, -35}, {V3(11.5, 24.5, 20.5), 0.55, -45}}},
			heroes = {{"Sam", P.SAM, 0, {Waist = A(-18), Neck = A(14), RightShoulder = A(86, 0, -12), RightElbow = A(106), LeftShoulder = A(44, 0, 34), LeftElbow = A(60),
				LeftHip = A(36), LeftKnee = A(-34), RightHip = A(-24), RightKnee = A(-8)}, "scared"}}}
	elseif n == 2 then -- the whole square and the three hundred
		return {tilt = -6, lift = 0, light = "morning",
			cam = V3(24, 62, 176), look = V3(-3, 16, 22), fov = 54,
			baby = {head = V3(-2, 34, 8), look = V3(0, -0.15, 1), roll = 8, face = "neutral", asleep = true,
				hands = {{V3(-18, 22, 17), 0.8, -30}, {V3(14, 22, 18), 0.8, -30}}},
			heroes = {{"Sam", P.SAM, 0, PULL, "determined"}}}
	elseif n == 3 then -- the fist slams where Sam stood; Mom yanks him clear
		return {tilt = 15, lift = 0, light = "morning",
			cam = V3(-9, 8, 106), look = V3(-0.5, 12.5, 62), fov = 60,
			baby = {head = V3(-7, 34, 12), look = V3(0.25, -0.35, 1), roll = -12, face = "sad", asleep = false,
				hands = {{V3(-19, 23, 17), 0.7, -30}, {V3(3, 5.8, 66), 1, -22, 168, world = true}}},
			heroes = {{"Sam", V3(-7, 0, 78), 20, {Waist = A(16), LeftShoulder = A(70, 0, -30), RightShoulder = A(120, 0, 20), LeftHip = A(34), LeftKnee = A(-50), RightHip = A(-6)}, "shocked"},
				{"Mom", V3(-10.2, 0, 79), 55, {Waist = A(-14), LeftShoulder = A(80), RightShoulder = A(84), LeftElbow = A(14), RightElbow = A(14), LeftHip = A(-20), RightHip = A(26), RightKnee = A(-30)}, "angry"}},
			clear = {Vector2.new(4, 64), 13}, drop = {[4] = true, [5] = true, [6] = true, [7] = true}, slam = V3(3, 0, 65)}
	end
	-- tonight: swung higher than the church, wide awake and delighted
	return {tilt = -13, lift = 52, light = "night",
		cam = V3(12, 21, 182), look = V3(-7, 47, 0), fov = 48,
		baby = {head = V3(0, 39, 10), look = V3(0, -0.35, 1), roll = 9, face = "joy", asleep = false, open = 1, kick = true,
			hands = {{V3(-24, 42, 16), 0, 55, 15}, {V3(24, 40, 16), 0, 55, -15}}},
		heroes = {{"Sam", P.SAM, 0, PULL, "shocked"}}}
end

function P.stage(n)
	local root = workspace.Set.B3R
	local d = stageData(n)
	for _, name in ipairs({"Act", "Heroes"}) do local old = root:FindFirstChild(name); if old then old:Destroy() end end
	local act, heroes = group(root, "Act"), group(root, "Heroes")
	local f = P.frame(d.tilt, d.lift)
	cradle(act, f); sign(act, f); baby(act, f, d.baby)
	bottle(act, CF(P.at(-50, 0, -4)) * A(0, 0, -12))
	for _, h in ipairs(d.heroes) do
		turn(K.person(heroes, h[1], P.at(h[2].X, 0, h[2].Z), 1, h[4], h[5]), h[3])
	end
	for _, x in ipairs(heroes:GetDescendants()) do if x:IsA("BillboardGui") then x:Destroy() end end
	ropes(act, f, n == 1 and heroes.Sam, d.drop)
	if d.slam then
		local r = Random.new(3)
		for i = 1, 26 do
			local a = i * 13.9
			local at = P.at(d.slam.X + math.sin(a) * r:NextNumber(8, 12), r:NextNumber(0.3, 1), d.slam.Z + math.cos(a) * r:NextNumber(6, 10))
			if i % 2 == 0 then
				blob(act, V3(1, 0.7, 1) * r:NextNumber(1.8, 3.4), CF(at), C3(228, 214, 192), nil, "Dust").Transparency = 0.35
			else
				part(act, V3(1.5, 0.5, 1.2) * r:NextNumber(0.6, 1.3), CF(at + V3(0, r:NextNumber(0, 3), 0)) * A(a * 7, a * 3, a), C3(150, 128, 110), Enum.Material.Cobblestone, "Chunk")
			end
		end
		rod(act, P.at(-3, 0.4, d.slam.Z - 18), P.at(-7, 0.4, d.slam.Z + 3), 0.75, ROPE, Enum.Material.Fabric, "Slack")
	end
	-- people under the fist step out of the still
	for _, m in ipairs(root.Crowd:GetChildren()) do
		local away = false
		if d.clear then
			local p = m:GetPivot().Position - P.O
			away = (Vector2.new(p.X, p.Z) - d.clear[1]).Magnitude < d.clear[2] or (p.X < 15 and p.X > -20 and p.Z > P.SAM.Z - 5)
		end
		local was = m:GetAttribute("Away") == true
		if was ~= away then m:PivotTo(m:GetPivot() + V3(0, away and -3000 or 3000, 0)); m:SetAttribute("Away", away) end
	end
	P.windows(d.light == "night")
	B.light(d.light)
	return P.O + d.cam, P.O + d.look, d.fov
end

---------------------------------------------------------------- the state Play starts from (B3RM moves everything from here)
P.REF = V3(0, 300, 0) -- fists, paci and the sitting body are built about this spot and parked until used
P.FIST = 1.25
P.PLAY_REAL_ROWS = 18

-- the cradle's own body, in the cradle frame
local function lieBody(parent, f)
	local g = group(parent, "LieBody")
	local chest = V3(0, 22, 2)
	blob(g, V3(27, 22, 22), f * CF(chest), BLUE, Enum.Material.Fabric, "Body")
	blob(g, V3(24, 15, 22), f * CF(chest + V3(8, -5, -6)), BLUE, Enum.Material.Fabric, "Tummy")
	blob(g, V3(18, 13, 17), f * CF(V3(19, P.FLOOR + 7, -3)), C3(252, 252, 250), Enum.Material.Fabric, "Nappy")
	for i, z in ipairs({-9, 5}) do
		local leg = group(g, "Leg" .. i)
		local a, b = V3(22, P.FLOOR + 6, z * 0.6), V3(30, P.FLOOR + 12, z)
		capsule(leg, (f * CF(a)).Position, (f * CF(b)).Position, 7.5, SKIN, "Leg")
		blob(leg, V3(8, 9.5, 7), f * CF(b + V3(1, 2.5, 0)), SKIN, nil, "Foot")
		leg:SetAttribute("Hip", (f * CF(a)).Position)
	end
	blob(g, V3(15, 9, 2.4), f * CF(0, 23.5, 13.4) * A(-12), CREAM, Enum.Material.Fabric, "Bib")
	blob(g, V3(4, 4, 1), f * CF(0, 22.9, 14.7), C3(232, 84, 80), nil, "Spot")
	return g
end

-- the baby sitting up on the square, built about P.REF = centre of its head, facing +z
local function sitBody(parent)
	local g = group(parent, "SitBody")
	local o = P.O + P.REF
	local function at(x, y, z) return o + V3(x, y, z) end
	blob(g, V3(24, 22, 19), CF(at(0, -15, -7)), BLUE, Enum.Material.Fabric, "Body")
	blob(g, V3(19, 12, 18), CF(at(0, -23, -6)), C3(252, 252, 250), Enum.Material.Fabric, "Nappy")
	for _, x in ipairs({-1, 1}) do
		capsule(g, at(x * 7, -23, -3), at(x * 13, -24, 13), 8.5, SKIN, "Leg")
		blob(g, V3(8, 10, 7), CF(at(x * 13.5, -22, 17)), SKIN, nil, "Foot")
	end
	blob(g, V3(14, 8, 2.4), CF(at(0, -12.5, 3)) * A(-8), CREAM, Enum.Material.Fabric, "Bib")
	blob(g, V3(3.6, 3.6, 1), CF(at(0, -13, 4.3)), C3(232, 84, 80), nil, "Spot")
	return g
end

-- townspeople heaped inside the cradle, upper halves over the rim
local function pile(parent, name, f, seed, count, keep)
	local g = group(parent, name)
	local r = Random.new(seed)
	local n = 0
	while n < count do
		local x, z = r:NextNumber(-31, 31), r:NextNumber(-12, 13.5)
		if keep(x, z) then
			n += 1
			local front = z > 8
			local y = front and r:NextNumber(18.2, 20.4) or r:NextNumber(17, 21.5)
			local up = r:NextNumber(100, 165)
			local pose = {LeftShoulder = A(up, 0, -r:NextInteger(5, 40)), RightShoulder = A(up, 0, r:NextInteger(5, 40)), LeftElbow = A(r:NextInteger(0, 40)), RightElbow = A(r:NextInteger(0, 40)), Neck = A(r:NextInteger(-12, 12))}
			local m = K.person(g, LOOKS_OF[(n + seed) % #LOOKS_OF + 1], (f * CF(x, y, z)).Position, 1, pose, n % 2 == 0 and "shocked" or "scared", "Pile" .. n)
			K.lighten(m)
			local at = CF(m.HumanoidRootPart.Position)
			m:PivotTo(at * A(r:NextInteger(-18, 18), r:NextInteger(-35, 35), r:NextInteger(-25, 25)) * at:Inverse() * m:GetPivot())
			for _, d in ipairs(m:GetDescendants()) do if d:IsA("BillboardGui") then d:Destroy() end end
		end
	end
end

function P.play()
	local root = workspace.Set.B3R
	local rows = P.REAL_ROWS; P.REAL_ROWS = P.PLAY_REAL_ROWS
	local old = root:FindFirstChild("Crowd"); if old then old:Destroy() end
	crowd(root)
	P.REAL_ROWS = rows
	for _, name in ipairs({"Act", "Heroes"}) do local o = root:FindFirstChild(name); if o then o:Destroy() end end
	local act, heroes = group(root, "Act"), group(root, "Heroes")
	local f = P.frame(0, 0)
	cradle(act, f); sign(act, f); lieBody(act, f)
	local hp = (f * CF(0, 37, 11)).Position
	head(act, CF(hp) * A(0, 180)) -- looks toward +z
	pacifier(act, CF(hp) * A(0, 180))
	sitBody(act)
	for _, side in ipairs({"L", "R"}) do
		for _, v in ipairs({{"Open", 0.15}, {"Shut", 1}}) do
			fist(act, CF(P.O + P.REF), P.FIST, v[2]).Name = "Fist" .. side .. v[1]
		end
	end
	-- PileA leaves room for the baby (lines 12-13); PileB fills that room once he has climbed out
	local function tummy(x, z) return x > 8 and x < 24 and z > -9 and z < 11 end
	pile(act, "PileA", f, 21, 56, function(x, z) return math.abs(x) > 14 and not tummy(x, z) and not (x < -15 and z > 8) end)
	pile(act, "PileB", f, 22, 24, function(x, z) return math.abs(x) <= 14 and not tummy(x, z) and not (math.abs(x) < 8 and z > 9) end)
	bottle(act, CF(P.at(-50, 0, -4)) * A(0, 0, -12))
	for _, h in ipairs({{"Sam", V3(0, 0, 68)}, {"Mom", V3(-6, 0, 70)}, {"Juno", V3(5, 0, 66)}, {"Grandpa", V3(39, 0, 31)}}) do
		K.person(heroes, h[1], P.at(h[2].X, h[2].Y, h[2].Z), 1, {}, nil)
	end
	for _, x in ipairs(root:GetDescendants()) do if x:IsA("BillboardGui") then x:Destroy() end end
	P.windows(false)
	return #root:GetDescendants()
end

function P.build()
	rng = Random.new(7)
	local set = workspace.Set
	local old = set:FindFirstChild("B3R"); if old then old:Destroy() end
	local root = group(set, "B3R")
	town(root); crowd(root)
	for _, x in ipairs(root.Crowd:GetDescendants()) do if x:IsA("BillboardGui") then x:Destroy() end end
	P.stage(1)
	return #root:GetDescendants()
end
return P
