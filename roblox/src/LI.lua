-- "The Liar" set additions, props and effects (ReplicatedStorage.LI, 2026-11-27). Build once in Edit: require(LI).build() -> workspace.Set.LI
-- Sets used: YD school yard (+ attic window, break-able window, grass, blanket, scale, clock, math board here), MN Birch Street (+ Leo's open
-- window here), RC kitchen (+ calendar, sandwiches, loaf, two lunchboxes here). Server calls everything except LI.client() (balloons).
local RunService = game:GetService("RunService")
local V3, C3, CF = Vector3.new, Color3.fromRGB, CFrame.new
local LI = {}
local FLOOR = 0.9
function LI.Y(x, y, z) return V3(x, FLOOR + (y or 0), -120 + z) end     -- school yard, y = studs above the floor
function LI.St(x, y, z) return V3(x, FLOOR + (y or 0), -250 + z) end    -- Birch Street
function LI.Kt(x, y, z) return V3(80 + x, FLOOR + (y or 0), 100 + z) end -- kitchen
local Y, St, Kt = LI.Y, LI.St, LI.Kt

local function part(parent, name, size, cf, color, mat, shape)
	local p = Instance.new("Part")
	p.Name = name; p.Anchored = true; p.CanCollide = false; p.CastShadow = true
	if shape then p.Shape = shape end
	p.Size = size; p.CFrame = typeof(cf) == "Vector3" and CF(cf) or cf; p.Color = color; p.Material = mat or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth; p.Parent = parent
	return p
end
local function model(parent, name) local m = Instance.new("Model"); m.Name = name; m.Parent = parent; return m end
local function text(p, face, str, color, font)
	local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 60; sg.LightInfluence = 0.4; sg.Parent = p
	local t = Instance.new("TextLabel"); t.Name = "T"; t.Size = UDim2.fromScale(1, 1); t.BackgroundTransparency = 1; t.TextScaled = true
	t.Font = font or Enum.Font.GothamBlack; t.TextColor3 = color; t.Text = str; t.Parent = sg
	return t
end

------------------------------------------------------------------ props (a sandwich, a lunchbox: used on the set and in hands)
local function sandwich(parent, cf)
	local m = model(parent, "Sandwich")
	local a = part(m, "Bread", V3(0.85, 0.18, 0.75), cf, C3(230, 188, 122), Enum.Material.Fabric)
	part(m, "Lettuce", V3(0.96, 0.1, 0.84), cf * CF(0, 0.14, 0), C3(96, 170, 70))
	part(m, "Ham", V3(0.89, 0.1, 0.77), cf * CF(0, 0.24, 0), C3(226, 112, 116))
	part(m, "Bread2", V3(0.85, 0.18, 0.75), cf * CF(0, 0.38, 0), C3(236, 196, 130), Enum.Material.Fabric)
	m.PrimaryPart = a
	return m
end
local function lunchbox(parent, cf, color, name)   -- open lid, empty tray with two crumbs; name = a label on the lid
	local m = model(parent, "Lunchbox")
	local base = part(m, "Base", V3(2.4, 0.2, 1.6), cf, color)
	for _, w in ipairs({{V3(2.4, 0.6, 0.16), CF(0, 0.35, 0.72)}, {V3(2.4, 0.6, 0.16), CF(0, 0.35, -0.72)}, {V3(0.16, 0.6, 1.3), CF(1.12, 0.35, 0)}, {V3(0.16, 0.6, 1.3), CF(-1.12, 0.35, 0)}}) do
		part(m, "Wall", w[1], cf * w[2], color)
	end
	part(m, "Liner", V3(2.1, 0.04, 1.3), cf * CF(0, 0.12, 0), C3(236, 240, 246))
	local lid = part(m, "Lid", V3(2.4, 1.6, 0.16), cf * CF(0, 1.35, 0.95) * CFrame.Angles(math.rad(14), 0, 0), color)
	if name then text(lid, Enum.NormalId.Front, name, C3(255, 255, 255)) end
	m.PrimaryPart = base
	return m, base
end

------------------------------------------------------------------ build
local function windowAt(parent, name, cx, cy, z, w, h)   -- jagged hole + cracks, hidden until LI.smash(name)
	local hole = model(parent, name)
	local rng = Random.new(#name * 7)
	for i = 1, 9 do
		local a = i / 9 * math.pi * 2
		local r = 0.55 + rng:NextNumber(0, 0.5)
		local p = part(hole, "Hole", V3(w * 0.28, h * 0.32, 0.06), CF(cx + math.cos(a) * w * 0.14 * r, cy + math.sin(a) * h * 0.14 * r, z) * CFrame.Angles(0, 0, a + rng:NextNumber(-0.5, 0.5)), C3(24, 26, 36))
		p.Transparency = 1
		local c = part(hole, "Crack", V3(w * rng:NextNumber(0.3, 0.48), 0.07, 0.07), CF(cx + math.cos(a) * w * 0.27, cy + math.sin(a) * h * 0.27, z + 0.05) * CFrame.Angles(0, 0, a), C3(244, 250, 255))
		c.Transparency = 1
	end
	for _, p in ipairs(hole:GetChildren()) do p.CanQuery = false; p.CastShadow = false end
	hole:SetAttribute("At", V3(cx, cy, z))
	return hole
end

function LI.build()
	local set = workspace:FindFirstChild("Set")
	local old = set:FindFirstChild("LI"); if old then old:Destroy() end
	local m = model(nil, "LI")
	-- the top (attic) window on the school facade: frame, glass, hole
	local tx, ty, tz = 12, 14.3, -120 - 32.7
	part(m, "TopSill", V3(6.0, 0.4, 1.4), CF(tx, ty - 2.3, tz + 0.1), C3(250, 246, 238))
	part(m, "TopLintel", V3(5.8, 0.4, 0.7), CF(tx, ty + 2.2, tz), C3(250, 246, 238))
	for _, dx in ipairs({-2.7, 2.7}) do part(m, "TopSide", V3(0.4, 4.6, 0.6), CF(tx + dx, ty, tz), C3(250, 246, 238)) end
	local g = part(m, "TopGlass", V3(5.0, 4.2, 0.1), CF(tx, ty, tz - 0.02), C3(120, 170, 214), Enum.Material.Glass); g.Transparency = 0.15; g.CanQuery = false; g.Reflectance = 0.2
	part(m, "TopMullV", V3(0.22, 4.2, 0.2), CF(tx, ty, tz + 0.1), C3(250, 246, 238))
	part(m, "TopMullH", V3(5.0, 0.22, 0.2), CF(tx, ty, tz + 0.1), C3(250, 246, 238))
	windowAt(m, "HoleTop", tx, ty, tz + 0.2, 5.0, 4.2)
	windowAt(m, "HoleGrey", -19, 5.4, -120 - 32.55, 5.0, 4.4)
	local fm = model(m, "FM_TopWin"); local q = part(fm, "P", V3(5.6, 5.0, 0.2), CF(tx, ty, tz + 0.2), C3(255, 255, 255)); q.Transparency = 1; q.CanQuery = false; fm.PrimaryPart = q
	fm = model(m, "FM_GreyWin"); q = part(fm, "P", V3(5.0, 4.4, 0.2), CF(-19, 5.4, -120 - 32.4), C3(255, 255, 255)); q.Transparency = 1; q.CanQuery = false; fm.PrimaryPart = q
	-- grass where Leo lands, and the lunch blanket (both above the yard floor, never at its height)
	part(m, "Grass", V3(18, 0.12, 12), Y(9, 0.03, -22), C3(92, 148, 74), Enum.Material.Grass).CastShadow = false
	local bl = model(m, "Blanket")
	for i = 0, 8 do for j = 0, 3 do
		part(bl, "Sq", V3(1.3, 0.08, 1.3), Y(10.8 + i * 1.3, 0.06, -4.4 + j * 1.3), (i + j) % 2 == 0 and C3(214, 62, 56) or C3(246, 240, 232), Enum.Material.Fabric).CastShadow = false
	end end
	-- school clock (right of the top window)
	local ck = model(m, "FM_Clock")
	part(ck, "Rim", V3(5.0, 2.6, 0.3), CF(22, 11.2, -120 - 32.65), C3(40, 40, 50))
	local face = part(ck, "P", V3(4.5, 2.2, 0.2), CF(22, 11.2, -120 - 32.42), C3(248, 246, 238)); text(face, Enum.NormalId.Back, "8:12", C3(30, 30, 40)); ck.PrimaryPart = face
	-- the weigh-in: a doctor's scale and its card
	local sc = model(m, "FM_Scale")
	part(sc, "Foot", V3(3.0, 0.4, 2.0), Y(-3, 0.2, -27), C3(90, 94, 104), Enum.Material.Metal)
	part(sc, "Pole", V3(0.35, 4.2, 0.35), Y(-3, 2.5, -27.7), C3(214, 218, 226), Enum.Material.Metal)
	local card = part(sc, "P", V3(3.6, 2.6, 0.25), Y(-3, 5.4, -27.5), C3(250, 246, 232))
	text(card, Enum.NormalId.Back, "WEIGH-IN\nLEO  68 lb", C3(28, 52, 110)); sc.PrimaryPart = card
	-- the chalk board: 13 x 5 = 65
	local mt = model(m, "FM_Math")
	local board = part(mt, "P", V3(4.6, 3.4, 0.25), Y(18, 4.4, -26), C3(34, 74, 58))
	text(board, Enum.NormalId.Back, "13 × 5 = 65\n65  <  68", C3(246, 246, 236), Enum.Font.PermanentMarker); mt.PrimaryPart = board
	for _, dx in ipairs({-2.0, 2.0}) do part(mt, "Leg", V3(0.25, 3.0, 0.25), Y(18 + dx, 1.5, -26.2), C3(150, 108, 70), Enum.Material.Wood) end
	-- sandwiches on the blanket / the kitchen table (counts set by LI.stack)
	local st = model(m, "FM_Stack")
	for i = 1, 8 do sandwich(st, CF(Y(20.2 + ((i - 1) % 2) * 1.0, 0.2 + math.floor((i - 1) / 2) * 0.5, -3.0))).Name = "S" .. i end
	st.PrimaryPart = st.S1.Bread
	local ks = model(m, "FM_Loaf")
	for i = 1, 8 do sandwich(ks, CF(Kt(-1.2 + ((i - 1) % 2) * 1.5, 3.35 + math.floor((i - 1) / 2) * 0.5, -0.4))).Name = "S" .. i end
	ks.PrimaryPart = ks.S1.Bread
	local bag = model(m, "BreadBag")
	local b = part(bag, "Bag", V3(1.0, 0.18, 1.8), CF(Kt(1.7, 3.3, -0.6)) * CFrame.Angles(0, 0.5, 0), C3(240, 220, 150)); b.Transparency = 0.25; bag.PrimaryPart = b
	-- calendar on the kitchen wall: 13 crossed school days
	local cal = model(m, "FM_Cal")
	local sheet = part(cal, "P", V3(4.4, 4.4, 0.2), CF(Kt(3.6, 5.2, 8.55)), C3(250, 246, 236)); cal.PrimaryPart = sheet
	part(cal, "Head", V3(4.4, 0.9, 0.25), CF(Kt(3.6, 7.6, 8.55)), C3(196, 52, 48))
	text(cal.Head, Enum.NormalId.Front, "MOM'S LAST SHIFT", C3(255, 255, 255))
	local grid = {}
	for i = 1, 15 do grid[#grid + 1] = i <= 13 and "✖" or "▢"; if i % 5 == 0 then grid[#grid + 1] = "\n" else grid[#grid + 1] = " " end end
	text(sheet, Enum.NormalId.Front, table.concat(grid), C3(186, 40, 40))
	-- two packed lunchboxes on the kitchen table
	local two = model(m, "FM_TwoBoxes")
	local _, b1 = lunchbox(two, CF(Kt(-1.35, 3.35, -0.5)), C3(46, 104, 200), "SAM")
	lunchbox(two, CF(Kt(1.35, 3.35, -0.5)), C3(214, 70, 60), "LEO")
	sandwich(two, CF(Kt(-1.35, 3.62, -0.5))); sandwich(two, CF(Kt(1.35, 3.62, -0.5)))
	two.PrimaryPart = b1
	-- Sam's empty lunchbox (moved by LI.lunch)
	local fl = model(m, "FM_Lunch"); local box, base = lunchbox(fl, CF(Y(0, 1, 0)), C3(46, 104, 200), "SAM")
	part(box, "Crumb", V3(0.16, 0.08, 0.14), base.CFrame * CF(0.4, 0.18, -0.2), C3(214, 170, 100)); part(box, "Crumb", V3(0.1, 0.06, 0.12), base.CFrame * CF(-0.5, 0.17, 0.25), C3(214, 170, 100))
	part(fl, "Stand", V3(2.8, 0.5, 2.0), base.CFrame * CF(0, -0.35, 0), C3(214, 170, 90), Enum.Material.Wood)
	fl.PrimaryPart = base
	-- Leo's bedroom window on HouseB (x -26, front z 34 of Birch Street): open, curtain blowing out
	local lw = model(m, "FM_OpenWin")
	local wx, wy, wz = -26 + 5.22, 0.9 + 8.4, -250 + 34
	local dark = part(lw, "P", V3(3.8, 4.0, 0.1), CF(wx, wy, wz - 0.5), C3(30, 28, 44)); lw.PrimaryPart = dark
	part(lw, "SashOpen", V3(1.9, 4.0, 0.15), CF(wx + 1.9, wy, wz - 0.5) * CFrame.Angles(0, math.rad(62), 0) * CF(0.95, 0, 0), C3(170, 206, 226), Enum.Material.Glass).Transparency = 0.35
	part(lw, "Curtain", V3(1.5, 3.6, 0.1), CF(wx - 0.9, wy - 0.2, wz - 0.9) * CFrame.Angles(math.rad(16), 0, math.rad(-8)), C3(250, 228, 150), Enum.Material.Fabric)
	m.Parent = set
	return m
end

------------------------------------------------------------------ server: set state
local function S() return workspace.Set.LI end
local function show(root, on)
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("BasePart") then
			if d:GetAttribute("T0") == nil then d:SetAttribute("T0", d.Transparency) end
			d.Transparency = on and d:GetAttribute("T0") or 1
		elseif d:IsA("SurfaceGui") then d.Enabled = on end
	end
end
function LI.stack(name, n) local m = S()[name]; for i = 1, 8 do show(m["S" .. i], i <= n) end end
function LI.hole(name, on)
	for _, d in ipairs(S()[name]:GetChildren()) do d.Transparency = on and 0 or 1 end
	if name == "HoleTop" then S().TopGlass.Transparency = on and 0.75 or 0.15 end
end
function LI.lunch(pos, look)
	local m = S().FM_Lunch
	m:PivotTo(CFrame.lookAt(pos, V3(look.X, pos.Y, look.Z)))   -- the open lid is at the back: the camera side is the front
	show(m, true)
end

-- glass: the hole appears and 18 shards fall
function LI.smash(name)
	LI.hole(name, true)
	local at = S()[name]:GetAttribute("At")
	local rng = Random.new(4)
	local bits = {}
	for i = 1, 22 do
		local p = part(workspace.FX, "Shard", V3(rng:NextNumber(0.2, 0.7), rng:NextNumber(0.2, 0.6), 0.05), CF(at + V3(rng:NextNumber(-1.8, 1.8), rng:NextNumber(-1.5, 1.5), 0.4)), C3(200, 232, 255), Enum.Material.Glass)
		p.Transparency = 0.2; p.CanQuery = false
		bits[i] = {p, p.CFrame, V3(rng:NextNumber(-4, 4), rng:NextNumber(0, 5), rng:NextNumber(2, 8)), rng:NextNumber(-8, 8)}
	end
	local t0 = os.clock()
	local c; c = RunService.Heartbeat:Connect(function()
		local t = os.clock() - t0
		for _, b in ipairs(bits) do
			if b[1].Parent then
				local pos = b[2].Position + b[3] * t + V3(0, -16 * t * t, 0)
				pos = V3(pos.X, math.max(pos.Y, 1.0), pos.Z)
				b[1].CFrame = CF(pos) * CFrame.Angles(b[4] * math.min(t, 0.8), b[4] * 0.6 * math.min(t, 0.8), 0)
			end
		end
		if t > 2.5 then c:Disconnect() end
	end)
end
function LI.shards(pos, n)   -- glass already on the ground
	local rng = Random.new(9)
	for _ = 1, n or 14 do
		local p = part(workspace.FX, "Shard", V3(rng:NextNumber(0.25, 0.7), 0.05, rng:NextNumber(0.2, 0.6)), CF(pos + V3(rng:NextNumber(-2, 2), 0.1, rng:NextNumber(-1.4, 1.4))) * CFrame.Angles(0, rng:NextNumber(0, 6), 0), C3(200, 232, 255), Enum.Material.Glass)
		p.Transparency = 0.15; p.CanQuery = false
	end
end

-- the baseball: flies from a to b over dur on a high arc, then stays (LI.ballHide removes it)
function LI.ballHide() local b = workspace.FX:FindFirstChild("Ball"); if b then b:Destroy() end end
function LI.ball(a, b, dur, arc)
	LI.ballHide()
	local p = part(workspace.FX, "Ball", V3(1.05, 1.05, 1.05), CF(a), C3(250, 248, 240), nil, Enum.PartType.Ball); p.CanQuery = false
	for _, rz in ipairs({0.5, -0.5}) do
		local s = part(p, "Seam", V3(0.06, 0.55, 0.78), CF(a) * CFrame.Angles(0, 0, rz), C3(200, 40, 44)); s.Anchored = false; s.Massless = true; s.CanQuery = false
		local w = Instance.new("WeldConstraint"); w.Part0 = p; w.Part1 = s; w.Parent = s
	end
	local t0 = os.clock()
	local c; c = RunService.Heartbeat:Connect(function()
		if not p.Parent then c:Disconnect() return end
		local u = math.clamp((os.clock() - t0) / dur, 0, 1)
		p.CFrame = CF(a:Lerp(b, u) + V3(0, math.sin(math.pi * u) * (arc or 3), 0)) * CFrame.Angles(u * 12, u * 5, 0)
		if u >= 1 then c:Disconnect() end
	end)
end

-- things welded into hands / onto feet (all cleared by LI.clearProps)
local function weldTo(limb, item)
	for _, d in ipairs(item:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = false; d.CanCollide = false; d.CanQuery = false; d.Massless = true end end
	local root = item:IsA("BasePart") and item or item.PrimaryPart
	for _, d in ipairs(item:GetDescendants()) do
		if d:IsA("BasePart") and d ~= root then local w = Instance.new("WeldConstraint"); w.Part0 = root; w.Part1 = d; w.Parent = d end
	end
	local w = Instance.new("WeldConstraint"); w.Part0 = limb; w.Part1 = root; w.Parent = root
end
function LI.clearProps()
	for _, m in ipairs(workspace.Cast:GetChildren()) do
		for _, d in ipairs(m:GetChildren()) do if d.Name:match("^LI_") then d:Destroy() end end
	end
end
function LI.hold(name, kind)
	local m = workspace.Cast[name]; local hand = m.RightHand
	local old = m:FindFirstChild("LI_" .. kind); if old then old:Destroy() end
	local item
	if kind == "sandwich" then
		item = sandwich(nil, hand.CFrame * CF(0, -0.35, -0.55))
	elseif kind == "broom" then
		item = model(nil, "broom")   -- upright beside the legs (welded to the root: the arm pose must not swing it sideways)
		hand = m.HumanoidRootPart
		local base = hand.CFrame * CF(1.0, -0.45, -1.25) * CFrame.Angles(math.rad(14), 0, math.rad(-8))
		local stick = part(item, "Stick", V3(0.22, 4.2, 0.22), base, C3(176, 126, 80), Enum.Material.Wood)
		part(item, "Head", V3(1.6, 0.6, 0.5), base * CF(0, -2.25, 0), C3(214, 168, 70), Enum.Material.Grass)
		item.PrimaryPart = stick
	elseif kind == "ball" then
		item = model(nil, "ball")
		item.PrimaryPart = part(item, "B", V3(0.7, 0.7, 0.7), hand.CFrame * CF(0, -0.45, -0.2), C3(250, 248, 240), nil, Enum.PartType.Ball)
	end
	item.Name = "LI_" .. kind; weldTo(hand, item); item.Parent = m
end
function LI.drop(name, kind) local d = workspace.Cast[name]:FindFirstChild("LI_" .. kind); if d then d:Destroy() end end
function LI.boots(name)
	local m = workspace.Cast[name]
	for _, side in ipairs({"Left", "Right"}) do
		local foot = m[side .. "Foot"]
		local item = model(nil, "LI_boot" .. side)
		local main = part(item, "Boot", V3(foot.Size.X + 0.55, 1.15, foot.Size.Z + 0.75), foot.CFrame * CF(0, 0.38, -0.2), C3(86, 90, 102), Enum.Material.DiamondPlate)
		part(item, "Sole", V3(foot.Size.X + 0.75, 0.3, foot.Size.Z + 0.95), foot.CFrame * CF(0, -0.18, -0.2), C3(46, 48, 56), Enum.Material.Metal)
		part(item, "Band", V3(foot.Size.X + 0.65, 0.2, foot.Size.Z + 0.85), foot.CFrame * CF(0, 0.75, -0.2), C3(190, 150, 80), Enum.Material.Metal)
		item.PrimaryPart = main; weldTo(foot, item); item.Parent = m
	end
end
function LI.lace(name)   -- an untied shoelace dangling from the left sneaker
	local m = workspace.Cast[name]; local foot = m.LeftFoot
	local item = model(nil, "LI_lace")
	local a = part(item, "L", V3(0.09, 1.3, 0.09), foot.CFrame * CF(0.1, -0.75, -0.35), C3(255, 255, 255), Enum.Material.Neon)
	part(item, "Tip", V3(0.2, 0.26, 0.2), foot.CFrame * CF(0.1, -1.45, -0.35), C3(236, 66, 60))
	item.PrimaryPart = a; weldTo(foot, item); item.Parent = m
end

-- balloons: the server only counts them (client draws). LI.pop = a visible burst.
function LI.balloons(name, n) workspace.Cast[name]:SetAttribute("Balloons", n) end
function LI.pop(name, n)
	local m = workspace.Cast[name]
	m:SetAttribute("PopStamp", (m:GetAttribute("PopStamp") or 0) + 1)
	m:SetAttribute("Balloons", n)
end

-- floating: the body hangs (anchored) and drifts from a to b over dur, legs kicking (walk cycle) while kick is true
local floats = {}
function LI.unfloat(name)
	if floats[name] then floats[name]:Disconnect(); floats[name] = nil end
	local m = workspace.Cast:FindFirstChild(name); if m then m:SetAttribute("Float", nil) end
end
function LI.float(K, name, a, b, look, dur, kick)
	LI.unfloat(name)
	local m = workspace.Cast[name]; local r = m.HumanoidRootPart; local hum = m.Humanoid
	local hip = V3(0, hum.HipHeight + r.Size.Y / 2, 0)   -- a and b are FEET positions
	m:SetAttribute("Float", true)
	for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = false end end
	r.Anchored = true
	K.noFidget(name); K.anim(name, kick == false and "idle" or "walk", 0.1)
	local rel = r.CFrame:ToObjectSpace(m:GetPivot())
	local t0 = os.clock()
	local function step()
		local u = math.clamp((os.clock() - t0) / math.max(dur or 1, 0.05), 0, 1)
		u = u * u * (3 - 2 * u)
		local pos = a:Lerp(b or a, u) + hip + V3(0, math.sin(os.clock() * 2.2) * 0.12, 0)
		m:PivotTo(CFrame.lookAt(pos, V3(look.X, pos.Y, look.Z)) * rel)
	end
	step()
	floats[name] = RunService.Heartbeat:Connect(step)
end

-- every line starts from the same state; o = what this line shows
function LI.reset(o)
	o = o or {}
	for n in pairs(floats) do LI.unfloat(n) end
	LI.clearProps(); LI.ballHide()
	for _, c in ipairs(workspace.FX:GetChildren()) do c:Destroy() end
	for _, m in ipairs(workspace.Cast:GetChildren()) do
		local want = o.balloons and o.balloons[m.Name] or 0
		if (m:GetAttribute("Balloons") or 0) ~= want then m:SetAttribute("Balloons", want) end
	end
	LI.hole("HoleGrey", o.greyHole == true); LI.hole("HoleTop", o.topHole == true)
	LI.stack("FM_Stack", o.stack or 0); LI.stack("FM_Loaf", o.loaf or 0)
	show(S().Blanket, o.blanket == true); show(S().BreadBag, o.loaf ~= nil)
	show(S().FM_TwoBoxes, o.two == true); show(S().FM_Math, o.math == true); show(S().FM_Scale, o.scale == true); show(S().FM_Lunch, false)
	S().FM_Clock.P.SurfaceGui.T.Text = o.time or "12:05"
end

------------------------------------------------------------------ client: balloons above every actor with the Balloons attribute
function LI.client()
	local fx = workspace:WaitForChild("FX")
	local rng = Random.new(2)
	local function ball(parent, name, size, color)
		local p = Instance.new("Part"); p.Name = name; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false
		p.Size = size; p.Color = color; p.Material = Enum.Material.SmoothPlastic; p.Parent = parent
		return p
	end
	local function make()
		local b = ball(fx, "Balloon", V3(1.25, 1.55, 1.25), C3(228, 36, 46)); b.Reflectance = 0.08
		local sm = Instance.new("SpecialMesh"); sm.MeshType = Enum.MeshType.Sphere; sm.Parent = b
		local knot = ball(fx, "Knot", V3(0.2, 0.2, 0.2), C3(176, 20, 32))
		local line = ball(fx, "String", V3(0.05, 0.05, 1), C3(250, 250, 250))
		return {b, knot, line}
	end
	local function destroy(s) for _, p in ipairs(s) do p:Destroy() end end
	local shards = {}
	local function burst(at)
		for _ = 1, 12 do
			local p = ball(fx, "Rubber", V3(0.3, 0.12, 0.22), C3(240, 44, 54))
			shards[#shards + 1] = {p, at, V3(rng:NextNumber(-7, 7), rng:NextNumber(-3, 8), rng:NextNumber(-7, 7)), 0}
		end
		local f = ball(fx, "Flash", V3(1.8, 1.8, 1.8), C3(255, 236, 220)); f.Shape = Enum.PartType.Ball; f.Material = Enum.Material.Neon
		shards[#shards + 1] = {f, at, Vector3.zero, 0, flash = true}
	end
	local sets, stamps = {}, {}
	RunService.RenderStepped:Connect(function(dt)
		local t = workspace:GetServerTimeNow()
		for _, m in ipairs(workspace.Cast:GetChildren()) do
			local root, hand = m:FindFirstChild("HumanoidRootPart"), m:FindFirstChild("LeftHand")
			if root and hand then
				local n = (root.Position.Y > -10) and (m:GetAttribute("Balloons") or 0) or 0
				local list = sets[m]
				if not list then list = {}; sets[m] = list end
				local popped = (m:GetAttribute("PopStamp") or 0) ~= (stamps[m] or 0)
				stamps[m] = m:GetAttribute("PopStamp") or 0
				while #list > n do
					local s = table.remove(list)
					if popped then burst(s[1].Position) end
					destroy(s)
				end
				while #list < n do list[#list + 1] = make() end
				for i, s in ipairs(list) do
					local a = i * 2.39996
					local rad = (n <= 3) and (0.55 * (i - 1)) or (0.3 + 1.25 * math.sqrt((i * 0.618) % 1))
					local hgt = (n <= 3) and (4.6 + (i % 2) * 0.5) or (4.2 + ((i * 0.381) % 1) * 2.5)
					local at = root.Position - root.CFrame.RightVector * 0.6 + V3(math.cos(a) * rad + math.sin(t * 1.3 + i) * 0.14, hgt + math.sin(t * 1.7 + i * 2) * 0.1, math.sin(a) * rad * 0.7)
					s[1].CFrame = CF(at)
					s[2].CFrame = CF(at - V3(0, 0.82, 0))
					local from, to = (hand.CFrame * CF(0, 0, -0.62)).Position, at - V3(0, 0.85, 0)
					s[3].Size = V3(0.05, 0.05, (to - from).Magnitude)
					s[3].CFrame = CFrame.lookAt((from + to) / 2, to)
				end
			end
		end
		for k = #shards, 1, -1 do
			local s = shards[k]; s[4] += dt
			if s.flash then s[1].Size = V3(1, 1, 1) * (1.2 + s[4] * 9); s[1].Transparency = math.min(1, 0.2 + s[4] * 7)
			else s[1].CFrame = CF(s[2] + s[3] * s[4] + V3(0, -14 * s[4] * s[4], 0)) * CFrame.Angles(s[4] * 11, s[4] * 7, 0); s[1].Transparency = math.max(0, (s[4] - 0.25) * 3) end
			if s[4] > 0.6 then s[1]:Destroy(); table.remove(shards, k) end
		end
	end)
end

return LI
