-- "An Empty Chair Gets Filled At Six" set (ReplicatedStorage.EC): dining room 36 x 32 with a back door into a small night yard.
-- Build once in Edit: require(EC).build() -> workspace.Set.EC. Local coords: camera side -z, screen-right = -x. y = studs above the floor.
local TweenService = game:GetService("TweenService")
local V3, C3, CF = Vector3.new, Color3.fromRGB, CFrame.new
local EC = {}
EC.O = V3(-200, 0.5, 400)
local FLOOR = 0.4   -- floor top above O.Y
local function W(x, y, z) return V3(EC.O.X + x, EC.O.Y + FLOOR + y, EC.O.Z + z) end
EC.W = W
function EC.R(x, z) return W(x, 0, z) end
-- chair seats {x, z, face x, face z}; "sam" = Sam's chair (the one the Guest fills), under the cross-stitch
EC.SEAT = {sam = {2.2, 6.4, 2.2, -10}, juno = {-3, 6.4, -3, -10}, mom = {6.8, 3, -10, 3}, dad = {-6.8, 3, 10, 3}, extra = {-3.4, -0.6, -3.4, 10}}
function EC.seat(k) local s = EC.SEAT[k]; return W(s[1], 0, s[2]), W(s[3], 0, s[4]) end

local function part(parent, name, size, cf, color, mat, shape)
	local p = Instance.new("Part")
	p.Name = name; p.Anchored = true; p.CanCollide = false; p.CastShadow = true; p.Size = size
	if shape then p.Shape = shape end
	p.CFrame = typeof(cf) == "Vector3" and CF(cf) or cf; p.Color = color; p.Material = mat or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth; p.Parent = parent
	return p
end
local function box(m, name, w, h, d, x, y, z, color, mat) return part(m, name, V3(w, h, d), W(x, y + h / 2, z), color, mat) end   -- y = bottom
local function model(parent, name) local m = Instance.new("Model"); m.Name = name; m.Parent = parent; return m end
local function text(p, str, color, font, bg)
	local g = Instance.new("SurfaceGui"); g.Face = Enum.NormalId.Front; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud = 70; g.LightInfluence = 0.4; g.Parent = p
	local t = Instance.new("TextLabel"); t.Name = "T"; t.Size = UDim2.fromScale(1, 1); t.BackgroundTransparency = bg and 0 or 1; if bg then t.BackgroundColor3 = bg end
	t.TextScaled = true; t.TextWrapped = true; t.Text = str; t.Font = font or Enum.Font.GothamBlack; t.TextColor3 = color; t.Parent = g
	return t
end
local function glow(p, color, bright, range) local l = Instance.new("PointLight"); l.Color = color; l.Brightness = bright; l.Range = range; l.Shadows = true; l.Parent = p end
local function mark(parent, name, pos, size)
	local m = model(parent, name)
	local p = part(m, "P", size, pos, C3(255, 255, 255)); p.Transparency = 1; p.CanQuery = false; p.CastShadow = false
	m.PrimaryPart = p
end
local WOOD, DARK, CREAM = C3(150, 100, 66), C3(96, 64, 44), C3(244, 232, 206)

local function chair(m, name, k, color)
	local s = EC.SEAT[k]
	local base = CFrame.lookAt(W(s[1], 0, s[2]), W(s[3], 0, s[4]))   -- chair faces the table; back is behind (+z local)
	local g = model(m, name)
	local function p(n, size, off) local q = part(g, n, size, base * CF(off), color, Enum.Material.Wood); q.CanQuery = false; return q end
	local seat = p("Seat", V3(2.2, 0.25, 2.2), V3(0, 1.875, 0))
	p("Back", V3(2.2, 2.6, 0.25), V3(0, 3.3, 1.1))
	for _, sx in ipairs({-0.9, 0.9}) do for _, sz in ipairs({-0.9, 0.9}) do p("Leg", V3(0.25, 1.75, 0.25), V3(sx, 0.875, sz)) end end
	g.PrimaryPart = seat
	g:SetAttribute("Home", g:GetPivot())
	return g
end
local function dish(m, x, z, food)
	local pl = part(m, "Plate", V3(0.12, 1.5, 1.5), CF(W(x, 3.07, z)) * CFrame.Angles(0, 0, math.rad(90)), C3(240, 240, 246), nil, Enum.PartType.Cylinder); pl.CanQuery = false
	local b = part(m, "Soup", V3(0.35, 0.9, 0.9), CF(W(x, 3.3, z)) * CFrame.Angles(0, 0, math.rad(90)), food, nil, Enum.PartType.Cylinder); b.CanQuery = false
end

function EC.build()
	local set = workspace:FindFirstChild("Set") or Instance.new("Folder", workspace); set.Name = "Set"
	local old = set:FindFirstChild("EC"); if old then old:Destroy() end
	local m = model(set, "EC")
	local WALL = C3(112, 140, 122)
	part(m, "Floor", V3(36, 0.4, 32), W(0, -0.2, 0), C3(150, 106, 74), Enum.Material.WoodPlanks).CanCollide = true
	local c = part(m, "Ceiling", V3(36, 0.4, 32), W(0, 34, 0), WALL); c.CanQuery = false; c.CastShadow = false
	local function wall(n, w, h, d, x, y, z) local q = box(m, n, w, h, d, x, y, z, WALL, Enum.Material.Fabric); q.CastShadow = false; return q end
	wall("WallBack", 36, 34, 0.6, 0, 0, 16); wall("WallFront", 36, 34, 0.6, 0, 0, -16); wall("WallRight", 0.6, 34, 32, -18, 0, 0)
	-- side wall x = +18 with the double back door (opening z 0.5..9.5, height 8.4)
	wall("WallDoorA", 0.6, 34, 16.5, 18, 0, -7.75); wall("WallDoorB", 0.6, 34, 6.5, 18, 0, 12.75); wall("Lintel", 0.6, 25.6, 9, 18, 8.4, 5)
	for _, z in ipairs({0.4, 9.6}) do box(m, "Jamb", 0.9, 8.5, 0.3, 18, 0, z, CREAM) end
	box(m, "JambTop", 0.9, 0.35, 9.5, 18, 8.4, 5, CREAM)
	for i, d in ipairs({{"DoorL", 2.75, 4.4}, {"DoorR", 7.25, 5.6}}) do
		local door = box(m, d[1], 0.35, 8.3, 4.45, 18, 0, d[2], C3(176, 74, 60), Enum.Material.Wood)
		local knob = part(m, "Knob" .. i, V3(0.4, 0.4, 0.4), W(17.7, 4, d[3]), C3(230, 190, 90), Enum.Material.Metal, Enum.PartType.Ball)
		local weld = Instance.new("WeldConstraint"); weld.Part0 = door; weld.Part1 = knob; weld.Parent = knob; knob.Anchored = false
		door:SetAttribute("Home", door.CFrame)
	end
	-- fix 8: the inside doorway (to the stairs) on the back wall, line 3
	box(m, "ArchDark", 4.6, 8.4, 0.15, -13.6, 0, 15.65, C3(22, 18, 26))
	for _, x in ipairs({-16.05, -11.15}) do box(m, "ArchJamb", 0.35, 8.5, 0.4, x, 0, 15.55, CREAM) end
	box(m, "ArchTop", 5.25, 0.35, 0.4, -13.6, 8.4, 15.55, CREAM)
	-- table, chairs, places
	box(m, "TableTop", 9.4, 0.3, 4.2, 0, 2.7, 3, WOOD, Enum.Material.Wood)
	for _, sx in ipairs({-4.3, 4.3}) do for _, sz in ipairs({1.3, 4.7}) do box(m, "TableLeg", 0.35, 2.7, 0.35, sx, 0, sz, DARK, Enum.Material.Wood) end end
	chair(m, "Chair_sam", "sam", C3(190, 60, 54)); chair(m, "Chair_juno", "juno", WOOD); chair(m, "Chair_mom", "mom", WOOD); chair(m, "Chair_dad", "dad", WOOD)
	chair(m, "Chair_extra", "extra", C3(120, 76, 52))
	dish(m, -2.9, 4.1, C3(214, 120, 52)); dish(m, 4.0, 3.0, C3(214, 120, 52)); dish(m, -4.0, 3.0, C3(214, 120, 52))
	local sams = model(m, "SamPlace"); dish(sams, 2.2, 4.1, C3(214, 120, 52))
	local cup = part(sams, "Pudding", V3(0.7, 0.75, 0.75), CF(W(0.9, 3.2, 4.0)) * CFrame.Angles(0, 0, math.rad(90)), C3(98, 56, 38), nil, Enum.PartType.Cylinder); cup.CanQuery = false
	local ex = model(m, "ExtraPlace"); dish(ex, -3.2, 1.9, C3(214, 120, 52))
	local peas = model(m, "Peas")
	for i = 1, 11 do
		local a = i * 2.4
		local q = part(peas, "Pea", V3(0.26, 0.26, 0.26), W(-1.9 + math.cos(a) * 0.35 * (i % 3), 3.28, 3.9 + math.sin(a) * 0.3), C3(110, 190, 70), nil, Enum.PartType.Ball); q.CanQuery = false
	end
	part(peas, "PeaPlate", V3(0.1, 1.2, 1.2), CF(W(-1.9, 3.05, 3.9)) * CFrame.Angles(0, 0, math.rad(90)), C3(240, 240, 246), nil, Enum.PartType.Cylinder).CanQuery = false
	mark(m, "FM_ECPeas", W(-1.9, 3.3, 3.9), V3(1.4, 0.5, 1.4))
	mark(m, "FM_ECPlate", W(-3.2, 3.3, 1.9), V3(1.6, 0.5, 1.6))
	-- the rule: a cross-stitch above Sam's chair (readable at phone size)
	local fr = box(m, "StitchFrame", 7.6, 3.9, 0.3, 0.8, 6.3, 15.6, DARK, Enum.Material.Wood)
	local st = part(m, "Stitch", V3(7.0, 3.3, 0.1), W(0.8, 8.25, 15.4), CREAM, Enum.Material.Fabric)
	text(st, "AN EMPTY CHAIR\nGETS FILLED\nAT SIX", C3(160, 36, 40))
	mark(m, "FM_ECStitch", W(0.8, 8.25, 15.2), V3(7.0, 3.3, 0.1))
	-- wall clock (settable)
	box(m, "ClockBody", 4, 2.2, 0.35, -7.6, 7.2, 15.55, C3(40, 42, 56))
	local face = part(m, "ClockFace", V3(3.6, 1.8, 0.1), W(-7.6, 8.3, 15.3), C3(250, 246, 232))
	text(face, "5:59", C3(190, 30, 40), Enum.Font.Code)
	mark(m, "FM_ECClock", W(-7.6, 8.3, 15.2), V3(4, 2.2, 0.1))
	-- kitchen corner (screen-left): counter, cupboards, fridge, window with the night outside
	box(m, "Counter", 7, 3.2, 2.2, 11.2, 0, 14.6, C3(214, 200, 176), Enum.Material.Wood)
	box(m, "CounterTop", 7.2, 0.25, 2.4, 11.2, 3.2, 14.5, DARK, Enum.Material.Marble)
	box(m, "Pot", 1.2, 0.9, 1.2, 9.6, 3.45, 14.4, C3(170, 60, 50), Enum.Material.Metal)
	for _, x in ipairs({8.8, 11, 13.2}) do box(m, "Cupboard", 2.1, 2.4, 1.1, x, 9.4, 15.2, C3(196, 178, 150), Enum.Material.Wood) end
	box(m, "Fridge", 2.8, 7.4, 2.4, 16.2, 0, 14.4, C3(214, 220, 226), Enum.Material.Metal)
	box(m, "Glass", 4.4, 3.4, 0.15, 11, 5, 15.6, C3(24, 34, 74))
	for _, b in ipairs({{4.8, 0.3, 11, 8.4}, {4.8, 0.3, 11, 4.8}, {0.25, 3.6, 8.7, 4.9}, {0.25, 3.6, 13.3, 4.9}, {0.15, 3.4, 11, 5}}) do box(m, "WinFrame", b[1], b[2], 0.3, b[3], b[4], 15.5, CREAM) end
	-- dressing: shelf with jars, plant, rug, family pictures
	box(m, "Shelf", 0.9, 0.25, 7, -17.4, 6, 6, DARK, Enum.Material.Wood)
	for i = 0, 4 do box(m, "Jar", 0.7, 0.8 + (i % 3) * 0.35, 0.7, -17.4, 6.25, 3.4 + i * 1.3, ({C3(190, 90, 60), C3(90, 130, 170), C3(214, 180, 90)})[i % 3 + 1], Enum.Material.Glass) end
	box(m, "Pot2", 1.4, 1.4, 1.4, -15.6, 0, 13.8, C3(168, 92, 60), Enum.Material.Brick)
	for i = 0, 6 do local q = part(m, "Leaf", V3(1.2, 1.2, 1.2), W(-15.6 + math.cos(i * 0.9) * 0.7, 2.0 + (i % 3) * 0.55, 13.8 + math.sin(i * 0.9) * 0.6), C3(70, 126, 62), Enum.Material.Grass, Enum.PartType.Ball); q.CanQuery = false end
	box(m, "Rug", 14, 0.06, 9, 0, 0, 3, C3(150, 62, 58), Enum.Material.Fabric)
	for i, z in ipairs({-4, -1.6}) do box(m, "Picture", 0.2, 2, 1.6, -17.6, 6 + i * 0.7, z, DARK); box(m, "PictureIn", 0.1, 1.6, 1.2, -17.48, 6.2 + i * 0.7, z, C3(200, 180, 150), Enum.Material.Fabric) end
	-- the lamp over the table: the visible light source
	box(m, "Cord", 0.1, 22, 0.1, 0, 12, 3, C3(30, 30, 34))
	local shade = box(m, "Lamp", 2.6, 0.9, 2.6, 0, 11.2, 3, C3(255, 216, 150), Enum.Material.Neon); shade.CanQuery = false; shade.Transparency = 0.1; shade.CastShadow = false
	glow(shade, C3(255, 210, 150), 1.4, 26)
	-- the night yard beyond the door (x 18..44)
	part(m, "YardGround", V3(26, 0.4, 34), W(31.3, -0.2, 4), C3(66, 112, 62), Enum.Material.Grass).CanCollide = true
	for i = 0, 15 do box(m, "FenceBoard", 0.3, 4, 1.7, 44, 0, -12 + i * 2.1, C3(190, 180, 160), Enum.Material.Wood) end
	for i = 0, 11 do box(m, "FenceSide", 1.7, 4, 0.3, 20 + i * 2.1, 0, 21, C3(190, 180, 160), Enum.Material.Wood) end
	box(m, "Trunk", 1.4, 8, 1.4, 39, 0, 16, C3(90, 64, 46), Enum.Material.Wood)
	for i = 0, 8 do local q = part(m, "Crown", V3(4.4, 4.4, 4.4), W(39 + math.cos(i * 0.8) * 2.4, 9 + (i % 3) * 1.3, 16 + math.sin(i * 0.8) * 2.4), C3(44, 90, 58), Enum.Material.Grass, Enum.PartType.Ball); q.CanQuery = false end
	for _, z in ipairs({-8, -2, 12}) do local q = part(m, "Bush", V3(2.8, 2.4, 2.8), W(42.2, 1, z), C3(50, 100, 56), Enum.Material.Grass, Enum.PartType.Ball); q.CanQuery = false end
	local moon = part(m, "Moon", V3(4, 4, 4), W(70, 24, 20), C3(246, 240, 214), Enum.Material.Neon, Enum.PartType.Ball); moon.CastShadow = false; moon.CanQuery = false
	local porch = box(m, "PorchLamp", 0.5, 0.9, 0.7, 18.6, 8.8, 5, C3(255, 214, 140), Enum.Material.Neon); porch.CanQuery = false
	glow(porch, C3(255, 206, 140), 1.1, 20)
	EC.extra(false)
	return m
end

-- ---------------------------------------------------------------- runtime (server)
local function M() return workspace.Set.EC end
function EC.clock(str) M().ClockFace.SurfaceGui.T.Text = str end
local function tween(inst, dur, props) TweenService:Create(inst, TweenInfo.new(dur, Enum.EasingStyle.Quad), props):Play() end
function EC.door(open, dur)   -- two leaves, hinged at the jambs, swinging into the yard
	for _, d in ipairs({{"DoorL", -1}, {"DoorR", 1}}) do
		local leaf = M()[d[1]]; local home = leaf:GetAttribute("Home")
		local hinge = home * CF(0, 0, 2.22 * d[2])
		local goal = open and (hinge * CFrame.Angles(0, math.rad(-105 * d[2]), 0) * CF(0, 0, -2.22 * d[2])) or home
		if (dur or 0) > 0 then tween(leaf, dur, {CFrame = goal}) else leaf.CFrame = goal end
	end
end
function EC.lamp(brightness) M().Lamp.PointLight.Brightness = brightness or 1.4 end
-- move a chair by (dx, dz) local studs from home over dur seconds
function EC.chair(k, dx, dz, dur)
	local g = M()["Chair_" .. k]; local goal = g:GetAttribute("Home") + V3(dx, 0, dz)
	if (dur or 0) <= 0 then g:PivotTo(goal) return end
	local from = g:GetPivot()
	task.spawn(function()
		local t0 = os.clock()
		repeat local u = math.min(1, (os.clock() - t0) / dur); g:PivotTo(from:Lerp(goal, u * (2 - u))); task.wait() until u >= 1
	end)
end
local function vis(root, on) for _, d in ipairs(root:GetDescendants()) do if d:IsA("BasePart") then d.Transparency = on and 0 or 1 end end end
function EC.extra(on) vis(M().ExtraPlace, on); vis(M().Chair_extra, on) end
function EC.samPlace(on) vis(M().SamPlace, on) end
function EC.reset() EC.lamp(); EC.door(false); EC.extra(false); EC.samPlace(true); for k in pairs(EC.SEAT) do EC.chair(k, 0, 0) end end

return EC
