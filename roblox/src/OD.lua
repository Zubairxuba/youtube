-- "Open Doors" set additions and props (ReplicatedStorage.OD, 2026-11-29). Build once in Edit: require(OD).build() -> workspace.Set.OD
-- Sets used: MN Birch Street (+ porch, house wall with a door that comes off, porch lamp here), YD school yard, RC kitchen (+ bedroom doorway here).
-- Props: a key with teeth held in the hand (OD.hold "key"), a big key tag for inserts (OD.key), a door carried by Sam (OD.hold "door"), a screwdriver, a letter.
local Debris = game:GetService("Debris")
local V3, C3, CF = Vector3.new, Color3.fromRGB, CFrame.new
local OD = {}
local FLOOR = 0.9
function OD.Y(x, y, z) return V3(x, FLOOR + (y or 0), -120 + z) end
function OD.St(x, y, z) return V3(x, FLOOR + (y or 0), -250 + z) end
function OD.Kt(x, y, z) return V3(80 + x, FLOOR + (y or 0), 100 + z) end
local Y, St, Kt = OD.Y, OD.St, OD.Kt
local GOLD = C3(236, 190, 70)

local function part(parent, name, size, cf, color, mat, shape)
	local p = Instance.new("Part")
	p.Name = name; p.Anchored = true; p.CanCollide = false; p.CastShadow = true
	if shape then p.Shape = shape end
	p.Size = size; p.CFrame = typeof(cf) == "Vector3" and CF(cf) or cf; p.Color = color; p.Material = mat or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth; p.Parent = parent
	return p
end
local function model(parent, name) local m = Instance.new("Model"); m.Name = name; m.Parent = parent; return m end
local function text(p, face, str, color, font, ppu)
	local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = ppu or 60; sg.LightInfluence = 0; sg.Parent = p
	local t = Instance.new("TextLabel"); t.Name = "T"; t.Size = UDim2.fromScale(1, 1); t.BackgroundTransparency = 1; t.TextScaled = true
	t.Font = font or Enum.Font.GothamBlack; t.TextColor3 = color; t.Text = str; t.Parent = sg
	return t
end
local function mark(parent, name, cf)
	local m = model(parent, name)
	local p = part(m, "P", V3(0.2, 0.2, 0.2), cf, C3(255, 255, 255)); p.Transparency = 1; p.CanQuery = false; p.CastShadow = false
	m.PrimaryPart = p
	return m
end
local function nocam(root) for _, q in ipairs(root:GetDescendants()) do if q:IsA("BasePart") then q.CanQuery = false end end end

-- a house wall with a doorway: x,z = centre of the doorway foot (world), facing -z. Door leaf = "Leaf" (hidden when removed).
local function doorway(parent, name, base, wallColor)
	local m = model(parent, name)
	local W, H, T = 14, 12, 0.6
	local o = base + V3(0, 0, 0)
	part(m, "WallL", V3(5, H, T), CF(o + V3(-4.5, H / 2, 0)), wallColor)
	part(m, "WallR", V3(5, H, T), CF(o + V3(4.5, H / 2, 0)), wallColor)
	part(m, "WallTop", V3(4, H - 8.2, T), CF(o + V3(0, 8.2 + (H - 8.2) / 2, 0)), wallColor)
	local trim = C3(244, 240, 230)
	part(m, "FrameL", V3(0.4, 8.2, T + 0.3), CF(o + V3(-2.2, 4.1, -0.05)), trim)
	part(m, "FrameR", V3(0.4, 8.2, T + 0.3), CF(o + V3(2.2, 4.1, -0.05)), trim)
	part(m, "FrameT", V3(4.8, 0.4, T + 0.3), CF(o + V3(0, 8.2, -0.05)), trim)
	part(m, "Glow", V3(3.9, 8.0, 0.1), CF(o + V3(0, 4.0, 0.7)), C3(120, 70, 34), Enum.Material.Neon).CanQuery = false   -- warm room behind the doorway
	part(m, "Floor", V3(3.9, 0.2, 1.2), CF(o + V3(0, 0.1, 0.2)), C3(176, 130, 90))
	local leaf = model(m, "Leaf")
	local slab = part(leaf, "Slab", V3(3.9, 8.0, 0.4), CF(o + V3(0, 4.0, -0.25)), C3(156, 70, 58), Enum.Material.Wood)
	part(leaf, "Panel1", V3(2.9, 2.6, 0.1), CF(o + V3(0, 2.4, -0.5)), C3(136, 58, 48), Enum.Material.Wood)
	part(leaf, "Panel2", V3(2.9, 2.6, 0.1), CF(o + V3(0, 5.8, -0.5)), C3(136, 58, 48), Enum.Material.Wood)
	part(leaf, "Knob", V3(0.4, 0.4, 0.4), CF(o + V3(1.5, 3.8, -0.65)), GOLD, Enum.Material.Metal, Enum.PartType.Ball)
	leaf.PrimaryPart = slab
	return m
end

function OD.build()
	local set = workspace:FindFirstChild("Set")
	local old = set:FindFirstChild("OD"); if old then old:Destroy() end
	local m = model(nil, "OD")
	-- the porch on Birch Street: deck, steps, house wall + doorway, post, rail, lamp
	local p = model(m, "Porch")
	local px, pz = -6, 22.5
	part(p, "Deck", V3(12, 0.8, 6), CF(St(px, 1.2, pz)), C3(168, 126, 84), Enum.Material.WoodPlanks)
	part(p, "Step1", V3(6, 0.7, 1.6), CF(St(px, 0.55, pz - 3.8)), C3(176, 134, 92), Enum.Material.WoodPlanks)
	part(p, "Step2", V3(6, 0.7, 1.6), CF(St(px, 0.0, pz - 5.2)), C3(176, 134, 92), Enum.Material.WoodPlanks)
	part(p, "RoofBeam", V3(13, 0.6, 1.2), CF(St(px, 12.6, pz + 3.0)), C3(244, 240, 230), Enum.Material.Wood)
	part(p, "Roof", V3(17, 1.6, 9), CF(St(px, 13.2, pz + 7.0)), C3(54, 62, 96))
	part(p, "RoofEdge", V3(17.4, 0.5, 0.9), CF(St(px, 12.4, pz + 2.6)), C3(244, 240, 230))
	local hw = doorway(p, "Doorway", St(px, 1.6, pz + 3.0), C3(150, 178, 170))
	-- the porch lamp: a visible bulb in a glass box above the door, with the light inside it
	local lamp = model(p, "Lamp")
	part(lamp, "Arm", V3(0.3, 0.3, 0.9), CF(St(px + 3.4, 9.4, pz + 2.2)), C3(60, 56, 52), Enum.Material.Metal)
	local bulb = part(lamp, "Bulb", V3(0.9, 1.1, 0.9), CF(St(px + 3.4, 9.0, pz + 1.7)), C3(255, 224, 160), Enum.Material.Neon)
	local pl = Instance.new("PointLight"); pl.Brightness = 0.7; pl.Range = 12; pl.Color = C3(255, 214, 150); pl.Shadows = false; pl.Parent = bulb
	nocam(p)
	mark(m, "FM_Porch", CF(St(px, 3, pz)))
	mark(m, "FM_DoorFrame", CF(St(px, 4.2, pz + 2.6)))
	-- the bedroom doorway in the kitchen (the back wall, camera side -z)
	local k = doorway(m, "BedDoor", Kt(5, 0, 8.1), C3(196, 190, 170))
	nocam(k)
	mark(m, "FM_BedDoor", CF(Kt(5, 4.5, 8.0)))
	-- the key tag for inserts: a big gold key with its tooth count on a plate (both faces)
	local kt = model(m, "FM_Key")
	local plate = part(kt, "Plate", V3(3.4, 2.0, 0.15), CF(V3(0, 0, 0)), C3(40, 34, 30))
	text(plate, Enum.NormalId.Front, "997", GOLD, Enum.Font.GothamBlack, 90)
	text(plate, Enum.NormalId.Back, "997", GOLD, Enum.Font.GothamBlack, 90)
	part(kt, "Shaft", V3(0.3, 0.3, 3.0), CF(V3(-2.5, 0.9, 0)) * CFrame.Angles(0, math.rad(90), 0), GOLD, Enum.Material.Metal)
	kt.PrimaryPart = plate
	m.Parent = set
	nocam(kt)
end

------------------------------------------------------------------ show / hide
local function S() return workspace.Set.OD end
local function show(root, on)
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("BasePart") then
			if d:GetAttribute("T0") == nil then d:SetAttribute("T0", d.Transparency) end
			d.Transparency = on and d:GetAttribute("T0") or 1
		elseif d:IsA("SurfaceGui") then d.Enabled = on
		elseif d:IsA("PointLight") then d.Enabled = on end
	end
end
function OD.porch(on) show(S().Porch, on) end
function OD.bedroom(on) show(S().BedDoor, on) end
function OD.door(which, on)   -- which = "Porch.Doorway" or "BedDoor": the door leaf on its hinges
	local root = which == "BedDoor" and S().BedDoor or S().Porch.Doorway
	show(root.Leaf, on)
end
-- the key tag for an insert: pos, a point toward the camera, the count shown
function OD.key(pos, toward, str)
	local m = S().FM_Key
	m:PivotTo(CFrame.lookAt(pos, V3(toward.X, pos.Y, toward.Z)))
	m.Plate.SurfaceGui.T.Text = str; for _, g in ipairs(m.Plate:GetChildren()) do if g:IsA("SurfaceGui") then g.T.Text = str end end
	show(m, true)
end
function OD.keyHide() show(S().FM_Key, false) end

------------------------------------------------------------------ props in hands
local function weldTo(limb, item)
	for _, d in ipairs(item:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = false; d.CanCollide = false; d.CanQuery = false; d.Massless = true end end
	local root = item:IsA("BasePart") and item or item.PrimaryPart
	for _, d in ipairs(item:GetDescendants()) do
		if d:IsA("BasePart") and d ~= root then local w = Instance.new("WeldConstraint"); w.Part0 = root; w.Part1 = d; w.Parent = d end
	end
	local w = Instance.new("WeldConstraint"); w.Part0 = limb; w.Part1 = root; w.Parent = root
end
function OD.clearProps()
	for _, m in ipairs(workspace.Cast:GetChildren()) do
		for _, d in ipairs(m:GetChildren()) do if d.Name:match("^OD_") then d:Destroy() end end
	end
	for _, d in ipairs(workspace.FX:GetChildren()) do d:Destroy() end
end
function OD.hold(name, kind)
	local m = workspace.Cast[name]; local hand = m.RightHand; local root = m.HumanoidRootPart
	local old = m:FindFirstChild("OD_" .. kind); if old then old:Destroy() end
	local item, limb = nil, hand
	if kind == "key" then
		item = model(nil, "key")
		local c = hand.CFrame * CF(0, -0.4, -0.5)
		local ring = part(item, "Ring", V3(0.55, 0.12, 0.55), c * CFrame.Angles(math.rad(90), 0, 0), GOLD, Enum.Material.Metal, Enum.PartType.Cylinder)
		local sh = part(item, "Shaft", V3(0.12, 0.12, 1.3), c * CF(0, 0, -0.9), GOLD, Enum.Material.Metal)
		for i = 1, 4 do part(item, "Tooth" .. i, V3(0.1, 0.34, 0.14), c * CF(0, -0.17, -0.5 - i * 0.2), GOLD, Enum.Material.Metal) end
		item.PrimaryPart = sh
	elseif kind == "door" then   -- the front door carried upright beside Sam (welded to the root)
		limb = root
		item = model(nil, "door")
		local base = root.CFrame * CF(2.7, 0.2, -0.3) * CFrame.Angles(0, math.rad(90), 0)
		local slab = part(item, "Slab", V3(3.9, 8.0, 0.4), base, C3(156, 70, 58), Enum.Material.Wood)
		part(item, "Panel1", V3(2.9, 2.6, 0.1), base * CF(0, -1.6, -0.25), C3(136, 58, 48), Enum.Material.Wood)
		part(item, "Panel2", V3(2.9, 2.6, 0.1), base * CF(0, 1.8, -0.25), C3(136, 58, 48), Enum.Material.Wood)
		item.PrimaryPart = slab
	elseif kind == "driver" then
		item = model(nil, "driver")
		local c = hand.CFrame * CF(0, -0.3, -0.5) * CFrame.Angles(math.rad(70), 0, 0)
		local h = part(item, "Handle", V3(0.3, 0.9, 0.3), c, C3(220, 60, 50))
		part(item, "Shaft", V3(0.1, 1.2, 0.1), c * CF(0, -1.0, 0), C3(190, 192, 198), Enum.Material.Metal)
		item.PrimaryPart = h
	elseif kind == "mail" then
		item = model(nil, "mail")
		item.PrimaryPart = part(item, "Env", V3(0.9, 0.08, 1.3), hand.CFrame * CF(0, -0.35, -0.55), C3(250, 246, 232))
	end
	item.Name = "OD_" .. kind; weldTo(limb, item); item.Parent = m
end
function OD.drop(name, kind) local d = workspace.Cast[name]:FindFirstChild("OD_" .. kind); if d then d:Destroy() end end

-- a tooth snaps: three gold chips fly off the key at pos
function OD.snap(pos)
	for i = 1, 3 do
		local c = part(workspace.FX, "Chip", V3(0.18, 0.4, 0.14), CF(pos), GOLD, Enum.Material.Metal)
		c.Anchored = false; c.CanCollide = false; c.CanQuery = false
		c.AssemblyLinearVelocity = V3((i - 2) * 5, 8 + i, (i % 2 == 0) and 4 or -4)
		c.AssemblyAngularVelocity = V3(9, 12, 6)
		Debris:AddItem(c, 1.4)
	end
end

------------------------------------------------------------------ vanish (Leo/anyone fades) not needed; state reset
function OD.reset(o)
	o = o or {}
	OD.clearProps(); OD.keyHide()
	OD.porch(o.porch == true); OD.bedroom(o.bedroom == true)
	OD.door("Porch.Doorway", o.door ~= false and o.porch == true)
	OD.door("BedDoor", o.bedDoor ~= false and o.bedroom == true)
	if o.porch then S().Porch.Lamp.Bulb.PointLight.Enabled = (o.lamp ~= false) end
end

return OD
