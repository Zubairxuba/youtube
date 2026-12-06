-- "Whoever Is Ignored All Day Gets Erased" props, built at RUNTIME into workspace.FX by the Part (K.clearFX removes them each line).
-- eraser(): the villain. chalk(): the outline round a kid's feet. banner(), library(), crumb(), spot(), headphones().
local TS = game:GetService("TweenService")
local Run = game:GetService("RunService")
local M = {}
local V3, C3, CF, CFA = Vector3.new, Color3.fromRGB, CFrame.new, CFrame.Angles
local GREY, DARK, PINK, STEEL = C3(132, 134, 140), C3(28, 26, 30), C3(238, 128, 150), C3(188, 192, 200)

local function P(parent, name, size, cf, color, mat, shape)
	local p = Instance.new("Part"); p.Name = name; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CastShadow = true
	if shape then p.Shape = shape end
	p.Size = size; p.CFrame = cf; p.Color = color; p.Material = mat or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth; p.Parent = parent
	return p
end
M.P = P
local function text(p, face, str, color, ppu, font)
	local g = Instance.new("SurfaceGui"); g.Face = face; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud = ppu or 60; g.LightInfluence = 0.2; g.Parent = p
	local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(0.94, 0.94); t.Position = UDim2.fromScale(0.03, 0.03); t.BackgroundTransparency = 1
	t.TextScaled = true; t.TextWrapped = true; t.Text = str; t.Font = font or Enum.Font.GothamBlack; t.TextColor3 = color; t.Parent = g
	return t
end
M.text = text

---------------------------------------------------------------- the Eraser: ~11 studs, front = -Z of its base CFrame (feet on the floor)
-- returns a rig: rig.base (CFrame), rig.yaw (head turn, rad), rig.armL / rig.armR (rad, + = forward), rig.ph (step phase), rig.bob, rig.apply()
function M.eraser(base, parent)
	local m = Instance.new("Model"); m.Name = "Eraser"
	local parts = {}
	local function add(kind, name, size, rel, color, mat, shape)
		local p = P(m, name, size, rel, color, mat, shape); parts[#parts + 1] = {p, rel, kind}; return p
	end
	local up = CFA(0, 0, math.pi / 2)   -- cylinders stand upright
	for s, k in pairs({[-1] = "legL", [1] = "legR"}) do
		add(k, "Leg", V3(4.4, 0.8, 0.8), CF(s * 0.65, 2.4, 0) * up, GREY, nil, Enum.PartType.Cylinder)
		add(k, "Foot", V3(1.1, 0.5, 1.6), CF(s * 0.65, 0.25, -0.3), DARK)
	end
	add(nil, "Torso", V3(4.0, 2.5, 2.5), CF(0, 6.4, 0) * up, GREY, nil, Enum.PartType.Cylinder)
	add(nil, "Hips", V3(2.3, 2.3, 2.3), CF(0, 4.6, 0), GREY, nil, Enum.PartType.Ball)
	add(nil, "Chest", V3(2.7, 2.7, 2.7), CF(0, 8.2, 0), GREY, nil, Enum.PartType.Ball)
	add(nil, "Collar", V3(0.6, 1.5, 1.5), CF(0, 9.5, 0) * up, STEEL, Enum.Material.Metal, Enum.PartType.Cylinder)
	add("head", "Head", V3(2.3, 2.3, 2.3), CF(0, 10.7, -0.15), GREY, nil, Enum.PartType.Ball)
	add("head", "Crown", V3(0.9, 1.9, 1.9), CF(0, 11.5, -0.15) * up, GREY, nil, Enum.PartType.Cylinder)
	for _, s in ipairs({-1, 1}) do
		add("head", "Socket", V3(0.55, 0.7, 0.3), CF(s * 0.45, 10.85, -1.2), DARK)
		add("head", "Glint", V3(0.12, 0.12, 0.05), CF(s * 0.45, 10.8, -1.37), C3(255, 190, 205), Enum.Material.Neon)
	end
	for s, k in pairs({[-1] = "armL", [1] = "armR"}) do
		add(k, "Arm", V3(4.6, 0.6, 0.6), CF(s * 1.75, 6.4, 0) * up, GREY, nil, Enum.PartType.Cylinder)
		add(k, "Cuff", V3(0.5, 1.0, 1.0), CF(s * 1.75, 4.1, 0) * up, STEEL, Enum.Material.Metal, Enum.PartType.Cylinder)
		add(k, "Hand", V3(1.5, 1.6, 0.9), CF(s * 1.75, 3.0, 0), PINK)
		for i = -1, 1 do add(k, "Finger", V3(0.42, 1.3, 0.42), CF(s * 1.75 + i * 0.5, 1.75, 0), PINK) end
	end
	m.Parent = parent or workspace.FX
	local rig = {m = m, base = base, yaw = 0, armL = 0.12, armR = 0.12, ph = 0, bob = 0, lean = 0}
	function rig.apply()
		local root = CF(0, rig.bob, 0) * rig.base * CFA(-rig.lean, 0, 0)
		for _, q in ipairs(parts) do
			local p, rel, k = q[1], q[2], q[3]
			if k == "head" then rel = CF(0, 10.7, 0) * CFA(0, rig.yaw, 0) * CF(0, -10.7, 0) * rel
			elseif k == "armL" or k == "armR" then
				local H = V3(k == "armL" and -1.75 or 1.75, 8.6, 0)
				rel = CF(H) * CFA(rig[k], 0, 0) * CF(-H) * rel
			elseif k == "legL" or k == "legR" then
				local H = V3(k == "legL" and -0.65 or 0.65, 4.6, 0)
				rel = CF(H) * CFA(math.sin(rig.ph) * 0.4 * (k == "legL" and 1 or -1), 0, 0) * CF(-H) * rel
			end
			p.CFrame = root * rel
		end
	end
	rig.apply()
	return rig
end

---------------------------------------------------------------- crumbs
local rng = Random.new(7)
function M.crumb(pos, s, parent)   -- a ragged pile of rubber shavings: small tilted flakes, no round shapes
	s = s or 0.28
	local yaw = rng:NextNumber() * 6
	local main = P(parent or workspace.FX, "Crumb", V3(s * 0.8, s * 0.45, s * 0.55), CF(pos) * CFA(0.2, yaw, 0.35), PINK)
	for i, q in ipairs({{0.55, 0.25, 0.45}, {-0.6, 0.1, 0.35}, {0.2, -0.55, 0.4}, {-0.25, 0.5, 0.28}, {0.8, -0.35, 0.22}}) do
		P(main, "Bit", V3(s * q[3], s * q[3] * 0.6, s * q[3] * 1.1), CF(pos) * CF(q[1] * s, -s * 0.08, q[2] * s) * CFA(rng:NextNumber(), rng:NextNumber() * 6, rng:NextNumber()), i % 2 == 0 and PINK or C3(222, 108, 132))
	end
	return main
end
function M.setCrumb(c, tr) c.Transparency = tr; for _, d in ipairs(c:GetChildren()) do if d:IsA("BasePart") then d.Transparency = tr end end end
-- drops one crumb from `from` to height floorY
function M.drop(from, floorY, s)
	local c = M.crumb(from, s)
	for _, d in ipairs(c:GetChildren()) do d:Destroy() end
	TS:Create(c, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Position = V3(from.X + rng:NextNumber() - 0.5, floorY + 0.1, from.Z + rng:NextNumber() - 0.5)}):Play()
	return c
end

---------------------------------------------------------------- chalk outline: 12 segments on the floor round `c` (floor point)
local N = 12
function M.chalk(c, rx, rz, n, glow, parent)
	local m = Instance.new("Model"); m.Name = "Chalk"
	local o = {m = m, segs = {}, c = c}
	for i = 1, N do
		local a0, a1 = (i - 1) / N * math.pi * 2 + math.pi / 2, i / N * math.pi * 2 + math.pi / 2
		local function J(k) return 1 + ((k % N) * 37 % 7 - 3) * 0.045 end
		local p0 = c + V3(math.cos(a0) * rx * J(i - 1), 0.08, math.sin(a0) * rz * J(i - 1))
		local p1 = c + V3(math.cos(a1) * rx * J(i), 0.08, math.sin(a1) * rz * J(i))
		local s = P(m, "Seg", V3(0.18, 0.08, (p1 - p0).Magnitude * 0.97), CFrame.lookAt((p0 + p1) / 2, p1), C3(250, 250, 246))
		s.CastShadow = false
		o.segs[i] = s
	end
	function o.show(k, lit)
		for i, s in ipairs(o.segs) do s.Transparency = i <= k and 0 or 1; s.Material = lit and Enum.Material.Neon or Enum.Material.SmoothPlastic end
		o.k = k
	end
	function o.draw(to, dur)   -- segments appear one after another
		local from = o.k or 0
		for i = from + 1, to do task.delay((i - from - 1) * dur / math.max(1, to - from), function() if o.segs[i].Parent then o.segs[i].Transparency = 0 end end) end
		o.k = to
	end
	function o.crack(dur)   -- the pieces jump off the floor and fall apart
		for i, s in ipairs(o.segs) do
			if s.Transparency < 1 then
				local out = V3(s.Position.X - c.X, 0, s.Position.Z - c.Z).Unit
				s.Material = Enum.Material.Neon
				TS:Create(s, TweenInfo.new(dur * 0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {CFrame = (s.CFrame + out * 1.1 + V3(0, 0.9 + (i % 3) * 0.5, 0)) * CFA(rng:NextNumber(-1.4, 1.4), rng:NextNumber(-1, 1), rng:NextNumber(-1.4, 1.4))}):Play()
				task.delay(dur * 0.45, function()
					if s.Parent then TS:Create(s, TweenInfo.new(dur * 0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Position = s.Position + out * 0.7 - V3(0, 1.1 + (i % 3) * 0.5, 0), Transparency = 1}):Play() end
				end)
			end
		end
	end
	o.show(n or N, glow)
	m.Parent = parent or workspace.FX
	return o
end

---------------------------------------------------------------- a pale spot on the pavement (where somebody was erased)
function M.spot(c, d, parent)
	local s = P(parent or workspace.FX, "PaleSpot", V3(0.06, d, d), CF(c + V3(0, 0.05, 0)) * CFA(0, 0, math.pi / 2), C3(232, 230, 222), nil, Enum.PartType.Cylinder)
	s.CastShadow = false
	return s
end

---------------------------------------------------------------- the rule banner (tall, so it fits the 9:16 strip); cf = centre, text faces cf's LookVector
function M.banner(cf, w, h, parent)
	local m = Instance.new("Model"); m.Name = "RuleBanner"
	local cloth = P(m, "Cloth", V3(w, h, 0.2), cf, C3(150, 26, 34))
	local top = P(m, "Top", V3(w * 0.94, h * 0.78, 0.05), cf * CF(0, h * 0.09, -0.13), C3(150, 26, 34))
	local sub = P(m, "Sub", V3(w * 0.7, h * 0.14, 0.05), cf * CF(0, -h * 0.4, -0.13), C3(150, 26, 34))
	text(top, Enum.NormalId.Front, "WHOEVER IS\nIGNORED\nALL DAY\nGETS ERASED", C3(255, 250, 240), 60)
	text(sub, Enum.NormalId.Front, "AT SUNSET", C3(255, 214, 120), 60)
	P(m, "Rod", V3(w + 0.6, 0.25, 0.3), cf * CF(0, h / 2, 0), DARK)
	m.PrimaryPart = cloth; m.Parent = parent or workspace.FX
	return m
end

---------------------------------------------------------------- headphones welded to a head (call after the actor is placed)
function M.headphones(head, color)
	local m = Instance.new("Model"); m.Name = "Phones"
	local s = head.Size
	local function w(name, size, rel, col, shape)
		local p = P(m, name, size, head.CFrame * rel, col, nil, shape); p.Anchored = false; p.Massless = true
		local wc = Instance.new("WeldConstraint"); wc.Part0 = head; wc.Part1 = p; wc.Parent = p
		return p
	end
	local x = s.X * 0.36 + 0.28
	for _, side in ipairs({-1, 1}) do
		w("Cup", V3(0.45, 1.05, 1.05), CF(side * x, 0, 0), color or C3(30, 110, 220), Enum.PartType.Cylinder)
		w("Strut", V3(0.2, s.Y * 0.6, 0.25), CF(side * x, s.Y * 0.36, 0), DARK)
	end
	w("Band", V3(x * 2, 0.22, 0.3), CF(0, s.Y * 0.66, 0), DARK)
	m.Parent = head.Parent
	return m
end

---------------------------------------------------------------- the library corner: its own tall room. o = floor-centre CFrame; back wall at +Z, doorway at -X
function M.library(o, parent)
	local m = Instance.new("Model"); m.Name = "Library"
	local function Q(name, size, rel, color, mat) return P(m, name, size, o * rel, color, mat) end
	local wall, wood = C3(150, 122, 100), C3(98, 62, 40)
	local f = Q("Floor", V3(30, 0.4, 26), CF(0, -0.2, 0), C3(110, 70, 52), Enum.Material.WoodPlanks); f.CanCollide = true; f.CanQuery = true
	Q("Ceiling", V3(30, 0.4, 26), CF(0, 30, 0), wall)
	Q("Back", V3(30, 30, 0.6), CF(0, 15, 13), wall).CanQuery = true
	Q("Front", V3(30, 30, 0.6), CF(0, 15, -13), wall)
	Q("Left", V3(0.6, 30, 26), CF(-15, 15, 0), wall)
	Q("Right", V3(0.6, 30, 26), CF(15, 15, 0), wall)
	local cols = {C3(170, 52, 46), C3(52, 92, 140), C3(70, 122, 70), C3(196, 150, 60), C3(110, 70, 130), C3(220, 214, 196)}
	local r = Random.new(11)
	for _, sx in ipairs({-9.5, 9.5}) do   -- two bookcases on the back wall
		Q("Case", V3(8, 11, 0.4), CF(sx, 5.5, 12.4), wood, Enum.Material.Wood)
		for row = 0, 4 do
			Q("Shelf", V3(8, 0.25, 1.4), CF(sx, 0.4 + row * 2.2, 11.7), wood, Enum.Material.Wood)
			local x = -3.7
			while x < 3.5 do
				local w, h = r:NextNumber(0.25, 0.6), r:NextNumber(1.2, 1.9)
				Q("Book", V3(w, h, 1.0), CF(sx + x + w / 2, 0.55 + row * 2.2 + h / 2, 11.8), cols[r:NextInteger(1, #cols)])
				x += w + 0.04
			end
		end
	end
	local glass = Q("Window", V3(7, 9, 0.2), CF(0, 7, 12.6), C3(110, 132, 156), Enum.Material.Neon)
	for _, x in ipairs({-3.6, 0, 3.6}) do Q("Mullion", V3(0.3, 9.4, 0.3), CF(x, 7, 12.4), wood) end
	for _, y in ipairs({2.4, 7, 11.6}) do Q("Rail", V3(7.4, 0.3, 0.3), CF(0, y, 12.4), wood) end
	-- doorway on the left wall: black hall behind a heavy frame
	Q("DoorDark", V3(0.2, 15.4, 6), CF(-14.6, 7.7, 0), C3(12, 10, 14))
	for _, z in ipairs({-3.3, 3.3}) do Q("Jamb", V3(0.6, 15.8, 0.6), CF(-14.4, 7.9, z), wood) end
	Q("Lintel", V3(0.6, 0.8, 7.2), CF(-14.4, 15.8, 0), wood)
	Q("Table", V3(6, 0.4, 3), CF(5, 3, 3), wood, Enum.Material.Wood)
	for _, sx in ipairs({-2.6, 2.6}) do for _, sz in ipairs({-1.2, 1.2}) do Q("Leg", V3(0.3, 2.8, 0.3), CF(5 + sx, 1.4, 3 + sz), wood) end end
	local lamp = Q("Lamp", V3(0.9, 0.6, 0.9), CF(6.5, 4.6, 3), C3(255, 214, 140), Enum.Material.Neon)
	Q("Stem", V3(0.15, 1.2, 0.15), CF(6.5, 3.8, 3), DARK)
	local L = Instance.new("PointLight"); L.Range = 16; L.Brightness = 1.1; L.Color = C3(255, 200, 130); L.Parent = lamp
	local dl = Q("DoorLamp", V3(0.2, 0.2, 0.2), CF(-9.5, 9, -2.5), wall); dl.Transparency = 1
	local D = Instance.new("PointLight"); D.Range = 12; D.Brightness = 2.2; D.Color = C3(222, 232, 255); D.Parent = dl
	m.Parent = parent or workspace.FX
	return m, glass
end

return M
