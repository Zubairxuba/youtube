-- "The Footprints" set (ReplicatedStorage.FP). Built once in Edit: require(FP).build() -> workspace.Set.FP.
-- Snowy Birch Street + frozen pond far from every other set (origin z -900). Camera side is -z (screen-right = -x).
-- Walk geography on x: Sam's porch (x 53) -> near shore (x 31 = pond edge) -> Sam's 30 prints toward -x -> Pip (10 past print 30).
-- Every story state is a runtime toggle; FP.reset(o) puts the set back for a line.
local V3, C3, CF = Vector3.new, Color3.fromRGB, CFrame.new
local RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local MN = require(RS:WaitForChild("MN"))
local FP = {}

local O = V3(0, 0, -900)
local function W(x, y, z) return O + V3(x, y, z) end
FP.W = W
local SNOWY, ICEY = 0.9, 0.8
FP.SNOWY, FP.ICEY = SNOWY, ICEY
local STEP = 2.2                       -- measured walk step (K.STRIDE.walk 6.5)
local E = 30                           -- x of print 1, just inside the pond edge (31)
local function px(i) return E - (i - 1) * STEP end
FP.px = px
FP.PIPX = px(30) - 22                  -- where Pip stands (about -55.8): room for the 10-long sled to slide up to him
FP.SLEDEND = -48                       -- sled centre when the slide stops beside Pip
FP.HAULM = {34, 12.4}                  -- Mom on the haul spot (off the print line, far side from the camera)
FP.HAULL = {39.4, 9.0}                 -- Leo holds the rope end, offset so the rope passes beside Mom
local DECK = ICEY + 0.85               -- sled deck top
FP.DECK = DECK

local WHITE, SNOW, ICE = C3(248, 250, 255), C3(222, 232, 246), C3(176, 208, 232)
local PRINT, WOOD, RED, ROPE = C3(104, 122, 158), C3(158, 104, 62), C3(204, 40, 40), C3(190, 140, 80)

local function S() return workspace.Set:FindFirstChild("FP") end
local function model(parent, name) local m = Instance.new("Model"); m.Name = name; m.Parent = parent; return m end
local function part(parent, name, size, cf, color, mat, shape)
	local p = Instance.new("Part")
	p.Name = name; p.Anchored = true; p.CanCollide = false; p.Size = size; p.CFrame = cf; p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic; p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = parent
	return p
end
local function box(m, name, w, h, d, x, y, z, color, mat) return part(m, name, V3(w, h, d), CF(W(x, y, z)), color, mat) end
local function ghost(p) p.CanQuery = false; p.CastShadow = false; return p end
local function ball(m, name, s, x, y, z, color, mat)
	local p = part(m, name, V3(s, s, s), CF(W(x, y, z)), color, mat, Enum.PartType.Ball); return p
end
-- a flat oval lying on the ground (long axis along x before yaw)
local function oval(m, name, len, wid, x, y, z, yaw, color, th)
	local p = part(m, name, V3(len, th or 0.05, wid), CF(W(x, y, z)) * CFrame.Angles(0, yaw or 0, 0), color)
	local sm = Instance.new("SpecialMesh"); sm.MeshType = Enum.MeshType.Sphere; sm.Scale = V3(1, 2.2, 1); sm.Parent = p
	return ghost(p)
end
local function text(p, str, color, ppu, bg, face)
	local sg = Instance.new("SurfaceGui"); sg.Face = face or Enum.NormalId.Front; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = ppu or 80; sg.LightInfluence = 1; sg.Parent = p
	local t = Instance.new("TextLabel"); t.Name = "T"; t.Size = UDim2.fromScale(1, 1); t.BackgroundTransparency = bg and 0 or 1; if bg then t.BackgroundColor3 = bg end
	t.TextScaled = true; t.Font = Enum.Font.GothamBlack; t.TextColor3 = color; t.Text = str; t.Parent = sg
	local pad = Instance.new("UIPadding"); pad.PaddingLeft = UDim.new(0.04, 0); pad.PaddingRight = UDim.new(0.04, 0); pad.PaddingTop = UDim.new(0.05, 0); pad.PaddingBottom = UDim.new(0.05, 0); pad.Parent = t
	return t
end
-- invisible focus mark for inserts (unique FM_FP_ names)
local function mark(m, name, w, h, d, x, y, z)
	local mm = model(m, "FM_FP_" .. name)
	local p = part(mm, "P", V3(w, h, d), CF(W(x, y, z)), WHITE); p.Transparency = 1; ghost(p)
	mm.PrimaryPart = p
	return mm
end
-- one footprint (sole + heel), walking toward `dir` (radians, 0 = toward -x)
local function foot(m, x, y, z, scale, dir)
	local c, s = math.cos(dir or 0), math.sin(dir or 0)
	oval(m, "Sole", 0.95 * scale, 0.62 * scale, x - c * 0.18 * scale, y + 0.025, z + s * 0.18 * scale, dir, PRINT)
	oval(m, "Heel", 0.44 * scale, 0.48 * scale, x + c * 0.58 * scale, y + 0.025, z - s * 0.58 * scale, dir, PRINT)
end
-- a trail of prints from (x0, z0) to (x1, z1), alternating left / right, spacing `step`
local function trail(m, x0, z0, x1, z1, step, scale, side, y, name)
	local d = V3(x1 - x0, 0, z1 - z0); local n = math.floor(d.Magnitude / step)
	local u = d.Unit; local nrm = V3(-u.Z, 0, u.X)
	local dir = math.atan2(u.Z, -u.X)
	for i = 0, n do
		local at = V3(x0, 0, z0) + u * (i * step) + nrm * ((i % 2 == 0) and side or -side)
		local g = model(m, (name or "P") .. i)
		local yy = y or ((at.X < 31 and at.X > -101 and math.abs(at.Z) < 36) and ICEY or SNOWY)
		foot(g, at.X, yy, at.Z, scale, dir)
	end
	return n + 1
end

local function snowBank(m, x, z, len, yaw)
	local p = part(m, "Bank", V3(len, 1.1, 2.6), CF(W(x, SNOWY, z)) * CFrame.Angles(0, yaw or 0, 0), WHITE, Enum.Material.Snow)
	local sm = Instance.new("SpecialMesh"); sm.MeshType = Enum.MeshType.Sphere; sm.Parent = p
	ghost(p)
end
local function pine(m, x, z, s)
	local src = game:GetService("ServerStorage").Scenery.Pine
	local p = src:Clone(); p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CastShadow = false
	p.Size = src.Size * s
	p.CFrame = CF(W(x, SNOWY + p.Size.Y / 2 - 0.3, z)) * CFrame.Angles(0, math.rad((x * 37 + z * 53) % 360), 0)
	p.Parent = m
	for k = 1, 3 do   -- snow caps on the boughs
		local u = 0.35 + k * 0.17
		local c = part(m, "Cap", V3(p.Size.X * (1.12 - u), p.Size.Y * 0.06, p.Size.Z * (1.12 - u)), CF(W(x, SNOWY + p.Size.Y * (u + 0.03), z)), WHITE, Enum.Material.Snow)
		local sm = Instance.new("SpecialMesh"); sm.MeshType = Enum.MeshType.Sphere; sm.Parent = c
		ghost(c)
	end
end
local function house(m, name, x, zf, w, look)
	local old = MN.O; MN.O = V3(0, 0.5, -900)
	MN.house(m, name, x, zf, 1, w, 13, 14, look)
	MN.O = old
end

------------------------------------------------------------------ sled (built flat at the origin, moved with PivotTo; +x = rear)
local function buildSled(parent, name)
	local m = model(parent, name)
	local deck = box(m, "Deck", 10, 0.25, 3.6, 0, DECK - 0.125, 0, WOOD, Enum.Material.WoodPlanks); m.PrimaryPart = deck
	for k = -1, 1 do box(m, "Slat", 10.02, 0.04, 0.12, 0, DECK + 0.01, k * 0.9, C3(120, 76, 44), Enum.Material.Wood) end
	for _, s in ipairs({-1, 1}) do
		box(m, "Runner", 10.4, 0.18, 0.28, 0, ICEY + 0.1, s * 1.5, RED, Enum.Material.Metal)
		part(m, "Curl", V3(1.5, 0.18, 0.28), CF(W(-5.6, ICEY + 0.55, s * 1.5)) * CFrame.Angles(0, 0, math.rad(-42)), RED, Enum.Material.Metal)
		for _, x in ipairs({-3.4, 0, 3.4}) do box(m, "Post", 0.22, DECK - ICEY - 0.3, 0.22, x, (ICEY + DECK) / 2 - 0.05, s * 1.5, RED, Enum.Material.Metal) end
	end
	for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then ghost(p); p.CastShadow = true end end
	local a = Instance.new("Attachment"); a.Name = "Tie"; a.Position = V3(4.9, 0, 1.7); a.Parent = deck
	m.WorldPivot = CF(W(0, DECK - 0.125, 0))
	return m
end

------------------------------------------------------------------ build (Edit only)
function FP.build()
	local set = workspace:FindFirstChild("Set")
	local old = set:FindFirstChild("FP"); if old then old:Destroy() end
	local test = set:FindFirstChild("FPTEST"); if test then test:Destroy() end
	local m = model(set, "FP")

	-- ground: snow slabs AROUND the pond (no snow under the ice), ice top lower than the snow
	local g = model(m, "Ground")
	local function slab(name, x0, x1, z0, z1, top, col, mat)
		local p = box(g, name, x1 - x0, 1.4, z1 - z0, (x0 + x1) / 2, top - 0.7, (z0 + z1) / 2, col, mat); p.CanCollide = true
		return p
	end
	slab("SnowNear", 31, 260, -150, 130, SNOWY, SNOW, Enum.Material.Snow)
	slab("SnowFar", -220, -101, -150, 130, SNOWY, SNOW, Enum.Material.Snow)
	slab("SnowFront", -101, 31, -150, -36, SNOWY, SNOW, Enum.Material.Snow)
	slab("SnowBack", -101, 31, 36, 130, SNOWY, SNOW, Enum.Material.Snow)
	slab("Ice", -101, 31, -36, 36, ICEY, ICE, Enum.Material.Ice).Reflectance = 0.04
	local rng = Random.new(7)
	for i = 1, 90 do   -- thin snow dusting on the ice, clear of the print line
		local x, z = rng:NextNumber(-96, 28), rng:NextNumber(4.5, 33) * (rng:NextNumber() < 0.5 and -1 or 1)
		oval(g, "Dust", rng:NextNumber(2, 9), rng:NextNumber(1, 4), x, ICEY + 0.003 * (i % 5), z, rng:NextNumber(0, 3), SNOW, 0.03)
	end
	local bank = model(m, "Bank")
	for x = -98, 28, 5 do
		snowBank(bank, x, 37, 6.5); snowBank(bank, x, -37.4, 6.5)
	end
	for z = -32, 32, 5 do
		snowBank(bank, -101.8, z, 6.5, math.pi / 2)
	end

	-- houses + porch
	local hs = model(m, "Houses")
	house(hs, "Sam", 58, 12, 18, {col = C3(232, 210, 172), roof = WHITE, ridge = WHITE, door = RED, shutter = C3(150, 60, 56), mat = Enum.Material.Plaster})
	house(hs, "Pip", -120, 12, 16, {col = C3(160, 186, 206), roof = WHITE, ridge = WHITE, door = C3(52, 110, 84), shutter = C3(236, 230, 216), mat = Enum.Material.Plaster})
	house(hs, "Side", 84, 30, 18, {col = C3(184, 150, 190), roof = WHITE, ridge = WHITE, door = C3(60, 90, 140), shutter = C3(236, 230, 216), mat = Enum.Material.Plaster})
	house(hs, "Back", 108, -2, 16, {col = C3(214, 192, 142), roof = WHITE, ridge = WHITE, door = C3(48, 112, 104), shutter = C3(66, 96, 130), mat = Enum.Material.Plaster})
	for _, p in ipairs(hs:GetDescendants()) do   -- winter: no flower boxes, no summer shrubs
		if p:IsA("MeshPart") or p.Name:find("Flower") or p.Name:find("Bloom") then p:Destroy() end
	end
	local deck = box(hs, "PorchDeck", 13, 0.6, 5.2, 56, SNOWY + 0.3, 9.4, C3(150, 110, 78), Enum.Material.WoodPlanks); deck.CanCollide = true
	for _, x in ipairs({50, 62}) do box(hs, "PorchPost", 0.4, 7.4, 0.4, x, SNOWY + 4.3, 7.2, WHITE, Enum.Material.Wood) end
	box(hs, "PorchRoof", 13.8, 0.4, 5.8, 56, SNOWY + 8.2, 9.2, WHITE, Enum.Material.Snow)
	local old = MN.O; MN.O = V3(0, 0.5, -900)
	MN.fence(hs, "VigFence", 38, 66, -24.4)
	MN.fence(hs, "FarFence", -118, -104, -6)
	MN.fence(hs, "BackFence", 44, 76, 42)
	MN.lamp(hs, "LampA", 70, -6); MN.lamp(hs, "LampB", 44, 34); MN.lamp(hs, "LampC", -108, -18)
	MN.O = old

	-- pines all around the horizon
	local tr = model(m, "Trees")
	for i = 0, 46 do
		local x = -150 + i * 6.6
		pine(tr, x, 52 + (i * 7) % 11, 1.3 + (i % 3) * 0.35); pine(tr, x + 3.2, 74 + (i * 5) % 13, 2.0 + (i % 2) * 0.4)
		pine(tr, x + 1.5, -92 - (i * 11) % 17, 1.8 + (i % 3) * 0.3)
	end
	for i = 0, 16 do
		pine(tr, -138 - (i % 3) * 9, -76 + i * 9.5, 1.7 + (i % 3) * 0.3)
		pine(tr, 212 + (i % 3) * 9, -76 + i * 9.5, 2.2 + (i % 2) * 0.4)
	end
	for _, c in ipairs({{70, 20, 1.0}, {45, 27, 1.15}, {-104, 28, 1.2}, {-107, -30, 1.0}}) do pine(tr, c[1], c[2], c[3]) end

	-- gate sign (line 1)
	local sg = model(m, "Sign")
	box(sg, "PostA", 0.35, 3.2, 0.35, 40.2, SNOWY + 1.6, 9.2, WOOD, Enum.Material.Wood)
	box(sg, "PostB", 0.35, 3.2, 0.35, 45.8, SNOWY + 1.6, 9.2, WOOD, Enum.Material.Wood)
	local face = box(sg, "Board", 7.2, 2.9, 0.3, 43, SNOWY + 3.6, 9.0, C3(36, 78, 142), Enum.Material.Wood)
	text(face, "THE SNOW SHOWS\nTOMORROW", WHITE, 70)
	box(sg, "Cap", 7.6, 0.35, 0.6, 43, SNOWY + 5.2, 9.0, WHITE, Enum.Material.Snow)
	mark(m, "Sign", 7.6, 5.4, 4.4, 43, SNOWY + 2.7, 7.0)

	-- SCHOOL arrow beside the next-morning prints (line 28)
	local sc = model(m, "SchoolSign")
	box(sc, "Post", 0.35, 3.0, 0.35, 42.4, SNOWY + 1.5, 1.7, WOOD, Enum.Material.Wood)
	text(box(sc, "Face", 4.4, 1.6, 0.3, 42.4, SNOWY + 3.5, 1.5, C3(255, 210, 40), Enum.Material.Wood), "SCHOOL", C3(24, 24, 28), 70)
	box(sc, "Cap", 4.8, 0.3, 0.6, 42.4, SNOWY + 4.45, 1.5, WHITE, Enum.Material.Snow)
	mark(m, "School", 7.5, 5.0, 5, 45, SNOWY + 2.4, -1.0)
	-- Sam's front doorway (line 27): a warm dark opening shown when the door is swung away
	local sd = assert(m.Houses:FindFirstChild("SamDoor", true), "SamDoor part missing")
	local way = model(m, "Doorway")
	ghost(part(way, "Dark", V3(sd.Size.X, sd.Size.Y, 0.08), sd.CFrame * CF(0, 0, -0.14), C3(70, 46, 36)))

	-- notice board (line 5)
	local nb = model(m, "Board212")
	for _, x in ipairs({32.6, 39.4}) do box(nb, "Post", 0.35, 3.4, 0.35, x, SNOWY + 1.7, 11.4, WOOD, Enum.Material.Wood) end
	local nf = box(nb, "Face", 7.6, 4.0, 0.3, 36, SNOWY + 4.2, 11.2, C3(250, 244, 224), Enum.Material.Wood)
	text(nf, "TRIED ANOTHER WAY: 212\nWALKED IT ANYWAY: 212", C3(190, 24, 24), 60)
	box(nb, "Cap", 8.0, 0.35, 0.6, 36, SNOWY + 6.4, 11.2, WHITE, Enum.Material.Snow)
	mark(m, "Board", 7.8, 4.4, 0.3, 36, SNOWY + 4.2, 10.9)

	-- prints
	local pr = model(m, "Prints")
	local yard = model(pr, "Yard"); trail(yard, 50.4, 6.6, 32.4, 0.6, 2.2, 1, 0.6, SNOWY, "Y")
	local s30 = model(pr, "Sam30")
	for i = 1, 30 do local p = model(s30, "P" .. i); foot(p, px(i), ICEY, (i % 2 == 1) and -0.65 or 0.65, 1, 0) end
	local pip = model(pr, "Pip")
	trail(pip, -112, 8, -101.5, 3, 1.5, 0.62, 0.42, SNOWY, "A"); trail(pip, -100, 2.6, FP.PIPX - 1.2, 0.1, 1.5, 0.62, 0.42, ICEY, "B")
	local vig = model(pr, "Vig")   -- shoe prints ONLY beside the dog, the bike and the sled
	trail(vig, 40, -32.8, 62, -32.8, 2.2, 1, 0.6, SNOWY, "V")
	local nsam = model(pr, "NewSam"); trail(nsam, 52, 5.0, 46, -30, 2.2, 1, 0.6, SNOWY, "N")
	local npip = model(pr, "NewPip"); trail(npip, 48, 4.0, 41.8, -30, 1.5, 0.5, 0.36, SNOWY, "T")
	local cp = model(pr, "Crowd")
	local lines = model(pr, "Lines")   -- two sled runner lines: "Out" print 30 -> Pip, "Back" Pip -> near shore
	local function runner(name, pts)
		local f = model(lines, name)
		local total = 0
		for k = 1, #pts - 1 do total += (pts[k + 1] - pts[k]).Magnitude end
		local done = 0
		for k = 1, #pts - 1 do
			local d = pts[k + 1] - pts[k]; local n = math.floor(d.Magnitude / 1.5); local u = d.Unit; local nrm = V3(-u.Z, 0, u.X)
			for i = 0, n do
				for _, s in ipairs({-1.5, 1.5}) do
					local at = pts[k] + u * (i * 1.5) + nrm * s
					local seg = ghost(part(f, "L" .. i, V3(1.6, 0.045, 0.3), CF(W(at.X, ICEY + 0.03, at.Z)) * CFrame.Angles(0, math.atan2(-u.Z, u.X), 0), C3(88, 108, 148)))
					seg:SetAttribute("U", (done + i * 1.5) / total)
				end
			end
			done += d.Magnitude
		end
	end
	runner("Out", {V3(px(30) + 0.6, 0, 0), V3(FP.SLEDEND, 0, 0)})
	runner("Back", {V3(FP.SLEDEND, 0, 0), V3(-30, 0, 7), V3(24, 0, 7)})
	local tags = model(m, "Tags")
	for _, i in ipairs({10, 20, 30}) do
		local x = px(i)   -- beside its print on the near side, a step behind it, so no body hides the number
		box(tags, "Stick", 0.14, 0.7, 0.14, x + 2.3, ICEY + 0.35, -1.7, WOOD, Enum.Material.Wood)
		text(box(tags, "Tag" .. i, 1.45, 1.05, 0.12, x + 2.3, ICEY + 1.2, -1.7, C3(255, 216, 40)), tostring(i), C3(20, 20, 24), 90)
		mark(m, "P" .. i, 3.4, 2.6, 3.4, x, ICEY + 1.0, 0.7)
	end
	mark(m, "P25", 3.6, 0.4, 3.6, px(25), ICEY + 0.2, 0)
	mark(m, "PrintsFar", 40, 0.4, 5, px(21), ICEY + 0.2, 0)       -- print 30 and the smooth ice beyond
	mark(m, "PrintsEnd", 9, 0.5, 4, px(30) - 1.8, ICEY + 0.2, 0)
	mark(m, "PrintsPip", 26, 0.6, 6, FP.PIPX + 10, ICEY + 0.3, 0)
	mark(m, "Lines", 18, 0.4, 7, -10, ICEY + 0.2, 3.6)
	mark(m, "TinyPrints", 11, 0.6, 3.5, FP.PIPX - 5, ICEY + 0.3, 0.6)
	mark(m, "YardPrints", 9, 0.5, 4, 40, SNOWY + 0.2, 3.4)
	mark(m, "NewPrints", 9, 0.5, 8, 41, SNOWY + 0.2, -6.5)
	mark(m, "NewBoth", 8, 0.5, 9, 38, SNOWY + 0.2, -9)

	-- vignette: dog, bike, Leo's sled leaning on his fence
	local dog = model(m, "Dog")
	local brown, dark = C3(186, 128, 70), C3(96, 62, 38)
	box(dog, "Body", 3.0, 1.4, 1.4, 44, SNOWY + 1.6, -27, brown, Enum.Material.Fabric)
	box(dog, "Head", 1.4, 1.3, 1.3, 42.2, SNOWY + 2.8, -27.1, brown, Enum.Material.Fabric)
	box(dog, "Snout", 0.7, 0.55, 0.7, 41.3, SNOWY + 2.55, -27.1, C3(214, 170, 120), Enum.Material.Fabric)
	box(dog, "Nose", 0.2, 0.25, 0.3, 40.9, SNOWY + 2.75, -27.1, C3(20, 16, 16))
	for _, dz in ipairs({-0.5, 0.5}) do
		box(dog, "Ear", 0.35, 0.8, 0.4, 42.5, SNOWY + 3.55, -27.1 + dz, dark, Enum.Material.Fabric)
		box(dog, "Eye", 0.12, 0.22, 0.2, 41.45, SNOWY + 3.05, -27.1 + dz * 0.6, C3(18, 16, 20))
		box(dog, "LegF", 0.4, 1.0, 0.4, 43.0, SNOWY + 0.5, -27 + dz, brown, Enum.Material.Fabric)
		box(dog, "LegB", 0.4, 1.0, 0.4, 45.1, SNOWY + 0.5, -27 + dz, brown, Enum.Material.Fabric)
	end
	part(dog, "Tail", V3(1.3, 0.3, 0.3), CF(W(46.0, SNOWY + 2.5, -27)) * CFrame.Angles(0, 0, math.rad(48)), dark, Enum.Material.Fabric)
	box(dog, "Collar", 0.3, 0.3, 1.4, 42.9, SNOWY + 2.15, -27.05, C3(40, 120, 220))
	mark(m, "Dog", 8, 4.2, 4, 43.6, SNOWY + 1.8, -28.4)
	local bike = model(m, "Bike")
	local function wheel(x)
		for k = 0, 15 do
			local a = k / 16 * math.pi * 2
			part(bike, "Tyre", V3(0.62, 0.22, 0.22), CF(W(x + math.cos(a) * 1.35, SNOWY + 1.46 + math.sin(a) * 1.35, -26.4)) * CFrame.Angles(0, 0, a + math.pi / 2), C3(30, 30, 34))
		end
		for k = 0, 3 do part(bike, "Spoke", V3(2.6, 0.06, 0.06), CF(W(x, SNOWY + 1.46, -26.4)) * CFrame.Angles(0, 0, k * math.pi / 4), C3(190, 195, 205), Enum.Material.Metal) end
	end
	wheel(50.6); wheel(54.8)
	local function tube(x0, y0, x1, y1)
		local a, b = W(x0, SNOWY + y0, -26.4), W(x1, SNOWY + y1, -26.4)
		part(bike, "Tube", V3(0.22, 0.22, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), C3(40, 150, 210), Enum.Material.Metal)
	end
	tube(50.6, 1.46, 52.4, 1.46); tube(52.4, 1.46, 51.8, 3.2); tube(51.8, 3.2, 54.2, 3.0); tube(52.4, 1.46, 54.2, 3.0); tube(54.2, 3.0, 54.8, 1.46); tube(50.6, 1.46, 51.8, 3.2); tube(54.2, 3.0, 54.0, 3.8)
	box(bike, "Seat", 0.9, 0.2, 0.4, 51.7, SNOWY + 3.4, -26.4, C3(30, 30, 34))
	box(bike, "Bars", 0.2, 0.2, 1.4, 54.0, SNOWY + 3.9, -26.4, C3(30, 30, 34))
	local lean = buildSled(m, "SledFence")
	lean:ScaleTo(0.62)
	lean:PivotTo(CF(W(52.7, SNOWY + 0.66, -29.6)))
	mark(m, "BikeSled", 14, 5.2, 4, 56.4, SNOWY + 2.2, -28.4)

	-- the story sled (hidden until line 16)
	buildSled(m, "Sled")

	-- cracks: under Sam (line 18) and round Pip (line 9): dark jagged segments revealed from the centre outward
	for _, spot in ipairs({{"Crack", px(25), 0, 4}, {"CrackPip", FP.PIPX, 0, 12}}) do
		local crack = model(m, spot[1])
		local cr = Random.new(spot[4])
		for a = 0, 6 do
			local ang = a / 7 * math.pi * 2 + 0.3
			local at = V3(spot[2], 0, spot[3])
			for j = 1, 6 do
				ang += cr:NextNumber(-0.7, 0.7)
				local len = cr:NextNumber(0.7, 1.4)
				local nxt = at + V3(math.cos(ang), 0, math.sin(ang)) * len
				local mid = (at + nxt) / 2
				local seg = ghost(part(crack, "C", V3(len + 0.1, 0.04, 0.22 - j * 0.018), CF(W(mid.X, ICEY + 0.035, mid.Z)) * CFrame.Angles(0, -ang, 0), C3(28, 52, 92)))
				seg:SetAttribute("U", j / 6)
				at = nxt
			end
		end
	end
	-- the ice splits open (line 22): dark water + tilted floes, all beyond print 30 + 6
	local sp = model(m, "Split")
	oval(sp, "Water", 24, 20, -56, ICEY + 0.015, 0, 0, C3(14, 36, 66), 0.04)
	oval(sp, "Water2", 10, 8, -47.5, ICEY + 0.02, 4.8, 0.5, C3(18, 44, 78), 0.04)
	local fr = Random.new(9)
	for i = 1, 22 do
		local a = i / 22 * math.pi * 2
		local x, z = -56 + math.cos(a) * fr:NextNumber(5, 11), math.sin(a) * fr:NextNumber(4, 9.5)
		local f = ghost(part(sp, "Floe", V3(fr:NextNumber(1.6, 4.2), 0.5, fr:NextNumber(1.4, 3.4)),
			CF(W(x, ICEY + 0.25, z)) * CFrame.Angles(math.rad(fr:NextNumber(-22, 22)), fr:NextNumber(0, 3), math.rad(fr:NextNumber(-22, 22))), C3(208, 232, 250), Enum.Material.Ice))
		f.CastShadow = true
	end
	local fb = model(m, "FloatBoot")
	ghost(box(fb, "Shaft", 1.0, 1.1, 1.0, -53.5, ICEY + 0.55, -2.6, RED, Enum.Material.Leather))
	ghost(box(fb, "Toe", 0.7, 0.55, 1.0, -54.2, ICEY + 0.28, -2.6, RED, Enum.Material.Leather))
	ghost(box(fb, "Cuff", 1.15, 0.28, 1.15, -53.5, ICEY + 1.18, -2.6, WHITE, Enum.Material.Fabric))
	mark(m, "Boot", 4.2, 2.6, 4.2, -53.8, ICEY + 0.8, -2.6)

	-- entry room (lines 7-8), its own spot at local x 150
	local rm = model(m, "Room")
	local function rbox(name, w, h, d, x, y, z, col, mat) local p = box(rm, name, w, h, d, x, y, z, col, mat); p.CanCollide = true; return p end
	local WALL = C3(236, 214, 178)
	rbox("Floor", 30, 0.4, 28, 150, SNOWY + 0.5, 0, C3(150, 104, 66), Enum.Material.WoodPlanks)
	rbox("WallL", 1, 34, 28, 165.5, 17, 0, WALL, Enum.Material.Plaster)
	rbox("WallR", 1, 34, 28, 134.5, 17, 0, WALL, Enum.Material.Plaster)
	rbox("WallF", 32, 34, 1, 150, 17, -14.5, WALL, Enum.Material.Plaster)
	ghost(rbox("Ceil", 32, 0.5, 30, 150, 34, 0, C3(240, 228, 206)))
	-- back wall with a window opening x 137..146, y 4.0..9.6
	rbox("BackL", 19.5, 34, 1, 155.75, 17, 13, WALL, Enum.Material.Plaster)
	rbox("BackR", 3, 34, 1, 135.5, 17, 13, WALL, Enum.Material.Plaster)
	rbox("BackUnder", 9.2, 4.2, 1, 141.5, 2.1, 13, WALL, Enum.Material.Plaster)
	rbox("BackOver", 9.2, 24.4, 1, 141.5, 21.8, 13, WALL, Enum.Material.Plaster)
	for _, c in ipairs({{9.8, 0.4, 141.5, 4.35}, {9.8, 0.4, 141.5, 9.5}, {0.4, 5.4, 136.9, 6.9}, {0.4, 5.4, 146.1, 6.9}, {0.22, 5.2, 141.5, 6.9}, {9.2, 0.22, 141.5, 6.9}}) do
		ghost(box(rm, "Frame", c[1], c[2], 0.3, c[3], c[4], 12.4, WHITE, Enum.Material.Wood))
	end
	for _, s in ipairs({136.1, 146.9}) do ghost(box(rm, "Curtain", 1.4, 6.4, 0.35, s, 7.0, 12.1, C3(196, 60, 60), Enum.Material.Fabric)) end
	ghost(box(rm, "Rug", 12, 0.06, 7, 148, SNOWY + 0.75, -1, C3(70, 112, 150), Enum.Material.Fabric))
	-- door (swings shut on a hinge at x 160.4)
	ghost(box(rm, "Outside", 5.4, 8.6, 0.1, 157.6, SNOWY + 5.0, 12.46, C3(226, 240, 255), Enum.Material.Neon))
	local door = model(rm, "Door")
	box(door, "Slab", 5.2, 8.4, 0.35, 157.6, SNOWY + 4.9, 12.1, C3(168, 44, 44), Enum.Material.Wood)
	for _, dy in ipairs({2.6, 6.4}) do box(door, "Panel", 3.6, 2.6, 0.12, 157.6, SNOWY + dy, 11.9, C3(146, 34, 36), Enum.Material.Wood) end
	ball(door, "Knob", 0.55, 155.8, SNOWY + 4.6, 11.75, C3(238, 196, 80), Enum.Material.Metal)
	box(door, "Latch", 0.9, 0.28, 0.2, 156.1, SNOWY + 5.7, 11.82, C3(238, 196, 80), Enum.Material.Metal)
	for _, p in ipairs(door:GetDescendants()) do if p:IsA("BasePart") then ghost(p) end end
	door.WorldPivot = CF(W(160.2, SNOWY + 4.9, 12.1))
	for _, c in ipairs({{0.4, 8.8, 154.75, 5.0}, {0.4, 8.8, 160.45, 5.0}, {6.1, 0.4, 157.6, 9.45}}) do ghost(box(rm, "Jamb", c[1], c[2], 0.5, c[3], SNOWY + c[4], 12.2, WHITE, Enum.Material.Wood)) end
	local cal = ghost(box(rm, "Calendar", 3.4, 3.0, 0.15, 150.0, 7.6, 12.4, WHITE))
	ghost(box(rm, "CalTop", 3.4, 0.6, 0.2, 150.0, 9.35, 12.35, RED))
	text(cal, "TUESDAY", C3(24, 24, 28), 70)
	mark(m, "Calendar", 3.8, 3.8, 0.2, 150.0, 7.9, 12.1)
	local clk = ghost(box(rm, "Clock", 3.0, 1.5, 0.2, 150.4, 11.6, 12.35, C3(28, 28, 34)))
	text(clk, "12:00", C3(255, 80, 60), 90)
	mark(m, "Clock", 3.6, 2.2, 0.2, 150.4, 11.6, 12.0)
	local lampP = ghost(box(rm, "Sconce", 1.1, 0.8, 0.5, 157.6, 11.5, 12.2, C3(255, 214, 150), Enum.Material.Neon))
	ghost(box(rm, "Bracket", 1.5, 0.25, 0.7, 157.6, 11.0, 12.2, C3(96, 66, 44), Enum.Material.Wood))
	local pl = Instance.new("PointLight"); pl.Color = C3(255, 206, 150); pl.Range = 24; pl.Brightness = 1.1; pl.Parent = lampP
	ghost(box(rm, "Mat", 5.4, 0.12, 3.2, 155.6, SNOWY + 0.78, 7.4, C3(104, 78, 52), Enum.Material.Fabric))
	ghost(box(rm, "Coat", 1.6, 4.4, 0.7, 163.8, 5.4, 12.0, C3(40, 96, 160), Enum.Material.Fabric))
	local mb = model(rm, "MatBoots")
	for _, dx in ipairs({-1.0, 0.9}) do
		ghost(box(mb, "Shaft", 0.75, 0.85, 0.75, 155.6 + dx, SNOWY + 1.3, 7.4, RED, Enum.Material.Leather))
		ghost(box(mb, "Toe", 0.75, 0.4, 0.55, 155.6 + dx, SNOWY + 1.07, 6.85, RED, Enum.Material.Leather))
		ghost(box(mb, "Cuff", 0.88, 0.22, 0.88, 155.6 + dx, SNOWY + 1.8, 7.4, WHITE, Enum.Material.Fabric))
	end
	mark(m, "MatBoots", 5.4, 2.4, 3.2, 155.6, SNOWY + 1.4, 7.2)
	-- the yard outside the window
	for _, c in ipairs({{134, 44, 0.8}, {146, 52, 1.0}, {124, 50, 0.9}, {158, 46, 0.8}}) do pine(rm, c[1], c[2], c[3]) end

	-- falling snow
	local sn = model(m, "Falling")
	for _, c in ipairs({{-40, 150}, {50, 90}}) do
		local sky = ghost(box(sn, "Emit", c[2], 0.5, 90, c[1], 34, -4, WHITE)); sky.Transparency = 1
		local e = Instance.new("ParticleEmitter"); e.Name = "E"; e.Enabled = true; e.Rate = c[2] * 1.6; e.Lifetime = NumberRange.new(8, 9); e.Speed = NumberRange.new(3.6, 4.8)
		e.EmissionDirection = Enum.NormalId.Bottom; e.Size = NumberSequence.new(0.17); e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		e.Color = ColorSequence.new(WHITE); e.LightEmission = 0.3; e.LightInfluence = 0.7; e.SpreadAngle = Vector2.new(14, 14); e.Rotation = NumberRange.new(0, 360); e.Parent = sky
	end

	-- the crowd on the near shore ("the whole street"): static clones of the cast, anchored, out of physics and rays
	local ps = game:GetService("PhysicsService"); ps:RegisterCollisionGroup("FPCrowd"); ps:CollisionGroupSetCollidable("FPCrowd", "Default", false)
	local crowd = model(m, "Crowd")
	local main = {Sam = true, Mom = true, Leo = true, Juno = true, Pip = true, LilBro = true}
	local pool = {}
	for _, c in ipairs(workspace.Cast:GetChildren()) do
		if not main[c.Name] and c:FindFirstChildOfClass("Shirt") and not c.Name:match("^Leo%d") and not c.Name:match("^Sam%d") and not c.Name:match("^Juno") then pool[#pool + 1] = c end
	end
	local spots = {}
	for i = 0, 5 do spots[#spots + 1] = {32.6, 19.8 + i * 4.1} end          -- front row along the ice edge, far side of the print line
	for i = 0, 6 do spots[#spots + 1] = {37.4, 19.0 + i * 4.0} end
	for i = 0, 7 do spots[#spots + 1] = {42.6 + (i % 2), 17.6 + i * 3.7} end
	for i = 0, 4 do spots[#spots + 1] = {48.4, 24 + i * 4.2} end
	for i = 0, 5 do spots[#spots + 1] = {32.8, -27 - i * 4.0} end          -- near side, well behind the close cameras
	for i = 0, 5 do spots[#spots + 1] = {38.2, -29 - i * 4.1} end
	for i = 0, 4 do spots[#spots + 1] = {44.0, -34 - i * 4.4} end
	for i, s in ipairs(spots) do
		local c = pool[(i * 7) % #pool + 1]:Clone(); c.Name = "P" .. i
		for _, d in ipairs(c:GetDescendants()) do if d:IsA("BaseScript") then d:Destroy() end end
		local hum = c:FindFirstChildOfClass("Humanoid"); hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		c.Parent = crowd
		local root = c.HumanoidRootPart
		local feet = W(s[1], SNOWY, s[2])
		local at = feet + V3(0, hum.HipHeight + root.Size.Y / 2, 0)
		local look = W(-6, 0, s[2] * 0.35)
		c:PivotTo(CFrame.lookAt(at, V3(look.X, at.Y, look.Z)) * root.CFrame:ToObjectSpace(c:GetPivot()))
		for _, d in ipairs(c:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true; d.CanCollide = false; d.CanQuery = false; d.CollisionGroup = "FPCrowd" end end
		local ch = c:FindFirstChild("ClassicHead")
		if ch and ch:FindFirstChild("face") then ch.face.Texture = "rbxassetid://9250431" end   -- worried
		c:SetAttribute("Feet", feet)
		local g1 = model(cp, "C" .. i)   -- their prints end at their toes
		trail(g1, s[1] + 5.4, s[2] * 1.02, s[1] + 0.7, s[2], 1.6, 0.85, 0.5, SNOWY, "p")
	end
	mark(m, "Toes", 8, 1.8, 7, 34.6, SNOWY + 0.6, -29)

	-- hand props
	local props = game:GetService("ServerStorage"):FindFirstChild("Props")
	local o = props:FindFirstChild("Mug"); if o then o:Destroy() end
	local mug = model(props, "Mug")
	local cup = part(mug, "Cup", V3(0.62, 0.46, 0.46), CF(0, 0, 0) * CFrame.Angles(0, 0, math.rad(90)), C3(60, 150, 220), nil, Enum.PartType.Cylinder); mug.PrimaryPart = cup
	local function piece(sz, off, col)
		local p = part(mug, "P", sz, CF(off), col); local w = Instance.new("WeldConstraint"); w.Part0 = cup; w.Part1 = p; w.Parent = p
	end
	piece(V3(0.13, 0.33, 0.12), V3(0, 0, -0.3), C3(60, 150, 220)); piece(V3(0.32, 0.06, 0.32), V3(0, 0.31, 0), C3(96, 56, 30))

	-- keep decoration out of the camera's way
	for _, grp in ipairs({"SchoolSign", "Doorway", "Sign", "Board212", "Dog", "Bike", "Tags", "SledFence", "Bank"}) do
		for _, p in ipairs(m[grp]:GetDescendants()) do if p:IsA("BasePart") then p.CanQuery = false end end
	end
	-- remember the built state for reset
	for _, p in ipairs(m:GetDescendants()) do
		if p:IsA("BasePart") and not p:IsDescendantOf(crowd) then p:SetAttribute("C0", p.CFrame); p:SetAttribute("T0", p.Transparency) end
	end
	FP.reset({}, true)
	return m
end

------------------------------------------------------------------ runtime (server)
local function vis(inst, on)
	if not inst then return end
	local list = inst:GetDescendants(); list[#list + 1] = inst
	for _, d in ipairs(list) do
		if d:IsA("BasePart") then d.Transparency = on and (d:GetAttribute("T0") or d.Transparency) or 1
		elseif d:IsA("SurfaceGui") or d:IsA("PointLight") or d:IsA("ParticleEmitter") then d.Enabled = on end
	end
end
local function child(...) local x = S(); for _, n in ipairs({...}) do x = x[n] end return x end
FP.vis, FP.child = vis, child

-- show the yard trail up to print n (line 1: they appear one by one)
function FP.yard(n)
	local f = child("Prints", "Yard")
	for _, g in ipairs(f:GetChildren()) do vis(g, tonumber(g.Name:sub(2)) < n) end
end
-- crack under Sam: u 0..1 (instant), or grow over dur
function FP.crack(u, dur, name)
	local list = child(name or "Crack"):GetChildren()
	if dur then
		for _, p in ipairs(list) do task.delay((p:GetAttribute("U") - 1 / 6) * dur, function() p.Transparency = 0 end) end
	else
		for _, p in ipairs(list) do p.Transparency = p:GetAttribute("U") <= (u or 0) and 0 or 1 end
	end
end
-- the ice splits open: floes pop up over dur
function FP.split(on, dur)
	local f = child("Split"); vis(f, on)
	if on and dur then
		for _, p in ipairs(f:GetChildren()) do
			local c0 = p:GetAttribute("C0")
			if p.Name == "Floe" then
				p.CFrame = c0 - V3(0, 0.7, 0)
				TweenService:Create(p, TweenInfo.new(dur * (0.4 + math.random() * 0.6), Enum.EasingStyle.Back, Enum.EasingDirection.Out), {CFrame = c0}):Play()
			else
				local s = p:GetAttribute("Z0") or p.Size; p:SetAttribute("Z0", s)
				p.Size = V3(s.X * 0.15, s.Y, s.Z * 0.15)
				TweenService:Create(p, TweenInfo.new(dur, Enum.EasingStyle.Sine), {Size = s}):Play()
			end
		end
	end
end
-- sled runner lines: which = "Out" | "Back", upto 0..1
function FP.lines(which, upto)
	for _, p in ipairs(child("Prints", "Lines", which):GetChildren()) do p.Transparency = (p:GetAttribute("U") <= (upto or 1) and (upto or 1) > 0) and 0 or 1 end
end

-- the sled: its deck centre at local (x, z), nose toward `dir` (unit V3, default -x)
function FP.sledCF(x, z, dir)
	dir = dir or V3(-1, 0, 0)
	return CF(W(x, DECK - 0.125, z)) * CFrame.Angles(0, math.atan2(dir.Z, -dir.X), 0)
end
function FP.sled(x, z, dir)
	local s = child("Sled")
	if x == nil then vis(s, false); s:PivotTo(CF(W(0, -40, 0))); return end
	s:PivotTo(FP.sledCF(x, z, dir)); vis(s, true)
end
-- Leo carries the sled (welded behind his back, upright)
function FP.carry(name)
	local s = child("Sled"); vis(s, true)
	local m = workspace.Cast[name]; local t = m.UpperTorso
	s:ScaleTo(0.55)
	s:PivotTo(t.CFrame * CF(-2.2, 0.2, 0.6) * CFrame.Angles(0, math.rad(90), 0) * CFrame.Angles(0, 0, math.rad(62)))
	for _, p in ipairs(s:GetDescendants()) do
		if p:IsA("BasePart") then local w = Instance.new("WeldConstraint"); w.Name = "Carry"; w.Part0 = t; w.Part1 = p; w.Parent = p; p.Anchored = false; p.Massless = true end
	end
end
function FP.uncarry()
	local s = child("Sled")
	for _, p in ipairs(s:GetDescendants()) do
		if p:IsA("BasePart") then local w = p:FindFirstChild("Carry"); if w then w:Destroy() end; p.Anchored = true end
	end
	if math.abs(s:GetScale() - 1) > 0.001 then s:ScaleTo(1) end
	for _, p in ipairs(s:GetDescendants()) do if p:IsA("BasePart") then p.CFrame = p:GetAttribute("C0") end end
	s.WorldPivot = CF(W(0, DECK - 0.125, 0))
end

local rider = nil
-- move the sled (and everyone riding it) from its current pose along x/z over dur. riders = {{name, offset}} in sled space
function FP.ride(x, z, dir, dur, riders, ease)
	if rider then rider:Disconnect() end
	local s = child("Sled")
	local from, to = s:GetPivot(), FP.sledCF(x, z, dir)
	local rel = {}
	for _, n in ipairs(riders or {}) do
		local r = workspace.Cast[n].HumanoidRootPart
		r.Anchored = true; workspace.Cast[n]:SetAttribute("Float", true)
		rel[r] = from:ToObjectSpace(r.CFrame)
	end
	local t0 = workspace:GetServerTimeNow()
	rider = RunService.Heartbeat:Connect(function()
		local u = math.clamp((workspace:GetServerTimeNow() - t0) / dur, 0, 1)
		local e = ease == "out" and 1 - (1 - u) ^ 2 or ease == "in" and u ^ 2 or u
		local cf = from:Lerp(to, e)
		s:PivotTo(cf)
		for r, o in pairs(rel) do r.CFrame = cf * o end
		if u >= 1 then rider:Disconnect(); rider = nil end
	end)
end
-- push: the sled stays `ahead` studs in front of the walker while he walks
function FP.push(name, dur, ahead)
	if rider then rider:Disconnect() end
	local r = workspace.Cast[name].HumanoidRootPart
	local t0 = workspace:GetServerTimeNow()
	rider = RunService.Heartbeat:Connect(function()
		child("Sled"):PivotTo(FP.sledCF(r.Position.X - O.X - ahead, r.Position.Z - O.Z))
		if workspace:GetServerTimeNow() - t0 > dur then rider:Disconnect(); rider = nil end
	end)
end

-- the rope: beams through a list of stops; "sled" = the tie on the sled, an actor name = their right hand, a Vector3 = a point on the ice
function FP.rope(stops)
	local old = S():FindFirstChild("Rope"); if old then old:Destroy() end
	for _, d in ipairs(workspace.Cast:GetDescendants()) do if d.Name == "RopeAt" then d:Destroy() end end
	if not stops then return end
	local f = model(S(), "Rope")
	local pts = {}
	for i, s in ipairs(stops) do
		local a
		if s == "sled" then a = child("Sled").Deck.Tie
		elseif type(s) == "string" then a = Instance.new("Attachment"); a.Name = "RopeAt"; a.Position = V3(0, -0.15, 0); a.Parent = workspace.Cast[s].RightHand
		else
			local p = ghost(part(f, "Knot", V3(0.2, 0.2, 0.2), CF(s), ROPE)); p.Transparency = 1
			a = Instance.new("Attachment"); a.Parent = p
		end
		pts[i] = a
	end
	for i = 1, #pts - 1 do
		local b = Instance.new("Beam"); b.Attachment0 = pts[i]; b.Attachment1 = pts[i + 1]; b.Width0 = 0.26; b.Width1 = 0.26; b.FaceCamera = true
		b.Color = ColorSequence.new(ROPE); b.LightInfluence = 1; b.LightEmission = 0; b.Transparency = NumberSequence.new(0); b.Segments = 1; b.Parent = f
	end
end

-- red snow boots welded on the feet; a missing right boot shows a white sock
function FP.boots(name, left, right)
	local m = workspace.Cast[name]
	local old = m:FindFirstChild("Boots"); if old then old:Destroy() end
	local f = model(m, "Boots")
	for _, s in ipairs({{"LeftFoot", "LeftLowerLeg", left}, {"RightFoot", "RightLowerLeg", right}}) do
		local ft, leg = m:FindFirstChild(s[1]), m:FindFirstChild(s[2])
		local function add(limb, size, off, col, mat)
			local p = part(f, "B", size, limb.CFrame * off, col, mat); p.Anchored = false; p.CanQuery = false; p.Massless = true
			local w = Instance.new("WeldConstraint"); w.Part0 = limb; w.Part1 = p; w.Parent = p
		end
		if s[3] then
			add(ft, ft.Size + V3(0.18, 0.18, 0.3), CF(0, 0.02, -0.08), RED, Enum.Material.Leather)
			add(leg, V3(leg.Size.X + 0.16, leg.Size.Y * 0.55, leg.Size.Z + 0.16), CF(0, -leg.Size.Y * 0.2, 0), RED, Enum.Material.Leather)
			add(leg, V3(leg.Size.X + 0.28, 0.22, leg.Size.Z + 0.28), CF(0, leg.Size.Y * 0.08, 0), WHITE, Enum.Material.Fabric)
		else
			add(ft, ft.Size + V3(0.14, 0.14, 0.14), CF(0, 0.01, -0.02), WHITE, Enum.Material.Fabric)
			add(ft, V3(ft.Size.X + 0.18, 0.12, 0.3), CF(0, 0.02, -0.12), C3(220, 60, 60), Enum.Material.Fabric)
		end
	end
end
-- boots leave Sam's feet and land on the mat (line 7): fly parts from the feet to the mat boots, then show those
function FP.kickoff(name, dur)
	local m = workspace.Cast[name]
	local mb = child("Room", "MatBoots")
	local from = (m.LeftFoot.Position + m.RightFoot.Position) / 2
	local flyers = mb:Clone(); flyers.Name = "Flying"; flyers.Parent = S()
	FP.boots(name, false, false)
	local target = flyers:GetBoundingBox()
	local off = V3(from.X, from.Y + 0.4, from.Z) - target.Position
	for _, p in ipairs(flyers:GetChildren()) do
		p.Transparency = 0
		local goal = p.CFrame; p.CFrame = goal + off
		TweenService:Create(p, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {CFrame = goal}):Play()
	end
	task.delay(dur + 0.02, function() flyers:Destroy(); vis(mb, true) end)
end

function FP.door(open, dur)
	local d = child("Room", "Door")
	local base = CF(W(160.2, SNOWY + 4.9, 12.1))
	local function at(a) d:PivotTo(base * CFrame.Angles(0, math.rad(a), 0)) end
	d.WorldPivot = d.WorldPivot
	if not dur then at(open and -78 or 0); return end
	local t0 = os.clock(); local a0 = open and 0 or -78; local a1 = open and -78 or 0
	local c; c = RunService.Heartbeat:Connect(function()
		local u = math.min(1, (os.clock() - t0) / dur)
		at(a0 + (a1 - a0) * u * u * (3 - 2 * u))
		if u >= 1 then c:Disconnect() end
	end)
end

-- drop the mug from Mom's hand into the snow
function FP.mugDrop(name)
	local held = workspace.FX:FindFirstChild("Held_" .. name)
	if not held then return end
	local at = held:GetPivot()
	held:Destroy()
	local mug = game:GetService("ServerStorage").Props.Mug:Clone(); mug.Name = "Mug"; mug.Parent = S()
	for _, p in ipairs(mug:GetDescendants()) do if p:IsA("BasePart") then p.Anchored = false; p.CanQuery = false end end
	for _, w in ipairs(mug:GetDescendants()) do if w:IsA("WeldConstraint") then w.Part1.Anchored = false end end
	mug.PrimaryPart.Anchored = true
	mug:PivotTo(at)
	local t0 = os.clock()
	local rest = V3(at.X - 0.8, O.Y + SNOWY + 0.25, O.Z + 5.4)   -- the snow below the porch edge
	local c; c = RunService.Heartbeat:Connect(function()
		local u = math.min(1, (os.clock() - t0) / 0.45)
		local pos = at.Position:Lerp(rest, u) - V3(0, 0, 0)
		pos = V3(pos.X, at.Y + (rest.Y - at.Y) * u * u, pos.Z)
		mug:PivotTo(CF(pos) * CFrame.Angles(u * 6.28, u * 0.6, math.rad(90) * (1 - u)))
		if u >= 1 then c:Disconnect()
			for k = 1, 8 do
				local s = ghost(part(mug, "Splash", V3(0.3, 0.3, 0.3), CF(rest), C3(120, 76, 44), nil, Enum.PartType.Ball))
				local a = k / 8 * math.pi * 2
				TweenService:Create(s, TweenInfo.new(0.35, Enum.EasingStyle.Quad), {CFrame = CF(rest + V3(math.cos(a) * 1.3, -0.35, math.sin(a) * 1.1))}):Play()
			end
		end
	end)
end

-- Sam's front door open (line 27): hide the slab, show the warm doorway behind it
function FP.frontDoor(open)
	vis(child("Doorway"), open)
	for _, p in ipairs(child("Houses"):GetDescendants()) do
		if p:IsA("BasePart") and (p.Name == "SamDoor" or p.Name == "SamDoorWin" or p.Name == "SamDoorPanel" or p.Name == "SamKnob") then
			p.Transparency = open and 1 or (p:GetAttribute("T0") or 0)
		end
	end
end

-- every line starts from the same state; o = what this line shows
function FP.reset(o, editing)
	o = o or {}
	if rider then rider:Disconnect(); rider = nil end
	if not editing then
		for _, n in ipairs({"Mug", "Flying", "Rope"}) do local x = S():FindFirstChild(n); if x then x:Destroy() end end
		FP.uncarry()
		FP.rope(nil)
	end
	local pr = child("Prints")
	vis(child("SchoolSign"), o.school == true)
	FP.frontDoor(o.frontdoor == true)
	for _, p in ipairs(child("Houses"):GetChildren()) do   -- the vignette fence only stands in the vignette (it blocked the last walk)
		if p.Name:match("^VigFence") then p.Transparency = o.vig == true and 0 or 1 end
	end
	vis(child("Sign"), o.sign == true); vis(child("Board212"), o.board == true)
	FP.yard(o.yard or 0)
	vis(pr.Sam30, o.s30 == true); vis(child("Tags"), o.tags == true)
	vis(pr.Pip, o.pip == true); vis(pr.Vig, o.vig == true); vis(child("Dog"), o.vig == true); vis(child("Bike"), o.vig == true); vis(child("SledFence"), o.vig == true)
	vis(pr.NewSam, o.newsam == true); vis(pr.NewPip, o.newpip == true)
	FP.lines("Out", o.linesOut or 0); FP.lines("Back", o.linesBack or 0)
	FP.crack(o.crack or 0); FP.crack(o.crackpip or 0, nil, "CrackPip"); FP.split(o.split == true); vis(child("FloatBoot"), o.floatboot == true)
	FP.sled(o.sled and o.sled[1], o.sled and o.sled[2], o.sled and o.sled[3])
	vis(child("Room", "MatBoots"), o.matboots == true)
	FP.door(o.door == true)
	child("Room", "Clock").SurfaceGui.T.Text = o.clock or "12:00"
	local crowdOn = o.crowd == true
	vis(pr.Crowd, crowdOn)
	local cr = child("Crowd")
	for _, c in ipairs(editing and {} or cr:GetChildren()) do   -- built standing: the client's breathing captures that pose
		c:SetAttribute("Off", not crowdOn)
		local feet = c:GetAttribute("Feet")
		local want = crowdOn and feet.Y or feet.Y - 60
		local cur = c:GetAttribute("Y") or feet.Y
		if math.abs(want - cur) > 0.1 then
			c:SetAttribute("Y", want); c:PivotTo(c:GetPivot() + V3(0, want - cur, 0))
		end
	end
end

------------------------------------------------------------------ client: the crowd breathes
function FP.client()
	local K = require(RS.Kit)
	local c = workspace:WaitForChild("Set"):WaitForChild("FP"):WaitForChild("Crowd")
	K.clientCrowd(c)
end

return FP
