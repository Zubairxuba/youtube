-- "The Last Tooth" extra cast (run once in Edit, e.g. execute_luau with this file's source). Rebuilds Dr. Pell and Kid7-14 from the regulars.
-- Pell = a copy of Mom without clothes textures: white coat (torso + arms), pink gloves (hands), navy legs, silver hair.
-- Kid7-14 = copies of Kid1-6. Base faces are left as they are: a video that needs the flat mouth sets K.classicHead(m, "stare")
-- before its take and puts "neutral" back afterwards.
local C = workspace.Cast
local white, pink, navy = Color3.fromRGB(250, 250, 246), Color3.fromRGB(255, 140, 185), Color3.fromRGB(40, 50, 96)

local function park(m, cf)
	m.Parent = C
	m:PivotTo(cf)
	for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then p.Anchored = true end end
end

local old = C:FindFirstChild("Pell"); if old then old:Destroy() end
local m = C.Mom:Clone(); m.Name = "Pell"
for _, d in ipairs(m:GetDescendants()) do
	if d:IsA("Shirt") or d:IsA("Pants") or d:IsA("ShirtGraphic") or d:IsA("BodyColors") then d:Destroy() end
end
for _, p in ipairs(m:GetChildren()) do
	if p:IsA("BasePart") then
		local n = p.Name
		if n == "UpperTorso" or n == "LowerTorso" or n:find("UpperArm") or n:find("LowerArm") then p.Color = white
		elseif n:find("Hand") then p.Color = pink
		elseif n:find("Leg") or n:find("Foot") then p.Color = navy end
	end
end
local acc = m:FindFirstChildOfClass("Accessory")
if acc and acc:FindFirstChild("Handle") then
	if acc.Handle:IsA("MeshPart") then acc.Handle.TextureID = "" end
	acc.Handle.Color = Color3.fromRGB(214, 216, 226)
end
park(m, CFrame.new(300, -40, 360))

for i = 7, 14 do
	local e = C:FindFirstChild("Kid" .. i); if e then e:Destroy() end
	local k = C["Kid" .. (((i - 1) % 6) + 1)]:Clone(); k.Name = "Kid" .. i
	park(k, CFrame.new(300, -40, 300 + i * 6))
end
