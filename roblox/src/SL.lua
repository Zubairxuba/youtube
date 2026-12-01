-- "The Slide" set (ReplicatedStorage.SL): a playground on its own lot, textured grass, mesh trees and the street's houses behind (MN helpers).
-- Build once in Edit: require(SL).build() -> workspace.Set.SL. Local coords: SL.R(x, z) on the ground, SL.W(x, y, z). The camera side is -z.
-- Pieces: red slide + ladder, sandbox, bench (+ headless animal crackers), three swings (SAM / LEO / DOTTIE), APRIL calendar, height chart,
-- ride board, park clock, REMOVAL sign, memory table (cake + candles, sleeping bag, LAST DAY banner), photo, city truck, hidden FM_S* marks.
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local V3, C3 = Vector3.new, Color3.fromRGB
local SL = {}
SL.O = V3(-175, 0.5, 140)
local FLOOR = 0.9
local RED, WHITE, WOOD, METAL = C3(226, 48, 44), C3(250, 246, 238), C3(156, 108, 68), C3(70, 90, 150)
local SLZ = 10                                  -- slide centre line
local BOT, TOP = V3(-5, 1.9, SLZ), V3(5, 7.9, SLZ)   -- chute surface, local x/z + world y

local function W(x, y, z) return V3(SL.O.X + x, y, SL.O.Z + z) end
SL.W = W
function SL.R(x, z) return W(x, FLOOR, z) end
local function part(parent, name, size, cf, color, mat, shape)
	local p = Instance.new("Part")
	p.Name = name; p.Anchored = true; p.CanCollide = false; p.CastShadow = false; p.Size = size; p.CFrame = cf
	p.Color = color; p.Material = mat or Enum.Material.SmoothPlastic; p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = parent
	return p
end
local function box(parent, name, w, h, d, x, y, z, color, mat) return part(parent, name, V3(w, h, d), CFrame.new(W(x, y, z)), color, mat) end
local function model(parent, name) local m = Instance.new("Model"); m.Name = name; m.Parent = parent; return m end
local function gui(p, ppu, face)
	local sg = Instance.new("SurfaceGui"); sg.Name = "Gui"; sg.Face = face or Enum.NormalId.Front; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = ppu or 80; sg.Parent = p
	return sg
end
local function text(sg, name, y, h, str, color, font, x, w)
	local t = Instance.new("TextLabel"); t.Name = name; t.Position = UDim2.fromScale(x or 0.04, y); t.Size = UDim2.fromScale(w or 0.92, h); t.BackgroundTransparency = 1
	t.TextScaled = true; t.Font = font or Enum.Font.GothamBlack; t.TextColor3 = color or C3(30, 30, 40); t.Text = str; t.Parent = sg
	return t
end
local function rod(parent, name, a, b, thick, color, mat)   -- a part from world point a to b
	return part(parent, name, V3(thick, thick, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), color, mat)
end
local function mark(m, name, x, y, z, w, h, d)
	local mm = model(m, name)
	local p = box(mm, "P", w, h, d, x, y, z, WHITE); p.Transparency = 1; p.CanQuery = false
	mm.PrimaryPart = p
	return mm
end
local function signpost(m, name, x, z, w, h, y, bg)
	local s = model(m, name)
	local board = box(s, "Board", w, h, 0.25, x, y, z, bg)
	for _, dx in ipairs({-w / 2 + 0.3, w / 2 - 0.3}) do box(s, "Leg", 0.28, y - h / 2 - FLOOR, 0.28, x + dx, (y - h / 2 + FLOOR) / 2, z + 0.05, WOOD, Enum.Material.Wood) end
	s.PrimaryPart = board
	return s, board
end

local function kidDrawing(parent, cx, skin, shirt, extra)   -- a drawn kid on the photo (scale coords)
	local function f(x, y, w, h, col, round)
		local fr = Instance.new("Frame"); fr.Position = UDim2.fromScale(x - w / 2, y - h / 2); fr.Size = UDim2.fromScale(w, h); fr.BorderSizePixel = 0; fr.BackgroundColor3 = col; fr.Parent = parent
		if round then local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(round, 0); c.Parent = fr end
		return fr
	end
	f(cx - 0.09, 0.40, 0.012, 0.50, C3(120, 120, 128)); f(cx + 0.09, 0.40, 0.012, 0.50, C3(120, 120, 128))   -- chains
	f(cx, 0.665, 0.22, 0.025, C3(40, 40, 46))                                  -- seat
	f(cx, 0.55, 0.17, 0.19, shirt)
	if extra == "stripes" then for i = 0, 4 do f(cx, 0.485 + i * 0.036, 0.17, 0.013, C3(30, 30, 34)) end end
	f(cx - 0.045, 0.72, 0.05, 0.12, C3(70, 90, 140)); f(cx + 0.045, 0.72, 0.05, 0.12, C3(70, 90, 140))
	local shoe = extra == "dot" and C3(255, 60, 160) or C3(30, 30, 30)
	f(cx - 0.05, 0.795, 0.075, 0.04, shoe, 0.4); f(cx + 0.05, 0.795, 0.075, 0.04, shoe, 0.4)
	f(cx, 0.37, 0.17, 0.14, skin, 0.35)
	f(cx - 0.035, 0.36, 0.018, 0.022, C3(20, 20, 20), 0.5); f(cx + 0.035, 0.36, 0.018, 0.022, C3(20, 20, 20), 0.5)
	f(cx, 0.405, 0.07, 0.012, C3(20, 20, 20), 0.5)
	if extra == "beanie" then f(cx, 0.295, 0.19, 0.055, C3(214, 124, 52), 0.5); f(cx, 0.265, 0.07, 0.03, C3(214, 124, 52), 0.5)
	elseif extra == "dot" then f(cx, 0.30, 0.18, 0.04, C3(40, 26, 20), 0.5); f(cx - 0.1, 0.31, 0.06, 0.05, C3(40, 26, 20), 0.5); f(cx + 0.1, 0.31, 0.06, 0.05, C3(40, 26, 20), 0.5)
	else f(cx, 0.30, 0.18, 0.045, C3(20, 16, 14), 0.5) end
end

---------------------------------------------------------------------------------------------------------- build
function SL.build()
	local set = workspace:FindFirstChild("Set") or Instance.new("Folder", workspace); set.Name = "Set"
	local old = set:FindFirstChild("SL"); if old then old:Destroy() end
	local m = Instance.new("Model"); m.Name = "SL"

	-- ground: lawn, a soft play pad under the slide, a path
	local g = box(m, "Ground", 190, 0.4, 170, 0, FLOOR - 0.2, 0, C3(104, 142, 76), Enum.Material.Grass); g.CanCollide = true
	box(m, "Pad", 40, 0.06, 20, -2, FLOOR + 0.01, 7, C3(178, 142, 104), Enum.Material.Ground)
	box(m, "Path", 150, 0.08, 4, 0, FLOOR + 0.02, 23, C3(192, 186, 176), Enum.Material.Concrete)

	-- the red slide: platform, chute with side rails, exit lip, ladder
	local s = model(m, "Slide")
	local plat = box(s, "Platform", 4.4, 0.4, 4, 7.0, 7.7, SLZ, METAL, Enum.Material.Metal); plat.CanCollide = true
	for _, p in ipairs({{5.2, -1.7}, {8.8, -1.7}, {5.2, 1.7}, {8.8, 1.7}}) do box(s, "Leg", 0.4, 6.6, 0.4, p[1], FLOOR + 3.3, SLZ + p[2], METAL, Enum.Material.Metal) end
	local a, b = W(BOT.X, BOT.Y, SLZ), W(TOP.X, TOP.Y, SLZ)
	local mid, len = (a + b) / 2, (b - a).Magnitude
	local slope = CFrame.lookAt(mid, b)
	part(s, "Chute", V3(3.2, 0.25, len + 0.2), slope * CFrame.new(0, -0.13, 0), RED)
	for _, dx in ipairs({-1.75, 1.75}) do part(s, "Rail", V3(0.35, 1.0, len + 0.2), slope * CFrame.new(dx, 0.3, 0), RED) end
	box(s, "Lip", 2.6, 0.25, 3.2, -6.3, 1.77, SLZ, RED)
	for _, dz in ipairs({-1.75, 1.75}) do box(s, "LipRail", 2.6, 0.7, 0.35, -6.3, 2.1, SLZ + dz, RED) end
	box(s, "LipLeg", 0.4, 0.8, 2.6, -7.0, 1.3, SLZ, METAL, Enum.Material.Metal)
	for _, dz in ipairs({-1.4, 1.4}) do   -- ladder rails + handrails
		rod(s, "LadderRail", W(12.6, FLOOR, SLZ + dz), W(9.1, 7.9, SLZ + dz), 0.3, METAL, Enum.Material.Metal)
		rod(s, "Hand", W(9.1, 7.9, SLZ + dz), W(9.1, 10.2, SLZ + dz), 0.25, C3(240, 196, 60), Enum.Material.Metal)
		rod(s, "HandTop", W(9.1, 10.2, SLZ + dz), W(5.2, 10.2, SLZ + dz), 0.25, C3(240, 196, 60), Enum.Material.Metal)
		rod(s, "Post", W(5.2, 10.2, SLZ + dz), W(5.2, 7.9, SLZ + dz), 0.25, C3(240, 196, 60), Enum.Material.Metal)
	end
	for i = 1, 6 do local u = i / 6.6; box(s, "Rung", 0.7, 0.22, 2.8, 12.6 - 3.5 * u, FLOOR + 7.0 * u, SLZ, C3(240, 196, 60), Enum.Material.Metal) end
	for _, p in ipairs(s:GetDescendants()) do if p:IsA("BasePart") and p.Name ~= "Platform" then p.CanQuery = false end end

	-- sandbox at the foot of the slide: a raised wooden edge people sit on
	local sb = model(m, "Sandbox")
	box(sb, "Sand", 8, 0.3, 7, -12, FLOOR + 0.1, 6.5, C3(232, 204, 142), Enum.Material.Sand)
	for _, e in ipairs({{-12, 2.8, 8.6, 0.8}, {-12, 10.2, 8.6, 0.8}, {-16.3, 6.5, 0.8, 7.4}, {-7.7, 6.5, 0.8, 7.4}}) do box(sb, "Edge", e[3], 1.1, e[4], e[1], FLOOR + 0.55, e[2], WOOD, Enum.Material.WoodPlanks) end
	for i, p in ipairs({{-14.5, 4.4, 0.7}, {-9.6, 8.4, 0.5}}) do box(sb, "Bucket", p[3], 0.8, p[3], p[1], FLOOR + 0.6, p[2], i == 1 and C3(60, 130, 220) or C3(240, 196, 60)) end

	-- ride board: a chalkboard that counts the ages
	local rb, face = signpost(m, "RideBoard", -13, 14.5, 6.4, 3.8, 5.4, C3(40, 58, 52))
	local sg = gui(face, 90)
	text(sg, "Title", 0.03, 0.2, "RIDE COUNTER", C3(255, 214, 90), Enum.Font.GothamBlack)
	text(sg, "Text", 0.26, 0.7, "AGE 9", C3(248, 248, 240), Enum.Font.GothamBlack)
	box(rb, "FrameT", 6.8, 0.25, 0.35, -13, 7.4, 14.45, WOOD, Enum.Material.Wood); box(rb, "FrameB", 6.8, 0.25, 0.35, -13, 3.4, 14.45, WOOD, Enum.Material.Wood)
	mark(m, "FM_SBoard", -13, 5.4, 14.3, 6.4, 3.8, 0.2)

	-- removal sign by the ladder
	local _, rm = signpost(m, "RemovalSign", 15.5, 7.2, 5.6, 3.4, 4.6, C3(255, 206, 40))
	local sg2 = gui(rm, 90)
	text(sg2, "A", 0.05, 0.28, "SLIDE REMOVAL", C3(30, 30, 30))
	text(sg2, "B", 0.36, 0.2, "TODAY", C3(190, 30, 30))
	text(sg2, "C", 0.58, 0.38, "1:00 PM", C3(30, 30, 30))
	mark(m, "FM_SSign", 15.5, 4.6, 7.0, 5.6, 3.4, 0.2)

	-- park clock on a pole
	local ck = model(m, "Clock")
	box(ck, "Pole", 0.6, 8.6, 0.6, 18, FLOOR + 4.3, 15.5, C3(46, 60, 52), Enum.Material.Metal)
	local cf = box(ck, "Face", 5.4, 2.8, 0.5, 18, 10.4, 15.4, C3(24, 28, 34))
	box(ck, "Cap", 5.9, 0.35, 0.8, 18, 12.0, 15.4, C3(46, 60, 52), Enum.Material.Metal)
	text(gui(cf, 90), "Time", 0.08, 0.84, "12:00", C3(255, 84, 74), Enum.Font.Code)
	ck.PrimaryPart = cf
	mark(m, "FM_SClock", 18, 10.4, 15.0, 5.4, 2.8, 0.2)

	-- bench (Dottie's) with the cracker box and headless animal crackers
	local bn = model(m, "Bench")
	local seat = box(bn, "Seat", 7.4, 0.35, 2.2, -23, FLOOR + 1.9, 6, C3(60, 120, 84), Enum.Material.WoodPlanks); seat.CanCollide = true
	box(bn, "Back", 7.4, 1.5, 0.3, -23, FLOOR + 3.4, 7.25, C3(60, 120, 84), Enum.Material.WoodPlanks)
	for _, dx in ipairs({-3.3, 3.3}) do box(bn, "LegS", 0.35, 1.8, 2.0, -23 + dx, FLOOR + 0.9, 6, C3(46, 46, 56), Enum.Material.Metal); box(bn, "LegB", 0.3, 2.6, 0.3, -23 + dx, FLOOR + 2.4, 7.3, C3(46, 46, 56), Enum.Material.Metal) end
	local cr = model(m, "Crackers")
	local cb = box(cr, "Box", 1.4, 1.5, 0.6, -19.8, FLOOR + 2.85, 6.4, C3(214, 40, 44))
	local sgc = gui(cb, 120); text(sgc, "A", 0.06, 0.4, "ANIMAL", C3(255, 230, 90)); text(sgc, "B", 0.5, 0.4, "CRACKERS", C3(255, 255, 255))
	local TAN = C3(226, 170, 96)
	for i = 0, 2 do   -- animals standing on the seat, seen from the side: body, four legs, tail; only the first still has its head
		local x, y = -21.35 + i * 0.85, FLOOR + 2.55
		box(cr, "Body", 0.54, 0.3, 0.14, x, y, 5.15, TAN)
		for _, lx in ipairs({-0.21, -0.08, 0.08, 0.21}) do box(cr, "Leg", 0.08, 0.3, 0.12, x + lx, y - 0.28, 5.15, TAN) end
		box(cr, "Tail", 0.2, 0.07, 0.1, x + 0.35, y + 0.14, 5.15, TAN)
		box(cr, "Neck", 0.14, 0.2, 0.12, x - 0.24, y + 0.2, 5.15, i == 0 and TAN or C3(250, 214, 150))
		if i == 0 then
			part(cr, "Head1", V3(0.14, 0.34, 0.34), CFrame.new(W(x - 0.3, y + 0.4, 5.15)) * CFrame.Angles(0, math.rad(90), 0), TAN, nil, Enum.PartType.Cylinder)
			box(cr, "Eye1", 0.05, 0.05, 0.04, x - 0.34, y + 0.45, 5.05, C3(70, 40, 20))
		end
	end
	mark(m, "FM_SCrackers", -20.3, FLOOR + 2.5, 5.4, 2.8, 1.2, 1.4)
	mark(m, "FM_SFeet", -23, 2.05, 4.1, 2.8, 1.1, 0.8)

	-- swings: three seats, three names
	local sw = model(m, "Swings")
	local sx, sz = 27, 17
	for _, dx in ipairs({-6.6, 6.6}) do
		rod(sw, "LegA", W(sx + dx, FLOOR, sz - 2.6), W(sx + dx, 10.4, sz), 0.45, METAL, Enum.Material.Metal)
		rod(sw, "LegB", W(sx + dx, FLOOR, sz + 2.6), W(sx + dx, 10.4, sz), 0.45, METAL, Enum.Material.Metal)
	end
	box(sw, "Bar", 14, 0.45, 0.45, sx, 10.4, sz, METAL, Enum.Material.Metal)
	for i, n in ipairs({"SAM", "LEO", "DOTTIE"}) do
		local x = sx + (i - 2) * 4.1
		local one = model(sw, "Swing" .. i)
		for _, dx in ipairs({-0.85, 0.85}) do box(one, "Chain", 0.12, 7.3, 0.12, x + dx, 6.65, sz, C3(150, 150, 156), Enum.Material.Metal) end
		one.PrimaryPart = box(one, "Seat", 2.1, 0.28, 1.0, x, 3.0, sz, C3(40, 40, 46))
		local tag = box(one, "Tag", 2.5, 0.8, 0.15, x, 2.45, sz - 0.5, i == 3 and C3(255, 150, 200) or C3(255, 236, 160))
		text(gui(tag, 100), "N", 0.04, 0.92, n, C3(40, 30, 40), Enum.Font.PermanentMarker)
	end
	mark(m, "FM_SSwings", sx, 4.2, sz - 0.8, 11.5, 4.4, 0.2)
	mark(m, "FM_SSwingD", sx + 4.1, 3.6, sz - 0.8, 3.4, 3.2, 0.2)
	local _, cal = signpost(m, "Calendar", 36.5, 12.5, 3.6, 3.8, 4.6, C3(250, 248, 240))
	local sgk = gui(cal, 90)
	local bar = Instance.new("Frame"); bar.Size = UDim2.fromScale(1, 0.3); bar.BorderSizePixel = 0; bar.BackgroundColor3 = C3(214, 52, 52); bar.Parent = sgk
	text(sgk, "M", 0.02, 0.26, "APRIL", C3(255, 255, 255)); text(sgk, "D", 0.38, 0.56, "12", C3(40, 40, 50))
	mark(m, "FM_SApril", 36.5, 4.6, 12.3, 3.6, 3.8, 0.2)

	-- height chart: Sam's mark one inch above Leo's
	local hc = model(m, "HeightChart")
	local post = box(hc, "Post", 1.7, 7.4, 0.35, -33, FLOOR + 3.7, 11, C3(240, 214, 150), Enum.Material.Wood)
	for i = 0, 22 do box(hc, "Tick", i % 4 == 0 and 0.8 or 0.45, 0.06, 0.06, -33.4, FLOOR + 0.6 + i * 0.29, 10.8, C3(80, 56, 36)) end
	for _, e in ipairs({{"SAM", 5.95, C3(255, 214, 40)}, {"LEO", 5.45, C3(90, 170, 250)}}) do
		box(hc, "Mark" .. e[1], 3.4, 0.12, 0.12, -32.1, e[2], 10.75, e[3], Enum.Material.SmoothPlastic)
		local tg = box(hc, "Tag" .. e[1], 1.5, 0.45, 0.14, -30.2, e[2] + (e[1] == "SAM" and 0.2 or -0.2), 10.75, e[3])
		text(gui(tg, 120), "N", 0.02, 0.96, e[1], C3(30, 30, 40), Enum.Font.PermanentMarker)
	end
	hc.PrimaryPart = post
	mark(m, "FM_SChart", -31.6, 5.7, 10.5, 4.6, 2.2, 0.2)

	-- memory table: birthday cake + candles, sleeping bag, LAST DAY banner
	local tb = model(m, "Table")
	box(tb, "Top", 6, 0.3, 3, 50, FLOOR + 2.5, 2, C3(250, 246, 238), Enum.Material.WoodPlanks)
	for _, dx in ipairs({-2.6, 2.6}) do box(tb, "Leg", 0.35, 2.4, 2.4, 50 + dx, FLOOR + 1.2, 2, WOOD, Enum.Material.Wood) end
	local ckm = model(m, "Cake")
	local UPR = CFrame.Angles(0, 0, math.rad(90))
	part(ckm, "Plate", V3(0.15, 3.0, 3.0), CFrame.new(W(50, FLOOR + 2.75, 2)) * UPR, C3(250, 250, 250), nil, Enum.PartType.Cylinder)
	ckm.PrimaryPart = part(ckm, "Base", V3(1.2, 2.4, 2.4), CFrame.new(W(50, FLOOR + 3.4, 2)) * UPR, C3(255, 168, 196), nil, Enum.PartType.Cylinder)
	part(ckm, "Icing", V3(0.22, 2.5, 2.5), CFrame.new(W(50, FLOOR + 4.05, 2)) * UPR, C3(255, 246, 236), nil, Enum.PartType.Cylinder)
	for i = 1, 10 do
		local an = (i - 1) / 10 * math.pi * 2
		local c = model(ckm, "Candle" .. i)
		box(c, "Stick", 0.14, 0.7, 0.14, 50 + math.cos(an) * 0.85, FLOOR + 4.5, 2 + math.sin(an) * 0.85, i % 2 == 0 and C3(80, 170, 250) or C3(255, 214, 60))
		local fl = part(c, "Flame", V3(0.2, 0.3, 0.2), CFrame.new(W(50 + math.cos(an) * 0.85, FLOOR + 5.0, 2 + math.sin(an) * 0.85)), C3(255, 170, 40), Enum.Material.Neon, Enum.PartType.Ball)
		fl.Size = V3(0.24, 0.24, 0.24)
	end
	mark(m, "FM_SCake", 50, FLOOR + 4.1, 1.2, 3.4, 2.6, 0.2)
	local bag = model(m, "SleepBag")
	box(bag, "Mat", 5.2, 0.5, 2.6, 43, FLOOR + 0.3, 1, C3(66, 118, 212), Enum.Material.Fabric)
	box(bag, "Flap", 3.2, 0.2, 2.7, 42.1, FLOOR + 0.62, 1, C3(240, 90, 80), Enum.Material.Fabric)
	box(bag, "Pillow", 1.3, 0.5, 1.9, 44.8, FLOOR + 0.75, 1, WHITE, Enum.Material.Fabric)
	part(bag, "Teddy", V3(0.8, 0.8, 0.8), CFrame.new(W(43.8, FLOOR + 1.15, 1)), C3(170, 116, 70), Enum.Material.Fabric, Enum.PartType.Ball)
	part(bag, "TeddyHead", V3(0.55, 0.55, 0.55), CFrame.new(W(43.8, FLOOR + 1.75, 1)), C3(170, 116, 70), Enum.Material.Fabric, Enum.PartType.Ball)
	box(bag, "Mat2", 5.2, 0.5, 2.6, 43, FLOOR + 0.3, 3.9, C3(70, 170, 100), Enum.Material.Fabric)
	box(bag, "Flap2", 3.2, 0.2, 2.7, 42.1, FLOOR + 0.62, 3.9, C3(240, 196, 60), Enum.Material.Fabric)
	box(bag, "Pillow2", 1.3, 0.5, 1.9, 44.8, FLOOR + 0.75, 3.9, WHITE, Enum.Material.Fabric)
	mark(m, "FM_SBag", 43, FLOOR + 0.9, 1.9, 5.6, 1.6, 5.2)
	local bnr = model(m, "LastDay")
	local ban = box(bnr, "Banner", 8.4, 2.0, 0.2, 50, 7.4, 7, C3(60, 110, 200))
	for _, dx in ipairs({-4.4, 4.4}) do box(bnr, "Pole", 0.3, 7.6, 0.3, 50 + dx, FLOOR + 3.8, 7.05, WOOD, Enum.Material.Wood) end
	local sgb = gui(ban, 80); text(sgb, "A", 0.04, 0.92, "LAST DAY OF SCHOOL!", C3(255, 240, 120))
	mark(m, "FM_SLastDay", 50, 7.4, 6.8, 8.4, 2.0, 0.2)

	-- the photo of three kids on the swings (hidden until SL.photo(true); stands in Dottie's lap, tipped to the camera)
	local ph = model(m, "Photo")
	local pcf = CFrame.new(W(-23, FLOOR + 3.0, 2.9)) * CFrame.Angles(math.rad(-6), 0, 0)
	ph.PrimaryPart = part(ph, "Card", V3(2.7, 3.2, 0.12), pcf, C3(252, 250, 244))
	local inner = part(ph, "Pic", V3(2.45, 2.95, 0.06), pcf * CFrame.new(0, 0, -0.08), C3(150, 205, 250))
	local sgp = gui(inner, 120); sgp.LightInfluence = 0.35
	local sky = Instance.new("Frame"); sky.Size = UDim2.fromScale(1, 1); sky.BorderSizePixel = 0; sky.BackgroundColor3 = C3(160, 210, 250); sky.Parent = sgp
	local gr = Instance.new("Frame"); gr.Position = UDim2.fromScale(0, 0.8); gr.Size = UDim2.fromScale(1, 0.2); gr.BorderSizePixel = 0; gr.BackgroundColor3 = C3(110, 170, 84); gr.Parent = sky
	local beam = Instance.new("Frame"); beam.Position = UDim2.fromScale(0, 0.13); beam.Size = UDim2.fromScale(1, 0.025); beam.BorderSizePixel = 0; beam.BackgroundColor3 = C3(70, 90, 150); beam.Parent = sky
	kidDrawing(sky, 0.18, C3(92, 60, 42), C3(244, 244, 248), "stripes")
	kidDrawing(sky, 0.5, C3(234, 184, 146), C3(255, 210, 0), "beanie")
	kidDrawing(sky, 0.82, C3(120, 80, 60), C3(180, 140, 230), "dot")
	text(sgp, "Cap", 0.86, 0.12, "LEO  SAM  ME", C3(255, 255, 255), Enum.Font.PermanentMarker)
	mark(m, "FM_SPhoto", -23, FLOOR + 3.0, 2.7, 2.7, 3.2, 0.1)

	-- the city truck (drives in from +x)
	local tr = model(m, "Truck")
	local ORANGE = C3(248, 130, 30)
	local function tb2(n, w, h, d, x, y, z, c, mat) return box(tr, n, w, h, d, x, y, z, c, mat) end
	tr.PrimaryPart = tb2("Bed", 10, 0.8, 5.4, 32, FLOOR + 2.0, 3, C3(60, 62, 70), Enum.Material.Metal)
	tb2("Cab", 4.4, 5.0, 5.4, 24.8, FLOOR + 4.1, 3, ORANGE); tb2("Win", 0.15, 1.9, 4.4, 22.55, FLOOR + 5.2, 3, C3(150, 205, 240), Enum.Material.Glass)
	tb2("WinS", 2.4, 1.9, 0.15, 24.6, FLOOR + 5.2, 0.25, C3(150, 205, 240), Enum.Material.Glass)
	tb2("Bumper", 0.5, 0.8, 5.6, 22.4, FLOOR + 1.9, 3, C3(60, 62, 70))
	local side = tb2("Side", 10, 2.4, 0.3, 32, FLOOR + 3.6, 0.5, ORANGE); tb2("Side2", 10, 2.4, 0.3, 32, FLOOR + 3.6, 5.5, ORANGE); tb2("Back", 0.3, 2.4, 5.0, 37, FLOOR + 3.6, 3, ORANGE)
	local sgt = gui(side, 70); text(sgt, "A", 0.06, 0.5, "CITY PARKS", C3(30, 30, 36)); text(sgt, "B", 0.56, 0.4, "REMOVAL CREW", C3(255, 255, 255))
	part(tr, "Beacon", V3(0.9, 0.7, 0.9), CFrame.new(W(24.8, FLOOR + 6.95, 3)), C3(255, 190, 30), Enum.Material.Neon)
	rod(tr, "Crane", W(29, FLOOR + 2.4, 3), W(35.5, FLOOR + 8.6, 3), 0.6, C3(240, 196, 60), Enum.Material.Metal)
	for _, wx in ipairs({25, 30.5, 35}) do for _, wz in ipairs({0.45, 5.55}) do part(tr, "Wheel", V3(0.9, 2.4, 2.4), CFrame.new(W(wx, FLOOR + 1.2, wz)) * CFrame.Angles(0, math.rad(90), 0), C3(26, 26, 30), nil, Enum.PartType.Cylinder) end end
	for _, p in ipairs(tr:GetDescendants()) do if p:IsA("BasePart") then p.CanQuery = false end end

	-- background: trees and houses from the street kit, built around this lot
	local MN = require(RS.MN:Clone())
	MN.O = SL.O
	local f = model(m, "Back")
	local looks = {
		{col = C3(222, 208, 178), roof = C3(122, 80, 66), door = C3(52, 102, 130), shutter = C3(78, 112, 128)},
		{col = C3(158, 180, 156), roof = C3(70, 78, 94), door = C3(170, 78, 62), shutter = C3(232, 228, 214)},
		{col = C3(204, 146, 124), roof = C3(82, 66, 60), door = C3(40, 66, 104), shutter = C3(236, 230, 216)},
		{col = C3(148, 170, 188), roof = C3(122, 80, 66), door = C3(198, 156, 66), shutter = C3(58, 86, 120)},
	}
	for i = 1, 6 do MN.house(f, "H" .. i, -84 + (i - 1) * 33, 46, 1, 18, 13 + i % 2, 14, looks[(i % 4) + 1]) end
	for i = 1, 5 do local l = table.clone(looks[(i + 1) % 4 + 1]); l.far = true; MN.house(f, "F" .. i, -66 + (i - 1) * 33, -62, -1, 18, 13, 14, l) end
	MN.fence(f, "Fence", -88, 90, 29)
	for i = 0, 10 do   -- trees: just behind the fence, behind the houses, and both ends (clear of the play area)
		local x = -80 + i * 16
		MN.green(f, "Oak", x + 6, 33 + (i * 5) % 5, 0.75 + (i % 3) * 0.14)
		MN.green(f, i % 3 == 0 and "Pine" or "Oak", x, 68 + (i * 7) % 12, 1.7 + (i % 4) * 0.2)
		MN.green(f, i % 4 == 0 and "Pine" or "Oak", x + 4, -80 - (i * 7) % 10, 1.7 + (i % 3) * 0.2)
	end
	for _, side2 in ipairs({-1, 1}) do
		for i = 0, 7 do
			MN.green(f, "Oak", side2 * (64 + (i * 5) % 9), -46 + i * 12, 1.1 + (i % 3) * 0.22)
			MN.green(f, i % 3 == 0 and "Pine" or "Oak", side2 * (86 + (i * 7) % 8), -56 + i * 15, 1.9)
		end
	end
	for i, p in ipairs({{-52, 18}, {-3, 28}, {44, 25}, {-58, -8}, {54, -6}}) do MN.green(f, i % 2 == 0 and "Bush" or "Bush", p[1], p[2], 1.2) end
	for _, d in ipairs(f:GetDescendants()) do if d:IsA("BasePart") then d.CanCollide = false; d.CanQuery = false end end
	m.Parent = set
	SL.photo(false); SL.truck(false); SL.banner(false)
	return m
end

---------------------------------------------------------------------------------------------------------- runtime
local function S() return workspace.Set.SL end
local K = nil
local function kit() K = K or require(RS.Kit); return K end

function SL.board(str) S().RideBoard.Board.Gui.Text.Text = str end
function SL.clock(str) S().Clock.Face.Gui.Time.Text = str end
local function show(m, on)
	if m:IsA("BasePart") then m.Transparency = on and 0 or 1 end
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then d.Transparency = on and 0 or 1 elseif d:IsA("SurfaceGui") then d.Enabled = on end
	end
end
function SL.photo(on) show(S().Photo, on) end
function SL.banner(on) show(S().LastDay, on) end
function SL.landmark(name, on) show(S()[name], on) end   -- "Clock" / "Calendar": hide one that would show half-cut or off-story
function SL.bite(whole)   -- the last whole animal cracker loses its head (whole = true puts it back)
	show(S().Crackers.Head1, whole == true); show(S().Crackers.Eye1, whole == true)
end
function SL.cake(n)   -- n candles lit (10 = all); -1 = no cake at all
	local c = S().Cake
	show(c, n >= 0)
	if n >= 0 then for i = 1, 10 do show(c["Candle" .. i], i <= n) end end
end

-- a point on the slide: t = 0 the bottom of the chute, 1 the top (world position of the surface)
function SL.chute(t) local p = BOT:Lerp(TOP, t); return W(p.X, p.Y, SLZ) end
local tweens = {}
local function seatAt(name, surf, face, tilt)
	local m = kit().actor(name); local r = m.HumanoidRootPart; local hum = m:FindFirstChildOfClass("Humanoid")
	local at = surf + V3(0, hum.HipHeight * 0.3 + r.Size.Y / 2 + 0.15, 0)
	local cf = CFrame.lookAt(at, at + V3(face, 0, -0.5)) * CFrame.Angles(tilt or 0, 0, 0)
	m:PivotTo(cf * r.CFrame:ToObjectSpace(m:GetPivot()))
end
local function take(name)   -- hold an actor by code (anchored, seated) until the next K.place
	local m = kit().actor(name)
	m.HumanoidRootPart.Anchored = true
	for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then p.AssemblyLinearVelocity = Vector3.zero end end
	kit().noFidget(name)
	m:SetAttribute("Sitting", true)
	if tweens[name] then tweens[name]:Disconnect(); tweens[name] = nil end
end
-- put an actor on the chute at t, facing "down" (-x) or "up" (+x: the back to the bottom, ready to be pushed)
function SL.sitOn(name, t, facing)
	take(name); kit().anim(name, "sit", 0.1)
	seatAt(name, SL.chute(t), facing == "up" and 1 or -1, math.rad(facing == "up" and 22 or -18))
end
local function tween(name, dur, fn)
	local t0 = os.clock()
	tweens[name] = RunService.Heartbeat:Connect(function()
		local u = math.clamp((os.clock() - t0) / dur, 0, 1)
		fn(u)
		if u >= 1 then tweens[name]:Disconnect(); tweens[name] = nil end
	end)
end
-- slide down from t0 to the lip, accelerating
function SL.ride(name, dur, from)
	take(name); kit().anim(name, "sit", 0.1)
	from = from or 1
	tween(name, dur, function(u)
		local e = u * u * (0.55) + u * 0.45
		local t = from + (-0.16 - from) * e
		local surf = t >= 0 and SL.chute(t) or SL.chute(0) + V3(t * 10, 0, 0)
		seatAt(name, surf, -1, t >= 0 and math.rad(-18) or 0)
	end)
end
-- move an actor already on the chute (facing up) from t a to t b
function SL.push(name, a, b, dur)
	tween(name, dur, function(u) local e = u * u * (3 - 2 * u); seatAt(name, SL.chute(a + (b - a) * e), 1, math.rad(22)) end)
end
-- the push UP the slide: the rider sits facing up, the pusher walks up the chute behind. Both turned a little toward the camera (-z).
function SL.pushPair(rider, pusher, a, b, dur)
	take(rider); take(pusher)
	local k = kit(); k.anim(rider, "sit", 0.1)
	local pm = k.actor(pusher); pm:SetAttribute("Sitting", nil); k.anim(pusher, "idle", 0.1)
	local function apply(t)
		local m = k.actor(rider); local r = m.HumanoidRootPart; local hum = m:FindFirstChildOfClass("Humanoid")
		local at = SL.chute(t) + V3(0, hum.HipHeight * 0.3 + r.Size.Y / 2 + 0.15, 0)
		m:PivotTo(CFrame.lookAt(at, at + V3(1, 0, -0.45)) * CFrame.Angles(math.rad(14), 0, 0) * r.CFrame:ToObjectSpace(m:GetPivot()))
		local tp = t - 0.3
		local feet
		if tp >= 0 then feet = SL.chute(tp) else feet = W(math.max(-9.4, -5 + tp * 12), tp > -0.2 and 1.9 or 1.15, SLZ) end
		local pr = pm.HumanoidRootPart; local ph = pm:FindFirstChildOfClass("Humanoid")
		local pat = feet + V3(0, ph.HipHeight + pr.Size.Y / 2, 0)
		pm:PivotTo(CFrame.lookAt(pat, pat + V3(1, 0, -0.45)) * pr.CFrame:ToObjectSpace(pm:GetPivot()))
	end
	apply(a)
	if dur and dur > 0 then tween(rider, dur, function(u) apply(a + (b - a) * u * u * (3 - 2 * u)) end) end
end

-- stand an actor on an exact spot, held (ladder, platform): feet = world point under the feet
function SL.stand(name, feet, lookAt)
	take(name); local k = kit(); local m = k.actor(name)
	m:SetAttribute("Sitting", nil)
	local r = m.HumanoidRootPart; local hum = m:FindFirstChildOfClass("Humanoid")
	local at = feet + V3(0, hum.HipHeight + r.Size.Y / 2, 0)
	m:PivotTo(CFrame.lookAt(at, V3(lookAt.X, at.Y, lookAt.Z)) * r.CFrame:ToObjectSpace(m:GetPivot()))
	k.anim(name, "idle", 0.1)
end
-- climb the ladder from the ground toward the platform (u0..u1 of the way up)
function SL.climb(name, dur, u0, u1)
	local k = kit(); take(name); local m = k.actor(name); m:SetAttribute("Sitting", nil)
	k.anim(name, "walk", 0.1)
	local r = m.HumanoidRootPart; local hum = m:FindFirstChildOfClass("Humanoid")
	tween(name, dur, function(u)
		local v = (u0 or 0) + ((u1 or 1) - (u0 or 0)) * u
		local at = W(13.0 - 3.9 * v, FLOOR + 7.0 * v, SLZ) + V3(0, hum.HipHeight + r.Size.Y / 2, 0)
		m:PivotTo(CFrame.lookAt(at, at + V3(-1, 0, 0)) * r.CFrame:ToObjectSpace(m:GetPivot()))
	end)
end

-- an actor grows in front of the camera, feet staying on the ground (anchored; stage() restores the scale)
function SL.grow(name, feet, lookAt, from, to, dur)
	local m = kit().actor(name)
	local t0 = os.clock()
	local function apply(u) m:ScaleTo(from + (to - from) * u); SL.stand(name, feet, lookAt) end
	apply(0)
	if tweens[name .. "_grow"] then tweens[name .. "_grow"]:Disconnect() end
	tween(name .. "_grow", dur, function(u) apply(u * u * (3 - 2 * u)) end)
end

-- split sneakers on the ground (two halves of each shoe flung apart, socks showing)
function SL.splitShoes(center)
	local old = workspace.FX:FindFirstChild("SplitShoes"); if old then old:Destroy() end
	local m = Instance.new("Model"); m.Name = "SplitShoes"
	for i, dx in ipairs({-1.5, 1.5}) do
		for j, dz in ipairs({-0.55, 0.55}) do
			local cf = CFrame.new(center + V3(dx + (j - 1.5) * 0.5, 0.35, dz)) * CFrame.Angles(0, math.rad(i * 35 + j * 20), math.rad((j - 1.5) * 50))
			part(m, "Top", V3(1.3, 0.75, 0.9), cf, C3(40, 120, 255))
			part(m, "Sole", V3(1.45, 0.28, 1.0), cf * CFrame.new(0, -0.48, 0), C3(250, 250, 250))
			part(m, "Lace", V3(0.18, 0.12, 0.96), cf * CFrame.new((j - 1.5) * 0.55, 0.43, 0), C3(255, 230, 60))
		end
	end
	m.PrimaryPart = m:FindFirstChild("Top"); m.Parent = workspace.FX
	return m
end
-- two shoes pop off an actor's feet and fly out
function SL.popShoes(name)
	local m = kit().actor(name)
	for i, side in ipairs({"LeftFoot", "RightFoot"}) do
		local f = m[side]; local dir = i == 1 and -1 or 1
		local s = Instance.new("Model"); s.Name = "Popped" .. i
		local top = part(s, "Top", V3(1.3, 0.7, 1.6), f.CFrame, C3(40, 120, 255))
		local sole = part(s, "Sole", V3(1.45, 0.3, 1.75), f.CFrame * CFrame.new(0, -0.45, 0), C3(250, 250, 250))
		s.PrimaryPart = top; s.Parent = workspace.FX
		local from = f.Position; local t0 = os.clock()
		local c; c = RunService.Heartbeat:Connect(function()
			local t = os.clock() - t0
			if not s.Parent then c:Disconnect() return end
			local y = math.max(FLOOR + 0.4, from.Y + 9 * t - 14 * t * t)
			local landed = y <= FLOOR + 0.41 and t > 0.3
			local cf = CFrame.new(from.X + dir * math.min(t, 0.9) * 3.4, y, from.Z - math.min(t, 0.9) * 2.2) * CFrame.Angles(landed and 0 or t * 11, 0, landed and 0 or t * 7 * dir)
			top.CFrame = cf; sole.CFrame = cf * CFrame.new(0, -0.45, 0)
			if landed then c:Disconnect() end
		end)
	end
end

-- the empty DOTTIE swing sways
local swayConn
function SL.sway(dur)
	if swayConn then swayConn:Disconnect() end
	local one = S().Swings.Swing3
	local parts = {}
	for _, p in ipairs(one:GetChildren()) do if p:IsA("BasePart") then p:SetAttribute("Base", p:GetAttribute("Base") or p.CFrame); parts[#parts + 1] = p end end
	local hinge = CFrame.new(one.Seat:GetAttribute("Base").Position + V3(0, 7.4, 0))
	local t0 = os.clock()
	swayConn = RunService.Heartbeat:Connect(function()
		local t = os.clock() - t0
		local ang = t < dur and math.sin(t * 2.6) * 0.28 or 0
		for _, p in ipairs(parts) do p.CFrame = hinge * CFrame.Angles(ang, 0, 0) * hinge:Inverse() * p:GetAttribute("Base") end
		if t >= dur then swayConn:Disconnect() end
	end)
end

-- city truck: on=false hides it far below; on=true parks it; drive = seconds to roll in from the right
function SL.truck(on, drive)
	local T = S().Truck
	local home = T:GetAttribute("Home")
	if not home then home = T:GetPivot(); T:SetAttribute("Home", home) end
	if not on then T:PivotTo(home + V3(0, -400, 0)) return end
	if not drive then T:PivotTo(home) return end
	local t0 = os.clock()
	local c; c = RunService.Heartbeat:Connect(function()
		local u = math.clamp((os.clock() - t0) / drive, 0, 1)
		T:PivotTo(home + V3(48 * (1 - u) ^ 2, 0, 0))
		if u >= 1 then c:Disconnect() end
	end)
end

function SL.reset()
	SL.photo(false); SL.truck(false); SL.banner(false); SL.cake(10); SL.bite(true); SL.landmark("Clock", true); SL.landmark("Calendar", true); SL.board("AGE 9"); SL.clock("12:00")
	for name, c in pairs(tweens) do c:Disconnect(); tweens[name] = nil end
	if swayConn then swayConn:Disconnect() end
	local one = S().Swings.Swing3
	for _, p in ipairs(one:GetChildren()) do if p:IsA("BasePart") and p:GetAttribute("Base") then p.CFrame = p:GetAttribute("Base") end end
end
return SL
