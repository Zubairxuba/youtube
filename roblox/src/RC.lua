-- "Roll Call" sets + helpers (ReplicatedStorage.RC; NOT in the Parts folder). Built once in Edit: require(RC).build() -> workspace.Set.RoomNine / KitchenRC.
-- Both rooms are open-top, plain-floored and sparse (MUST-HAVE 4). Local room coords: x right, z toward the back wall (students sit at +z, face -z to the board).
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local RC = {}
local V3, C3 = Vector3.new, Color3.fromRGB
RC.O = V3(0, 0.5, 100)      -- Room Nine centre (baseplate top y = 0.5)
RC.KO = V3(80, 0.5, 100)    -- kitchen centre
local FLOOR = 0.9           -- floor top y (both rooms)
RC.DESK = {Juno = -6, Leo = 0, Sam = 6}       -- student desk x
local DZ, SEATZ = 1.0, 3.8                    -- desk centre z, seat centre z

local function part(parent, name, size, cf, color, mat)
	local p = Instance.new("Part")
	p.Name = name; p.Anchored = true; p.CanCollide = false; p.CastShadow = false; p.Size = size; p.CFrame = cf
	p.Color = color; p.Material = mat or Enum.Material.SmoothPlastic; p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end
local function gui(p, face, pps)
	local g = Instance.new("SurfaceGui"); g.Face = face or Enum.NormalId.Front; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = pps or 60; g.LightInfluence = 1; g.Parent = p
	return g
end
local function label(parent, text, pos, size, color, font, scaled)
	local t = Instance.new("TextLabel"); t.BackgroundTransparency = 1; t.Position = pos; t.Size = size; t.Text = text
	t.TextColor3 = color or C3(30, 30, 30); t.Font = font or Enum.Font.GothamBlack; t.TextScaled = scaled ~= false; t.TextWrapped = true; t.Parent = parent
	return t
end
local function rect(parent, pos, size, color, rot, round)
	local f = Instance.new("Frame"); f.BorderSizePixel = 0; f.Position = pos; f.Size = size; f.BackgroundColor3 = color; f.Rotation = rot or 0
	if round then Instance.new("UICorner", f).CornerRadius = UDim.new(round, 0) end
	f.Parent = parent
	return f
end

local function room(set, name, o, w, d, wallColor, floorColor)
	local m = Instance.new("Model"); m.Name = name
	local y = o.Y
	part(m, "Floor", V3(w, 0.4, d), CFrame.new(o + V3(0, 0.2, 0)), floorColor).CanCollide = true   -- solid: actors stand ON it (was CanCollide=false: feet sank to the baseplate 0.4 below the floor)
	local h = 34   -- tall walls: cameras never see over them into the sky (was 11)
	local ceil = part(m, "Ceiling", V3(w, 0.4, d), CFrame.new(o + V3(0, FLOOR - y + h + 0.2, 0)), wallColor); ceil.CanQuery = false   -- roof ABOVE any camera: the sky never shows; CanQuery=false so the camera planner ignores it
	part(m, "WallBack", V3(w, h, 0.6), CFrame.new(o + V3(0, FLOOR - y + h / 2, d / 2)), wallColor)
	part(m, "WallFront", V3(w, h, 0.6), CFrame.new(o + V3(0, FLOOR - y + h / 2, -d / 2)), wallColor)
	part(m, "WallLeft", V3(0.6, h, d), CFrame.new(o + V3(-w / 2, FLOOR - y + h / 2, 0)), wallColor)
	part(m, "WallRight", V3(0.6, h, d), CFrame.new(o + V3(w / 2, FLOOR - y + h / 2, 0)), wallColor)
	m.Parent = set
	return m
end

local WOOD, DARK = C3(205, 168, 120), C3(150, 108, 74)
local function desk(m, name, cf, w, dd, top)   -- top = height of the desk surface above the floor
	local g = Instance.new("Model"); g.Name = name; g.Parent = m
	part(g, "Top", V3(w, 0.25, dd), cf * CFrame.new(0, top - 0.125, 0), WOOD)
	for _, sx in ipairs({-1, 1}) do for _, sz in ipairs({-1, 1}) do
		part(g, "Leg", V3(0.25, top - 0.25, 0.25), cf * CFrame.new(sx * (w / 2 - 0.25), (top - 0.25) / 2, sz * (dd / 2 - 0.25)), DARK)
	end end
	return g
end
local function chair(m, name, cf)   -- seat top 2.0 above the floor, back toward +z
	local g = Instance.new("Model"); g.Name = name; g.Parent = m
	part(g, "Seat", V3(2, 0.25, 2), cf * CFrame.new(0, 1.875, 0), C3(110, 150, 190))
	part(g, "Back", V3(2, 1.8, 0.2), cf * CFrame.new(0, 2.9, 1), C3(110, 150, 190))
	for _, sx in ipairs({-1, 1}) do for _, sz in ipairs({-1, 1}) do part(g, "Leg", V3(0.2, 1.75, 0.2), cf * CFrame.new(sx * 0.8, 0.875, sz * 0.8), DARK) end end
end

-- ---------------------------------------------------------------------------------------------------------------- Room Nine
local function roomNine(set)
	local o = RC.O
	local m = room(set, "RoomNine", o, 34, 28, C3(190, 212, 228), C3(176, 168, 150))
	local function at(x, y, z) return o + V3(x, y, z) end
	-- whiteboard on the front wall (faces +z)
	local wb = part(m, "Whiteboard", V3(14, 5.5, 0.2), CFrame.new(at(0, 7.4, -13.6)), C3(246, 246, 242))
	local g = gui(wb, Enum.NormalId.Back, 40)   -- the board faces +z: its Back face looks into the room
	local t = label(g, "ROOM NINE", UDim2.fromScale(0.06, 0.1), UDim2.fromScale(0.88, 0.8), C3(40, 70, 130)); t.Name = "T"
	-- teacher desk (front, centre) + the roll-call clipboard flat on it
	desk(m, "TeacherDesk", CFrame.new(at(0, 0.4, -9.2)), 7, 2.8, 3.4)
	local clip = Instance.new("Model"); clip.Name = "Clipboard"
	local board = part(clip, "Board", V3(1.9, 0.1, 2.5), CFrame.new(at(0, 0.4 + 3.4 + 0.05, -9.2)) * CFrame.Angles(0, math.rad(8), 0), C3(120, 80, 50))
	-- a Top-face SurfaceGui has its "up" along the part's +X: turn the page so the text reads from the +z side (camera side)
	local page = part(clip, "Page", V3(2.1, 0.04, 1.6), board.CFrame * CFrame.new(0, 0.07, 0.05) * CFrame.Angles(0, math.rad(-90), 0), C3(252, 252, 248))
	clip.PrimaryPart = board; clip.Parent = m
	-- student desks + nameplates + chairs
	for who, x in pairs(RC.DESK) do
		desk(m, "Desk_" .. who, CFrame.new(at(x, 0.4, DZ)), 4, 2.6, 3.0)
		chair(m, "Chair_" .. who, CFrame.new(at(x, 0.4, SEATZ)))
		local np = Instance.new("Model"); np.Name = "NP_" .. who; np.Parent = m
		local p = part(np, "Plate", V3(2.6, 0.9, 0.14), CFrame.new(at(x, 0.4 + 3.0 + 0.45, DZ - 0.9)), C3(250, 246, 232))   -- front face (-z side) toward the board/camera
		p.CFrame = CFrame.lookAt(p.Position, p.Position + V3(0, 0, -1))
		local pg = gui(p, Enum.NormalId.Front, 80)
		label(pg, who == "Sam" and "SAM COLE" or who == "Leo" and "LEO PARK" or "JUNO REYES", UDim2.fromScale(0.05, 0.08), UDim2.fromScale(0.9, 0.84), C3(30, 40, 70)).Name = "T"
		np.PrimaryPart = p
	end
	-- class photo on the right wall (portrait; faces -x)
	local ph = Instance.new("Model"); ph.Name = "PhotoRC"; ph.Parent = m
	local fr = part(ph, "Frame", V3(0.3, 7.2, 5.8), CFrame.new(at(16.5, 6.2, 0)), C3(120, 80, 50))
	local pic = part(ph, "Pic", V3(0.1, 6.6, 5.2), CFrame.new(at(16.32, 6.2, 0)), C3(225, 235, 245))
	local pg = gui(pic, Enum.NormalId.Left, 80)
	rect(pg, UDim2.fromScale(0, 0), UDim2.fromScale(1, 0.74), C3(248, 238, 205))
	local function kid(cx, skin, shirt, nm)
		local k = Instance.new("Frame"); k.Name = nm; k.BackgroundTransparency = 1; k.Size = UDim2.fromScale(1, 1); k.Parent = pg
		rect(k, UDim2.fromScale(cx - 0.11, 0.42), UDim2.fromScale(0.22, 0.32), shirt, 0, 0.12)
		rect(k, UDim2.fromScale(cx - 0.075, 0.18), UDim2.fromScale(0.15, 0.17), skin, 0, 0.5)
	end
	kid(0.2, C3(120, 80, 55), C3(222, 170, 40), "Juno")
	kid(0.5, C3(150, 105, 75), C3(70, 110, 170), "Leo")
	kid(0.8, C3(235, 190, 160), C3(200, 40, 50), "Sam")
	label(pg, "ROOM 9", UDim2.fromScale(0.05, 0.02), UDim2.fromScale(0.9, 0.12), C3(40, 70, 130)).Name = "Title"
	ph.PrimaryPart = fr
	-- the caption is its own Model so an insert can frame it alone
	local lab = Instance.new("Model"); lab.Name = "PhotoLabel"; lab.Parent = m
	local lp = part(lab, "Lab", V3(0.1, 1.3, 5.0), CFrame.new(at(16.2, 3.75, 0)), C3(250, 250, 246))
	local lg = gui(lp, Enum.NormalId.Left, 80)
	label(lg, "LEO PARK", UDim2.fromScale(0.04, 0.06), UDim2.fromScale(0.92, 0.88), C3(30, 30, 30)).Name = "Label"
	lab.PrimaryPart = lp
	return m
end

-- ---------------------------------------------------------------------------------------------------------------- Kitchen
local function kitchen(set)
	local o = RC.KO
	local m = room(set, "KitchenRC", o, 20, 18, C3(245, 226, 170), C3(176, 168, 150))
	local function at(x, y, z) return o + V3(x, y, z) end
	desk(m, "KTable", CFrame.new(at(0, 0.4, 0)), 5, 3.4, 3.2)
	local ch = Instance.new("Model"); ch.Name = "KChair"; ch.Parent = m   -- Sam's chair, back toward +z
	part(ch, "Seat", V3(2, 0.25, 2), CFrame.new(at(0, 0.4 + 1.875, 3.6)), C3(110, 150, 190))
	part(ch, "Back", V3(2, 1.8, 0.2), CFrame.new(at(0, 0.4 + 2.9, 4.6)), C3(110, 150, 190))
	for _, sx in ipairs({-1, 1}) do for _, sz in ipairs({-1, 1}) do part(ch, "Leg", V3(0.2, 1.75, 0.2), CFrame.new(at(sx * 0.8, 0.4 + 0.875, 3.6 + sz * 0.8)), DARK) end end
	-- the cereal bowl (a Model so inserts can focus it); stays hidden until RC.bowl(true)
	local bw = Instance.new("Model"); bw.Name = "Bowl"
	local bowl = part(bw, "Bowl", V3(0.7, 1.7, 1.7), CFrame.new(at(0, 0.4 + 3.2 + 0.35, 0.3)) * CFrame.Angles(0, 0, math.rad(90)), C3(245, 245, 250)); bowl.Shape = Enum.PartType.Cylinder
	local milk = part(bw, "Milk", V3(0.1, 1.45, 1.45), CFrame.new(at(0, 0.4 + 3.2 + 0.62, 0.3)) * CFrame.Angles(0, 0, math.rad(90)), C3(250, 240, 215)); milk.Shape = Enum.PartType.Cylinder
	for i = 1, 9 do
		local a = i * 2.4
		local c = part(bw, "O", V3(0.1, 0.28, 0.28), CFrame.new(at(math.cos(a) * 0.5 * (i % 3 + 1) / 3, 0.4 + 3.2 + 0.7, 0.3 + math.sin(a) * 0.5 * (i % 3 + 1) / 3)), C3(222, 170, 60)); c.Shape = Enum.PartType.Cylinder
		c.CFrame = c.CFrame * CFrame.Angles(0, 0, math.rad(90))
	end
	bw.PrimaryPart = bowl; bw.Parent = m
	return m
end

function RC.build()
	local set = workspace:FindFirstChild("Set") or Instance.new("Folder", workspace)
	set.Name = "Set"
	for _, n in ipairs({"RoomNine", "KitchenRC"}) do local old = set:FindFirstChild(n); if old then old:Destroy() end end
	roomNine(set); kitchen(set)
	RC.initPage()
	RC.page("roll")
end

-- ---------------------------------------------------------------------------------------------------------------- runtime helpers (server)
local function R9() return workspace.Set.RoomNine end
function RC.R(x, z) return RC.O + V3(x, 0, z) end        -- Room Nine local -> world (K.place finds the floor)
function RC.Kt(x, z) return RC.KO + V3(x, 0, z) end      -- kitchen local -> world
function RC.seat(who) return RC.O + V3(RC.DESK[who], 2.4, SEATZ) end   -- chair seat top (world y 2.9), the K.sit input
function RC.board(text) R9().Whiteboard.SurfaceGui.T.Text = text end
function RC.photo(text) R9().PhotoLabel.Lab.SurfaceGui.Label.Text = text end

-- a nameplate flips over (a full turn about its width) and shows `text` halfway through
function RC.plate(who, text)
	local p = R9()["NP_" .. who].Plate
	local base = p.CFrame
	task.spawn(function()
		local t0 = os.clock(); local swapped = false
		while true do
			local u = math.clamp((os.clock() - t0) / 0.5, 0, 1)
			p.CFrame = base * CFrame.Angles(math.rad(360 * u), 0, 0)
			if not swapped and u >= 0.5 then swapped = true; p.SurfaceGui.T.Text = text end
			if u >= 1 then break end
			RunService.Heartbeat:Wait()
		end
		p.CFrame = base
	end)
end
function RC.plateNow(who, text) R9()["NP_" .. who].Plate.SurfaceGui.T.Text = text end

-- the clipboard page. mode: "roll" (3 names), "dana" (+ DANA PIKE, no tick), "tick" (Dana ticked), "crossed" (every old Dana struck out)
local function check(parent, x, y)
	local f = Instance.new("Frame"); f.BackgroundTransparency = 1; f.Position = UDim2.fromScale(x, y); f.Size = UDim2.fromScale(0.12, 0.09); f.Name = "Tick"; f.Parent = parent
	rect(f, UDim2.fromScale(0.05, 0.5), UDim2.fromScale(0.4, 0.2), C3(30, 150, 60), 45)
	rect(f, UDim2.fromScale(0.25, 0.35), UDim2.fromScale(0.75, 0.2), C3(30, 150, 60), -50)
end
local function fillPage(g, mode)
	local ink, wet = C3(35, 35, 45), C3(30, 60, 200)
	label(g, "ROOM 9 ROLL", UDim2.fromScale(0.05, 0.02), UDim2.fromScale(0.9, 0.09), ink)
	local names = {"JUNO REYES", "LEO PARK", "SAM COLE"}
	if mode == "crossed" then
		label(g, "DANA PIKE", UDim2.fromScale(0.05, 0.13), UDim2.fromScale(0.72, 0.12), ink)
		check(g, 0.8, 0.14)
		for i, n in ipairs({"TIM", "PRIYA", "MARCUS", "LEO"}) do
			local t = label(g, "<s>" .. n .. "</s>", UDim2.fromScale(0.1, 0.27 + (i - 1) * 0.15), UDim2.fromScale(0.8, 0.12), i == 4 and wet or ink)
			t.RichText = true
		end
		return
	end
	for i, n in ipairs(names) do
		label(g, n, UDim2.fromScale(0.05, 0.13 + (i - 1) * 0.16), UDim2.fromScale(0.72, 0.12), ink)
		check(g, 0.8, 0.14 + (i - 1) * 0.16)
	end
	if mode == "dana" or mode == "tick" then
		label(g, "DANA PIKE", UDim2.fromScale(0.05, 0.13 + 3 * 0.16), UDim2.fromScale(0.72, 0.12), C3(190, 40, 40))
		if mode == "tick" then check(g, 0.8, 0.14 + 3 * 0.16) end
	end
end

-- every page mode is built ONCE (a SurfaceGui made in Play shows blank for its first frames); RC.page only toggles which frame is visible
function RC.initPage()
	local pg = gui(workspace.Set.RoomNine.Clipboard.Page, Enum.NormalId.Top, 260)
	for _, mode in ipairs({"roll", "dana", "tick", "crossed"}) do
		local f = Instance.new("Frame"); f.Name = mode; f.Size = UDim2.fromScale(1, 1); f.BackgroundTransparency = 1; f.Visible = false; f.Parent = pg
		fillPage(f, mode)
	end
end
function RC.page(mode)
	for _, f in ipairs(R9().Clipboard.Page.SurfaceGui:GetChildren()) do f.Visible = (f.Name == mode) end
end

-- Mr. Grey taps the clipboard: two quick hops
function RC.tap()
	local b = R9().Clipboard; local base = b:GetPivot()
	task.spawn(function() for _ = 1, 2 do b:PivotTo(base * CFrame.new(0, 0.14, 0)); task.wait(0.07); b:PivotTo(base); task.wait(0.2) end end)
end

function RC.bowl(on)
	for _, d in ipairs(workspace.Set.KitchenRC.Bowl:GetChildren()) do d.Transparency = on and 0 or 1 end
end

return RC
