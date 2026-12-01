-- "The Menu" set (ReplicatedStorage.MN). Built once in Edit: require(MN).build() -> workspace.Set.Street (+ props in ServerStorage.Props).
-- Plain pavement 130 x 90, pastel houses along the back (z = +34, facing -z, Sam's porch at x = +22) and behind the truck (z = -34, facing +z).
-- TRUCK 1 (pink/white, giant cone on the roof) centre x = -2, z = -9. Its serving window and the MENU BOARD face +z (the kids stand at z 0..18).
-- TRUCK 2 (blue/yellow) is the epilogue truck. Y = pavement top 0.9. Local -> world: MN.R(x, z).
local V3, C3 = Vector3.new, Color3.fromRGB
local MN = {}
MN.O = V3(0, 0.5, -250)
local FLOOR = 0.9
local TX, TZ = -2, -9      -- truck centre (local)

local function part(parent, name, size, cf, color, mat, shape)
	local p = Instance.new("Part")
	p.Name = name; p.Anchored = true; p.CanCollide = false; p.CastShadow = false; p.Size = size; p.CFrame = cf
	p.Color = color; p.Material = mat or Enum.Material.SmoothPlastic; p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = parent
	return p
end
local function at(x, y, z) return MN.O + V3(x, y - MN.O.Y, z) end
function MN.R(x, z) return MN.O + V3(x, 0, z) end
function MN.S() return workspace.Set.Street end
local function label(p, face, text, color, font, ppu)
	local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = ppu or 60; sg.Parent = p
	local tl = Instance.new("TextLabel"); tl.Size = UDim2.fromScale(1, 1); tl.BackgroundTransparency = 1; tl.TextScaled = true
	tl.Font = font or Enum.Font.GothamBlack; tl.TextColor3 = color or C3(30, 30, 40); tl.Text = text; tl.Parent = sg
	return tl
end

-- Trees and shrubs are textured meshes made with Roblox generate_mesh (2026-11-25, "trees look cheap"), kept in ServerStorage.Scenery.
local LAWN = C3(104, 142, 76)
local function green(parent, kind, x, z, s, base)
	local f = game:GetService("ServerStorage"):FindFirstChild("Scenery")
	local src = assert(f and f:FindFirstChild(kind), "ServerStorage.Scenery." .. kind .. " is missing (see WORKFLOW 3r)")
	local p = src:Clone(); p.Name = kind; p.Anchored = true; p.CanCollide = false; p.CastShadow = false
	p.Size = src.Size * (s or 1)
	p.CFrame = CFrame.new(at(x, FLOOR + (base or 0) + p.Size.Y / 2 - 0.15, z)) * CFrame.Angles(0, math.rad((x * 37 + z * 53) % 360), 0)
	p.Parent = parent
	return p
end
local function wedge(parent, name, size, cf, color, mat)
	local p = Instance.new("WedgePart"); p.Name = name; p.Anchored = true; p.CanCollide = false; p.CastShadow = false
	p.Size = size; p.CFrame = cf; p.Color = color; p.Material = mat; p.Parent = parent
	return p
end

-- ---------------------------------------------------------------- houses
-- A proper little house: siding + corner trim + base band, gabled roof (two slanted slabs + ridge cap), chimney, 4-pane windows with shutters, sills and
-- flower boxes, a framed door with a lit window and a porch light, a stoop, a walkway and round bushes. dir = +1: facade faces -z (body extends +z).
local WHITE = C3(250, 246, 238)
local function house(m, name, x, zf, dir, w, h, d, o)
	o = o or {}
	local col, roof, door, shutter = o.col or C3(244, 208, 120), o.roof or C3(176, 92, 70), o.door or C3(40, 140, 150), o.shutter or C3(60, 110, 120)
	local cz = zf + dir * d / 2
	local function box(n, sw, sh, sd, bx, by, bz, c, mat)
		return part(m, name .. n, V3(sw, sh, sd), CFrame.new(at(x + bx, FLOOR + by, zf + dir * bz)), c, mat)
	end
	local wall = o.mat or Enum.Material.Plaster   -- WoodPlanks read as dirty stone on camera
	local body = part(m, name, V3(w, h, d), CFrame.new(at(x, FLOOR + h / 2, cz)), col, wall); body.CanCollide = true
	if not o.mat and not o.far then   -- clapboard siding: a shadow line under every board, front and both sides
		local dark, lite = col:Lerp(C3(0, 0, 0), 0.2), col:Lerp(C3(255, 255, 255), 0.16)
		for k = 0, math.floor((h - 2.3) / 0.95) do
			local y = 1.45 + k * 0.95
			box("Siding", w - 0.8, 0.09, 0.14, 0, y, -0.02, dark); box("Siding", w - 0.8, 0.09, 0.14, 0, y - 0.1, -0.03, lite)
			for _, sx in ipairs({-w / 2 - 0.02, w / 2 + 0.02}) do box("Siding", 0.14, 0.09, d - 0.6, sx, y, d / 2, dark) end
		end
	end
	box("Base", w + 0.4, 1.2, d + 0.4, 0, 0.6, d / 2, o.base or C3(176, 170, 160), Enum.Material.Concrete)
	for _, sx in ipairs({-w / 2, w / 2}) do box("Corner", 0.7, h, 0.7, sx, h / 2, 0.1, WHITE) end
	box("EaveTrim", w + 0.6, 0.6, 0.5, 0, h - 0.1, 0.15, WHITE)
	-- gabled roof (ridge along x): two slanted slabs, rise = (d / 2) * tan(28 deg)
	local th = math.rad(28)
	local rise = (d / 2) * math.tan(th)
	local slabL = (d / 2) / math.cos(th) + 1.6
	for _, side in ipairs({0, 1}) do
		local zc = zf + dir * (d * (side == 0 and 0.25 or 0.75))
		local ang = (side == 0 and -1 or 1) * th * dir
		part(m, name .. "RoofSlab", V3(w + 2.4, 0.6, slabL), CFrame.new(at(x, FLOOR + h + rise / 2 + 0.2, zc)) * CFrame.Angles(ang, 0, 0), roof, Enum.Material.RoofShingles)
	end
	box("Ridge", w + 2.6, 0.6, 0.9, 0, h + rise + 0.45, d / 2, o.ridge or C3(120, 70, 58))
	for _, sx in ipairs({-w / 2 + 0.25, w / 2 - 0.25}) do   -- gable triangles: two wedges per side
		for _, half in ipairs({{d / 4, dir}, {d * 3 / 4, -dir}}) do
			wedge(m, name .. "Gable", V3(0.5, rise, d / 2), CFrame.new(at(x + sx, FLOOR + h + rise / 2, zf + dir * half[1])) * CFrame.Angles(0, half[2] > 0 and 0 or math.pi, 0), col, wall)
		end
	end
	box("Gutter", w + 2.8, 0.35, 0.45, 0, h + 0.15, -1.0, WHITE)
	box("Downpipe", 0.35, h, 0.35, w / 2 - 0.9, h / 2, -0.25, C3(214, 210, 202))
	box("Chimney", 2.2, rise + 3.2, 2.2, w * 0.3, h + (rise + 3.2) / 2 - 0.4, d * 0.7, C3(176, 98, 78), Enum.Material.Brick)
	box("ChimneyCap", 2.8, 0.5, 2.8, w * 0.3, h + rise + 2.9, d * 0.7, C3(110, 96, 90))
	-- windows: frame, 4 panes, shutters, sill, flower box
	for _, dx in ipairs({-w * 0.29, w * 0.29}) do
		local wy = h * 0.6
		box("WinFrame", 4.6, 4.8, 0.35, dx, wy, -0.08, WHITE)
		box("Win", 3.8, 4.0, 0.2, dx, wy, -0.2, C3(84, 112, 134), Enum.Material.Glass).Reflectance = 0.12
		for _, sx in ipairs({-1.45, 1.45}) do box("Curtain", 0.75, 3.7, 0.1, dx + sx, wy, -0.31, C3(236, 224, 200), Enum.Material.Fabric) end
		box("Lintel", 5.2, 0.45, 0.7, dx, wy + 2.7, -0.3, WHITE)
		box("MullV", 0.25, 4.0, 0.3, dx, wy, -0.3, WHITE); box("MullH", 3.8, 0.25, 0.3, dx, wy, -0.3, WHITE)
		for _, sx in ipairs({-3.0, 3.0}) do box("Shutter", 1.5, 4.8, 0.25, dx + sx, wy, -0.1, shutter)
			for k = -4, o.far and -5 or 4 do box("Slat", 1.15, 0.12, 0.1, dx + sx, wy + k * 0.5, -0.27, shutter:Lerp(C3(0, 0, 0), 0.25)) end end
		box("Sill", 5.0, 0.4, 0.9, dx, wy - 2.6, -0.4, WHITE)
		box("FlowerBox", 4.2, 0.9, 0.8, dx, wy - 3.2, -0.5, C3(120, 84, 60), Enum.Material.Wood)
		for k = 0, o.far and -1 or 3 do green(m, "Bush", x + dx - 1.5 + k * 1.0, zf - dir * 0.6, 0.36, wy - 2.95) end
		for k = 0, o.far and -1 or 7 do
			local fc = ({C3(206, 74, 96), C3(236, 190, 70), C3(240, 236, 228), C3(218, 120, 70)})[k % 4 + 1]
			part(m, name .. "Bloom", V3(0.34, 0.34, 0.34), CFrame.new(at(x + dx - 1.75 + k * 0.5, FLOOR + wy - 2.3 + (k % 3) * 0.16, zf - dir * 1.05)), fc, nil, Enum.PartType.Ball)
		end
	end
	-- door: frame, leaf, little window, knob, porch light; stoop + path
	box("DoorFrame", 4.4, 7.0, 0.35, 0, 3.5, -0.08, WHITE)
	box("Door", 3.4, 6.4, 0.3, 0, 3.2, -0.22, door)
	box("DoorWin", 1.8, 2.0, 0.2, 0, 4.9, -0.4, C3(214, 200, 160), Enum.Material.Glass)
	for _, py in ipairs({1.2, 2.7}) do box("DoorPanel", 2.4, 1.0, 0.12, 0, py, -0.4, door:Lerp(C3(0, 0, 0), 0.22)) end
	box("Knob", 0.4, 0.4, 0.4, 1.1, 3.0, -0.5, C3(235, 200, 90), Enum.Material.Metal).Shape = Enum.PartType.Ball
	box("PorchLight", 0.6, 0.9, 0.6, 3.2, 5.6, -0.4, C3(222, 206, 160), Enum.Material.Glass)
	box("Plate", 1.3, 0.8, 0.12, -3.0, 5.2, -0.3, C3(40, 40, 50))
	part(m, name .. "Stoop", V3(6.4, 0.5, 3.0), CFrame.new(at(x, FLOOR + 0.25, zf - dir * 1.5)), C3(200, 194, 184), Enum.Material.Concrete).CanCollide = true
	part(m, name .. "Path", V3(3.0, 0.12, 6.0), CFrame.new(at(x, FLOOR + 0.05, zf - dir * 6.0)), C3(222, 216, 204), Enum.Material.Concrete)
	for _, sx in ipairs(o.far and {} or {-4.2, 4.2}) do   -- bushes beside the stoop
		green(m, "Bush", x + sx, zf - dir * 1.4, 0.95)
		green(m, "Bush", x + sx * 1.35, zf - dir * 1.0, 0.65)
	end
end

local function tree(m, name, x, z, s, kind)
	green(m, kind or "Oak", x, z, (s or 1) * 0.94).Name = name
end
local function lamp(m, name, x, z)
	part(m, name .. "Pole", V3(0.5, 11, 0.5), CFrame.new(at(x, FLOOR + 5.5, z)), C3(46, 46, 56), Enum.Material.Metal)
	part(m, name .. "Arm", V3(2.2, 0.4, 0.4), CFrame.new(at(x + 1.0, FLOOR + 10.9, z)), C3(46, 46, 56), Enum.Material.Metal)
	part(m, name .. "Bulb", V3(1.3, 1.3, 1.3), CFrame.new(at(x + 2.0, FLOOR + 10.2, z)), C3(255, 236, 170), Enum.Material.Neon, Enum.PartType.Ball)
end
local function fence(m, name, x0, x1, z)
	local n = math.floor((x1 - x0) / 1.4)
	part(m, name .. "RailA", V3(x1 - x0, 0.3, 0.25), CFrame.new(at((x0 + x1) / 2, FLOOR + 1.3, z)), WHITE)
	part(m, name .. "RailB", V3(x1 - x0, 0.3, 0.25), CFrame.new(at((x0 + x1) / 2, FLOOR + 0.6, z)), WHITE)
	for k = 0, n do part(m, name .. "Picket", V3(0.5, 2.2, 0.2), CFrame.new(at(x0 + k * 1.4, FLOOR + 1.1, z)), WHITE) end
end

MN.house, MN.green, MN.fence, MN.lamp = house, green, fence, lamp   -- reused by later sets (SL sets MN.O to its own lot while building)
-- ---------------------------------------------------------------- trucks
local function cone(parent, cx, cy, cz, scale, scoopCol, name)
	local g = Instance.new("Model"); g.Name = name or "Cone"
	local waffle = C3(220, 170, 96)
	for i = 0, 5 do   -- stacked discs, narrow at the bottom
		local r = (0.7 + i * 0.6) * scale
		part(g, "Disc" .. i, V3(0.95 * scale, r * 2, r * 2), CFrame.new(cx, cy + (i + 0.5) * 0.9 * scale, cz) * CFrame.Angles(0, 0, math.rad(90)), i % 2 == 0 and waffle or C3(200, 148, 80), nil, Enum.PartType.Cylinder)
	end
	part(g, "Scoop", V3(4.1, 4.1, 4.1) * scale, CFrame.new(cx, cy + 5.4 * scale + 1.6 * scale, cz), scoopCol, nil, Enum.PartType.Ball)
	part(g, "Cherry", V3(1, 1, 1) * scale, CFrame.new(cx, cy + 5.4 * scale + 3.9 * scale, cz), C3(210, 30, 50), nil, Enum.PartType.Ball)
	g.Parent = parent
	return g
end

local function truck(m, name, x0, z0, lower, upper, scoop, withBoard)
	local T = Instance.new("Model"); T.Name = name
	local function B(n, w, h, d, x, y, z, col, mat, solid)   -- local box: x,z from the truck centre, y absolute
		local p = part(T, n, V3(w, h, d), CFrame.new(at(x0 + x, y + h / 2, z0 + z)), col, mat); p.CanCollide = solid or false
		return p
	end
	B("Chassis", 21, 0.9, 8, 0, 1.3, 0, C3(60, 60, 68))
	local floor = B("Floor", 19.4, 0.3, 7.4, 0, 2.2, 0, C3(236, 226, 210), nil, true)
	T.PrimaryPart = floor
	-- walls: window opening on the +z side (x -2..4, y 5.6..9)
	B("WallBack", 20, 5.4, 0.4, 0, 5.6, -3.8, upper)
	B("WallRear", 0.4, 8.8, 7.6, -9.8, 2.2, 0, upper)
	B("WallFront", 0.4, 4.0, 7.6, 9.8, 2.2, 0, lower)
	B("WindshieldGlass", 0.2, 3.6, 6.4, 9.9, 6.2, 0, C3(170, 210, 235)).Transparency = 0.35
	B("FrontLow", 20, 3.4, 0.4, 0, 2.2, 3.8, lower)           -- below the window
	B("FrontLeft", 8.0, 5.4, 0.4, -6, 5.6, 3.8, upper)        -- x -10..-2
	B("FrontRight", 6.0, 5.4, 0.4, 7, 5.6, 3.8, upper)
	B("Header", 6.2, 0.8, 0.4, 1, 10.2, 3.8, upper)        -- x 4..10
	B("WallBackLow", 20, 3.4, 0.4, 0, 2.2, -3.8, lower)
	B("Roof", 20.6, 0.6, 8.6, 0, 11.0, 0, C3(250, 246, 238))
	B("RoofPink", 20.6, 0.35, 8.6, 0, 11.6, 0, lower)
	-- window trim, counter, striped awning
	local tr = C3(250, 246, 238)
	B("TrimTop", 6.4, 0.3, 0.6, 1, 9.9, 4.0, tr); B("TrimL", 0.35, 4.6, 0.6, -2.1, 5.6, 4.0, tr); B("TrimR", 0.35, 4.6, 0.6, 4.1, 5.6, 4.0, tr)
	B("Counter", 6.6, 0.3, 1.4, 1, 5.5, 4.6, tr)
	for i = 0, 5 do   -- striped valance hung on the header (no slab out over the window: it blocked the camera)
		part(T, "Awn" .. i, V3(1.1, 0.55, 0.2), CFrame.new(at(x0 - 1.5 + i * 1.1, 10.55, z0 + 4.15)), i % 2 == 0 and lower or tr)
	end
	-- interior (visible through the window): back panel + a freezer box
	B("InBack", 8, 3, 0.2, 1, 5.6, -3.4, C3(236, 222, 206)); B("Freezer", 4, 3, 2, -0.5, 2.4, -1.6, C3(200, 220, 235))
	-- wheels
	for _, wx in ipairs({-6.5, 6.5}) do for _, wz in ipairs({-4.3, 4.3}) do
		part(T, "Wheel", V3(0.9, 3.2, 3.2), CFrame.new(at(x0 + wx, 1.7, z0 + wz)) * CFrame.Angles(math.pi / 2, 0, 0), C3(34, 34, 40), nil, Enum.PartType.Cylinder)
		part(T, "Hub", V3(0.95, 1.4, 1.4), CFrame.new(at(x0 + wx, 1.7, z0 + wz + (wz > 0 and 0.05 or -0.05))) * CFrame.Angles(math.pi / 2, 0, 0), C3(200, 200, 208), Enum.Material.Metal, Enum.PartType.Cylinder)
	end end
	-- the giant cone on the roof
	local c = cone(T, at(x0 - 3.5, 0, z0).X, 11.9, z0 + MN.O.Z, 1.0, scoop, "RoofCone")
	-- menu board on the +z face, left of the window
	if withBoard then
		local bd = Instance.new("Model"); bd.Name = "MenuBoard"
		local bz = z0 + 4.55
		local bx = x0 - 6
		local back = part(bd, "Back", V3(7.2, 6.9, 0.25), CFrame.new(at(bx, 5.95, bz)), C3(250, 250, 244)); back.CanQuery = true
		part(bd, "Frame", V3(7.6, 7.3, 0.2), CFrame.new(at(bx, 5.95, bz - 0.12)), C3(236, 110, 150))
		bd.PrimaryPart = back
		local function row(n, y, text, price, col, bg)
			local r = part(bd, n, V3(6.5, 0.6, 0.1), CFrame.new(at(bx, y, bz + 0.18)), bg or C3(250, 250, 244))
			local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Back; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 60; sg.Parent = r
			local tl = Instance.new("TextLabel"); tl.Size = UDim2.fromScale(price and 0.34 or 1, 1); tl.Position = UDim2.fromScale(0.03, 0); tl.BackgroundTransparency = 1; tl.TextScaled = true
			tl.Font = Enum.Font.GothamBlack; tl.TextXAlignment = Enum.TextXAlignment.Left; tl.TextColor3 = col or C3(40, 40, 54); tl.Text = text; tl.Parent = sg
			if price then
				local pl = tl:Clone(); pl.Position = UDim2.fromScale(0.39, 0); pl.Size = UDim2.fromScale(0.2, 1); pl.TextXAlignment = Enum.TextXAlignment.Left; pl.Text = price; pl.Parent = sg
			end
			return r
		end
		local hd = row("Header", 8.85, "MENU", nil, C3(236, 90, 140)); hd.Size = V3(6.5, 0.9, 0.1)
		row("Choc", 7.95, "CHOCOLATE", nil, C3(110, 70, 48)); row("Straw", 7.3, "STRAWBERRY", nil, C3(226, 70, 110)); row("Mint", 6.65, "MINT", nil, C3(40, 160, 130))
		local names = {{"MIA", "$2", 5.75}, {"THEO", "$3", 5.1}, {"DEV", "$1", 4.45}, {"JUNO", "$4", 3.8}, {"WHIP", "FREE", 3.15}}
		for _, nm in ipairs(names) do
			local label_ = nm[1] == "WHIP" and "MR. WHIP" or nm[1]
			local r = row("Row_" .. nm[1], nm[3], label_, nm[2], nil, nm[1] == "JUNO" and C3(255, 244, 200) or C3(238, 238, 252))
		end
		for _, nm in ipairs({"MIA", "THEO", "DEV"}) do   -- red SOLD OUT stickers
			local y = nm == "MIA" and 5.75 or nm == "THEO" and 5.1 or 4.45
			local s = part(bd, "Sold_" .. nm, V3(2.7, 0.5, 0.1), CFrame.new(at(bx + 1.85, y, bz + 0.27)) * CFrame.Angles(0, 0, math.rad(nm == "THEO" and 4 or -5)), C3(214, 36, 44))
			label(s, Enum.NormalId.Back, "SOLD OUT", C3(255, 255, 255), nil, 60)
		end
		bd.Parent = T
	end
	T.Parent = m
	T:SetAttribute("Home", T:GetPivot())
	return T
end

-- ---------------------------------------------------------------- props (ServerStorage.Props)
local function propModel(name, build)
	local P = game:GetService("ServerStorage"):FindFirstChild("Props")
	if not P then P = Instance.new("Folder"); P.Name = "Props"; P.Parent = game:GetService("ServerStorage") end
	local old = P:FindFirstChild(name); if old then old:Destroy() end
	local m = Instance.new("Model"); m.Name = name
	local handle = build(m)
	handle.Name = "Handle"; m.PrimaryPart = handle
	for _, p in ipairs(m:GetDescendants()) do
		if p:IsA("BasePart") and p ~= handle then p.Anchored = false; local w = Instance.new("WeldConstraint"); w.Part0 = handle; w.Part1 = p; w.Parent = p end
	end
	handle.Anchored = false
	m.Parent = P
	return m
end
local function pp(parent, name, size, cf, color, mat, shape)
	local p = part(parent, name, size, cf, color, mat, shape); p.CastShadow = false; p.CanCollide = false; p.CanQuery = true
	return p
end

function MN.props()
	propModel("Dollars", function(m)
		local h = pp(m, "H", V3(1.5, 0.08, 0.75), CFrame.new(0, 0, 0), C3(122, 176, 108))
		for i = 1, 3 do pp(m, "B" .. i, V3(1.5, 0.08, 0.75), CFrame.new(0, 0.08 * i, 0) * CFrame.Angles(0, math.rad(i * 9 - 14), 0), C3(122 + i * 4, 176, 108)) end
		return h
	end)
	propModel("Coupon", function(m)
		local h = pp(m, "H", V3(1.3, 0.06, 0.85), CFrame.new(0, 0, 0), C3(255, 214, 72))
		label(h, Enum.NormalId.Top, "BUY 1\nGET 1", C3(190, 40, 40), nil, 80)
		return h
	end)
	propModel("Pen", function(m)
		local h = pp(m, "H", V3(1.1, 0.16, 0.16), CFrame.new(0, 0, 0), C3(40, 90, 200), nil, Enum.PartType.Cylinder)
		pp(m, "Tip", V3(0.25, 0.1, 0.1), CFrame.new(0.65, 0, 0), C3(30, 30, 36))
		return h
	end)
	local function sundae(name, scoop, flag)
		propModel(name, function(m)
			local h = pp(m, "H", V3(0.5, 0.5, 0.5), CFrame.new(0, 0, 0), C3(220, 170, 96))
			h.Transparency = 1
			for i = 0, 3 do pp(m, "D" .. i, V3(0.5, 0.5 + i * 0.28, 0.5 + i * 0.28), CFrame.new(0, 0.3 + i * 0.5, 0) * CFrame.Angles(0, 0, math.rad(90)), i % 2 == 0 and C3(220, 170, 96) or C3(200, 148, 80), nil, Enum.PartType.Cylinder) end
			pp(m, "Scoop", V3(1.5, 1.5, 1.5), CFrame.new(0, 2.3, 0), scoop, nil, Enum.PartType.Ball)
			if flag then
				pp(m, "Stick", V3(0.08, 1.6, 0.08), CFrame.new(0.2, 3.2, 0), C3(240, 230, 210))
				local f = pp(m, "Flag", V3(1.5, 0.8, 0.05), CFrame.new(0.95, 3.7, 0), C3(250, 250, 244))
				label(f, Enum.NormalId.Front, "SAM", C3(200, 30, 50), nil, 80); label(f, Enum.NormalId.Back, "SAM", C3(200, 30, 50), nil, 80)
			end
			return h
		end)
	end
	sundae("ConeSam", C3(255, 160, 190), true); sundae("Vanilla", C3(255, 246, 214), false)
end

-- ---------------------------------------------------------------- far scenery: the street recedes instead of ending in a flat wall
local FAR_LOOKS = {
	{col = C3(208, 198, 178), roof = C3(96, 74, 66)}, {col = C3(150, 164, 178), roof = C3(64, 66, 78)}, {col = C3(176, 150, 128), roof = C3(74, 70, 72)},
	{col = C3(164, 176, 150), roof = C3(110, 76, 64)}, {col = C3(220, 214, 200), roof = C3(70, 80, 96)},
}
local function far(m)
	local f = Instance.new("Model"); f.Name = "Far"; f.Parent = m
	for _, side in ipairs({1, -1}) do
		for i = 1, 6 do   -- second row of houses, offset so they show through the gaps of the first row
			local x = -92 + i * 28 + (side > 0 and 4 or -8)
			local look = table.clone(FAR_LOOKS[(i + (side > 0 and 0 or 2)) % #FAR_LOOKS + 1]); look.far = true
			house(f, "Far" .. i, x, side * 70, side, 18, 13 + i % 2 * 2, 14, look)
		end
		for i = 0, 14 do   -- tree belts between the rows and behind the second row
			tree(f, "MidTree", -100 + i * 14.3, side * (54 + (i * 7) % 6), 1.15 + (i % 3) * 0.2)
			tree(f, "BackTree", -108 + i * 15.5, side * (96 + (i * 11) % 14), 2.0 + (i % 4) * 0.25, i % 3 == 0 and "Pine" or "Oak")
		end
		for i = 0, 8 do   -- both ends of the street
			tree(f, "EndTree", side * (76 + (i * 5) % 9), -56 + i * 14, 1.25 + (i % 3) * 0.25)
			tree(f, "EndTreeFar", side * (106 + (i * 7) % 12), -62 + i * 16, 2.2, i % 3 == 0 and "Pine" or "Oak")
		end
		local z = side * 50   -- power line behind the first row
		for i = 0, 4 do
			local x = -64 + i * 32
			part(f, "Pole", V3(0.7, 24, 0.7), CFrame.new(at(x, FLOOR + 12, z)), C3(104, 82, 64), Enum.Material.Wood)
			part(f, "CrossArm", V3(0.4, 0.4, 4.6), CFrame.new(at(x, FLOOR + 23, z)), C3(104, 82, 64), Enum.Material.Wood)
			if i < 4 then for _, dz in ipairs({-2, 2}) do part(f, "Wire", V3(32, 0.08, 0.08), CFrame.new(at(x + 16, FLOOR + 22.9, z + dz)), C3(40, 40, 44)) end end
		end
	end
	for _, d in ipairs(f:GetDescendants()) do if d:IsA("BasePart") then d.CanCollide = false; d.CanQuery = false end end
end

-- ---------------------------------------------------------------- build
function MN.build()
	local set = workspace:FindFirstChild("Set") or Instance.new("Folder", workspace); set.Name = "Set"
	local old = set:FindFirstChild("Street"); if old then old:Destroy() end
	local m = Instance.new("Model"); m.Name = "Street"
	local function P(name, w, h, d, x, y, z, col, mat, solid)
		local p = part(m, name, V3(w, h, d), CFrame.new(at(x, y + h / 2, z)), col, mat); p.CanCollide = solid or false
		return p
	end
	P("Ground", 140, 0.4, 100, 0, FLOOR - 0.4, 0, C3(122, 120, 122), Enum.Material.Asphalt, true)
	for k = -5, 5 do P("LaneDash", 5, 0.02, 0.35, k * 12, FLOOR, 1, C3(216, 188, 96)) end
	-- lawns + sidewalks in front of each row of houses
	P("LawnBack", 140, 0.12, 30, 0, FLOOR, 41, LAWN, Enum.Material.Grass); P("LawnFront", 140, 0.12, 24, 0, FLOOR, -46, LAWN, Enum.Material.Grass)
	P("WalkBack", 140, 0.14, 3.2, 0, FLOOR, 25.2, C3(192, 186, 176), Enum.Material.Concrete); P("WalkFront", 140, 0.14, 3.2, 0, FLOOR, -23.2, C3(192, 186, 176), Enum.Material.Concrete)
	P("CurbBack", 140, 0.3, 0.5, 0, FLOOR, 23.4, C3(140, 136, 130), Enum.Material.Concrete); P("CurbFront", 140, 0.3, 0.5, 0, FLOOR, -21.4, C3(140, 136, 130), Enum.Material.Concrete)
	part(m, "FarLawn", V3(460, 0.2, 460), CFrame.new(at(0, FLOOR - 0.38, 0)), LAWN, Enum.Material.Grass)
	-- houses facing -z along the back (z = +34): cream, sage, SAM'S terracotta house with the porch, slate blue
	house(m, "HouseA", -50, 34, 1, 18, 13, 14, {col = C3(222, 208, 178), roof = C3(122, 80, 66), door = C3(52, 102, 130), shutter = C3(78, 112, 128)})
	house(m, "HouseB", -26, 34, 1, 18, 14, 14, {col = C3(158, 180, 156), roof = C3(70, 78, 94), door = C3(170, 78, 62), shutter = C3(232, 228, 214)})
	house(m, "HouseC", 22, 34, 1, 20, 14, 14, {col = C3(204, 146, 124), roof = C3(82, 66, 60), door = C3(40, 66, 104), shutter = C3(236, 230, 216)})
	house(m, "HouseD", 48, 34, 1, 18, 13, 14, {col = C3(148, 170, 188), roof = C3(122, 80, 66), door = C3(198, 156, 66), shutter = C3(58, 86, 120)})
	P("Porch", 11, 0.9, 6, 22, FLOOR, 31.2, C3(214, 200, 176), Enum.Material.Concrete, true); P("PorchStep", 7, 0.45, 2, 22, FLOOR, 27.9, C3(204, 190, 166), Enum.Material.Concrete, true)
	P("PorchRoof", 12, 0.5, 6.4, 22, FLOOR + 8.2, 31, C3(96, 70, 62))
	P("PorchPostL", 0.6, 8.2, 0.6, 16.8, FLOOR, 28.6, WHITE); P("PorchPostR", 0.6, 8.2, 0.6, 27.2, FLOOR, 28.6, WHITE)
	-- houses behind the truck facing +z
	house(m, "HouseE", -46, -34, -1, 18, 13, 14, {col = C3(218, 206, 180), roof = C3(70, 78, 94), door = C3(160, 62, 70), shutter = C3(86, 120, 100)})
	house(m, "HouseF", -14, -34, -1, 20, 14, 14, {col = C3(184, 128, 104), roof = C3(64, 58, 62), door = C3(198, 160, 80), shutter = C3(236, 230, 216), mat = Enum.Material.Brick})
	house(m, "HouseG", 18, -34, -1, 18, 13, 14, {col = C3(166, 188, 170), roof = C3(122, 80, 66), door = C3(60, 90, 140), shutter = C3(174, 82, 70)})
	house(m, "HouseH", 46, -34, -1, 18, 14, 14, {col = C3(214, 192, 142), roof = C3(82, 66, 60), door = C3(48, 112, 104), shutter = C3(66, 96, 130)})
	-- street dressing behind the action: trees, lamps, white picket fences with gaps at every walkway
	tree(m, "TreeA", -38, 30, 1); tree(m, "TreeB", 35, 31, 1.1); tree(m, "TreeC", -30, -30, 1); tree(m, "TreeD", 32, -29, 1.05); tree(m, "TreeE", 62, 30, 0.9)
	lamp(m, "LampA", -38, 24.6); lamp(m, "LampB", 36, 24.6); lamp(m, "LampC", -38, -24.6); lamp(m, "LampD", 36, -24.6)
	fence(m, "FenceA", -60, -42, 27); fence(m, "FenceB", -34, -9, 27); fence(m, "FenceC", 34, 42, 27); fence(m, "FenceD", 56, 66, 27)
	fence(m, "FenceE", -58, -52, -27); fence(m, "FenceF", -40, -22, -27); fence(m, "FenceG", -6, 8, -27); fence(m, "FenceH", 28, 38, -27)
	far(m)
	-- trucks
	truck(m, "Truck1", TX, TZ, C3(250, 150, 186), C3(252, 248, 242), C3(255, 150, 190), true)
	local t2 = truck(m, "Truck2", TX, TZ, C3(62, 126, 214), C3(255, 214, 72), C3(255, 246, 214), false)
	-- invisible focus marks for inserts
	local function mark(name, x, y, z, w, h, d)
		local mm = Instance.new("Model"); mm.Name = name
		local p = part(mm, "P", V3(w, h, d), CFrame.new(at(x, y, z)), C3(255, 255, 255)); p.Transparency = 1; p.CanQuery = false
		mm.PrimaryPart = p; mm.Parent = m
	end
	mark("FM_Board", TX - 6, 6.0, TZ + 4.75, 7.2, 6.9, 0.2)
	mark("FM_Names", TX - 6, 4.7, TZ + 4.75, 6.5, 3.4, 0.2)
	mark("FM_JunoRow", TX - 6, 3.8, TZ + 4.75, 6.5, 0.7, 0.2)
	mark("FM_WhipRow", TX - 6, 3.15, TZ + 4.75, 6.5, 0.7, 0.2)
	mark("FM_Window", TX + 1, 7.9, TZ + 4.4, 6, 4.6, 0.2)
	mark("FM_WhipFace", TX + 1, 7.7, TZ + 2.9, 2.6, 2.6, 0.4)   -- Mr. Whip's face in the window: a close-up that never fails (the actor close-ups did after the truck rebuild)
	mark("FM_Cone", TX - 3.5, 17.5, TZ, 6, 9, 6)
	mark("FM_Door", 22, 4.0, 33.8, 4, 6.4, 0.3)
	m.Parent = set
	MN.props()
	MN.truck(2, false)
	return m
end

-- ---------------------------------------------------------------- runtime
local FAR = CFrame.new(0, -400, -250)
function MN.truck(which, on)
	local T = MN.S():FindFirstChild("Truck" .. which)
	if not T then return end
	if on then T:PivotTo(T:GetAttribute("Home")) else T:PivotTo(FAR) end
end
-- the truck drives away by itself: slides along +x over dur seconds
function MN.drive(dur, dist)
	local T = MN.S().Truck1
	local home = T:GetAttribute("Home")
	local t0 = os.clock()
	local c; c = game:GetService("RunService").Heartbeat:Connect(function()
		local u = math.clamp((os.clock() - t0) / dur, 0, 1)
		T:PivotTo(home * CFrame.new(((u * u) * (dist or 90)), 0, 0))
		if u >= 1 then c:Disconnect() end
	end)
end
-- the truck rolls in from the left (x -95) and stops at its spot over dur seconds
function MN.arrive(dur, which)
	local T = MN.S()["Truck" .. (which or 1)]
	local home = T:GetAttribute("Home")
	local t0 = os.clock()
	local c; c = game:GetService("RunService").Heartbeat:Connect(function()
		local u = math.clamp((os.clock() - t0) / dur, 0, 1)
		local e = 1 - (1 - u) ^ 2
		T:PivotTo(home * CFrame.new(-95 * (1 - e), 0, 0))
		if u >= 1 then c:Disconnect() end
	end)
end
-- the truck shakes in place (amp studs) for dur seconds
function MN.rock(dur, amp)
	local T = MN.S().Truck1
	local home = T:GetAttribute("Home")
	local t0 = os.clock()
	local c; c = game:GetService("RunService").Heartbeat:Connect(function()
		local t = os.clock() - t0
		local u = math.clamp(t / dur, 0, 1)
		if u >= 1 then T:PivotTo(home); c:Disconnect(); return end
		T:PivotTo(home * CFrame.new(0, math.abs(math.sin(t * 22)) * (amp or 0.4), 0) * CFrame.Angles(0, 0, math.sin(t * 17) * 0.05 * (1 - u)))
	end)
end
-- board state: juno = "on" | "wet" | "off"; whip = true shows the MR. WHIP sticker; sold = false hides the red stickers
function MN.board(o)
	local bd = MN.S().Truck1.MenuBoard
	local function vis(p, on) for _, d in ipairs(p:GetDescendants()) do if d:IsA("SurfaceGui") then d.Enabled = on end end; p.Transparency = on and 0 or 1 end
	vis(bd.Row_JUNO, (o.juno or "on") ~= "off")
	vis(bd.Row_WHIP, o.whip == true)
	for _, n in ipairs({"MIA", "THEO", "DEV"}) do vis(bd["Sold_" .. n], o.sold ~= false) end
	bd.Row_JUNO.Color = (o.juno == "wet") and C3(255, 236, 160) or C3(238, 238, 252)
end
function MN.reset()
	MN.truck(1, true); MN.truck(2, false); MN.board({juno = "on", whip = false})
end
return MN
