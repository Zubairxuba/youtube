-- "The Lemonade Stand" set add-on (ReplicatedStorage.LM). Built once in Edit AFTER MN.build(): require(LM).build() adds Model "Stand" to workspace.Set.Street.
-- The stand sits right of the street centre: table (x 6..18, z -7), a yellow-striped awning high above, a sign board, a clothesline of tiny photos behind it
-- (posts x 4 and x 22, z -11, line y 8.4). Ms. Zest stands OUTSIDE at the right end of the table (no frame around her: window actors fail the camera).
-- LM.pin(i) hangs the next photo; LM.photos(n) shows the first n of the 40 slots; FM_Sign / FM_Line / FM_Cups / FM_Sandbox / FM_Newest are hidden focus marks.
local V3, C3 = Vector3.new, Color3.fromRGB
local MN = require(game:GetService("ReplicatedStorage"):WaitForChild("MN"))
local LM = {}
local FLOOR = 0.9
local function at(x, y, z) return MN.O + V3(x, y - MN.O.Y, z) end
function LM.R(x, z) return MN.R(x, z) end
local function part(parent, name, size, cf, color, mat, shape)
	local p = Instance.new("Part")
	p.Name = name; p.Anchored = true; p.CanCollide = false; p.CastShadow = false; p.Size = size; p.CFrame = cf
	p.Color = color; p.Material = mat or Enum.Material.SmoothPlastic; p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = parent
	return p
end
local function text(p, face, t, color, ppu)
	local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = ppu or 60; sg.Parent = p
	local tl = Instance.new("TextLabel"); tl.Size = UDim2.fromScale(1, 1); tl.BackgroundTransparency = 1; tl.TextScaled = true; tl.Font = Enum.Font.GothamBlack
	tl.TextColor3 = color or C3(40, 40, 50); tl.Text = t; tl.Parent = sg
	return tl
end

local YEL, WHITE, WOOD = C3(255, 214, 64), C3(252, 248, 238), C3(176, 128, 82)
local SLOTS = 42                       -- photo slots: two wires x 21
local PAST = {C3(255, 190, 170), C3(170, 214, 255), C3(190, 236, 180), C3(255, 226, 150), C3(226, 190, 244), C3(250, 170, 200)}

-- one tiny photo: white frame + coloured picture (+ simple drawn scene by kind)
local function photo(parent, name, cf, kind, col)
	local m = Instance.new("Model"); m.Name = name
	local fr = part(m, "Frame", V3(0.95, 1.25, 0.12), cf, WHITE)
	part(m, "Peg", V3(0.18, 0.4, 0.18), cf * CFrame.new(0, 0.7, 0), WOOD)
	local pic = part(m, "Pic", V3(0.78, 0.78, 0.1), cf * CFrame.new(0, 0.1, -0.06), col or PAST[1 + (#name % #PAST)])
	if kind == "sandbox" or kind == "pair" then   -- two little kids (+ a red shovel for the sandbox one) on sand
		pic.Color = C3(238, 214, 150)
		part(m, "KidA", V3(0.2, 0.28, 0.1), cf * CFrame.new(-0.17, 0.12, -0.13), C3(255, 214, 64)); part(m, "HeadA", V3(0.16, 0.16, 0.1), cf * CFrame.new(-0.17, 0.32, -0.13), C3(240, 200, 160), nil, Enum.PartType.Ball)
		part(m, "KidB", V3(0.2, 0.28, 0.1), cf * CFrame.new(0.17, 0.12, -0.13), C3(236, 130, 160)); part(m, "HeadB", V3(0.16, 0.16, 0.1), cf * CFrame.new(0.17, 0.32, -0.13), C3(120, 80, 60), nil, Enum.PartType.Ball)
		if kind == "sandbox" then part(m, "Shovel", V3(0.07, 0.4, 0.07), cf * CFrame.new(0, 0.05, -0.14) * CFrame.Angles(0, 0, math.rad(25)), C3(214, 36, 44)) end
	elseif kind == "boy" then   -- a happy boy with a red shovel (the newest photo)
		pic.Color = C3(170, 214, 255)
		part(m, "Body", V3(0.3, 0.36, 0.1), cf * CFrame.new(0, 0.0, -0.13), C3(255, 214, 64)); part(m, "Head", V3(0.24, 0.24, 0.1), cf * CFrame.new(0, 0.28, -0.13), C3(240, 200, 160), nil, Enum.PartType.Ball)
		part(m, "Hat", V3(0.28, 0.1, 0.1), cf * CFrame.new(0, 0.42, -0.13), C3(236, 140, 60))
		part(m, "Shovel", V3(0.07, 0.45, 0.07), cf * CFrame.new(0.27, 0.05, -0.14) * CFrame.Angles(0, 0, math.rad(-15)), C3(214, 36, 44))
	end
	m.PrimaryPart = fr
	m.Parent = parent
	return m
end

-- props in ServerStorage.Props: Cup (held), Bracelet (4 lettered beads for the close-up insert)
local function propModel(name, build)
	local P = game:GetService("ServerStorage"):FindFirstChild("Props")
	if not P then P = Instance.new("Folder"); P.Name = "Props"; P.Parent = game:GetService("ServerStorage") end
	local o = P:FindFirstChild(name); if o then o:Destroy() end
	local m = Instance.new("Model"); m.Name = name
	local handle = build(m); handle.Name = "Handle"; m.PrimaryPart = handle
	for _, p in ipairs(m:GetDescendants()) do
		if p:IsA("BasePart") and p ~= handle then p.Anchored = false; local w = Instance.new("WeldConstraint"); w.Part0 = handle; w.Part1 = p; w.Parent = p end
	end
	handle.Anchored = false; m.Parent = P
end
function LM.props()
	propModel("Cup", function(m)
		local h = part(m, "H", V3(1.5, 1.1, 1.1), CFrame.new(0, 0, 0), C3(250, 250, 250), Enum.Material.Glass, Enum.PartType.Cylinder); h.Orientation = Vector3.new(0, 0, 90); h.Transparency = 0.2
		local f = part(m, "Fill", V3(1.1, 0.95, 0.95), CFrame.new(0, -0.08, 0), C3(255, 226, 70), Enum.Material.Neon, Enum.PartType.Cylinder); f.Orientation = Vector3.new(0, 0, 90)
		part(m, "Straw", V3(0.1, 1.6, 0.1), CFrame.new(0.2, 0.7, 0), C3(236, 80, 110))
		return h
	end)
	propModel("Bracelet", function(m)
		local h = part(m, "H", V3(5.4, 0.12, 0.12), CFrame.new(0, 0, 0), C3(240, 220, 190))
		for i, ch in ipairs({"J", "U", "N", "O"}) do
			local cols = {C3(236, 80, 110), C3(80, 160, 236), C3(255, 200, 60), C3(110, 200, 120)}
			local b = part(m, "Bead" .. i, V3(1.2, 1.2, 1.2), CFrame.new(-2.0 + (i - 1) * 1.33, 0, 0), cols[i], nil, Enum.PartType.Ball)
			text(b, Enum.NormalId.Front, ch, C3(255, 255, 255), 100); text(b, Enum.NormalId.Back, ch, C3(255, 255, 255), 100)
		end
		return h
	end)
end

function LM.build()
	local street = workspace.Set.Street
	local old = street:FindFirstChild("Stand"); if old then old:Destroy() end
	local m = Instance.new("Model"); m.Name = "Stand"
	local function P(n, w, h, d, x, y, z, c, mat, solid) local p = part(m, n, V3(w, h, d), CFrame.new(at(x, y + h / 2, z)), c, mat); p.CanCollide = solid or false; return p end
	-- table; the cloth in front IS the sign: ONE CUP. ONE MEMORY.
	P("Table", 12, 0.4, 3.2, 12, FLOOR + 3.2, -7, WOOD, Enum.Material.Wood, true)
	P("LegL", 0.5, 3.2, 3.0, 6.5, FLOOR, -7, WOOD); P("LegR", 0.5, 3.2, 3.0, 17.5, FLOOR, -7, WOOD)
	local cloth = P("Cloth", 12.2, 2.9, 0.15, 12, FLOOR + 0.5, -5.35, C3(255, 238, 150))
	P("ClothTrim", 12.4, 0.3, 0.2, 12, FLOOR + 3.1, -5.3, YEL); P("ClothHem", 12.4, 0.3, 0.2, 12, FLOOR + 0.4, -5.3, YEL)
	text(cloth, Enum.NormalId.Back, "ONE CUP.  ONE MEMORY.", C3(214, 90, 20), 60)
	-- awning high above everyone's head (an actor under a low awning fails the camera)
	for i = 0, 7 do part(m, "Awn" .. i, V3(1.6, 0.35, 5.0), CFrame.new(at(5.8 + i * 1.6, FLOOR + 11.3, -7.6)) * CFrame.Angles(math.rad(-9), 0, 0), i % 2 == 0 and YEL or WHITE) end
	P("PostL", 0.5, 11.2, 0.5, 5.5, FLOOR, -9.4, WOOD); P("PostR", 0.5, 11.2, 0.5, 18.5, FLOOR, -9.4, WOOD)
	-- cups + pitcher + a lemon
	for i = 0, 4 do part(m, "Cup" .. i, V3(0.9, 1.2, 0.9), CFrame.new(at(7.5 + i * 1.3, FLOOR + 4.2, -6.6)), C3(255, 236, 120), Enum.Material.Glass, Enum.PartType.Cylinder).Orientation = Vector3.new(0, 0, 90) end
	part(m, "Pitcher", V3(1.8, 2.2, 1.8), CFrame.new(at(14.5, FLOOR + 4.5, -7)), C3(255, 226, 90), Enum.Material.Glass, Enum.PartType.Cylinder).Orientation = Vector3.new(0, 0, 90)
	part(m, "Lemon", V3(1, 0.8, 0.8), CFrame.new(at(16.6, FLOOR + 3.8, -6.4)), C3(250, 230, 60), nil, Enum.PartType.Ball)
	-- clothesline: two wires, 21 photos each (42 slots), peg on the wire
	for _, px in ipairs({3.6, 22.4}) do P("LinePost", 0.5, 10.4, 0.5, px, FLOOR, -11, WOOD) end
	local rows = {FLOOR + 9.1, FLOOR + 7.0}
	for _, wy in ipairs(rows) do part(m, "Wire", V3(19, 0.08, 0.08), CFrame.new(at(13, wy, -11)), C3(70, 70, 80)) end
	local ph = Instance.new("Folder"); ph.Name = "Photos"; ph.Parent = m
	for i = 1, SLOTS do
		local row, col = math.floor((i - 1) / 21), (i - 1) % 21
		local x = 4.6 + col * (16.8 / 20)
		local kind = (i == 8) and "sandbox" or (i == 42 and "pair" or nil)
		local p = photo(ph, "Ph" .. i, CFrame.new(at(x, rows[row + 1] - 0.85, -11.05)) * CFrame.Angles(0, math.pi, math.rad(((i * 37) % 9) - 4)), kind, PAST[1 + ((i * 5) % #PAST)])
		p:SetAttribute("Home", p:GetPivot())
	end
	local x42 = 4.6 + 20 * (16.8 / 20)
	local newest = photo(ph, "Newest", CFrame.new(at(x42, rows[2] - 0.85, -11.05)) * CFrame.Angles(0, math.pi, 0), "boy"); newest:SetAttribute("Home", newest:GetPivot())
	-- hidden focus marks for inserts
	local function mark(n, x, y, z, w, h, d)
		local mm = Instance.new("Model"); mm.Name = n
		local p = part(mm, "P", V3(w, h, d), CFrame.new(at(x, y, z)), WHITE); p.Transparency = 1; p.CanQuery = false
		mm.PrimaryPart = p; mm.Parent = street
	end
	mark("FM_Sign", 12, FLOOR + 2.0, -5.2, 11, 2.8, 0.3)
	mark("FM_Line", 13, FLOOR + 7.2, -11, 19, 4.6, 0.3)
	mark("FM_Cups", 11.5, FLOOR + 4.6, -6.6, 7, 2.2, 1.0)
	mark("FM_Sandbox", 4.6 + 7 * (16.8 / 20), rows[1] - 0.85, -11.0, 1.6, 1.8, 0.2)
	mark("FM_Newest", x42, rows[2] - 0.85, -11.0, 1.6, 1.8, 0.2)
	mark("FM_Pin", 4.6 + 12 * (16.8 / 20), rows[2] - 0.85, -11.0, 3.6, 2.0, 0.2)
	m.Parent = street
	LM.props()
	return m
end

-- hang photos 1..n (the rest are hidden); the Newest photo only when newest == true
function LM.photos(n, newest)
	local ph = workspace.Set.Street.Stand.Photos
	for i = 1, SLOTS do
		local p = ph["Ph" .. i]
		local on = i <= n
		for _, d in ipairs(p:GetDescendants()) do if d:IsA("BasePart") then d.Transparency = on and 0 or 1 end; if d:IsA("SurfaceGui") then d.Enabled = on end end
	end
	if newest then local p42 = ph.Ph42; for _, d in ipairs(p42:GetDescendants()) do if d:IsA("BasePart") then d.Transparency = 1 end; if d:IsA("SurfaceGui") then d.Enabled = false end end end
	local nw = ph.Newest
	for _, d in ipairs(nw:GetDescendants()) do if d:IsA("BasePart") then d.Transparency = newest and 0 or 1 end; if d:IsA("SurfaceGui") then d.Enabled = newest == true end end
end
-- pin photo i with a little pop (drops in from above)
function LM.pin(i)
	local p = workspace.Set.Street.Stand.Photos["Ph" .. i]
	local home = p:GetAttribute("Home")
	for _, d in ipairs(p:GetDescendants()) do if d:IsA("BasePart") then d.Transparency = 0 end; if d:IsA("SurfaceGui") then d.Enabled = true end end
	local t0 = os.clock()
	local c; c = game:GetService("RunService").Heartbeat:Connect(function()
		local u = math.clamp((os.clock() - t0) / 0.35, 0, 1)
		p:PivotTo(home * CFrame.new(0, (1 - u) * 2.5, 0) * CFrame.Angles(0, 0, (1 - u) * 0.6))
		if u >= 1 then p:PivotTo(home); c:Disconnect() end
	end)
end
-- the stand is only for the lemonade story: hide the ice cream trucks
function LM.reset() MN.truck(1, false); MN.truck(2, false) end

return LM
