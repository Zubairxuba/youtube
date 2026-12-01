-- Finders Keepers set pieces (run once in Edit): the green Lost and Found trunk chained by the school gate, its painted
-- names, and small props in ServerStorage.Props. Returns a report.
local Y = workspace.Set.SchoolYard
local Props = game.ServerStorage.Props
local TOP = 0.5
local out = {}

local function part(name, size, cf, color, mat, parent)
	local p = Instance.new("Part"); p.Name = name; p.Anchored = true; p.Size = size; p.CFrame = cf
	p.Color = color; p.Material = mat or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent; return p
end

local function faceTowards(p, worldDir)   -- which NormalId of part p points along worldDir
	local v = p.CFrame:VectorToObjectSpace(worldDir)
	local best, bestDot = nil, -2
	for _, n in ipairs(Enum.NormalId:GetEnumItems()) do
		local d = Vector3.fromNormalId(n):Dot(v)
		if d > bestDot then best, bestDot = n, d end
	end
	return best
end

local function gui(p, face, ppS)
	local g = Instance.new("SurfaceGui"); g.Face = face; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = ppS or 120; g.LightInfluence = 1; g.Parent = p; return g
end

------------------------------------------------------------------ the trunk
local old = Y:FindFirstChild("Trunk"); if old then old:Destroy() end
local t = workspace:FindFirstChild("TrunkModel") or error("TrunkModel missing")
t.Name = "Trunk"; t.Parent = Y
t:ScaleTo(0.6)
local lid, base
for _, d in ipairs(t:GetDescendants()) do
	if d:IsA("BasePart") then
		d.Anchored = true
		if d.Size.Y < 0.5 then lid = d else base = d end
	end
end
-- long side along Z, front (+X) towards the yard, back against the fence
t:PivotTo(CFrame.new(t:GetPivot().Position) * CFrame.Angles(0, math.rad(90), 0))
local cf, s = t:GetBoundingBox()
t:PivotTo(t:GetPivot() + Vector3.new(181.2 - cf.X, TOP - (cf.Y - s.Y / 2), 15 - cf.Z))
for _, p in ipairs({lid, base}) do
	p.TextureID = ""; p.Material = Enum.Material.Wood; p.Color = Color3.fromRGB(44, 82, 56)
end
lid.Color = Color3.fromRGB(40, 76, 52); lid.Name = "Lid"; base.Name = "Box"
cf, s = t:GetBoundingBox()
table.insert(out, string.format("trunk c=(%.2f,%.2f,%.2f) size=(%.2f,%.2f,%.2f) lid=(%.2f,%.2f,%.2f) y=%.2f", cf.X, cf.Y, cf.Z, s.X, s.Y, s.Z, lid.Size.X, lid.Size.Y, lid.Size.Z, lid.Position.Y))

-- hinge along the back-top edge (world Z axis); the Kit rotates the lid about it (K.lid)
local backX = base.Position.X - base.Size.Z / 2   -- after the 90 deg turn the box's local Z runs along world X
local hinge = CFrame.new(backX + 0.05, lid.Position.Y, lid.Position.Z)
lid:SetAttribute("Closed", lid.CFrame); lid:SetAttribute("Hinge", hinge)

-- metal bands + padlock hasp on the front
local front = base.Position.X + base.Size.Z / 2
for _, dz in ipairs({-1.9, 1.9}) do
	part("Band", Vector3.new(base.Size.Z + 0.08, base.Size.Y + 0.06, 0.18), CFrame.new(base.Position.X, base.Position.Y, base.Position.Z + dz), Color3.fromRGB(70, 66, 60), Enum.Material.Metal, t)
end
part("Hasp", Vector3.new(0.12, 0.6, 0.34), CFrame.new(front + 0.06, lid.Position.Y - 0.35, base.Position.Z), Color3.fromRGB(120, 112, 96), Enum.Material.Metal, t)
local lock = part("Padlock", Vector3.new(0.2, 0.5, 0.42), CFrame.new(front + 0.2, lid.Position.Y - 0.75, base.Position.Z), Color3.fromRGB(150, 130, 70), Enum.Material.Metal, t)

-- chain from the box to the gate post
local a = Vector3.new(front - 0.3, base.Position.Y + 0.2, base.Position.Z + base.Size.X / 2 - 0.2)
local b = Vector3.new(178.2, 2.1, 22.4)
local ch = Instance.new("Model"); ch.Name = "Chain"; ch.Parent = t
local n = 14
for i = 0, n - 1 do
	local u = (i + 0.5) / n
	local p = a:Lerp(b, u) - Vector3.new(0, math.sin(u * math.pi) * 0.9, 0)
	local dir = (b - a).Unit
	local link = part("Link", Vector3.new(0.12, 0.32, 0.5), CFrame.lookAt(p, p + dir) * CFrame.Angles(0, 0, (i % 2) * math.pi / 2), Color3.fromRGB(95, 92, 88), Enum.Material.Metal, ch)
	link.Shape = Enum.PartType.Block
end

-- "LOST & FOUND" stencil on the front, the names painted on the lid
local fg = gui(base, faceTowards(base, Vector3.xAxis), 100)
local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.fromScale(0.8, 0.3); lbl.Position = UDim2.fromScale(0.1, 0.35)
lbl.BackgroundTransparency = 1; lbl.TextScaled = true; lbl.Font = Enum.Font.Oswald; lbl.Text = "LOST & FOUND"
lbl.TextColor3 = Color3.fromRGB(235, 230, 215); lbl.TextTransparency = 0.08; lbl.Parent = fg

local NAMES = {"E. WARD '58", "R. COLE '61", "J. PIKE '63", "D. MOSS '66", "L. FINCH '69", "T. GRAY '71", "B. HOLT '72", "S. REYES '74",
	"K. DUNN '75", "P. LOWE '77", "A. VANCE '79", "N. ROSS '80", "C. BELL '82", "H. KANE '83", "M. ORTIZ '85", "G. SHAW '86",
	"F. LANE '88", "O. BYRNE '89", "V. MARSH '91", "W. KNOX '92", "I. PRICE '94", "Q. HAYES '95", "Y. STONE '97", "Z. COOK '99",
	"U. DIAZ '01", "R. NASH '03", "L. WEBB '05", "J. TATE '08", "K. ROWE '11", "D. PARK '14", "T. ABEL '17"}
assert(#NAMES == 31)
local lg = gui(lid, faceTowards(lid, Vector3.yAxis), 140)
lg.Name = "Names"
local grid = Instance.new("TextLabel"); grid.Name = "Names"; grid.Size = UDim2.fromScale(0.94, 0.9); grid.Position = UDim2.fromScale(0.03, 0.05)
grid.BackgroundTransparency = 1; grid.TextScaled = true; grid.TextWrapped = true; grid.RichText = true
grid.Font = Enum.Font.PermanentMarker; grid.TextColor3 = Color3.fromRGB(240, 238, 230)
grid.Text = table.concat(NAMES, "   "); grid:SetAttribute("Base", grid.Text); grid.Parent = lg
table.insert(out, "lid names face=" .. tostring(lg.Face) .. " front face=" .. tostring(fg.Face))

------------------------------------------------------------------ props (ServerStorage.Props), all scriptless + anchored
local function store(m, name)
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("LuaSourceContainer") then d:Destroy() elseif d:IsA("BasePart") then d.Anchored = true; d.CanCollide = false end
	end
	m.Name = name; m.Parent = Props
	if m:IsA("Model") and not m.PrimaryPart then
		local p = m:FindFirstChildWhichIsA("BasePart", true); if p then m.PrimaryPart = p end
	end
	local _, sz = m:GetBoundingBox()
	table.insert(out, string.format("prop %s size=(%.2f,%.2f,%.2f)", name, sz.X, sz.Y, sz.Z))
end
local function scaleTo(m, longest)
	local _, sz = m:GetBoundingBox(); m:ScaleTo(m:GetScale() * longest / math.max(sz.X, sz.Y, sz.Z))
end
for _, n in ipairs({"Teddy", "Sneaker", "Lunchbox"}) do
	local m = Props:FindFirstChild(n)
	if m then
		scaleTo(m, n == "Teddy" and 1.3 or n == "Sneaker" and 1.0 or 1.1)
		store(m, n)
	end
end
-- the one-eyed teddy: hide one eye if it has decals/parts named eye
local te = Props:FindFirstChild("Teddy")
if te then for _, d in ipairs(te:GetDescendants()) do if d.Name:lower():find("eye") then d:Destroy(); break end end end
-- lunchbox "1987" sticker
local lb = Props:FindFirstChild("Lunchbox")
if lb then
	local p = lb.PrimaryPart
	local g2 = gui(p, faceTowards(p, p.CFrame.LookVector), 200)
	local l2 = Instance.new("TextLabel"); l2.Size = UDim2.fromScale(0.9, 0.5); l2.Position = UDim2.fromScale(0.05, 0.25); l2.BackgroundTransparency = 1
	l2.TextScaled = true; l2.Font = Enum.Font.Arcade; l2.Text = "1987"; l2.TextColor3 = Color3.fromRGB(255, 230, 60); l2.TextStrokeTransparency = 0; l2.Parent = g2
end

local function simple(name, parts)
	local old2 = Props:FindFirstChild(name); if old2 then old2:Destroy() end
	local m = Instance.new("Model"); m.Name = name
	for i, sp in ipairs(parts) do
		local p = part(sp[1], sp[2], sp[3], sp[4], sp[5], m)
		if sp[6] then p.Shape = sp[6] end
		if i == 1 then m.PrimaryPart = p end
	end
	store(m, name)
end
local red, cream = Color3.fromRGB(200, 22, 30), Color3.fromRGB(245, 240, 232)
simple("Mitten", {
	{"Body", Vector3.new(0.75, 0.95, 0.32), CFrame.new(0, 0, 0), red, Enum.Material.Fabric},
	{"Thumb", Vector3.new(0.28, 0.42, 0.28), CFrame.new(0.45, -0.12, 0) * CFrame.Angles(0, 0, math.rad(-25)), red, Enum.Material.Fabric},
	{"Cuff", Vector3.new(0.82, 0.25, 0.36), CFrame.new(0, -0.58, 0), cream, Enum.Material.Fabric},
})
simple("Watch", {
	{"Face", Vector3.new(0.08, 0.42, 0.42), CFrame.new(0, 0, 0), Color3.fromRGB(230, 182, 40), Enum.Material.Metal, Enum.PartType.Cylinder},
	{"Glass", Vector3.new(0.02, 0.34, 0.34), CFrame.new(0.05, 0, 0), Color3.fromRGB(250, 246, 230), Enum.Material.Glass, Enum.PartType.Cylinder},
	{"Strap", Vector3.new(0.06, 1.3, 0.22), CFrame.new(-0.03, 0, 0), Color3.fromRGB(200, 160, 40), Enum.Material.Metal},
})
simple("Paperclip", {
	{"A", Vector3.new(0.05, 0.6, 0.05), CFrame.new(0, 0, 0), Color3.fromRGB(200, 205, 210), Enum.Material.Metal},
	{"B", Vector3.new(0.05, 0.45, 0.05), CFrame.new(0.12, 0.05, 0), Color3.fromRGB(200, 205, 210), Enum.Material.Metal},
	{"C", Vector3.new(0.17, 0.05, 0.05), CFrame.new(0.06, 0.3, 0), Color3.fromRGB(200, 205, 210), Enum.Material.Metal},
})
simple("Yoyo", {
	{"L", Vector3.new(0.18, 0.6, 0.6), CFrame.new(-0.1, 0, 0), Color3.fromRGB(240, 205, 30), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder},
	{"R", Vector3.new(0.18, 0.6, 0.6), CFrame.new(0.1, 0, 0), Color3.fromRGB(240, 205, 30), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder},
})
simple("Glove", {
	{"Palm", Vector3.new(0.7, 0.8, 0.22), CFrame.new(0, 0, 0), Color3.fromRGB(70, 90, 160), Enum.Material.Fabric},
	{"F1", Vector3.new(0.14, 0.4, 0.16), CFrame.new(-0.25, 0.58, 0), Color3.fromRGB(70, 90, 160), Enum.Material.Fabric},
	{"F2", Vector3.new(0.14, 0.45, 0.16), CFrame.new(-0.08, 0.6, 0), Color3.fromRGB(70, 90, 160), Enum.Material.Fabric},
	{"F3", Vector3.new(0.14, 0.42, 0.16), CFrame.new(0.09, 0.59, 0), Color3.fromRGB(70, 90, 160), Enum.Material.Fabric},
	{"F4", Vector3.new(0.14, 0.34, 0.16), CFrame.new(0.25, 0.55, 0), Color3.fromRGB(70, 90, 160), Enum.Material.Fabric},
})
-- pale fingers that slide out from under the lid (cold open, line 50): palm + 4 long fingers, cold grey-white
local pale = Color3.fromRGB(214, 222, 230)
simple("PaleHand", {
	{"Palm", Vector3.new(0.55, 0.14, 0.6), CFrame.new(0, 0, 0), pale, Enum.Material.SmoothPlastic},
	{"F1", Vector3.new(0.11, 0.1, 0.7), CFrame.new(-0.2, 0, -0.62), pale, Enum.Material.SmoothPlastic},
	{"F2", Vector3.new(0.11, 0.1, 0.8), CFrame.new(-0.07, 0, -0.67), pale, Enum.Material.SmoothPlastic},
	{"F3", Vector3.new(0.11, 0.1, 0.76), CFrame.new(0.07, 0, -0.65), pale, Enum.Material.SmoothPlastic},
	{"F4", Vector3.new(0.1, 0.1, 0.58), CFrame.new(0.2, 0, -0.56), pale, Enum.Material.SmoothPlastic},
	{"Thumb", Vector3.new(0.12, 0.1, 0.4), CFrame.new(0.34, 0, -0.2) * CFrame.Angles(0, math.rad(-30), 0), pale, Enum.Material.SmoothPlastic},
})

-- lost things inside the box (seen when the lid is open): low, under the rim
local inside = Instance.new("Model"); inside.Name = "Inside"; inside.Parent = t
local floorY = base.Position.Y - base.Size.Y / 2 + 1.1
local spots = {{"Teddy", -1.2, 0}, {"Glove", 0.3, 0.2}, {"Yoyo", 1.3, -0.3}, {"Lunchbox", 0.9, 0.3}, {"Glove", -0.2, -0.3}}
for _, sp in ipairs(spots) do
	local src = Props:FindFirstChild(sp[1])
	if src then
		local c = src:Clone(); c:PivotTo(CFrame.new(base.Position.X + sp[3], floorY, base.Position.Z + sp[2]) * CFrame.Angles(math.rad(-70), math.rad(math.random(0, 360)), 0)); c.Parent = inside
	end
end
return table.concat(out, "\n")
