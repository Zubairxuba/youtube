-- "The Gingerbread House" set (ReplicatedStorage.GB). Built once in Edit: require(GB).build() -> workspace.Set.GB.
-- Uses the textured street (MN) with houses C and D swapped for two of our own: REAL (Sam's, x 22) and LEO (x 48), a front-yard table with
-- the gingerbread copy, and every story state as a runtime toggle (server calls replicate; GB.reset() restores all of them).
-- Camera side is -z (screen-right = -x). Local coords: W(x, y, z), y is the world height (ground FLOOR = 0.9).
local V3, C3 = Vector3.new, Color3.fromRGB
local RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local MN = require(RS:WaitForChild("MN"))
local GB = {}
local FLOOR = 0.9
local O = V3(0, 0, -250)
local function W(x, y, z) return O + V3(x, y, z) end
GB.W = W
function GB.R(x, z) return O + V3(x, 0.5, z) end

local HX, HZ = 22, 40            -- real house: centre x, front face z (body goes +z, 14 deep)
local LX, LZ = 49, 40            -- Leo's house
local TX, TZ = 24.4, 31          -- table centre
local TOP = FLOOR + 2.55         -- plate top
local MS = 0.15                  -- gingerbread copy scale
local BAYX = HX - 5.22           -- Mom's bay window (the real house's screen-right window)
local LBAYX = LX - 4.64
GB.T = {TX = TX, TZ = TZ, TOP = TOP, HX = HX, HZ = HZ, BAYX = BAYX, LX = LX, LBAYX = LBAYX}

local function S() return workspace.Set:FindFirstChild("GB") or game:GetService("ServerStorage").Hidden.GB end
local function part(parent, name, size, cf, color, mat, shape)
	local p = Instance.new("Part")
	p.Name = name; p.Anchored = true; p.CanCollide = false; p.CastShadow = true; p.Size = size; p.CFrame = cf
	p.Color = color; p.Material = mat or Enum.Material.SmoothPlastic; p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = parent
	return p
end
local function model(parent, name) local m = Instance.new("Model"); m.Name = name; m.Parent = parent; return m end
local function box(m, name, w, h, d, x, y, z, color, mat) return part(m, name, V3(w, h, d), CFrame.new(W(x, y, z)), color, mat) end
local function ball(m, name, s, x, y, z, color, mat) return part(m, name, V3(s, s, s), CFrame.new(W(x, y, z)), color, mat, Enum.PartType.Ball) end
-- a flat disc facing +-z (cylinder axis along z)
local function disc(m, name, r, x, y, z, th, color, mat)
	return part(m, name, V3(th, r * 2, r * 2), CFrame.new(W(x, y, z)) * CFrame.Angles(0, math.rad(90), 0), color, mat, Enum.PartType.Cylinder)
end
local function text(p, face, str, color, font, ppu, bg)
	local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = ppu or 80; sg.LightInfluence = 1; sg.Parent = p
	local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundTransparency = bg and 0 or 1; if bg then t.BackgroundColor3 = bg end
	t.TextScaled = true; t.Font = font or Enum.Font.GothamBlack; t.TextColor3 = color; t.Text = str; t.Parent = sg
	return t
end
-- invisible focus mark for inserts (unique FM_GB_ names across workspace.Set)
local function mark(m, name, w, h, d, x, y, z)
	local mm = model(m, "FM_GB_" .. name)
	local p = part(mm, "P", V3(w, h, d), CFrame.new(W(x, y, z)), C3(255, 255, 255)); p.Transparency = 1; p.CanQuery = false; p.CastShadow = false
	mm.PrimaryPart = p
	return mm
end

local CREAM, SNOW, RED = C3(232, 210, 172), C3(224, 231, 244), C3(200, 40, 44)
local CHOC, BISCUIT = C3(104, 60, 36), C3(184, 118, 62)
local REAL_LOOK = {col = CREAM, roof = SNOW, ridge = C3(255, 255, 255), door = RED, shutter = C3(150, 60, 56), mat = Enum.Material.Plaster}
local MINI_LOOK = {col = BISCUIT, roof = SNOW, ridge = C3(255, 150, 190), door = RED, shutter = C3(90, 190, 130), mat = Enum.Material.Sand, far = true}

local function names(m, ...)   -- every part of a house whose name ends with one of the suffixes
	local out = {}
	local want = {...}
	for _, p in ipairs(m:GetDescendants()) do
		if p:IsA("BasePart") then for _, n in ipairs(want) do if p.Name == "H" .. n then out[#out + 1] = p end end end
	end
	return out
end

local function buildHouse(parent, name, x, zf, w, h, look)
	local m = model(parent, name)
	local old = MN.O; MN.O = V3(0, 0.5, -250)
	MN.house(m, "H", x, zf, 1, w, h, 14, look)
	MN.O = old
	return m
end

-- take out the two windows' dressing on the screen-right side, put a walk-in bay window there (Mom / Leo's brother stand inside it)
local function bay(m, bx, zf, base)
	for _, p in ipairs(m:GetDescendants()) do
		if p:IsA("BasePart") and p.Position.Y > 3 and math.abs(p.Position.X - W(bx, 0, 0).X) < 4.0 and math.abs(p.Position.Z - W(0, 0, zf).Z) < 1.4 then
			for _, n in ipairs({"HWin", "HCurtain", "HLintel", "HMull", "HShutter", "HSlat", "HSill", "HFlower", "HBloom"}) do
				if p.Name:sub(1, #n) == n then p:Destroy(); break end
			end
		end
	end
	for _, d in ipairs(m:GetChildren()) do   -- shrubs under that window
		if d:IsA("MeshPart") and math.abs(d.Position.X - W(bx, 0, 0).X) < 3.5 then d:Destroy() end
	end
	local b = model(m, "Bay")
	local d, wd, top = 2.7, 5.4, FLOOR + 8.3
	local z0 = zf - d
	box(b, "BayBase", wd, base - FLOOR, 0.25, bx, (FLOOR + base) / 2, z0, CREAM, Enum.Material.Plaster)
	box(b, "BaySill", wd + 0.5, 0.3, 0.8, bx, base, z0 - 0.15, C3(255, 255, 255))
	for _, s in ipairs({-1, 1}) do
		box(b, "BaySide", 0.25, base - FLOOR, d, bx + s * wd / 2, (FLOOR + base) / 2, zf - d / 2, CREAM, Enum.Material.Plaster)
		box(b, "BayPost", 0.4, top - base, 0.4, bx + s * (wd / 2 - 0.1), (top + base) / 2, z0, C3(255, 255, 255))
	end
	box(b, "BayHead", wd + 0.5, 0.45, 0.8, bx, top, z0 - 0.1, C3(255, 255, 255))
	box(b, "BayRoof", wd + 1.0, 0.35, d + 0.8, bx, top + 0.4, zf - d / 2 - 0.2, SNOW, Enum.Material.Sand)
	box(b, "BayDark", wd - 0.3, top - base, 0.12, bx, (top + base) / 2, zf - 0.14, C3(120, 80, 60))   -- the warm room behind
	local g = box(b, "BayGlass", wd - 0.4, top - base - 0.2, 0.06, bx, (top + base) / 2, z0 - 0.04, C3(190, 225, 255), Enum.Material.Glass)
	g.Transparency = 0.9; g.CanQuery = false; g.CastShadow = false
	for _, st_ in ipairs({{-1.3, 0.5}, {-0.7, 0.18}}) do   -- reflection streaks, so the glass reads on a phone
		local r = part(b, "Glint", V3(st_[2], (top - base) * 0.8, 0.03), CFrame.new(W(bx + st_[1], (top + base) / 2, z0 - 0.1)) * CFrame.Angles(0, 0, math.rad(-28)), C3(255, 255, 255))
		r.Transparency = 0.82; r.CastShadow = false
	end
	-- frosting blobs sealing the frame (never over the glass)
	for k = 0, 8 do ball(b, "Frost", 0.5, bx - wd / 2 + k * wd / 8, base + 0.2, z0 - 0.35, C3(255, 255, 255)) end
	for k = 0, 8 do ball(b, "Frost", 0.45, bx - wd / 2 + k * wd / 8, top - 0.25, z0 - 0.35, C3(255, 255, 255)) end
	local warm = box(b, "BayLamp", 0.5, 0.3, 0.5, bx, top - 0.35, zf - 1.0, C3(255, 214, 150), Enum.Material.Neon)
	local pl = Instance.new("PointLight"); pl.Color = C3(255, 206, 150); pl.Range = 7; pl.Brightness = 0.8; pl.Parent = warm
	for _, p in ipairs(b:GetDescendants()) do if p:IsA("BasePart") then p.CanQuery = false end end   -- the bay never blocks the camera
	return b
end

-- ---------------------------------------------------------------- build
function GB.build()
	local set = workspace:FindFirstChild("Set")
	local old = set:FindFirstChild("GB"); if old then old:Destroy() end
	local m = model(set, "GB")

	-- Sam's real house + Leo's house
	local real = buildHouse(m, "Real", HX, HZ, 18, 13, REAL_LOOK)
	real.H.CanCollide = false   -- Mom crawls out through its back wall
	bay(real, BAYX, HZ, FLOOR + 3.0)
	local leo = buildHouse(m, "Leo", LX, LZ, 16, 13, {col = C3(160, 186, 206), roof = SNOW, ridge = C3(255, 255, 255), door = C3(52, 110, 84), shutter = C3(236, 230, 216)})
	bay(leo, LBAYX, LZ, FLOOR + 2.0)

	local st = model(m, "States")
	-- flat wall where the door was
	local flat = model(st, "Flat")
	box(flat, "FlatWall", 5.6, 8.2, 0.5, HX, FLOOR + 4.1, HZ - 0.45, C3(250, 248, 242), Enum.Material.Plaster)
	-- chocolate slab over the doorway
	local choc = model(st, "Choc")
	box(choc, "Slab", 6.4, 8.8, 0.7, HX, FLOOR + 4.4, HZ - 0.9, CHOC)
	for ix = -1, 1, 2 do for iy = 0, 3 do box(choc, "Square", 2.6, 1.7, 0.25, HX + ix * 1.5, FLOOR + 1.3 + iy * 2.1, HZ - 1.3, C3(122, 72, 44)) end end
	-- real mailbox by the sidewalk
	local mb = model(st, "Mailbox")
	box(mb, "Post", 0.35, 2.8, 0.35, 35.8, FLOOR + 1.4, 27.8, C3(110, 80, 60), Enum.Material.Wood)
	box(mb, "Body", 1.5, 1.1, 2.0, 35.8, FLOOR + 3.3, 27.8, RED, Enum.Material.Metal)
	text(box(mb, "Name", 1.2, 0.5, 0.06, 35.8, FLOOR + 3.3, 26.75, C3(255, 255, 255)), Enum.NormalId.Front, "SAM", RED)
	mark(m, "Mailbox", 2.2, 3.4, 1.2, 35.8, FLOOR + 2.4, 27.4)

	-- the table + plate
	local tb = model(m, "Table")
	box(tb, "TableTop", 6.4, 0.3, 4.2, TX, TOP - 0.38, TZ, C3(206, 48, 52), Enum.Material.Fabric)
	for ix = -3, 3 do box(tb, "Check", 0.45, 0.02, 4.2, TX + ix * 0.9, TOP - 0.22, TZ, C3(255, 245, 240), Enum.Material.Fabric) end
	for _, sx in ipairs({-2.8, 2.8}) do for _, sz in ipairs({-1.7, 1.7}) do box(tb, "Leg", 0.3, TOP - 0.5 - FLOOR, 0.3, TX + sx, (FLOOR + TOP - 0.5) / 2, TZ + sz, C3(120, 84, 56), Enum.Material.Wood) end end
	-- the copy rides on its own model (plate + house + gumdrops + mailbox) so it can be lifted and tilted
	local ride = model(m, "Plate")
	part(ride, "Dish", V3(0.18, 4.6, 4.6), CFrame.new(W(TX - 0.4, TOP - 0.12, TZ)) * CFrame.Angles(0, 0, math.rad(90)), C3(252, 252, 255), nil, Enum.PartType.Cylinder)
	local mini = buildHouse(ride, "Mini", TX - 0.4, 10, 18, 13, MINI_LOOK)
	mini.WorldPivot = CFrame.new(W(TX - 0.4, FLOOR, 17))
	mini:ScaleTo(MS)
	mini:PivotTo(CFrame.new(W(TX - 0.4, TOP - 0.02, TZ + 0.15)))
	local mzf = TZ + 0.15 - 7 * MS     -- the copy's front face
	GB.T.mzf = mzf
	for _, p in ipairs(names(mini, "Path", "Stoop")) do p:Destroy() end
	local drops = {C3(240, 80, 90), C3(90, 190, 120), C3(250, 190, 60), C3(150, 110, 220), C3(80, 160, 230)}
	local rtop = TOP + (13 + 7 * math.tan(math.rad(28)) + 0.7) * MS
	for k = -3, 3 do ball(ride, "Gumdrop", 0.24, TX - 0.4 + k * 0.4, rtop + 0.08, TZ + 0.15, drops[(k + 3) % 5 + 1]) end
	for k = -4, 4 do ball(ride, "Icing", 0.17, TX - 0.4 + k * 0.33, TOP + 13 * MS, mzf - 0.2, SNOW) end
	local gm = model(ride, "MiniMailbox")
	box(gm, "Stick", 0.1, 0.55, 0.1, TX + 1.25, TOP + 0.24, TZ - 1.5, C3(250, 250, 250))
	ball(gm, "Drop", 0.46, TX + 1.25, TOP + 0.68, TZ - 1.5, C3(240, 60, 76))
	mark(m, "Mini", 3.4, 2.8, 2.4, TX - 0.4, TOP + 1.4, TZ)
	mark(m, "MiniDoor", 0.85, 1.15, 0.2, TX - 0.4, TOP + 0.55, mzf - 0.15)
	mark(m, "MiniMail", 1.1, 1.2, 0.3, TX + 1.25, TOP + 0.5, TZ - 1.5)
	-- mini states
	local mf = model(ride, "MiniFlat")
	box(mf, "FlatWall", 0.85, 1.2, 0.1, TX - 0.4, TOP + 0.58, mzf - 0.09, BISCUIT, Enum.Material.Sand)
	local mc = model(ride, "MiniChoc")
	box(mc, "Slab", 1.0, 1.35, 0.14, TX - 0.4, TOP + 0.66, mzf - 0.16, CHOC)
	for ix = -1, 1, 2 do for iy = 0, 2 do box(mc, "Square", 0.4, 0.34, 0.05, TX - 0.4 + ix * 0.23, TOP + 0.3 + iy * 0.42, mzf - 0.25, C3(140, 84, 52)) end end

	-- KEEP DRY box on the table's screen-right corner
	local kb = model(m, "KeepDry")
	local bx = box(kb, "Carton", 1.7, 1.9, 0.5, TX - 2.45, TOP + 0.72, TZ - 1.35, C3(232, 196, 140), Enum.Material.Cardboard)
	text(box(kb, "Top", 1.5, 0.55, 0.04, TX - 2.45, TOP + 1.3, TZ - 1.62, C3(232, 196, 140)), Enum.NormalId.Front, "GINGERBREAD KIT", C3(110, 60, 30), Enum.Font.GothamBlack, 140)
	text(box(kb, "Dry", 1.55, 1.05, 0.04, TX - 2.45, TOP + 0.42, TZ - 1.62, C3(255, 246, 232)), Enum.NormalId.Front, "KEEP\nDRY", C3(214, 16, 16), Enum.Font.GothamBlack, 140)
	mark(m, "Box", 1.8, 2.0, 0.2, TX - 2.45, TOP + 0.72, TZ - 1.66)

	-- Leo's jacket draped over the copy (dry + soaked)
	local jk = model(m, "Jacket")
	local ry = TOP + 3.0
	for _, s in ipairs({-1, 1}) do
		part(jk, "Cloth", V3(3.8, 0.16, 1.7), CFrame.new(W(TX - 0.4, ry - 0.15, TZ + 0.15 + s * 0.78)) * CFrame.Angles(math.rad(s * 24), 0, 0), C3(160, 198, 226), Enum.Material.Fabric)
		box(jk, "Seam", 0.14, 0.06, 1.6, TX - 0.4 + s * 0.75, ry + 0.02, TZ - 0.6, C3(214, 170, 90))
		part(jk, "Cloth", V3(0.62, 0.2, 2.2), CFrame.new(W(TX - 0.4 + s * 2.35, ry - 0.75, TZ + 0.15)) * CFrame.Angles(0, 0, math.rad(-s * 52)), C3(140, 180, 212), Enum.Material.Fabric)
	end
	box(jk, "Collar", 1.2, 0.22, 0.5, TX - 0.4, ry + 0.22, TZ + 0.15, C3(238, 238, 240), Enum.Material.Fabric)
	for k = 1, 7 do local d = ball(jk, "Drip", 0.14, TX - 2.4 + k * 0.52, ry - 0.55 - (k % 3) * 0.12, TZ - 1.5, C3(150, 200, 255), Enum.Material.Glass); d.Transparency = 1 end
	mark(m, "Jacket", 4.4, 2.0, 2.4, TX - 0.4, ry - 0.2, TZ - 0.4)

	-- bite holes (real house back wall + the copy's back wall): a scalloped dark half-disc
	local function bite(parent, name, cx, y0, z, r, th)
		local h = model(parent, name)
		local dark, edge = C3(60, 34, 26), C3(226, 190, 140)
		disc(h, "Hole", r, cx, y0 + r * 0.55, z, th, dark)
		for k = 0, 6 do   -- teeth scallops around the top
			local a = math.rad(-10 + k * 33.3)
			disc(h, "Tooth", r * 0.3, cx + math.cos(a) * r * 0.95, y0 + r * 0.55 + math.sin(a) * r * 0.95, z + th * 0.1, th, dark)
		end
		for k = 0, 11 do ball(h, "Crumb", r * (0.14 + (k % 3) * 0.06), cx - r * 1.4 + k * r * 0.26, y0 + r * 0.05, z + r * 0.35 + (k % 4) * r * 0.16, edge, Enum.Material.Sand) end
		for _, p in ipairs(h:GetDescendants()) do p.CanQuery = false end
		return h
	end
	bite(st, "Bite", HX + 3, FLOOR, HZ + 14.4, 2.7, 0.35)
	bite(ride, "MiniBite", TX + 0.05, TOP, TZ + 0.15 + 7 * MS + 0.12, 0.45, 0.07)
	mark(m, "Bite", 6.6, 5.4, 0.3, HX + 3, FLOOR + 2.4, HZ + 14.9)
	mark(m, "MiniBite", 1.4, 1.2, 0.2, TX + 0.05, TOP + 0.5, TZ + 0.15 + 7 * MS + 0.3)

	-- height marks: the one wall piece left standing in the rubble
	local hm = model(st, "Marks")
	local slab = box(hm, "WallPiece", 3.4, 6.2, 0.45, 17.5, FLOOR + 3.1, 38.2, C3(250, 240, 220), Enum.Material.Plaster)
	box(hm, "Break", 1.5, 0.9, 0.45, 18.3, FLOOR + 6.5, 38.2, C3(250, 240, 220), Enum.Material.Plaster)
	local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Front; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 80; sg.LightInfluence = 1; sg.Parent = slab
	for i = 0, 9 do
		local age = 10 - i
		local y = 0.07 + i * 0.09
		local ln = Instance.new("Frame"); ln.BorderSizePixel = 0; ln.BackgroundColor3 = C3(60, 50, 60); ln.Position = UDim2.fromScale(0.08, y + 0.035); ln.Size = UDim2.fromScale(0.42, 0.008); ln.Parent = sg
		local t = Instance.new("TextLabel"); t.BackgroundTransparency = 1; t.Position = UDim2.fromScale(0.52, y); t.Size = UDim2.fromScale(0.44, 0.07); t.TextScaled = true
		t.Font = Enum.Font.PermanentMarker; t.TextColor3 = age == 10 and C3(200, 30, 40) or C3(40, 40, 90); t.Text = "SAM " .. age; t.Parent = sg
	end
	mark(m, "Marks", 3.4, 6.2, 0.2, 17.5, FLOOR + 3.1, 37.9)

	-- rubble that appears with the collapse
	local rb = model(st, "Rubble")
	local rng = Random.new(7)
	for k = 1, 34 do
		local c = ({CREAM, SNOW, C3(170, 40, 44), C3(250, 248, 242), CREAM})[k % 5 + 1]
		local p = part(rb, "Chunk", V3(rng:NextNumber(1.2, 4.2), rng:NextNumber(0.35, 0.9), rng:NextNumber(1.0, 3.4)),
			CFrame.new(W(HX + rng:NextNumber(-9, 9), FLOOR + rng:NextNumber(0.2, 1.6), HZ + rng:NextNumber(0.5, 11))) * CFrame.Angles(rng:NextNumber(-0.5, 0.5), rng:NextNumber(0, 6), rng:NextNumber(-0.5, 0.5)), c, Enum.Material.Plaster)
		p.CanQuery = false
	end

	local function lay(name, size, x, y, z, col, mat, rx, ry, rz)
		local p = part(rb, name, size, CFrame.new(W(x, y, z)) * CFrame.Angles(rx or 0, ry or 0, rz or 0), col, mat); p.CanQuery = false
		return p
	end
	lay("Bed", V3(5.2, 0.7, 2.8), 26.4, FLOOR + 1.1, 36.6, C3(130, 88, 56), Enum.Material.Wood, 0, 0.35, 0.08)
	lay("Blanket", V3(3.8, 0.35, 2.9), 25.9, FLOOR + 1.62, 36.45, C3(52, 110, 200), Enum.Material.Fabric, 0, 0.35, 0.08)
	lay("Pillow", V3(1.1, 0.5, 2.0), 28.5, FLOOR + 1.8, 37.4, C3(255, 255, 255), Enum.Material.Fabric, 0, 0.35, 0.08)
	lay("Headboard", V3(0.4, 2.2, 3.0), 29.2, FLOOR + 1.9, 37.65, C3(110, 72, 44), Enum.Material.Wood, 0, 0.35, 0.08)
	for i, d in ipairs({{22.4, 34.6, "☀\n🏠\nSAM, 6", 0.3}, {24.6, 33.4, "MOM +\nME ♥", -0.35}, {27.0, 33.8, "MY\nHOUSE", 0.12}}) do
		local p = lay("Drawing", V3(1.7, 0.06, 2.1), d[1], FLOOR + 0.5 + i * 0.03, d[2], C3(255, 253, 244), nil, 0.12, d[4])
		text(p, Enum.NormalId.Top, d[3], i == 2 and C3(220, 50, 90) or C3(40, 90, 200), Enum.Font.PermanentMarker, 110)
	end
	mark(m, "Bed", 6.4, 2.6, 3.6, 25.8, FLOOR + 1.0, 35.4)

	-- falling snow + cover
	local sn = model(m, "Snow")
	local sky = box(sn, "Emit", 90, 0.5, 60, 22, 34, 24, C3(255, 255, 255)); sky.Transparency = 1; sky.CanQuery = false
	local e = Instance.new("ParticleEmitter"); e.Name = "E"; e.Enabled = false; e.Rate = 420; e.Lifetime = NumberRange.new(7, 8); e.Speed = NumberRange.new(4.5, 6)
	e.LockedToPart = true; e.EmissionDirection = Enum.NormalId.Bottom; e.Size = NumberSequence.new(0.22); e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	e.Color = ColorSequence.new(C3(255, 255, 255)); e.LightEmission = 0.3; e.LightInfluence = 0.6; e.SpreadAngle = Vector2.new(12, 12); e.Rotation = NumberRange.new(0, 360); e.Parent = sky
	local cover = model(sn, "Cover")
	for _, c in ipairs({{140, 56, 0, 52}, {140, 24, 0, -46}}) do
		local p = box(cover, "White", c[1], 0.06, c[2], c[3], FLOOR + 0.15, c[4], SNOW, Enum.Material.Snow); p.Transparency = 1; p.CanQuery = false; p.CastShadow = false
	end

	-- the dark doorway left when Leo's front door snaps off
	local lh = model(st, "LeoHole")
	box(lh, "Dark", 3.6, 6.6, 0.12, LX, FLOOR + 3.3, LZ - 0.06, C3(20, 16, 24)).CanQuery = false

	-- chimney breath (line 32)
	local ch = box(st, "Breath", 1.4, 0.2, 1.4, HX + 18 * 0.3, FLOOR + 13 + 7 * math.tan(math.rad(28)) + 3.4, HZ + 14 * 0.7, C3(255, 255, 255)); ch.Transparency = 1; ch.CanQuery = false
	local be = Instance.new("ParticleEmitter"); be.Name = "E"; be.Enabled = false; be.Rate = 0; be.Lifetime = NumberRange.new(1.6, 2.4); be.Speed = NumberRange.new(3, 5)
	be.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 1.2), NumberSequenceKeypoint.new(1, 5)}); be.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(1, 1)})
	be.Texture = "rbxasset://textures/particles/smoke_main.dds"; be.Color = ColorSequence.new(C3(214, 228, 255)); be.SpreadAngle = Vector2.new(10, 10); be.Parent = ch
	mark(m, "Chimney", 3.5, 6, 3.5, HX + 18 * 0.3, FLOOR + 18, HZ + 14 * 0.7)
	mark(m, "Roof", 17, 7, 0.4, HX, FLOOR + 15, HZ + 1.5)
	mark(m, "Door", 5.6, 7.8, 0.3, HX, FLOOR + 3.9, HZ - 1.4)
	mark(m, "MomFace", 2.7, 2.7, 0.3, BAYX, FLOOR + 5.6, HZ - 1.9)
	mark(m, "BroFace", 2.4, 2.4, 0.3, LBAYX, FLOOR + 3.9, LZ - 1.9)
	mark(m, "LeoDoor", 5.6, 7.8, 0.3, LX, FLOOR + 3.9, LZ - 1.4)

	-- the giant thumb (our own parts: tip down), clouds and the two eyes in the sky
	local th = model(m, "Thumb")
	local skin, nail = C3(238, 184, 146), C3(250, 206, 196)
	local function cyl(name, len, dia, y, color)
		return part(th, name, V3(len, dia, dia), CFrame.new(W(0, y, 0)) * CFrame.Angles(0, 0, math.rad(90)), color or skin, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
	end
	ball(th, "Tip", 10, 0, 5, 0, skin)
	cyl("Pad", 12, 10, 11); cyl("Knuckle", 3, 10.8, 18, C3(228, 170, 134)); ball(th, "Joint", 11.4, 0, 20, 0, skin); cyl("Base", 22, 12.5, 32); ball(th, "Heel", 15, 0, 44, 0, skin)
	for _, c in ipairs({{7.4, 11, 2.6, -4.2, C3(214, 148, 120)}, {6.4, 10, 2.6, -4.55, nail}}) do   -- a nail: darker rim behind a pale plate
		local n = part(th, "Nail", V3(c[1], c[2], c[3]), CFrame.new(W(0, 9.5, c[4])), c[5])
		local sm = Instance.new("SpecialMesh"); sm.MeshType = Enum.MeshType.Sphere; sm.Parent = n
	end
	local tip = part(th, "Pivot", V3(0.2, 0.2, 0.2), CFrame.new(W(0, 0, 0)), skin); tip.Transparency = 1; th.PrimaryPart = tip
	for _, p in ipairs(th:GetDescendants()) do if p:IsA("BasePart") then p.CanQuery = false end end
	local cl = model(m, "Clouds")
	local rc = Random.new(11)
	for k = 1, 90 do
		local a = rc:NextNumber(0, math.pi * 2); local r = rc:NextNumber(8, 30)
		local d = rc:NextNumber(12, 22)
		local p = part(cl, "Puff", V3(d, d * 0.42, d * 0.8), CFrame.new(W(40 + math.cos(a) * r * 1.8, 70 + rc:NextNumber(-3, 4), 52 + math.sin(a) * r)), C3(168, 150, 182))
		local sm = Instance.new("SpecialMesh"); sm.MeshType = Enum.MeshType.Sphere; sm.Parent = p
		p.Transparency = 0.28; p.CanQuery = false; p.CastShadow = false
	end
	local ey = model(m, "Eyes")
	for _, s in ipairs({-1, 1}) do
		local w = disc(ey, "White", 11, 22 + s * 17, 78, 150, 1, C3(252, 250, 240)); w.CastShadow = false
		disc(ey, "Iris", 5.6, 22 + s * 17 - s * 2, 74, 149, 1, C3(74, 130, 90)); disc(ey, "Pupil", 2.8, 22 + s * 17 - s * 2, 74, 148.2, 1, C3(10, 10, 12))
		disc(ey, "Glint", 0.9, 22 + s * 17 - s * 3.4, 75.6, 147.6, 0.5, C3(255, 255, 255))
		part(ey, "Brow", V3(24, 3, 1.5), CFrame.new(W(22 + s * 17, 93, 149)) * CFrame.Angles(0, 0, math.rad(s * 12)), C3(120, 84, 66))
	end
	for _, p in ipairs(ey:GetDescendants()) do p.CanQuery = false; p.CastShadow = false end

	-- the plate the whole town sits on (line 36)
	local pt = model(m, "Table36")
	local function flat(name, r, y, color, mat)
		local p = part(pt, name, V3(0.1, r * 2, r * 2), CFrame.new(W(0, y, 0)) * CFrame.Angles(0, 0, math.rad(90)), color, mat, Enum.PartType.Cylinder); p.CanQuery = false; p.CastShadow = false
		return p
	end
	local cloth = box(pt, "Cloth", 1400, 0.2, 1400, 0, 0.1, 0, C3(196, 40, 46), Enum.Material.Fabric); cloth.CastShadow = false
	for k = -8, 8 do
		local a = box(pt, "Stripe", 34, 0.05, 1400, k * 78, 0.23, 0, C3(240, 222, 214), Enum.Material.Fabric)
		local b = box(pt, "Stripe", 1400, 0.05, 34, 0, 0.25, k * 78, C3(240, 222, 214), Enum.Material.Fabric)
		a.CastShadow = false; b.CastShadow = false
	end
	flat("PlateOuter", 190, 0.33, C3(246, 248, 255))
	flat("PlateBlue", 170, 0.38, C3(86, 126, 200))
	flat("PlateIn", 160, 0.43, C3(252, 252, 255))
	flat("PlateLawn", 128, 0.48, C3(232, 238, 248), Enum.Material.Snow)
	for k = 0, 71 do
		local a = k / 72 * math.pi * 2
		part(pt, "Rim", V3(17.4, 5, 7), CFrame.new(W(math.cos(a) * 188, 2.8, math.sin(a) * 188)) * CFrame.Angles(0, -a + math.pi / 2, 0), C3(250, 250, 255)).CanQuery = false
	end
	for k = 1, 9 do   -- candy canes along the rim, for scale
		local a = k / 9 * math.pi * 2
		local cx, cz = math.cos(a) * 150, math.sin(a) * 150
		for j = 0, 9 do part(pt, "Cane", V3(4, 5, 5), CFrame.new(W(cx, 0.5 + j * 4 + 2, cz)) * CFrame.Angles(0, 0, math.rad(90)), j % 2 == 0 and RED or C3(255, 255, 255), nil, Enum.PartType.Cylinder).CanQuery = false end
		ball(pt, "CaneTop", 6, cx + 3, 42, cz, RED).CanQuery = false
	end
	local candy = {C3(240, 60, 76), C3(70, 190, 110), C3(250, 190, 50), C3(150, 100, 220), C3(70, 150, 230)}
	for k = 1, 26 do   -- giant gumdrops between the houses and the rim
		local a = k / 26 * math.pi * 2
		local g = ball(pt, "Gum", 9, math.cos(a) * (120 + (k % 2) * 12), 3, math.sin(a) * (118 + (k % 2) * 12), candy[k % 5 + 1]); g.CanQuery = false
	end
	mark(m, "Town", 90, 20, 80, 10, 10, 0)

	-- props for hands
	local props = game:GetService("ServerStorage"):FindFirstChild("Props") or Instance.new("Folder", game:GetService("ServerStorage")); props.Name = "Props"
	local function prop(name, parts)
		local o = props:FindFirstChild(name); if o then o:Destroy() end
		local pm = model(props, name)
		for i, d in ipairs(parts) do
			local p = part(pm, "P" .. i, d[1], CFrame.new(d[2]), d[3])
			if i == 1 then pm.PrimaryPart = p else local wc = Instance.new("WeldConstraint"); wc.Part0 = pm.PrimaryPart; wc.Part1 = p; wc.Parent = p end
		end
	end
	prop("CandyDoor", {{V3(0.7, 1.05, 0.2), V3(0, 0, 0), RED}, {V3(0.16, 0.16, 0.1), V3(0.18, -0.05, -0.14), C3(250, 210, 80)}, {V3(0.4, 0.3, 0.06), V3(0, 0.24, -0.12), C3(255, 235, 210)}})
	prop("ChocBar", {{V3(1.2, 0.8, 0.25), V3(0, 0, 0), CHOC}, {V3(0.45, 0.3, 0.1), V3(-0.28, 0.17, -0.15), C3(140, 84, 52)}, {V3(0.45, 0.3, 0.1), V3(0.28, 0.17, -0.15), C3(140, 84, 52)},
		{V3(0.45, 0.3, 0.1), V3(-0.28, -0.17, -0.15), C3(140, 84, 52)}, {V3(0.45, 0.3, 0.1), V3(0.28, -0.17, -0.15), C3(140, 84, 52)}})

	-- small props never block the camera (inserts focus marks that sit on them)
	for _, g in ipairs({tb, ride, kb, jk, st}) do for _, p in ipairs(g:GetDescendants()) do if p:IsA("BasePart") then p.CanQuery = false end end end
	for _, p in ipairs(real:GetDescendants()) do if p:IsA("BasePart") and p.Name:match("^HChimney") then p.CanQuery = false end end

	GB.reset(true)
	return m
end

-- ---------------------------------------------------------------- runtime (server)
local base = {}   -- part -> {cf, size, transparency}: captured on the first reset of a Play session
local function snap(p)
	if not base[p] then
		if p:GetAttribute("C0") == nil then
			p:SetAttribute("C0", p.CFrame); p:SetAttribute("Z0", p.Size); p:SetAttribute("T0", p.Transparency); p:SetAttribute("Q0", p.CanQuery); p:SetAttribute("S0", p.CastShadow)
		end
		base[p] = true
	end
end
local function vis(inst, on)
	for _, d in ipairs(inst:GetDescendants()) do
		if d:IsA("BasePart") then
			snap(d); d.Transparency = on and d:GetAttribute("T0") or 1; d.CastShadow = (on and d:GetAttribute("S0")) == true
			d.CanQuery = (on and d:GetAttribute("Q0")) == true
		elseif d:IsA("SurfaceGui") then d.Enabled = on
		elseif d:IsA("PointLight") then d.Enabled = on end
	end
end
local function child(...) local x = S(); for _, n in ipairs({...}) do x = x[n] end return x end
local tok = 0
local function tween(p, t, props) TweenService:Create(p, TweenInfo.new(t, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), props):Play() end
-- animate a list of parts by a rigid transform f(u) applied to their base CFrames
local function anim(parts, dur, f)
	local my = tok
	for _, p in ipairs(parts) do snap(p) end
	task.spawn(function()
		local t0 = os.clock()
		while tok == my do
			local u = dur > 0 and math.clamp((os.clock() - t0) / dur, 0, 1) or 1
			for i, p in ipairs(parts) do p.CFrame = f(u, p:GetAttribute("C0"), p, i) end
			if u >= 1 then break end
			task.wait()
		end
	end)
end
local function parts(...) local out = {}; for _, m in ipairs({...}) do for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then out[#out + 1] = d end end end return out end

-- hide the street pieces our lot replaces (Play only; the saved street is untouched)
local function clearStreet()
	local st = workspace.Set:FindFirstChild("Street"); if not st then return end
	for _, d in ipairs(st:GetChildren()) do
		local n = d.Name
		local hide = n:match("^HouseC") or n:match("^HouseD") or n:match("^Porch") or n == "TreeB" or n:match("^FenceC") or n:match("^LampB") or n:match("^Truck") or n == "Stand" or n == "TreeE"
		local p = d:IsA("BasePart") and d.Position - O
		if p and n == "Bush" and p.X > 10 and p.X < 62 and p.Z > 22 then hide = true end
		if hide then d.Parent = nil end
	end
	for _, d in ipairs(st.Far:GetChildren()) do   -- the tree belt right behind our two houses blocks the back-wall shots
		if d:IsA("BasePart") then
			local p = d.Position - O
			if (d.Name == "MidTree" or d.Name == "Bush") and p.X > 4 and p.X < 66 and p.Z > 40 and p.Z < 70 then d.Parent = nil end
		end
	end
end

local DOOR = {HDoor = true, HDoorFrame = true, HDoorWin = true, HDoorPanel = true, HKnob = true, HPorchLight = true, HPlate = true}
local function doorParts(m, on) for _, p in ipairs(m:GetDescendants()) do if DOOR[p.Name] then snap(p); p.Transparency = on and p:GetAttribute("T0") or 1 end end end
function GB.realDoor(which)   -- "door" | "flat" | "choc"
	doorParts(child("Real"), which == "door"); vis(child("States", "Flat"), which == "flat"); vis(child("States", "Choc"), which == "choc")
end
function GB.miniDoor(which)
	doorParts(child("Plate", "Mini"), which == "door"); vis(child("Plate", "MiniFlat"), which == "flat"); vis(child("Plate", "MiniChoc"), which == "choc")
end
function GB.door(which) GB.realDoor(which); GB.miniDoor(which) end
-- the chocolate bar drops onto the doorway
function GB.slam(dur)
	GB.realDoor("choc")
	anim(parts(child("States", "Choc")), dur or 0.22, function(u, c0) return c0 + V3(0, (1 - u * u) * 16, 0) end)
end
function GB.mailbox(on)
	vis(child("States", "Mailbox"), on)
	if not on then
		local p = child("States", "Mailbox", "Body")
		local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.Lifetime = NumberRange.new(0.4, 0.8); e.Speed = NumberRange.new(8, 14); e.SpreadAngle = Vector2.new(180, 180)
		e.Size = NumberSequence.new(0.28); e.Color = ColorSequence.new(C3(255, 90, 100), C3(255, 255, 255)); e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Parent = p
		e:Emit(40); game:GetService("Debris"):AddItem(e, 1.5)
	end
end
function GB.miniMailbox(on, flick)
	local m = child("Plate", "MiniMailbox")
	if on == false and flick then
		anim(parts(m), 0.35, function(u, c0) return c0 + V3(u * 3.5, math.sin(u * math.pi) * 1.4, -u * 0.8) end)
		task.delay(0.36, function() vis(m, false) end)
	else vis(m, on) end
end
function GB.snow(on, coverIn, burst)
	local e = child("Snow", "Emit", "E"); e.Enabled = on
	local em = e.Parent; snap(em); em.CFrame = em:GetAttribute("C0") + V3(0, on and 0 or -600, 0)
	if on and burst then e:Emit(burst) end
	for _, p in ipairs(child("Snow", "Cover"):GetChildren()) do
		if on and coverIn and coverIn > 0 then p.Transparency = 1; tween(p, coverIn, {Transparency = 0.12}) else p.Transparency = on and 0.12 or 1 end
	end
end
-- the roofs go soft and sag (real + copy together)
function GB.sag(a, dur, which)
	local function roof(m, k)
		local ps = names(m, "RoofSlab", "Ridge", "Gable", "Gutter", "EaveTrim", "Chimney", "ChimneyCap")
		local cx = m == child("Real") and W(HX, 0, 0).X or W(TX - 0.4, 0, 0).X
		anim(ps, dur or 1.2, function(u, c0, p)
			local d = math.abs(c0.Position.X - cx)
			local half = 10 * k
			local dip = a * u * (k == 1 and 3.0 or 1.05) * math.max(0, 1 - d / half * 0.6)
			return c0 - V3(0, dip, 0)
		end)
	end
	if which ~= "mini" then roof(child("Real"), 1) end
	if which ~= "real" then roof(child("Plate", "Mini"), MS) end
end
-- the walls and windows bend
function GB.bend(dur)
	for _, m in ipairs({child("Real"), child("Plate", "Mini")}) do
		anim(names(m, "Corner", "WinFrame", "Win", "MullV", "MullH", "Shutter", "Slat", "Sill", "Lintel"), dur or 1.5, function(u, c0, p, i)
			local s = (c0.Position.X > (m == child("Real") and W(HX, 0, 0).X or W(TX - 0.4, 0, 0).X)) and 1 or -1
			return c0 * CFrame.Angles(0, 0, s * math.rad(m == child("Real") and 10 or 17) * u * (0.8 + 0.2 * math.sin(os.clock() * 7 + i)))
		end)
	end
end
-- the whole house tilts with the plate (about its screen-right bottom edge), and back
function GB.tilt(deg, dur, which, mom)
	local function rot(parts_, pivot)
		anim(parts_, dur, function(u, c0)
			local k = math.sin(u * math.pi)   -- up and back
			local R = CFrame.new(pivot) * CFrame.Angles(0, 0, math.rad(deg) * k) * CFrame.new(-pivot)
			return R * c0
		end)
	end
	if which ~= "mini" then rot(parts(child("Real"), child("States", "Flat"), child("States", "Choc")), W(HX - 9, FLOOR, HZ + 7)) end
	if which ~= "real" then rot(parts(child("Plate")), W(TX - 2.7, TOP - 0.2, TZ)) end
	if mom then
		local m = workspace.Cast.Mom; local c = m:GetPivot()
		for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then p.Anchored = true end end
		local my = tok
		task.spawn(function()
			local t0 = os.clock()
			while tok == my do
				local u = math.clamp((os.clock() - t0) / dur, 0, 1); local k = math.sin(u * math.pi)
				m:PivotTo((c + V3(-1.3 * k, 0, 0)) * CFrame.Angles(0, 0, math.rad(deg) * k))
				if u >= 1 then break end
				task.wait()
			end
		end)
	end
end
function GB.jacket(on, soaked)
	local j = child("Jacket")
	vis(j, on)
	for _, p in ipairs(j:GetChildren()) do
		if p.Name == "Drip" then p.Transparency = (on and soaked) and 0.25 or 1
		elseif p.Name == "Cloth" then
			if p:GetAttribute("Col") == nil then p:SetAttribute("Col", p.Color) end
			p.Color = soaked and p:GetAttribute("Col"):Lerp(C3(30, 60, 100), 0.3) or p:GetAttribute("Col")
		end
	end
	if soaked then
		for i, p in ipairs(j:GetChildren()) do if p.Name == "Drip" then local c = p.CFrame; task.spawn(function() local my = tok; while tok == my do local u = (os.clock() * 1.3 + i * 0.17) % 1; p.CFrame = c - V3(0, u * 1.3, 0); task.wait() end end) end end
	end
end
function GB.bite(on, miniOn) vis(child("States", "Bite"), on); vis(child("Plate", "MiniBite"), miniOn == nil and on or miniOn) end
-- the house goes down like a wet cookie (dur 0 = already rubble)
function GB.collapse(dur)
	local ps = parts(child("Real"), child("States", "Flat"), child("States", "Choc"), child("States", "Bite"))
	local rng = Random.new(3)
	local r = {}
	for i = 1, #ps do r[i] = {rng:NextNumber(-1, 1), rng:NextNumber(-1, 1), rng:NextNumber(0.07, 0.16)} end
	vis(child("States", "Rubble"), false)
	-- everything squashes toward the ground: heights shrink as they drop
	local function squash(list, floor, d, spread)
		anim(list, d, function(u, c0, p, i)
			local q = u * u * (3 - 2 * u)
			local k = r[(i - 1) % #r + 1]
			local z = p:GetAttribute("Z0")
			if z.Y > 0.8 then p.Size = Vector3.new(z.X, z.Y * (1 - (1 - k[3]) * q), z.Z) end
			local y = floor + (c0.Position.Y - floor) * (1 - (1 - k[3]) * q)
			return CFrame.new(Vector3.new(c0.Position.X + k[1] * spread * q, y, c0.Position.Z + k[2] * spread * 0.7 * q)) * CFrame.Angles(k[2] * 0.4 * q, 0, k[1] * 0.4 * q) * c0.Rotation
		end)
	end
	if dur and dur > 0 then
		squash(ps, FLOOR, dur, 2.4)
		task.delay(dur * 0.9, function() vis(child("States", "Rubble"), true); vis(child("Real"), false); vis(child("States", "Bite"), false); vis(child("States", "Flat"), false); vis(child("States", "Choc"), false) end)
		squash(parts(child("Plate", "Mini")), TOP, dur, 0.1)
	else
		vis(child("Real"), false); vis(child("States", "Flat"), false); vis(child("States", "Choc"), false); vis(child("States", "Bite"), false); vis(child("States", "Rubble"), true)
		squash(parts(child("Plate", "Mini")), TOP, 0, 0.1)
	end
end
function GB.marks(on) vis(child("States", "Marks"), on) end
function GB.breathe(on)
	local e = child("States", "Breath", "E")
	local my = tok
	if on then task.spawn(function() while tok == my do e:Emit(16); task.wait(1.1) end end) end
end
function GB.table_(on) vis(child("Table"), on); vis(child("Plate"), on); vis(child("KeepDry"), on) end
-- the thumb: GB.thumb(localX, fromHeight, toHeight, z, seconds); nil = hidden
function GB.thumb(x, y0, y1, z, dur)
	local th = child("Thumb")
	if not x then vis(th, false) return end
	vis(th, true)
	local ps = parts(th)
	local my = tok
	local piv = th.PrimaryPart:GetAttribute("C0") or th.PrimaryPart.CFrame
	for _, p in ipairs(ps) do snap(p) end
	local ref = th.PrimaryPart:GetAttribute("C0")
	anim(ps, dur or 0, function(u, c0)
		local q = u * u * (3 - 2 * u)
		local target = CFrame.new(W(x, y0 + (y1 - y0) * q, z)) * CFrame.Angles(0, 0, math.rad(7))
		return target * ref:ToObjectSpace(c0)
	end)
end
function GB.clouds(on) vis(child("Clouds"), on) end
function GB.eyes(on) vis(child("Eyes"), on) end
-- Leo's front door snaps off and rides up with the thumb
function GB.snapDoor(dur, rise)
	local ps = {}
	for _, p in ipairs(child("Leo"):GetDescendants()) do
		if p:IsA("BasePart") and ({HDoor = 1, HDoorFrame = 1, HDoorWin = 1, HDoorPanel = 1, HKnob = 1})[p.Name] then ps[#ps + 1] = p end
	end
	anim(ps, dur or 1.2, function(u, c0)
		local q = u * u
		return CFrame.new(W(LX, FLOOR + 3.5, LZ - 1.5) + V3(0, (rise or 14) * q, -2.5 * math.min(1, u * 4))) * CFrame.Angles(0, 0, math.rad(14 * q)) * CFrame.new(-W(LX, FLOOR + 3.5, LZ)) * c0
	end)
	vis(child("States", "LeoHole"), true)
end
function GB.plate(on)
	vis(child("Table36"), on)
	local street = workspace.Set:FindFirstChild("Street")
	for _, p in ipairs(street and street:GetDescendants() or {}) do
		if p:IsA("BasePart") then
			local n = p.Name
			local to = (n:match("RoofSlab$") or n:match("Ridge$")) and C3(252, 250, 255) or ((n:match("Gable$") or n:match("^House%u$") or n:match("^Far%d$")) and C3(184, 112, 58)) or nil
			if to then
				if p:GetAttribute("Col0") == nil then p:SetAttribute("Col0", p.Color); p:SetAttribute("Mat0", p.Material.Name) end
				p.Color = on and to or p:GetAttribute("Col0")
			end
		end
	end
	for _, p in ipairs(child("Leo"):GetDescendants()) do if p.Name == "H" then if p:GetAttribute("Col0") == nil then p:SetAttribute("Col0", p.Color) end; p.Color = on and C3(184, 112, 58) or p:GetAttribute("Col0") end end
	for _, p in ipairs(child("Real"):GetDescendants()) do if p.Name == "H" then if p:GetAttribute("Col0") == nil then p:SetAttribute("Col0", p.Color) end; p.Color = on and C3(184, 112, 58) or p:GetAttribute("Col0") end end
	local st = workspace.Set:FindFirstChild("Street")
	local lawn = st and st:FindFirstChild("FarLawn"); if lawn then lawn.Transparency = on and 1 or 0 end
	local bp = workspace:FindFirstChild("Baseplate"); if bp then bp.Transparency = on and 1 or 0; for _, d in ipairs(bp:GetChildren()) do if d:IsA("Texture") or d:IsA("Decal") then d.Transparency = on and 1 or 0 end end end
end
-- wardrobe (runtime only: the saved cast is untouched)
local function wear(name, shirt, pants)
	local m = workspace.Cast:FindFirstChild(name); if not m then return end
	if shirt then m.Shirt.ShirtTemplate = "rbxassetid://" .. shirt end
	if pants then m.Pants.PantsTemplate = "rbxassetid://" .. pants end
end
function GB.dress() wear("Leo", 398633582); wear("Juno", 8779566814, 11344241864) end
function GB.hoodie(on) wear("Leo", on and 7234758588 or 398633582) end
function GB.frosting(on)
	local m = workspace.Cast.Leo; local h = m:FindFirstChild("ClassicHead") or m.Head
	local old = m:FindFirstChild("Frosting"); if old then old:Destroy() end
	if not on then return end
	local f = model(m, "Frosting")
	local s = h.Size.Y
	for _, d in ipairs({{-0.12, -0.3, 0.2}, {0.08, -0.34, 0.15}, {0.2, -0.24, 0.11}}) do
		local p = part(f, "Dab", V3(d[3], d[3] * 0.8, 0.12) * s, h.CFrame * CFrame.new(d[1] * s, d[2] * s, -0.62 * s), C3(236, 30, 48))
		local sm = Instance.new("SpecialMesh"); sm.MeshType = Enum.MeshType.Sphere; sm.Parent = p
		p.Anchored = false; p.CanQuery = false; p.Massless = true
		local w = Instance.new("WeldConstraint"); w.Part0 = h; w.Part1 = p; w.Parent = p
	end
end

-- a piece held at the mouth: kind "door" (candy door) or "wall" (gingerbread chunk)
function GB.mouth(name, kind)
	local m = workspace.Cast[name]; local h = m:FindFirstChild("ClassicHead") or m.Head
	local old = m:FindFirstChild("Bitten"); if old then old:Destroy() end
	if not kind then return end
	local f = model(m, "Bitten")
	local s = h.Size.Y
	local function bit_(sz, off, col, ang)
		local p = part(f, "Piece", sz * s, h.CFrame * CFrame.new(off * s) * CFrame.Angles(0, 0, math.rad(ang or 0)), col)
		p.Anchored = false; p.CanQuery = false; p.Massless = true
		local w = Instance.new("WeldConstraint"); w.Part0 = h; w.Part1 = p; w.Parent = p
		return p
	end
	if kind == "door" then
		bit_(V3(0.5, 0.78, 0.1), V3(0.2, -0.5, -0.72), RED, -18); bit_(V3(0.3, 0.22, 0.04), V3(0.15, -0.36, -0.79), C3(255, 236, 214), -18)
		bit_(V3(0.1, 0.1, 0.08), V3(0.34, -0.6, -0.8), C3(250, 206, 70))
	else
		bit_(V3(0.9, 0.42, 0.12), V3(0.02, -0.42, -0.72), BISCUIT, 8); bit_(V3(0.28, 0.22, 0.12), V3(-0.3, -0.24, -0.73), BISCUIT, 30)
		bit_(V3(0.9, 0.1, 0.05), V3(0.05, -0.58, -0.75), C3(255, 250, 250), 8)
	end
end

-- everything back to the golden-afternoon state
function GB.reset(editing)   -- editing = true from build(): never touch the saved street
	tok += 1
	if not editing then clearStreet() end
	for _, p in ipairs(parts(S())) do snap(p) end
	for _, p in ipairs(parts(S())) do p.CFrame = p:GetAttribute("C0"); p.Size = p:GetAttribute("Z0"); p.Transparency = p:GetAttribute("T0") end
	vis(child("Real"), true); vis(child("Leo"), true); vis(child("Table"), true); vis(child("Plate"), true); vis(child("KeepDry"), true); vis(child("States", "Mailbox"), true)
	GB.door("door"); GB.bite(false); GB.jacket(false); GB.snow(false); GB.marks(false); vis(child("States", "Rubble"), false)
	GB.thumb(nil); GB.clouds(false); GB.eyes(false); GB.plate(false)
	vis(child("States", "LeoHole"), false); vis(child("Plate", "MiniMailbox"), true)
	for _, c in ipairs(workspace.Cast:GetChildren()) do local f = c:FindFirstChild("Bitten"); if f then f:Destroy() end end
end

return GB
