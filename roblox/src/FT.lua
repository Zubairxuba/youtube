-- "The Family Tree" set pieces (ReplicatedStorage.FT) on Birch Street (MN). Build once in Edit: require(FT).build().
-- Street-local coords as MN.R(x, z). Sam's house = HouseC x 22 (porch top y 1.8, z 28..34, blue door), Juno's = HouseB x -26 (stoop top 1.4),
-- the Parkers = HouseA x -50, Rosie's Diner = HouseF x -14 on the far side (facade z -34, faces +z).
-- Pieces: Sam's family tree (bare trunk + leaf clumps that can thin out), falling leaves, the porch count board, the Parkers' bare tree and
-- four chairs, the diner sign + CLOSED, props Plate / Fork / Cake, and hidden FM_* focus marks (one for EVERY insert, standing-clear).
local MN = require(game:GetService("ReplicatedStorage"):WaitForChild("MN"))
local RunService = game:GetService("RunService")
local V3, C3 = Vector3.new, Color3.fromRGB
local FT = {}
local WHITE = C3(250, 246, 238)
local TREE = {x = 36.5, z = 28.6}          -- Sam's family tree, right of the porch
local LEAF_COLS = {C3(232, 186, 52), C3(196, 204, 66), C3(226, 126, 46), C3(150, 182, 62)}
local GROUNDY = 1.12

local function part(parent, name, size, cf, color, mat, shape)
	local p = Instance.new("Part")
	p.Name = name; p.Anchored = true; p.CanCollide = false; p.CastShadow = false; p.Size = size; p.CFrame = cf
	p.Color = color; p.Material = mat or Enum.Material.SmoothPlastic; p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = parent
	return p
end
local function label(p, face, text, color, font, ppu)
	local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = ppu or 60; sg.Parent = p
	local tl = Instance.new("TextLabel"); tl.Size = UDim2.fromScale(0.94, 0.94); tl.Position = UDim2.fromScale(0.03, 0.03); tl.BackgroundTransparency = 1; tl.TextScaled = true
	tl.Font = font or Enum.Font.GothamBlack; tl.TextColor3 = color or C3(30, 30, 40); tl.Text = text; tl.Parent = sg
	return tl
end
local function W(x, y, z) local r = MN.R(x, z); return V3(r.X, y, r.Z) end
function FT.W(x, y, z) return W(x, y, z) end
local function folder() local s = workspace:FindFirstChild("Set") or Instance.new("Folder", workspace); s.Name = "Set"; return s end
function FT.model() return workspace.Set:FindFirstChild("FT") end
local function mark(m, name, x, y, z, w, h, d)
	local mm = Instance.new("Model"); mm.Name = name
	local p = part(mm, "P", V3(w, h, d), CFrame.new(W(x, y, z)), WHITE); p.Transparency = 1; p.CanQuery = false
	mm.PrimaryPart = p; mm.Parent = m
	return mm
end

local function place(propName, name, cf)
	local old = workspace.FX:FindFirstChild(name); if old then old:Destroy() end
	local e = game.ServerStorage.Props[propName]:Clone(); e.Name = name
	e:PivotTo(cf); e.Parent = workspace.FX
	for _, p in ipairs(e:GetDescendants()) do if p:IsA("BasePart") then p.Anchored = true end end
	return e
end
---------------------------------------------------------------------------------------------------------- leaves
local FLAT = CFrame.Angles(math.rad(90), 0, 0)   -- the leaf mesh stands upright (thin along z); FLAT lays it on the ground
-- a real leaf shape (generate_mesh, ServerStorage.Scenery.Leaf). color = nil keeps the red-orange texture, else a flat tint.
local function leaf(parent, cf, scale, color)
	local src = game:GetService("ServerStorage").Scenery.Leaf
	local p = src:Clone(); p.Name = "Leaf"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CastShadow = false
	p.Size = src.Size * (1.15 * scale / src.Size.X) * V3(1, 1, 1)
	if color then p.TextureID = ""; p.Color = color; p.Material = Enum.Material.SmoothPlastic end
	p.CFrame = cf; p.Parent = parent
	return p
end
local function tint(rng) local i = rng:NextInteger(1, 6); return i <= 3 and LEAF_COLS[i] or nil end   -- half textured, half yellow / olive / orange

-- falling leaves from a canopy: center (local x, z), starting heights lo..hi, `rate` per second for dur seconds. They stay where they land.
function FT.rain(dur, rate, x, z, spread, lo, hi, scale)
	local rng = Random.new(math.floor(x * 31 + z * 17 + rate * 7))
	local t0, acc, falling = os.clock(), 0, {}
	local c; c = RunService.Heartbeat:Connect(function(dt)
		local t = os.clock() - t0
		if t < dur then
			acc += dt * rate
			while acc >= 1 do
				acc -= 1
				local start = W(x + rng:NextNumber(-spread, spread), rng:NextNumber(lo, hi), z + rng:NextNumber(-spread * 0.7, spread * 0.7))
				local p = leaf(workspace.FX, CFrame.new(start), (scale or 1) * rng:NextNumber(0.8, 1.25), tint(rng))
				falling[p] = {s = start, t = t, v = rng:NextNumber(2.6, 4.4), ph = rng:NextNumber(0, 6.3)}
			end
		end
		local live = false
		for p, f in pairs(falling) do
			local a = t - f.t
			local y = f.s.Y - f.v * a
			if not p.Parent then falling[p] = nil
			elseif y <= GROUNDY then p.CFrame = CFrame.new(p.Position.X, GROUNDY, p.Position.Z) * CFrame.Angles(0, f.ph, 0) * FLAT; falling[p] = nil
			else
				live = true
				p.CFrame = CFrame.new(f.s.X + math.sin(a * 3 + f.ph) * 0.8, y, f.s.Z + math.cos(a * 2.3 + f.ph) * 0.5) * CFrame.Angles(math.sin(a * 5 + f.ph) * 0.9, a * 2 + f.ph, math.cos(a * 4 + f.ph) * 0.7)
			end
		end
		if t >= dur and not live then c:Disconnect() end
	end)
end

-- leaves already lying on the ground (for ground inserts)
function FT.scatter(n, x, z, r, y)
	local rng = Random.new(math.floor(n + x * 13 + z))
	for i = 1, n do
		local a, d = rng:NextNumber(0, 6.28), math.sqrt(rng:NextNumber()) * r
		leaf(workspace.FX, CFrame.new(W(x + math.cos(a) * d, (y or GROUNDY) + i * 0.002, z + math.sin(a) * d * 0.7)) * CFrame.Angles(0, rng:NextNumber(0, 6.28), rng:NextNumber(-0.15, 0.15)) * FLAT, rng:NextNumber(0.9, 1.35), tint(rng))
	end
end

-- "The last leaf stopped halfway down. It hung there. Then it floated back up."  Model FX.LastLeaf (insert focus)
function FT.lastLeaf(fall, hang, rise, x, z)
	x, z = x or 33.2, z or 25.4
	local old = workspace.FX:FindFirstChild("LastLeaf"); if old then old:Destroy() end
	local m = Instance.new("Model"); m.Name = "LastLeaf"
	local p = leaf(m, CFrame.new(W(x, 9.4, z)), 1.6); m.PrimaryPart = p; m.Parent = workspace.FX
	local t0 = os.clock()
	local c; c = RunService.Heartbeat:Connect(function()
		local t = os.clock() - t0
		local y
		if t < fall then local u = t / fall; y = 9.4 - 4.6 * (1 - (1 - u) ^ 2)
		elseif t < fall + hang then y = 4.8 + math.sin(t * 5) * 0.08
		else local u = math.min(1, (t - fall - hang) / rise); y = 4.8 + 4.6 * u * u end
		if not p.Parent then c:Disconnect() return end
		p.CFrame = CFrame.new(W(x + math.sin(t * 2.4) * 0.25, y, z)) * CFrame.Angles(math.sin(t * 3) * 0.3, math.sin(t * 2.2) * 0.9, math.sin(t * 1.7) * 0.5)
		if t > fall + hang + rise then c:Disconnect() end
	end)
	return m
end

---------------------------------------------------------------------------------------------------------- the family tree canopy
local function clumps() return FT.model().FamilyTree.Clumps:GetChildren() end
-- fraction 0..1 of the leaf clumps shown (0 = bare); grow = seconds to swell in the newly shown ones
function FT.canopy(f, grow)
	local list = clumps()
	local n = math.floor(f * #list + 0.5)
	for _, c in ipairs(list) do
		local on = c:GetAttribute("Order") <= n
		local was = c.Transparency < 0.5
		c.Transparency = on and 0 or 1; c.CanQuery = on
		local full = c:GetAttribute("Full")
		if on and not was and grow then
			c.Size = full * 0.1
			game:GetService("TweenService"):Create(c, TweenInfo.new(grow, Enum.EasingStyle.Back), {Size = full}):Play()
		else c.Size = full end
	end
end
-- clumps disappear one by one from fraction a down to b over dur seconds
function FT.shed(a, b, dur)
	FT.canopy(a)
	local t0 = os.clock()
	local c; c = RunService.Heartbeat:Connect(function()
		local u = math.min(1, (os.clock() - t0) / dur)
		FT.canopy(a + (b - a) * u)
		if u >= 1 then c:Disconnect() end
	end)
end
-- n single leaves still clinging to the bare branches
function FT.clinging(n)
	local spots = {{-2.6, 8.8, -2.6}, {2.2, 10.2, -2.2}, {0.2, 11.6, -1.4}}
	for i = 1, n do local s = spots[i]; leaf(workspace.FX, CFrame.new(W(TREE.x + s[1], s[2], TREE.z + s[3])) * CFrame.Angles(0, 0, math.rad(25 * i - 40)), 1.4) end
end

-- n new single leaves swelling on the branches over dur seconds
function FT.sprout(n, dur)
	local spots = {{-2.4, 8.6, -4.6}, {2.4, 10.0, -4.4}, {0.0, 11.8, -4.0}}
	for i = 1, n do
		local s = spots[i]
		local p = leaf(workspace.FX, CFrame.new(W(TREE.x + s[1], s[2], TREE.z + s[3])) * CFrame.Angles(0, 0, math.rad(25 * i - 40)), 2.8, C3(130, 224, 60))
		local full = p.Size; p.Size = full * 0.05
		task.delay((i - 1) * (dur or 1) / n, function() if p.Parent then game:GetService("TweenService"):Create(p, TweenInfo.new(0.5, Enum.EasingStyle.Back), {Size = full}):Play() end end)
	end
end

-- a prop kept upright in front of an actor (two-hand carry): follows the root every frame until the prop is removed
function FT.carry(propName, who, offset)
	local r = workspace.Cast[who].HumanoidRootPart
	local cf = offset or CFrame.new(0, -1.45, -1.75)   -- at the waist: higher and the candles hide the face
	local function at() local p = r.CFrame * cf; return CFrame.new(p.Position) end
	local e = place(propName, "Carry_" .. who, at())
	local c; c = RunService.Heartbeat:Connect(function()
		if not e.Parent then c:Disconnect() return end
		e:PivotTo(at())
	end)
	return e
end

-- a dab of frosting on a nose (removed with the rest of FX at the next shot setup)
function FT.frosting(who)
	local h = workspace.Cast[who]:FindFirstChild("ClassicHead"); if not h then return end
	local p = part(workspace.FX, "Frosting", V3(0.26, 0.22, 0.2), h.CFrame * CFrame.new(0, -0.08, -h.Size.Z * 0.66), C3(255, 250, 244), nil, Enum.PartType.Ball)
	local c; c = RunService.Heartbeat:Connect(function()
		if not p.Parent then c:Disconnect() return end
		p.CFrame = h.CFrame * CFrame.new(0, -0.08, -h.Size.Z * 0.66)
	end)
end

---------------------------------------------------------------------------------------------------------- porch count board, ghost, plates
local HAND = Enum.Font.PatrickHand
function FT.board(text, note)
	local b = FT.model().CountBoard
	b.Slate.Gui.Text.Text = text
	b.Slate.Gui.Note.Text = note or ""
end
-- see-through actor (Play only; a = 0 restores every part to what it was)
function FT.ghost(name, a)
	local m = workspace.Cast:FindFirstChild(name); if not m then return end
	for _, d in ipairs(m:GetDescendants()) do
		if (d:IsA("BasePart") or d:IsA("Decal")) and d.Name ~= "HumanoidRootPart" then
			local keep = d:GetAttribute("G0")
			if keep == nil then keep = d.Transparency; d:SetAttribute("G0", keep) end
			d.Transparency = math.max(keep, a)
		end
	end
end
-- "step" = on Sam's porch step; "juno" = on Juno's stoop; "knees" = on a seated actor's knees
function FT.plate(where, who)
	if where == "knees" then
		local r = workspace.Cast[who].HumanoidRootPart
		return place("Plate", "KneePlate", r.CFrame * CFrame.new(0, -0.35, -1.5))
	end
	if where == "tacos" then return place("Tacos", "TacoPlate", CFrame.new(W(-24.4, 1.55, 31.4))) end
	if where == "juno" then return place("Plate", "JunoPlate", CFrame.new(W(-24.4, 1.55, 31.4))) end
	return place("Plate", "StepPlate", CFrame.new(W(19.4, 1.52, 27.6)))
end

function FT.reset()
	local street = workspace.Set.Street
	for _, d in ipairs(street:GetChildren()) do   -- the family tree replaces TreeB and LampB; two fence runs would hide the story props
		if d.Name == "TreeB" or d.Name:match("^Fence[AC]") or d.Name:match("^Lamp[AB]") then d.Transparency = 1; d.CanQuery = false end
	end
	for _, n in ipairs({"PorchRoof", "PorchPostL", "PorchPostR"}) do local p = street:FindFirstChild(n); if p then p.Transparency = 1; p.CanQuery = false end end   -- they blocked every seated shot
	FT.canopy(0.55); FT.board("LEAVES\n30")
	for _, n in ipairs({"Sam", "Juno", "Leo", "Mom"}) do FT.ghost(n, 0) end
end

---------------------------------------------------------------------------------------------------------- props (ServerStorage.Props)
local function propModel(name, build)
	local P = game:GetService("ServerStorage"):FindFirstChild("Props")
	local old = P:FindFirstChild(name); if old then old:Destroy() end
	local m = Instance.new("Model"); m.Name = name
	local handle = build(m)
	handle.Name = "Handle"; m.PrimaryPart = handle
	for _, p in ipairs(m:GetDescendants()) do
		if p:IsA("BasePart") and p ~= handle then p.Anchored = false; local w = Instance.new("WeldConstraint"); w.Part0 = handle; w.Part1 = p; w.Parent = p end
	end
	handle.Anchored = false
	m.Parent = P
	return m
end
local UP = CFrame.Angles(0, 0, math.rad(90))   -- a cylinder lying along x stood upright
local function disc(parent, name, d, h, pos, color, mat) return part(parent, name, V3(h, d, d), CFrame.new(pos) * UP, color, mat, Enum.PartType.Cylinder) end
function FT.props()
	propModel("Plate", function(m)
		local h = part(m, "H", V3(0.2, 0.2, 0.2), CFrame.new(0, 0, 0), WHITE); h.Transparency = 1
		disc(m, "China", 2.0, 0.12, V3(0, 0, 0), C3(252, 252, 250)); disc(m, "Rim", 1.5, 0.05, V3(0, 0.07, 0), C3(150, 190, 220)); disc(m, "Centre", 1.3, 0.05, V3(0, 0.09, 0), C3(252, 252, 250))
		part(m, "BreadA", V3(0.8, 0.16, 0.8), CFrame.new(0, 0.2, 0) * CFrame.Angles(0, 0.5, 0), C3(214, 164, 96))
		part(m, "Lettuce", V3(0.9, 0.1, 0.9), CFrame.new(0, 0.32, 0) * CFrame.Angles(0, 0.2, 0), C3(110, 176, 70))
		part(m, "BreadB", V3(0.8, 0.18, 0.8), CFrame.new(0, 0.45, 0) * CFrame.Angles(0, 0.65, 0), C3(226, 180, 110))
		return h
	end)
	propModel("Tacos", function(m)   -- two tacos on a plate: V-shaped shells with lettuce, tomato and cheese
		local h = part(m, "H", V3(0.2, 0.2, 0.2), CFrame.new(0, 0, 0), WHITE); h.Transparency = 1
		disc(m, "China", 2.4, 0.12, V3(0, 0, 0), C3(252, 252, 250))
		for _, dz in ipairs({-0.45, 0.45}) do
			for _, side in ipairs({-1, 1}) do   -- half-moon shell: an upright disc whose lower half is under the plate / inside the step
				part(m, "Shell", V3(0.09, 1.6, 1.6), CFrame.new(0, 0.1, dz + side * 0.22) * CFrame.Angles(side * 0.32, 0, 0) * CFrame.Angles(0, math.rad(90), 0), C3(240, 188, 66), nil, Enum.PartType.Cylinder)
			end
			for k = -2, 2 do
				part(m, "Lettuce", V3(0.26, 0.22, 0.26), CFrame.new(k * 0.24, 0.82 - math.abs(k) * 0.1, dz), C3(104, 170, 62), nil, Enum.PartType.Ball)
				if k % 2 == 0 then part(m, "Tomato", V3(0.18, 0.18, 0.18), CFrame.new(k * 0.24 + 0.1, 0.94 - math.abs(k) * 0.1, dz + 0.05), C3(210, 52, 40), nil, Enum.PartType.Ball) end
			end
		end
		return h
	end)
	propModel("Fork", function(m)
		local h = part(m, "H", V3(0.14, 0.14, 1.0), CFrame.new(0, 0, 0), C3(190, 194, 204), Enum.Material.Metal)
		part(m, "Neck", V3(0.4, 0.1, 0.16), CFrame.new(0, 0, -0.55), C3(190, 194, 204), Enum.Material.Metal)
		for _, dx in ipairs({-0.15, 0, 0.15}) do part(m, "Tine", V3(0.07, 0.08, 0.4), CFrame.new(dx, 0, -0.8), C3(200, 204, 214), Enum.Material.Metal) end
		return h
	end)
	propModel("Cake", function(m)   -- a birthday cake with exactly twelve candles
		local h = part(m, "H", V3(0.2, 0.2, 0.2), CFrame.new(0, 0, 0), WHITE); h.Transparency = 1
		disc(m, "Stand", 2.8, 0.14, V3(0, 0, 0), C3(230, 232, 240))
		disc(m, "Sponge", 2.3, 0.9, V3(0, 0.5, 0), C3(255, 150, 186))
		disc(m, "Icing", 2.4, 0.22, V3(0, 1.0, 0), C3(255, 248, 240))
		for i = 0, 11 do
			local a = i * math.pi / 6
			local x, z = math.cos(a) * 0.9, math.sin(a) * 0.9
			part(m, "Candle", V3(0.1, 0.55, 0.1), CFrame.new(x, 1.36, z), i % 2 == 0 and C3(70, 130, 220) or C3(250, 200, 60))
			part(m, "Flame", V3(0.17, 0.24, 0.17), CFrame.new(x, 1.76, z), C3(255, 176, 50), Enum.Material.Neon, Enum.PartType.Ball)
		end
		return h
	end)
end

---------------------------------------------------------------------------------------------------------- build
function FT.build()
	local set = folder()
	local old = set:FindFirstChild("FT"); if old then old:Destroy() end
	local m = Instance.new("Model"); m.Name = "FT"
	local scenery = game:GetService("ServerStorage"):FindFirstChild("Scenery")
	local function bare(parent, name, x, z, s)
		local p = scenery.Bare:Clone(); p.Name = name; p.Anchored = true; p.CanCollide = false; p.CastShadow = false
		p.Size = scenery.Bare.Size * s
		p.CFrame = CFrame.new(W(x, 0.9 + p.Size.Y / 2 - 0.15, z)); p.Parent = parent
		return p
	end
	-- Sam's family tree
	local tree = Instance.new("Model"); tree.Name = "FamilyTree"; tree.Parent = m
	tree.PrimaryPart = bare(tree, "Trunk", TREE.x, TREE.z, 1.05)
	local cl = Instance.new("Folder"); cl.Name = "Clumps"; cl.Parent = tree
	local N = 30
	for i = 0, N - 1 do   -- golden-spiral dome of leaf clumps around the branch tips
		local u = (i + 0.5) / N
		local ring, a = math.sqrt(1 - (u * 1.25 - 0.4) ^ 2), i * 2.39996
		local b = scenery.Bush:Clone(); b.Name = "Clump"; b.Anchored = true; b.CanCollide = false; b.CastShadow = false
		b.Size = scenery.Bush.Size * (1.05 + (i % 3) * 0.14)
		b.CFrame = CFrame.new(W(TREE.x + math.cos(a) * ring * 4.8, 7.4 + u * 6.2, TREE.z + math.sin(a) * ring * 4.2)) * CFrame.Angles(0, a, 0)
		b:SetAttribute("Order", (i * 11) % N + 1); b:SetAttribute("Full", b.Size)
		b.Parent = cl
	end
	mark(m, "FM_Tree", TREE.x, 10.0, TREE.z - 4.5, 7, 5.5, 0.3)
	mark(m, "FM_Ground", 33.5, 1.4, 23.6, 4.0, 0.6, 2.6)
	mark(m, "FM_JunoTree", -38, 8.6, 24.0, 7, 6, 0.3)   -- Juno's tree is the street's TreeA
	-- the count board: a chalkboard on two legs just left of Sam's porch
	local board = Instance.new("Model"); board.Name = "CountBoard"
	local frame = part(board, "Frame", V3(3.0, 2.7, 0.18), CFrame.new(W(14.6, 4.7, 27.72)), C3(150, 104, 66), Enum.Material.Wood)
	local slate = part(board, "Slate", V3(2.7, 2.4, 0.1), CFrame.new(W(14.6, 4.7, 27.58)), C3(40, 58, 52))
	local sg = Instance.new("SurfaceGui"); sg.Name = "Gui"; sg.Face = Enum.NormalId.Front; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 110; sg.Parent = slate
	local function line(name, y, h, color)
		local t = Instance.new("TextLabel"); t.Name = name; t.Position = UDim2.fromScale(0.04, y); t.Size = UDim2.fromScale(0.92, h)
		t.BackgroundTransparency = 1; t.TextScaled = true; t.Font = HAND; t.TextColor3 = color; t.Parent = sg
	end
	line("Text", 0.03, 0.74, C3(246, 246, 238)); line("Note", 0.78, 0.2, C3(255, 186, 196))
	for _, lx in ipairs({13.5, 15.7}) do part(board, "Leg", V3(0.26, 2.6, 0.26), CFrame.new(W(lx, 2.2, 27.76)), C3(150, 104, 66), Enum.Material.Wood) end
	board.PrimaryPart = frame; board.Parent = m
	mark(m, "FM_Count", 14.6, 4.7, 27.5, 3.0, 2.7, 0.2)   -- NOT "FM_Board": the Menu truck already has that name (the camera aimed there)
	mark(m, "FM_Plate", 19.4, 1.75, 27.6, 2.2, 0.7, 2.0)
	mark(m, "FM_JunoPlate", -24.4, 1.8, 31.4, 2.2, 0.7, 2.0)
	-- the Parkers: a bare tree and a table set for four on their porch
	bare(m, "ParkersTree", -58.5, 28.0, 1.05)
	mark(m, "FM_Bare", -58.5, 7.2, 24.5, 10, 11, 0.3)
	local tx, tz = -50, 29.2
	disc(m, "Table", 3.4, 0.22, W(tx, 3.2, tz), C3(176, 124, 82), Enum.Material.Wood); disc(m, "TableLeg", 0.4, 2.2, W(tx, 2.0, tz), C3(130, 90, 60), Enum.Material.Wood)
	for _, c in ipairs({{-2.7, 0}, {2.7, 0}, {0, -2.5}, {0, 2.5}}) do
		local dx, dz = c[1], c[2]
		part(m, "ChairSeat", V3(1.7, 0.22, 1.7), CFrame.new(W(tx + dx, 2.5, tz + dz)), WHITE)
		local bx, bz = tx + dx * 1.3, tz + dz * 1.3
		part(m, "ChairBack", V3(dx ~= 0 and 0.22 or 1.7, 2.1, dx ~= 0 and 1.7 or 0.22), CFrame.new(W(bx, 3.6, bz)), WHITE)
		for _, lx in ipairs({-0.65, 0.65}) do for _, lz in ipairs({-0.65, 0.65}) do part(m, "ChairLeg", V3(0.2, 1.6, 0.2), CFrame.new(W(tx + dx + lx, 1.7, tz + dz + lz)), WHITE) end end
		disc(m, "TablePlate", 0.85, 0.08, W(tx + dx * 0.4, 3.38, tz + dz * 0.4), C3(252, 252, 250))
	end
	mark(m, "FM_Chairs", tx, 3.4, tz - 2.8, 7.4, 3.6, 0.3)
	-- Rosie's Diner (the brick house across the street, facade z -34 facing +z)
	local sign = part(m, "DinerSign", V3(13.5, 2.6, 0.3), CFrame.new(W(-14, 12.1, -33.2)), C3(252, 240, 214))
	part(m, "DinerFrame", V3(14.1, 3.1, 0.2), CFrame.new(W(-14, 12.1, -33.38)), C3(196, 44, 52))
	label(sign, Enum.NormalId.Back, "ROSIE'S DINER", C3(196, 36, 46), Enum.Font.LuckiestGuy, 50)
	local closed = part(m, "ClosedSign", V3(3.9, 1.7, 0.16), CFrame.new(W(-14, 5.2, -33.1)) * CFrame.Angles(0, 0, math.rad(-5)), C3(206, 34, 42))
	label(closed, Enum.NormalId.Back, "CLOSED", WHITE, nil, 60)
	local since = part(m, "SincePaper", V3(3.0, 1.0, 0.1), CFrame.new(W(-14, 3.5, -33.1)) * CFrame.Angles(0, 0, math.rad(3)), WHITE)
	label(since, Enum.NormalId.Back, "SINCE MONDAY", C3(40, 40, 50), nil, 60)
	mark(m, "FM_Diner", -14, 12.1, -32.9, 14, 3.2, 0.3)
	mark(m, "FM_Closed", -14, 4.4, -32.9, 4.4, 3.2, 0.3)
	m.Parent = set
	for _, mk in ipairs(m:GetChildren()) do   -- inserts find marks by name across all of workspace.Set: every name must be unique
		if mk.Name:match("^FM_") then
			for _, d in ipairs(set:GetDescendants()) do assert(d == mk or d.Name ~= mk.Name, "duplicate focus mark " .. mk.Name .. " at " .. d:GetFullName()) end
		end
	end
	FT.props()
	FT.board("LEAVES\n30")
	return m
end

return FT
