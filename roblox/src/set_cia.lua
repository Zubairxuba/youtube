-- Come In Anytime set pieces (run once in Edit). Kitchen interior at (160, -300), porch bells, Juno's yellow house
-- (House4) + For Sale sign, props Apple / AppleBitten / SoupPot. Returns a report.
local Set = workspace.Set
local Props = game.ServerStorage.Props
local out = {}

local function part(name, size, cf, color, mat, parent)
	local p = Instance.new("Part"); p.Name = name; p.Anchored = true; p.Size = size; p.CFrame = cf
	p.Color = color; p.Material = mat or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent; return p
end
local function weldAll(model, root)
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") and d ~= root then local w = Instance.new("WeldConstraint"); w.Part0 = root; w.Part1 = d; w.Parent = d end
	end
	model.PrimaryPart = root
end
local function signText(p, text, face, fg, font)
	local g = Instance.new("SurfaceGui"); g.Face = face; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud = 80; g.Parent = p
	local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(0.9, 0.86); t.Position = UDim2.fromScale(0.05, 0.07)
	t.BackgroundTransparency = 1; t.TextScaled = true; t.TextWrapped = true; t.Text = text; t.Font = font or Enum.Font.GothamBlack
	t.TextColor3 = fg; t.Parent = g
end

------------------------------------------------------------------ props
for _, n in ipairs({"Apple", "AppleBitten", "SoupPot", "Bell"}) do local o = Props:FindFirstChild(n); if o then o:Destroy() end end
local function apple(name, bitten)
	local m = Instance.new("Model"); m.Name = name
	local body = part("Body", Vector3.new(0.62, 0.58, 0.62), CFrame.new(), Color3.fromRGB(196, 20, 28), Enum.Material.SmoothPlastic, m)
	body.Shape = Enum.PartType.Ball; body.Reflectance = 0.08
	part("Stem", Vector3.new(0.06, 0.22, 0.06), CFrame.new(0, 0.36, 0) * CFrame.Angles(0, 0, 0.25), Color3.fromRGB(80, 50, 25), nil, m)
	local leaf = part("Leaf", Vector3.new(0.2, 0.03, 0.12), CFrame.new(0.1, 0.42, 0) * CFrame.Angles(0, 0, -0.4), Color3.fromRGB(60, 150, 50), nil, m)
	if bitten then   -- a pale bite on the side facing -Z (the camera side when placed with lookAt)
		local b = part("Bite", Vector3.new(0.3, 0.32, 0.1), CFrame.new(0.05, 0.02, -0.29), Color3.fromRGB(246, 236, 200), nil, m)
		b.Shape = Enum.PartType.Cylinder; b.CFrame = CFrame.new(0.05, 0.02, -0.27) * CFrame.Angles(0, math.rad(90), 0); b.Size = Vector3.new(0.08, 0.34, 0.34)
	end
	for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then d.CanCollide = false; d.CastShadow = false end end
	weldAll(m, body); m.Parent = Props
end
apple("Apple", false); apple("AppleBitten", true)

do -- soup pot (on the stove) with steam-coloured soup
	local m = Instance.new("Model"); m.Name = "SoupPot"
	local pot = part("Pot", Vector3.new(1.1, 1.6, 1.6), CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(150, 150, 158), Enum.Material.Metal, m)
	pot.Shape = Enum.PartType.Cylinder
	local soup = part("Soup", Vector3.new(0.05, 1.45, 1.45), CFrame.new(0, 0.5, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(214, 120, 50), nil, m)
	soup.Shape = Enum.PartType.Cylinder
	part("Spoon", Vector3.new(0.12, 1.6, 0.12), CFrame.new(0.3, 1.0, 0) * CFrame.Angles(0, 0, -0.35), Color3.fromRGB(120, 80, 45), Enum.Material.Wood, m)
	weldAll(m, pot); m.Parent = Props
end

------------------------------------------------------------------ porch bells (Set.Bells.<name>; K.ring swings them)
local Bells = Set:FindFirstChild("Bells"); if Bells then Bells:Destroy() end
Bells = Instance.new("Folder"); Bells.Name = "Bells"; Bells.Parent = Set
local function bell(name, pos, faceDir)
	-- bracket on the wall + a brass bell hanging under it; the bell Part's top is the hinge
	local br = part(name .. "Bracket", Vector3.new(0.2, 0.2, 1.2), CFrame.lookAt(pos + Vector3.new(0, 0.9, 0), pos + Vector3.new(0, 0.9, 0) + faceDir), Color3.fromRGB(40, 40, 40), Enum.Material.Metal, Set)
	br.CFrame = br.CFrame * CFrame.new(0, 0, -0.3)
	local b = part(name, Vector3.new(1.0, 1.3, 1.0), CFrame.lookAt(pos, pos + faceDir) * CFrame.new(0, 0, -0.6), Color3.fromRGB(205, 160, 60), Enum.Material.Metal, Bells)
	local mesh = Instance.new("SpecialMesh"); mesh.MeshType = Enum.MeshType.FileMesh; mesh.MeshId = "rbxassetid://1078075"; mesh.Parent = b
	mesh.MeshType = Enum.MeshType.Sphere; mesh.Scale = Vector3.new(1, 1.2, 1)
	b.Reflectance = 0.25; b.CanCollide = false
	local rim = part(name .. "Rim", Vector3.new(1.2, 0.15, 1.2), b.CFrame * CFrame.new(0, -0.6, 0), Color3.fromRGB(190, 145, 50), Enum.Material.Metal, b)
	rim.Shape = Enum.PartType.Cylinder; rim.CFrame = b.CFrame * CFrame.new(0, -0.55, 0) * CFrame.Angles(0, 0, math.rad(90)); rim.Size = Vector3.new(0.15, 1.2, 1.2)
	local w = Instance.new("WeldConstraint"); w.Part0 = b; w.Part1 = rim; w.Parent = rim; rim.Anchored = false; rim.CanCollide = false
	local cord = part(name .. "Cord", Vector3.new(0.06, 1.4, 0.06), b.CFrame * CFrame.new(0, -1.25, 0), Color3.fromRGB(235, 225, 200), Enum.Material.Fabric, b)
	local w2 = Instance.new("WeldConstraint"); w2.Part0 = b; w2.Part1 = cord; w2.Parent = cord; cord.Anchored = false; cord.CanCollide = false
	return b
end
-- Sam's porch: front door (-29.4, 8.6) faces -X; the bell hangs on the wall left of the door (camera side -X)
bell("SamBell", Vector3.new(-29.8, 7.4, 5.6), Vector3.new(-1, 0, 0))
-- Okafors' house (House3, north on Sam's side): bell on the wall by the front, facing the street
bell("OkaforBell", Vector3.new(-40.6, 7.4, 92), Vector3.new(-1, 0, 0))
-- a neighbour's bell across the street (House2) for the "whole street rings" montage
bell("NeighborBell", Vector3.new(-94.4, 7.4, -58), Vector3.new(1, 0, 0))
table.insert(out, "bells: SamBell, OkaforBell, NeighborBell")

------------------------------------------------------------------ Juno's yellow house = House4, faded For Sale sign
local h4 = Set.House4
for _, d in ipairs(h4:GetDescendants()) do
	if d:IsA("BasePart") and d.BrickColor == BrickColor.new("Pine Cone") then d.Color = Color3.fromRGB(226, 196, 92); d.Material = Enum.Material.SmoothPlastic end
end
-- no light ever on there
for _, d in ipairs(h4:GetDescendants()) do if d:IsA("Light") then d.Enabled = false end end
local old = Set:FindFirstChild("ForSale"); if old then old:Destroy() end
local fs = Instance.new("Model"); fs.Name = "ForSale"
local sp = Vector3.new(-94, 0.5, 46)
part("Post", Vector3.new(0.3, 4.6, 0.3), CFrame.new(sp + Vector3.new(0, 2.3, 0)), Color3.fromRGB(235, 232, 225), Enum.Material.Wood, fs)
part("Arm", Vector3.new(0.25, 0.25, 3.2), CFrame.new(sp + Vector3.new(0, 4.4, 1.4)), Color3.fromRGB(235, 232, 225), Enum.Material.Wood, fs)
local board = part("Board", Vector3.new(0.15, 2.0, 3.0), CFrame.new(sp + Vector3.new(0, 3.1, 1.5)), Color3.fromRGB(226, 220, 205), Enum.Material.SmoothPlastic, fs)
signText(board, "FOR SALE", Enum.NormalId.Left, Color3.fromRGB(175, 95, 85))   -- Left face = -X ... flip below to face the street (+X)
board:FindFirstChildOfClass("SurfaceGui").Face = Enum.NormalId.Right            -- +X faces the road
fs.Parent = Set
table.insert(out, "ForSale board centre " .. tostring(board.Position) .. " text faces +X")

------------------------------------------------------------------ the kitchen (interior, lit) at (160, -300)
local old2 = Set:FindFirstChild("Kitchen"); if old2 then old2:Destroy() end
local Kt = Instance.new("Model"); Kt.Name = "Kitchen"
local O = Vector3.new(160, 0, -300)
local W, D, H, FY = 24, 22, 11, 0.7   -- x width, z depth, wall height, floor top
local cream, wains, wood = Color3.fromRGB(238, 226, 200), Color3.fromRGB(120, 160, 150), Color3.fromRGB(150, 105, 70)
local function at(x, y, z) return CFrame.new(O + Vector3.new(x, y, z)) end
part("Floor", Vector3.new(W, 0.4, D), at(0, FY - 0.2, 0), Color3.fromRGB(176, 132, 92), Enum.Material.WoodPlanks, Kt)
part("Ceiling", Vector3.new(W, 0.4, D), at(0, H + 0.2, 0), Color3.fromRGB(245, 240, 230), nil, Kt)
-- walls: west (x-12) has the FRONT DOOR at z 0; north (z-11) has the WINDOW onto the park; east = counters; south plain
local function wall(name, size, cf) local p = part(name, size, cf, cream, nil, Kt); return p end
wall("WallS", Vector3.new(W, H, 0.5), at(0, H / 2, D / 2))
wall("WallE", Vector3.new(0.5, H, D), at(W / 2, H / 2, 0))
-- west wall with a 4x7.5 door hole at z = 0
wall("WallW1", Vector3.new(0.5, H, (D - 4) / 2), at(-W / 2, H / 2, -(D / 4 + 1)))
wall("WallW2", Vector3.new(0.5, H, (D - 4) / 2), at(-W / 2, H / 2, D / 4 + 1))
wall("WallW3", Vector3.new(0.5, H - 7.5, 4), at(-W / 2, 7.5 + (H - 7.5) / 2 + FY / 2, 0))
-- north wall with a 6x4 window hole centred x 0, y 3.6..7.6
wall("WallN1", Vector3.new((W - 6) / 2, H, 0.5), at(-(W / 4 + 1.5), H / 2, -D / 2))
wall("WallN2", Vector3.new((W - 6) / 2, H, 0.5), at(W / 4 + 1.5, H / 2, -D / 2))
wall("WallN3", Vector3.new(6, 3.6, 0.5), at(0, 1.8, -D / 2))
wall("WallN4", Vector3.new(6, H - 7.6, 0.5), at(0, 7.6 + (H - 7.6) / 2, -D / 2))
-- wainscot band
for _, s in ipairs({{Vector3.new(W, 3, 0.1), at(0, 2.2, D / 2 - 0.3)}, {Vector3.new(0.1, 3, D), at(W / 2 - 0.3, 2.2, 0)}}) do part("Wainscot", s[1], s[2], wains, nil, Kt) end
-- the window: glass + a glowing "outside" pane 2 studs behind it (colour set per line: day blue / dusk orange / night navy)
local glass = part("WindowGlass", Vector3.new(6, 4, 0.1), at(0, 5.6, -D / 2), Color3.fromRGB(200, 225, 240), Enum.Material.Glass, Kt); glass.Transparency = 0.75
local pane = part("WindowPane", Vector3.new(9, 6, 0.2), at(0, 5.6, -D / 2 - 2), Color3.fromRGB(25, 35, 80), Enum.Material.Neon, Kt)
for i = -1, 1, 2 do part("Mullion", Vector3.new(0.2, 4, 0.25), at(i * 0.0, 5.6, -D / 2), Color3.fromRGB(245, 245, 240), nil, Kt) end
part("Sill", Vector3.new(6.6, 0.25, 0.8), at(0, 3.5, -D / 2 + 0.4), Color3.fromRGB(245, 245, 240), nil, Kt)
-- a far tree-line silhouette on the pane (the park at night)
for i = 1, 5 do part("PineSil", Vector3.new(1.2, 3 + (i % 3), 0.1), at(-4 + i * 1.6, 4 + (i % 3) * 0.5, -D / 2 - 1.85), Color3.fromRGB(10, 14, 30), nil, Kt) end
-- front door (closed), deadbolt "Lock" (turn = rotate the Thumb), knob
local door = part("FrontDoor", Vector3.new(0.3, 7.5, 4), at(-W / 2 + 0.1, FY + 3.75, 0), Color3.fromRGB(110, 60, 40), Enum.Material.Wood, Kt)
part("Knob", Vector3.new(0.3, 0.3, 0.3), at(-W / 2 + 0.4, FY + 3.4, 1.4), Color3.fromRGB(210, 170, 60), Enum.Material.Metal, Kt).Shape = Enum.PartType.Ball
part("Lock", Vector3.new(0.15, 0.6, 0.6), at(-W / 2 + 0.35, FY + 4.6, 1.4), Color3.fromRGB(200, 160, 60), Enum.Material.Metal, Kt)
part("Thumb", Vector3.new(0.25, 0.5, 0.12), at(-W / 2 + 0.5, FY + 4.6, 1.4), Color3.fromRGB(220, 180, 70), Enum.Material.Metal, Kt)
-- table + 2 chairs (Juno sits at the EAST side facing -X = the door; Sam's chair on the west side is empty)
local tb = at(2, 0, 0)
part("TableTop", Vector3.new(4.5, 0.25, 6), tb * CFrame.new(0, FY + 3.3, 0), wood, Enum.Material.Wood, Kt)
for _, o in ipairs({{-1.9, -2.6}, {1.9, -2.6}, {-1.9, 2.6}, {1.9, 2.6}}) do part("TableLeg", Vector3.new(0.3, 3.2, 0.3), tb * CFrame.new(o[1], FY + 1.6, o[2]), wood, Enum.Material.Wood, Kt) end
part("Cloth", Vector3.new(4.6, 0.05, 2.2), tb * CFrame.new(0, FY + 3.45, 0), Color3.fromRGB(200, 70, 70), Enum.Material.Fabric, Kt)
local function chair(name, cf)
	local c = Instance.new("Model"); c.Name = name
	part("Seat", Vector3.new(2, 0.25, 2), cf * CFrame.new(0, FY + 2.0, 0), wood, Enum.Material.Wood, c)
	part("Back", Vector3.new(2, 2.6, 0.25), cf * CFrame.new(0, FY + 3.3, 0.9), wood, Enum.Material.Wood, c)
	for _, o in ipairs({{-0.85, -0.85}, {0.85, -0.85}, {-0.85, 0.85}, {0.85, 0.85}}) do part("Leg", Vector3.new(0.2, 2, 0.2), cf * CFrame.new(o[1], FY + 1, o[2]), wood, Enum.Material.Wood, c) end
	c.Parent = Kt
end
-- chair cf: its back is at local +Z, the sitter faces local -Z
chair("ChairE", CFrame.lookAt(O + Vector3.new(5.6, 0, 0), O + Vector3.new(0, 0, 0)))   -- Juno: faces -X (the door)
chair("ChairW", CFrame.lookAt(O + Vector3.new(-1.6, 0, 0), O + Vector3.new(10, 0, 0)))  -- Sam's (faces +X)
-- counters + stove + fridge along the east wall (x 10..12) and south-east
part("Counter", Vector3.new(2.4, 3.4, 12), at(W / 2 - 1.45, FY + 1.7, 3), Color3.fromRGB(240, 240, 235), nil, Kt)
part("CounterTop", Vector3.new(2.6, 0.2, 12.2), at(W / 2 - 1.45, FY + 3.5, 3), Color3.fromRGB(70, 75, 80), Enum.Material.Granite, Kt)
part("Stove", Vector3.new(2.4, 3.4, 3), at(W / 2 - 1.45, FY + 1.7, -5), Color3.fromRGB(235, 235, 235), Enum.Material.Metal, Kt)
part("Hob", Vector3.new(2.5, 0.15, 3), at(W / 2 - 1.45, FY + 3.45, -5), Color3.fromRGB(30, 30, 30), nil, Kt)
part("Fridge", Vector3.new(2.6, 7, 3), at(W / 2 - 1.5, FY + 3.5, -9), Color3.fromRGB(235, 238, 240), Enum.Material.Metal, Kt)
part("Cabinets", Vector3.new(1.6, 2.6, 12), at(W / 2 - 1.0, 8.2, 3), Color3.fromRGB(120, 160, 150), nil, Kt)
-- wall clock + a framed drawing (Sam + Mom) on the south wall
local clk = part("Clock", Vector3.new(1.6, 1.6, 0.2), at(-4, 8, D / 2 - 0.35), Color3.fromRGB(250, 250, 245), nil, Kt); clk.Shape = Enum.PartType.Cylinder
clk.CFrame = at(-4, 8, D / 2 - 0.35) * CFrame.Angles(0, math.rad(90), 0); clk.Size = Vector3.new(0.2, 1.6, 1.6)
part("Frame", Vector3.new(2.4, 1.8, 0.15), at(4, 7.2, D / 2 - 0.35), Color3.fromRGB(240, 200, 90), Enum.Material.Wood, Kt)
-- lights: warm ceiling lamp + a soft fill
local lamp = part("CeilingLamp", Vector3.new(2, 0.4, 2), at(1, H - 0.3, 0), Color3.fromRGB(255, 236, 200), Enum.Material.Neon, Kt)
local L = Instance.new("PointLight"); L.Range = 26; L.Brightness = 1.6; L.Color = Color3.fromRGB(255, 225, 180); L.Shadows = true; L.Parent = lamp
local fill = part("FillLight", Vector3.new(0.2, 0.2, 0.2), at(-6, 6, 4), Color3.new(1, 1, 1), nil, Kt); fill.Transparency = 1; fill.CanCollide = false
local L2 = Instance.new("PointLight"); L2.Range = 20; L2.Brightness = 0.7; L2.Color = Color3.fromRGB(255, 240, 220); L2.Parent = fill
-- a little entry "hall" outside the door so the open door shows a dark porch (night) instead of void
part("Porch", Vector3.new(6, 0.4, 8), at(-W / 2 - 3.2, FY - 0.2, 0), Color3.fromRGB(150, 140, 130), Enum.Material.Concrete, Kt)
part("PorchNight", Vector3.new(0.2, 12, 14), at(-W / 2 - 6.5, 6, 0), Color3.fromRGB(14, 20, 44), Enum.Material.Neon, Kt)
Kt.Parent = Set
for _, d in ipairs(Kt:GetDescendants()) do if d:IsA("BasePart") and (d.Name == "WindowPane" or d.Name == "PineSil" or d.Name == "PorchNight") then d.CanQuery = false end end
table.insert(out, "kitchen built at (160,-300): floor top y 0.7; door (148.1, 0) facing +X inside; table centre (162, 3.9, -300); ChairE seat (165.6, 2.7, -300) faces -X; ChairW (158.4) faces +X; stove (170.5, -305); window centre (160, 5.6, -311)")
return table.concat(out, "\n")
