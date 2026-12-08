-- B3 "Keep Climbing" world (look test 2026-12-09). Edit mode: require(mod:Clone()).build() -> workspace.Set.B3C
-- Stair coords: z = studs along the stair (up is +z), x = across, step i covers z = i*RUN..(i+1)*RUN with its top at i*RISE.
-- Needs ReplicatedStorage.B3P (shared helpers, sign, lighting) and ServerStorage.B3Assets (b3_assets_insert.lua).
local V3, C3, CF, rad = Vector3.new, Color3.fromRGB, CFrame.new, math.rad
local RS = game:GetService("ReplicatedStorage")
local B = require(RS.B3P:Clone())
local K = B.kit
local part, blob, group, asset = K.part, K.blob, K.group, K.asset
local function A(x, y, z) return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0)) end
local P = {}
P.O = V3(5000, 200, 6000)
P.RUN, P.RISE, P.N, P.W = 3.2, 1.6, 130, 40
local RUN, RISE, N, W = P.RUN, P.RISE, P.N, P.W
function P.at(x, y, z) return P.O + V3(x, y, z) end
-- ground point on the middle of step i
function P.on(i, x, dz) return P.at(x, i * RISE, (i + 0.5) * RUN + (dz or 0)) end
local rng

local IRON, DARK, RUST = C3(74, 70, 78), C3(38, 34, 40), C3(116, 66, 44)
local FIRE, EMBER = C3(255, 96, 18), C3(255, 40, 10)

local function glow(parent, pos, color, range, bright)
	local a = part(parent, V3(1, 1, 1), CF(pos), color, nil, "Glow"); a.Transparency = 1; a.CanQuery = false
	local l = Instance.new("PointLight"); l.Color = color; l.Range = range; l.Brightness = bright; l.Parent = a
end

local function stair(root)
	local g = group(root, "Steps")
	for i = 0, N do
		local m = group(g, "Step"); m:SetAttribute("I", i)
		local top = i * RISE
		part(m, V3(W, 3, RUN), CF(P.at(0, top - 1.5, (i + 0.5) * RUN)), i % 2 == 0 and C3(138, 128, 124) or C3(122, 114, 112), Enum.Material.Slate, "Tread")
		part(m, V3(W, 0.35, 0.45), CF(P.at(0, top - 0.1, i * RUN + 0.2)), C3(214, 190, 150), Enum.Material.Metal, "Nose")
	end
	local fixed = group(root, "Rails")
	local guard = group(root, "Guard") -- meadow side rail: gone in the clear look
	local slope = math.atan(RISE / RUN)
	local len = N * math.sqrt(RUN ^ 2 + RISE ^ 2)
	for _, side in ipairs({-1, 1}) do
		local mid = CF(P.at(side * (W / 2 + 1), N * RISE / 2, N * RUN / 2)) * CFrame.Angles(-slope, 0, 0)
		part(side == 1 and guard or fixed, V3(2, 4, len), mid * CF(0, -1.4, 0), IRON, Enum.Material.CorrodedMetal, "Stringer")
		local rails = side == 1 and guard or fixed
		part(rails, V3(0.6, 0.6, len), mid * CF(0, 4.2, 0), DARK, Enum.Material.Metal, "Rail")
		for i = 0, N, 4 do part(rails, V3(0.7, 4.6, 0.7), CF(P.on(i, side * (W / 2 + 1)) + V3(0, 2.2, 0)), DARK, Enum.Material.Metal, "Post") end
		part(fixed, V3(14, 160, len), mid * CF(side * 9, -84, 0), C3(52, 44, 46), Enum.Material.Rock, "Under")
	end
end

-- one toothed wheel standing across the stair's foot, facing uphill. Spins about its own Z (the "Axle" is the PrimaryPart).
local function wheel(parent, name, center, r)
	local m = group(parent, name)
	local face = CF(center)
	local function cyl(d, t, z, color, mat, n)
		local c = part(m, V3(t, d, d), face * CF(0, 0, z) * A(0, 90, 0), color, mat, n); c.Shape = Enum.PartType.Cylinder
		return c
	end
	m.PrimaryPart = cyl(2, 3, 0, DARK, Enum.Material.Metal, "Axle")
	cyl(r * 2, 3, 0, IRON, Enum.Material.CorrodedMetal, "Disc")
	cyl(r * 1.62, 0.6, 1.6, DARK, Enum.Material.Metal, "Inner")
	for k = 0, 13 do -- chunky iron teeth
		local at = face * A(0, 0, k * 360 / 14)
		part(m, V3(r * 0.24, r * 0.26, 3), at * CF(0, r * 1.06, 0), IRON, Enum.Material.CorrodedMetal, "Tooth")
		local tip = part(m, V3(r * 0.17, r * 0.17, 2.9), at * CF(0, r * 1.19, 0) * A(0, 0, 45), C3(178, 170, 168), Enum.Material.Metal, "Tip")
		tip.CanQuery = false
	end
	for k = 0, 5 do part(m, V3(r * 0.14, r * 1.5, 0.7), face * A(0, 0, k * 30) * CF(0, 0, 2), RUST, Enum.Material.CorrodedMetal, "Spoke") end
	for k = 0, 11 do
		local b = part(m, V3(r * 0.07, r * 0.07, r * 0.07), face * A(0, 0, k * 30) * CF(0, r * 0.88, 2.1), C3(190, 176, 160), Enum.Material.Metal, "Rivet")
		b.Shape = Enum.PartType.Ball
	end
	cyl(r * 0.56, 1.4, 2.4, DARK, Enum.Material.Metal, "Hub")
	cyl(r * 0.4, 0.6, 3.2, FIRE, Enum.Material.Neon, "Ember")
	cyl(r * 0.12, 0.4, 3.7, DARK, Enum.Material.Metal, "Pin")
	return m
end

local function machine(root)
	local g = group(root, "Machine")
	P.R = 11.2
	wheel(g, "WheelL", P.at(11.8, 15, -9), P.R)
	wheel(g, "WheelR", P.at(-11.8, 15, -9), P.R).PrimaryPart.Parent:PivotTo(CF(P.at(-11.8, 15, -9)) * A(0, 0, 13) * A(0, 90, 0)) -- half a tooth out of step with the left one
	-- the furnace mouth under the last step, and the iron teeth the steps slide into
	part(g, V3(W + 4, 18, 1), CF(P.at(0, -6, -12)), C3(196, 44, 8), Enum.Material.Neon, "Furnace")
	for x = -18, 18, 4 do part(g, V3(1.1, 20, 0.8), CF(P.at(x, -5, -11)), DARK, Enum.Material.CorrodedMetal, "Bar") end
	for _, y in ipairs({-1, 3.6}) do part(g, V3(W + 4, 1, 1), CF(P.at(0, y, -10.8)), DARK, Enum.Material.CorrodedMetal, "Bar") end
	part(g, V3(W + 6, 5, 7), CF(P.at(0, -16, -4)), DARK, Enum.Material.CorrodedMetal, "Sill")
	local roller = group(g, "Roller")
	local drum = part(roller, V3(W, 4.6, 4.6), CF(P.at(0, -0.6, -2.6)), DARK, Enum.Material.CorrodedMetal, "Drum"); drum.Shape = Enum.PartType.Cylinder
	roller.PrimaryPart = drum
	for x = -W / 2 + 1.5, W / 2 - 1.5, 2.9 do
		for k = 0, 5 do
			local base = drum.CFrame * CF(x, 0, 0) * A(k * 60 + (x % 2) * 20) * CF(0, 3.2, 0)
			for _, half in ipairs({0, 180}) do -- two wedges back to back = one pointed fang
				local w = Instance.new("WedgePart"); w.Anchored = true; w.CanCollide = false; w.CanQuery = false; w.Size = V3(1.1, 2.2, 0.75)
				w.Color = C3(220, 210, 196); w.Material = Enum.Material.Metal; w.Name = "Fang"; w.CFrame = base * A(0, 90 + half) * CF(0, 0, -0.375); w.Parent = roller
			end
		end
	end
	for _, x in ipairs({-12, 0, 12}) do glow(g, P.at(x, 2, -3), FIRE, 34, 2.4) end
	for _, side in ipairs({-1, 1}) do
		part(g, V3(8, 44, 10), CF(P.at(side * 31, 4, -9)), DARK, Enum.Material.CorrodedMetal, "Tower")
		part(g, V3(5, 26, 5), CF(P.at(side * 31, 38, -9)), IRON, Enum.Material.CorrodedMetal, "Chimney")
		glow(g, P.at(side * 31, 53, -9), EMBER, 18, 3)
	end
end

local SMOKE_TEX = "rbxasset://textures/particles/smoke_main.dds"
local function puffs(parent, pos, size, rate, life, color, alpha, speed, name)
	local a = part(parent, V3(size.X, size.Y, size.Z), CF(pos), color, nil, name or "Smoker"); a.Transparency = 1; a.CanQuery = false
	local e = Instance.new("ParticleEmitter")
	e.Texture = SMOKE_TEX; e.Color = ColorSequence.new(color); e.LightInfluence = 0.6
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 7), NumberSequenceKeypoint.new(1, 17)})
	e.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, alpha), NumberSequenceKeypoint.new(0.75, alpha + 0.1), NumberSequenceKeypoint.new(1, 1)})
	e.Rate = rate; e.Lifetime = NumberRange.new(life); e.Speed = NumberRange.new(speed); e.Rotation = NumberRange.new(0, 360); e.RotSpeed = NumberRange.new(-12, 12)
	e.EmissionDirection = Enum.NormalId.Top; e.Shape = Enum.ParticleEmitterShape.Box; e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	e.Parent = a
	return a
end

local function smoke(root)
	local g = group(root, "Smoke")
	for _, x in ipairs({-27, -14, 14, 27}) do puffs(g, P.at(x, 16, -14), V3(4, 4, 4), 5, 7, C3(70, 58, 60), 0.35, 5) end -- pouring off the wheels
	for _, x in ipairs({-5, 5}) do puffs(g, P.at(x, 12, -7), V3(3, 2, 1), 3, 5, C3(96, 82, 82), 0.55, 4) end -- up the gap between them
	for i = 0, N, 7 do
		for _, side in ipairs({-1, 1}) do puffs(g, P.on(i, side * 31) + V3(0, 2, 0), V3(8, 6, 20), 2.2, 8, C3(112, 102, 100), 0.3, 1.2) end
	end
	for i = 56, N, 8 do puffs(g, P.on(i, 0) + V3(0, 20, 0), V3(44, 8, 20), 2.5, 8, C3(128, 118, 114), 0.35, 1) end
end

local function meadow(root)
	local g = group(root, "Meadow")
	local slope = math.atan(RISE / RUN)
	local len = N * math.sqrt(RUN ^ 2 + RISE ^ 2)
	for _, side in ipairs({-1, 1}) do
		local function strip(from, to, color, mat, name)
			local mid = CF(P.at(side * (W / 2 + 62), (from + to) / 2 * RISE, (from + to) / 2 * RUN)) * CFrame.Angles(-slope, 0, 0)
			part(g, V3(120, 6, len * (to - from) / N), mid * CF(0, -3.4, 0), color, mat, name)
		end
		strip(0, 78, C3(98, 168, 66), Enum.Material.Grass, "Grass")
		strip(78, N, C3(112, 104, 100), Enum.Material.Rock, "Bare")
		for _ = 1, 260 do
			local i, x = rng:NextInteger(2, 70), side * (W / 2 + 3 + rng:NextNumber() ^ 2 * 60)
			local f = part(g, V3(0.7, 0.7, 0.7), CF(P.on(i, x) + V3(0, 0.6, 0)), ({C3(255, 230, 70), C3(255, 255, 255), C3(240, 90, 130), C3(120, 150, 255)})[rng:NextInteger(1, 4)], nil, "Flower")
			f.Shape = Enum.PartType.Ball; f.CastShadow = false
		end
		for _ = 1, 45 do
			local i = rng:NextInteger(0, 72)
			asset(g, rng:NextInteger(0, 1) == 0 and "N2" or "N3", rng:NextInteger(9, 16), P.on(i, side * (W / 2 + rng:NextInteger(14, 100))), rng:NextInteger(0, 359), 1.5)
		end
	end
	part(g, V3(1800, 4, 1800), CF(P.at(0, -70, 200)), C3(104, 160, 74), Enum.Material.Grass, "Plain")
	return g
end

local function backdrop(root)
	local g = group(root, "Far")
	for _, v in ipairs({{330, -40, 80, 340}, {-340, -30, 140, 380}, {380, 20, 420, 460}, {-400, 30, 470, 500}, {160, -150, -420, 340}, {-210, -150, -380, 380}, {0, 60, 800, 520}}) do
		asset(g, "R1", v[4], P.at(v[1], v[2], v[3]), rng:NextInteger(0, 359))
	end
	for _ = 1, 14 do
		asset(g, "N25", rng:NextInteger(60, 130), P.at(rng:NextInteger(-450, 450), rng:NextInteger(180, 340), rng:NextInteger(-300, 800)), rng:NextInteger(0, 359))
	end
end

-- climbing: one knee up, arms swinging
local function climb(lead)
	local a, b = lead and "Left" or "Right", lead and "Right" or "Left"
	return {Waist = A(-10), Neck = A(8), [a .. "Hip"] = A(52), [a .. "Knee"] = A(-64), [b .. "Hip"] = A(-8),
		[a .. "Shoulder"] = A(-22), [b .. "Shoulder"] = A(46), LeftElbow = A(30), RightElbow = A(30)}
end
local SIT = {LeftHip = A(88, 0, 4), RightHip = A(88, 0, -4), LeftKnee = A(-74), RightKnee = A(-74), LeftShoulder = A(24), RightShoulder = A(24), LeftElbow = A(40), RightElbow = A(40)}
local LOOKS_OF = {"Kid1", "Leo", "Kid2", "Dottie", "Kid3", "Rosie", "Kid4", "Ava", "Kid5", "Whip", "Kid6", "Mia", "Zest", "Axer2", "Mayor", "Juno"}
P.REAL_ROWS = 30
P.PLAY_ROWS = 20 -- real avatars in Play (frame rate); stills use REAL_ROWS
P.HERO = 7 -- the step Sam is on
P.OPEN = 4 -- Sam's step in the video's first shot (low enough that the roller shows behind him)

local function crowd(root, sitting, clear, edge, lane)
	local old = root:FindFirstChild("Crew"); if old then old:Destroy() end
	local g = group(root, "Crew")
	local r = Random.new(11)
	local used = 0
	-- sitting drops the root by about a leg
	local function ground(i, x, dz) return P.on(i, x, dz) - V3(0, sitting == true and 1.7 or 0, 0) end
	for row = 3, 48 do
		for col = -5, 5 do
			local x = col * 3.5 + r:NextNumber(-0.8, 0.8) + (row % 2) * 1.1
			-- clear lane around the heroes and the first camera
			if not (row >= P.HERO - 2 and row <= P.HERO + 6 and math.abs(x) < 5.5) and not (clear and row < 11 and math.abs(x) < 11) and not (edge and row >= P.HERO - 2 and row <= P.HERO + 9 and x > 0)
				and not (lane and (row < 10 or row <= lane and math.abs(x) < 6)) and r:NextNumber() > (row < 6 and 0.55 or 0.22) then -- Play: the foot of the stair is the stage
				local pose = sitting == "stand" and {Waist = A(-8), Neck = A(6), LeftShoulder = A(14), RightShoulder = A(14), LeftElbow = A(30), RightElbow = A(30)}
					or sitting and SIT or climb(r:NextInteger(0, 1) == 0)
				if row <= P.HERO + P.REAL_ROWS then
					used += 1
					local name = LOOKS_OF[used % #LOOKS_OF + 1]
					if workspace.Cast:FindFirstChild(name) then
						local m = K.person(g, name, ground(row, x), 1, pose, nil, "Row" .. used)
						K.lighten(m); m:SetAttribute("Row", row)
					end
				else
					K.standIn(g, ground(row, x), sitting and -30 or r:NextInteger(-50, 20), r):SetAttribute("Row", row)
				end
			end
		end
	end
	return g
end

-- turn a posed person about their own root
local function turn(m, yaw)
	local at = CF(m.HumanoidRootPart.Position)
	m:PivotTo(at * A(0, yaw) * at:Inverse() * m:GetPivot())
end

local function heroes(root, scene)
	local g = root.Crew
	local H = P.HERO
	if scene == "open" then
		K.person(g, "Sam", P.on(H, 0), 1, climb(true), "scared")
		K.person(g, "Mom", P.on(H - 1, -3.8), 1, climb(false), "worried")
		K.person(g, "Grandpa", P.on(H - 2, 4.4), 1, climb(true), "worried")
	elseif scene == "teeth" then
		turn(K.person(g, "Grandpa", P.on(1, 0.2, -0.6) - V3(0, 1.7, 0), 1, SIT, "scared"), 10)
		turn(K.person(g, "Mom", P.on(1, -3.2, 0.4), 1, {Waist = A(-18), Neck = A(22), LeftShoulder = A(80), RightShoulder = A(80), LeftHip = A(30), LeftKnee = A(-40)}, "angry"), 55)
		turn(K.person(g, "Sam", P.on(3, 1.5, 1), 1, {Waist = A(-8), LeftShoulder = A(30, 0, -30), RightShoulder = A(30, 0, 30)}, "shocked"), -28)
	else
		local drop = V3(0, 1.7, 0)
		turn(K.person(g, "Sam", P.on(H, 15) - drop, 1, SIT, "grin"), -62)
		turn(K.person(g, "Mom", P.on(H + 1, 16) - drop, 1, SIT, "grin"), -76)
		turn(K.person(g, "Grandpa", P.on(H - 1, 16.5) - drop, 1, SIT, "grin"), -46)
	end
end

P.LOOKS = {
	furnace = {clock = 17.8, bright = 1.6, exp = 0.28, amb = {142, 114, 114}, out = {170, 142, 138}, atm = {0.46, 0.1, {128, 104, 98}, {92, 52, 40}, 2.4}, cc = {0.2, 0.05, {255, 232, 220}}, clouds = 0.9, cloud = {120, 100, 96}},
	meadow = {clock = 10.2, bright = 2.8, exp = 0, amb = {128, 132, 140}, out = {156, 160, 170}, atm = {0.26, 0.25, {200, 224, 248}, {150, 178, 216}, 1.2}, cc = {0.14, 0.26, {255, 251, 242}}, clouds = 0.5, cloud = {255, 255, 255}},
}
for k, v in pairs(P.LOOKS) do B.LOOKS[k] = v end
P.light, P.restore = B.light, B.restore -- restore() before any save

-- smoke and meadow swap places: the one not showing is parked far below (never destroyed)
local function park(m, away)
	local was = m:GetAttribute("Away") == true
	if was ~= away then m:PivotTo(m:GetPivot() + V3(0, away and -3000 or 3000, 0)); m:SetAttribute("Away", away) end
end

-- stills: {scene, camera, look-at, vertical fov, light}
function P.shot(n)
	local H = P.HERO
	local head = P.on(P.OPEN, 0) + V3(0, 4.6, 0)
	if n == 1 then return "open", head + V3(0, 1.75, 6.0), head + V3(0, 0.6, 0), 46, "furnace" end
	if n == 2 then return "open", P.on(34, 7) + V3(0, 20, 0), P.at(-1, 6, 4), 56, "furnace" end
	if n == 3 then return "teeth", P.on(6, -1) + V3(0, 6, 0), P.at(0.4, 4, 1), 52, "furnace" end
	return "meadow", P.on(H, 2.5) + V3(0, 9, 1.5), P.on(H, 19) + V3(0, 3.2, 0), 62, "meadow"
end

-- set up still n: crowd, smoke or meadow, light. Returns camera position, look-at, fov
function P.stage(n)
	local root = workspace.Set.B3C
	local scene, cam, look, fov, light = P.shot(n)
	crowd(root, scene == "meadow", scene == "teeth", scene == "meadow"); heroes(root, scene)
	for _, d in ipairs(root.Crew:GetDescendants()) do if d:IsA("BillboardGui") then d:Destroy() end end -- old name tags
	park(root.Smoke, scene == "meadow"); park(root.Guard, scene == "meadow"); park(root.Meadow, scene ~= "meadow"); park(root.Far, scene ~= "meadow")
	park(root.Sign, n ~= 1) -- opening only
	P.light(light)
	return cam, look, fov
end

-- the state Play starts from: B3S moves everything from here. Standing figures, so its leg bits are simple.
function P.play()
	local root = workspace.Set.B3C
	local keep = P.REAL_ROWS; P.REAL_ROWS = P.PLAY_ROWS
	crowd(root, "stand", false, false, 13)
	P.REAL_ROWS = keep
	for _, name in ipairs({"Sam", "Mom", "Grandpa"}) do
		K.person(root.Crew, name, P.on(P.HERO, name == "Mom" and -3.8 or name == "Grandpa" and 4.4 or 0), 1, {}, "neutral")
	end
	for _, d in ipairs(root.Crew:GetDescendants()) do if d:IsA("BillboardGui") then d:Destroy() end end
	park(root.Smoke, false); park(root.Guard, false); park(root.Meadow, true); park(root.Far, true); park(root.Sign, false)
	P.light("furnace")
	return #root:GetDescendants()
end

-- c = 0 smoke and furnace .. 1 clear meadow
function P.mix(c)
	local a, b = P.LOOKS.furnace, P.LOOKS.meadow
	local function l(x, y)
		if type(x) == "number" then return x + (y - x) * c end
		local o = {}; for i, v in ipairs(x) do o[i] = l(v, y[i]) end; return o
	end
	local m = {}; for k, v in pairs(a) do m[k] = l(v, b[k]) end
	B.LOOKS.mix = m
	P.light("mix")
end

function P.build()
	rng = Random.new(7)
	local set = workspace.Set
	local old = set:FindFirstChild("B3C"); if old then old:Destroy() end
	local root = group(set, "B3C")
	stair(root); machine(root); smoke(root); meadow(root); backdrop(root)
	local _, cam, look = P.shot(1)
	K.board(root, CF((CFrame.lookAt(cam, look) * CF(0, 2.35, -9.6)).Position) * A(0, 180), "KEEP\nCLIMBING") -- front face toward the camera
	P.stage(1)
	return #root:GetDescendants()
end
return P
