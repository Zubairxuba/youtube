-- "The Fourth Bell" set (ReplicatedStorage.YD). Built once in Edit: require(YD).build() -> workspace.Set.Yard
-- Plain asphalt yard 100 x 70, hedge walls on three sides, the school facade along the back (z = -33, local).
-- Facade: double doors at x = 0, six windows (x = +-11, 19, 27) with a lit corridor behind, a brass wall bell at x = -16 with a rope.
-- Oak at (20, 4), swing set at (-24, 10), three lunch tables around z = 12. Y = floor top 0.9. Local -> world: YD.R(x, z).
local RunService = game:GetService("RunService")
local V3, C3 = Vector3.new, Color3.fromRGB
local YD = {}
YD.O = V3(0, 0.5, -120)
local FLOOR = 0.9
local FZ = -33          -- facade front face z (local)

local function part(parent, name, size, cf, color, mat, shape)
	local p = Instance.new("Part")
	p.Name = name; p.Anchored = true; p.CanCollide = false; p.CastShadow = false; p.Size = size; p.CFrame = cf
	p.Color = color; p.Material = mat or Enum.Material.SmoothPlastic; p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = parent
	return p
end
local function at(x, y, z) return YD.O + V3(x, y - YD.O.Y, z) end   -- local x,z + ABSOLUTE height y -> world
function YD.R(x, z) return YD.O + V3(x, 0, z) end                   -- on the ground (K.place finds the floor)
function YD.bellPos() return at(-16, 11.2, FZ + 1.5) end
function YD.ropeEnd() return at(-16, 4.6, FZ + 1.5) end
function YD.doorPos() return at(0, 3.5, FZ + 0.6) end

local WALL, TRIM, BRICK = C3(238, 222, 190), C3(250, 246, 238), C3(206, 150, 112)
local DOOR = C3(162, 70, 58)
local HEDGE = C3(78, 140, 74)

function YD.build()
	local set = workspace:FindFirstChild("Set") or Instance.new("Folder", workspace)
	local old = set:FindFirstChild("Yard"); if old then old:Destroy() end
	local m = Instance.new("Model"); m.Name = "Yard"
	local O = YD.O
	local function P(name, w, h, d, x, y, z, col, mat, solid)   -- box with bottom at y
		local p = part(m, name, V3(w, h, d), CFrame.new(at(x, y + h / 2, z)), col, mat)
		p.CanCollide = solid or false
		return p
	end
	-- ground (solid) and the hedge walls round the yard
	P("Ground", 110, 0.4, 80, 0, FLOOR - 0.4, 0, C3(176, 172, 160), nil, true)
	P("HedgeBack", 110, 7, 1.6, 0, FLOOR, 40, HEDGE); P("HedgeLeft", 1.6, 7, 80, -55, FLOOR, 0, HEDGE); P("HedgeRight", 1.6, 7, 80, 55, FLOOR, 0, HEDGE)
	P("HedgeFarBack", 110, 30, 1, 0, FLOOR, 42, C3(150, 196, 222))   -- pale backdrop above the hedge: the sky never reads as empty void
	-- school building: base strip, top strip, pillars between the windows, the door gap
	local WX = {-27, -19, -11, 11, 19, 27}
	local function strip(name, x0, x1, y0, y1)
		local p = part(m, name, V3(x1 - x0, y1 - y0, 1.2), CFrame.new(at((x0 + x1) / 2, (y0 + y1) / 2, FZ - 0.4)), BRICK, Enum.Material.Brick); p.CanCollide = true
		return p
	end
	strip("BaseL", -35, -4, FLOOR, 3.2); strip("BaseR", 4, 35, FLOOR, 3.2)
	strip("Top", -35, 35, 7.6, 17)
	strip("WingL", -55, -35, FLOOR, 17); strip("WingR", 35, 55, FLOOR, 17)
	local edges = {-35, -29.5, -24.5, -21.5, -16.5, -13.5, -8.5, -4}
	for i = 1, #edges - 1, 2 do strip("PillarL" .. i, edges[i], edges[i + 1], 3.2, 7.6) end
	for i = 1, #edges - 1, 2 do strip("PillarR" .. i, -edges[i + 1], -edges[i], 3.2, 7.6) end
	-- window frames + sills (white) and a thin glass pane (nearly clear)
	for _, x in ipairs(WX) do
		part(m, "Sill", V3(5.6, 0.35, 1.6), CFrame.new(at(x, 3.2 - 0.1, FZ + 0.1)), TRIM)
		part(m, "Mullion", V3(0.25, 4.4, 0.3), CFrame.new(at(x, 5.4, FZ + 0.15)), TRIM)
		local g = part(m, "Glass", V3(5, 4.4, 0.1), CFrame.new(at(x, 5.4, FZ + 0.2)), C3(190, 220, 240)); g.Transparency = 0.82; g.CanQuery = false
	end
	-- door frame, lintel, a "BIRCH STREET SCHOOL" board, steps
	part(m, "DoorFrameL", V3(0.5, 7.6, 1.5), CFrame.new(at(-4.25, FLOOR + 3.8, FZ + 0.2)), TRIM)
	part(m, "DoorFrameR", V3(0.5, 7.6, 1.5), CFrame.new(at(4.25, FLOOR + 3.8, FZ + 0.2)), TRIM)
	local board = part(m, "NameBoard", V3(14, 2.2, 0.4), CFrame.new(at(0, 12.2, FZ + 0.35)), C3(34, 52, 96))
	local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Front; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 50; sg.Parent = board
	local tl = Instance.new("TextLabel"); tl.Size = UDim2.fromScale(1, 1); tl.BackgroundTransparency = 1; tl.TextScaled = true; tl.Font = Enum.Font.GothamBlack
	tl.TextColor3 = C3(250, 244, 226); tl.Text = "BIRCH STREET SCHOOL"; tl.Parent = sg
	local stp = part(m, "Step", V3(11, 0.4, 3), CFrame.new(at(0, FLOOR + 0.2, FZ + 2.3)), C3(196, 190, 178)); stp.CanCollide = true
	-- the building behind the facade: floor, back wall, roof (all warm so the lit corridor reads through windows and doors)
	P("InFloor", 70, 0.4, 14, 0, FLOOR - 0.4, FZ - 7.4, C3(220, 196, 150), nil, true)
	P("InBack", 70, 17, 0.6, 0, FLOOR, FZ - 14.4, C3(246, 226, 176))
	P("InLeft", 0.6, 17, 14, -35, FLOOR, FZ - 7.4, C3(238, 214, 168)); P("InRight", 0.6, 17, 14, 35, FLOOR, FZ - 7.4, C3(238, 214, 168))
	local roof = P("Roof", 72, 0.6, 15.6, 0, 17, FZ - 7.4, C3(120, 96, 84)); roof.CanQuery = false
	-- double doors: each swings on its outer hinge. Model "DoorL"/"DoorR", PrimaryPart = the leaf; hinge stored as an attribute.
	for _, side in ipairs({-1, 1}) do
		local d = Instance.new("Model"); d.Name = side < 0 and "DoorL" or "DoorR"
		local leaf = part(d, "Leaf", V3(3.9, 7.4, 0.35), CFrame.new(at(side * 2.0, FLOOR + 3.7, FZ + 0.05)), DOOR); leaf.CanCollide = false
		part(d, "Pane", V3(1.8, 2.2, 0.1), CFrame.new(at(side * 2.0, FLOOR + 5.2, FZ + 0.26)), C3(190, 220, 240)).Transparency = 0.6
		part(d, "Handle", V3(0.2, 1.1, 0.25), CFrame.new(at(side * 0.45, FLOOR + 3.5, FZ + 0.3)), C3(214, 214, 220), Enum.Material.Metal)
		d.PrimaryPart = leaf; d:SetAttribute("Hinge", side * 3.95)
		d.Parent = m
	end
	-- wall bell: bracket, brass bell (dome + flared lip), clapper, rope with a red grip at the end
	local bell = Instance.new("Model"); bell.Name = "SchoolBell"
	local bx, by, bz = -16, 11.2, FZ + 1.5
	part(bell, "Arm", V3(0.5, 0.5, 2.2), CFrame.new(at(bx, by + 2.1, FZ + 0.6)), C3(60, 52, 48), Enum.Material.Metal)
	part(bell, "Pin", V3(0.5, 1.2, 0.5), CFrame.new(at(bx, by + 1.6, bz)), C3(60, 52, 48), Enum.Material.Metal)
	local dome = part(bell, "Dome", V3(3.4, 3.4, 3.4), CFrame.new(at(bx, by, bz)), C3(214, 168, 62), Enum.Material.Metal, Enum.PartType.Ball)
	part(bell, "Lip", V3(0.6, 4.2, 4.2), CFrame.new(at(bx, by - 1.55, bz)) * CFrame.Angles(0, 0, math.rad(90)), C3(226, 182, 74), Enum.Material.Metal, Enum.PartType.Cylinder)
	part(bell, "Clapper", V3(0.8, 0.8, 0.8), CFrame.new(at(bx, by - 2.0, bz)), C3(70, 62, 56), Enum.Material.Metal, Enum.PartType.Ball)
	part(bell, "Rope", V3(0.22, 6.2, 0.22), CFrame.new(at(bx, by - 4.9, bz)), C3(206, 178, 124), Enum.Material.Fabric)
	part(bell, "Grip", V3(0.6, 1.0, 0.6), CFrame.new(at(bx, by - 7.5, bz)), C3(196, 36, 40), Enum.Material.Fabric)
	bell.PrimaryPart = dome
	for _, p in ipairs(bell:GetChildren()) do if p:IsA("BasePart") then p:SetAttribute("Base", p.CFrame) end end
	bell.Parent = m
	-- the oak: trunk + five canopy balls
	local oak = Instance.new("Model"); oak.Name = "Oak"
	local ox, oz = 20, 4
	local trunk = part(oak, "Trunk", V3(9.5, 3.2, 3.2), CFrame.new(at(ox, FLOOR + 4.7, oz)) * CFrame.Angles(0, 0, math.rad(90)), C3(110, 78, 52), Enum.Material.Wood, Enum.PartType.Cylinder)
	trunk.CanCollide = true
	for i, c in ipairs({{0, 12.5, 0, 12}, {-4.5, 11, 1.5, 8}, {4.5, 11.5, -1, 8.5}, {1, 15, 2, 7.5}, {-1, 10.5, -4, 8}}) do
		local b = part(oak, "Canopy" .. i, V3(c[4], c[4], c[4]), CFrame.new(at(ox + c[1], c[2], oz + c[3])), C3(86, 150, 70), nil, Enum.PartType.Ball); b.CanQuery = false
	end
	oak.PrimaryPart = trunk; oak.Parent = m
	-- swing set (two swings; seat tops at y 2.1)
	local sw = Instance.new("Model"); sw.Name = "Swings"
	local sx, sz = -24, 10
	for _, dx in ipairs({-5.5, 5.5}) do
		part(sw, "LegA", V3(0.5, 9.6, 0.5), CFrame.new(at(sx + dx, FLOOR + 4.6, sz - 2.2)) * CFrame.Angles(math.rad(14), 0, 0), C3(210, 60, 52), Enum.Material.Metal)
		part(sw, "LegB", V3(0.5, 9.6, 0.5), CFrame.new(at(sx + dx, FLOOR + 4.6, sz + 2.2)) * CFrame.Angles(math.rad(-14), 0, 0), C3(210, 60, 52), Enum.Material.Metal)
	end
	part(sw, "Bar", V3(12.4, 0.5, 0.5), CFrame.new(at(sx, FLOOR + 9.1, sz)), C3(210, 60, 52), Enum.Material.Metal)
	for i, dx in ipairs({-2.2, 2.2}) do
		part(sw, "ChainL" .. i, V3(0.1, 7.0, 0.1), CFrame.new(at(sx + dx - 0.7, FLOOR + 5.6, sz)), C3(150, 150, 156), Enum.Material.Metal)
		part(sw, "ChainR" .. i, V3(0.1, 7.0, 0.1), CFrame.new(at(sx + dx + 0.7, FLOOR + 5.6, sz)), C3(150, 150, 156), Enum.Material.Metal)
		part(sw, "Seat" .. i, V3(1.9, 0.25, 0.9), CFrame.new(at(sx + dx, FLOOR + 1.9, sz)), C3(40, 40, 46))
	end
	sw.Parent = m
	-- three lunch tables (blue tops, bench each side)
	for i, x in ipairs({-8, 4, 16}) do
		local t = Instance.new("Model"); t.Name = "Table" .. i
		local z = 14 + (i == 2 and 2 or 0)
		part(t, "Top", V3(7, 0.3, 2.8), CFrame.new(at(x, FLOOR + 2.9, z)), C3(70, 130, 190), Enum.Material.SmoothPlastic).CanCollide = true
		part(t, "Leg1", V3(0.5, 2.8, 2.4), CFrame.new(at(x - 3, FLOOR + 1.4, z)), C3(120, 120, 128), Enum.Material.Metal)
		part(t, "Leg2", V3(0.5, 2.8, 2.4), CFrame.new(at(x + 3, FLOOR + 1.4, z)), C3(120, 120, 128), Enum.Material.Metal)
		for _, dz in ipairs({-2.1, 2.1}) do part(t, "Bench", V3(7, 0.3, 1.0), CFrame.new(at(x, FLOOR + 1.7, z + dz)), C3(214, 170, 90)).CanCollide = true end
		t.PrimaryPart = t.Top; t.Parent = m
	end


	-- invisible focus marks for inserts (an `at` insert on a wall feature is blocked by the wall behind it; a Model focus is ignored by its own rays)
	local function mark(name, x, y, z, w, h, d)
		local mm = Instance.new("Model"); mm.Name = name
		local pp = part(mm, "P", V3(w, h, d), CFrame.new(at(x, y, z)), C3(255, 255, 255)); pp.Transparency = 1; pp.CanQuery = false
		mm.PrimaryPart = pp; mm.Parent = m
	end
	for i, x in ipairs(WX) do mark("FM_Win" .. i, x, 5.4, FZ + 0.35, 5, 4.4, 0.2) end
	mark("FM_Win56", 23, 5.4, FZ + 0.35, 13, 4.4, 0.2)
	mark("FM_Door", 0, 4.4, FZ + 0.6, 8, 7.4, 0.5)
	mark("FM_Rope", -16, 5.5, FZ + 1.5, 1.4, 8, 0.6)
	mark("FM_Out", 0, 3.5, -26, 12, 6, 0.3)
	mark("FM_DirtBell", -9, 1.9, -19, 2.4, 1.4, 2.4)
	mark("FM_Swings", -24, 3.6, 10, 8, 5.5, 1)
	mark("FM_Table", 4, 3.0, 16, 5, 2.6, 3.2)
	-- window cracks (hidden until YD.crack(true))
	for i, x in ipairs(WX) do
		for j, rot in ipairs({28, -35}) do
			local c = part(m, "Crack" .. i .. "_" .. j, V3(0.09, 4.6, 0.09), CFrame.new(at(x + (j == 1 and 0.5 or -0.6), 5.4, FZ + 0.25)) * CFrame.Angles(0, 0, math.rad(rot)), C3(250, 250, 255))
			c.Transparency = 1; c.CanQuery = false
		end
	end
	-- six pale uncanny kids (blocky mannequins): window waving, the run-in at the bell, the pour-out at the end
	local kids = Instance.new("Folder"); kids.Name = "Kids"
	local shirt = {C3(214, 60, 52), C3(60, 110, 200), C3(240, 196, 60), C3(70, 170, 100), C3(236, 128, 52), C3(150, 90, 180)}
	for i = 1, 6 do
		local k = Instance.new("Model"); k.Name = "YK" .. i
		local tor = part(k, "Torso", V3(1.7, 2.1, 0.9), CFrame.new(0, 0, 0), shirt[i])
		part(k, "Head", V3(1.7, 1.7, 1.7), CFrame.new(0, 1.9, 0), C3(244, 232, 214), nil, Enum.PartType.Ball)
		part(k, "EyeL", V3(0.26, 0.34, 0.1), CFrame.new(-0.36, 2.05, 0.8), C3(20, 20, 24), nil, Enum.PartType.Ball)
		part(k, "EyeR", V3(0.26, 0.34, 0.1), CFrame.new(0.36, 2.05, 0.8), C3(20, 20, 24), nil, Enum.PartType.Ball)
		part(k, "Smile", V3(1.0, 0.14, 0.1), CFrame.new(0, 1.5, 0.82), C3(20, 20, 24))
		part(k, "SmileL", V3(0.14, 0.34, 0.1), CFrame.new(-0.52, 1.6, 0.82), C3(20, 20, 24)); part(k, "SmileR", V3(0.14, 0.34, 0.1), CFrame.new(0.52, 1.6, 0.82), C3(20, 20, 24))
		part(k, "ArmL", V3(0.55, 1.8, 0.55), CFrame.new(-1.15, 0, 0), C3(244, 232, 214)); part(k, "ArmR", V3(0.55, 1.8, 0.55), CFrame.new(1.15, 0, 0), C3(244, 232, 214))
		part(k, "LegL", V3(0.7, 2.0, 0.7), CFrame.new(-0.45, -2.0, 0), C3(60, 70, 110)); part(k, "LegR", V3(0.7, 2.0, 0.7), CFrame.new(0.45, -2.0, 0), C3(60, 70, 110))
		k.PrimaryPart = tor
		for _, p in ipairs(k:GetChildren()) do if p:IsA("BasePart") then p:SetAttribute("Rel", tor.CFrame:ToObjectSpace(p.CFrame)); p.CanQuery = false end end
		k.Parent = kids
	end
	kids.Parent = m
	m.Parent = set
	return m
end

local function Y() return workspace.Set.Yard end

-- doors: YD.doors(deg, dur) swings both leaves open (deg) or shut (0) over dur seconds, outward toward +z
function YD.doors(deg, dur)
	for _, n in ipairs({"DoorL", "DoorR"}) do
		local d = Y()[n]; local side = d:GetAttribute("Hinge") < 0 and -1 or 1
		d:SetAttribute("Base", d:GetAttribute("Base") or d:GetPivot())
		local base, hinge = d:GetAttribute("Base"), YD.O + V3(d:GetAttribute("Hinge"), 0, FZ + 0.05)
		local pivot = CFrame.new(V3(hinge.X, 0, hinge.Z))
		local t0, d0 = os.clock(), d:GetAttribute("Deg") or 0
		local c; c = RunService.Heartbeat:Connect(function()
			local a = math.clamp((os.clock() - t0) / math.max(dur or 0.01, 0.01), 0, 1)
			local ang = d0 + (deg - d0) * (a * a * (3 - 2 * a))
			d:PivotTo(pivot * CFrame.Angles(0, math.rad(ang) * side, 0) * pivot:Inverse() * base)
			d:SetAttribute("Deg", ang)
			if a >= 1 then c:Disconnect() end
		end)
	end
end

-- bell: YD.ring(dur, amp) swings the bell (+ rope) on its pin; YD.pull(on) drops the rope 0.9 studs (a hand pulls it)
function YD.ring(dur, amp)
	local b = Y().SchoolBell; local pin = at(-16, 12.9, FZ + 1.5)
	local t0 = os.clock(); local hinge = CFrame.new(pin)
	local c; c = RunService.Heartbeat:Connect(function()
		local t = os.clock() - t0
		local done = t > (dur or 1.2)
		local ang = done and 0 or math.sin(t * 15) * (amp or 0.5) * (1 - t / (dur or 1.2))
		for _, p in ipairs(b:GetChildren()) do
			if p:IsA("BasePart") then
				local base = p:GetAttribute("Base")
				local extra = (p.Name == "Rope" or p.Name == "Grip") and CFrame.new(0, -(YD._pull or 0), 0) or CFrame.identity
				p.CFrame = hinge * CFrame.Angles(0, 0, ang) * hinge:Inverse() * base * extra
			end
		end
		if done then c:Disconnect() end
	end)
end
function YD.pull(on)
	YD._pull = on and 0.9 or 0
	local b = Y().SchoolBell
	for _, n in ipairs({"Rope", "Grip"}) do local p = b[n]; p.CFrame = p:GetAttribute("Base") * CFrame.new(0, -YD._pull, 0) end
end

-- kids: YD.kidPlace(i, worldPos(feet), lookAt), YD.kidWindow(i), YD.kidMove(i, toWorld, dur, bob), YD.kidHide(i), YD.wave(on)
local kst = {}
local function kidApply(i, cf, wave)
	local k = Y().Kids["YK" .. i]
	local tor = k.Torso
	for _, p in ipairs(k:GetChildren()) do
		if p:IsA("BasePart") then
			local rel = p:GetAttribute("Rel")
			if wave and p.Name == "ArmR" then rel = CFrame.new(1.15, 0.9, 0) * CFrame.Angles(0, 0, math.rad(150 + math.sin(os.clock() * 9) * 22)) * CFrame.new(0, -0.9, 0) end
			p.CFrame = cf * rel
		end
	end
end
local function kidCF(pos, look)   -- pos = feet; torso centre is 3.0 above the feet
	local c = pos + V3(0, 3.0, 0)
	local d = V3(look.X - c.X, 0, look.Z - c.Z)
	if d.Magnitude < 0.01 then d = V3(0, 0, 1) end
	return CFrame.lookAt(c, c - d)   -- the face parts sit on local +Z, so aim -Z away from the target
end
local loopOn = false
local function startLoop()
	if loopOn then return end
	loopOn = true
	RunService.Heartbeat:Connect(function()
		for i, s in pairs(kst) do
			if s.show then
				local cf = s.cf
				if s.mv then
					local a = math.clamp((os.clock() - s.mv.t0) / s.mv.dur, 0, 1)
					local pos = s.mv.from:Lerp(s.mv.to, a)
					local bob = s.mv.bob and math.abs(math.sin((os.clock() - s.mv.t0) * 10)) * 0.5 or 0
					cf = kidCF(pos + V3(0, bob, 0), pos + (s.mv.to - s.mv.from).Unit * 5); s.cf = cf
					if a >= 1 then s.mv = nil end
				end
				kidApply(i, cf, YD._wave and s.win)
			end
		end
	end)
end
function YD.kidHide(i)
	kst[i] = kst[i] or {}; kst[i].show = false
	for _, p in ipairs(Y().Kids["YK" .. i]:GetChildren()) do if p:IsA("BasePart") then p.Transparency = 1 end end
end
local function kidShow(i)
	kst[i] = kst[i] or {}; kst[i].show = true
	for _, p in ipairs(Y().Kids["YK" .. i]:GetChildren()) do if p:IsA("BasePart") then p.Transparency = (p.Name:find("Crack") and 1) or 0 end end
	startLoop()
end
function YD.kidPlace(i, pos, look)
	kidShow(i); local s = kst[i]; s.mv = nil; s.win = false; s.look = look
	s.cf = kidCF(pos, look)
end
function YD.kidWindow(i)
	local x = ({-27, -19, -11, 11, 19, 27})[i]
	local pos = at(x, FLOOR, FZ - 1.6)
	kidShow(i); local s = kst[i]; s.mv = nil; s.win = true; s.cf = kidCF(pos + V3(0, 0.0, 0), pos + V3(0, 0, 5))
end
function YD.kidMove(i, to, dur, bob)
	local s = kst[i]; if not s or not s.show then return end
	local from = (s.cf.Position - V3(0, 3.0, 0))
	s.mv = {from = from, to = to, t0 = os.clock(), dur = dur, bob = bob ~= false}
end
function YD.wave(on) YD._wave = on end
function YD.kidsReset() for i = 1, 6 do YD.kidHide(i) end; YD._wave = false end
function YD.crack(on)
	for _, d in ipairs(Y():GetChildren()) do if d.Name:find("^Crack") then d.Transparency = on and 0 or 1 end end
end
function YD.reset() YD.doors(0, 0.01); YD.pull(false); YD._pull = 0; YD.crack(false); YD.kidsReset() end

return YD
