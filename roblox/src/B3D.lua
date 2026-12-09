-- B3 "Keep Dancing" world (look test 2026-12-09). Edit mode: require(mod:Clone()).build() -> workspace.Set.B3D ; P.stage(n) poses stills 1-4.
-- Coords from P.O (centre of the plaza, ground): the music box sits at the centre, the ballerina stands on its turntable facing +z (toward Sam and the camera).
-- Needs ReplicatedStorage.B3P (helpers, sign, lighting), BoldFace and ServerStorage.B3Assets.
local V3, C3, CF, rad = Vector3.new, Color3.fromRGB, CFrame.new, math.rad
local RS = game:GetService("ReplicatedStorage")
local B = require(RS.B3P:Clone())
local K = B.kit
local BF = require(RS.BoldFace:Clone())
local part, blob, group, asset = K.part, K.blob, K.group, K.asset
local function A(x, y, z) return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0)) end
local P = {}
BF.PRESETS.joy = {eye = {w = 72, h = 82, pupil = 44, lid = 0}, brow = {ang = -14, y = 22, len = 80}, mouth = {"D", 1.2}}
P.O = V3(15000, 200, 6000)
function P.at(x, y, z) return P.O + V3(x, y, z) end
P.restore = B.restore -- call before any save
local rng

local PORCELAIN, PINK, PINK2, TUTU = C3(252, 232, 218), C3(238, 120, 156), C3(255, 176, 200), C3(255, 236, 244)
local GOLD, WOOD, WOOD2, VELVET = C3(244, 192, 72), C3(176, 72, 66), C3(132, 52, 48), C3(150, 30, 62)
local BH = 32 -- the box's height

local function ball(parent, d, pos, color, mat, name)
	local p = part(parent, V3(d, d, d), CF(pos), color, mat, name); p.Shape = Enum.PartType.Ball
	return p
end
local function rod(parent, a, b, d, color, mat, name)
	local c = part(parent, V3((b - a).Magnitude, d, d), CFrame.lookAt((a + b) / 2, b) * A(0, 90, 0), color, mat, name)
	c.Shape = Enum.PartType.Cylinder; c.CanQuery = false
	return c
end
local function capsule(parent, a, b, d, color, name, mat)
	rod(parent, a, b, d, color, mat, name); ball(parent, d, a, color, mat, name); ball(parent, d, b, color, mat, name)
end
local function disc(parent, cf, r, h, color, mat, name) -- flat round slab, axis = cf's up
	local p = part(parent, V3(h, r * 2, r * 2), cf * A(0, 0, 90), color, mat, name); p.Shape = Enum.PartType.Cylinder
	return p
end

---------------------------------------------------------------- town
local WALLS = {C3(250, 226, 188), C3(240, 186, 150), C3(200, 220, 232), C3(250, 214, 130), C3(206, 228, 190)}
local ROOFS = {C3(176, 72, 58), C3(138, 66, 62), C3(112, 82, 108), C3(190, 100, 56)}
local function house(parent, cf, n)
	local g = group(parent, "House")
	local w, d, h = 24 + n % 3 * 4, 22, 18 + n % 2 * 4
	part(g, V3(w, h, d), cf * CF(0, h / 2, 0), WALLS[n % #WALLS + 1], Enum.Material.SmoothPlastic, "Wall")
	for _, s in ipairs({-1, 1}) do
		part(g, V3(w + 3, 1.4, d * 0.62 + 2), cf * CF(0, h + 4.4, s * d * 0.23) * A(s * -38), ROOFS[n % #ROOFS + 1], Enum.Material.Slate, "Roof")
	end
	part(g, V3(4.4, 9, 0.5), cf * CF(w * 0.2, 4.5, d / 2 + 0.2), C3(98, 56, 40), Enum.Material.Wood, "Door")
	for _, x in ipairs({-w * 0.28, w * 0.34}) do
		local win = part(g, V3(4.6, 5, 0.4), cf * CF(x, h * 0.55, d / 2 + 0.2), C3(255, 214, 120), Enum.Material.Neon, "Window")
		win:SetAttribute("Lit", true)
	end
	return g
end
local function bunting(parent, a, b, sag)
	local g = group(parent, "Bunting")
	local cols = {C3(232, 84, 80), C3(250, 206, 72), C3(96, 176, 232), C3(255, 255, 255), C3(110, 200, 130)}
	local prev
	for i = 0, 16 do
		local t = i / 16
		local p = a:Lerp(b, t) - V3(0, math.sin(t * math.pi) * sag, 0)
		if prev then rod(g, prev, p, 0.22, C3(70, 50, 40), nil, "String") end
		if i % 2 == 1 then
			local fl = part(g, V3(2.2, 2.2, 0.15), CFrame.lookAt(p, p + (b - a).Unit:Cross(V3(0, 1, 0))) * CF(0, -1.3, 0) * A(0, 0, 45), cols[i % #cols + 1], Enum.Material.Fabric, "Flag")
		end
		prev = p
	end
end
local function town(root)
	local g = group(root, "Land")
	part(g, V3(1800, 4, 1800), CF(P.at(0, -2.4, 0)), C3(112, 164, 78), Enum.Material.Grass, "Grass")
	disc(g, CF(P.at(0, -0.4, 0)), 150, 1, C3(168, 140, 118), Enum.Material.Cobblestone, "Square")
	disc(g, CF(P.at(0, -0.3, 0)), 118, 1, C3(190, 160, 132), Enum.Material.Cobblestone, "Inner")
	disc(g, CF(P.at(0, -0.2, 0)), 70, 1, C3(206, 176, 146), Enum.Material.Cobblestone, "Floor")
	local t = group(root, "Town")
	local n = 0
	for a = -200, 20, 10 do -- a ring of houses round the back and sides of the plaza
		n += 1
		local r = 178 + (n % 3) * 7
		local x, z = math.sin(rad(a)) * r, -math.cos(rad(a)) * r
		house(t, CF(P.at(x, 0, z)) * A(0, -a + 180), n)
	end
	for a = 200, 330, 11 do
		n += 1
		local r = 178 + (n % 3) * 7
		local x, z = math.sin(rad(a)) * r, -math.cos(rad(a)) * r
		house(t, CF(P.at(x, 0, z)) * A(0, -a + 180), n)
	end
	local poles = {}
	for a = 0, 359, 30 do
		local x, z = math.sin(rad(a)) * 138, math.cos(rad(a)) * 138
		local pl = asset(t, "T13", 2.2, P.at(x, 0, z), a, 0.2); pl.Name = "Lamp"
		part(t, V3(0.6, 24, 0.6), CF(P.at(x, 12, z)), C3(90, 62, 44), Enum.Material.Wood, "Pole")
		poles[#poles + 1] = P.at(x, 23, z)
	end
	for i = 1, #poles do bunting(t, poles[i], poles[i % #poles + 1], 3) end
	local f = group(root, "Far")
	for _, v in ipairs({{-90, -430, 380}, {250, -480, 440}, {-420, -320, 400}, {430, -280, 420}, {0, -720, 560}, {-440, 100, 420}, {460, 120, 400}}) do
		asset(f, "R1", v[3], P.at(v[1], -70, v[2]), rng:NextInteger(0, 359))
	end
	for _ = 1, 70 do
		local a = rng:NextNumber(0, 359)
		local r = rng:NextNumber(215, 330)
		asset(f, rng:NextInteger(0, 1) == 0 and "N2" or "N3", rng:NextInteger(10, 18), P.at(math.sin(rad(a)) * r, 0, math.cos(rad(a)) * r), rng:NextInteger(0, 359), 1.5)
	end
	for _ = 1, 14 do
		asset(f, "N25", rng:NextInteger(60, 130), P.at(rng:NextInteger(-480, 480), rng:NextInteger(170, 310), rng:NextInteger(-760, 200)), rng:NextInteger(0, 359))
	end
end
function P.windows(lit)
	for _, w in ipairs(workspace.Set.B3D.Town:GetDescendants()) do
		if w.Name == "Window" then
			w.Material = lit and Enum.Material.Neon or Enum.Material.SmoothPlastic
			w.Color = lit and C3(255, 206, 110) or C3(190, 214, 232)
		end
	end
end

---------------------------------------------------------------- the music box
local function sign(parent)
	local s = K.board(parent, CF(P.at(0, 16, 31.4)) * A(0, 180), "KEEP\nDANCING")
	s.Post:Destroy()
	s:ScaleTo(9.5)
	return s
end
-- hatch: 0 shut .. 1 sprung open (hinged on its back edge, on top at the front)
local function musicBox(parent, hatch)
	local g = group(parent, "Box")
	local function at(x, y, z) return P.at(x, y, z) end
	part(g, V3(76, BH, 60), CF(at(0, BH / 2, 0)), WOOD, Enum.Material.Wood, "Body")
	part(g, V3(80, 3, 64), CF(at(0, BH + 1.5, 0)), C3(244, 224, 196), Enum.Material.Wood, "Lid")
	part(g, V3(80, 2.4, 64), CF(at(0, 1.2, 0)), WOOD2, Enum.Material.Wood, "Foot")
	for _, y in ipairs({BH * 0.5}) do
		part(g, V3(77.4, 1.4, 61.4), CF(at(0, y + 5, 0)), GOLD, Enum.Material.Metal, "Trim")
		part(g, V3(77.4, 1.4, 61.4), CF(at(0, y - 9, 0)), GOLD, Enum.Material.Metal, "Trim")
	end
	for _, x in ipairs({-38.6, 38.6}) do for _, z in ipairs({-30.6, 30.6}) do
		ball(g, 5, at(x, 2.5, z), GOLD, Enum.Material.Metal, "Knob")
	end end
	-- the big lid, propped open behind her, with a mirror inside
	local hingeB = CF(at(0, BH + 3, -30))
	part(g, V3(80, 3, 56), hingeB * A(-102) * CF(0, 1.5, 28), WOOD2, Enum.Material.Wood, "BackLid")
	part(g, V3(72, 0.4, 48), hingeB * A(-102) * CF(0, -0.15, 28), GOLD, Enum.Material.Metal, "MirrorFrame")
	local mir = part(g, V3(66, 0.4, 42), hingeB * A(-102) * CF(0, -0.45, 28), C3(176, 214, 238), Enum.Material.SmoothPlastic, "Mirror")
	mir.Reflectance = 0.25
	-- velvet panel behind the sign, the keyhole's gold plate
	part(g, V3(56, 22, 0.6), CF(at(0, 16, 30.2)), VELVET, Enum.Material.Fabric, "Panel")
	-- turntable the ballerina stands on
	disc(g, CF(at(0, BH + 3.6, 0)), 22, 1.6, GOLD, Enum.Material.Metal, "Rim")
	disc(g, CF(at(0, BH + 4.4, 0)), 20, 1.6, PINK2, Enum.Material.Fabric, "Turntable")
	-- the hatch (her box): a dark hole in the lid's front and a flap hinged at its back edge
	local hz = 41 - 18 -- placeholder, hatch sits on the lid at the front-right
	local cx, cz, w, d = 22, 18, 20, 18
	part(g, V3(w, 0.4, d), CF(at(cx, BH + 3.1, cz)), C3(14, 8, 12), Enum.Material.SmoothPlastic, "Hole")
	local hinge = CF(at(cx, BH + 3.2, cz - d / 2))
	local flap = group(g, "Hatch")
	local open = hatch * 112
	part(flap, V3(w, 1.2, d), hinge * A(-open) * CF(0, 0.6, d / 2), PORCELAIN, Enum.Material.SmoothPlastic, "Flap")
	part(flap, V3(w - 2, 0.3, d - 2), hinge * A(-open) * CF(0, 1.3, d / 2), GOLD, Enum.Material.Metal, "Inlay")
	ball(flap, 2.4, (hinge * A(-open) * CF(0, 2.2, d - 2)).Position, GOLD, Enum.Material.Metal, "Latch")
	if hatch > 0.5 then
		local glow = part(g, V3(w - 2, 22, d - 2), CF(at(cx, BH + 14, cz)), C3(255, 226, 150), Enum.Material.Neon, "Glow")
		glow.Transparency = 0.7
	end
	return g
end

---------------------------------------------------------------- the ballerina
P.HEAD = 8.5
P.BIG = 1.3
local function cheeks(gui)
	for _, d in ipairs(gui:GetDescendants()) do
		if d.Name:match("^Brow") then d.BackgroundColor3 = C3(120, 70, 50); d.Size = UDim2.fromOffset(d.Size.X.Offset * 0.7, 8) end
	end
	for _, x in ipairs({80, 320}) do
		local c = Instance.new("Frame"); c.Name = "Cheek"; c.AnchorPoint = Vector2.new(0.5, 0.5); c.Position = UDim2.fromOffset(x, 196)
		c.Size = UDim2.fromOffset(64, 40); c.BackgroundColor3 = C3(250, 120, 140); c.BackgroundTransparency = 0.3; c.BorderSizePixel = 0; c.ZIndex = 0; c.Parent = gui
		local u = Instance.new("UICorner"); u.CornerRadius = UDim.new(0.5, 0); u.Parent = c
	end
end
-- a face made once on its own plate (motion scripts only move plates)
function P.face(head, preset)
	local old = head:FindFirstChild("BoldPlate"); if old then old:Destroy() end
	BF.apply(head, preset, 0)
	local pl = head.BoldPlate
	cheeks(pl.Bold)
	for _, w in ipairs(pl:GetChildren()) do if w:IsA("WeldConstraint") then w:Destroy() end end
	pl.Anchored = true; pl.Name = "Face_" .. preset
	return {plate = pl, gui = pl.Bold, offset = head.CFrame:ToObjectSpace(pl.CFrame)}
end
local function hand(parent, cf, curl) -- open palm, fingers along cf's -z
	local g = group(parent, "Hand")
	local function at(x, y, z) return (cf * CF(x, y, z)).Position end
	blob(g, V3(8, 2.6, 8), cf, PORCELAIN, nil, "Palm")
	for i, x in ipairs({-3, -1, 1, 3}) do
		local a, b = V3(x, 0, -3.6), V3(x * 1.15, -curl * 2, -9.5 + curl * 3)
		capsule(g, at(a.X, a.Y, a.Z), at(b.X, b.Y, b.Z), 1.9, PORCELAIN, "Finger")
	end
	capsule(g, at(-4.2, 0, 0), at(-7, 0, -4), 2.2, PORCELAIN, "Thumb")
	return g
end

-- pose: bend (deg forward at the waist), lean, key (deg), arms = {L, R} each = {hand target in the waist frame}, leg = raised-leg height, face, open (hatch)
local function ballerina(parent, f, pose)
	local g = group(parent, "Ballerina")
	local k = P.HEAD
	-- pointe leg and the raised leg
	local cr = pose.crouch or 0
	if cr > 0 then
		capsule(g, (f * CF(0, 1, 0)).Position, (f * CF(5, 11, 7)).Position, 5.2, PORCELAIN, "Leg")
		capsule(g, (f * CF(5, 11, 7)).Position, (f * CF(0, 24 - cr, 0)).Position, 5.2, PORCELAIN, "Leg")
	else
		capsule(g, (f * CF(0, 1, 0)).Position, (f * CF(0, 24, 0)).Position, 4.8, PORCELAIN, "Leg")
	end
	local f0 = f
	f = f * CF(0, -cr, 0)
	blob(g, V3(5, 5, 8), f0 * CF(0, 1.2, -1), PINK, Enum.Material.Fabric, "Slipper")
	local up = pose.leg or 0
	capsule(g, (f * CF(3, 26, -1)).Position, (f * CF(5, 28 + up * 12, -14 - up * 6)).Position, 5.4, PORCELAIN, "Leg")
	capsule(g, (f * CF(5, 28 + up * 12, -14 - up * 6)).Position, (f * CF(5, 24 + up * 24, -26 - up * 10)).Position, 4.6, PORCELAIN, "Shin")
	blob(g, V3(4.4, 4.4, 7), f * CF(5, 24 + up * 24, -29 - up * 10), PINK, Enum.Material.Fabric, "Slipper")
	-- the tutu: layered, ruffled
	for i = 0, 5 do
		disc(g, f * CF(0, 27 + i * 1.1, 0), 25 - i * 2.6, 1.5, i % 2 == 0 and TUTU or PINK2, Enum.Material.Fabric, "Tutu")
	end
	for a = 0, 345, 15 do
		ball(g, 3, (f * CF(math.sin(rad(a)) * 24.5, 27, math.cos(rad(a)) * 24.5)).Position, a % 30 == 0 and PINK2 or TUTU, Enum.Material.Fabric, "Scallop")
	end
	-- waist pivot: everything above leans and bends together
	local U = f * CF(0, 31, 0) * A(pose.bend or 0)
	local function ub(x, y, z) return (U * CF(x, y, z)).Position end
	blob(g, V3(13, 16, 10), U * CF(0, 8, 0), PINK, Enum.Material.Fabric, "Bodice")
	blob(g, V3(9, 3, 9), U * CF(0, 17, 0), PORCELAIN, nil, "Neck")
	for _, y in ipairs({3, 7, 11}) do part(g, V3(12, 0.5, 0.4), U * CF(0, y, 5.1), GOLD, Enum.Material.Metal, "Lace").Shape = Enum.PartType.Block end
	-- head with her face
	local hcf = U * CF(0, 24, 0.5)
	local h = part(g, V3(1.83, 0.87, 0.96) * k, hcf, PORCELAIN, nil, "Head")
	local m = Instance.new("SpecialMesh"); m.MeshType = Enum.MeshType.Head; m.Scale = V3(1.25, 1.25, 1.25); m.Parent = h
	h.CFrame = hcf * A(0, 180, 0) -- the Head mesh's face looks along -z of the part; turn it to +z
	BF.apply(h, pose.face or "neutral", 0)
	cheeks(h.BoldPlate.Bold)
	for _, d in ipairs(h:GetChildren()) do if d:IsA("BasePart") then d.Anchored = true end end
	-- hair: a cap behind the face, a bun, a tiara
	blob(g, V3(1.3, 1.1, 0.9) * k, hcf * CF(0, 0.12 * k, -0.2 * k), C3(70, 44, 36), nil, "Hair")
	ball(g, 0.5 * k, (hcf * CF(0, 0.62 * k, -0.34 * k)).Position, C3(70, 44, 36), nil, "Bun")
	for a = -50, 50, 25 do
		blob(g, V3(0.14, 0.26, 0.08) * k, hcf * CF(math.sin(rad(a)) * 0.5 * k, 0.5 * k + math.cos(rad(a)) * 0.05 * k, 0.02 * k) * A(0, 0, -a), GOLD, Enum.Material.Metal, "Tiara")
	end
	-- the golden key in her back
	local kc = U * CF(0, 6, -5.2) * A(0, 0, pose.key or 0)
	rod(g, (kc * CF(0, 0, 1)).Position, (kc * CF(0, 0, -9)).Position, 1.6, GOLD, Enum.Material.Metal, "KeyStem")
	for _, s in ipairs({-1, 1}) do
		blob(g, V3(8, 6.5, 1.4), kc * CF(s * 4.8, 0, -10), GOLD, Enum.Material.Metal, "KeyWing")
	end
	ball(g, 3.2, (kc * CF(0, 0, -9.4)).Position, GOLD, Enum.Material.Metal, "KeyKnob")
	-- arms: shoulder to elbow to a hand target (waist frame)
	for i, s in ipairs({-1, 1}) do
		local arm = pose.arms[i]
		local sh = ub(s * 7.5, 14.5, 0)
		local tgt
		if arm.world then tgt = P.at(arm.world.X, arm.world.Y, arm.world.Z)
		elseif arm.point then tgt = sh + (P.at(arm.point.X, arm.point.Y, arm.point.Z) - sh).Unit * arm.len
		else tgt = ub(arm[1], arm[2], arm[3]) end
		local el = (sh + tgt) / 2 + (U.RightVector * s * 2.5 + U.LookVector * -1) * (arm.bow or (sh - tgt).Magnitude * 0.07)
		capsule(g, sh, el, 5.2, PORCELAIN, "Arm"); capsule(g, el, tgt, 4.6, PORCELAIN, "Forearm")
		ball(g, 7, sh, PINK, Enum.Material.Fabric, "Puff")
		hand(g, CFrame.lookAt(tgt, tgt + (tgt - el).Unit) * A(arm.roll or 0, 0, 0) * A(0, 0, 0), arm.curl or 0.4).Name = "Hand"
	end
	local foot = f0.Position
	local c = g:GetPivot().Position
	g:ScaleTo(P.BIG)
	g:PivotTo(g:GetPivot() + (foot - (c + (foot - c) * P.BIG)))
	return g
end

---------------------------------------------------------------- dancers
local LOOKS_OF = {"Kid1", "Leo", "Kid2", "Dottie", "Kid3", "Rosie", "Kid4", "Ava", "Kid5", "Whip", "Kid6", "Mia", "Zest", "Axer2", "Mayor", "Juno"}
local function dancePose(r)
	local up = r:NextInteger(100, 165)
	local p = {Waist = A(r:NextInteger(-8, 4)), Neck = A(r:NextInteger(-8, 8)),
		LeftShoulder = A(r:NextInteger(30, 150), 0, r:NextInteger(0, 40)), RightShoulder = A(up, 0, -r:NextInteger(5, 40)),
		LeftElbow = A(r:NextInteger(0, 60)), RightElbow = A(r:NextInteger(0, 60)),
		LeftHip = A(r:NextInteger(10, 45)), LeftKnee = A(-r:NextInteger(10, 60)), RightHip = A(-r:NextInteger(0, 24)), RightKnee = A(-r:NextInteger(0, 30))}
	return p
end
local function turn(m, yaw)
	local at = CF(m.HumanoidRootPart.Position)
	m:PivotTo(at * A(0, yaw) * at:Inverse() * m:GetPivot())
	return m
end
P.SAM = V3(0, 0, 94)
P.REAL_NEAR, P.REAL_MAX = 62, 70
local function crowd(root)
	local g = group(root, "Crowd")
	local r = Random.new(5)
	local used = 0
	for z = -62, 128, 7.6 do
		for x = -118, 118, 7.6 do
			local px, pz = x + r:NextNumber(-2, 2) + (math.floor(z / 7.6) % 2) * 3.8, z + r:NextNumber(-2, 2)
			local d = math.sqrt(px * px + pz * pz)
			local nearBox = math.abs(px) < 46 and math.abs(pz) < 40
			local lane = math.abs(px - P.SAM.X) < 7 and pz > P.SAM.Z - 12 and pz < P.SAM.Z + 22
			if d < 128 and not nearBox and not lane and r:NextNumber() > 0.14 then
				local m
				local real = used < P.REAL_MAX and (Vector2.new(px, pz) - Vector2.new(P.SAM.X, P.SAM.Z)).Magnitude < P.REAL_NEAR
				if real then
					used += 1
					m = K.person(g, LOOKS_OF[used % #LOOKS_OF + 1], P.at(px, 0, pz), -1, dancePose(r), r:NextInteger(0, 2) == 0 and "worried" or "determined", "D" .. used)
					K.lighten(m)
					for _, bb in ipairs(m:GetDescendants()) do if bb:IsA("BillboardGui") then bb:Destroy() end end
					turn(m, r:NextInteger(-40, 40))
				else
					m = K.standIn(g, P.at(px, 0, pz), -150, r)
					local at = CF(P.at(px, 0, pz)); m:PivotTo(at * A(0, 180 + r:NextInteger(-35, 35)) * at:Inverse() * m:GetPivot())
				end
			end
		end
	end
	return g
end

---------------------------------------------------------------- stills
local function stageData(n)
	if n == 1 then -- opening: Sam dancing close, his shoe flying; the ballerina points straight at him
		return {light = "morning", hatch = 0, cam = V3(-14, 8, 116), look = V3(14, 27, 70), fov = 74,
			bal = {bend = 16, face = "neutral", key = 20, leg = 0.55, arms = {{0, 0, 0, point = V3(0.8, 6, 98), len = 70, curl = 0.1}, {6, 36, 8, bow = 7}}},
			heroes = {{"Sam", V3(0.8, 0, 98), 8, {Waist = A(-8), Neck = A(-6), LeftShoulder = A(150, 0, 20), RightShoulder = A(52, 0, -28), RightElbow = A(40), LeftElbow = A(24), LeftHip = A(46), LeftKnee = A(-56), RightHip = A(-8), RightKnee = A(-12)}, "scared"}},
			shoe = P.at(6, 8, 102)}
	elseif n == 2 then -- the whole plaza, two hundred dancing
		return {light = "morning", hatch = 0, cam = V3(46, 48, 150), look = V3(0, 36, 0), fov = 64,
			bal = {bend = 0, face = "neutral", key = 70, leg = 0.8, arms = {{-9, 36, 4, bow = 5}, {9, 36, 4, bow = 5}}},
			heroes = {{"Sam", P.SAM, -10, {Waist = A(-6), LeftShoulder = A(120, 0, 20), RightShoulder = A(60, 0, -20), LeftHip = A(40), LeftKnee = A(-50), RightHip = A(-10)}, "determined"}}}
	elseif n == 3 then -- her open hand comes down over Mom
		return {light = "morning", hatch = 0, cam = V3(78, 26, 108), look = V3(-6, 30, 48), fov = 62,
			bal = {bend = 62, crouch = 12, face = "neutral", key = 130, leg = 0.3, arms = {{0, 0, 0, world = V3(-10, 11, 52), curl = 0.2, roll = 90}, {8, 26, 30}}},
			heroes = {{"Mom", V3(-10, 0, 56), 25, {Waist = A(-6), LeftShoulder = A(70), RightShoulder = A(60), LeftHip = A(24), LeftKnee = A(-30), RightHip = A(-18)}, "scared"},
				{"Sam", V3(-2, 0, 62), -15, {LeftShoulder = A(120, 0, 15), RightShoulder = A(100, 0, -15)}, "scared"}}}
	end
	-- the end: the hatch has sprung open, she is delighted, Mom and Dad climb out dancing
	return {light = "dusk", hatch = 1, cam = V3(-30, 62, 150), look = V3(14, 44, 6), fov = 60,
		bal = {bend = 8, face = "joy", key = -50, leg = 0.8, arms = {{-9, 36, 6, bow = 5}, {9, 36, 6, bow = 5}}},
		heroes = {}, hatchPeople = true}
end

function P.stage(n)
	local root = workspace.Set.B3D
	local d = stageData(n)
	for _, name in ipairs({"Act", "Heroes"}) do local old = root:FindFirstChild(name); if old then old:Destroy() end end
	local act, heroes = group(root, "Act"), group(root, "Heroes")
	musicBox(act, d.hatch); sign(act)
	ballerina(act, CF(P.at(0, BH + 5.2, 0)), d.bal)
	if d.shoe then
		part(act, V3(1.1, 0.7, 2.1), CF(d.shoe) * A(20, 30, 40), C3(232, 84, 80), nil, "Shoe")
	end
	if d.hatchPeople then
		local up = {LeftShoulder = A(150, 0, 15), RightShoulder = A(150, 0, -15), LeftHip = A(30), LeftKnee = A(-40), RightHip = A(-10)}
		for i, nm in ipairs({"Mom", "Dad", "Sam"}) do
			turn(K.person(heroes, nm, P.at(12 + i * 10, BH + 3.4, 34 - i * 6 + (i - 1) * 4), 1, up, "joy"), -20 + i * 14)
		end
	else
		for _, h in ipairs(d.heroes) do turn(K.person(heroes, h[1], P.at(h[2].X, 0, h[2].Z), 1, h[4], h[5]), h[3]) end
	end
	for _, x in ipairs(heroes:GetDescendants()) do if x:IsA("BillboardGui") then x:Destroy() end end
	-- dancers standing where the camera is step out of the still
	local clear = {{Vector2.new(d.cam.X, d.cam.Z), 24}}
	for _, h in ipairs(d.heroes) do table.insert(clear, {Vector2.new(h[2].X, h[2].Z), 9}) end
	for _, a in ipairs(d.bal.arms) do if a.world then table.insert(clear, {Vector2.new(a.world.X, a.world.Z), 15}) end end
	for _, m in ipairs(root.Crowd:GetChildren()) do
		local p = m:GetPivot().Position - P.O
		local away = false
		for _, c in ipairs(clear) do if (Vector2.new(p.X, p.Z) - c[1]).Magnitude < c[2] then away = true end end
		away = away and math.abs(p.Y) < 500
		local was = m:GetAttribute("Away") == true
		if was ~= away then m:PivotTo(m:GetPivot() + V3(0, away and -3000 or 3000, 0)); m:SetAttribute("Away", away) end
	end
	P.windows(d.light == "dusk")
	B.light(d.light)
	return P.O + d.cam, P.O + d.look, d.fov
end

---------------------------------------------------------------- the state Play starts from (B3DM moves everything from here)
P.HATCH = V3(22, 37, 14)
P.CROWD, P.REAL = 200, 55
local function stopperLook(m)
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("Shirt") then d:Destroy() end
		if d:IsA("BasePart") and (d.Name == "UpperTorso" or d.Name == "LowerTorso" or d.Name == "LeftUpperArm" or d.Name == "RightUpperArm" or d.Name == "LeftLowerArm" or d.Name == "RightLowerArm") then d.Color = C3(255, 120, 20) end
	end
end
local function crowdPlay(root)
	local g = group(root, "Crowd")
	local r = Random.new(11)
	local cand = {}
	for z = -52, 118, 10.5 do
		for x = -108, 108, 10.5 do
			local px, pz = x + r:NextNumber(-2.5, 2.5) + (math.floor(z / 10.5) % 2) * 5, z + r:NextNumber(-2.5, 2.5)
			local nearBox = math.abs(px) < 48 and math.abs(pz) < 42
			local lane = math.abs(px) < 16 and pz > 50 and pz < 112
			if px * px + pz * pz < 112 * 112 and not nearBox and not lane then cand[#cand + 1] = Vector2.new(px, pz) end
		end
	end
	for i = #cand, 2, -1 do local j = r:NextInteger(1, i); cand[i], cand[j] = cand[j], cand[i] end
	local n = math.min(#cand, P.CROWD + 1)
	local hatch = Vector2.new(P.HATCH.X, P.HATCH.Z)
	local stopper = Vector2.new(-22, 52)
	-- who leaves: group A (110) at line 6 away from the heroes' ground, group B (30) at line 10 near the box, the rest stay; one orange stopper
	local order = {}
	for i = 1, n do order[i] = i end
	local picked, a, b = {}, 0, 0
	table.sort(order, function(x, y) return (cand[x] - hatch).Magnitude < (cand[y] - hatch).Magnitude end)
	for _, i in ipairs(order) do
		if b < 30 and (cand[i] - Vector2.new(0, 70)).Magnitude > 34 then picked[i] = "B"; b += 1 end
	end
	for i = 1, n do
		if not picked[i] and a < 110 and (cand[i] - Vector2.new(0, 78)).Magnitude > 30 and (cand[i] - stopper).Magnitude > 12 then picked[i] = "A"; a += 1 end
	end
	local real = 0
	local si
	for i = 1, n do if (cand[i] - stopper).Magnitude < (si and (cand[si] - stopper).Magnitude or 1e9) then si = i end end
	picked[si] = "S"
	local ea, eb = 0, 0
	for i = 1, n do
		local c = cand[i]
		local m
		local close = (c - Vector2.new(0, 80)).Magnitude < 44 or picked[i] == "S" or ((c - hatch).Magnitude < 60)
		if close and real < P.REAL then
			real += 1
			m = K.person(g, LOOKS_OF[real % #LOOKS_OF + 1], P.at(c.X, 0, c.Y), -1, dancePose(r), r:NextInteger(0, 2) == 0 and "worried" or "determined", "D" .. i)
			K.lighten(m)
			for _, bb in ipairs(m:GetDescendants()) do if bb:IsA("BillboardGui") then bb:Destroy() end end
			if picked[i] == "S" then stopperLook(m) end
			turn(m, r:NextInteger(-40, 40))
		else
			m = K.standIn(g, P.at(c.X, 0, c.Y), -150, r)
			local at = CF(P.at(c.X, 0, c.Y)); m:PivotTo(at * A(0, 180 + r:NextInteger(-35, 35)) * at:Inverse() * m:GetPivot())
		end
		m.Name = "D" .. i
		local kind = picked[i]
		m:SetAttribute("Kind", kind or "K")
		if kind == "A" then ea += 1; m:SetAttribute("Exit", 18.95 + (ea - 1) * 1.15 / 110); m:SetAttribute("Back", 51.6 + r:NextNumber(0, 2.2))
		elseif kind == "B" then eb += 1; m:SetAttribute("Exit", 30.9 + (eb - 1) * 1.7 / 30); m:SetAttribute("Back", 51.6 + r:NextNumber(0, 2.2))
		elseif kind == "S" then m:SetAttribute("Exit", 3.3); m:SetAttribute("Back", 53.0) end
	end
	return g
end

function P.play()
	local root = workspace.Set.B3D
	for _, name in ipairs({"Crowd", "Act", "Heroes", "Extras"}) do local o = root:FindFirstChild(name); if o then o:Destroy() end end
	crowdPlay(root)
	local act, heroes = group(root, "Act"), group(root, "Heroes")
	musicBox(act, 0); sign(act)
	local x = group(root, "Extras")
	-- the counter plaque on the box front
	local pl = part(x, V3(17, 8, 0.5), CF(P.at(25, 7.5, 30.6)), C3(30, 18, 24), Enum.Material.SmoothPlastic, "Plaque")
	local gui = Instance.new("SurfaceGui"); gui.Face = Enum.NormalId.Back; gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; gui.PixelsPerStud = 60; gui.LightInfluence = 0; gui.Parent = pl
	local t = Instance.new("TextLabel"); t.Name = "Count"; t.Size = UDim2.fromScale(1, 1); t.BackgroundTransparency = 1; t.Text = "200"; t.TextScaled = true
	t.Font = Enum.Font.LuckiestGuy; t.TextColor3 = GOLD; t.Parent = gui
	pl.CFrame = CF(P.at(25, 7.5, 30.6)) * A(0, 180)
	part(x, V3(18.6, 9.6, 0.4), CF(P.at(25, 7.5, 30.3)), GOLD, Enum.Material.Metal, "PlaqueFrame")
	part(x, V3(18, 22, 18), CF(P.at(22, 48, 14)), C3(255, 226, 150), Enum.Material.Neon, "Glow").Transparency = 1
	local shoe = group(x, "Shoe")
	part(shoe, V3(1.1, 0.7, 2.1), CF(P.at(0, 300, 0)), C3(232, 84, 80), nil, "ShoeTop")
	part(shoe, V3(1.2, 0.3, 2.2), CF(P.at(0, 299.6, 0)), C3(250, 250, 250), nil, "ShoeSole")
	local ring = part(x, V3(0.4, 20, 20), CF(P.at(0, 300, 0)) * A(0, 0, 90), C3(226, 206, 178), Enum.Material.SmoothPlastic, "Ring"); ring.Shape = Enum.PartType.Cylinder; ring.Transparency = 1
	for i = 1, 24 do ball(x, 1.4, P.at(0, 300 + i, 0), C3(255, 236, 160), Enum.Material.Neon, "Spark") end
	for _, h in ipairs({"Sam", "Mom", "Dad"}) do
		K.person(heroes, h, P.at(0, 0, 0), 1, {}, nil)
	end
	for _, d in ipairs(root:GetDescendants()) do if d:IsA("BillboardGui") then d:Destroy() end end
	P.windows(false)
	return #root:GetDescendants()
end

function P.build()
	rng = Random.new(7)
	local set = workspace.Set
	local old = set:FindFirstChild("B3D"); if old then old:Destroy() end
	local root = group(set, "B3D")
	town(root); crowd(root)
	for _, x in ipairs(root.Crowd:GetDescendants()) do if x:IsA("BillboardGui") then x:Destroy() end end
	P.stage(1)
	return #root:GetDescendants()
end
return P
