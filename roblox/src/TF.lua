-- "The Last Tooth" set pieces (ReplicatedStorage.TF) on the Birch Street set (MN). Build once in Edit: require(TF).build().
-- Street-local coords as MN.R(x, z): Juno's house = HouseB x -26 (red door, stoop z 31..34), Sam's = HouseC x 22 (porch z 28..34), Leo's = HouseD x 48.
-- Pieces: Pell's white van (roof tooth, pink stripe), RENT notices on Juno's door, doormats, doorbell, props ($500 Envelope, Tooth, PinkBox, Bag, FamilyPhoto).
local MN = require(game:GetService("ReplicatedStorage"):WaitForChild("MN"))
local V3, C3 = Vector3.new, Color3.fromRGB
local TF = {}
local WHITE = C3(250, 250, 246)
local PINK = C3(255, 150, 190)

local function part(parent, name, size, cf, color, mat, shape)
	local p = Instance.new("Part")
	p.Name = name; p.Anchored = true; p.CanCollide = false; p.CastShadow = false; p.Size = size; p.CFrame = cf
	p.Color = color; p.Material = mat or Enum.Material.SmoothPlastic; p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = parent
	return p
end
local function label(p, face, text, color, font, ppu, rich)
	local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = ppu or 60; sg.Parent = p
	local tl = Instance.new("TextLabel"); tl.Size = UDim2.fromScale(1, 1); tl.BackgroundTransparency = 1; tl.TextScaled = true; tl.RichText = rich or false
	tl.Font = font or Enum.Font.GothamBlack; tl.TextColor3 = color or C3(30, 30, 40); tl.Text = text; tl.Parent = sg
	return tl
end
local function W(x, y, z) local r = MN.R(x, z); return V3(r.X, y, r.Z) end   -- local (x, z) + world height y
local function folder() local s = workspace:FindFirstChild("Set") or Instance.new("Folder", workspace); s.Name = "Set"; return s end

---------------------------------------------------------------------------------------------------------- props (ServerStorage.Props)
local function propModel(name, build)
	local P = game:GetService("ServerStorage"):FindFirstChild("Props")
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
function TF.props()
	propModel("Envelope", function(m)   -- cream envelope with a big green $500 and a red wax seal
		local h = part(m, "H", V3(1.7, 0.12, 1.1), CFrame.new(0, 0, 0), C3(252, 244, 214))
		label(h, Enum.NormalId.Top, "$500", C3(30, 140, 60), nil, 90)
		part(m, "Seal", V3(0.34, 0.1, 0.34), CFrame.new(0.55, 0.1, 0), C3(200, 30, 40), nil, Enum.PartType.Cylinder)
		part(m, "Edge", V3(1.7, 0.14, 0.1), CFrame.new(0, 0.01, -0.55), C3(240, 196, 120))
		return h
	end)
	propModel("Tooth", function(m)      -- a big baby tooth: crown + two roots
		local h = part(m, "H", V3(0.9, 0.8, 0.8), CFrame.new(0, 0, 0), C3(255, 253, 244), nil, Enum.PartType.Ball)
		part(m, "RootA", V3(0.28, 0.6, 0.28), CFrame.new(-0.22, -0.55, 0), C3(250, 246, 232))
		part(m, "RootB", V3(0.28, 0.6, 0.28), CFrame.new(0.22, -0.55, 0), C3(250, 246, 232))
		return h
	end)
	propModel("PinkBox", function(m)    -- Juno's little pink tooth box (lid + a tooth drawn on it)
		local h = part(m, "H", V3(1.2, 0.55, 1.2), CFrame.new(0, 0, 0), PINK)
		local lid = part(m, "Lid", V3(1.3, 0.2, 1.3), CFrame.new(0, 0.38, 0), C3(255, 200, 220))
		part(m, "ToothDot", V3(0.5, 0.06, 0.5), CFrame.new(0, 0.52, 0), WHITE, nil, Enum.PartType.Cylinder)
		return h
	end)
	propModel("Bag", function(m)        -- Dr. Pell's black doctor bag with a gold clasp
		local h = part(m, "H", V3(1.9, 1.2, 0.9), CFrame.new(0, 0, 0), C3(40, 36, 44), Enum.Material.Leather)
		part(m, "Handle", V3(1.0, 0.18, 0.18), CFrame.new(0, 0.75, 0), C3(60, 54, 62))
		part(m, "Clasp", V3(0.3, 0.3, 0.1), CFrame.new(0, 0.15, -0.48), C3(235, 200, 90), Enum.Material.Metal)
		return h
	end)
	propModel("FamilyPhoto", function(m) -- framed family photo: Sam smiling (a baby-sized face), Mom with the flat face
		local h = part(m, "H", V3(2.2, 2.6, 0.18), CFrame.new(0, 0, 0), C3(120, 84, 60), Enum.Material.Wood)
		local img = part(m, "Img", V3(1.9, 2.3, 0.06), CFrame.new(0, 0, -0.09), C3(200, 226, 246))
		local g = Instance.new("SurfaceGui"); g.Face = Enum.NormalId.Front; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud = 100; g.Parent = img
		local function face(px, py, sz, skin, id)
			local f = Instance.new("Frame"); f.Size = UDim2.fromScale(sz, sz * 190 / 230); f.Position = UDim2.fromScale(px, py); f.BackgroundColor3 = skin; f.BorderSizePixel = 0; f.Parent = g
			local i = Instance.new("ImageLabel"); i.Size = UDim2.fromScale(1, 1); i.BackgroundTransparency = 1; i.Image = "rbxassetid://" .. id; i.Parent = f
		end
		face(0.12, 0.30, 0.46, C3(160, 110, 80), 8560915)    -- Mom (flat face)
		face(0.58, 0.52, 0.3, C3(234, 184, 146), 209713384)  -- Sam as a baby (smile)
		return h
	end)
end

---------------------------------------------------------------------------------------------------------- the set
local function van(m)
	local v = Instance.new("Model"); v.Name = "PellVan"
	local y0 = 0.9
	local function B(name, w, h, d, x, y, z, col, mat) return part(v, name, V3(w, h, d), CFrame.new(x, y0 + y, z), col, mat) end
	B("Body", 13, 5.4, 6, 0, 3.6, 0, WHITE).CanCollide = true
	B("Hood", 3, 3.2, 5.8, 8, 2.6, 0, WHITE)
	B("Stripe", 13.1, 0.9, 6.1, 0, 3.0, 0, PINK); B("StripeHood", 3.1, 0.7, 5.9, 8, 2.6, 0, PINK)
	B("Roof", 13, 0.3, 6, 0, 6.5, 0, C3(236, 236, 232))
	for _, sx in ipairs({-1, 1}) do
		B("Bumper" .. sx, 0.5, 0.9, 6, 9.6 * sx, 1.3, 0, C3(150, 150, 158), Enum.Material.Metal)
	end
	B("Windshield", 0.3, 2.4, 5.2, 6.55, 5.2, 0, C3(170, 214, 240), Enum.Material.Glass)
	for _, sz in ipairs({-3.02, 3.02}) do
		B("CabWin", 2.8, 2.2, 0.2, 4.6, 5.3, sz, C3(170, 214, 240), Enum.Material.Glass)
		B("DoorLine", 0.12, 4.6, 0.1, 3.0, 3.6, sz, C3(120, 120, 128)); B("DoorLine", 0.12, 4.6, 0.1, 6.2, 3.6, sz, C3(120, 120, 128))
	end
	for _, sx in ipairs({-4.6, 5.8}) do for _, sz in ipairs({-2.9, 2.9}) do   -- wheels (axis along z)
		part(v, "Wheel", V3(2.2, 2.2, 0.9), CFrame.new(sx, y0 + 1.1, sz) * CFrame.Angles(math.rad(90), 0, 0), C3(30, 30, 34), nil, Enum.PartType.Cylinder)
	end end
	for _, sz in ipairs({-2, 2}) do part(v, "Light", V3(0.3, 0.8, 1.0), CFrame.new(9.55, y0 + 2.6, sz), C3(255, 240, 170), Enum.Material.Neon) end
	-- the sign panel on both sides + a giant white tooth on the roof
	for _, s in ipairs({-1, 1}) do
		local p = part(v, "SidePanel", V3(8.6, 2.2, 0.16), CFrame.new(-1.8, y0 + 4.1, 3.06 * s), PINK)
		label(p, s == 1 and Enum.NormalId.Back or Enum.NormalId.Front, "DR. PELL\nDENTIST", WHITE, nil, 40)
	end
	local tooth = part(v, "RoofTooth", V3(3.4, 3.0, 3.0), CFrame.new(-1, y0 + 8.1, 0), WHITE, nil, Enum.PartType.Ball)
	part(v, "RoofToothL", V3(1.1, 1.8, 1.1), CFrame.new(-1.8, y0 + 6.9, 0), WHITE); part(v, "RoofToothR", V3(1.1, 1.8, 1.1), CFrame.new(-0.2, y0 + 6.9, 0), WHITE)
	v.PrimaryPart = v.Body
	v.Parent = m
	return v
end
local function mark(m, name, x, y, z, w, h, d)
	local mm = Instance.new("Model"); mm.Name = name
	local p = part(mm, "P", V3(w, h, d), CFrame.new(W(x, y, z)), C3(255, 255, 255)); p.Transparency = 1; p.CanQuery = false
	mm.PrimaryPart = p; mm.Parent = m
end

function TF.build()
	local set = folder()
	local old = set:FindFirstChild("TF"); if old then old:Destroy() end
	local m = Instance.new("Model"); m.Name = "TF"
	-- doormats on the three stoops
	for name, x in pairs({J = -26, S = 22, L = 48}) do
		local top = name == "S" and 1.8 or 1.4   -- Sam's porch is higher than the two stoops
		local mat = part(m, "Mat" .. name, V3(3.2, 0.14, 2.0), CFrame.new(W(x, top + 0.07, 32.3)), C3(150, 70, 62), Enum.Material.Fabric)
		label(mat, Enum.NormalId.Top, "WELCOME", C3(240, 220, 200), nil, 40)
		mark(m, "FM_Mat" .. name, x, top + 0.35, 32.3, 1.9, 0.3, 1.3)
	end
	-- RENT notices on Juno's door (door front face z ~ 33.6, faces the street = -z)
	local rent = Instance.new("Model"); rent.Name = "RentNotes"
	local spots = {{-26.7, 5.4, 6}, {-25.2, 4.6, -8}, {-26.4, 3.4, 10}, {-25.4, 2.5, -5}}
	for i, s in ipairs(spots) do
		local p = part(rent, "Note" .. i, V3(1.7, 2.1, 0.05), CFrame.new(W(s[1], s[2], 33.4)) * CFrame.Angles(0, 0, math.rad(s[3])), C3(255, 252, 240))
		part(rent, "Tape" .. i, V3(1.7, 0.35, 0.06), CFrame.new(W(s[1], s[2] + 0.9, 33.38)) * CFrame.Angles(0, 0, math.rad(s[3])), C3(214, 40, 44))
		label(p, Enum.NormalId.Front, "RENT\nDUE", C3(214, 30, 36), nil, 60)
	end
	rent.Parent = m
	mark(m, "FM_JunoDoor", -26, 3.8, 33.2, 4.6, 7.4, 0.3)
	-- doorbell beside Juno's door
	local bell = part(m, "Bell", V3(0.3, 1.1, 1.1), CFrame.new(W(-22.9, 4.1, 33.45)), C3(255, 236, 160), nil, Enum.PartType.Cylinder)
	bell.CFrame = CFrame.new(W(-22.9, 4.1, 33.45)) * CFrame.Angles(0, math.rad(90), 0)
	label(bell, Enum.NormalId.Right, "RING", C3(60, 40, 20), nil, 60)
	mark(m, "FM_Bell", -22.9, 4.1, 33.2, 1.6, 1.6, 0.3)
	-- Pell's van (parked at the curb; hidden until TF.vanArrive / TF.van(true))
	local v = van(m); v:PivotTo(CFrame.new(W(-14, 4.5, 17.5))); v:SetAttribute("Home", true)
	mark(m, "FM_VanSign", -16, 5.0, 14.2, 8.4, 2.2, 0.3)
	m.Parent = set
	TF.props()
	TF.van(false)
	return m
end

---------------------------------------------------------------------------------------------------------- runtime helpers
function TF.model() return workspace.Set:FindFirstChild("TF") end
local function show(model, on)
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			local keep = d:GetAttribute("T0")
			if keep == nil then keep = d.Transparency; d:SetAttribute("T0", keep) end
			d.Transparency = on and keep or 1
		elseif d:IsA("SurfaceGui") then d.Enabled = on end
	end
end
function TF.van(on, x)   -- show/hide the van; x = local centre x (default parked at -14), z 17.5
	local v = TF.model():FindFirstChild("PellVan"); show(v, on)
	v:PivotTo(CFrame.new(W(x or -14, 4.5, 17.5)))
end
function TF.vanArrive(dur)   -- the van rolls in from the left and parks at x -14
	local v = TF.model().PellVan; TF.van(true, -95)
	local t0 = os.clock(); local c; c = game:GetService("RunService").Heartbeat:Connect(function()
		local a = math.min(1, (os.clock() - t0) / dur); a = 1 - (1 - a) ^ 2
		v:PivotTo(CFrame.new(W(-95 + 81 * a, 4.5, 17.5)))
		if a >= 1 then c:Disconnect() end
	end)
end
function TF.photo()   -- the family photo hangs on Sam's porch post (faces the street)
	local old = workspace.FX:FindFirstChild("FamilyPhoto"); if old then old:Destroy() end
	local e = game.ServerStorage.Props.FamilyPhoto:Clone(); e.Name = "FamilyPhoto"
	e:PivotTo(CFrame.new(W(27.2, 4.9, 28.0))); e.Parent = workspace.FX
	for _, p in ipairs(e:GetDescendants()) do if p:IsA("BasePart") then p.Anchored = true end end
end
function TF.rent(on) show(TF.model().RentNotes, on) end
function TF.envelope(who, on)   -- who = "J" | "S" | "L": a $500 envelope on that doormat
	local m = TF.model(); local old = workspace.FX:FindFirstChild("Env" .. who); if old then old:Destroy() end
	if not on then return end
	local x = ({J = -26, S = 22, L = 48})[who]
	local e = game.ServerStorage.Props.Envelope:Clone(); e.Name = "Env" .. who
	e:PivotTo(CFrame.new(W(x, (who == "S" and 1.8 or 1.4) + 0.26, 32.3)) * CFrame.Angles(0, math.rad(98), 0)); e.Parent = workspace.FX
	for _, p in ipairs(e:GetDescendants()) do if p:IsA("BasePart") then p.Anchored = true end end
	return e
end
function TF.reset()
	local m = TF.model(); if not m then return end
	TF.rent(true); TF.van(false)
	for _, w in ipairs({"J", "S", "L"}) do TF.envelope(w, false) end
end

return TF
