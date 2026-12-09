-- B3 "Keep Pedaling" world (look test 2026-12-09). Edit mode: require(mod:Clone()).build() -> workspace.Set.B3B
-- Coords from P.O (road level): the road runs +z away from the Mouth, doubles back in a hairpin and returns along x = 2R, passing the tail tip.
-- Needs ReplicatedStorage.B3P (shared helpers, sign, lighting), ReplicatedStorage.BoldFace and ServerStorage.B3Assets.
local V3, C3, CF, rad = Vector3.new, Color3.fromRGB, CFrame.new, math.rad
local RS = game:GetService("ReplicatedStorage")
local B = require(RS.B3P:Clone())
local K = B.kit
local part, blob, group, asset = K.part, K.blob, K.group, K.asset
local function A(x, y, z) return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0)) end
local P = {}
P.O = V3(10000, 200, 6000)
function P.at(x, y, z) return P.O + V3(x, y, z) end

-- the road: arm A (+z), a hairpin of centre-line radius R round (R, ZB), arm B (-z) at x = 2R
P.Z0, P.ZB, P.R, P.ZE, P.W = 24, 270, 70, -420, 64
local LA, ARC = P.ZB - P.Z0, math.pi * P.R
local LB = P.ZB - P.ZE
P.LEN = LA + ARC + LB
-- centre-line point and unit heading at distance u along the road
function P.pathAt(u)
	if u <= LA then return V3(0, 0, P.Z0 + u), V3(0, 0, 1) end
	if u <= LA + ARC then
		local th = (u - LA) / P.R
		return V3(P.R - P.R * math.cos(th), 0, P.ZB + P.R * math.sin(th)), V3(math.sin(th), 0, math.cos(th))
	end
	return V3(2 * P.R, 0, P.ZB - (u - LA - ARC)), V3(0, 0, -1)
end
local function onRoad(u, off, y)
	local p, d = P.pathAt(u)
	return P.at(0, y or 0, 0) + p + V3(d.Z, 0, -d.X) * off
end

-- frame of a bike-like body at distance u, lane x: local +z = forward along the road, local +x = lane direction
function P.frame(u, x)
	local p, d = P.pathAt(u)
	local pos = P.O + p + V3(d.Z, 0, -d.X) * x
	return CFrame.lookAt(pos, pos - d)
end
P.onRoad = onRoad

local rng

local function cyl(parent, len, dia, cf, color, mat, name) -- axis along cf's x
	local p = part(parent, V3(len, dia, dia), cf, color, mat, name); p.Shape = Enum.PartType.Cylinder
	return p
end
local function rod(parent, a, b, d, color, mat, name)
	local c = cyl(parent, (b - a).Magnitude, d, CFrame.lookAt(a:Lerp(b, 0.5), b) * A(0, 90, 0), color, mat, name); c.CanQuery = false
	return c
end
local function ball(parent, d, pos, color, mat, name)
	local p = part(parent, V3(d, d, d), CF(pos), color, mat, name); p.Shape = Enum.PartType.Ball
	return p
end

---------------------------------------------------------------- road, sky, clouds
local DECK, CURB, STONE = C3(104, 106, 122), C3(246, 238, 218), C3(178, 152, 122)
-- a flat strip along the road from u0 to u1, offset off from the centre line
local function strip(g, u0, u1, off, width, thick, y, color, mat, name)
	local a, b = onRoad(u0, off, y), onRoad(u1, off, y)
	local arc = u0 > LA - 1 and u1 < LA + ARC + 1
	local len = (b - a).Magnitude * (arc and (P.R + math.abs(off) + width / 2) / P.R or 1) + 0.5
	if not arc then len = (b - a).Magnitude + 0.1 end
	local p = part(g, V3(width, thick, len), CFrame.lookAt(a:Lerp(b, 0.5), b), color, mat, name); p.CanQuery = false
	p:SetAttribute("U", (u0 + u1) / 2)
	return p
end
local function steps(u0, u1)
	local t = {}
	for _, seg in ipairs({{0, LA, 24}, {LA, LA + ARC, 4}, {LA + ARC, P.LEN, 24}}) do
		local u = math.max(u0, seg[1])
		while u < math.min(u1, seg[2]) - 0.01 do
			local nu = math.min(u1, seg[2], u + seg[3])
			table.insert(t, {u, nu}); u = nu
		end
	end
	return t
end
local function road(root)
	local g = group(root, "Road")
	for _, s in ipairs(steps(0, P.LEN)) do
		strip(g, s[1], s[2], 0, P.W, 8, -4, DECK, Enum.Material.Asphalt, "Deck")
		for _, side in ipairs({-1, 1}) do
			strip(g, s[1], s[2], side * (P.W / 2 - 1.6), 3.2, 1.4, 0.55, CURB, nil, "Curb")
		end
	end
	-- lane lines: yellow double centre, white dashed between the lanes
	for u = 2, P.LEN - 6, 14 do
		for _, off in ipairs({-0.8, 0.8}) do strip(g, u, u + 8, off, 0.7, 0.15, 0.08, C3(255, 206, 54), nil, "Line") end
		for _, off in ipairs({-16, 16}) do strip(g, u, u + 6, off, 0.8, 0.15, 0.08, C3(250, 250, 250), nil, "Dash") end
	end
	-- stone piers down into the clouds
	for u = 10, P.LEN - 10, 62 do
		local c = onRoad(u, 0, -8)
		local _, d = P.pathAt(u)
		part(g, V3(P.W + 6, 5, 7), CFrame.lookAt(c, c + V3(d.Z, 0, -d.X)), STONE, Enum.Material.Slate, "Beam"):SetAttribute("U", u)
		for _, side in ipairs({-1, 1}) do
			local at = onRoad(u, side * 22, -83)
			cyl(g, 150, 10, CF(at) * A(0, 0, 90), STONE, Enum.Material.Slate, "Pier"):SetAttribute("U", u)
			cyl(g, 4, 15, CF(onRoad(u, side * 22, -9)) * A(0, 0, 90), C3(150, 126, 100), Enum.Material.Slate, "Cap"):SetAttribute("U", u)
		end
	end
end
-- the road's last stretch in front of the Mouth: ragged, with chunks falling away
local function crumbs(root)
	local g = group(root, "Crumbs")
	local r = Random.new(11)
	for i = 1, 16 do
		local x = r:NextNumber(-30, 30)
		part(g, V3(r:NextNumber(5, 9), 8, r:NextNumber(3, 9)), CF(P.at(x, -4, P.Z0 + r:NextNumber(-1, 5))) * A(0, r:NextNumber(-20, 20), 0), DECK, Enum.Material.Asphalt, "Chunk")
	end
	for i = 1, 22 do
		local s = r:NextNumber(2, 7)
		part(g, V3(s, s * 0.7, s), CF(P.at(r:NextNumber(-34, 34), -r:NextNumber(10, 90), P.Z0 + r:NextNumber(-60, 6))) * A(r:NextNumber(0, 90), r:NextNumber(0, 90), r:NextNumber(0, 90)), i % 3 == 0 and CURB or DECK, Enum.Material.Asphalt, "Falling")
	end
end

local function sky(root)
	local g = group(root, "Sky")
	local r = Random.new(23)
	part(g, V3(9000, 4, 9000), CF(P.at(0, -150, 0)), C3(226, 238, 252), nil, "Floor").CanQuery = false
	-- the cloud sea: clusters of overlapping puffs
	local function cluster(x, y, z, w, c)
		for k = 1, 5 do
			local ww = w * r:NextNumber(0.4, 0.75)
			blob(g, V3(ww, ww * r:NextNumber(0.5, 0.8), ww * r:NextNumber(0.85, 1.15)), CF(P.at(x + r:NextNumber(-0.32, 0.32) * w, y + r:NextNumber(-0.05, 0.2) * w, z + r:NextNumber(-0.32, 0.32) * w)), c, nil, "Cloud")
		end
	end
	for ix = -9, 9 do
		for iz = -7, 10 do
			cluster(ix * 130 + r:NextNumber(-50, 50), -130 + r:NextNumber(-10, 20), iz * 120 + r:NextNumber(-50, 50), r:NextNumber(190, 300), C3(252, 253, 255))
		end
	end
	for i = 1, 90 do
		local a = r:NextNumber(0, math.pi * 2)
		local d = r:NextNumber(1400, 3600)
		cluster(math.cos(a) * d, -120 + r:NextNumber(-20, 40), math.sin(a) * d, r:NextNumber(500, 900), C3(250, 252, 255))
	end
	-- puffs round the road, to show how high it is
	for i = 1, 70 do
		local x = (r:NextInteger(0, 1) * 2 - 1) * r:NextNumber(60, 520) + 70
		local z = r:NextNumber(-460, 460)
		if math.abs(x - 70) > 120 or math.abs(z - 120) > 380 then
			local w = r:NextNumber(60, 150)
			blob(g, V3(w, w * r:NextNumber(0.35, 0.55), w * r:NextNumber(0.8, 1.2)), CF(P.at(x, r:NextNumber(-85, -25), z)), C3(255, 255, 255), nil, "Puff")
		end
	end
	for _, v in ipairs({{-520, 260, 420}, {620, 120, 380}, {-420, -420, 360}, {700, -380, 440}, {120, 800, 520}, {-760, 760, 520}}) do
		asset(g, "R1", v[3], P.at(v[1], -135, v[2]), r:NextInteger(0, 359))
	end
	for i = 1, 22 do
		local x, y, z = r:NextInteger(-800, 900), r:NextInteger(120, 330), r:NextInteger(-600, 1000)
		if x > -260 and x < 440 and z > -600 and z < 600 then y = r:NextInteger(700, 900) end -- keep the sky over the road clear for high cameras
		asset(g, "N25", r:NextInteger(90, 220), P.at(x, y, z), r:NextInteger(0, 359))
	end
end

---------------------------------------------------------------- the Mouth: no eyes, a long fat tail
local RED, RED2, FACE = C3(214, 38, 46), C3(170, 26, 40), C3(226, 56, 60)
local LIP, LIP2 = C3(248, 118, 138), C3(232, 88, 116)
local CAV, CAV2 = C3(44, 6, 18), C3(122, 20, 40)
local TOOTH, TONG = C3(255, 248, 234), C3(255, 122, 150)
-- o: the lower lip's front centre, on the road; s: size (the Mouth doubles). Local +z is toward the bikes.
local function mouth(parent, o, s)
	local g = group(parent, "Mouth")
	local function bl(size, x, y, z, color, name) return blob(g, size * s, o * CF(x * s, y * s, z * s), color, nil, name) end
	bl(V3(98, 82, 108), 0, 22, -52, RED, "Head")
	bl(V3(84, 62, 24), 0, 22, -7, FACE, "Face")
	bl(V3(66, 54, 10), 0, 22, 0.5, CAV2, "Maw")
	bl(V3(56, 44, 12), 0, 22, 0.5, CAV, "Throat")
	for i = 0, 35 do
		local a = i / 36 * math.pi * 2
		bl(V3(9, 9, 9), math.cos(a) * 33, 22 + math.sin(a) * 25, 2.4, i % 2 == 0 and LIP or LIP2, "Lip")
		bl(V3(7, 7, 7), math.cos(a) * 28.5, 22 + math.sin(a) * 21, 3.8, LIP2, "Lip")
	end
	for i = -3, 3 do
		local x = i * 8
		local y = 22 + 20 * math.sqrt(1 - (x / 29) ^ 2) - 1.5
		bl(V3(6.4, 14, 6.4), x, y - 6.5, 8, TOOTH, "Tooth")
	end
	for i = -3, 2 do
		local x = i * 8 + 4
		local y = 22 - 20 * math.sqrt(1 - (x / 29) ^ 2) + 1.5
		bl(V3(5.8, 12, 5.8), x, y + 5.5, 8, TOOTH, "Tooth")
	end
	bl(V3(32, 8, 24), 0, 5, 3, TONG, "Tongue")
	bl(V3(18, 5, 12), 0, 4, 12, C3(255, 142, 166), "TongueTip")
	return g
end

-- control points with the two extra end points the spline needs
function P.ext(list)
	local pts = {}
	for i, p in ipairs(list) do pts[i] = p end
	table.insert(pts, 1, list[1] * 2 - list[2])
	table.insert(pts, list[#list] * 2 - list[#list - 1])
	return pts
end
-- the tail curled round the head into its own mouth (Mouth at size 2, head-local)
-- curls on the WEST side (-x): the return road runs along x = 108..172, so an east loop lay on it
P.TAILC = {V3(0, 44, -190), V3(0, 44, -206), V3(-70, 44, -236), V3(-150, 40, -190), V3(-175, 36, -100), V3(-150, 34, -20), V3(-100, 36, 36), V3(-50, 38, 50), V3(-15, 38, 36), V3(0, 38, 20)}
-- the long fat tail: a spline of balls, thick at the Mouth and thin at the tip; control points in the Mouth's local space (s = 1)
P.TAIL = {V3(0, 22, -80), V3(0, 22, -96), V3(-6, 14, -150), V3(-55, -4, -205), V3(-62, -24, -285), V3(-20, -34, -340), V3(30, -28, -322), V3(62, -14, -276), V3(70, -2, -236), V3(72, 4, -216)}
function P.spline(pts, t)
	local n = #pts - 3
	local i = math.min(n, math.floor(t * n) + 1)
	local u = t * n - (i - 1)
	local p0, p1, p2, p3 = pts[i], pts[i + 1], pts[i + 2], pts[i + 3]
	return 0.5 * ((2 * p1) + (p2 - p0) * u + (2 * p0 - 5 * p1 + 4 * p2 - p3) * u * u + (3 * p1 - 3 * p2 + p3 - p0) * u ^ 3)
end
local function tail(parent, o)
	local g = group(parent, "Tail")
	local pts = P.ext(P.TAIL)
	local samples = {}
	for i = 0, 400 do samples[i] = P.spline(pts, i / 400) end
	local acc, last, k = 0, samples[0], 0
	local function dia(t) return 58 + (10 - 58) * t ^ 0.8 end
	local len = 0
	for i = 1, 400 do len += (samples[i] - samples[i - 1]).Magnitude end
	local run, ringN = 0, 0
	for i = 1, 400 do
		run += (samples[i] - samples[i - 1]).Magnitude
		local t = run / len
		if run - acc >= math.max(2, dia(t) * 0.3) then
			acc = run; ringN += 1
			local ridge = ringN % 4 == 0
			local d = dia(t) * (ridge and 1.06 or 1)
			local b = ball(g, d, (o * CF(samples[i])).Position, ridge and RED2 or RED, nil, "Tail")
			b:SetAttribute("Sp", i / 400); b:SetAttribute("Dia", d)
		end
	end
	local tip = ball(g, 15, (o * CF(samples[400])).Position, C3(255, 178, 192), nil, "TailTip")
	tip:SetAttribute("Sp", 1); tip:SetAttribute("Dia", 15)
	return g, len
end

---------------------------------------------------------------- bikes and riders
P.BIKE_COLORS = {C3(255, 206, 54), C3(255, 140, 40), C3(84, 200, 92), C3(150, 96, 220), C3(255, 130, 176), C3(246, 246, 240), C3(60, 190, 200), C3(70, 130, 240)}
P.SEAT, P.BB = V3(0, 2.56, -1.0), V3(0, 1.5, -0.2)
local WHEEL_D = 3.0
local function wheel(parent, cf, kind)
	local w = group(parent, "Wheel")
	cyl(w, 0.55, WHEEL_D, cf, C3(34, 34, 40), Enum.Material.SmoothPlastic, "Tire"):SetAttribute("K", "body")
	cyl(w, 0.58, WHEEL_D - 0.7, cf, C3(226, 230, 236), Enum.Material.Metal, "Rim"):SetAttribute("K", "body")
	cyl(w, 0.7, 0.55, cf, C3(60, 62, 70), nil, "Hub"):SetAttribute("K", "body")
	for i = 0, 2 do
		for _, sx in ipairs({-0.31, 0.31}) do
			part(w, V3(0.1, WHEEL_D - 0.9, 0.1), cf * CF(sx, 0, 0) * A(i * 60), C3(90, 94, 104), Enum.Material.Metal, "Spoke"):SetAttribute("K", kind)
		end
	end
	return w
end
-- one bike from parts; cf = ground contact between the wheels, facing +z
local function bike(parent, cf, color, name)
	local m = group(parent, name or "Bike")
	local function w(a) return (cf * CF(a)).Position end
	local bb, seat, head = P.BB, V3(0, 2.5, -1.0), V3(0, 2.75, 1.45)
	local rear, front = V3(0, 1.5, -2.2), V3(0, 1.5, 2.2)
	local function r(a, b, d, c) rod(m, w(a), w(b), d, c or color, Enum.Material.SmoothPlastic, "Frame") end
	r(bb, seat, 0.3); r(seat, head, 0.3); r(bb, head, 0.34); r(bb, rear, 0.24); r(seat, rear, 0.22)
	r(head + V3(0, 0.1, 0.05), front, 0.26, C3(70, 74, 86))
	r(head, V3(0, 3.35, 1.3), 0.26, C3(70, 74, 86))
	cyl(m, 2.1, 0.22, cf * CF(0, 3.35, 1.3), C3(70, 74, 86), nil, "Bar")
	for _, sx in ipairs({-1.1, 1.1}) do cyl(m, 0.55, 0.36, cf * CF(sx, 3.35, 1.3), C3(30, 30, 34), nil, "Grip") end
	part(m, V3(0.75, 0.32, 1.5), cf * CF(0, 2.65, -1.05), C3(36, 36, 44), nil, "Saddle")
	wheel(m, cf * CF(0, 1.5, -2.2), "wR"); wheel(m, cf * CF(0, 1.5, 2.2), "wF")
	cyl(m, 0.2, 1.1, cf * CF(0.38, 1.5, -0.2), C3(60, 62, 70), Enum.Material.Metal, "Ring")
	for _, side in ipairs({-1, 1}) do
		local pedal = V3(side * 0.55, 1.5 + side * 0.318, -0.2 + side * 0.318)
		rod(m, w(V3(side * 0.42, 1.5, -0.2)), w(pedal), 0.16, C3(60, 62, 70), nil, "Crank"):SetAttribute("K", "crank")
		part(m, V3(0.75, 0.12, 0.5), cf * CF(pedal), C3(30, 30, 34), nil, "Pedal"):SetAttribute("K", "pedal")
	end
	m:SetAttribute("Home", cf)
	return m
end
-- seated on the bike, hands on the bar, one foot forward on its pedal (guessed joints: the exact solve is Step 2)
P.RIDE = {Waist = A(-24), Neck = A(14), RightShoulder = A(58, 0, 12), LeftShoulder = A(58, 0, -12), RightElbow = A(26), LeftElbow = A(26),
	LeftHip = A(74), LeftKnee = A(-104), RightHip = A(14), RightKnee = A(-34)}
P.RIDE2 = {Waist = A(-24), Neck = A(14), RightShoulder = A(58, 0, 12), LeftShoulder = A(58, 0, -12), RightElbow = A(26), LeftElbow = A(26),
	LeftHip = A(14), LeftKnee = A(-34), RightHip = A(74), RightKnee = A(-104)}
local function rider(parent, name, bcf, angles, face, newName)
	local m = K.person(parent, name, bcf.Position, 1, angles, face, newName)
	local root = (bcf * CF(0, P.SEAT.Y + 1.15, P.SEAT.Z + 0.05)).Position
	m:PivotTo(m:GetPivot() + (root - m.HumanoidRootPart.Position))
	return m
end

P.LANES, P.ROWS, P.ROW0, P.STEP = 11, 18, 52, 8.6
local LOOKS_OF = {"Kid1", "Leo", "Kid2", "Dottie", "Kid3", "Rosie", "Kid4", "Ava", "Kid5", "Whip", "Kid6", "Mia", "Zest", "Axer2", "Mayor", "Mom"}
local function crowd(root)
	local g = group(root, "Crowd")
	local r = Random.new(5)
	local used = 0
	for row = 0, P.ROWS - 1 do
		for li = 0, P.LANES - 1 do
			local x = (li - 5) * 5.4 + r:NextNumber(-0.4, 0.4)
			local z = P.ROW0 + row * P.STEP + r:NextNumber(-0.6, 0.6) + (li % 2) * 1.8
			if (row == 0 and ((li >= 4 and li <= 6) or li >= 9)) or (row <= 2 and li == 5) then continue end -- Dad, Sam, Juno and the first camera's lane
			used += 1
			local bcf = CF(P.at(x, 0, z))
			local baker = row == 0 and li == 3
			local b = bike(g, bcf, baker and C3(246, 246, 240) or P.BIKE_COLORS[(used + row) % #P.BIKE_COLORS + 1], baker and "BakerBike" or "Bike" .. used)
			local face = row < 6 and (r:NextInteger(0, 1) == 0 and "worried" or "determined") or nil
			local m = rider(b, baker and "Baker" or LOOKS_OF[(used + li) % #LOOKS_OF + 1], bcf, (used % 2 == 0) and P.RIDE or P.RIDE2, face, baker and "Baker" or "Rider" .. used)
			K.lighten(m)
		end
	end
	return g
end
local function heroes(root)
	local g = group(root, "Heroes")
	for _, h in ipairs({{"Dad", -5.4, 0.3, "determined", P.RIDE2}, {"Sam", 0, 0, "scared", P.RIDE}, {"Juno", 5.4, 0.6, "worried", P.RIDE2}}) do
		local bcf = CF(P.at(h[2], 0, P.ROW0 + h[3]))
		local b = bike(g, bcf, h[1] == "Sam" and C3(84, 200, 92) or P.BIKE_COLORS[h[1] == "Dad" and 7 or 5], h[1] .. "Bike")
		rider(b, h[1], bcf, h[5], h[4], h[1])
	end
	return g
end

---------------------------------------------------------------- faces and the play state
-- a face made once on its own plate; the motion script only MOVES plates (like B3R.face)
function P.face(head, preset)
	local BF = require(RS.BoldFace)
	local old = head:FindFirstChild("BoldPlate"); if old then old:Destroy() end
	BF.apply(head, preset, 0)
	local pl = head.BoldPlate
	for _, w in ipairs(pl:GetChildren()) do if w:IsA("WeldConstraint") then w:Destroy() end end
	pl.Anchored = true; pl.Name = "Face_" .. preset
	return {plate = pl, gui = pl.Bold, offset = head.CFrame:ToObjectSpace(pl.CFrame)}
end
local function sign(parent)
	return K.board(parent, CF(P.at(0, 9.4, P.ROW0 - 0.9)) * A(0, 180, 0), "KEEP\nPEDALING")
end
-- everything that moves besides bikes: the Mouth (size 1) and tail, the sign, the bell, thrown things, falling road, the burp
function P.play()
	local root = workspace.Set.B3B
	local old = root:FindFirstChild("Act"); if old then old:Destroy() end
	local act = group(root, "Act")
	local o = CF(P.at(0, 0, P.Z0 - 8))
	mouth(act, o, 1)
	tail(act, o)
	sign(act)
	local bell = group(act, "Bell")
	local GOLD = C3(255, 200, 60)
	blob(bell, V3(1.0, 0.8, 1.0), CF(P.at(0, 40, 0)), GOLD, Enum.Material.Metal, "BellDome")
	cyl(bell, 0.12, 1.1, CF(P.at(0, 39.6, 0)) * A(0, 0, 90), C3(200, 150, 40), Enum.Material.Metal, "BellRim")
	ball(bell, 0.28, P.at(0, 39.4, 0), C3(90, 60, 30), nil, "BellKnob")
	local things = group(act, "Things")
	local r = Random.new(3)
	local cols = {C3(214, 74, 66), C3(62, 118, 200), C3(238, 178, 50), C3(86, 156, 92), C3(142, 90, 180), C3(232, 126, 52)}
	for i = 1, 24 do
		local k = i % 3
		if k == 0 then -- school bag
			local b = blob(things, V3(1.5, 1.9, 0.95), CF(P.at(0, 50, 0)), cols[r:NextInteger(1, 6)], Enum.Material.Fabric, "Bag" .. i)
			b:SetAttribute("Kind", "bag")
		elseif k == 1 then -- boot
			local b = part(things, V3(0.85, 1.6, 1.9), CF(P.at(0, 50, 0)), C3(120, 78, 44), Enum.Material.Leather, "Boot" .. i)
			b:SetAttribute("Kind", "boot")
		else -- lunch box
			local b = part(things, V3(1.7, 1.15, 0.8), CF(P.at(0, 50, 0)), cols[r:NextInteger(1, 6)], Enum.Material.Metal, "Box" .. i)
			b:SetAttribute("Kind", "box")
		end
	end
	local chunks = group(act, "Chunks")
	for i = 1, 14 do
		local w = r:NextNumber(1.5, 3.2)
		part(chunks, V3(w, w * 0.5, w * 0.9), CF(P.at(0, 50, 0)), i % 3 == 0 and CURB or DECK, Enum.Material.Asphalt, "Chunk" .. i)
	end
	local puff = group(act, "Puff")
	for i = 1, 9 do
		blob(puff, V3(1, 1, 1), CF(P.at(0, 50, 0)), i % 2 == 0 and C3(255, 255, 255) or C3(255, 236, 244), nil, "Puff" .. i)
	end
	B.light("morning")
	return #act:GetDescendants()
end

---------------------------------------------------------------- stills
P.restore = B.restore -- call before any save
local function sign(parent)
	local at = CF(P.at(0, 9.4, P.ROW0 - 0.9)) * A(0, 180, 0)
	local g = K.board(parent, at, "KEEP\nPEDALING")
	return g
end
local function stageData(n)
	if n == 1 then
		return {s = 1, cam = V3(0.9, 6.0, 63), look = V3(0, 15, 22), fov = 58, tail = false}
	elseif n == 2 then
		return {s = 1, cam = V3(26, 52, 135), look = V3(0, 32, 16), fov = 60, tail = false}
	elseif n == 3 then
		return {s = 2, cam = V3(26, 52, 135), look = V3(0, 32, 16), fov = 60, tail = false}
	end
	return {s = 1, cam = V3(88, 640, -300), look = V3(88, -50, 0), fov = 62, tail = true}
end
function P.stage(n)
	local root = workspace.Set.B3B
	local d = stageData(n)
	local old = root:FindFirstChild("Act"); if old then old:Destroy() end
	local act = group(root, "Act")
	local o = CF(P.at(0, 0, P.Z0 - 8))
	mouth(act, o, d.s)
	if d.tail then tail(act, o) end
	if n == 1 then sign(act) end
	B.light("morning")
	return P.at(d.cam.X, d.cam.Y, d.cam.Z), P.at(d.look.X, d.look.Y, d.look.Z), d.fov
end

function P.build()
	rng = Random.new(7)
	local set = workspace:FindFirstChild("Set")
	local old = set:FindFirstChild("B3B"); if old then old:Destroy() end
	local root = group(set, "B3B")
	road(root); crumbs(root); sky(root); crowd(root); heroes(root)
	return #root:GetDescendants()
end
return P
