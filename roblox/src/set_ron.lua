-- "Ready or Not" set: OAK park corner (Set.OakPark) around (215, 0.5, -100). Run in Edit (idempotent).
-- Needs workspace["old oak tree"] and workspace["Tube Slide"] (Creator Store, scripts removed) OR an existing Set.OakPark.
-- Layout (studs): oak trunk (215,-128) north; lawn z -126..-75; tube slide (192,-108); fence + gate z=-70 (gap x 212..222);
-- poster board (232,-68); bench (240,-95); lamps (200,-78) (232,-78).  Props: ShoeRow6 / ShoeRow7 in ServerStorage.Props.
local Set = workspace.Set
local GY = 0.5
local V3 = Vector3.new
local out = {}

local keepOak = workspace:FindFirstChild("old oak tree") or (Set:FindFirstChild("OakPark") and Set.OakPark:FindFirstChild("Oak"))
local keepSlide = workspace:FindFirstChild("Tube Slide") or (Set:FindFirstChild("OakPark") and Set.OakPark:FindFirstChild("Slide"))
assert(keepOak and keepSlide, "oak / slide missing")
local M = Set:FindFirstChild("OakPark") or Instance.new("Model")
for _, c in ipairs(M:GetChildren()) do if c ~= keepOak and c ~= keepSlide then c:Destroy() end end
M.Name = "OakPark"; M.Parent = Set
keepOak.Name = "Oak"; keepOak.Parent = M
keepSlide.Name = "Slide"; keepSlide.Parent = M

local function part(name, size, cf, color, mat, parent)
	local p = Instance.new("Part"); p.Name = name; p.Anchored = true; p.Size = size; p.CFrame = cf
	p.Color = color; p.Material = mat or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent or M; return p
end
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local function drop(p) p.CanCollide = false; p.CanQuery = false; p.CastShadow = false; return p end

------------------------------------------------------------ oak (trunk base on the ground at (215, -128))
do
	local trunk = keepOak:FindFirstChild("Trunk", true) or keepOak:FindFirstChildWhichIsA("BasePart", true)
	keepOak:ScaleTo(1.35)
	local base = V3(trunk.Position.X, trunk.Position.Y - trunk.Size.Y / 2, trunk.Position.Z)
	keepOak:PivotTo(keepOak:GetPivot() + (V3(215, GY, -128) - base))
	for _, d in ipairs(keepOak:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true end end
	out[#out + 1] = "oak trunk " .. tostring(trunk.Size)
end
-- the "door" in the shade: dark disc on the trunk's lawn side, plus the pool of shade under the canopy (the cutscene fades both)
local door = drop(part("ShadeDoor", V3(0.3, 6.4, 4.6), CFrame.new(215, GY + 3.2, -125.0) * CFrame.Angles(0, math.rad(90), 0), rgb(5, 4, 8), Enum.Material.SmoothPlastic))
door.Shape = Enum.PartType.Cylinder; door.Transparency = 1 -- cylinder axis X, turned to face +Z
local pool = drop(part("ShadePool", V3(0.1, 40, 40), CFrame.new(215, GY + 0.06, -118) * CFrame.Angles(0, 0, math.rad(90)), rgb(0, 0, 0), Enum.Material.SmoothPlastic))
pool.Shape = Enum.PartType.Cylinder; pool.Transparency = 0.82

------------------------------------------------------------ slide (tube slide scaled up so a kid hides at its mouth)
do
	keepSlide:ScaleTo(1.7)
	local cf, sz = keepSlide:GetBoundingBox()
	keepSlide:PivotTo(keepSlide:GetPivot() + (V3(192, GY + sz.Y / 2, -108) - cf.Position))
	for _, d in ipairs(keepSlide:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true end end
	local sand = drop(part("SandPit", V3(18, 0.15, 18), CFrame.new(192, GY + 0.05, -108), rgb(214, 190, 140), Enum.Material.Sand))
end

------------------------------------------------------------ path, fence, gate
local PATH = rgb(176, 172, 164)
part("Path", V3(4.5, 0.2, 52), CFrame.new(217, GY + 0.08, -98), PATH, Enum.Material.Cobblestone)
part("StreetWalk", V3(70, 0.2, 5), CFrame.new(217, GY + 0.08, -63), rgb(190, 188, 182), Enum.Material.Concrete)
local WOOD = rgb(236, 232, 222)
local function fence(x0, z0, x1, z1)
	local n = math.max(2, math.floor((V3(x1, 0, z1) - V3(x0, 0, z0)).Magnitude / 1.1))
	local dir = (V3(x1, 0, z1) - V3(x0, 0, z0))
	local ang = math.atan2(dir.X, dir.Z)
	for i = 0, n do
		local a = V3(x0, 0, z0):Lerp(V3(x1, 0, z1), i / n)
		part("Picket", V3(0.5, 3.4, 0.18), CFrame.new(a.X, GY + 1.7, a.Z) * CFrame.Angles(0, ang, 0), WOOD, Enum.Material.WoodPlanks)
	end
	for _, y in ipairs({1.0, 2.5}) do
		local mid = V3((x0 + x1) / 2, 0, (z0 + z1) / 2)
		part("Rail", V3(0.25, 0.3, dir.Magnitude), CFrame.new(mid.X, GY + y, mid.Z) * CFrame.Angles(0, ang, 0), WOOD, Enum.Material.WoodPlanks)
	end
end
fence(184, -70, 211, -70); fence(223, -70, 250, -70)
fence(184, -70, 184, -130); fence(250, -70, 250, -130)
for _, x in ipairs({211, 223}) do
	part("GatePost", V3(1.3, 6.2, 1.3), CFrame.new(x, GY + 3.1, -70), rgb(70, 52, 40), Enum.Material.Wood)
end
local arch = part("GateArch", V3(13.4, 1.8, 0.6), CFrame.new(217, GY + 6.6, -70), rgb(70, 52, 40), Enum.Material.Wood)
local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Front; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 60; sg.Parent = arch
local tl = Instance.new("TextLabel"); tl.Size = UDim2.fromScale(1, 1); tl.BackgroundTransparency = 1; tl.TextScaled = true; tl.Text = "BIRCH STREET PARK"
tl.Font = Enum.Font.GothamBlack; tl.TextColor3 = rgb(240, 226, 190); tl.Parent = sg
local sg2 = sg:Clone(); sg2.Face = Enum.NormalId.Back; sg2.Parent = arch

------------------------------------------------------------ poster board (19 old posters + Mia's, both sides)
local board = part("PosterBoard", V3(10.4, 6.6, 0.5), CFrame.new(232, GY + 4.7, -68.3), rgb(112, 84, 58), Enum.Material.WoodPlanks)
for _, dx in ipairs({-4.6, 4.6}) do part("BoardPost", V3(0.6, 4.6, 0.6), CFrame.new(232 + dx, GY + 2.3, -68.3), rgb(70, 52, 40), Enum.Material.Wood) end
local function poster(parent, cf, w, h, tint, name, lines, mia)
	local p = part(name, V3(w, h, 0.06), cf, tint, Enum.Material.SmoothPlastic, parent)
	for _, face in ipairs({Enum.NormalId.Front, Enum.NormalId.Back}) do
		local g = Instance.new("SurfaceGui"); g.Face = face; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud = 90; g.Parent = p
		local function lab(txt, y, hh, col)
			local t = Instance.new("TextLabel"); t.BackgroundTransparency = 1; t.Size = UDim2.fromScale(0.92, hh); t.Position = UDim2.fromScale(0.04, y)
			t.TextScaled = true; t.Text = txt; t.Font = Enum.Font.GothamBlack; t.TextColor3 = col or rgb(30, 24, 24); t.Parent = g
		end
		lab(lines[1], 0.03, 0.17, rgb(150, 20, 20))
		if mia then
			local function box(sz, pos, col, round)
				local f = Instance.new("Frame"); f.Size = sz; f.Position = pos; f.BackgroundColor3 = col; f.BorderSizePixel = 0; f.Parent = g
				if round then local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(round, 0); c.Parent = f end
				return f
			end
			box(UDim2.fromScale(0.5, 0.34), UDim2.fromScale(0.25, 0.46), rgb(236, 120, 168), 0.12)         -- pink raincoat
			box(UDim2.fromScale(0.3, 0.2), UDim2.fromScale(0.35, 0.25), rgb(238, 200, 170), 0.5)          -- head
			box(UDim2.fromScale(0.34, 0.07), UDim2.fromScale(0.33, 0.22), rgb(70, 44, 28), 0.4)            -- hair
			for k = 0, 2 do box(UDim2.fromScale(0.06, 0.04), UDim2.fromScale(0.47, 0.5 + k * 0.07), k == 0 and rgb(40, 30, 40) or rgb(250, 230, 240), 0.5) end -- top button is a dark hole
			lab(lines[2], 0.82, 0.1); lab(lines[3], 0.91, 0.07, rgb(90, 20, 20))
		else
			lab(lines[2], 0.45, 0.2); lab(lines[3], 0.72, 0.14, rgb(90, 80, 70))
		end
	end
	return p
end
local rng = Random.new(1987)
local years = {1987, 1988, 1991, 1993, 1994, 1997, 1998, 2001, 2003, 2005, 2008, 2011, 2012, 2014, 2016, 2018, 2020, 2022, 2023}
local k = 0
for row = 0, 3 do
	for col = 0, 4 do
		k += 1
		if k <= 19 then
			local cx = 232 + (col - 2) * 1.8 - 0.9
			local cy = GY + 6.9 - row * 1.35
			local tint = Color3.fromHSV(0.12, rng:NextNumber(0.05, 0.22), rng:NextNumber(0.78, 0.95))
			local cf = CFrame.new(cx, cy, -68.65) * CFrame.Angles(0, 0, math.rad(rng:NextNumber(-6, 6)))
			poster(M, cf, 1.5, 1.2, tint, "OldPoster" .. k, {"MISSING", "KID " .. k, tostring(years[k])}, false)
		end
	end
end
local mia = poster(M, CFrame.new(232, GY + 4.6, -68.7), 3.6, 4.4, rgb(248, 244, 230), "PosterMia", {"MISSING", "MIA, AGE 6", "pink raincoat"}, true)
mia.CFrame = mia.CFrame * CFrame.Angles(0, 0, math.rad(-2))

------------------------------------------------------------ dressing: bench, lamps, trees, flowers
local bench = Set.Bench:Clone(); bench.Name = "OakBench"; bench.Parent = M; bench:PivotTo(CFrame.new(243, GY + 1.5, -95) * CFrame.Angles(0, math.rad(-90), 0))
for i, x in ipairs({200, 234}) do
	local l = Set.Lamp:Clone(); l.Name = "OakLamp" .. i; l.Parent = M
	local cf, sz = l:GetBoundingBox(); l:PivotTo(l:GetPivot() + (V3(x, GY + sz.Y / 2, -78) - cf.Position))
end
local TREES = {{Set.Tree, 150, -135}, {Set.Tree2, 160, -80}, {Set.Tree, 190, -165}, {Set.Tree2, 240, -170}, {Set.Tree, 280, -140}, {Set.Tree2, 285, -95}, {Set.Tree, 275, -50}, {Set.Tree2, 170, -35}}
for i, t in ipairs(TREES) do
	local c = t[1]:Clone(); c.Name = "OakTree" .. i; c.Parent = M
	local cf, sz = c:GetBoundingBox(); c:PivotTo(c:GetPivot() + (V3(t[2], GY + sz.Y / 2, t[3]) - cf.Position))
end
local FB = game.ServerStorage:FindFirstChild("FlowerBushes")
if FB then
	for i, x in ipairs({196, 238}) do
		local f = FB:Clone(); f.Name = "OakFlowers" .. i; f.Parent = M
		local ok, cf, sz = pcall(function() return f:GetBoundingBox() end)
		if ok then f:PivotTo(f:GetPivot() + (V3(x, GY + sz.Y / 2, -73.5) - cf.Position)) end
	end
end

------------------------------------------------------------ props: rows of shoes at the oak (6 pairs, or 7 with the grey Extra pair)
local Props = game.ServerStorage.Props
for _, n in ipairs({"ShoeRow6", "ShoeRow7"}) do local o = Props:FindFirstChild(n); if o then o:Destroy() end end
local SHOE = {rgb(220, 50, 50), rgb(50, 110, 220), rgb(240, 200, 40), rgb(60, 170, 90), rgb(240, 240, 240), rgb(230, 130, 40), rgb(110, 110, 118)}
local function shoeRow(name, n)
	local m = Instance.new("Model"); m.Name = name
	local root = part("Root", V3(0.2, 0.2, 0.2), CFrame.new(), rgb(0, 0, 0), nil, m); root.Transparency = 1; root.CanCollide = false
	for i = 1, n do
		local x = (i - (n + 1) / 2) * 1.7
		for _, s in ipairs({-0.38, 0.38}) do
			local sh = part("Shoe", V3(0.62, 0.5, 1.3), CFrame.new(x + s, 0.25, 0), SHOE[i], Enum.Material.SmoothPlastic, m)
			part("Sole", V3(0.66, 0.14, 1.34), CFrame.new(x + s, 0.07, 0), rgb(245, 245, 245), Enum.Material.SmoothPlastic, m)
		end
	end
	for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true; d.CanCollide = false end end
	m.PrimaryPart = root; m.Parent = Props
end
shoeRow("ShoeRow6", 6); shoeRow("ShoeRow7", 7)

out[#out + 1] = "OakPark built: " .. #M:GetDescendants() .. " descendants"
return table.concat(out, "\n")
