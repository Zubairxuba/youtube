-- Pip (The Footprints): LilBro clone scaled to a four-year-old, green puffer, blue hood hat. Run once in Edit (command bar / execute_luau).
local C = workspace.Cast
local old = C:FindFirstChild("Pip"); if old then old:Destroy() end
local p = C.LilBro:Clone(); p.Name = "Pip"; p.Parent = C
p:ScaleTo(p:GetScale() * 0.92)
for _, n in ipairs({"Shirt", "BrownWildMonkHair", "Body Colors"}) do local d = p:FindFirstChild(n); if d then d:Destroy() end end
local green, skin = Color3.fromRGB(66, 190, 72), p.ClassicHead.Color
for _, d in ipairs(p:GetChildren()) do
	if d:IsA("MeshPart") then
		if d.Name:find("Torso") or d.Name:find("Arm") then d.Color = green; d.TextureID = "" elseif d.Name:find("Hand") then d.Color = skin end
	end
end
local h = p.ClassicHead
local s = h.Size.Y
local function part(name, size, off, col)
	local x = Instance.new("Part"); x.Name = name; x.Size = size * s; x.Color = col; x.Material = Enum.Material.Fabric; x.CanCollide = false; x.CanQuery = false; x.Massless = true; x.Anchored = false
	x.CFrame = h.CFrame * CFrame.new(off * s)
	local sm = Instance.new("SpecialMesh"); sm.MeshType = Enum.MeshType.Sphere; sm.Parent = x
	local w = Instance.new("WeldConstraint"); w.Part0 = h; w.Part1 = x; w.Parent = x
	x.Parent = p
end
local blue = Color3.fromRGB(40, 96, 220)
part("Hair", Vector3.new(1.55, 0.95, 1.55), Vector3.new(0, 0.52, 0.05), blue)
part("Hood", Vector3.new(1.5, 1.35, 1.0), Vector3.new(0, 0.05, 0.38), blue)
part("Pom", Vector3.new(0.5, 0.5, 0.5), Vector3.new(0, 1.08, 0.05), Color3.fromRGB(245, 245, 245))
p:SetAttribute("Stride", 0.72)
for _, d in ipairs(p:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = false end end
p:PivotTo(CFrame.new(0, 3, -905))
return "Pip ready"
