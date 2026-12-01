-- "The Calendar" cast (run once in Edit, BEFORE CAL.build): Frost (white bun, forest-green coat, pale), Baker (chef hat, white apron),
-- Axer1 / Axer2 (the two who swing at the doors). Built from live rigs; hats, hair and coats are Parts (no new asset ids).
-- Sam, Mom, Juno and Leo are the regulars, unchanged.
local C = workspace.Cast
local OC = game.ServerStorage.OldCast
local V3, rgb = Vector3.new, Color3.fromRGB
local K = require(game.ReplicatedStorage.Kit:Clone())
local function part(m, to, name, size, offset, color, mat, shape)
	local p = Instance.new("Part"); p.Name = name; p.Size = size; p.Color = color; p.Material = mat or Enum.Material.SmoothPlastic
	if shape then p.Shape = shape end
	p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.Massless = true; p.Anchored = false
	p.CFrame = to.CFrame * offset
	local w = Instance.new("WeldConstraint"); w.Part0 = to; w.Part1 = p; w.Parent = p
	p.Parent = m
	return p
end
local function ellipsoid(p) local s = Instance.new("SpecialMesh"); s.MeshType = Enum.MeshType.Sphere; s.Parent = p; return p end
local slot = 0
local function fresh(src, name, scale)
	assert(src, "no source rig for " .. name)
	local old = C:FindFirstChild(name); if old and old ~= src then old:Destroy() end
	local m = src:Clone(); m.Name = name
	for _, d in ipairs(m:GetDescendants()) do if d:IsA("BaseScript") then d:Destroy() end end
	m:SetAttribute("Pack", nil)
	m.Parent = C
	if scale then m:ScaleTo(m:GetScale() * scale) end
	m.Humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	return m
end
local function park(m)
	slot += 1
	for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then p.Anchored = true end end
	m:PivotTo(CFrame.new(196 + (slot % 8) * 12, -40, 292))
end
-- strip clothes, hair and hats, then paint the blocky body: skin, top, trousers, shoes
local function paint(m, skin, top, legs, shoes, topMat)
	for _, d in ipairs(m:GetChildren()) do
		if d:IsA("Accessory") or d:IsA("Shirt") or d:IsA("Pants") or d:IsA("ShirtGraphic") or d:IsA("BodyColors") then d:Destroy() end
	end
	local function set(names, col, mat)
		for _, n in ipairs(names) do
			local p = m:FindFirstChild(n)
			if p then
				p.Color = col; p.Material = mat or Enum.Material.SmoothPlastic
				if p:IsA("MeshPart") then p.TextureID = "" end
				local sa = p:FindFirstChildOfClass("SurfaceAppearance"); if sa then sa:Destroy() end
			end
		end
	end
	set({"Head", "LeftHand", "RightHand"}, skin)
	set({"UpperTorso", "LowerTorso", "LeftUpperArm", "LeftLowerArm", "RightUpperArm", "RightLowerArm"}, top, topMat)
	set({"LeftUpperLeg", "LeftLowerLeg", "RightUpperLeg", "RightLowerLeg"}, legs, Enum.Material.Fabric)
	set({"LeftFoot", "RightFoot"}, shoes)
	local ch = m:FindFirstChild("ClassicHead") or K.classicHead(m, "smile")
	ch.Color = skin
	ch.face.Texture = "rbxassetid://" .. K.FACE_IMG.smile; ch:SetAttribute("Base", K.FACE_IMG.smile); ch:SetAttribute("Shown", nil)
	for _, p in ipairs(ch:GetChildren()) do if p:IsA("BasePart") then p:Destroy() end end
	return ch
end

-- Mrs. Frost: Mom's rig repainted. White hair with a high bun, a long forest-green coat with gold buttons, a pale face.
local f = fresh(C.Mom, "Frost", 1.0)
do
	local green, dark, white = rgb(34, 100, 62), rgb(22, 66, 42), rgb(240, 242, 248)
	local h = paint(f, rgb(242, 226, 218), green, rgb(54, 48, 56), rgb(36, 30, 34), Enum.Material.Fabric)
	local s = h.Size.Y
	ellipsoid(part(f, h, "Hair", V3(1.46, 0.72, 1.46) * s, CFrame.new(0, 0.56 * s, 0.06 * s), white))
	part(f, h, "Hair", V3(1.34, 0.95, 0.34) * s, CFrame.new(0, 0.08 * s, 0.56 * s), white)
	for _, sd in ipairs({-1, 1}) do part(f, h, "Hair", V3(0.18, 0.8, 0.62) * s, CFrame.new(sd * 0.66 * s, 0.14 * s, 0.22 * s), white) end
	part(f, h, "Bun", V3(0.7, 0.7, 0.7) * s, CFrame.new(0, 0.98 * s, 0.26 * s), white, nil, Enum.PartType.Ball)
	local ut, lt = f.UpperTorso, f.LowerTorso
	local front = -ut.Size.Z / 2 - 0.03
	for _, sd in ipairs({-1, 1}) do part(f, ut, "Lapel", V3(0.22, ut.Size.Y * 0.9, 0.08), CFrame.new(sd * 0.22, 0.08, front) * CFrame.Angles(0, 0, sd * -0.28), dark, Enum.Material.Fabric) end
	for i = 0, 2 do part(f, ut, "Button", V3(0.17, 0.17, 0.17), CFrame.new(0, -0.05 - i * 0.28, front - 0.03), rgb(236, 190, 70), Enum.Material.Metal, Enum.PartType.Ball) end
	part(f, lt, "Coat", V3(lt.Size.X * 1.12, 1.15 * s, lt.Size.Z * 1.2), CFrame.new(0, -0.5 * s, 0), green, Enum.Material.Fabric)
	part(f, ut, "Collar", V3(ut.Size.X * 0.62, 0.24, ut.Size.Z * 1.12), CFrame.new(0, ut.Size.Y / 2 - 0.08, 0), dark, Enum.Material.Fabric)
end
park(f)

-- The baker: a silver-haired adult rig repainted. Brown shirt, white apron, tall chef hat.
local b = fresh(C:FindFirstChild("Pell") or OC:FindFirstChild("Dad"), "Baker", 1.02)
do
	local white = rgb(236, 236, 242)
	local h = paint(b, rgb(206, 154, 112), rgb(128, 86, 56), rgb(62, 56, 64), rgb(38, 30, 26), Enum.Material.Fabric)
	local s = h.Size.Y
	part(b, h, "Hat", V3(0.5 * s, 1.34 * s, 1.34 * s), CFrame.new(0, 0.72 * s, 0) * CFrame.Angles(0, 0, math.pi / 2), white, Enum.Material.Fabric, Enum.PartType.Cylinder)
	for _, o in ipairs({{-0.46, 1.18, 0}, {0.46, 1.18, 0}, {0, 1.38, 0.05}, {0, 1.16, -0.34}, {0, 1.16, 0.38}}) do
		part(b, h, "Hat", V3(0.82, 0.82, 0.82) * s, CFrame.new(o[1] * s, o[2] * s, o[3] * s), white, Enum.Material.Fabric, Enum.PartType.Ball)
	end
	for _, sd in ipairs({-1, 1}) do part(b, h, "Mustache", V3(0.2, 0.07, 0.07) * s, CFrame.new(sd * 0.11 * s, -0.12 * s, -0.65 * s) * CFrame.Angles(0, 0, sd * -0.3), rgb(70, 46, 30)) end
	local ut, lt = b.UpperTorso, b.LowerTorso
	part(b, ut, "Apron", V3(ut.Size.X * 0.66, ut.Size.Y * 0.8, 0.08), CFrame.new(0, -0.14, -ut.Size.Z / 2 - 0.04), white, Enum.Material.Fabric)
	part(b, lt, "Apron", V3(lt.Size.X * 0.86, 1.3 * s, 0.1), CFrame.new(0, -0.5 * s, -lt.Size.Z / 2 - 0.09), white, Enum.Material.Fabric)
	for _, sd in ipairs({-1, 1}) do part(b, ut, "Strap", V3(0.12, ut.Size.Y * 0.5, 0.07), CFrame.new(sd * 0.3, ut.Size.Y * 0.32, -ut.Size.Z / 2 - 0.04), white, Enum.Material.Fabric) end
end
park(b)

-- the two who swing axes at the doors: existing grown-up looks, new names
for i, src in ipairs({OC:FindFirstChild("Hale") or C:FindFirstChild("Pell"), OC:FindFirstChild("Okafor") or C:FindFirstChild("Whip")}) do
	local m = fresh(src, "Axer" .. i)
	if not m:FindFirstChild("ClassicHead") then K.classicHead(m, "angry") end
	park(m)
end

local out = {}
for _, n in ipairs({"Sam", "Mom", "Juno", "Leo", "Frost", "Baker", "Axer1", "Axer2", "Kid1", "Kid2", "Kid3"}) do
	local m = C:FindFirstChild(n)
	if m then
		local _, size = m:GetBoundingBox()
		out[#out + 1] = string.format("%s h=%.2f scale=%.2f head=%s", n, size.Y, m:GetScale(), tostring(m:FindFirstChild("ClassicHead") ~= nil))
	else out[#out + 1] = n .. " MISSING" end
end
return table.concat(out, "\n")
