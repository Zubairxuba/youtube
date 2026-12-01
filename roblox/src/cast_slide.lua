-- "The Slide" cast (run once in Edit with this file's source). Age versions are separate actors, swapped by the Part's stage().
-- Built from the LIVE workspace.Cast Sam / Leo (yellow smiley shirt, striped shirt) and OldCast.Okafor; cast_regulars.lua is NOT used.
local C = workspace.Cast
local rgb = Color3.fromRGB
local V3 = Vector3.new

local function part(m, parentPart, name, size, offset, color, transparency)
	local p = Instance.new("Part"); p.Name = name; p.Size = size; p.Color = color; p.Material = Enum.Material.SmoothPlastic
	p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.Massless = true; p.CastShadow = false; p.Transparency = transparency or 0
	p.CFrame = parentPart.CFrame * offset
	local w = Instance.new("WeldConstraint"); w.Part0 = parentPart; w.Part1 = p; w.Parent = p
	p.Parent = m
	return p
end
local function hairColor(m, color)
	for _, a in ipairs(m:GetChildren()) do
		local h = a:IsA("Accessory") and a:FindFirstChild("Handle")
		if h and a.Name:find("Hair") then
			if h:IsA("MeshPart") then h.TextureID = "" end
			local sm = h:FindFirstChildOfClass("SpecialMesh"); if sm then sm.TextureId = "" end
			local sa = h:FindFirstChildOfClass("SurfaceAppearance"); if sa then sa:Destroy() end
			h.Color = color
		end
	end
end
-- features sit on the ClassicHead's front face (-Z); sizes follow the head so they survive ScaleTo
local function mustache(m, color)
	local h = m.ClassicHead; local s = h.Size.Y
	for _, side in ipairs({-1, 1}) do
		part(m, h, "Mustache", V3(0.27, 0.09, 0.1) * s, CFrame.new(side * 0.13 * s, -0.15 * s, -0.66 * s) * CFrame.Angles(0, 0, side * -0.3), color)
	end
end
local function glasses(m, color)
	local h = m.ClassicHead; local s = h.Size.Y
	local z = -0.66 * s
	for _, side in ipairs({-1, 1}) do
		local cx = side * 0.21 * s
		for _, bar in ipairs({{0.3, 0.035, 0, 0.11}, {0.3, 0.035, 0, -0.09}, {0.035, 0.23, -0.15, 0.01}, {0.035, 0.23, 0.15, 0.01}}) do
			part(m, h, "Glasses", V3(bar[1], bar[2], 0.035) * s, CFrame.new(cx + bar[3] * s, (0.06 + bar[4]) * s, z), color)
		end
	end
	part(m, h, "Glasses", V3(0.12, 0.035, 0.035) * s, CFrame.new(0, 0.12 * s, z), color)
end

local slot = 0
local function park(m)
	slot += 1
	m.Parent = C
	for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then p.Anchored = true end end
	m:PivotTo(CFrame.new(196 + (slot % 8) * 12, -40, 262))
end
local function variant(srcModel, name, scale, headScale)
	local old = C:FindFirstChild(name); if old then old:Destroy() end
	local m = srcModel:Clone(); m.Name = name
	for _, d in ipairs(m:GetDescendants()) do if d.Name == "Mustache" or d.Name == "Glasses" or d.Name == "Sneaker" then d:Destroy() end end
	m.Parent = C
	if scale then m:ScaleTo(scale) end
	if headScale then   -- grown-ups: a slightly smaller head reads as "older" even in a close-up
		local h = m:FindFirstChild("ClassicHead")
		if h then
			h.Size = h.Size * headScale
			local sm = h:FindFirstChildOfClass("SpecialMesh"); if sm then sm.Scale = sm.Scale end
		end
	end
	park(m)
	return m
end

local sam, leo = C.Sam, C.Leo
variant(sam, "Sam13", 1.10)
variant(sam, "Sam19", 1.22, 0.94)
variant(sam, "Sam24", 1.30, 0.92)
variant(leo, "Leo19", 1.22, 0.94)
local l24 = variant(leo, "Leo24", 1.25, 0.92)   -- one inch shorter than Sam24, on purpose
local l29 = variant(leo, "Leo29", 1.30, 0.92)
mustache(l29, rgb(20, 16, 14))
local l39 = variant(leo, "Leo39", 1.30, 0.92)
hairColor(l39, rgb(188, 190, 198))
mustache(l39, rgb(196, 198, 204))

-- grown out of their shoes: grey socks over the feet (sneakers split / popped off in the story)
for _, n in ipairs({"Leo29", "Leo39", "Leo24", "Sam19", "Sam24"}) do
	local m = C[n]
	for _, side in ipairs({"Left", "Right"}) do
		local f = m[side .. "Foot"]; local z = f.Size
		part(m, f, "Sneaker", V3(z.X * 1.04, z.Y * 1.04, z.Z * 1.05), CFrame.new(0, z.Y * 0.01, -z.Z * 0.02), rgb(176, 178, 184))
	end
end

-- Dottie: the Bench Lady. Okafor's rig, grey hair + bun + glasses, Mom's lilac cardigan, pink light-up sneakers.
local ok = game.ServerStorage.OldCast.Okafor:Clone()
for _, d in ipairs(ok:GetDescendants()) do if d:IsA("BaseScript") and not d:IsA("LocalScript") then d:Destroy() end end
do local old = C:FindFirstChild("Dottie"); if old then old:Destroy() end end
ok.Name = "Dottie"; ok.Parent = C
local K = require(game.ReplicatedStorage.Kit:Clone())
K.classicHead(ok, "neutral")
ok:FindFirstChildOfClass("Shirt").ShirtTemplate = C.Mom:FindFirstChildOfClass("Shirt").ShirtTemplate
hairColor(ok, rgb(196, 198, 206))
ok:FindFirstChildOfClass("Pants").PantsTemplate = C.Leo:FindFirstChildOfClass("Pants").PantsTemplate   -- never black bottoms
ok:ScaleTo(1.08)
local head = ok.ClassicHead; local s = head.Size.Y
local bun = part(ok, head, "Bun", V3(0.72, 0.72, 0.72) * s, CFrame.new(0, 0.62 * s, 0.34 * s), rgb(196, 198, 206))
bun.Shape = Enum.PartType.Ball
glasses(ok, rgb(70, 40, 90))
for _, side in ipairs({"Left", "Right"}) do   -- pink light-up sneakers over her feet
	local f = ok[side .. "Foot"]; local z = f.Size
	part(ok, f, "Sneaker", V3(z.X * 1.18, z.Y * 1.5, z.Z * 1.35), CFrame.new(0, z.Y * 0.18, -z.Z * 0.16), rgb(255, 60, 160))
	part(ok, f, "Sneaker", V3(z.X * 1.24, z.Y * 0.42, z.Z * 1.42), CFrame.new(0, -z.Y * 0.42, -z.Z * 0.16), rgb(250, 250, 250))
	for i, col in ipairs({rgb(255, 235, 60), rgb(70, 230, 255), rgb(150, 255, 90)}) do
		for _, sx in ipairs({-1, 1}) do
			part(ok, f, "Sneaker", V3(0.06, z.Y * 0.34, z.Z * 0.16), CFrame.new(sx * z.X * 0.63, -z.Y * 0.42, -z.Z * (0.62 - 0.36 * (i - 1))), col)
		end
	end
end
park(ok)

local out = {}
for _, n in ipairs({"Sam", "Sam13", "Sam19", "Sam24", "Leo", "Leo19", "Leo24", "Leo29", "Leo39", "Dottie"}) do
	local m = C[n]; local _, size = m:GetBoundingBox()
	out[#out + 1] = string.format("%s h=%.2f hip=%.2f scale=%.2f", n, size.Y, m.Humanoid.HipHeight, m:GetScale())
end
return table.concat(out, "\n")
