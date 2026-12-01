-- "Every Promise Shrinks You" set (ReplicatedStorage.SP). Built once in Edit: require(SP).build() -> workspace.Set.SP.
-- Street pieces (grate, porch height chart, doormat) sit in MN's Birch Street coordinates (MN.R); the oversized pipe and the
-- pond mouth + lawn are far away (origin z -1100) at 8.3x scale, with the actors at full size (Sam 1, Pip 1.67).
-- Camera side is -z. Chart: a board on Sam's porch post (x 27.2); heights in INCHES, 50 in = Sam (5.6 studs) -> 0.112 stud per inch.
local V3, C3, CF = Vector3.new, Color3.fromRGB, CFrame.new
local RS = game:GetService("ReplicatedStorage")
local MN = require(RS:WaitForChild("MN"))
local SP = {}

local FLOOR = 0.9
local IN = 0.112                          -- studs per inch at street scale
local PORCHY = FLOOR + 0.9                -- porch deck top
SP.IN, SP.PORCHY = IN, PORCHY
SP.GRATE = {22, 14}                       -- grate centre (local street x, z): in front of the porch, on the asphalt
SP.CHARTX, SP.CHARTZ = 27.2, 29.6         -- chart board centre, on the porch post (front face toward -z)
local PO = V3(0, 0, -1100)                -- pipe origin
local function P(x, y, z) return PO + V3(x, y, z) end
SP.P = P
SP.PIPEW, SP.PIPEL = 20, 60               -- tunnel inside width, length (x from -30 to 30)

local function part(parent, name, size, cf, color, mat, shape)
	local p = Instance.new("Part")
	p.Name = name; p.Anchored = true; p.CanCollide = false; p.CastShadow = true; p.Size = size; p.CFrame = cf
	p.Color = color; p.Material = mat or Enum.Material.SmoothPlastic; p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = parent
	return p
end
local function ghost(p) p.CanQuery = false; p.CastShadow = false; return p end
local function text(p, str, color, face, bg)
	local sg = Instance.new("SurfaceGui"); sg.Face = face or Enum.NormalId.Front; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 80; sg.LightInfluence = 1; sg.Parent = p
	local t = Instance.new("TextLabel"); t.Name = "T"; t.Size = UDim2.fromScale(1, 1); t.BackgroundTransparency = bg and 0 or 1; if bg then t.BackgroundColor3 = bg end
	t.TextScaled = true; t.Font = Enum.Font.GothamBlack; t.TextColor3 = color; t.Text = str; t.Parent = sg
	local pad = Instance.new("UIPadding"); pad.PaddingLeft = UDim.new(0.05, 0); pad.PaddingRight = UDim.new(0.05, 0); pad.PaddingTop = UDim.new(0.05, 0); pad.PaddingBottom = UDim.new(0.05, 0); pad.Parent = t
	return t
end
local function mark(m, name, size, cf)
	local mm = Instance.new("Model"); mm.Name = name
	local p = part(mm, "P", size, cf, C3(255, 255, 255)); p.Transparency = 1; p.CanQuery = false; p.CastShadow = false
	mm.PrimaryPart = p; mm.Parent = m
	return mm
end

local MARKCOL = {Pip = C3(250, 200, 40), Sam = C3(220, 50, 50), Mom = C3(170, 130, 220), MomOld = C3(170, 130, 220)}
local MARKX = {Pip = -0.9, Sam = 0, Mom = 0.9, MomOld = 0.9}          -- offset along the board so the three marks never overlap

function SP.build()
	local set = workspace:FindFirstChild("Set") or Instance.new("Folder", workspace); set.Name = "Set"
	local old = set:FindFirstChild("SP"); if old then old:Destroy() end
	local m = Instance.new("Model"); m.Name = "SP"
	-- ------------------------------------------------ street: grate (hole 0.6 studs = 6 in), chart, doormat
	local gx, gz = SP.GRATE[1], SP.GRATE[2]
	local G = MN.R(gx, gz); local gy = FLOOR + 0.03
	local hole = 0.6
	local side = 2.6                                   -- plate 2.6 x 2.6 around the hole
	local arm = (side - hole) / 2
	part(m, "GrateN", V3(side, 0.06, arm), CF(G.X, gy, G.Z + (hole + arm) / 2), C3(150, 150, 158), Enum.Material.Concrete)
	part(m, "GrateS", V3(side, 0.06, arm), CF(G.X, gy, G.Z - (hole + arm) / 2), C3(150, 150, 158), Enum.Material.Concrete)
	part(m, "GrateE", V3(arm, 0.06, hole), CF(G.X + (hole + arm) / 2, gy, G.Z), C3(150, 150, 158), Enum.Material.Concrete)
	part(m, "GrateW", V3(arm, 0.06, hole), CF(G.X - (hole + arm) / 2, gy, G.Z), C3(150, 150, 158), Enum.Material.Concrete)
	ghost(part(m, "GrateHole", V3(hole, 0.02, hole), CF(G.X, gy + 0.005, G.Z), C3(4, 4, 6)))
	mark(m, "FM_Grate", V3(side, 0.3, side), CF(G.X, gy + 0.1, G.Z))
	-- chart board (6.2 wide strip would be too tall for the post: 0.5 wide x 8 high strip + label plate)
	local cx, cz = SP.CHARTX, SP.CHARTZ
	local C = MN.R(cx, cz)
	local boardH = 8.2
	local board = part(m, "ChartBoard", V3(2.4, boardH, 0.2), CF(C.X, PORCHY + boardH / 2, C.Z - 0.4), C3(250, 244, 226), Enum.Material.SmoothPlastic)
	for inch = 10, 70, 10 do                              -- tick every 10 inches, short ticks every 5
		local y = PORCHY + inch * IN
		ghost(part(m, "Tick" .. inch, V3(0.9, 0.05, 0.05), CF(C.X + 0.55, y, C.Z - 0.52), C3(60, 50, 40)))
		local lab = ghost(part(m, "Lab" .. inch, V3(0.5, 0.3, 0.02), CF(C.X + 0.85, y + 0.17, C.Z - 0.52), C3(250, 244, 226)))
		lab.Transparency = 1
		text(lab, tostring(inch), C3(60, 50, 40), Enum.NormalId.Front)
	end
	local sign = part(m, "Sign", V3(2.2, 1.5, 0.05), CF(C.X, PORCHY + boardH - 1.0, C.Z - 0.52), C3(255, 236, 120), Enum.Material.SmoothPlastic)
	text(sign, "1 PROMISE = -1 INCH PER LISTENER", C3(40, 30, 20), Enum.NormalId.Front)
	mark(m, "FM_Chart", V3(2.4, 3.2, 0.3), CF(C.X, PORCHY + 3.3, C.Z - 0.6))
	mark(m, "FM_Sign", V3(2.2, 1.5, 0.3), CF(C.X, PORCHY + boardH - 1.0, C.Z - 0.6))
	for who, col in pairs(MARKCOL) do
		local bar = part(m, "Mark_" .. who, V3(0.7, 0.14, 0.12), CF(C.X + MARKX[who] * 0.5 - 0.2, PORCHY + 50 * IN, C.Z - 0.55), col, Enum.Material.Neon)
		ghost(bar).Transparency = (who == "MomOld") and 0.55 or 0
	end
	-- doormat: HOME (street scale, on the porch deck in front of the door)
	local D = MN.R(22, 29.4)
	local mat = part(m, "Doormat", V3(3.0, 0.08, 1.8), CF(D.X, PORCHY + 0.04, D.Z), C3(150, 90, 50), Enum.Material.Fabric)
	text(mat, "HOME", C3(250, 240, 220), Enum.NormalId.Top)
	mark(m, "FM_Mat", V3(3.0, 0.3, 1.8), CF(D.X, PORCHY + 0.12, D.Z))
	-- ------------------------------------------------ oversized pipe interior (8.3x): tunnel 60 long x 20 wide, 20 high
	local W_, L_, Hh = SP.PIPEW, SP.PIPEL, 20
	local CONC = C3(120, 120, 124)
	part(m, "PipeFloor", V3(L_ + 80, 1, W_ + 4), CF(P(15, -0.5, 0)), CONC, Enum.Material.Concrete).CanCollide = true
	ghost(part(m, "PipeWallN", V3(L_, Hh, 1), CF(P(0, Hh / 2, W_ / 2 + 0.5)), CONC, Enum.Material.Concrete))
	ghost(part(m, "PipeWallS", V3(L_, Hh, 1), CF(P(0, Hh / 2, -W_ / 2 - 0.5)), CONC, Enum.Material.Concrete))
	ghost(part(m, "PipeCeil", V3(L_, 1, W_ + 2), CF(P(0, Hh + 0.5, 0)), C3(96, 96, 100), Enum.Material.Concrete))
	for i = -3, 3 do                                   -- ribs as pilasters on the walls + a ceiling bar (never across the open tunnel)
		for _, z in ipairs({-W_ / 2 + 0.6, W_ / 2 - 0.6}) do ghost(part(m, "Rib" .. i .. (z < 0 and "S" or "N"), V3(1.2, Hh, 1.2), CF(P(i * 9, Hh / 2, z)), C3(100, 98, 102), Enum.Material.Concrete)) end
		ghost(part(m, "RibTop" .. i, V3(1.2, 1, W_ + 2), CF(P(i * 9, Hh - 0.5, 0)), C3(100, 98, 102), Enum.Material.Concrete))
	end
	part(m, "PipeEnd", V3(1, Hh, W_), CF(P(-L_ / 2 - 0.5, Hh / 2, 0)), C3(40, 40, 44), Enum.Material.Concrete)   -- dark far end
	local water = part(m, "PipeWater", V3(L_, 0.6, W_ - 2), CF(P(0, 0.35, 0)), C3(60, 92, 108), Enum.Material.Glass)
	water.Transparency = 0.35; ghost(water)
	for i = 1, 8 do   -- flow streaks
		ghost(part(m, "Streak" .. i, V3(7, 0.04, 0.25), CF(P(-24 + i * 6, 0.68, -7 + (i % 4) * 4.5)), C3(200, 220, 230)))
	end
	-- lights: grate shaft (a visible source) + one orange emergency lamp
	local shaft = ghost(part(m, "Shaft", V3(3, 0.3, 3), CF(P(-18, Hh - 0.1, 0)), C3(200, 220, 255), Enum.Material.Neon))
	local sl = Instance.new("SpotLight"); sl.Brightness = 3; sl.Range = 28; sl.Angle = 70; sl.Color = C3(190, 215, 255); sl.Face = Enum.NormalId.Bottom; sl.Parent = shaft
	local lamp = ghost(part(m, "Lamp", V3(1.4, 1.4, 1.4), CF(P(12, 14, W_ / 2 - 0.4)), C3(255, 150, 40), Enum.Material.Neon, Enum.PartType.Ball))
	local pl = Instance.new("PointLight"); pl.Brightness = 2.2; pl.Range = 30; pl.Color = C3(255, 160, 60); pl.Parent = lamp
	local cap = part(m, "BottleCap", V3(0.9, 16, 16), CF(P(-12, 0.95, 0)) * CFrame.Angles(0, 0, math.rad(90)), C3(205, 40, 40), Enum.Material.Metal, Enum.PartType.Cylinder)
	cap.Size = V3(1.2, 16, 16)
	cap.CanCollide = true
	mark(m, "FM_Cap", V3(16, 1.5, 16), CF(P(-12, 1.2, 0)))
	-- ------------------------------------------------ pond mouth + lawn (x 30 .. 130), actors at full size
	part(m, "Lawn", V3(100, 0.6, 70), CF(P(80, -0.3, 0)), C3(86, 140, 70), Enum.Material.Grass).CanCollide = true
	local pond = part(m, "Pond", V3(46, 0.5, 40), CF(P(52, 0.1, 0)), C3(70, 110, 130), Enum.Material.Glass)
	pond.Transparency = 0.3; pond.CanCollide = false
	part(m, "PondRim", V3(2, 0.7, 40), CF(P(75.5, 0.3, 0)), C3(100, 90, 78), Enum.Material.Rock)
	part(m, "PipeMouth", V3(2, 14, 14), CF(P(29, 7, 0)), C3(90, 90, 96), Enum.Material.Concrete)
	-- the 44 listeners: static clones of the extras, anchored, no collision, in 3 rows around the grate (camera side -z kept open)
	local ps = game:GetService("PhysicsService"); pcall(function() ps:RegisterCollisionGroup("SPCrowd") end); ps:CollisionGroupSetCollidable("SPCrowd", "Default", false)
	local crowd = Instance.new("Model"); crowd.Name = "Crowd"; crowd.Parent = m
	local main = {Sam = true, Mom = true, Leo = true, Juno = true, Pip = true, LilBro = true, Grey = true}
	local pool = {}
	for _, c in ipairs(workspace.Cast:GetChildren()) do
		if not main[c.Name] and c:FindFirstChildOfClass("Shirt") and not c.Name:match("^Leo%d") and not c.Name:match("^Sam%d") and not c.Name:match("^Juno") then pool[#pool + 1] = c end
	end
	local spots = {}
	for x = 8, 40, 4 do spots[#spots + 1] = {x, 19.5} end            -- 9 far row
	for x = 6, 42, 4 do spots[#spots + 1] = {x, 23.2} end            -- 10
	for x = 8, 40, 4 do spots[#spots + 1] = {x, 26.6} end            -- 9 (back walk)
	for z = 4, 16, 4 do spots[#spots + 1] = {12, z}; spots[#spots + 1] = {8, z + 1}; spots[#spots + 1] = {32, z}; spots[#spots + 1] = {36, z + 1} end -- 16 sides
	for i, sp in ipairs(spots) do
		local c = pool[(i * 7) % #pool + 1]:Clone(); c.Name = "P" .. i
		for _, d in ipairs(c:GetDescendants()) do if d:IsA("BaseScript") then d:Destroy() end end
		local hum = c:FindFirstChildOfClass("Humanoid"); hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		c.Parent = crowd
		local root = c.HumanoidRootPart
		local ground = MN.R(sp[1], sp[2]); local feet = V3(ground.X, FLOOR, ground.Z)
		local at = feet + V3(0, hum.HipHeight + root.Size.Y / 2, 0)
		local look = MN.R(22, 14)
		c:PivotTo(CFrame.lookAt(at, V3(look.X, at.Y, look.Z)) * root.CFrame:ToObjectSpace(c:GetPivot()))
		for _, d in ipairs(c:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true; d.CanCollide = false; d.CanQuery = false; d.CollisionGroup = "SPCrowd" end end
		c:SetAttribute("Feet", feet)
	end
	SP.nCrowd = #spots
	m.Parent = set
	return m
end

-- height-chart mark: inches -> y on the board (street scale)
function SP.mark(who, inches)
	local mk = workspace.Set.SP:FindFirstChild("Mark_" .. who); if not mk then return end
	mk.CFrame = CF(mk.Position.X, PORCHY + inches * IN, mk.Position.Z)
end

-- crowd on/off (hidden = 60 studs under the ground); n = how many (first n) when only part of it should show
function SP.crowd(on)
	local cr = workspace.Set.SP:FindFirstChild("Crowd"); if not cr then return end
	for _, c in ipairs(cr:GetChildren()) do
		c:SetAttribute("Off", not on)
		local feet = c:GetAttribute("Feet"); local want = on and feet.Y or feet.Y - 60
		local cur = c:GetAttribute("Y") or feet.Y
		if math.abs(want - cur) > 0.1 then c:SetAttribute("Y", want); c:PivotTo(c:GetPivot() + V3(0, want - cur, 0)) end
	end
end
function SP.client() require(RS.Kit).clientCrowd(workspace:WaitForChild("Set"):WaitForChild("SP"):WaitForChild("Crowd")) end

return SP
