-- "The Secret Santa" set + runtime helpers (ReplicatedStorage.SS; NOT in the Parts folder).
-- Build once in Edit: require(SS:Clone()).build(); then .buildGlobes() (heavy: ~100 tiny clones) -> workspace.Set.SS.
-- Local coords: x right (+x = window wall), z toward the BACK wall (shelf, +z); the board is on the FRONT wall (-z). y = studs above the floor.
-- Students sit facing the board (-z). Room 72 x 56, walls 34 high, ceiling CanQuery=false (WORKFLOW 4.4).
local SS = {}
local V3, C3, CF = Vector3.new, Color3.fromRGB, CFrame.new
local TS = game:GetService("TweenService")
SS.O = V3(0, 0.5, 1500)     -- room centre on the baseplate (top y 0.5)
local FLOOR = 0.9           -- floor top (world y)
local W_, D_, H_ = 72, 56, 34
function SS.W(x, y, z) return V3(SS.O.X + x, FLOOR + (y or 0), SS.O.Z + z) end
local W = SS.W
-- fixed prop positions as module constants (a Play-side require never runs build(): these were nil on rehearsal 2)
SS.CLOCK_C = W(14, 12, -D_ / 2 + 0.6 + 0.55)
SS.BOLT_OPEN = CF(W(-W_ / 2 + 0.5 + 0.72, 5.4, -15.9)); SS.BOLT_SHUT = CF(W(-W_ / 2 + 0.5 + 0.72, 5.4, -15.2))

local function part(parent, name, size, cf, color, mat, shape)
	local p = Instance.new("Part")
	p.Name = name; p.Anchored = true; p.CanCollide = false; p.CastShadow = true; p.Size = size; p.CFrame = cf
	p.Color = color; p.Material = mat or Enum.Material.SmoothPlastic; p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = parent
	return p
end
local function gui(p, face, pps)
	local g = Instance.new("SurfaceGui"); g.Face = face or Enum.NormalId.Front; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = pps or 60; g.LightInfluence = 1; g.Parent = p
	return g
end
local function label(parent, text, pos, size, color, font)
	local t = Instance.new("TextLabel"); t.Name = "T"; t.BackgroundTransparency = 1; t.Position = pos; t.Size = size; t.Text = text
	t.TextColor3 = color or C3(30, 30, 30); t.Font = font or Enum.Font.GothamBlack; t.TextScaled = true; t.TextWrapped = true; t.Parent = parent
	return t
end
local function model(parent, name) local m = Instance.new("Model"); m.Name = name; m.Parent = parent; return m end
-- hidden focus mark for inserts (WORKFLOW Kit facts: Model + transparent CanQuery=false part, unique FM_ name)
local function mark(parent, name, pos, size)
	local m = model(parent, name)
	local p = part(m, "Mark", size or V3(1, 1, 1), CF(pos), C3(255, 0, 0)); p.Transparency = 1; p.CanQuery = false; p.CastShadow = false
	m.PrimaryPart = p
	return m
end
local function light(p, color, bright, range)
	local l = Instance.new("PointLight"); l.Color = color; l.Brightness = bright; l.Range = range; l.Shadows = false; l.Parent = p; return l
end

local WOOD, DARK, WALL, TRIM = C3(196, 156, 108), C3(120, 84, 56), C3(232, 222, 200), C3(150, 112, 80)
local RED, GOLD, BRASS, GREEN = C3(196, 36, 40), C3(236, 190, 70), C3(200, 160, 70), C3(40, 110, 60)
SS.COLS = {-22.5, -13.5, -4.5, 4.5, 13.5, 22.5}   -- desk x, 9 studs centre to centre (plan fix 8)
SS.ROWS = {-8, 1, 10, 19}                         -- desk z (front row first)
SS.CHAIR_DZ = 2.6                                 -- chair centre is 2.6 studs behind (+z) the desk centre

-- ------------------------------------------------------------------------------------------------ room
local function room(set)
	local m = model(set, "Room")
	part(m, "Floor", V3(W_, 0.4, D_), CF(W(0, -0.2, 0)), C3(170, 128, 88), Enum.Material.WoodPlanks).CanCollide = true
	local ceil = part(m, "Ceiling", V3(W_, 0.4, D_), CF(W(0, H_ + 0.2, 0)), C3(240, 236, 226)); ceil.CanQuery = false
	local walls = {
		{"WallBack", V3(W_, H_, 0.6), W(0, H_ / 2, D_ / 2)}, {"WallFront", V3(W_, H_, 0.6), W(0, H_ / 2, -D_ / 2)},
		{"WallLeft", V3(0.6, H_, D_), W(-W_ / 2, H_ / 2, 0)}, {"WallRight", V3(0.6, H_, D_), W(W_ / 2, H_ / 2, 0)},
	}
	for _, w in ipairs(walls) do part(m, w[1], w[2], CF(w[3]), WALL, Enum.Material.Plaster) end
	-- wainscot band (lower 4 studs) + chair rail on all four walls
	part(m, "WainBack", V3(W_, 4, 0.3), CF(W(0, 2, D_ / 2 - 0.4)), C3(120, 150, 140), Enum.Material.Wood)
	part(m, "WainFront", V3(W_, 4, 0.3), CF(W(0, 2, -D_ / 2 + 0.4)), C3(120, 150, 140), Enum.Material.Wood)
	part(m, "WainLeft", V3(0.3, 4, D_), CF(W(-W_ / 2 + 0.4, 2, 0)), C3(120, 150, 140), Enum.Material.Wood)
	part(m, "WainRight", V3(0.3, 4, D_), CF(W(W_ / 2 - 0.4, 2, 0)), C3(120, 150, 140), Enum.Material.Wood)
	-- ceiling lamps: visible panels with a light each (every light has a visible source)
	for _, x in ipairs({-18, 0, 18}) do for _, z in ipairs({-12, 8}) do
		local p = part(m, "Lamp", V3(8, 0.3, 2.4), CF(W(x, H_ - 0.3, z)), C3(255, 250, 235), Enum.Material.Neon); p.CanQuery = false; p.CastShadow = false
		light(p, C3(255, 236, 210), 1.2, 44)
	end end
	return m
end

-- ------------------------------------------------------------------------------------------------ front wall: board, clock, garland
local function front(set)
	local m = model(set, "Front")
	local z = -D_ / 2 + 0.6
	part(m, "BoardFrame", V3(24, 9, 0.3), CF(W(-4, 9, z)), C3(160, 160, 165), Enum.Material.Metal)
	local b = part(m, "Board", V3(23, 8, 0.2), CF(W(-4, 9, z + 0.2)), C3(248, 248, 246))
	local g = gui(b, Enum.NormalId.Back, 40)   -- faces +z (into the room)
	label(g, "SECRET SANTA", UDim2.fromScale(0.05, 0.08), UDim2.fromScale(0.9, 0.34), RED)
	label(g, "OPEN YOURS ON FRIDAY", UDim2.fromScale(0.08, 0.5), UDim2.fromScale(0.84, 0.22), C3(30, 60, 140))
	label(g, "PARTY 3:00", UDim2.fromScale(0.3, 0.76), UDim2.fromScale(0.4, 0.16), C3(30, 120, 60))
	mark(set, "FM_SS_BOARD", W(-4, 9, z + 0.5), V3(20, 6, 0.2))
	-- garland along the board top
	for i = 0, 11 do
		local p = part(m, "Garland", V3(2.2, 0.7, 0.7), CF(W(-15 + i * 2, 13.8 - math.abs(math.sin(i * 0.9)) * 0.4, z + 0.5)), GREEN, Enum.Material.Grass)
		p.CastShadow = false
		local o = part(m, "Bulb", V3(0.4, 0.4, 0.4), CF(W(-14.4 + i * 2, 13.4, z + 0.9)), ({RED, GOLD, C3(60, 120, 230)})[i % 3 + 1], Enum.Material.Neon, Enum.PartType.Ball); o.CastShadow = false
	end
	-- wall clock (hands turned by SS.clock)
	local c = model(set, "Clock")
	local face = part(c, "Face", V3(0.3, 3.4, 3.4), CF(W(14, 12, z + 0.3)) * CFrame.Angles(0, math.rad(90), 0), C3(252, 250, 244), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
	local rim = part(c, "Rim", V3(0.25, 3.8, 3.8), CF(W(14, 12, z + 0.15)) * CFrame.Angles(0, math.rad(90), 0), C3(40, 40, 46), Enum.Material.Metal, Enum.PartType.Cylinder)
	for h = 1, 12 do
		local a = math.rad(h * 30)
		part(c, "Tick", V3(0.14, 0.4, 0.06), CF(W(14 + math.sin(a) * 1.35, 12 + math.cos(a) * 1.35, z + 0.5)) * CFrame.Angles(0, 0, -a), C3(30, 30, 30)).CastShadow = false
	end
	part(c, "Hour", V3(0.18, 0.95, 0.06), CF(SS.CLOCK_C), C3(20, 20, 20)).CastShadow = false
	part(c, "Minute", V3(0.12, 1.35, 0.06), CF(SS.CLOCK_C + V3(0, 0, 0.04)), C3(20, 20, 20)).CastShadow = false
	mark(set, "FM_SS_CLOCK", W(14, 12, z + 0.6), V3(3.4, 3.4, 0.2))
	return m
end

-- ------------------------------------------------------------------------------------------------ left wall: door + bolt; right wall: windows + snow
local function sides(set)
	local m = model(set, "Sides")
	local x = -W_ / 2 + 0.5
	part(m, "DoorFrame", V3(0.4, 10, 6), CF(W(x, 5, -18)), TRIM, Enum.Material.Wood)
	part(m, "Door", V3(0.35, 9.4, 5.2), CF(W(x + 0.25, 4.7, -18)), C3(150, 104, 70), Enum.Material.Wood)
	part(m, "DoorWindow", V3(0.36, 2.4, 1.6), CF(W(x + 0.3, 6.6, -18)), C3(200, 220, 235), Enum.Material.Glass).Transparency = 0.3
	part(m, "Knob", V3(0.4, 0.4, 0.4), CF(W(x + 0.6, 4.2, -16)), BRASS, Enum.Material.Metal, Enum.PartType.Ball)
	local bolt = model(set, "Bolt")
	part(bolt, "Plate", V3(0.2, 0.6, 1.4), CF(W(x + 0.55, 5.4, -15.6)), C3(120, 120, 126), Enum.Material.Metal)
	part(bolt, "Slide", V3(0.18, 0.22, 0.9), SS.BOLT_OPEN, C3(180, 180, 186), Enum.Material.Metal)
	mark(set, "FM_SS_DOOR", W(x + 0.8, 5.4, -15.6), V3(0.2, 1.2, 1.8))
	-- bulletin board with paper snowflakes
	part(m, "Cork", V3(0.3, 7, 14), CF(W(x + 0.2, 10, 4)), C3(190, 150, 100), Enum.Material.Fabric)
	for i = 1, 9 do
		local s = part(m, "Flake", V3(0.1, 1.2, 1.2), CF(W(x + 0.4, 8 + (i % 3) * 2, -2 + i * 1.3)) * CFrame.Angles(math.rad(i * 25), 0, 0), C3(250, 250, 255))
		s.CastShadow = false
	end
	-- right wall windows (snow falls outside: a December afternoon)
	local xr = W_ / 2 - 0.4
	for _, z in ipairs({-14, 0, 14}) do
		part(m, "WinFrame", V3(0.5, 11, 9), CF(W(xr, 9.5, z)), C3(245, 245, 240), Enum.Material.Wood)
		local gl = part(m, "Glass", V3(0.55, 10, 8), CF(W(xr - 0.02, 9.5, z)), C3(214, 226, 240), Enum.Material.Glass); gl.Transparency = 0.15; gl.CastShadow = false
		part(m, "Mullion", V3(0.6, 10, 0.3), CF(W(xr - 0.05, 9.5, z)), C3(245, 245, 240), Enum.Material.Wood)
		part(m, "Sill", V3(1.4, 0.3, 9.4), CF(W(xr - 0.6, 4.2, z)), C3(245, 245, 240), Enum.Material.Wood)
		-- outside: snowy yard + falling snow
		local snow = part(m, "OutSnow", V3(1, 1, 9), CF(W(xr + 3, 16, z)), C3(255, 255, 255)); snow.Transparency = 1; snow.CanQuery = false
		local e = Instance.new("ParticleEmitter"); e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Rate = 30; e.Lifetime = NumberRange.new(4, 6)
		e.Speed = NumberRange.new(2, 3); e.EmissionDirection = Enum.NormalId.Bottom; e.Size = NumberSequence.new(0.18); e.Color = ColorSequence.new(C3(255, 255, 255))
		e.SpreadAngle = Vector2.new(20, 20); e.LightInfluence = 0; e.Parent = snow
	end
	part(m, "Yard", V3(30, 6, D_), CF(W(W_ / 2 + 15, -2.6, 0)), C3(240, 244, 250), Enum.Material.Snow).CanQuery = false
	return m
end

-- ------------------------------------------------------------------------------------------------ desks, chairs, teacher desk, gift table
local function desk(parent, name, cf, w, d, top)
	local g = model(parent, name)
	part(g, "Top", V3(w, 0.25, d), cf * CF(0, top - 0.125, 0), WOOD, Enum.Material.Wood)
	for _, sx in ipairs({-1, 1}) do for _, sz in ipairs({-1, 1}) do
		part(g, "Leg", V3(0.25, top - 0.25, 0.25), cf * CF(sx * (w / 2 - 0.25), (top - 0.25) / 2, sz * (d / 2 - 0.25)), C3(90, 90, 96), Enum.Material.Metal)
	end end
	return g
end
local function chair(parent, name, cf)   -- seat top 1.9 above the floor, back toward +z (kids face -z)
	local g = model(parent, name)
	part(g, "Seat", V3(2, 0.25, 2), cf * CF(0, 1.78, 0), C3(70, 110, 170))
	part(g, "Back", V3(2, 1.8, 0.2), cf * CF(0, 2.8, 1), C3(70, 110, 170))
	for _, sx in ipairs({-1, 1}) do for _, sz in ipairs({-1, 1}) do part(g, "Leg", V3(0.18, 1.66, 0.18), cf * CF(sx * 0.8, 0.83, sz * 0.8), C3(90, 90, 96), Enum.Material.Metal) end end
	return g
end
function SS.seat(col, row) return W(SS.COLS[col], 2.0, SS.ROWS[row] + SS.CHAIR_DZ) end   -- K.sit input (seat top)
function SS.deskTop(col, row) return W(SS.COLS[col], 2.9, SS.ROWS[row]) end
local function furniture(set)
	local m = model(set, "Desks")
	for r, z in ipairs(SS.ROWS) do for c, x in ipairs(SS.COLS) do
		desk(m, "Desk_" .. c .. "_" .. r, CF(W(x, 0, z)), 3.4, 2.2, 2.9)
		chair(m, "Chair_" .. c .. "_" .. r, CF(W(x, 0, z + SS.CHAIR_DZ)))
	end end
	local t = model(set, "Teacher")
	desk(t, "HaleDesk", CF(W(-22, 0, -19)), 7, 3.4, 3.2)
	part(t, "Apple", V3(0.6, 0.6, 0.6), CF(W(-24.5, 3.5, -19)), C3(200, 30, 30), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
	part(t, "Books", V3(1.6, 0.8, 1.2), CF(W(-19.6, 3.6, -19.4)), C3(60, 80, 140))
	-- red paper roll on Hale's desk (line 12 plant)
	part(t, "PaperRoll", V3(3.2, 0.6, 0.6), CF(W(-21, 3.6, -18.4)), RED, Enum.Material.Fabric, Enum.PartType.Cylinder)   -- cylinder axis = x
	desk(set, "GiftTable", CF(W(0, 0, -17)), 10, 3.6, 2.9)
	mark(set, "FM_SS_TABLE", W(0, 3.3, -17), V3(8, 0.6, 3))
	mark(set, "FM_SS_HALEDESK", W(-22, 3.8, -19), V3(6, 1.2, 3))
end

-- ------------------------------------------------------------------------------------------------ class tree + 24 gifts
local function tree(set)
	local m = model(set, "Tree")
	local base = W(27, 0, -19)
	-- Creator Store tree (Roblox, asset 67187806; no scripts) kept in ServerStorage.XmasTree, scaled to 14 studs
	local src = game.ServerStorage:FindFirstChild("XmasTree")
	if src then
		local c = src:Clone()
		local _, size = c:GetBoundingBox(); c:ScaleTo(c:GetScale() * 14 / size.Y)
		local cf2, size2 = c:GetBoundingBox()
		c:PivotTo(c:GetPivot() + (base - V3(cf2.X, cf2.Y - size2.Y / 2, cf2.Z)))
		for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.Anchored = true; p.CanCollide = false end end
		c.Parent = m
	end
	local glow = part(m, "StarGlow", V3(0.6, 0.6, 0.6), CF(base + V3(0, 13.6, 0)), C3(255, 220, 90), Enum.Material.Neon, Enum.PartType.Ball); glow.CastShadow = false
	light(glow, C3(255, 214, 150), 1.4, 18)
	-- 24 gifts in a ring under the tree, red paper, gold ribbon, gold tag (tag text set per gift by SS.tagText)
	local g = model(set, "Gifts")
	for i = 1, 24 do
		local a = i / 24 * math.pi * 2
		local rr = 4.6 + (i % 3) * 1.1
		local s = 1.2 + (i % 4) * 0.25
		local cf = CF(base + V3(math.cos(a) * rr, s / 2, math.sin(a) * rr)) * CFrame.Angles(0, a, 0)
		SS.gift(g, "Gift" .. i, cf, s)
	end
end
function SS.gift(parent, name, cf, s, tag)
	local m = model(parent, name)
	local box = part(m, "Box", V3(s, s, s), cf, RED, Enum.Material.Fabric)
	part(m, "RibbonA", V3(s + 0.02, s + 0.02, 0.18), cf, GOLD, Enum.Material.Foil).CastShadow = false
	part(m, "RibbonB", V3(0.18, s + 0.02, s + 0.02), cf, GOLD, Enum.Material.Foil).CastShadow = false
	part(m, "Bow", V3(0.5, 0.3, 0.5), cf * CF(0, s / 2 + 0.15, 0), GOLD, Enum.Material.Foil, Enum.PartType.Ball).CastShadow = false
	SS.tag(m, "Tag", cf * CF(0, 0, -s / 2 - 0.06) * CF(s * 0.22, -s * 0.1, 0), tag or "")
	m.PrimaryPart = box
	return m
end
-- a gold gift tag: 1.2 x 0.8 card with a name; faces -z of its cframe (front face)
function SS.tag(parent, name, cf, text)
	local m = model(parent, name)
	local c = part(m, "Card", V3(1.2, 0.8, 0.05), cf, GOLD, Enum.Material.Foil); c.CastShadow = false
	local g = gui(c, Enum.NormalId.Front, 120)
	label(g, "TO:", UDim2.fromScale(0.06, 0.04), UDim2.fromScale(0.4, 0.3), C3(110, 60, 10), Enum.Font.GothamBold)
	local t = label(g, text, UDim2.fromScale(0.06, 0.32), UDim2.fromScale(0.88, 0.58), C3(60, 20, 10), Enum.Font.PermanentMarker); t.Name = "NameT"   -- not "Name": g.Name is the GUI's own name
	local x = Instance.new("Frame"); x.Name = "Cross"; x.BorderSizePixel = 0; x.BackgroundColor3 = RED; x.AnchorPoint = Vector2.new(0.5, 0.5)
	x.Position = UDim2.fromScale(0.5, 0.6); x.Size = UDim2.fromScale(0.9, 0.08); x.Rotation = -8; x.Visible = false; x.Parent = g
	m.PrimaryPart = c
	return m
end
-- tag text: name, crossed = draw the red strike-through, new = a second name written below in red marker
function SS.tagText(tagModel, name, crossed, new)
	local g = tagModel.Card.SurfaceGui
	g.NameT.Text = name or ""; g.Cross.Visible = crossed == true
	local n = g:FindFirstChild("New")
	if new and not n then n = label(g, "", UDim2.fromScale(0.1, 0.62), UDim2.fromScale(0.8, 0.36), RED, Enum.Font.PermanentMarker); n.Name = "New" end
	if n then n.Text = new or "" end
	if new then g.NameT.Size = UDim2.fromScale(0.88, 0.34) end
end

-- ------------------------------------------------------------------------------------------------ back wall: shelf + brass rule label + class photos
SS.SHELF_X = {}; for i = 1, 10 do SS.SHELF_X[i] = 11.7 - (i - 1) * 2.6 end   -- col 1 = screen-left as seen from the room (+x)
SS.SHELF_Y = {3.4, 6.9, 10.4}            -- plank tops: row 1 new globes (+ the 2026 slot), row 2 1996-2005, row 3 2006-2015
SS.SHELF_Y[4] = 13.9                    -- row 4 2016-2025
local SHELF_Z = D_ / 2 - 1.6
function SS.slot(col, row) return W(SS.SHELF_X[col], SS.SHELF_Y[row], SHELF_Z) end
local function shelf(set)
	local m = model(set, "Shelf")
	for r, y in ipairs(SS.SHELF_Y) do part(m, "Plank" .. r, V3(27.4, 0.3, 2.4), CF(W(0, y - 0.15, SHELF_Z)), DARK, Enum.Material.Wood) end
	for _, x in ipairs({-13.9, 13.9}) do part(m, "Side", V3(0.4, 13, 2.4), CF(W(x, 7.6, SHELF_Z)), DARK, Enum.Material.Wood) end
	part(m, "Back", V3(28, 13.4, 0.2), CF(W(0, 7.4, D_ / 2 - 0.5)), C3(110, 76, 52), Enum.Material.Wood)
	-- brass rule label, two lines, on row 3's front edge under the 2011 globe (col 6): shot 1 (plan round 2 fix 1)
	local x11 = SS.SHELF_X[6]
	local plate = part(m, "RuleLabel", V3(4.6, 0.9, 0.08), CF(W(x11, SS.SHELF_Y[3] - 0.62, SHELF_Z - 1.26)), BRASS, Enum.Material.Foil)   -- hangs from the plank edge, above row 2's balls
	local g = gui(plate, Enum.NormalId.Front, 120)
	label(g, "SECRET SANTA:", UDim2.fromScale(0.04, 0.04), UDim2.fromScale(0.92, 0.4), C3(50, 30, 10), Enum.Font.GothamBlack)
	label(g, "THE NAME ON YOUR TAG GOES IN THE GLOBE", UDim2.fromScale(0.03, 0.48), UDim2.fromScale(0.94, 0.48), C3(50, 30, 10), Enum.Font.GothamBold)
	mark(set, "FM_SS_RULE", W(x11, SS.SHELF_Y[3] - 0.2, SHELF_Z - 0.6), V3(4, 2.2, 0.2))
	mark(set, "FM_SS_SHELF1", W(SS.SHELF_X[5] + 1.3, SS.SHELF_Y[1] + 0.9, SHELF_Z - 0.4), V3(24, 2, 0.2))
	mark(set, "FM_SS_SHELF", W(0, 8, SHELF_Z - 0.4), V3(26, 10, 0.2))
	mark(set, "FM_SS_PHOTOS", W(0, 20.5, D_ / 2 - 0.6), V3(26, 10, 0.2))
end
-- a static, anchored, scaled copy of an actor with its arms lowered from the rig's raw T pose (Edit has no joint solver)
function SS.figure(src, scale, cf)
	local c = src:Clone()
	for _, d in ipairs(c:GetDescendants()) do if d:IsA("LuaSourceContainer") then d:Destroy() end end
	c:ScaleTo(scale); c:PivotTo(cf)
	for _, side in ipairs({"Left", "Right"}) do
		local j = c:FindFirstChild(side .. "UpperArm") and c[side .. "UpperArm"]:FindFirstChild(side .. "Shoulder")
		if j and j.Part0 then
			local sh = j.Part0.CFrame * j.C0
			local rot = sh * CFrame.Angles(0, 0, math.rad(side == "Left" and 70 or -70)) * sh:Inverse()
			for _, n in ipairs({"UpperArm", "LowerArm", "Hand"}) do local p = c:FindFirstChild(side .. n); if p then p.CFrame = rot * p.CFrame end end
		end
	end
	for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CastShadow = false end end
	local hum = c:FindFirstChildOfClass("Humanoid"); if hum then hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end
	return c
end
local function standOn(c, y)   -- move a figure so its feet sit at world height y (the bounding box put photo figures ~3 studs low)
	local lo = math.huge
	for _, n in ipairs({"LeftFoot", "RightFoot"}) do local f = c:FindFirstChild(n); if f then lo = math.min(lo, f.Position.Y - f.Size.Y / 2) end end
	if lo == math.huge then local cf, size = c:GetBoundingBox(); lo = cf.Y - size.Y / 2 end
	c:PivotTo(c:GetPivot() + V3(0, y - lo, 0))
end
-- 30 class photos above the shelf: a shallow 3D "photo" (backdrop + Mr. Hale and two kids as tiny figures) with a year caption.
-- (ViewportFrame photos rendered blank in Edit AND Play on 2026-11-30.)
local function photos(set, hale, kids)
	local m = model(set, "Photos")
	for i = 0, 29 do
		local col, row = i % 10, math.floor(i / 10)
		local pos = W(11.7 - col * 2.6, 17.5 + row * 3.2, D_ / 2 - 0.6)
		part(m, "Frame", V3(2.3, 2.6, 0.1), CF(pos), C3(60, 40, 30), Enum.Material.Wood)
		part(m, "Backdrop", V3(2.0, 2.3, 0.05), CF(pos - V3(0, 0, 0.08)), C3(176, 198, 222))
		local ledge = part(m, "Ledge", V3(2.0, 0.08, 0.5), CF(pos + V3(0, -0.72, -0.3)), C3(200, 190, 170))
		local cap = part(m, "Caption", V3(2.0, 0.42, 0.06), CF(pos + V3(0, -0.94, -0.1)), C3(246, 242, 232))
		label(gui(cap, Enum.NormalId.Front, 120), tostring(1996 + i), UDim2.fromScale(0.1, 0.05), UDim2.fromScale(0.8, 0.9), C3(40, 30, 20), Enum.Font.GothamBold)
		local top = ledge.Position.Y + 0.04
		for k, src in ipairs({kids[(i % #kids) + 1], hale, kids[((i + 3) % #kids) + 1]}) do
			local f = SS.figure(src, src == hale and 0.2 or 0.17, CF(pos + V3((k - 2) * 0.6, 0, -0.3)))
			standOn(f, top); f.Parent = m
		end
		if i % 5 == 4 then task.wait() end
	end
end

-- ------------------------------------------------------------------------------------------------ snow globes
-- SS.globe(parent, name, sources, pos, text, o): pos = base bottom centre. sources = list of actor models (cloned, scaled to o.scale).
-- o.animated = true: the root alone is anchored so the figure can play a clip (close globes only; plan round 1 fix 7).
local BALL = 1.7
function SS.globe(parent, name, sources, pos, text, o)
	o = o or {}
	local m = model(parent, name)
	local base = part(m, "Base", V3(1.5, 0.5, 1.5), CF(pos + V3(0, 0.25, 0)), C3(110, 70, 40), Enum.Material.Wood)
	local plate = part(m, "Plate", V3(1.0, 0.3, 0.04), CF(pos + V3(0, 0.25, -0.77)), BRASS, Enum.Material.Foil); plate.CastShadow = false
	local g = gui(plate, Enum.NormalId.Front, 200)
	label(g, text or "", UDim2.fromScale(0.02, 0.02), UDim2.fromScale(0.96, 0.96), C3(40, 24, 8), Enum.Font.GothamBlack)
	local cen = pos + V3(0, 0.5 + BALL / 2 - 0.1, 0)
	local fill = part(m, "Fill", V3(0.2, 1.3, 1.3), CF(pos + V3(0, 0.55, 0)) * CFrame.Angles(0, 0, math.rad(90)), C3(250, 252, 255), Enum.Material.Snow, Enum.PartType.Cylinder)
	fill.CastShadow = false
	local ball = part(m, "Ball", V3(BALL, BALL, BALL), CF(cen), C3(225, 238, 250), Enum.Material.Glass, Enum.PartType.Ball)
	ball.Transparency = 0.6; ball.CastShadow = false; ball.CanQuery = false
	local at = Instance.new("Attachment"); at.Position = V3(0, 0.6, 0); at.Parent = ball
	local e = Instance.new("ParticleEmitter"); e.Name = "Snow"; e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Rate = 14
	e.Lifetime = NumberRange.new(1.2, 1.8); e.Speed = NumberRange.new(0.2, 0.5); e.EmissionDirection = Enum.NormalId.Bottom; e.SpreadAngle = Vector2.new(60, 60)
	e.Size = NumberSequence.new(0.06); e.LightInfluence = 0; e.Color = ColorSequence.new(C3(255, 255, 255)); e.Parent = at
	local burst = e:Clone(); burst.Name = "Burst"; burst.Rate = 0; burst.Speed = NumberRange.new(3, 6); burst.Size = NumberSequence.new(0.12)
	burst.SpreadAngle = Vector2.new(180, 180); burst.Lifetime = NumberRange.new(0.6, 1.0); burst.Parent = at
	local n = #sources
	for i, src in ipairs(sources) do
		local c = src:Clone(); c.Name = "Fig" .. i
		for _, d in ipairs(c:GetDescendants()) do if d:IsA("LuaSourceContainer") then d:Destroy() end end
		c:ScaleTo(o.scale or (n > 1 and 0.08 or 0.11))
		local dx = (n > 1) and ((i - (n + 1) / 2) * 0.32) or 0
		c:PivotTo(CF(pos + V3(dx, 0, 0)))   -- identity rotation: the figure faces -z, into the room
		local cf, size = c:GetBoundingBox()
		c:PivotTo(c:GetPivot() + V3(0, (pos.Y + 0.62) - (cf.Y - size.Y / 2), 0))
		-- static figures have no Animator running: lower the arms from the rig's raw T pose in the joint itself (Edit test 2026-11-30)
		for _, p in ipairs(c:GetDescendants()) do
			if p:IsA("BasePart") then p.CanCollide = false; p.CanQuery = false; p.CastShadow = false; p.Anchored = p.Name == "HumanoidRootPart" end
		end
		if not o.animated then
			-- Edit has no joint solver: rotate the arm parts themselves about the shoulder point
			for _, side in ipairs({"Left", "Right"}) do
				local j = c:FindFirstChild(side .. "UpperArm") and c[side .. "UpperArm"]:FindFirstChild(side .. "Shoulder")
				if j and j.Part0 then
					local sh = j.Part0.CFrame * j.C0
					local rot = sh * CFrame.Angles(0, 0, math.rad(side == "Left" and 70 or -70)) * sh:Inverse()
					for _, n in ipairs({"UpperArm", "LowerArm", "Hand"}) do
						local p = c:FindFirstChild(side .. n); if p then p.CFrame = rot * p.CFrame end
					end
					for _, acc in ipairs(c:GetChildren()) do   -- nothing else hangs on the arms of these rigs
					end
				end
			end
			for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.Anchored = true end end
		end
		local hum = c:FindFirstChildOfClass("Humanoid"); if hum then hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end
		c.Parent = m
	end
	m.PrimaryPart = base
	mark(parent, "FM_" .. name, cen, V3(BALL, BALL + 0.6, BALL))
	return m
end
-- a figure in a close globe plays a looping clip (server Animator; replicates)
function SS.globeClip(g, animId)
	for _, c in ipairs(g:GetChildren()) do
		local hum = c:IsA("Model") and c:FindFirstChildOfClass("Humanoid")
		if hum then
			local an = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)
			local a = Instance.new("Animation"); a.AnimationId = "rbxassetid://" .. animId
			local t = an:LoadAnimation(a); t.Looped = true; t.Priority = Enum.AnimationPriority.Action; t:Play(0.1)
		end
	end
end
-- snow inside rises to the figures' knees over `secs` (plan round 2 fix 7: particles cannot rise)
function SS.globeFill(g, h, secs)
	local f = g.Fill; local base = g.Base.Position.Y + 0.25
	TS:Create(f, TweenInfo.new(secs or 1.5), {Size = V3(0.2 + h, 1.3, 1.3), CFrame = CF(V3(f.Position.X, base + (0.2 + h) / 2, f.Position.Z)) * CFrame.Angles(0, 0, math.rad(90))}):Play()
end
function SS.globeEmpty(g)   -- the figures vanish, snow keeps falling (line 20: the 15 Hale globes go empty)
	for _, c in ipairs(g:GetChildren()) do if c:IsA("Model") and c.Name:match("^Fig") then c.Parent = nil end end
end
function SS.globeCrack(g)
	g.Ball.Attachment.Burst:Emit(60)
	g.Ball.Transparency = 1; g.Fill.Transparency = 1
	SS.globeEmpty(g)
	local cr = g:FindFirstChild("Shards") or part(g, "Shards", V3(1.4, 0.2, 1.4), CF(g.Base.Position + V3(0, 0.36, 0)), C3(220, 236, 250), Enum.Material.Glass)
	cr.Transparency = 0.4; cr.CastShadow = false
end

-- ------------------------------------------------------------------------------------------------ runtime helpers
local function S() return workspace.Set.SS end
function SS.clock(h, mnt)   -- set the wall clock
	local c = S().Clock
	local ah, am = math.rad((h % 12 + mnt / 60) * 30), math.rad(mnt * 6)
	c.Hour.CFrame = CF(SS.CLOCK_C) * CFrame.Angles(0, 0, -ah) * CF(0, 0.38, 0)
	c.Minute.CFrame = CF(SS.CLOCK_C + V3(0, 0, 0.04)) * CFrame.Angles(0, 0, -am) * CF(0, 0.58, 0)
end
function SS.bolt(shut) S().Bolt.Slide.CFrame = shut and SS.BOLT_SHUT or SS.BOLT_OPEN end

-- ------------------------------------------------------------------------------------------------ build
function SS.build()
	local set = workspace:FindFirstChild("Set") or Instance.new("Folder", workspace); set.Name = "Set"
	local old = set:FindFirstChild("SS"); if old then old:Destroy() end
	local m = Instance.new("Model"); m.Name = "SS"
	room(m); front(m); sides(m); furniture(m); tree(m); shelf(m)
	m.Parent = set
	SS.clock(9, 0)
	return "built SS"
end
-- heavy part (separate call): photos + 30 old globes (3-5 tiny kids each)
function SS.buildGlobes(haleSrc, kidSrcs)
	local m = S()
	local old = m:FindFirstChild("Globes"); if old then old:Destroy() end
	local p = m:FindFirstChild("Photos"); if p then p:Destroy() end
	photos(m, haleSrc, kidSrcs)
	local g = Instance.new("Model"); g.Name = "Globes"
	for i = 0, 29 do
		local year = 1996 + i
		local col, row = i % 10 + 1, math.floor(i / 10) + 2
		local srcs = {}
		for k = 1, 3 + (i % 3) do srcs[k] = kidSrcs[((i * 3 + k) % #kidSrcs) + 1] end
		local gl = SS.globe(g, "Old" .. year, srcs, SS.slot(col, row), tostring(year), {animated = (year == 2011)})
		if i % 5 == 4 then task.wait() end
	end
	g.Parent = m
	return "globes built"
end
return SS
