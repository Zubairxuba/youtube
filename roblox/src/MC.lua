-- "Never Hold The Most Coins At Noon" props + runtime (ReplicatedStorage.MC; NOT in the Parts folder).
-- Build once in Edit AFTER CAL exists:  require(MC:Clone()).build()  -> workspace.Set.MC + ServerStorage.Props.MC_*.
-- Coordinates are CAL-local (CAL.W: y = studs above the square; camera side -z, screen-right = -x).
-- MC.setup() (server, Play only) runs at every line: hides the CAL pieces this story does not use and resets every MC prop.
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CAL = require(RS:WaitForChild("CAL"))
local MC = {}
local V3, C3, CF = Vector3.new, Color3.fromRGB, CFrame.new
local W = CAL.W

local GOLD, GOLD2, CREAM, WHITE = C3(255, 198, 44), C3(222, 158, 28), C3(250, 238, 208), C3(246, 246, 250)
local DARKRED, WOOD, DWOOD = C3(112, 22, 30), C3(150, 108, 70), C3(92, 62, 42)
MC.COIN = V3(-1.65, 0.47, 3.2)       -- where the loved coin rests on the basin floor (local; clear of the rim from above)
MC.WATER_Y = 1.35
MC.DOOR = {A = {-50, 0.1}, B = {-26, 0.1}, C = {22, 0.5}, D = {48, 0.1}}   -- house door x, stoop / porch top
local LEAF_Z, SHUT, OPEN = 31.35, 0, 102
-- 14 background people (clones of CAL extras): 8 behind the square, 6 on the flanks. With the 20 walkers and 6 heroes = 40.
local CROWD = {{-17, -22}, {-11, -23}, {-5, -24}, {-4, 25.5}, {-0.4, 23.5}, {3.2, 25.2}, {6.8, 23}, {10.2, 25.5},   -- clear of the porch (x 16.5+)
	{14.5, 9}, {16, 1.5}, {14.5, -6.5}, {-18, -8}, {-19, -14}, {-14.5, -19}}

local function part(parent, name, size, cf, color, mat, shape)
	local p = Instance.new("Part")
	p.Name = name; p.Anchored = true; p.CanCollide = false; p.Size = size; p.CFrame = cf; p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic; p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = parent
	return p
end
local function box(parent, name, w, h, d, x, y, z, color, mat) return part(parent, name, V3(w, h, d), CF(W(x, y, z)), color, mat) end
local function disc(parent, name, dia, thick, cf, color, mat)   -- a flat upright-axis cylinder
	return part(parent, name, V3(thick, dia, dia), cf * CFrame.Angles(0, 0, math.pi / 2), color, mat, Enum.PartType.Cylinder)
end
local function ghost(p) p.CanQuery = false; p.CastShadow = false; return p end
local function model(parent, name) local m = Instance.new("Model"); m.Name = name; m.Parent = parent; return m end
local function mark(parent, name, cf, size)
	local m = model(parent, name)
	local p = ghost(part(m, "P", size, cf, WHITE)); p.Transparency = 1
	m.PrimaryPart = p
	return m
end
local function gui(p, pps, li)
	local g = Instance.new("SurfaceGui"); g.Face = Enum.NormalId.Front; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = pps or 30; g.LightInfluence = li or 0.25; g.Parent = p
	return g
end
local function label(g, name, text, y, h, color)
	local t = Instance.new("TextLabel"); t.Name = name; t.BackgroundTransparency = 1; t.Position = UDim2.fromScale(0.04, y); t.Size = UDim2.fromScale(0.92, h)
	t.Text = text; t.TextColor3 = color; t.Font = Enum.Font.GothamBlack; t.TextScaled = true; t.Parent = g
	return t
end
local function coin(parent, name, cf, dia) return ghost(disc(parent, name, dia or 0.62, 0.13, cf, GOLD, Enum.Material.Metal)) end

------------------------------------------------------------------------------------------------ build (Edit)
local function fountain(m)
	local f = model(m, "Fountain")
	for i = 0, 23 do
		local a = i / 24 * math.pi * 2
		local at = CF(W(math.cos(a) * 3.5, 0.8, 4 + math.sin(a) * 3.5)) * CFrame.Angles(0, -a, 0)
		part(f, "Ring", V3(1.3, 1.6, 0.98), at, i % 2 == 0 and C3(164, 158, 150) or C3(148, 142, 136), Enum.Material.Cobblestone).CanCollide = true
		part(f, "Cap", V3(1.5, 0.2, 1.02), at * CF(0, 0.9, 0), C3(232, 228, 220), Enum.Material.Marble).CanCollide = true
	end
	ghost(disc(f, "Bottom", 6.0, 0.4, CF(W(0, 0.2, 4)), C3(132, 178, 196), Enum.Material.Slate))
	local w = ghost(disc(f, "Water", 5.9, 0.95, CF(W(0, 0.875, 4)), C3(70, 168, 235), Enum.Material.Glass)); w.Transparency = 0.72
	disc(f, "Column", 1.1, 3.2, CF(W(0, 2.0, 4)), C3(232, 228, 220), Enum.Material.Marble)
	disc(f, "Bowl", 3.0, 0.45, CF(W(0, 3.8, 4)), C3(232, 228, 220), Enum.Material.Marble)
	ghost(disc(f, "BowlWater", 2.6, 0.08, CF(W(0, 4.05, 4)), C3(90, 182, 240), Enum.Material.Glass)).Transparency = 0.25
	ghost(part(f, "Finial", V3(0.7, 0.7, 0.7), CF(W(0, 4.45, 4)), C3(232, 228, 220), Enum.Material.Marble, Enum.PartType.Ball))   -- not gold: it read as a coin
	local c = model(f, "BasinCoin")   -- rim + raised centre, flat colours: Metal read olive through the water
	c.PrimaryPart = coin(c, "Rim", CF(W(MC.COIN.X, MC.COIN.Y, MC.COIN.Z)), 1.05); c.PrimaryPart.Color = C3(216, 128, 0)
	coin(c, "Mid", CF(W(MC.COIN.X, MC.COIN.Y + 0.04, MC.COIN.Z)), 0.72).Color = C3(255, 208, 40)
	for _, p in ipairs(c:GetChildren()) do p.Material = Enum.Material.SmoothPlastic; p.Transparency = 1 end
	local s = ghost(part(f, "SplashAt", V3(0.2, 0.2, 0.2), CF(W(MC.COIN.X, MC.WATER_Y + 0.1, MC.COIN.Z)), WHITE)); s.Transparency = 1
	local e = Instance.new("ParticleEmitter"); e.Name = "E"; e.Rate = 0; e.Lifetime = NumberRange.new(0.35, 0.6); e.Speed = NumberRange.new(5, 9)
	e.SpreadAngle = Vector2.new(40, 40); e.Acceleration = V3(0, -30, 0); e.Size = NumberSequence.new(0.28, 0.05)
	e.Color = ColorSequence.new(C3(215, 242, 255)); e.LightInfluence = 0.3; e.Parent = s
	mark(m, "FM_MC_Basin", CF(W(-1.4, 1.9, 2.4)), V3(3.0, 2.4, 0.2))
	mark(m, "FM_MC_Coin", CF(W(MC.COIN.X, MC.COIN.Y + 0.1, MC.COIN.Z)), V3(1.4, 0.2, 1.4))
end

local function sign(m)
	local s = model(m, "Sign")
	for _, x in ipairs({-6.4, 6.4}) do box(s, "Post", 0.6, 18.4, 0.6, x, 9.2, 12.3, DWOOD, Enum.Material.Wood) end
	box(s, "Frame", 12.6, 6.0, 0.3, 0, 15.2, 12.15, GOLD2, Enum.Material.Metal)
	local b = box(s, "Board", 12, 5.4, 0.3, 0, 15.2, 11.95, DARKRED)
	local g = gui(b, 30, 0.15)
	label(g, "L1", "NEVER HOLD THE", 0.03, 0.3, CREAM)
	label(g, "L2", "MOST COINS", 0.34, 0.34, C3(255, 214, 80))
	label(g, "L3", "AT NOON", 0.69, 0.29, CREAM)
	local rear = box(s, "Rear", 12, 5.4, 0.1, 0, 15.2, 12.36, DARKRED)   -- door shots see the sign from behind: no blank board
	local rg = gui(rear, 30, 0.15); rg.Face = Enum.NormalId.Back
	for _, t in ipairs(g:GetChildren()) do t:Clone().Parent = rg end
	mark(m, "FM_MC_Sign", CF(W(0, 15.2, 11.7)), V3(12.4, 5.6, 0.1))
end

local function popBoard(m)
	local s = model(m, "PopBoard")
	for _, x in ipairs({-15.2, -9.8}) do box(s, "Post", 0.4, 3.0, 0.4, x, 1.5, 8.7, DWOOD, Enum.Material.Wood) end
	box(s, "Frame", 6.4, 5.0, 0.25, -12.5, 4.7, 8.6, WOOD, Enum.Material.WoodPlanks)
	local b = box(s, "Board", 6.0, 4.6, 0.25, -12.5, 4.7, 8.45, C3(44, 52, 48))
	local g = gui(b, 30, 0.2)
	label(g, "L50", "PEOPLE: 50", 0.03, 0.3, CREAM)
	local st = Instance.new("Frame"); st.Name = "Strike"; st.BorderSizePixel = 0; st.BackgroundColor3 = C3(240, 50, 50); st.AnchorPoint = Vector2.new(0.5, 0.5)
	st.Position = UDim2.fromScale(0.5, 0.18); st.Size = UDim2.fromScale(0.88, 0.045); st.Rotation = -4; st.ZIndex = 3; st.Parent = g
	label(g, "L40", "40", 0.34, 0.34, C3(255, 90, 80))
	label(g, "LCoins", "COINS: 401", 0.71, 0.26, C3(255, 204, 60))
	mark(m, "FM_MC_Board", CF(W(-12.5, 4.7, 8.2)), V3(6.2, 4.8, 0.1))
end

local function door(m, id)
	local x, y = MC.DOOR[id][1], MC.DOOR[id][2]
	local d = model(m, "Door" .. id)
	local mid = (LEAF_Z + 33.6) / 2
	local H = id == "C" and 8.8 or 6.8   -- Mom's doorway is tall: her counter must stand clear under the lintel
	ghost(box(d, "Dark", 4.2, H, 0.1, x, y + H / 2, 33.5, C3(46, 34, 30)))
	for _, sx in ipairs({-2.15, 2.15}) do ghost(box(d, "Jamb", 0.35, H + 0.2, 33.6 - LEAF_Z, x + sx, y + H / 2 + 0.1, mid, WHITE)) end
	ghost(box(d, "Lintel", 4.65, 0.45, 33.9 - LEAF_Z, x, y + H + 0.25, mid + 0.1, WHITE))
	local hinge = CF(W(x - 1.95, y, LEAF_Z))
	local colors = {A = C3(52, 102, 130), B = C3(170, 78, 62), C = C3(40, 66, 104), D = C3(198, 156, 66)}
	local leaf = model(d, "Leaf")
	local function L(name, size, off, color, mat, shape)
		local p = ghost(part(leaf, name, size, hinge * off, color, mat, shape)); p:SetAttribute("Off", off); return p
	end
	L("Slab", V3(3.9, H - 0.05, 0.25), CF(1.95, H / 2, 0), colors[id], Enum.Material.Wood).CastShadow = true
	for _, py in ipairs({1.6, 3.6}) do L("Panel", V3(2.7, 1.4, 0.1), CF(1.95, py, -0.15), colors[id]:Lerp(C3(0, 0, 0), 0.25)) end
	L("Win", V3(2.0, H - 5.3, 0.1), CF(1.95, 4.75 + (H - 5.3) / 2, -0.15), C3(226, 214, 172), Enum.Material.Glass)
	L("Knob", V3(0.4, 0.4, 0.4), CF(3.35, 3.0, -0.3), GOLD, Enum.Material.Metal, Enum.PartType.Ball)
	d:SetAttribute("Hinge", hinge)
	mark(m, "FM_MC_Door" .. id, CF(W(x, y + 3.5, LEAF_Z - 0.3)), V3(4.4, 7.0, 0.1))   -- Mrs. Gray's (B) is the insert
end

local function heap(m)
	local h = model(m, "Heap")
	local rng = Random.new(7)
	for i = 1, 72 do
		local a, r = rng:NextNumber(0, math.pi * 2), math.sqrt(rng:NextNumber()) * 1.75
		local step = CF(W(22.5 + math.cos(a) * r, 0.57 + (1 - r / 1.75) * rng:NextNumber(0.1, 1.15), 29.9 + math.sin(a) * r * 0.75))
			* CFrame.Angles(rng:NextNumber(-0.45, 0.45), 0, rng:NextNumber(-0.45, 0.45))
		local c = coin(h, "C" .. i, step)
		local r2 = rng:NextNumber()
		local feet = CF(W(22 + math.cos(a) * r * 0.95, 0.58 + r2 * r2 * (i <= 24 and 0.75 or 0.12), 31.75 + math.sin(a) * r * 0.65))
			* CFrame.Angles(rng:NextNumber(-0.5, 0.5), 0, rng:NextNumber(-0.5, 0.5))
		c:SetAttribute("Step", step * CFrame.Angles(0, 0, math.pi / 2)); c:SetAttribute("Feet", feet * CFrame.Angles(0, 0, math.pi / 2))
		c.Transparency = 1
	end
	mark(m, "FM_MC_Heap", CF(W(22.5, 1.1, 29.9)), V3(3.4, 1.6, 0.2))
	mark(m, "FM_MC_Feet", CF(W(22, 1.3, 31.6)), V3(2.8, 1.8, 0.2))
	mark(m, "FM_MC_Porch", CF(W(22.2, 4.1, 30.9)), V3(3.4, 7.2, 0.2))
end

-- a pair of shoes full of coins; the pivot is the ground point between them, toes toward -z
local function shoes(m, name, leather, s)
	local g = model(m, name)
	local root = ghost(part(g, "Root", V3(0.2, 0.2, 0.2), CF(W(0, 0, 0)), WHITE)); root.Transparency = 1; g.PrimaryPart = root
	local function P(n, size, x, y, z, color, mat, shape) return part(g, n, size * s, CF(W(x * s, y * s, z * s)), color, mat, shape) end
	local rng = Random.new(#name * 13)
	for _, sx in ipairs({-0.62, 0.62}) do
		P("Sole", V3(0.92, 0.22, 1.8), sx, 0.11, 0, C3(36, 26, 22))
		P("Upper", V3(0.84, 0.62, 1.05), sx, 0.5, 0.3, leather, Enum.Material.Leather)
		P("Toe", V3(0.84, 0.4, 0.75), sx, 0.38, -0.52, leather, Enum.Material.Leather)
		for i = 1, 9 do
			coin(g, "Coin", CF(W((sx + rng:NextNumber(-0.25, 0.25)) * s, (0.86 + i * 0.045) * s, (0.3 + rng:NextNumber(-0.3, 0.3)) * s))
				* CFrame.Angles(rng:NextNumber(-0.6, 0.6), 0, rng:NextNumber(-0.6, 0.6)), 0.6 * s)
		end
	end
	for i = 1, 8 do coin(g, "Loose", CF(W(rng:NextNumber(-1.5, 1.5) * s, 0.08, rng:NextNumber(-1.2, 0.2) * s)), 0.55 * s) end
	if name == "Shoes1" then mark(g, "FM_MC_Shoes", CF(W(0, 0.75, -0.1)), V3(2.7, 1.5, 0.2)) end
	g:PivotTo(CF(0, -300, 0))
end

-- hand props for K.hold (ServerStorage.Props): every part welded to the root
local function props()
	local SSt = game:GetService("ServerStorage")
	local P = SSt:FindFirstChild("Props") or Instance.new("Folder", SSt); P.Name = "Props"
	local function fresh(name) local o = P:FindFirstChild(name); if o then o:Destroy() end return model(nil, name) end
	local function weld(m)
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("BasePart") and d ~= m.PrimaryPart then
				local w = Instance.new("WeldConstraint"); w.Part0 = m.PrimaryPart; w.Part1 = d; w.Parent = m.PrimaryPart
			end
		end
		m.Parent = P
	end
	local sack = fresh("MC_Sack")
	local brown = C3(150, 106, 62)
	local body = part(sack, "Body", V3(1.7, 1.5, 1.35), CF(0, 0, 0), brown, Enum.Material.Fabric)
	local sm = Instance.new("SpecialMesh"); sm.MeshType = Enum.MeshType.Sphere; sm.Parent = body
	sack.PrimaryPart = body
	disc(sack, "Neck", 0.95, 0.35, CF(0, 0.75, 0), brown, Enum.Material.Fabric)
	disc(sack, "Tie", 1.02, 0.12, CF(0, 0.66, 0), C3(88, 50, 28), Enum.Material.Fabric)
	for i = 0, 7 do coin(sack, "Coin", CF(math.cos(i * 2.4) * 0.32, 0.98 + (i % 3) * 0.08, math.sin(i * 2.4) * 0.28) * CFrame.Angles((i % 3 - 1) * 0.4, 0, (i % 2) * 0.35), 0.55) end
	weld(sack)
	local one = fresh("MC_Coin")
	one.PrimaryPart = part(one, "Coin", V3(0.7, 0.7, 0.14), CF(0, 0, 0), GOLD, Enum.Material.Metal)
	local cm = Instance.new("SpecialMesh"); cm.MeshType = Enum.MeshType.Sphere; cm.Parent = one.PrimaryPart
	weld(one)
	local chest = fresh("MC_ChestCoin")   -- front = -z
	local d = part(chest, "Coin", V3(0.14, 0.62, 0.62), CFrame.Angles(0, math.pi / 2, 0), GOLD, Enum.Material.Metal, Enum.PartType.Cylinder)
	chest.PrimaryPart = d
	for _, sx in ipairs({-1, 1}) do part(chest, "String", V3(0.07, 0.78, 0.06), CF(sx * 0.24, 0.55, 0.01) * CFrame.Angles(0, 0, sx * -0.65), C3(60, 36, 24)) end
	weld(chest)
	for _, m in ipairs({sack, one, chest}) do for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then p.Anchored = false; p.CanQuery = false; p.Massless = true end end end
end

local FACES = {"neutral", "glee", "worried", "neutral", "uhoh", "neutral", "laugh"}
local function crowd(m)
	local K = require(RS.Kit:Clone())
	local src = {}
	for _, g in ipairs({"Back", "Side"}) do for _, e in ipairs(workspace.Set.CAL.Crowd[g]:GetChildren()) do src[#src + 1] = e end end
	table.sort(src, function(a, b) return tonumber(a.Name:sub(2)) < tonumber(b.Name:sub(2)) end)
	local c = model(m, "Crowd")
	for i, q in ipairs(CROWD) do
		local e = src[i]:Clone(); e.Name = "X" .. i; e.Parent = c; e:SetAttribute("Off", nil); e:SetAttribute("InQueue", nil)
		local root = e.HumanoidRootPart
		local up = root.Position.Y - e:GetAttribute("Feet").Y
		local feet = W(q[1], 0, q[2]); local at = feet + V3(0, up, 0); local look = W(0, 0, 4)
		e:PivotTo(CFrame.lookAt(at, V3(look.X, at.Y, look.Z)) * root.CFrame:ToObjectSpace(e:GetPivot()))
		e:SetAttribute("Feet", feet)
		for _, p in ipairs(e:GetDescendants()) do if p:IsA("BasePart") and p:GetAttribute("T") ~= nil then p.Transparency = p:GetAttribute("T") end end
		local ch = e:FindFirstChild("ClassicHead")
		if ch and ch:FindFirstChild("face") then ch.face.Transparency = 0; ch.face.Texture = "rbxassetid://" .. K.FACE_IMG[FACES[i % #FACES + 1]] end
	end
end

function MC.build()
	local set = workspace:FindFirstChild("Set") or Instance.new("Folder", workspace); set.Name = "Set"
	local old = set:FindFirstChild("MC"); if old then old:Destroy() end
	local m = Instance.new("Model"); m.Name = "MC"; m.Parent = set
	fountain(m); sign(m); popBoard(m)
	for _, id in ipairs({"A", "B", "C", "D"}) do door(m, id) end
	heap(m)
	shoes(m, "Shoes1", C3(112, 70, 42), 1.1); shoes(m, "Shoes2", C3(176, 40, 52), 0.9); shoes(m, "Shoes3", C3(214, 96, 150), 0.9)
	local coins = model(m, "Coins")
	for i = 1, 12 do local c = coin(coins, "T" .. i, CF(0, -300, 0), 0.7) c.Material = Enum.Material.Neon; c.Color = C3(255, 190, 30) end
	local tags = Instance.new("Folder"); tags.Name = "Tags"; tags.Parent = m
	crowd(m); props()
	return m
end

------------------------------------------------------------------------------------------------ runtime (server)
local function S() return workspace.Set.MC end
local toks = {}
local function token(key) toks[key] = (toks[key] or 0) + 1; return toks[key] end
-- f(u) with u 0..1 over dur seconds; a newer call with the same key cancels it
local function run(key, dur, f, done)
	local my = token(key)
	if not dur or dur <= 0 then f(1); if done then done() end return end
	task.spawn(function()
		local t0 = os.clock()
		while toks[key] == my do
			local u = math.min((os.clock() - t0) / dur, 1)
			f(u)
			if u >= 1 then if done then done() end break end
			RunService.Heartbeat:Wait()
		end
	end)
end

function MC.door(id, deg, dur)
	local d = S()["Door" .. id]
	local hinge = d:GetAttribute("Hinge")
	local from = d:GetAttribute("Deg") or 0
	run("door" .. id, dur, function(u)
		local a = from + (deg - from) * u * u
		d:SetAttribute("Deg", a)
		for _, p in ipairs(d.Leaf:GetChildren()) do p.CFrame = hinge * CFrame.Angles(0, math.rad(a), 0) * p:GetAttribute("Off") end
	end)
end
MC.OPEN, MC.SHUT = OPEN, SHUT

-- state: "step" (left on the doorstep), "feet" (poured in around her feet), nil = gone
function MC.heap(state)
	token("heap")
	for _, c in ipairs(S().Heap:GetChildren()) do
		c.Transparency = state and 0 or 1
		if state then c.CFrame = c:GetAttribute(state == "feet" and "Feet" or "Step") end
	end
end
function MC.pour(dur)
	local list = S().Heap:GetChildren()
	run("heap", dur, function(u)
		for i, c in ipairs(list) do
			local v = math.clamp(u * 1.6 - (i % 12) * 0.05, 0, 1)
			local a, b = c:GetAttribute("Step"), c:GetAttribute("Feet")
			c.CFrame = a:Lerp(b, v) + V3(0, math.sin(v * math.pi) * 0.8, 0)
		end
	end)
end
-- pair i (1 = Dad's / a walker's, 2 and 3 = the sisters') on the ground at local x, z; no x = away
function MC.shoes(i, x, z)
	local g = S()["Shoes" .. i]
	g:PivotTo(x and CF(W(x, 0, z)) or CF(0, -300 - i * 10, 0))
end
-- "old" = PEOPLE: 50, "struck" = 50 crossed out + 40, "new" = + COINS: 401
function MC.board(state)
	local g = S().PopBoard.Board.SurfaceGui
	g.Strike.Visible = state ~= "old"; g.L40.Visible = state ~= "old"; g.LCoins.Visible = state == "new"
end

------------------------------------------------------------------------------------------------ over-head counters
local STYLE = {   -- canvas px (client scales it to the billboard), studs
	gold  = {bg = GOLD, fg = C3(52, 30, 0), h = 108, studs = 1.4},
	green = {bg = C3(34, 176, 76), fg = WHITE, h = 108, studs = 1.4},
	red   = {bg = C3(226, 30, 40), fg = WHITE, h = 160, studs = 2.08},
}
local CW, STUDW = 230, 3.0
function MC.model(name)
	return workspace.Cast:FindFirstChild(name) or S().Crowd:FindFirstChild(name)
end
local function topAbove(m, head)   -- studs from the head centre to the top of the highest visible part (hats, hair)
	local top = head.Size.Y / 2
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") and (d.Transparency < 1 or d.Name == "ClassicHead") then
			local c, s = d.CFrame, d.Size
			local y = d.Position.Y + (math.abs(c.RightVector.Y) * s.X + math.abs(c.UpVector.Y) * s.Y + math.abs(c.LookVector.Y) * s.Z) / 2 - head.Position.Y
			if y < 3.2 then top = math.max(top, y) end
		end
	end
	return top
end
local function newTag(folder, name)
	local bb = Instance.new("BillboardGui"); bb.Name = name; bb.AlwaysOnTop = false; bb.LightInfluence = 0; bb.MaxDistance = 250
	bb.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	local f = Instance.new("Frame"); f.Name = "C"; f.AnchorPoint = Vector2.new(0.5, 0.5); f.Position = UDim2.fromScale(0.5, 0.5); f.BorderSizePixel = 0
	f.BackgroundColor3 = C3(30, 18, 8); f.Parent = bb
	Instance.new("UIScale", f)
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 34); c.Parent = f
	local i = Instance.new("Frame"); i.Name = "I"; i.Position = UDim2.fromOffset(7, 7); i.Size = UDim2.new(1, -14, 1, -14); i.BorderSizePixel = 0; i.Parent = f
	local c2 = Instance.new("UICorner"); c2.CornerRadius = UDim.new(0, 28); c2.Parent = i
	for _, n in ipairs({"Most", "Num"}) do
		local t = Instance.new("TextLabel"); t.Name = n; t.BackgroundTransparency = 1; t.Font = Enum.Font.GothamBlack; t.Size = UDim2.new(1, 0, 0, 90); t.Parent = i
	end
	i.Most.Text = "MOST"; i.Most.TextSize = 54; i.Most.Size = UDim2.new(1, 0, 0, 56); i.Most.Position = UDim2.fromOffset(0, 2)
	i.Num.TextSize = 92
	bb.Parent = folder
	return bb
end
-- MC.tag("Mom", 299, "red") ; style = "gold" (default) | "red" (adds MOST) | "green" ; no value = off
function MC.tag(name, value, style)
	local folder = S().Tags
	local bb = folder:FindFirstChild(name)
	if value == nil or value == false then if bb then bb:SetAttribute("On", false); bb.Enabled = false end return end
	local m = MC.model(name); local head = m and m:FindFirstChild("Head"); if not head then return end
	bb = bb or newTag(folder, name)
	style = style or "gold"
	local st = STYLE[style]
	local lift = topAbove(m, head) + 0.2 + st.studs / 2
	bb.Size = UDim2.fromScale(STUDW, st.studs); bb.StudsOffsetWorldSpace = V3(0, lift, 0); bb.Adornee = head
	bb:SetAttribute("CanvasH", st.h); bb:SetAttribute("On", true); bb.Enabled = true
	bb.C.Size = UDim2.fromOffset(CW, st.h)
	local i = bb.C.I
	i.BackgroundColor3 = st.bg
	i.Most.Visible = style == "red"; i.Most.TextColor3 = st.fg
	i.Num.TextColor3 = st.fg; i.Num.Text = tostring(value); i.Num.Position = UDim2.fromOffset(0, style == "red" and 56 or 2)
	-- focus mark on the counter for insert shots (follows the head)
	local mk = folder:FindFirstChild("FM_MC_Tag_" .. name)
	if not mk and (name == "Mom" or name == "Sam" or name == "Baker") then
		mk = mark(folder, "FM_MC_Tag_" .. name, head.CFrame + V3(0, lift, 0), V3(3.1, 2.3, 0.2))
		local p = mk.PrimaryPart; p.Anchored = false; p.Massless = true
		local w = Instance.new("WeldConstraint"); w.Part0 = head; w.Part1 = p; w.Parent = p
	end
end
function MC.tagsOff()
	for _, c in ipairs(S().Tags:GetChildren()) do
		if c:IsA("BillboardGui") then c:SetAttribute("On", false); c.Enabled = false else c:Destroy() end
	end
end

------------------------------------------------------------------------------------------------ coins in the air, water
local function point(p)
	if typeof(p) == "Vector3" then return p end
	local m = MC.model(p)
	return (m.HumanoidRootPart.CFrame * CF(0.2, 0.7, -1.3)).Position
end
local nextCoin = 0
-- a coin flies from -> to (actor name or world point). o: dur, arc, done
function MC.toss(from, to, o)
	o = o or {}
	nextCoin = nextCoin % 12 + 1
	local c = S().Coins["T" .. nextCoin]
	local a, b = point(from), point(to)
	local arc = o.arc or 1.6
	run("coin" .. nextCoin, o.dur or 0.45, function(u)
		c.CFrame = CF(a:Lerp(b, u) + V3(0, arc * 4 * u * (1 - u), 0)) * CFrame.Angles(u * 11, u * 3, math.pi / 2)
	end, function() c.CFrame = CF(0, -300, 0); if o.done then o.done() end end)
end
function MC.splash()
	local at = S().Fountain.SplashAt
	at.E:Emit(40)
	local r = ghost(disc(S().Fountain, "Ripple", 0.6, 0.04, CF(at.Position - V3(0, 0.07, 0)), C3(235, 250, 255)))
	run("ripple" .. os.clock(), 0.8, function(u) r.Size = V3(0.04, 0.6 + u * 3.0, 0.6 + u * 3.0); r.Transparency = 0.35 + u * 0.65 end, function() r:Destroy() end)
end
local function basin(on)
	local c = S().Fountain.BasinCoin
	for _, p in ipairs(c:GetChildren()) do p.Transparency = on and 0 or 1 end
	return c
end
local FLAT = CFrame.Angles(0, 0, math.pi / 2)
function MC.basinCoin(on) token("sink"); basin(on):PivotTo(CF(W(MC.COIN.X, MC.COIN.Y, MC.COIN.Z)) * FLAT) end
function MC.sink(dur)
	local c = basin(true)
	run("sink", dur, function(u)
		local v = 1 - (1 - u) ^ 2
		local y = MC.WATER_Y + 0.15 + (MC.COIN.Y - MC.WATER_Y - 0.15) * v
		c:PivotTo(CF(W(MC.COIN.X + math.sin(u * 14) * 0.3 * (1 - u), y, MC.COIN.Z)) * CFrame.Angles(math.sin(u * 17) * 0.9 * (1 - u), 0, 0) * FLAT)
	end)
end
-- weld a prop to any body part (K.hold names its prop after the actor, so only one per actor: this one is free of that)
function MC.wear(actor, propName, partName, offset, name)
	local h = workspace.Cast[actor]:FindFirstChild(partName)
	local p = game:GetService("ServerStorage").Props[propName]:Clone(); p.Name = name or (propName .. "_" .. actor)
	p:PivotTo(h.CFrame * offset)
	local w = Instance.new("WeldConstraint"); w.Part0 = h; w.Part1 = p.PrimaryPart; w.Parent = p.PrimaryPart
	p.Parent = workspace.FX
	return p
end
-- Dad's coin on a string, on the chest (with its insert mark)
function MC.chestCoin(actor)
	local t = workspace.Cast[actor].UpperTorso
	local off = CF(0, 0.05, -(t.Size.Z / 2 + 0.1))
	MC.wear(actor, "MC_ChestCoin", "UpperTorso", off)
	local mk = mark(workspace.FX, "FM_MC_SamCoin", t.CFrame * off * CF(0, 0.05, -0.1), V3(0.9, 0.9, 0.1))
	local p = mk.PrimaryPart; p.Anchored = false; p.Massless = true
	local w = Instance.new("WeldConstraint"); w.Part0 = t; w.Part1 = p; w.Parent = p
end

------------------------------------------------------------------------------------------------ per line
-- the 20 walkers are two cloned looks: give each kid another cast member's clothes, hair and skin, and vary the ladies' aprons
local LOOKS = {"Juno", "Leo", "Kid2", "Kid3", "Kid5", "Grey"}
local APRONS = {C3(255, 205, 50), C3(196, 70, 70), C3(80, 150, 110), C3(150, 110, 180), C3(90, 130, 200), C3(230, 130, 60)}
local function restyle()
	local kid, lady = 0, 0
	for i = 1, 19 do
		local m = workspace.Cast:FindFirstChild("W" .. i); if not m then continue end
		if m:FindFirstChild("ApronSkirt") then
			lady += 1
			for _, d in ipairs(m:GetChildren()) do if d.Name:match("^Apron") or d.Name == "StrawBand" then d.Color = APRONS[(lady - 1) % #APRONS + 1] end end
		else
			kid += 1
			local src = workspace.Cast:FindFirstChild(LOOKS[kid % #LOOKS + 1])
			if kid % 7 == 0 or not src then continue end
			for _, cls in ipairs({"Shirt", "Pants"}) do local a, b = src:FindFirstChildOfClass(cls), m:FindFirstChildOfClass(cls); if a and b then b[cls .. "Template"] = a[cls .. "Template"] end end
			local skin = src.Head.Color
			for _, d in ipairs(m:GetChildren()) do
				if d:IsA("Accessory") then d:Destroy() elseif d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then d.Color = skin end
			end
			for _, a in ipairs(src:GetChildren()) do if a:IsA("Accessory") then m.Humanoid:AddAccessory(a:Clone()) end end
		end
	end
end
local function hideOnce()
	local m = S()
	if m:GetAttribute("Ready") or not RunService:IsRunning() then return end   -- Play only: the saved sets stay as they are
	m:SetAttribute("Ready", true)
	local SSt = game:GetService("ServerStorage")
	local store = SSt:FindFirstChild("Hidden") or Instance.new("Folder"); store.Name = "Hidden"; store.Parent = SSt
	local function away(list) for _, d in ipairs(list) do d.Parent = store end end
	local cal = workspace.Set.CAL
	local gone = {}
	for _, n in ipairs({"Calendar", "Doors", "Cards", "Figures", "Stand", "Cell", "Crack", "Crowd"}) do gone[#gone + 1] = cal:FindFirstChild(n) end
	for _, d in ipairs(cal.Square:GetChildren()) do
		local n = d.Name
		if n == "Hat" or n == "Puddle" or n == "Stool" or n == "StallSign" or n == "SnowSky" or n == "SnowCap" or n == "TreeBulb"
			or (n == "Pine" and d.Position.X < CAL.O.X)   -- the left pine stood in front of Mrs. Gray's door
			or ((n == "Post" or n == "Cap" or n == "Lantern" or n == "Light") and d.Position.Z - CAL.O.Z < -20) then gone[#gone + 1] = d end   -- two lamps right in the wides' lens
	end
	local st = workspace.Set.Street
	for _, d in ipairs(st:GetChildren()) do
		if d.Name:match("^Truck") or d.Name == "Stand" or d.Name == "LaneDash" or d.Name:match("^FenceB") then gone[#gone + 1] = d end   -- FenceB crossed her path
	end
	away(gone)
	-- the porch roof sat at head height of a counter: raise it (and stretch its posts)
	st.PorchRoof.CFrame += V3(0, 2.8, 0)
	for _, n in ipairs({"PorchPostL", "PorchPostR"}) do local p = st[n]; p.Size += V3(0, 2.8, 0); p.CFrame += V3(0, 1.4, 0) end
	-- the straw hats of W1 (beside the lens on frame 1) and W4 (the over-shoulder on line 4) covered the people behind them
	for _, n in ipairs({"W1", "W4", "W7"}) do local c = workspace.Cast:FindFirstChild(n); if c then for _, d in ipairs(c:GetChildren()) do if d.Name:match("^Straw") then d:Destroy() end end end end
	local w1 = workspace.Cast:FindFirstChild("W1"); if w1 then w1:ScaleTo(0.86) end
	restyle()
	-- the walkers are saved in an earlier video's collision group that ignores the floor: they fell through it and died
	for _, c in ipairs(workspace.Cast:GetChildren()) do
		if c.Name:match("^W%d+$") then for _, d in ipairs(c:GetDescendants()) do if d:IsA("BasePart") then d.CollisionGroup = "Default" end end end
	end
end

function MC.setup()
	hideOnce()
	for _, id in ipairs({"A", "B", "C", "D"}) do MC.door(id, SHUT, 0) end
	MC.heap(nil)
	for i = 1, 3 do MC.shoes(i) end
	for i = 1, 12 do token("coin" .. i); S().Coins["T" .. i].CFrame = CF(0, -300, 0) end
	MC.basinCoin(false)
	MC.board("new")
	MC.tagsOff()
end

------------------------------------------------------------------------------------------------ client
-- the extras breathe; counters follow DirectorCam's walker declutter, hide when the frame would cut them, and keep crisp big digits
function MC.client()
	local m = workspace:WaitForChild("Set"):WaitForChild("MC")
	local crowdF = m:WaitForChild("Crowd")
	local tags = m:WaitForChild("Tags")
	task.delay(1.5, function() require(RS:WaitForChild("Kit")).clientCrowd(crowdF) end)
	RunService:BindToRenderStep("MCTags", Enum.RenderPriority.Last.Value, function()
		local cam = workspace.CurrentCamera
		local tan = math.tan(math.rad(cam.FieldOfView / 2))
		for _, bb in ipairs(tags:GetChildren()) do
			local head = bb:IsA("BillboardGui") and bb.Adornee
			local f = head and bb:FindFirstChild("C")
			if f then
				local h = bb.Size.Y.Scale
				local mid = head.Position + bb.StudsOffsetWorldSpace
				local top = cam:WorldToViewportPoint(mid + cam.CFrame.UpVector * (h * 0.4))
				bb.Enabled = bb:GetAttribute("On") == true and head.LocalTransparencyModifier < 0.9 and top.Z > 0.5 and top.Y > 0
				if bb.Enabled then
					local s = f:FindFirstChildOfClass("UIScale")
					if s then s.Scale = cam.ViewportSize.Y * h / (2 * top.Z * tan) / (bb:GetAttribute("CanvasH") or 108) end
				end
			end
		end
	end)
end

return MC
