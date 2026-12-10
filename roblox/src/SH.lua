-- SH "Keep Shoveling" world: one snowy street in Frostbury, the hill road up to the giant's house, the church, the Drift and the giant.
-- Edit mode: require(mod:Clone()).build() -> workspace.Set.SH. Frame as SW: x right, z toward the camera (cameras at +z look -z),
-- y up from the snow top (0). Houses face +z. The hill rises behind the houses (-z) to a plateau (y 35, z < -100).
-- Everything that moves (Drift, giant, shovels, hat, plank, ramp, snow wall, bell snow) is placed per frame by SHM (client).
local V3, C3, CF, rad = Vector3.new, Color3.fromRGB, CFrame.new, math.rad
local RSt = game:GetService("ReplicatedStorage")
local P = require(RSt.B3P:Clone())
local MN = require(RSt.MN:Clone())
local K = P.kit
local S = {O = V3(6000, 300, -6000)}
local O = S.O
S.SAMX, S.GAPX = 0, 17.5               -- Sam's house centre; the gap where the hill road comes down
S.HZ = -8                              -- house fronts (facade plane)
S.CREST, S.TOP = -100, 25              -- plateau edge z, plateau height
S.GX, S.GZ = 36, -112                  -- the giant's spot on his driveway: ~18 studs right of the gap's camera axis (review fix 6)
S.CHX = -46                            -- church centre x
local function A(x, y, z) return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0)) end
local Sm, Sn, Wd, Pl, Fb, Cn = Enum.Material.SmoothPlastic, Enum.Material.Snow, Enum.Material.Wood, Enum.Material.Plastic, Enum.Material.Fabric, Enum.Material.Concrete
local SNOW, SLUSH = C3(236, 240, 248), C3(150, 150, 156)

local function put(parent, size, x, y, z, color, mat, name, rot)
	return K.part(parent, size, CF(O + V3(x, y, z)) * (rot or CF()), color, mat, name)
end
local function ball(parent, size, x, y, z, color, mat, name, rot)
	return K.blob(parent, size, CF(O + V3(x, y, z)) * (rot or CF()), color, mat, name)
end
local function quiet(m) for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then d.CanQuery = false end end end
local function label(p, face, str, color, bg)   -- boards face +z (the camera): pass NormalId.Back
	local g = Instance.new("SurfaceGui"); g.Face = face; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud = 60
	g.LightInfluence = 1; g.Parent = p
	local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundTransparency = bg and 0 or 1
	t.BackgroundColor3 = bg or C3(0, 0, 0); t.Text = str; t.TextScaled = true; t.Font = Enum.Font.FredokaOne; t.TextColor3 = color
	t.Parent = g
	return g
end
local function pine(g, x, z, h, y)
	y = y or 0
	put(g, V3(0.9, h * 0.3, 0.9), x, y + h * 0.15, z, C3(92, 64, 44), Wd, "Trunk")
	for i = 0, 2 do
		local w = h * (0.55 - i * 0.14)
		local c = K.part(g, V3(h * 0.34, w, w), CF(O + V3(x, y + h * (0.38 + i * 0.2), z)) * A(0, 0, 90), C3(48, 92, 66), Pl, "Pine")
		c.Shape = Enum.PartType.Cylinder
		local m = Instance.new("SpecialMesh"); m.MeshType = Enum.MeshType.FileMesh; m.MeshId = "rbxassetid://1033714"; m.Scale = V3(w, h * 0.34, w) * 0.5; m.Parent = c
		c.CFrame = CF(O + V3(x, y + h * (0.38 + i * 0.2), z))
		local cap = ball(g, V3(w * 0.55, h * 0.08, w * 0.55), x, y + h * (0.47 + i * 0.2), z, SNOW, Sn, "PineSnow")
		cap.CastShadow = false
	end
end

---------------------------------------------------------------- ground, street, hill
local function land(root)
	local g = K.group(root, "Land")
	put(g, V3(420, 2, 200), 0, -1, 40, SNOW, Sn, "Snow")                       -- town ground, z -60..140
	put(g, V3(420, 0.2, 12), 0, 0.05, 12, SLUSH, Enum.Material.Asphalt, "Street") -- cleared street z 6..18
	for _, z in ipairs({5.6, 18.4}) do put(g, V3(420, 0.6, 1.2), 0, 0.2, z, SNOW:Lerp(SLUSH, 0.25), Sn, "Bank") end
	put(g, V3(420, 0.15, 3), 0, 0.08, 3.5, C3(196, 196, 200), Cn, "Sidewalk")
	-- hill: a slope from z -22 (ground) to the crest at z -100 (y 35), then the plateau
	local run, rise = 78, S.TOP
	local len = math.sqrt(run * run + rise * rise)
	local ang = math.atan2(rise, run)
	put(g, V3(420, 6, len), 0, rise / 2 - 3 * math.cos(ang), -22 - run / 2 - 3 * math.sin(ang), SNOW, Sn, "Hill", A(ang * 180 / math.pi, 0, 0))
	put(g, V3(420, S.TOP, 160), 0, S.TOP / 2, S.CREST - 80, SNOW, Sn, "Plateau")
	-- the hill road: from the street at the gap up to the crest, then the giant's driveway (darker, swept)
	put(g, V3(9, 0.3, len), S.GAPX, rise / 2 + 0.15, -22 - run / 2, C3(206, 210, 220), Sn, "HillRoad", A(ang * 180 / math.pi, 0, 0))
	put(g, V3(9, 0.3, 16), S.GAPX, 0.12, -14, C3(206, 210, 220), Sn, "HillRoadFoot")
	put(g, V3(16, 0.3, 40), S.GX, S.TOP + 0.15, S.CREST - 22, C3(70, 70, 76), Enum.Material.Asphalt, "Driveway")
	-- pines on the slope and plateau, none on the road
	local rng = Random.new(7)
	for i = 1, 46 do
		local x = rng:NextInteger(-190, 190)
		if math.abs(x - S.GAPX) > 16 and math.abs(x - S.GX) > 30 then
			local z = rng:NextInteger(-150, -30)
			local y = z > S.CREST and (-22 - z) / run * rise or S.TOP
			if z < -22 then pine(g, x, z, rng:NextInteger(14, 24), math.max(0, y)) end
		end
	end
	-- grey overcast backdrop far behind the plateau (the sky dome does the rest)
	return g
end

-- the rule board: dark wood, gold FredokaOne, two lines; the giant's door copy is the same board at a bigger scale (review fix 8)
function S.signBoard(parent, at, k)
	local frame = put(parent, V3(4.6, 2.6, 0.2) * k, at.X, at.Y, at.Z - 0.12 * k, C3(230, 196, 120), Wd, "SignFrame")
	local b = put(parent, V3(4.2, 2.2, 0.3) * k, at.X, at.Y, at.Z, C3(48, 36, 28), Wd, "SignBoard")
	label(b, Enum.NormalId.Back, S.TEXT or "NEVER STOP\nSHOVELING", C3(255, 214, 92))
	return frame
end

---------------------------------------------------------------- the street's houses (MN.house, built at y 0.9 then lifted to O.Y)
local function houses(root)
	local g = K.group(root, "Houses")
	local old = MN.O
	MN.O = V3(O.X, 0.5, O.Z)
	local list = {
		{"Sam", S.SAMX, 20, 13, {col = C3(232, 210, 172), roof = SNOW, ridge = C3(255, 255, 255), door = C3(200, 40, 44), shutter = C3(150, 60, 56)}},
		{"Leo", -26, 16, 12, {col = C3(160, 186, 206), roof = SNOW, ridge = C3(255, 255, 255), door = C3(52, 110, 84), shutter = C3(236, 230, 216)}},
		{"Sage", 36, 18, 13, {col = C3(170, 196, 160), roof = SNOW, ridge = C3(255, 255, 255), door = C3(120, 70, 50), shutter = C3(80, 110, 80)}},
		{"Rose", 60, 16, 12, {col = C3(214, 160, 150), roof = SNOW, ridge = C3(255, 255, 255), door = C3(60, 80, 130), shutter = C3(250, 246, 238)}},
		{"Blue", -78, 16, 12, {col = C3(150, 160, 200), roof = SNOW, ridge = C3(255, 255, 255), door = C3(200, 150, 60), shutter = C3(250, 246, 238)}},
	}
	for _, h in ipairs(list) do
		local m = K.group(g, h[1])
		MN.house(m, "H", h[2], S.HZ, -1, h[3], h[4], 14, h[5])
	end
	MN.O = old
	g:PivotTo(g:GetPivot() + V3(0, O.Y - 0.9, 0))
	-- Sam's porch: deck, step, posts and rail (no roof: the hill must show above it)
	local pm = K.group(g, "Porch")
	put(pm, V3(14, 0.8, 5), S.SAMX, 0.4, S.HZ + 2.5, C3(160, 120, 84), Wd, "Deck")
	put(pm, V3(8, 0.4, 1.6), S.SAMX, 0.2, S.HZ + 5.8, C3(150, 112, 78), Wd, "Step")
	for _, x in ipairs({-6.6, 6.6}) do
		put(pm, V3(0.5, 3.2, 0.5), S.SAMX + x, 2.4, S.HZ + 4.7, C3(250, 246, 238), Wd, "Post")
		put(pm, V3(0.4, 0.35, 4.6), S.SAMX + x, 3.8, S.HZ + 2.5, C3(250, 246, 238), Wd, "Rail")
	end
	-- the rule sign over the door and the DAY 100 chalk board left of it
	S.SIGN = V3(S.SAMX, 9.7, S.HZ + 0.45)          -- over the door: above Sam's head in every porch shot at d ~10 (strip ~+-4.6 there)
	S.signBoard(pm, S.SIGN, 1.6)
	local board = put(pm, V3(2.2, 1.5, 0.2), S.SAMX - 3.0, 7.0, S.HZ + 0.5, C3(40, 52, 44), Enum.Material.Slate, "DayBoard")   -- beside the head line in porch shots
	label(board, Enum.NormalId.Back, "DAY\n100", C3(240, 240, 232))
	for _, m in ipairs({"FM_SIGN", "FM_BOARD"}) do
		local f = K.group(root, m)
		local at = m == "FM_SIGN" and S.SIGN or V3(S.SAMX - 3, 7.0, S.HZ + 0.6)
		local p = put(f, V3(1, 1, 1), at.X, at.Y, at.Z + 0.3, C3(0, 0, 0), Sm, "Mark")
		p.Transparency = 1; p.CanCollide = false
	end
	-- lamps and a parked snowy car along the street
	for _, x in ipairs({-40, -12, 26, 48}) do
		put(g, V3(0.5, 11, 0.5), x, 5.5, 2.2, C3(40, 44, 50), Enum.Material.Metal, "Lamp")
		local b = put(g, V3(1.4, 1.0, 1.4), x, 11.2, 2.2, C3(255, 226, 160), Enum.Material.Neon, "LampBulb")
		local l = Instance.new("PointLight"); l.Color = C3(255, 214, 150); l.Range = 18; l.Brightness = 0.6; l.Parent = b
	end
	return g
end

---------------------------------------------------------------- the church (screen-left end) with an open belfry and a bell
local function church(root)
	local g = K.group(root, "Church")
	local x, zf = S.CHX, -12
	local W = C3(244, 240, 232)
	put(g, V3(16, 10, 22), x, 5, zf - 11, W, Enum.Material.Plaster, "Nave")
	for _, s in ipairs({-1, 1}) do
		put(g, V3(10, 0.6, 24), x + s * 4.2, 12.3, zf - 11, SNOW, Sn, "Roof", A(0, 0, -s * 34))
	end
	put(g, V3(6, 13, 6), x, 6.5, zf + 1, W, Enum.Material.Plaster, "Tower")
	for _, p in ipairs({{-2.6, -2.6}, {2.6, -2.6}, {-2.6, 2.6}, {2.6, 2.6}}) do put(g, V3(0.8, 5, 0.8), x + p[1], 15.5, zf + 1 + p[2], W, Enum.Material.Plaster, "Belfry") end
	put(g, V3(6.6, 0.8, 6.6), x, 18.4, zf + 1, W, Enum.Material.Plaster, "BelfryTop")
	local sp = put(g, V3(5.4, 8, 5.4), x, 23, zf + 1, C3(120, 60, 50), Enum.Material.RoofShingles, "Spire")
	local m = Instance.new("SpecialMesh"); m.MeshType = Enum.MeshType.FileMesh; m.MeshId = "rbxassetid://1033714"; m.Scale = V3(3.2, 8, 3.2); m.Parent = sp
	local bell = put(g, V3(2.6, 2.4, 2.6), x, 15.4, zf + 1, C3(214, 170, 70), Enum.Material.Metal, "Bell")
	local bm = Instance.new("SpecialMesh"); bm.MeshType = Enum.MeshType.FileMesh; bm.MeshId = "rbxassetid://1033714"; bm.Scale = V3(1.6, 2.4, 1.6); bm.Parent = bell
	put(g, V3(4.0, 6.5, 0.4), x, 3.25, zf + 4.2, C3(120, 70, 46), Wd, "ChurchDoor")
	for _, s in ipairs({-1, 1}) do put(g, V3(2, 4, 0.3), x + s * 5.5, 5.5, zf + 0.15, C3(120, 150, 200), Enum.Material.Glass, "ChurchWin") end
	local f = K.group(root, "FM_BELL")
	local p = put(f, V3(1, 1, 1), x, 15.4, zf + 1, C3(0, 0, 0), Sm, "Mark"); p.Transparency = 1
	return g
end

---------------------------------------------------------------- the giant's house on the plateau (an MN house at 3x), fence, door sign
local function giantHome(root)
	local g = K.group(root, "GiantHome")
	local m = K.group(g, "House")
	local old = MN.O
	MN.O = V3(O.X, 0.5, O.Z)
	MN.house(m, "H", 0, 0, -1, 18, 13, 14, {col = C3(150, 162, 182), roof = SNOW, ridge = C3(255, 255, 255), door = C3(110, 64, 44), shutter = C3(70, 80, 100), far = true})
	MN.O = old
	m:ScaleTo(3)
	local cf = m:GetBoundingBox()
	-- facade plane of the 3x house at z = CREST - 42; centred on the driveway
	local _, size = m:GetBoundingBox()
	m:PivotTo(m:GetPivot() + (O + V3(S.GX, S.TOP + size.Y / 2 - 0.3, S.CREST - 42 - size.Z / 2) - cf.Position))
	-- the sign on his door: find the door and hang a board on it
	local door
	for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") and d.Name == "HDoor" then door = d end end
	local dp = door.Position
	local f = K.group(root, "FM_DOORSIGN")
	local mk = K.part(f, V3(1, 1, 1), CF(dp + V3(0, 2.6, 1.2)), C3(0, 0, 0), Sm, "Mark"); mk.Transparency = 1
	S.DOOR = dp - O
	-- white picket fence along the plateau edge (giant scale, 6 high), open at the driveway
	for x = -60, 90, 3 do
		if math.abs(x - S.GX) > 9 then
			put(g, V3(0.8, 6, 0.4), x, S.TOP + 3, S.CREST - 4, C3(250, 248, 242), Wd, "Picket")
		end
	end
	for _, y in ipairs({1.8, 4.4}) do
		put(g, V3(70, 0.6, 0.3), S.GX - 44, S.TOP + y, S.CREST - 4.3, C3(250, 248, 242), Wd, "FenceRail")
		put(g, V3(70, 0.6, 0.3), S.GX + 44, S.TOP + y, S.CREST - 4.3, C3(250, 248, 242), Wd, "FenceRail")
	end
	return g
end

---------------------------------------------------------------- props that move: each is a Model in Props, first child = primary
local function shovel(parent, name, color)
	local m = K.group(parent, name)
	put(m, V3(0.22, 0.22, 4.2), 0, 0, 0, C3(150, 104, 64), Wd, "Handle")         -- along z: z = 0 is the grip, blade at -2.6
	put(m, V3(0.9, 0.2, 0.2), 0, 0, 2.05, C3(40, 40, 44), Pl, "Grip")
	put(m, V3(1.1, 0.12, 1.0), 0, -0.05, -2.55, color, Enum.Material.Metal, "Blade")
	return m
end
local function props(root)
	local g = K.group(root, "Props")
	for name, col in pairs({ShovelSam = C3(220, 60, 50), ShovelDad = C3(60, 110, 190), ShovelMom = C3(70, 150, 90), ShovelJuno = C3(230, 170, 40), ShovelLeo = C3(150, 90, 190)}) do
		shovel(g, name, col)
	end
	local hat = K.group(g, "Hat")    -- Dad's woolly hat
	ball(hat, V3(1.7, 1.2, 1.7), 0, 0, 0, C3(200, 50, 50), Fb, "HatBody")
	put(hat, V3(1.75, 0.3, 1.75), 0, -0.4, 0, C3(240, 236, 228), Fb, "HatBand")
	ball(hat, V3(0.6, 0.6, 0.6), 0, 0.7, 0, C3(240, 236, 228), Fb, "Pompom")
	local plank = K.group(g, "Plank")
	put(plank, V3(1.4, 0.25, 7), 0, 0, 0, C3(176, 130, 86), Wd, "Plank")
	local ramp = K.group(g, "Ramp")  -- pivot = the low end on the ground; rises along +z... built along -z (toward the hill)
	put(ramp, V3(3.2, 0.3, 9), 0, 0, 0, C3(170, 124, 80), Wd, "RampDeck")
	for _, x in ipairs({-1.4, 1.4}) do put(ramp, V3(0.3, 0.5, 9), x, 0.3, 0, C3(130, 92, 60), Wd, "RampEdge") end
	put(ramp, V3(3.0, 0.1, 8.6), 0, 0.2, 0, SNOW, Sn, "RampSnow")
	local ds = K.group(g, "DoorSign")       -- the giant's copy of the town sign, x2.6 (on his door from the 16.2 cut)
	S.signBoard(ds, V3(0, 0, 0), 2.6)
	local chunk = K.group(g, "WarmChunk")
	ball(chunk, V3(1.3, 0.8, 1.1), 0, 0, 0, C3(244, 246, 250), Sn, "Chunk")
	-- the drift wall in front of the houses: one long bank, raised by SHM (level = height in studs)
	local wall = K.group(g, "SnowWall")      -- two banks: west of Sam's porch, east of the hill-road gap (the porch and the road stay dug out)
	put(wall, V3(92, 1, 4), -54, 0, S.HZ + 2.5, SNOW, Sn, "Wall")
	put(wall, V3(72, 1, 4), 64, 0, S.HZ + 2.5, SNOW, Sn, "Wall")
	local wall2 = K.group(g, "SnowWall2")   -- the crest wall of snow that slams down (line 11)
	ball(wall2, V3(40, 10, 10), 0, 0, 0, SNOW, Sn, "Slab")
	local bs = K.group(g, "BellSnow")       -- the drift that swallows the belfry
	ball(bs, V3(10, 9, 10), 0, 0, 0, SNOW, Sn, "Mound")
	local deck = K.group(g, "CloudDeck")    -- a grey overcast ceiling: blocks the sun (no shadows) and reads as a grey sky; slides away on line 15
	put(deck, V3(2400, 2, 2400), 0, 0, 0, C3(150, 154, 162), Enum.Material.Neon, "Deck")   -- self-lit: reads as a light grey sky
	local heap = K.group(g, "Heap")         -- snow piling on the giant's driveway (it gets "dirty")
	ball(heap, V3(10, 3, 8), 0, 0, 0, SNOW, Sn, "Heap")
	return g
end

---------------------------------------------------------------- the Drift: a snowbank with coal eyes. Origin = ground centre; front = +Z; s = 1 is knee-high
local function drift(root)
	local m = K.group(root, "Drift")
	local o = put(m, V3(0.2, 0.2, 0.2), 0, 0, 0, C3(255, 255, 255), Sm, "DriftRoot"); o.Transparency = 1
	local function bit(kind, size, x, y, z, color, mat)
		local p = ball(m, size, x, y, z, color, mat, kind); p:SetAttribute("k", kind); return p
	end
	bit("Body", V3(3.0, 1.7, 2.4), 0, 0.5, 0, SNOW, Sn)
	bit("Body", V3(1.8, 1.4, 1.6), -0.9, 0.7, -0.4, SNOW, Sn)
	bit("Body", V3(1.6, 1.2, 1.4), 1.0, 0.6, -0.3, SNOW, Sn)
	bit("Eye", V3(0.38, 0.42, 0.25), -0.42, 1.05, 1.06, C3(20, 20, 24), Pl)
	bit("Eye", V3(0.38, 0.42, 0.25), 0.42, 1.05, 1.06, C3(20, 20, 24), Pl)
	bit("Mouth", V3(1.0, 0.24, 0.2), 0, 0.62, 1.14, C3(40, 40, 52), Sm)
	return m
end

---------------------------------------------------------------- the giant: blocky, 36 studs. Origin = between the feet; front = +Z. Parts carry k = kind
local function giant(root)
	local m = K.group(root, "Giant")
	local o = put(m, V3(0.2, 0.2, 0.2), 0, 0, 0, C3(255, 255, 255), Sm, "GiantRoot"); o.Transparency = 1
	local SKIN, COAT, PANTS, HAT = C3(234, 184, 140), C3(170, 50, 44), C3(60, 66, 90), C3(240, 190, 50)
	local function bit(kind, size, x, y, z, color, mat, rot)
		local p = put(m, size, x, y, z, color, mat or Pl, kind, rot); p:SetAttribute("k", kind); return p
	end
	for _, s in ipairs({-1, 1}) do
		local k = s < 0 and "LegL" or "LegR"
		bit(k, V3(4, 13, 4.2), s * 2.4, 7.5, 0, PANTS, Fb)
		bit(k, V3(4.4, 2, 5.6), s * 2.4, 1, 0.6, C3(60, 40, 30), Pl)     -- boot
	end
	bit("Torso", V3(10.4, 12, 5.4), 0, 20, 0, COAT, Fb)
	bit("Torso", V3(1.0, 11, 0.3), 0, 20, 2.75, C3(120, 34, 30), Fb)          -- coat seam
	bit("Torso", V3(10.6, 1.3, 5.6), 0, 14.6, 0, C3(50, 36, 28), Pl)            -- belt
	bit("Scarf", V3(8.4, 2, 6.4), 0, 26.4, 0, C3(60, 140, 200), Fb)
	bit("Scarf", V3(2.4, 6, 0.6), 2.4, 23.2, 3.1, C3(60, 140, 200), Fb)
	bit("Head", V3(7.6, 7.2, 6.4), 0, 31.2, 0, SKIN, Pl)
	bit("Hat", V3(8.0, 3.2, 6.8), 0, 35.6, 0, HAT, Fb)
	bit("Hat", V3(8.2, 1.2, 7.0), 0, 34.2, 0, C3(250, 246, 236), Fb)
	local pp = ball(m, V3(2.4, 2.4, 2.4), 0, 37.8, 0, C3(250, 246, 236), Fb, "Hat"); pp:SetAttribute("k", "Hat")
	bit("Nose", V3(1.4, 1.6, 1.2), 0, 31.0, 3.6, C3(220, 150, 120), Pl)
	for _, s in ipairs({-1, 1}) do
		bit("Eye", V3(1.1, 1.3, 0.3), s * 1.7, 32.4, 3.25, C3(24, 20, 20), Pl)
		bit(s < 0 and "BrowL" or "BrowR", V3(2.2, 0.55, 0.4), s * 1.7, 33.9, 3.3, C3(90, 60, 40), Pl)
		bit(s < 0 and "ArmL" or "ArmR", V3(3, 11, 3.2), s * 6.7, 20.5, 0, COAT, Fb)
		bit(s < 0 and "ArmL" or "ArmR", V3(3, 2.4, 3.2), s * 6.7, 14.0, 0, SKIN, Pl)   -- hand
	end
	bit("Mouth", V3(3.0, 0.6, 0.3), 0, 29.0, 3.25, C3(70, 30, 30), Pl)
	-- the shovel, held in both hands in front: shaft along y when the arms hang; blade at the bottom
	bit("Shovel", V3(0.9, 20, 0.9), 0, 11.5, 4.2, C3(150, 104, 64), Wd)
	bit("Shovel", V3(8, 0.6, 7), 0, 1.6, 6.8, C3(120, 124, 132), Enum.Material.Metal, A(-20, 0, 0))
	return m
end


-- the open lit window room in Rose's house (Keep Knitting: Grandma; Keep Whistling: the baby brother)
local function windowRoom(root)
	-- Grandma's open window: the right window of Rose's house becomes a lit room she leans out of
	local rose = root.Houses.Rose
	local H = rose.H
	local col, mat = H.Color, H.Material
	local function blk(n, size, x, y, z) local b = put(rose, size, x, y, z, col, mat, n); return b end
	H:Destroy()
	local rx0, rx1, wy0, wy1 = 62.2, 67.0, 5.2, 9.2                               -- room width and the window opening
	blk("H", V3(rx0 - 52, 12, 14), (52 + rx0) / 2, 6, -15)
	blk("H", V3(68 - rx1, 12, 14), (rx1 + 68) / 2, 6, -15)
	blk("H", V3(rx1 - rx0, 1, 14), 64.6, 11.5, -15)
	blk("H", V3(rx1 - rx0, 11, 10), 64.6, 5.5, -17)
	blk("H", V3(rx1 - rx0, 1, 4), 64.6, 0.5, -10)
	blk("HWall", V3(rx1 - rx0, wy0 - 1, 0.3), 64.6, (1 + wy0) / 2, -8.15)
	blk("HWall", V3(rx1 - rx0, 11 - wy1, 0.3), 64.6, (wy1 + 11) / 2, -8.15)
	blk("HWall", V3(62.7 - rx0, wy1 - wy0, 0.3), (rx0 + 62.7) / 2, (wy0 + wy1) / 2, -8.15)
	blk("HWall", V3(rx1 - 66.5, wy1 - wy0, 0.3), (66.5 + rx1) / 2, (wy0 + wy1) / 2, -8.15)
	local back = put(rose, V3(rx1 - rx0, 10, 0.2), 64.6, 6, -11.9, C3(240, 222, 186), Enum.Material.Fabric, "RoomWall")   -- warm wallpaper inside
	local lamp = Instance.new("PointLight"); lamp.Color = C3(255, 200, 140); lamp.Range = 10; lamp.Brightness = 1.2; lamp.Parent = back
	for _, d in ipairs(rose:GetDescendants()) do
		if d:IsA("BasePart") then
			local r = d.Position - O
			local inWin = math.abs(r.X - 64.6) < 2.3 and r.Y > wy0 and r.Y < wy1 and r.Z > -8.3
			if inWin and (d.Name == "HWin" or d.Name == "HMullV" or d.Name == "HMullH") then d:Destroy()
			elseif inWin and d.Name == "HWinFrame" then                    -- a solid backing block: becomes 4 bars round the opening
				local w, h, z = d.Size.X, d.Size.Y, r.Z
				for _, bar in ipairs({{w, 0.4, 0, (h - 0.4) / 2}, {w, 0.4, 0, -(h - 0.4) / 2}, {0.4, h, (w - 0.4) / 2, 0}, {0.4, h, -(w - 0.4) / 2, 0}}) do
					put(rose, V3(bar[1], bar[2], d.Size.Z), r.X + bar[3], r.Y + bar[4], z, d.Color, d.Material, "HWinFrame")
				end
				d:Destroy()
			elseif d.Name == "HSiding" and math.abs(r.Z + 8) < 0.2 and r.Y > wy0 - 0.1 and r.Y < wy1 + 0.1 and d.Size.X > 10 then
				local x0, x1 = r.X - d.Size.X / 2, r.X + d.Size.X / 2      -- split the strip around the opening
				put(rose, V3(62.7 - x0, d.Size.Y, d.Size.Z), (x0 + 62.7) / 2, r.Y, r.Z, d.Color, d.Material, "HSiding")
				put(rose, V3(x1 - 66.5, d.Size.Y, d.Size.Z), (66.5 + x1) / 2, r.Y, r.Z, d.Color, d.Material, "HSiding")
				d:Destroy()
			end
		end
	end
	S.GWIN = V3(64.6, 7.2, -8)
end

---------------------------------------------------------------- Keep Knitting extras (build{knit = true}); props are parked until a story places them
S.RED, S.CREAM = C3(196, 48, 52), C3(238, 226, 200)
S.SCARF = {x0 = -112, x1 = 80, z = 2.0}   -- the scarf lies on the snow along the house side of the sidewalk, one segment per stud
local function knit(root)
	local ch = K.group(root, "Chain_Scarf")
	local i = 0
	for x = S.SCARF.x0, S.SCARF.x1 do
		i += 1
		local c = (i % 3 == 0) and S.CREAM or S.RED                                -- two red, one cream: reads as knitted stripes
		local p = put(ch, V3(1.02, 0.22, 1.5), x, 0.11, S.SCARF.z, c, Fb, "Seg")
		p:SetAttribute("i", i)
	end
	local g = root.Props
	local nd = K.group(g, "Needles")                                              -- origin = the first needle's centre; long axis along z
	put(nd, V3(0.12, 0.12, 1.8), -0.12, 0, 0, C3(222, 196, 120), Wd, "NeedleL", A(0, 14, 0))
	put(nd, V3(0.12, 0.12, 1.8), 0.12, 0, 0, C3(222, 196, 120), Wd, "NeedleR", A(0, -14, 0))
	put(nd, V3(0.7, 0.55, 0.1), 0, -0.3, -0.15, S.RED, Fb, "Work")              -- the few knitted rows: a thin panel hanging under the needles                -- the few rows on the needles
	local lp = K.group(g, "Loop")                                                 -- a dropped stitch: a strand and its loop, hanging down (origin = top)
	put(lp, V3(0.1, 1.1, 0.1), 0, -0.55, 0, S.RED, Fb, "Strand")
	ball(lp, V3(0.45, 0.45, 0.12), 0, -1.2, 0, S.RED, Fb, "Ring")
	local fr = K.group(g, "Frost")                                                -- grows from the window's lower-left corner (Part scales it)
	local f = put(fr, V3(3.8, 4.0, 0.06), 0, 0, 0, C3(196, 224, 255), Sm, "Pane"); f.Transparency = 1   -- carries the decal only
	local dc = game:GetService("ServerStorage").KnitAssets.FrostDecal:Clone(); dc.Texture = "rbxassetid://19514583"; dc.Face = Enum.NormalId.Back; dc.Parent = f   -- store decal "Window Frost" (decal 19514584 = image 19514583), faces the street
	local fg = K.group(g, "Fog")                                                  -- the Cold: a slow white bank across the end of the street
	local core = put(fg, V3(4, 34, 140), 0, 17, 0, C3(196, 216, 245), Enum.Material.Neon, "Core"); core.Transparency = 0.7   -- faint icy wall behind the mist
	local e = Instance.new("ParticleEmitter"); e.Texture = "rbxasset://textures/particles/smoke_main.dds"   -- rolling mist in front of it
	e.Color = ColorSequence.new(C3(222, 234, 250)); e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 10), NumberSequenceKeypoint.new(1, 22)})
	e.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.35), NumberSequenceKeypoint.new(1, 1)})
	e.Rate = 40; e.Lifetime = NumberRange.new(6, 9); e.Speed = NumberRange.new(1, 3); e.EmissionDirection = Enum.NormalId.Right
	e.RotSpeed = NumberRange.new(-10, 10); e.Rotation = NumberRange.new(0, 360); e.LightEmission = 0.3; e.Parent = core
	for _, n in ipairs({"StrandA", "StrandB", "StrandC"}) do                               -- yarn from the needles: down to the snow (A), along it to the laid scarf (B)
		put(K.group(g, n), V3(0.14, 0.14, 1), 0, 0, 0, S.RED, Fb, "Yarn")
	end
	for _, d in ipairs(root:GetDescendants()) do                                 -- the street lamp at x -12 stands in the walk shots' frame
		if d:IsA("BasePart") and d.Name:find("Lamp") and (math.abs(d.Position.X - (O.X - 12)) < 1.5 or math.abs(d.Position.X - (O.X + 48)) < 1.5) then d:Destroy() end   -- and x 48: Sam walks past it on line 5
	end
	-- the dog: a store mesh (Creator Store "Beagle" by cube3D, id 83287164348174, kept in ServerStorage.KnitAssets); nose along -Z
	local src = game:GetService("ServerStorage").KnitAssets.Beagle:FindFirstChild("body_geom", true)
	local dog = src:Clone(); dog.Name = "Beagle"; dog.Anchored = true; dog.CanCollide = false
	dog.Parent = K.group(g, "DogBody")
	-- the crowd's needles (lines 8-11): copies of Sam's pair
	for _, n in ipairs({"Mom", "Dad", "Leo", "Juno", "Grandpa"}) do local c = nd:Clone(); c.Name = "Needles" .. n; c.Parent = g end
	-- the cat and the biggest ball of yarn on earth: Studio-generated meshes (generate_mesh, 2026-12-10) kept in ServerStorage.KnitAssets; noses along -Z
	local KA = game:GetService("ServerStorage").KnitAssets
	for _, spec in ipairs({{"Cat", 2.9}, {"YarnBall", 2.5}}) do
		local mp = KA[spec[1]]:FindFirstChild("body_geom", true):Clone()
		mp.Name = spec[1]; mp.Anchored = true; mp.CanCollide = false; mp.Size = mp.Size * spec[2]; mp.CFrame = CF(mp.Position)
		mp.Parent = K.group(g, spec[1])
	end
	-- knitted cosies on three chimneys (they shake loose on line 10): origin = the cosy's centre
	for _, h in ipairs({"Sam", "Leo", "Sage"}) do
		local cz = K.group(g, "Cosy" .. h)                                -- a generated knitted beanie (generate_mesh 2026-12-10, asset 105506957361538)
		local mp = KA.Beanie:FindFirstChild("body_geom", true):Clone()
		mp.Name = "Beanie"; mp.Anchored = true; mp.CanCollide = false; mp.Size = mp.Size * 1.15; mp.CFrame = CF(mp.Position); mp.Parent = cz
	end
	windowRoom(root)
end


---------------------------------------------------------------- Keep Whistling extras (build{whistle = true}): lamp creatures, the open window, cap
-- The lamp: generated mesh (generate_mesh 2026-12-11, ServerStorage.WhistleAssets.Lamp: head, pole, base). One chain "Lamps":
-- per lamp a base, 5 pole segments and the head (attributes L = lamp, k = B|S1..S5|H), placed every frame by the story.
S.LAMPSEG, S.LAMPBASE = 1.3, 2.0                 -- pole segment length; pole starts this high above the base's foot
S.LAMPS = {{-40, 0.6}, {-20, 0.6}, {-4, 0.6}, {14, 0.6}, {30, 0.6}, {46, 0.6}, {78, 0.6},
	{-30, 22}, {-12, 22}, {6, 22}, {22, 22}, {40, 22}, {58, 22}, {70.5, -3}}   -- 14 = the lamp in our yard that never lies down
local function whistle(root)
	windowRoom(root)
	for _, d in ipairs(root:GetDescendants()) do                                 -- the old box lamps and the DAY board go
		if d:IsA("BasePart") and (d.Name == "Lamp" or d.Name == "LampBulb" or d.Name == "DayBoard") then d:Destroy() end
	end
	local src = game:GetService("ServerStorage").WhistleAssets.Lamp
	local src2 = game:GetService("ServerStorage").WhistleAssets.Lamp2            -- single-lantern lamp (second generation): its lantern and base; the slim pole from the first
	local hs, ps, bs = src2:FindFirstChild("lantern_geom", true), src:FindFirstChild("pole_geom", true), src2:FindFirstChild("base_geom", true)
	local ch = K.group(root, "Chain_Lamps")
	local i = 0
	local function add(mesh, size, L, k, cf)
		i += 1
		local p = mesh:Clone(); p.Name = "Lamp" .. k; p.Anchored = true; p.CanCollide = false; p.Size = size; p.CFrame = cf
		p:SetAttribute("i", i); p:SetAttribute("L", L); p:SetAttribute("k", k); p.Parent = ch
		return p
	end
	for L, at in ipairs(S.LAMPS) do
		local x, z = at[1], at[2]
		add(bs, bs.Size * 1.3, L, "B", CF(O + V3(x, bs.Size.Y * 0.65, z)))
		for k = 1, 5 do add(ps, V3(0.36, S.LAMPSEG + 0.06, 0.36), L, "S" .. k, CF(O + V3(x, S.LAMPBASE + (k - 0.5) * S.LAMPSEG, z))) end
		local h = add(hs, hs.Size * 1.15, L, "H", CF(O + V3(x, S.LAMPBASE + 5 * S.LAMPSEG + hs.Size.Y * 0.575, z)))
		local l = Instance.new("PointLight"); l.Name = "Glow"; l.Color = C3(255, 206, 140); l.Range = 16; l.Brightness = 1.2; l.Shadows = false; l.Parent = h
		for k = 1, 4 do                                                            -- glowing glass: the mesh texture cannot glow, four thin neon panes over its glass
			i += 1
			local p = Instance.new("Part"); p.Name = "LampP" .. k; p.Anchored = true; p.CanCollide = false; p.CastShadow = false
			p.Material = Enum.Material.Neon; p.Color = C3(255, 178, 92); p.Transparency = 0.15; p.Size = V3(0.98, 1.6, 0.05); p.CFrame = h.CFrame
			p:SetAttribute("i", i); p:SetAttribute("L", L); p:SetAttribute("k", "P" .. k); p.Parent = ch
		end
	end
	S.HEADH = hs.Size.Y * 1.15
	-- the flat cap (Grandpa's little brother; generated mesh) as a prop: parked until the story puts it on his head or drops it
	local cap = game:GetService("ServerStorage").WhistleAssets:FindFirstChild("Cap")
	if cap then
		local mp = cap:FindFirstChild("body_geom", true):Clone(); mp.Name = "Cap"; mp.Anchored = true; mp.CanCollide = false; mp.CFrame = CF(mp.Position)
		mp.Parent = K.group(root.Props, "Cap")
	end
	-- the rule sign on our house (Rose's), left of the lit window
	local sg = K.group(root, "WhistleSign")
	S.SIGN = V3(56.5, 10.4, S.HZ + 0.45)
	S.signBoard(sg, S.SIGN, 1.4)
end

function S.build(opts)
	opts = opts or {}
	S.TEXT = opts.sign
	local set = workspace.Set
	local old = set:FindFirstChild("SH"); if old then old:Destroy() end
	local root = K.group(set, "SH")
	land(root); houses(root); church(root); giantHome(root); props(root); drift(root); giant(root)
	if opts.knit then knit(root) end
	if opts.whistle then whistle(root) end
	local hg = K.group(root, "Heroes")
	local x = -8
	for _, name in ipairs({"Sam", "Dad", "Mom", "Grandpa", "Juno", "Leo"}) do
		K.person(hg, name, O + V3(x, 0, 10), 1, {}, nil, name)
		x += 3.2
	end
	if opts.knit then K.person(hg, "Dottie", O + V3(x, 0, 10), 1, {}, nil, "Grandma") end   -- Keep Knitting's Grandma (white bun, cardigan)
	if opts.whistle then                                                         -- Keep Whistling: the toddler brother, Grandpa's little brother, the lamp people
		for _, c in ipairs({{"Pip", "Baby"}, {"LilBro", "Bro"}, {"Otto", "Otto"}, {"Whip", "Whip"}, {"Grey", "Grey"}}) do
			K.person(hg, c[1], O + V3(x, 0, 10), 1, {}, nil, c[2]); x += 3.2
		end
		for _, a in ipairs(hg.Bro:GetChildren()) do if a:IsA("Accessory") then a:Destroy() end end   -- his flat cap (a prop) replaces the wild hair
	end
	-- falling snow over the street (a slow, soft emitter; the only non-scripted motion)
	local sky = put(root, V3(160, 1, 90), 0, 40, 0, C3(255, 255, 255), Sm, "SnowSky"); sky.Transparency = 1
	local e = Instance.new("ParticleEmitter"); e.Name = "E"; e.Texture = "rbxasset://textures/particles/smoke_main.dds"   -- soft dots (sparkles_main flashed stars on faces)
	e.Color = ColorSequence.new(C3(255, 255, 255)); e.Size = NumberSequence.new(0.22); e.Rate = 260; e.Lifetime = NumberRange.new(9, 12)
	e.Speed = NumberRange.new(4, 6); e.SpreadAngle = Vector2.new(15, 15); e.EmissionDirection = Enum.NormalId.Bottom; e.LightEmission = 0
	e.Parent = sky
	quiet(root)
	for _, d in ipairs(root.Heroes:GetDescendants()) do if d:IsA("BasePart") then d.CanQuery = true end end
	return #root:GetDescendants()
end
return S
