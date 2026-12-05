-- "Every Shortcut Moves Your House Away" set (ReplicatedStorage.SC): one very long street. Build once in Edit: require(SC).build() -> workspace.Set.SC
-- Local coords: x along the road (the yellow house slides toward +x), z across; ground top y = 0.9. Cameras look down the road (+x) or across it.
-- workspace.Set.SC.Home = Sam's yellow house + porch, facing -x. SC.D(n) = local x of its facade when n streets away.
local V3, C3 = Vector3.new, Color3.fromRGB
local RS = game:GetService("ReplicatedStorage")
local SC = {}
SC.O = V3(0, 0.5, 700)
local FLOOR = 0.9
function SC.W(x, y, z) return V3(SC.O.X + x, y, SC.O.Z + z) end
function SC.R(x, z) return SC.W(x, FLOOR, z) end
function SC.D(n) return 6 + 18 * n end
local W = SC.W

local function part(parent, name, size, cf, color, mat, shape)
	local p = Instance.new("Part"); p.Name = name; p.Anchored = true; p.CanCollide = false; p.CastShadow = false; p.Size = size; p.CFrame = cf
	p.Color = color; p.Material = mat or Enum.Material.SmoothPlastic; p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = parent
	return p
end
local function box(parent, name, w, h, d, x, y, z, color, mat) return part(parent, name, V3(w, h, d), CFrame.new(W(x, y, z)), color, mat) end
local function model(parent, name) local m = Instance.new("Model"); m.Name = name; m.Parent = parent; return m end
local function text(p, face, str, color, ppu)
	local g = Instance.new("SurfaceGui"); g.Face = face; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud = ppu or 70; g.LightInfluence = 0.2; g.Parent = p
	local t = Instance.new("TextLabel"); t.Name = "Text"; t.Size = UDim2.fromScale(0.94, 0.94); t.Position = UDim2.fromScale(0.03, 0.03); t.BackgroundTransparency = 1
	t.Text = str; t.TextColor3 = color; t.TextScaled = true; t.Font = Enum.Font.GothamBlack; t.Parent = g
	return t
end

function SC.count(n)
	for _, d in ipairs(workspace.Set.SC.Counter:GetDescendants()) do
		if d:IsA("TextLabel") then d.Text = n == 0 and "HOME\nHERE" or ("HOME\n" .. n .. (n == 1 and " STREET" or " STREETS")) end
	end
end

local WHITE, WOOD, METAL = C3(250, 246, 238), C3(150, 104, 66), C3(70, 74, 86)

-- show or hide the whole yellow house (12 streets: "no house in sight")
function SC.hide(on)
	for _, d in ipairs(workspace.Set.SC.Home:GetDescendants()) do
		if d:IsA("BasePart") then d.LocalTransparencyModifier = 0
			if d:GetAttribute("T") == nil then d:SetAttribute("T", d.Transparency) end
			d.Transparency = on and 1 or d:GetAttribute("T")
		elseif d:IsA("SurfaceGui") or d:IsA("Light") then d.Enabled = not on end
	end
end

-- church clock: "6:40" turns the two hands
function SC.clock(str)
	local h, mm = str:match("^(%d+):(%d+)$")
	local gui = workspace.Set.SC.Square.ClockFace.Gui
	for name, a in pairs({Hour = (tonumber(h) % 12) * 30 + tonumber(mm) / 2, Minute = tonumber(mm) * 6}) do
		local f = gui[name]
		local len = f.Size.Y.Scale / 2
		f.Position = UDim2.fromScale(0.5 + math.sin(math.rad(a)) * len, 0.5 - math.cos(math.rad(a)) * len); f.Rotation = a
	end
end

SC.SQ = -100   -- the town square's centre x (behind the start of the street)
local function square(m, MN)
	local X = SC.SQ
	local s = model(m, "Square")
	box(s, "Cobble", 56, 0.5, 52, X, FLOOR - 0.17, 0, C3(168, 140, 120), Enum.Material.Cobblestone).CanCollide = true
	for i = 0, 23 do   -- fountain at (X, 6)
		local a = i / 24 * math.pi * 2
		local at = CFrame.new(W(X + math.cos(a) * 3.5, FLOOR + 0.8, 6 + math.sin(a) * 3.5)) * CFrame.Angles(0, -a, 0)
		part(s, "Ring", V3(1.3, 1.6, 0.98), at, i % 2 == 0 and C3(164, 158, 150) or C3(148, 142, 136), Enum.Material.Cobblestone)
		part(s, "Cap", V3(1.5, 0.2, 1.02), at * CFrame.new(0, 0.9, 0), C3(232, 228, 220), Enum.Material.Marble)
	end
	local function disc(nm, dia, th, y, col, mat) return part(s, nm, V3(th, dia, dia), CFrame.new(W(X, y, 6)) * CFrame.Angles(0, 0, math.pi / 2), col, mat, Enum.PartType.Cylinder) end
	disc("Water", 5.9, 1.2, FLOOR + 0.7, C3(70, 168, 235), Enum.Material.Glass).Transparency = 0.35
	disc("Column", 1.1, 3.4, FLOOR + 1.9, C3(232, 228, 220), Enum.Material.Marble)
	disc("Bowl", 3.0, 0.45, FLOOR + 3.7, C3(232, 228, 220), Enum.Material.Marble)
	disc("Jet", 0.5, 1.4, FLOOR + 4.6, C3(190, 230, 255), Enum.Material.Neon).Transparency = 0.3
	-- bench and mailbox
	box(s, "BenchSeat", 5, 0.35, 1.6, X + 11, FLOOR + 1.6, -1, WOOD, Enum.Material.WoodPlanks)
	box(s, "BenchBack", 5, 1.6, 0.3, X + 11, FLOOR + 2.7, -0.2, WOOD, Enum.Material.WoodPlanks)
	for _, dx in ipairs({-2.2, 2.2}) do box(s, "BenchLeg", 0.3, 1.5, 1.4, X + 11 + dx, FLOOR + 0.75, -1, METAL, Enum.Material.Metal) end
	box(s, "MailPost", 0.4, 2.4, 0.4, X - 11, FLOOR + 1.2, -1, METAL, Enum.Material.Metal)
	box(s, "MailBox", 1.6, 1.5, 1.3, X - 11, FLOOR + 3.1, -1, C3(30, 80, 190))
	box(s, "MailSlot", 1.0, 0.18, 0.1, X - 11, FLOOR + 3.4, -1.7, C3(20, 20, 24))
	-- church and clock tower, facing -z
	box(s, "Church", 20, 15, 10, X + 6, FLOOR + 7.5, 30, C3(206, 196, 176), Enum.Material.Brick)
	box(s, "ChurchRoof", 21, 1, 11, X + 6, FLOOR + 15.4, 30, C3(82, 66, 70), Enum.Material.Slate)
	box(s, "Door", 4, 7, 0.3, X + 8, FLOOR + 3.5, 24.9, C3(96, 60, 40), Enum.Material.Wood)
	box(s, "Tower", 8, 28, 8, X - 8, FLOOR + 14, 28, C3(196, 184, 164), Enum.Material.Brick)
	for i = 0, 5 do box(s, "Spire", 8.6 - i * 1.4, 1.2, 8.6 - i * 1.4, X - 8, FLOOR + 28.6 + i * 1.2, 28, C3(52, 60, 92), Enum.Material.Slate) end
	local face = box(s, "ClockFace", 6.4, 6.4, 0.3, X - 8, FLOOR + 22, 23.85, C3(196, 184, 164))
	local g = Instance.new("SurfaceGui"); g.Name = "Gui"; g.Face = Enum.NormalId.Front; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud = 60; g.LightInfluence = 0.15; g.Parent = face
	local function frame(name, w, h, px, py, col, round, z)
		local f = Instance.new("Frame"); f.Name = name; f.AnchorPoint = Vector2.new(0.5, 0.5); f.Size = UDim2.fromScale(w, h); f.Position = UDim2.fromScale(px, py)
		f.BackgroundColor3 = col; f.BorderSizePixel = 0; f.ZIndex = z or 1; f.Parent = g
		if round then local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0.5, 0); c.Parent = f end
		return f
	end
	frame("Rim", 1, 1, 0.5, 0.5, C3(232, 184, 60), true); frame("Dial", 0.9, 0.9, 0.5, 0.5, C3(252, 246, 226), true, 2)
	for i = 1, 12 do
		local a = math.rad(i * 30)
		local t = Instance.new("TextLabel"); t.AnchorPoint = Vector2.new(0.5, 0.5); t.Position = UDim2.fromScale(0.5 + math.sin(a) * 0.35, 0.5 - math.cos(a) * 0.35)
		t.Size = UDim2.fromScale(0.14, 0.14); t.BackgroundTransparency = 1; t.Text = tostring(i); t.TextScaled = true; t.Font = Enum.Font.GothamBlack; t.TextColor3 = i == 7 and C3(214, 20, 20) or C3(24, 20, 28); t.ZIndex = 3; t.Parent = g
		if i == 7 then t.Size = UDim2.fromScale(0.24, 0.24) end
	end
	frame("Hour", 0.055, 0.22, 0.5, 0.4, C3(18, 16, 20), false, 4); frame("Minute", 0.035, 0.34, 0.5, 0.33, C3(180, 24, 30), false, 5)
	frame("Pin", 0.07, 0.07, 0.5, 0.5, C3(232, 184, 60), true, 6)
	for _, o in ipairs({{-24, 5}, {26, 6}}) do MN.house(m, "SqHouse" .. o[2], X + o[1], 25, 1, 16, 13, 12, {col = C3(184, 128, 104), far = true}) end
	for _, o in ipairs({{-17, 2}, {20, 2}, {-17, -14}, {20, -14}}) do MN.lamp(s, "SqLamp", X + o[1], o[2]) end
	for k = -6, 6 do MN.green(m, k % 2 == 0 and "Oak" or "Pine", X + k * 8, 48 + (k % 3) * 4, 1.9) end
	for k = -3, 4 do MN.green(m, k % 2 == 0 and "Oak" or "Pine", X - 38, k * 11, 1.7) end
end

function SC.build()
	local MN = require(RS:WaitForChild("MN"):Clone())
	MN.O = SC.O
	local set = workspace:FindFirstChild("Set") or Instance.new("Folder", workspace); set.Name = "Set"
	local old = set:FindFirstChild("SC"); if old then old:Destroy() end
	local m = Instance.new("Model"); m.Name = "SC"

	-- ground, road, sidewalks, one crosswalk per "street"
	box(m, "Ground", 480, 0.4, 260, 110, FLOOR - 0.45, 0, C3(104, 142, 76), Enum.Material.Grass).CanCollide = true
	box(m, "Road", 420, 0.4, 20, 130, FLOOR - 0.2, 0, C3(112, 110, 116), Enum.Material.Asphalt).CanCollide = true
	for _, s in ipairs({-1, 1}) do
		box(m, "Walk", 420, 0.5, 4.4, 130, FLOOR - 0.18, s * 12.2, C3(196, 190, 180), Enum.Material.Concrete).CanCollide = true
		box(m, "Curb", 420, 0.55, 0.5, 130, FLOOR - 0.14, s * 9.9, C3(150, 146, 140), Enum.Material.Concrete)
	end
	for x = -48, 300, 7 do box(m, "Dash", 3.4, 0.04, 0.35, x, FLOOR + 0.02, 0, C3(226, 196, 96)) end
	for k = 0, 13 do
		for z = -8, 8, 2.6 do box(m, "Stripe", 2.4, 0.05, 1.3, SC.D(k) + 8, FLOOR + 0.03, z, C3(238, 236, 228)) end
	end

	-- houses along both sides (far ones are the cheap version); Hale's at x = -6, Leo's blue door at x = 40, the school at x = 18
	local COLS = {C3(222, 208, 178), C3(158, 180, 156), C3(204, 146, 124), C3(148, 170, 188), C3(218, 206, 180), C3(166, 188, 170)}
	local ROOFS = {C3(122, 80, 66), C3(70, 78, 94), C3(82, 66, 60)}
	local i = 0
	for x = -30, 258, 24 do
		for _, s in ipairs({1, -1}) do
			i += 1
			local hx = s == 1 and x or x + 12
			if not (s == 1 and (hx == 18 or hx == 42)) then
				MN.house(m, "H" .. i, hx, s * 24, s, 18, 13 + i % 2 * 2, 13, {col = COLS[i % #COLS + 1], roof = ROOFS[i % #ROOFS + 1], door = C3(90, 70, 60), far = hx > 70})
			end
		end
	end
	MN.house(m, "LeoHouse", 42, 22, 1, 18, 14, 13, {col = C3(238, 232, 220), roof = C3(70, 78, 94), door = C3(24, 96, 232), shutter = C3(60, 120, 220)})
	for x = -24, 260, 36 do MN.lamp(m, "Lamp", x, -13.6) end
	for x = -40, 290, 15 do
		for _, s in ipairs({1, -1}) do MN.green(m, (x % 2 == 0) and "Oak" or "Pine", x, s * (48 + (x * 7) % 11), 1.5) end
	end
	for k = -5, 5 do MN.green(m, k % 2 == 0 and "Oak" or "Pine", 292 + math.abs(k % 3) * 6, k * 11, 2.4) end

	-- Mrs. Hale's garden: low picket fence, flower beds, a rose arch
	MN.fence(m, "HaleFenceL", -17, -9.5, 15); MN.fence(m, "HaleFenceR", -2.5, 5, 15)
	local g = model(m, "Garden")
	local FL = {C3(220, 60, 90), C3(246, 196, 60), C3(170, 90, 200), C3(250, 250, 250), C3(240, 120, 60)}
	for bed = 0, 3 do
		local bx, bz = -13 + bed * 5, 17.5 + (bed % 2) * 1.6
		box(g, "Soil", 4, 0.5, 2.2, bx, FLOOR + 0.25, bz, C3(104, 72, 50), Enum.Material.Ground)
		for k = 0, 13 do
			local px, pz = bx - 1.7 + (k % 7) * 0.57, bz - 0.5 + math.floor(k / 7) * 1.0
			box(g, "Stem", 0.12, 0.8, 0.12, px, FLOOR + 0.8, pz, C3(70, 130, 60))
			part(g, "Bloom", V3(0.46, 0.46, 0.46), CFrame.new(W(px, FLOOR + 1.3 + (k % 3) * 0.12, pz)), FL[(k + bed) % #FL + 1], nil, Enum.PartType.Ball)
		end
	end
	local name = box(g, "NamePlate", 2.6, 1.1, 0.2, -2.2, FLOOR + 3.1, 14.7, WHITE)
	box(g, "NamePost", 0.25, 2.6, 0.25, -2.2, FLOOR + 1.3, 14.9, WOOD, Enum.Material.Wood)
	text(name, Enum.NormalId.Front, "MRS. HALE", C3(80, 40, 60))

	-- the school: brick front, windows, green fence with a sign
	local sc = model(m, "School")
	box(sc, "Brick", 22, 15, 9, 18, FLOOR + 7.5, 28, C3(168, 90, 70), Enum.Material.Brick)
	box(sc, "Trim", 22.6, 0.9, 9.6, 18, FLOOR + 15.2, 28, WHITE)
	for _, wx in ipairs({11, 15.5, 20.5, 25}) do
		for _, wy in ipairs({5, 10.8}) do
			box(sc, "Frame", 3.2, 3.8, 0.2, wx, FLOOR + wy, 23.45, WHITE); box(sc, "Glass", 2.7, 3.3, 0.2, wx, FLOOR + wy, 23.35, C3(96, 130, 160), Enum.Material.Glass)
		end
	end
	local sn = box(sc, "Sign", 8, 1.5, 0.25, 18, FLOOR + 13.6, 23.3, C3(40, 60, 50))
	text(sn, Enum.NormalId.Front, "BIRCH SCHOOL", C3(255, 224, 120))
	local fm = model(m, "SchoolFence")
	for x = 11, 25, 1.15 do box(fm, "Bar", 0.28, 3.0, 0.28, x, FLOOR + 1.5, 13.8, C3(46, 110, 70), Enum.Material.Metal) end
	for _, y in ipairs({0.6, 2.7}) do box(fm, "Rail", 15, 0.28, 0.34, 18, FLOOR + y, 13.8, C3(46, 110, 70), Enum.Material.Metal) end

	-- puddle on the camera-side sidewalk
	local pud = part(m, "Puddle", V3(0.06, 4.2, 4.2), CFrame.new(W(14, FLOOR + 0.1, -12)) * CFrame.Angles(0, 0, math.rad(90)), C3(120, 170, 215), Enum.Material.Glass, Enum.PartType.Cylinder)
	pud.Transparency = 0.2; pud.Reflectance = 0.25

	square(m, MN)
	-- parked cars (the man steps over the first one)
	local function car(nm, x, z, col)
		local c = model(m, nm)
		box(c, "Body", 8.6, 1.6, 4.2, x, FLOOR + 1.5, z, col)
		box(c, "Cab", 4.6, 1.5, 3.9, x + 0.5, FLOOR + 3.0, z, col)
		box(c, "Win", 4.0, 1.0, 4.0, x + 0.5, FLOOR + 3.05, z, C3(150, 196, 220), Enum.Material.Glass)
		for _, dx in ipairs({-2.9, 2.9}) do
			for _, dz in ipairs({-2.0, 2.0}) do part(c, "Wheel", V3(0.7, 1.7, 1.7), CFrame.new(W(x + dx, FLOOR + 0.85, z + dz)) * CFrame.Angles(0, math.rad(90), 0), C3(28, 28, 32), nil, Enum.PartType.Cylinder) end
		end
	end
	car("CarA", 30, 6.6, C3(190, 50, 48))
	car("CarB", 74, -6.6, C3(60, 100, 170))
	car("CarC", SC.SQ - 6, -12, C3(60, 130, 90))
	car("CarD", SC.SQ + 6, -12, C3(220, 170, 50))

	-- street counter sign by the near end: faces -x (the camera looking down the road)
	local ct = model(m, "Counter")
	box(ct, "Post", 0.4, 6, 0.4, 9, FLOOR + 3, -8.6, METAL, Enum.Material.Metal)
	local plate = box(ct, "Plate", 0.25, 2.6, 3.4, 8.7, FLOOR + 6.8, -8.6, C3(30, 110, 70))
	text(plate, Enum.NormalId.Left, "HOME\n3 STREETS", WHITE)

	-- Sam's yellow house: built facing -z at the origin of its own model, then turned to face -x (toward Sam)
	local home = model(m, "Home")
	MN.house(home, "Home", 0, 0, 1, 16, 12, 12, {col = C3(255, 206, 46), roof = C3(168, 62, 50), door = C3(60, 120, 90), shutter = C3(250, 246, 238)})
	box(home, "Porch", 12, 0.9, 6, 0, FLOOR + 0.45, -3, C3(214, 200, 176), Enum.Material.Concrete)
	box(home, "PorchRoof", 13, 0.5, 6.4, 0, FLOOR + 8.4, -3.1, C3(168, 62, 50))
	for _, dx in ipairs({-5.8, 5.8}) do box(home, "PorchPost", 0.6, 8.2, 0.6, dx, FLOOR + 4.3, -5.7, WHITE) end
	for _, p in ipairs(home:GetChildren()) do if p.Name == "HomePath" or p.Name == "HomeStoop" or p.Name == "Bush" then p:Destroy() end end
	home.WorldPivot = CFrame.new(W(0, FLOOR, 0))
	home:PivotTo(CFrame.new(W(SC.D(3), FLOOR, 0)) * CFrame.Angles(0, math.rad(90), 0))

	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") and d.Name ~= "Ground" and d.Name ~= "Road" and d.Name ~= "Walk" and d.Name ~= "Porch" and d.Name ~= "Cobble" then d.CanCollide = false; d.CanQuery = false end
	end
	m.Parent = set
	return m
end
return SC
