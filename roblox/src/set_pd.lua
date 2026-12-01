-- "Picture Day" set (run in Edit via the bridge loader): school steps + photographer + banner + hallway photo wall.
-- School front wall x=256, entrance z=35. Steps face west (-X). Hallway lives on free baseplate at (100, 258) (back wall z=246, photos face +Z).
local Set = workspace.Set
local old = Set:FindFirstChild("PictureDay"); if old then old:Destroy() end
local root = Instance.new("Folder"); root.Name = "PictureDay"; root.Parent = Set
local function c3(r, g, b) return Color3.fromRGB(r, g, b) end
local function part(parent, name, size, cf, color, mat, shape)
	local p = Instance.new("Part"); p.Name = name; p.Anchored = true; p.Size = size; p.CFrame = cf; p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic; p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = parent; return p
end
local function model(parent, name) local m = Instance.new("Model"); m.Name = name; m.Parent = parent; return m end
local function label(parent, text, font, color, anchored)
	local t = Instance.new("TextLabel"); t.BackgroundTransparency = 1; t.Size = UDim2.fromScale(1, 1); t.TextScaled = true; t.TextWrapped = true
	t.Text = text; t.Font = font or Enum.Font.GothamBlack; t.TextColor3 = color or c3(30, 30, 30); t.Parent = parent; return t
end
local function signPart(parent, name, text, size, cf, bg, fg, ppu)
	local p = part(parent, name, size, cf, bg); p.CanCollide = false
	local g = Instance.new("SurfaceGui"); g.Face = Enum.NormalId.Front; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud = ppu or 60; g.Parent = p
	local holder = Instance.new("Frame"); holder.BackgroundTransparency = 1; holder.Size = UDim2.fromScale(0.92, 0.84); holder.Position = UDim2.fromScale(0.04, 0.08); holder.Parent = g
	label(holder, text, Enum.Font.GothamBlack, fg)
	return p
end
local FACE_W = CFrame.Angles(0, -math.pi / 2, 0) -- a part whose Front (-Z) must face -X (west, toward the yard): rotate so LookVector = +X... see use below

-- 1. STEPS (three tiers) in front of the entrance --------------------------------------------------------------
local steps = model(root, "Steps")
local tiers = {{232, 1.4}, {236.5, 2.8}, {241, 4.2}}   -- {front edge x, height above the path}
for i, t in ipairs(tiers) do
	local len = 256 - t[1]
	part(steps, "Tier" .. i, Vector3.new(len, t[2] + 1, 30), CFrame.new(t[1] + len / 2, 0.7 + (t[2] - 1) / 2, 35), c3(196, 192, 184), Enum.Material.Concrete)
end
-- low brick side walls so the steps read as a real porch
for _, z in ipairs({19.5, 50.5}) do part(steps, "Side", Vector3.new(18, 3.4, 1.4), CFrame.new(240, 2.4, z), c3(176, 102, 84), Enum.Material.Brick) end

-- 2. BANNER over the path -------------------------------------------------------------------------------------
local banner = model(root, "Banner")
for _, z in ipairs({24, 46}) do part(banner, "Post", Vector3.new(0.8, 11, 0.8), CFrame.new(226, 5.8, z), c3(240, 240, 240), Enum.Material.Metal) end
signPart(banner, "BannerBoard", "PICTURE DAY!", Vector3.new(21, 3.6, 0.4), CFrame.new(226, 10, 35) * CFrame.Angles(0, math.pi / 2, 0), c3(245, 196, 40), c3(190, 30, 40), 50)
-- balloons by the posts
local cols = {c3(230, 50, 60), c3(60, 130, 230), c3(250, 200, 40), c3(60, 190, 110), c3(240, 120, 190)}
for k, z in ipairs({24, 46}) do
	for i = 1, 6 do
		local bx, bz = 226 + (math.random() - 0.5) * 2.4, z + (math.random() - 0.5) * 2.4
		local by = 8.5 + math.random() * 3
		local b = part(banner, "Balloon", Vector3.new(1.7, 2.1, 1.7), CFrame.new(bx, by, bz), cols[(i + k) % #cols + 1], Enum.Material.SmoothPlastic, Enum.PartType.Ball)
		b.CanCollide = false
		local s = part(banner, "String", Vector3.new(0.05, by - 1, 0.05), CFrame.new(bx, (by - 1) / 2 + 0.7, bz), c3(230, 230, 230)); s.CanCollide = false
	end
end

-- 3. GYM-DOOR SIGN (readable, on a post by the path) -----------------------------------------------------------
local gs = model(root, "GymSign")
part(gs, "PostL", Vector3.new(0.5, 6.2, 0.5), CFrame.new(214, 3.8, 17), c3(120, 80, 50), Enum.Material.Wood)
part(gs, "PostR", Vector3.new(0.5, 6.2, 0.5), CFrame.new(214, 3.8, 25), c3(120, 80, 50), Enum.Material.Wood)
signPart(gs, "Board", "PICTURE DAY.\nSMILE ONCE.\nCOUNT TWICE.", Vector3.new(8.6, 4.6, 0.4), CFrame.new(214, 5.4, 21) * CFrame.Angles(0, math.pi / 2, 0), c3(250, 214, 60), c3(28, 28, 32), 70)

-- 4. THE BIG CAMERA (tripod, body, lens, flash) -----------------------------------------------------------------
local cam = model(root, "BigCamera")
local cx, cz = 224, 35
for _, a in ipairs({0, 120, 240}) do
	local r = math.rad(a)
	local legTop = Vector3.new(cx, 5, cz)
	local legBot = Vector3.new(cx + math.cos(r) * 2.2, 0.8, cz + math.sin(r) * 2.2)
	local mid = (legTop + legBot) / 2
	local leg = part(cam, "Leg", Vector3.new(0.35, (legTop - legBot).Magnitude, 0.35), CFrame.lookAt(mid, legTop) * CFrame.Angles(math.pi / 2, 0, 0), c3(40, 40, 44), Enum.Material.Metal)
	leg.CanCollide = false
end
local body = part(cam, "Body", Vector3.new(3.2, 2.6, 2.4), CFrame.new(cx, 6.1, cz), c3(40, 40, 46), Enum.Material.Metal)
part(cam, "Grip", Vector3.new(3.3, 0.9, 2.5), CFrame.new(cx, 6.7, cz), c3(170, 150, 120), Enum.Material.Leather)
local lens = part(cam, "Lens", Vector3.new(1.8, 2.4, 2.4), CFrame.new(cx + 2.3, 6.1, cz) * CFrame.Angles(0, 0, math.pi / 2), c3(25, 25, 30), Enum.Material.Metal, Enum.PartType.Cylinder)
part(cam, "Glass", Vector3.new(0.15, 1.9, 1.9), CFrame.new(cx + 3.55, 6.1, cz) * CFrame.Angles(0, 0, math.pi / 2), c3(70, 120, 180), Enum.Material.Glass, Enum.PartType.Cylinder)
local flash = part(cam, "FlashBulb", Vector3.new(1.5, 1.2, 1.7), CFrame.new(cx, 8.2, cz + 1.2), c3(255, 255, 255), Enum.Material.Neon)
flash.Transparency = 0.2
local fl = Instance.new("PointLight"); fl.Name = "Flash"; fl.Brightness = 0; fl.Range = 60; fl.Parent = flash
for _, p in ipairs(cam:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end

-- 5. A-frame sign by the photographer -----------------------------------------------------------------------------
local af = model(root, "AFrame")
signPart(af, "Board", "SMILE!", Vector3.new(3.4, 4.2, 0.3), CFrame.new(219, 3, 28.5) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(-0.08, 0, 0), c3(250, 250, 240), c3(220, 40, 60), 70)

-- 6. HALLWAY (back wall z=246, photos face +Z; no ceiling) ---------------------------------------------------------
local hall = model(root, "Hallway")
local HX, HZ0, HZ1 = 100, 246, 272
part(hall, "Floor", Vector3.new(44, 1, HZ1 - HZ0 + 2), CFrame.new(HX, 0.5, (HZ0 + HZ1) / 2), c3(222, 214, 190), Enum.Material.Marble)
for i = -10, 10 do -- checker tiles
	for j = 0, 5 do
		if (i + j) % 2 == 0 then
			local t = part(hall, "Tile", Vector3.new(2, 0.05, 2), CFrame.new(HX + i * 2.1, 1.03, HZ0 + 3 + j * 4.2), c3(168, 160, 140), Enum.Material.Marble); t.CanCollide = false
		end
	end
end
part(hall, "BackWall", Vector3.new(44, 14, 1), CFrame.new(HX, 8, HZ0 - 0.5), c3(236, 226, 196), Enum.Material.SmoothPlastic)
part(hall, "WallL", Vector3.new(1, 14, HZ1 - HZ0 + 2), CFrame.new(HX - 22.5, 8, (HZ0 + HZ1) / 2), c3(236, 226, 196))
part(hall, "WallR", Vector3.new(1, 14, HZ1 - HZ0 + 2), CFrame.new(HX + 22.5, 8, (HZ0 + HZ1) / 2), c3(236, 226, 196))
local glass = part(hall, "FrontGlass", Vector3.new(44, 14, 0.5), CFrame.new(HX, 8, HZ1 + 1.5), c3(190, 225, 245), Enum.Material.Glass); glass.Transparency = 0.7
part(hall, "Trim", Vector3.new(44, 0.5, 0.4), CFrame.new(HX, 7.1, HZ0 + 0.2), c3(120, 80, 50), Enum.Material.Wood)
local lcol = {c3(60, 110, 190), c3(40, 150, 160)}
for i = 1, 16 do -- lockers
	local x = HX - 21 + (i - 0.5) * 2.62
	local L = part(hall, "Locker", Vector3.new(2.5, 6, 1.6), CFrame.new(x, 4, HZ0 + 0.8), lcol[i % 2 + 1], Enum.Material.Metal)
	for k = 0, 2 do part(hall, "Vent", Vector3.new(1.7, 0.12, 0.1), CFrame.new(x, 6 + k * 0.28, HZ0 + 1.62), c3(20, 30, 50)) end
	part(hall, "Knob", Vector3.new(0.3, 0.5, 0.2), CFrame.new(x + 0.8, 3.6, HZ0 + 1.65), c3(220, 220, 225), Enum.Material.Metal)
end
-- soft fill so the shaded back wall stays warm (invisible, not queryable: the camera's ground ray must never hit it)
for _, x in ipairs({HX - 12, HX, HX + 12}) do
	local lp = part(hall, "Fill", Vector3.new(1, 1, 1), CFrame.new(x, 11, 258), c3(255, 244, 220)); lp.Transparency = 1; lp.CanCollide = false; lp.CanQuery = false; lp.CanTouch = false
	local l = Instance.new("PointLight"); l.Brightness = 0.9; l.Range = 36; l.Color = c3(255, 240, 215); l.Parent = lp
end
local bulletin = signPart(hall, "Bulletin", "PICTURE DAY: SMILE ONCE. COUNT TWICE.", Vector3.new(7, 2, 0.2), CFrame.new(HX - 15, 12.3, HZ0 + 0.15) * CFrame.Angles(0, math.pi, 0), c3(250, 214, 60), c3(30, 30, 30), 70)
bulletin:Destroy()

-- 7. PHOTOS (drawn, PORTRAIT 3.9 x 4.7 studs so the whole photo fits the 9:16 Short) ----------------------------------------------
local shirts = {c3(220, 70, 70), c3(70, 130, 210), c3(80, 180, 110), c3(240, 160, 60), c3(160, 100, 200), c3(60, 170, 180), c3(230, 110, 160), c3(120, 120, 130)}
local skins = {c3(240, 200, 168), c3(212, 160, 120), c3(150, 104, 76), c3(104, 70, 50), c3(232, 190, 150)}
local function box(parent, name, x, y, w, h, col, z)
	local f = Instance.new("Frame"); f.Name = name; f.BorderSizePixel = 0; f.BackgroundColor3 = col
	f.Position = UDim2.fromOffset(x, y); f.Size = UDim2.fromOffset(w, h); f.ZIndex = z or 1; f.Parent = parent; return f
end
local function dot(parent, name, cx, cy, d, col, z)
	local f = box(parent, name, cx - d / 2, cy - d / 2, d, d, col, z); local u = Instance.new("UICorner"); u.CornerRadius = UDim.new(0.5, 0); u.Parent = f; return f
end
local function kid(parent, cx, cy, i, z)
	local g = Instance.new("Folder"); g.Name = "Kid"; g.Parent = parent
	box(g, "Body", cx - 15, cy + 15, 30, 40, shirts[i % #shirts + 1], z)
	dot(g, "Head", cx, cy, 34, skins[(i * 3) % #skins + 1], z + 1)
	local hair = box(g, "Hair", cx - 17, cy - 17, 34, 13, c3(60 + (i * 37) % 90, 40 + (i * 23) % 50, 30), z + 2)
	local u = Instance.new("UICorner"); u.CornerRadius = UDim.new(0.5, 0); u.Parent = hair
	return g
end
local PW, PH = 3.9, 4.7
-- groups drawn for toggling: "PaleKid" (shown in every year), "LeoGhost", "SamGhost" (hidden until a scene shows them)
local function drawPhoto(parentModel, idx, year, x)
	local m = model(parentModel, "Photo" .. year)
	local fr = part(m, "Frame", Vector3.new(PW, PH, 0.3), CFrame.new(x, 10.2, HZ0 + 0.55) * CFrame.Angles(0, math.pi, 0), c3(120, 82, 52), Enum.Material.Wood); fr.CanCollide = false
	local g = Instance.new("SurfaceGui"); g.Name = "Gui"; g.Face = Enum.NormalId.Front; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud = 100; g.Parent = fr
	local mat = box(g, "Mat", 0, 0, 390, 470, c3(244, 236, 214), 1)
	local pic = box(mat, "Pic", 20, 18, 350, 380, c3(150, 200, 238), 2); pic.ClipsDescendants = true
	box(pic, "Wall", 0, 0, 350, 300, c3(172, 100, 82), 2)
	box(pic, "Grass", 0, 300, 350, 80, c3(98, 152, 86), 2)
	for r = 1, 4 do for i = 0, 5 do
		local cy = 78 + (r - 1) * 62
		kid(pic, 34 + i * 56 + (r % 2) * 14, cy, i + r * 3 + idx, 3 + r * 4)
	end end
	-- the pale kid: taller than the back row and drawn on top, so he reads at a glance; a different spot every year
	local pk = Instance.new("Folder"); pk.Name = "PaleKid"; pk.Parent = pic
	local px = (year == 2026) and 250 or (44 + ((idx * 3) % 6) * 56)
	local py = 56
	box(pk, "Vest", px - 19, py + 19, 38, 56, c3(214, 170, 40), 30)
	box(pk, "Collar", px - 8, py + 19, 16, 8, c3(250, 250, 245), 31)
	dot(pk, "Head", px, py, 42, c3(248, 240, 234), 32)
	local ph = box(pk, "Hair", px - 21, py - 22, 42, 16, c3(30, 26, 26), 33); Instance.new("UICorner", ph).CornerRadius = UDim.new(0.5, 0)
	dot(pk, "EyeL", px - 8, py - 2, 6, c3(20, 20, 20), 34); dot(pk, "EyeR", px + 8, py - 2, 6, c3(20, 20, 20), 34)
	box(pk, "Grin", px - 12, py + 11, 24, 5, c3(20, 20, 20), 34)
	local lg = Instance.new("Folder"); lg.Name = "LeoGhost"; lg.Parent = pic
	local lx, ly = 62, 140
	box(lg, "Shirt", lx - 28, ly + 26, 56, 84, c3(245, 245, 245), 40)
	for s = 0, 4 do box(lg, "Stripe", lx - 28, ly + 30 + s * 16, 56, 8, c3(200, 50, 50), 41) end
	dot(lg, "Head", lx, ly, 58, c3(100, 66, 46), 42)
	local lh = box(lg, "Hair", lx - 29, ly - 29, 58, 22, c3(25, 18, 14), 43); Instance.new("UICorner", lh).CornerRadius = UDim.new(0.5, 0)
	dot(lg, "EyeL", lx - 11, ly - 2, 8, c3(255, 255, 255), 44); dot(lg, "EyeR", lx + 11, ly - 2, 8, c3(255, 255, 255), 44)
	dot(lg, "PupL", lx - 11, ly - 1, 4, c3(0, 0, 0), 45); dot(lg, "PupR", lx + 11, ly - 1, 4, c3(0, 0, 0), 45)
	dot(lg, "Mouth", lx, ly + 16, 16, c3(30, 8, 8), 44)
	box(lg, "HandL", lx - 52, ly - 10, 22, 26, c3(100, 66, 46), 46); box(lg, "HandR", lx + 30, ly - 10, 22, 26, c3(100, 66, 46), 46)
	local sg = Instance.new("Folder"); sg.Name = "SamGhost"; sg.Parent = pic
	local sx, sy = 292, 140
	box(sg, "Hoodie", sx - 28, sy + 26, 56, 84, c3(30, 150, 140), 40)
	dot(sg, "Head", sx, sy, 58, c3(234, 184, 146), 42)
	local bn = box(sg, "Beanie", sx - 29, sy - 31, 58, 26, c3(238, 120, 30), 43); Instance.new("UICorner", bn).CornerRadius = UDim.new(0.5, 0)
	dot(sg, "EyeL", sx - 11, sy, 7, c3(20, 20, 20), 44); dot(sg, "EyeR", sx + 11, sy, 7, c3(20, 20, 20), 44)
	box(sg, "Smile", sx - 13, sy + 15, 26, 5, c3(120, 30, 30), 44)
	for _, f in ipairs({lg, sg}) do for _, d in ipairs(f:GetChildren()) do d.Visible = false end end
	local t = Instance.new("TextLabel"); t.Name = "Cap"; t.BackgroundTransparency = 1; t.Position = UDim2.fromOffset(20, 408); t.Size = UDim2.fromOffset(350, 46)
	t.TextScaled = true; t.Font = Enum.Font.GothamBold; t.TextColor3 = c3(90, 60, 40); t.Text = "MAPLE SCHOOL " .. year; t.ZIndex = 3; t.Parent = mat
	return m
end
local photos = {}
for i = 1, 8 do
	local year = 2018 + i
	photos[i] = drawPhoto(hall, i, year, HX + (i - 4.5) * 4.7)
end
-- the newest photo (2026) stays hidden until a scene shows it (see PD.hall in the Part files)
do
	local p = hall.Photo2026
	for _, d in ipairs(p:GetDescendants()) do if d:IsA("BasePart") then d.Transparency = 1 elseif d:IsA("SurfaceGui") then d.Enabled = false end end
end
return "picture day set built: " .. #root:GetDescendants() .. " instances"
