-- "The Carousel" cast (run once in Edit): Juno6 (six, red ribbon, chipped tooth), Otto (old operator, wooden left leg), Rosie (his sister, paper crown).
-- Built from the live Juno / Pell / Whip and OldCast Mia. Sam and Mom are the regulars, unchanged.
local C = workspace.Cast
local OC = game.ServerStorage.OldCast
local V3, rgb = Vector3.new, Color3.fromRGB
local function part(m, to, name, size, offset, color, mat, shape)
	local p = Instance.new("Part"); p.Name = name; p.Size = size; p.Color = color; p.Material = mat or Enum.Material.SmoothPlastic
	if shape then p.Shape = shape end
	p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.Massless = true; p.Anchored = false
	p.CFrame = to.CFrame * offset
	local w = Instance.new("WeldConstraint"); w.Part0 = to; w.Part1 = p; w.Parent = p
	p.Parent = m
	return p
end
local slot = 0
local function fresh(src, name, scale)
	local old = C:FindFirstChild(name); if old then old:Destroy() end
	local m = src:Clone(); m.Name = name
	for _, d in ipairs(m:GetDescendants()) do if d:IsA("BaseScript") then d:Destroy() end end
	m.Parent = C
	if scale then m:ScaleTo(m:GetScale() * scale) end
	m.Humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	return m
end
local function park(m)
	slot += 1
	for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then p.Anchored = true end end
	m:PivotTo(CFrame.new(196 + (slot % 8) * 12, -40, 280))
end

-- Juno at six
local j = fresh(C.Juno, "Juno6", 0.78)
do
	local h = j.ClassicHead; local s = h.Size.Y
	local top = CFrame.new(0.34 * s, 0.62 * s, -0.28 * s)
	for _, sd in ipairs({-1, 1}) do
		part(j, h, "Ribbon", V3(0.5, 0.34, 0.16) * s, top * CFrame.new(sd * 0.26 * s, 0, 0) * CFrame.Angles(0, 0, sd * 0.45), rgb(232, 26, 42), Enum.Material.Fabric)
		part(j, h, "Ribbon", V3(0.13, 0.5, 0.09) * s, top * CFrame.new(sd * 0.16 * s, -0.3 * s, 0) * CFrame.Angles(0, 0, sd * 0.3), rgb(232, 26, 42), Enum.Material.Fabric)
	end
	part(j, h, "Ribbon", V3(0.22, 0.24, 0.22) * s, top, rgb(190, 18, 32), Enum.Material.Fabric)
	-- the grin with the chipped front tooth, drawn over the face's mouth
	local g = part(j, h, "Tooth", V3(0.46, 0.22, 0.02) * s, CFrame.new(0, -0.19 * s, -0.655 * s), rgb(120, 28, 36))
	g.Transparency = 1
	local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Front; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 300; sg.LightInfluence = 1; sg.Parent = g
	local function f(x, y, w, hh, col, rot, round)
		local fr = Instance.new("Frame"); fr.BorderSizePixel = 0; fr.Position = UDim2.fromScale(x, y); fr.Size = UDim2.fromScale(w, hh); fr.BackgroundColor3 = col; fr.Rotation = rot or 0; fr.Parent = sg
		if round then local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(round, 0); c.Parent = fr end
		return fr
	end
	local mouth = f(0, 0, 1, 1, rgb(110, 24, 32), 0, 0.45)
	mouth.ZIndex = 1
	f(0.17, 0.06, 0.3, 0.56, rgb(255, 255, 250), 0, 0.1).ZIndex = 2
	f(0.53, 0.06, 0.3, 0.3, rgb(255, 255, 250)).ZIndex = 2      -- the chipped one: short...
	f(0.69, 0.22, 0.14, 0.3, rgb(255, 255, 250), 22).ZIndex = 2   -- ...with a jagged corner
end
park(j)

-- Mr. Otto: Pell's silver-haired rig, the vest shirt, a flat cap, grey moustache, and a wooden left leg
local o = fresh(C.Pell, "Otto", 1.04)
do
	local shirt = o:FindFirstChildOfClass("Shirt") or Instance.new("Shirt", o)
	shirt.ShirtTemplate = C.Whip:FindFirstChildOfClass("Shirt").ShirtTemplate
	local pants = o:FindFirstChildOfClass("Pants"); if pants then pants:Destroy() end
	for _, n in ipairs({"LeftUpperLeg", "RightUpperLeg", "RightLowerLeg"}) do o[n].Color = rgb(112, 92, 70); o[n].Material = Enum.Material.Fabric end
	o.RightFoot.Color = rgb(46, 34, 28)
	for _, n in ipairs({"LeftLowerLeg", "LeftFoot"}) do o[n].Color = rgb(158, 104, 56); o[n].Material = Enum.Material.Wood end
	local f = o.LeftLowerLeg
	for _, y in ipairs({0.3, -0.25}) do part(o, f, "Band", V3(f.Size.X * 1.08, 0.12, f.Size.Z * 1.08), CFrame.new(0, y * f.Size.Y, 0), rgb(60, 52, 46), Enum.Material.Metal) end
	local h = o.ClassicHead; local s = h.Size.Y
	for _, sd in ipairs({-1, 1}) do
		part(o, h, "Mustache", V3(0.2, 0.065, 0.07) * s, CFrame.new(sd * 0.1 * s, -0.12 * s, -0.65 * s) * CFrame.Angles(0, 0, sd * -0.32), rgb(196, 198, 204))
	end
	local top = part(o, h, "Cap", V3(1.62, 0.78, 1.66) * s, CFrame.new(0, 0.7 * s, 0.02 * s), rgb(64, 78, 62), Enum.Material.Fabric)
	local dome = Instance.new("SpecialMesh"); dome.MeshType = Enum.MeshType.Sphere; dome.Parent = top
	part(o, h, "Cap", V3(0.95, 0.09, 0.55) * s, CFrame.new(0, 0.6 * s, -0.78 * s) * CFrame.Angles(math.rad(-8), 0, 0), rgb(46, 56, 44), Enum.Material.Fabric)
end
park(o)

-- Rosie: six, pink, the paper crown
local r = fresh(OC.Mia, "Rosie", 1.12)
do
	local h = r:FindFirstChild("ClassicHead")
	if not h then local K = require(game.ReplicatedStorage.Kit:Clone()); h = K.classicHead(r, "glee") end
	local s = h.Size.Y
	-- ginger hair, so she is never read as Juno
	for _, acc in ipairs(r:GetChildren()) do
		local hd = acc:IsA("Accessory") and acc:FindFirstChild("Handle")
		if hd then
			if hd:IsA("MeshPart") then hd.TextureID = "" end
			local sm = hd:FindFirstChildOfClass("SpecialMesh"); if sm then sm.TextureId = "" end
			local sa = hd:FindFirstChildOfClass("SurfaceAppearance"); if sa then sa:Destroy() end
			hd.Color = rgb(214, 112, 44)
		end
	end
	for i = 0, 9 do   -- a tall paper crown that clears the hair
		local a = i / 10 * math.pi * 2
		local base = CFrame.new(math.cos(a) * 0.62 * s, 1.22 * s, math.sin(a) * 0.62 * s) * CFrame.Angles(0, -a + math.pi / 2, 0)
		part(r, h, "Crown", V3(0.44, 0.42, 0.07) * s, base, rgb(255, 222, 60))
		part(r, h, "Crown", V3(0.24, 0.24, 0.06) * s, base * CFrame.new(0, 0.24 * s, 0) * CFrame.Angles(0, 0, math.pi / 4), rgb(255, 222, 60))
	end
end
park(r)

local out = {}
for _, n in ipairs({"Sam", "Mom", "Juno6", "Otto", "Rosie"}) do
	local m = C[n]; local _, size = m:GetBoundingBox()
	out[#out + 1] = string.format("%s h=%.2f scale=%.2f head=%s", n, size.Y, m:GetScale(), tostring(m:FindFirstChild("ClassicHead") ~= nil))
end
return table.concat(out, "\n")
