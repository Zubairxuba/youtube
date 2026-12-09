-- B3 "Keep Pulling" world (look test 2026-12-10). Edit mode: require(mod:Clone()).build() -> workspace.Set.B3U
-- Reuses the B3P road, trees and rocks (Set.B3P.Land/Far); build() deletes B3P's Stone/Crew/Town. B3P.build() brings them back.
-- Road coords as B3P: s = studs up the slope, x = across, h = studs above the road. The crowd stands UPHILL and hauls the sun up.
local V3, C3, CF, rad = Vector3.new, Color3.fromRGB, CFrame.new, math.rad
local RS = game:GetService("ReplicatedStorage")
local B = require(RS.B3P:Clone())
local K = B.kit
local U = {S = 230, R = 28, SQ = 400, ROWS = 12, CUTF = 0.93, S_END = 352}
U.KNOT = U.S + U.R + 34
local rng
local function A(x, y, z) return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0)) end
local function rod(parent, a, b, d, color, mat, name)
	local p = K.part(parent, V3((b - a).Magnitude, d, d), CFrame.lookAt((a + b) / 2, b) * A(0, 90, 0), color, mat, name)
	p.Shape = Enum.PartType.Cylinder
	return p
end
local ROPE = C3(196, 160, 98)
local function rope(parent, a, b, d, name) return rod(parent, a, b, d, ROPE, Enum.Material.Fabric, name or "Rope") end

---------------------------------------------------------------- the sun: a ball with a face on its uphill side
local EMBER = {C3(255, 132, 26), C3(255, 108, 18), C3(244, 88, 14), C3(255, 150, 40), C3(222, 66, 10)}
local function sun(root)
	local g = K.group(root, "Sun")
	local R, c = U.R, B.at(U.S, 0, U.R)
	local basis = CFrame.lookAt(c, c + (B.at(1, 0, 0) - B.at(0, 0, 0))) -- -Z = uphill, toward the crowd
	local body = K.part(g, V3(R * 2, R * 2, R * 2), CF(c), C3(255, 96, 14), Enum.Material.Neon, "SunBody"); body.Shape = Enum.PartType.Ball
	local halo = K.part(g, V3(R * 2.5, R * 2.5, R * 2.5), CF(c), C3(255, 120, 40), Enum.Material.SmoothPlastic, "Halo"); halo.Shape = Enum.PartType.Ball
	halo.Transparency = 0.88; halo.CanQuery = false; halo.CastShadow = false
	local L = Instance.new("PointLight"); L.Color = C3(255, 190, 110); L.Range = 160; L.Brightness = 2.2; L.Parent = body
	local function dirOf(a, e) return basis:VectorToWorldSpace(V3(math.sin(rad(a)) * math.cos(rad(e)), math.sin(rad(e)), -math.cos(rad(a)) * math.cos(rad(e)))) end
	-- a frame on the sphere at azimuth a (right of the face), elevation e (degrees), front (-Z) along the surface normal
	local function at(a, e, sink)
		local out = dirOf(a, e)
		local pos = c + out * (R - (sink or 0))
		return CFrame.lookAt(pos, pos + out)
	end
	-- plasma: patches of hotter and cooler surface, a few dark sunspots, none on the face
	for i = 1, 170 do
		local a, e = rng:NextNumber(-180, 180), math.deg(math.asin(rng:NextNumber(-0.95, 0.95)))
		if not (math.abs(a) < 52 and math.abs(e) < 50) then
			local w = rng:NextNumber(6, 13)
			local spot = i % 34 == 0
			local f = at(a, e, 0.1)
			K.blob(g, V3(w, w * rng:NextNumber(0.7, 1), 1.4), f * A(0, 0, rng:NextInteger(0, 180)), spot and C3(84, 22, 8) or EMBER[rng:NextInteger(1, #EMBER)], spot and Enum.Material.SmoothPlastic or Enum.Material.Neon, spot and "Sunspot" or "Plasma").CastShadow = false
		end
	end
	-- the face: deep sockets, white-hot eyes with slit pupils, a heavy angry brow, a cavity of fangs
	for _, side in ipairs({-1, 1}) do
		local f = at(side * 25, 15, 0.6)
		K.blob(g, V3(12.4, 13.2, 3.4), f, C3(54, 14, 8), Enum.Material.Slate, "Socket")
		K.blob(g, V3(8.2, 8.6, 2.4), f * CF(0, -0.2, -1.0), C3(255, 246, 200), Enum.Material.Neon, "Eye")
		K.blob(g, V3(1.7, 7.2, 1.2), f * CF(-side * 0.5, -0.2, -2.0), C3(18, 6, 4), nil, "Pupil")
		K.blob(g, V3(15, 5.4, 4.6), f * CF(-side * 0.4, 6.2, -0.4) * A(0, 0, side * 24), C3(86, 22, 10), Enum.Material.Slate, "Brow") -- inner end low: angry
		K.blob(g, V3(8, 3, 3), f * CF(side * 3.2, 8.6, -0.9) * A(0, 0, side * 24), C3(120, 34, 12), Enum.Material.Slate, "BrowTop")
	end
	for i = -6, 6 do
		local a = i * 6
		local e = -22 + 8 * (i / 6) ^ 2
		K.blob(g, V3(5.2, 6.4 - math.abs(i) * 0.15, 2.2), at(a, e, 0.5) * A(0, 0, -i * 4), C3(30, 4, 4), Enum.Material.SmoothPlastic, "Mouth")
		K.blob(g, V3(3.6, 3.2, 1.4), at(a, e, -0.1), C3(255, 74, 14), Enum.Material.Neon, "MouthGlow")
		if i % 2 ~= 0 or math.abs(i) < 2 then -- fangs: long ovals, upper ones down, lower ones up
			K.blob(g, V3(2.1, 5.6 - math.abs(i) * 0.25, 1.7), at(a, e + 3.6, -0.5), C3(250, 226, 176), Enum.Material.SmoothPlastic, "Fang")
			K.blob(g, V3(2.0, 4.6 - math.abs(i) * 0.2, 1.6), at(a + 3, e - 3.8, -0.5), C3(250, 226, 176), Enum.Material.SmoothPlastic, "FangLow")
		end
	end
	-- licks of fire round the rim, each leaning a little to one side, and six arching prominences
	for i = 0, 27 do
		local t = rad(i * 360 / 28 + rng:NextNumber(-4, 4))
		local rim = basis:VectorToWorldSpace(V3(math.cos(t), math.sin(t), 0.12))
		local tang = basis:VectorToWorldSpace(V3(-math.sin(t), math.cos(t), 0))
		local out = (rim + tang * rng:NextNumber(-0.4, 0.4)).Unit
		local len = rng:NextNumber(12, 28)
		local pos = c + out * (R + len * 0.35)
		K.blob(g, V3(rng:NextNumber(3.6, 6.4), rng:NextNumber(3.6, 6.4), len), CFrame.lookAt(pos, pos + out), (i % 3 == 0) and C3(255, 190, 56) or ((i % 3 == 1) and C3(255, 130, 20) or C3(240, 58, 10)), Enum.Material.Neon, "Flame").CastShadow = false
	end
	for i = 0, 5 do
		local t = rad(i * 60 + 20)
		local rim = basis:VectorToWorldSpace(V3(math.cos(t), math.sin(t), 0.1))
		local tang = basis:VectorToWorldSpace(V3(-math.sin(t), math.cos(t), 0))
		for j = 0, 14 do
			local ph = j / 14 * math.pi
			local pos = c + rim * (R + 1 + math.sin(ph) * 12) + tang * (math.cos(ph) * 10)
			K.blob(g, V3(4.6, 4.6, 4.6), CF(pos), C3(255, 140, 30), Enum.Material.Neon, "Prominence").CastShadow = false
		end
	end
	-- the rope is tied round the brow: a ring of short rods at elevation 52, and a tail to the knot
	local ring = {}
	for i = 0, 15 do ring[i] = c + dirOf(i * 22.5, 52) * (R + 0.5) end
	for i = 0, 15 do rope(g, ring[i], ring[(i + 1) % 16], 1.4) end
	return g, ring[0]
end

---------------------------------------------------------------- ropes, knot, sign
local LANES = {-7.4, 0, 7.4}
local function ropes(root, tie)
	local g = K.group(root, "Ropes")
	local knot = B.at(U.KNOT, 0, 4.4)
	local cut = tie:Lerp(knot, U.CUTF)
	rope(g, tie, cut, 2.2, "MainA") -- the sun's piece and the crowd's piece: the axe parts them (B3UM resizes both every frame)
	rope(g, cut, knot, 2.2, "MainB")
	K.blob(g, V3(4.6, 4.6, 4.6), CF(knot), ROPE, Enum.Material.Fabric, "Knot")
	for _, x in ipairs(LANES) do
		local a = B.at(U.KNOT + 7, x, 4.4)
		rope(g, knot, a, 1.0, "Lane")
		rope(g, a, B.at(U.KNOT + 7 + U.ROWS * 4.3, x, 4.4), 1.0, "Lane")
	end
	return g
end

local HAUL = {Waist = A(10), Neck = A(-8), LeftShoulder = A(58, 0, -10), RightShoulder = A(58, 0, 10), LeftElbow = A(26), RightElbow = A(26),
	LeftHip = A(-14), RightHip = A(18), LeftKnee = A(26)}
-- a stand-in faces uphill (+z); turn it half round about its own feet to face the sun
local function faceDown(m, pos)
	local rot = CF(pos) * A(0, 180, 0) * CF(pos):Inverse()
	for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then d.CFrame = rot * d.CFrame end end
end
local function crowd(root, rows, real)
	local g = K.group(root, "Crowd")
	local names = {"Kid1", "Leo", "Kid2", "Mom", "Kid3", "Dottie", "Kid4", "Rosie", "Kid5", "Ava", "Kid6", "Whip", "Mia", "Zest", "Axer2", "Mayor"}
	local used = 0
	for r = 1, rows do
		for li, lx in ipairs(LANES) do
			for _, side in ipairs({-1.9, 1.9}) do
				local s = U.KNOT + 8 + (r - 1) * 4.3 + rng:NextNumber(-0.7, 0.7)
				local ground = B.at(s, lx + side + rng:NextNumber(-0.3, 0.3), 0)
				local free = not (r == 1 and li == 2 and side > 0) and not (r == 1 and li == 1 and side > 0) -- Sam's and Dad's places
				if free and rng:NextNumber() > 0.05 then
					local name = r <= real and names[used % #names + 1]
					if name and workspace.Cast:FindFirstChild(name) then
						used += 1
						local pose = table.clone(HAUL); pose.LeftHip = A(rng:NextInteger(-20, 10)); pose.RightHip = A(rng:NextInteger(0, 28))
						K.lighten(K.person(g, name, ground, -1, pose, nil, "Row" .. used))
					else
						local m = K.standIn(g, ground, -62, rng); faceDown(m, ground)
					end
				end
			end
		end
	end
	local hg = K.group(root, "Heroes")
	K.person(hg, "Sam", B.at(U.KNOT + 8, 1.9, 0), -1, HAUL, nil, "Sam")
	K.person(hg, "Dad", B.at(U.KNOT + 8, -5.5, 0), -1, HAUL, nil, "Dad")
	K.person(hg, "Grandpa", B.at(U.KNOT + 16, -15, 0), -1, {}, nil, "Grandpa")
	return g
end

local function sign(root, text, s, x, h, scale, name)
	-- its front (-Z) must face uphill, where the cameras are: turned half round
	local at = CF(B.at(s, x, h)) * A(0, 180, 0)
	local sg = K.board(root, at, text)
	sg:ScaleTo(sg:GetScale() * scale)
	sg.Name = name
	local half = 1.6 * scale
	for _, side in ipairs({-1, 1}) do
		K.part(root, V3(1.1, h, 1.1), CF(B.at(s, x + side * (half - 0.5), h / 2 - 0.2)), C3(70, 44, 26), Enum.Material.Wood, name .. "Post")
	end
	return sg
end

---------------------------------------------------------------- the square at the top, and the dark at the foot
local function square(root)
	local g = K.group(root, "Square")
	local s = U.SQ
	local plaza = K.part(g, V3(0.8, 190, 190), CFrame.new(B.at(s, 0, 0.35)) * CFrame.Angles(-B.A, 0, math.pi / 2), C3(150, 140, 126), Enum.Material.Cobblestone, "Cobbles")
	plaza.Shape = Enum.PartType.Cylinder
	local oak = K.asset(g, "N2", 34, B.at(s, 0, 0.3), 20, 1); oak.Name = "Oak"
	for i = 0, 5 do
		local a = rad(i * 60 + 30)
		local house = K.asset(g, "T12", 24, B.at(s + math.cos(a) * 86, math.sin(a) * 86, 0), 90 - i * 60 + 180, 1); house.Name = "House" .. (i + 1)
		local cf, sz = house:GetBoundingBox()
		for k = -1, 1 do -- flames on the roof ridge, shown from "caught" (B3UM)
			local f = K.blob(g, V3(5, 10, 5), CF(cf.Position + V3(k * 6, sz.Y / 2 - 1, 0)), k == 0 and C3(255, 190, 56) or C3(255, 96, 14), Enum.Material.Neon, "RoofFlame")
			f.CastShadow = false
		end
	end
	local ring = K.group(g, "OakRope") -- the rope round the trunk, shown from "looped"
	local c = B.at(s, 0, 7)
	for i = 0, 11 do
		local a1, a2 = rad(i * 30), rad(i * 30 + 30)
		rope(ring, c + V3(math.cos(a1) * 3.7, 0, math.sin(a1) * 3.7), c + V3(math.cos(a2) * 3.7, 0, math.sin(a2) * 3.7), 1.5, "OakRing")
	end
	return g
end
local function dark(root)
	local g = K.group(root, "Dark")
	local base = B.at(-215, 0, 0) -- right at the road's foot: farther off and the haze paints it blue
	K.part(g, V3(1800, 800, 20), CF(base + V3(0, 300, 0)), C3(5, 7, 20), Enum.Material.SmoothPlastic, "Wall")
	K.part(g, V3(1800, 4, 400), CF(base + V3(0, -8, -190)), C3(5, 7, 20), Enum.Material.SmoothPlastic, "Floor")
	for i = 1, 260 do -- the tiny lights
		local sz = rng:NextNumber(7, 15)
		local st = K.blob(g, V3(sz, sz, sz), CF(base + V3(rng:NextNumber(-800, 800), rng:NextNumber(30, 600), 14)), C3(255, 250, 220), Enum.Material.Neon, "Star")
		st.CastShadow = false -- stars sit in FRONT of the wall (uphill is +Z)
	end
	for i = 1, 14 do -- mist tendrils creeping up the road
		local s = -250 + i * 9 + rng:NextNumber(-4, 4)
		local m = K.blob(g, V3(rng:NextNumber(30, 60), rng:NextNumber(8, 18), rng:NextNumber(14, 24)), CF(B.at(s, rng:NextNumber(-22, 22), 5)), C3(14, 18, 44), Enum.Material.SmoothPlastic, "Mist")
		m.Transparency = 0.3; m.CanQuery = false; m.CastShadow = false
	end
	return g
end

function U.build(rows, real)
	rng = Random.new(11)
	U.ROWS = rows or 12
	local set = workspace.Set
	for _, n in ipairs({"Stone", "Crew", "Town"}) do local o = set.B3P:FindFirstChild(n); if o then o:Destroy() end end
	local old = set:FindFirstChild("B3U"); if old then old:Destroy() end
	local root = K.group(set, "B3U")
	local _, tie = sun(root)
	ropes(root, tie); crowd(root, rows or 12, real or 4)
	sign(root, "NEVER LET GO\nOF THE ROPE", U.KNOT - 8, 0, 44, 5.5, "RuleSign")
	sign(root, "DAYS WITHOUT NIGHT\n36500", U.KNOT - 10, -19, 7, 2.4, "DaysSign")
	square(root); dark(root)
	return #root:GetDescendants()
end
return U
