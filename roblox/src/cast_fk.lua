-- Finders Keepers: builds Wren, Brody and Dunn in workspace.Cast (run once in Edit via execute_luau + loadstring-free require).
-- Reuses Sam, Mom and Kid1..Kid6 already in the place.
local P = game:GetService("Players")
local MS = game:GetService("MarketplaceService")
local C = workspace.Cast
local A = Enum.AccessoryType

local function recolor(acc, color)
	local h = acc:FindFirstChild("Handle"); if not h then return end
	if h:IsA("MeshPart") then h.TextureID = "" end
	local sm = h:FindFirstChildOfClass("SpecialMesh"); if sm then sm.TextureId = "" end
	for _, s in ipairs(h:GetChildren()) do if s:IsA("SurfaceAppearance") then s:Destroy() end end
	h.Color = color
end

local function ok(id) return pcall(MS.GetProductInfo, MS, id) end

-- first hair id that exists in the catalogue
local function pick(ids) for _, id in ipairs(ids) do if ok(id) then return id end end end

local function weld(part, to, offset)
	part.Anchored = false; part.CanCollide = false; part.Massless = true; part.CastShadow = false
	part.CFrame = to.CFrame * offset
	local w = Instance.new("WeldConstraint"); w.Part0 = to; w.Part1 = part; w.Parent = part
	part.Parent = to.Parent
end

local function make(name, acc, pants, skin, pos, colors, scale, face)
	if C:FindFirstChild(name) then C[name]:Destroy() end
	local d = Instance.new("HumanoidDescription")
	d.Pants = pants or 0
	if face then d.Face = face end
	d:SetAccessories(acc, true)
	for _, k in ipairs({"HeadColor", "TorsoColor", "LeftArmColor", "RightArmColor", "LeftLegColor", "RightLegColor"}) do d[k] = skin end
	if scale then d.HeightScale = scale; d.WidthScale = math.min(1, scale + 0.05) end
	local m = P:CreateHumanoidModelFromDescription(d, Enum.HumanoidRigType.R15)
	m.Name = name; m.Humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	m:PivotTo(CFrame.new(pos)); m.Parent = C
	local names = {}
	for _, a in ipairs(m:GetChildren()) do
		if a:IsA("Accessory") then
			table.insert(names, a.Name)
			for key, col in pairs(colors or {}) do if a.Name:lower():find(key) then recolor(a, col) end end
		end
	end
	return m, name .. ": " .. table.concat(names, ", ")
end

local out = {}
-- WREN: dark brown bob, mustard cardigan, very pale, ONE red mitten (left hand); the right hand is bare and cold-blue
local wrenHair = pick({451220849, 80922374, 63690008, 48474294})
local wren, s1 = make("Wren", {{AssetId = wrenHair, AccessoryType = A.Hair}, {AssetId = 6984771334, AccessoryType = A.Sweater, IsLayered = true, Order = 2},
	{AssetId = 7178737816, AccessoryType = A.TShirt, IsLayered = true, Order = 1}},
	382537806, Color3.fromRGB(236, 228, 222), Vector3.new(196, 4.2, 300 - 60), {hair = Color3.fromRGB(52, 32, 22), sweater = Color3.fromRGB(196, 150, 40), cardigan = Color3.fromRGB(196, 150, 40)}, 0.9)
table.insert(out, s1 .. " hair=" .. tostring(wrenHair))
wren.RightHand.Color = Color3.fromRGB(214, 224, 236)
local mitten = Instance.new("Part"); mitten.Name = "Mitten"; mitten.Size = Vector3.new(0.42, 0.5, 0.42)
mitten.Color = Color3.fromRGB(200, 22, 30); mitten.Material = Enum.Material.Fabric
weld(mitten, wren.LeftHand, CFrame.new(0, -0.08, 0))
local cuff = Instance.new("Part"); cuff.Name = "MittenCuff"; cuff.Size = Vector3.new(0.48, 0.14, 0.48)
cuff.Color = Color3.fromRGB(245, 240, 232); cuff.Material = Enum.Material.Fabric
weld(cuff, wren.LeftHand, CFrame.new(0, 0.2, 0))

-- BRODY: spiky red hair, black hoodie, tan; gold watch on the left wrist (hidden until line 23: Transparency 1)
local brodyHair = pick({62743701, 451221329, 376524487})
local brody, s2 = make("Brody", {{AssetId = brodyHair, AccessoryType = A.Hair}, {AssetId = 8516620262, AccessoryType = A.Jacket, IsLayered = true, Order = 3},
	{AssetId = 7178736794, AccessoryType = A.TShirt, IsLayered = true, Order = 1}},
	398633812, Color3.fromRGB(198, 140, 100), Vector3.new(208, 4.2, 300 - 60), {hair = Color3.fromRGB(190, 60, 25), jacket = Color3.fromRGB(28, 28, 32), hoodie = Color3.fromRGB(28, 28, 32)}, 0.95)
table.insert(out, s2 .. " hair=" .. tostring(brodyHair))
local watch = Instance.new("Part"); watch.Name = "Watch"; watch.Size = Vector3.new(0.36, 0.12, 0.36)
watch.Color = Color3.fromRGB(230, 180, 40); watch.Material = Enum.Material.Metal; watch.Reflectance = 0.2; watch.Transparency = 1
weld(watch, brody.LeftLowerArm, CFrame.new(0, -0.3, 0))

-- MR. DUNN: grey hair + moustache, navy coveralls, dark brown, key ring at the hip
local dunnHair = pick({62234425, 16630147})
local dunn, s3 = make("Dunn", {{AssetId = dunnHair, AccessoryType = A.Hair}, {AssetId = 8516638468, AccessoryType = A.Jacket, IsLayered = true, Order = 3},
	{AssetId = 9112474888, AccessoryType = A.TShirt, IsLayered = true, Order = 1}},
	382537569, Color3.fromRGB(96, 62, 44), Vector3.new(220, 4.2, 300 - 60), {hair = Color3.fromRGB(175, 175, 170), coat = Color3.fromRGB(32, 44, 92), jacket = Color3.fromRGB(32, 44, 92)}, 1.05)
table.insert(out, s3 .. " hair=" .. tostring(dunnHair))
local mous = Instance.new("Part"); mous.Name = "Moustache"; mous.Size = Vector3.new(0.62, 0.13, 0.12)
mous.Color = Color3.fromRGB(175, 175, 170); mous.Material = Enum.Material.Fabric
weld(mous, dunn.Head, CFrame.new(0, -0.2, -0.58))
local keys = Instance.new("Part"); keys.Name = "Keys"; keys.Shape = Enum.PartType.Cylinder; keys.Size = Vector3.new(0.06, 0.45, 0.45)
keys.Color = Color3.fromRGB(190, 190, 195); keys.Material = Enum.Material.Metal
weld(keys, dunn.LowerTorso, CFrame.new(0.95, -0.25, 0) * CFrame.Angles(0, 0, 0))

for _, m in ipairs({wren, brody, dunn}) do
	local cf, sz = m:GetBoundingBox()
	table.insert(out, string.format("%s height %.2f", m.Name, sz.Y))
end
return table.concat(out, "\n")
