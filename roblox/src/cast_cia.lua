-- Come In Anytime: builds Juno + Leo, recolours Okafor in workspace.Cast (run once in Edit via execute_luau + loadstring-free require).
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
-- JUNO: black braids, light denim jacket over a white tee, very pale/cool skin
local juno, s1 = make("Juno", {{AssetId = 7193454569, AccessoryType = A.Hair}, {AssetId = 8516609675, AccessoryType = A.Jacket, IsLayered = true, Order = 3},
	{AssetId = 7178737816, AccessoryType = A.TShirt, IsLayered = true, Order = 1}},
	382537806, Color3.fromRGB(232, 226, 224), Vector3.new(256, 4.2, 250), {hair = Color3.fromRGB(22, 18, 18)}, 0.9)
table.insert(out, s1)
-- LEO: black curly fade, green striped tee, dark skin
local leo, s2 = make("Leo", {{AssetId = 7193405096, AccessoryType = A.Hair}, {AssetId = 9112483644, AccessoryType = A.TShirt, IsLayered = true, Order = 1}},
	398633812, Color3.fromRGB(92, 60, 42), Vector3.new(268, 4.2, 238), {hair = Color3.fromRGB(20, 16, 14), shirt = Color3.fromRGB(60, 150, 80)}, 0.92)
table.insert(out, s2)
-- MRS. OKAFOR: keep her, sweater -> orange
for _, a in ipairs(C.Okafor:GetChildren()) do if a:IsA("Accessory") and a.Name:lower():find("sweater") then recolor(a, Color3.fromRGB(222, 120, 40)) end end
for _, m in ipairs({juno, leo}) do local _, sz = m:GetBoundingBox(); table.insert(out, string.format("%s height %.2f", m.Name, sz.Y)) end
return table.concat(out, "\n")
