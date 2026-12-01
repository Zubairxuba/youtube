-- "The Spare Key" sets + helpers (ReplicatedStorage.KEY). Build once in Edit:  require(KEY:Clone()).buildAll()   (idempotent)
--  * Set.KeyShop  : a no-ceiling key-shop room at (160, 0, -380): key wall, counter, key machine (+ tray), shelves.
--  * Set.NineBirch: a brick facade with a hinged door + hallway stub on the real street lot at x -30, z 68 (street = -X).
--                   KEY.house("9", yellow) / KEY.house("12", wood) turns it into Nine Birch or Twelve Birch (Sam's).
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local V3, C3 = Vector3.new, Color3.fromRGB
local KEY = {}

KEY.SHOP = V3(160, 0, -380)           -- shop centre; floor top y = 1.0; counter along x at z -4; the key wall is the north wall (z -11), faces +Z
KEY.H = V3(-30, 0.5, 68)              -- facade wall plane x = -30 (street at -X), door centred at z 68, porch top y = 1.0
KEY.HINGE_Z = 70                      -- door hinge (z), the latch side is z 66

local function part(parent, name, size, cf, color, mat, shape)
	local p = Instance.new("Part"); p.Name = name; p.Anchored = true; p.CanCollide = false; p.CanTouch = false; p.CastShadow = false
	p.Size = size; p.CFrame = cf; p.Color = color; p.Material = mat or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = parent; return p
end
local function solid(p) p.CanCollide = true; return p end
local function label(p, text, face, fg, font, pps)
	local g = Instance.new("SurfaceGui"); g.Face = face or Enum.NormalId.Front; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = pps or 90; g.LightInfluence = 0; g.Parent = p
	local t = Instance.new("TextLabel"); t.Name = "T"; t.Size = UDim2.fromScale(0.92, 0.84); t.Position = UDim2.fromScale(0.04, 0.08)
	t.BackgroundTransparency = 1; t.TextScaled = true; t.TextWrapped = true; t.Text = text
	t.Font = font or Enum.Font.GothamBlack; t.TextColor3 = fg or C3(30, 30, 30); t.Parent = g
	return t
end
local function setText(p, text) local g = p and p:FindFirstChildOfClass("SurfaceGui"); local t = g and g:FindFirstChild("T"); if t then t.Text = text end end

local BRASS, CREAM, BLUE_INK = C3(214, 172, 60), C3(250, 244, 225), C3(36, 60, 200)

-- one key + hanging tag. Local frame: tip = +Z, head ring at z 0. Mode "hang" (default): tag hangs below the head, text faces -Z.
-- Mode "flat": the tag lies beyond the head (z -1.2), text faces up (+Y). Orient with KEY.orient(pos, tip, up).
function KEY.orient(pos, tip, up) return CFrame.lookAt(pos, pos - tip, up or V3(0, 1, 0)) end
function KEY.key(parent, name, text, cf, o)
	o = o or {}
	local s = o.scale or 1
	local m = Instance.new("Model"); m.Name = name
	local shaft = part(m, "Shaft", V3(0.16, 0.16, 1.6) * s, cf * CFrame.new(0, 0, 0.9 * s), BRASS, Enum.Material.Metal)
	part(m, "Tooth1", V3(0.14, 0.34, 0.2) * s, cf * CFrame.new(0, -0.2 * s, 1.45 * s), BRASS, Enum.Material.Metal)
	part(m, "Tooth2", V3(0.14, 0.26, 0.2) * s, cf * CFrame.new(0, -0.17 * s, 1.1 * s), BRASS, Enum.Material.Metal)
	local head = part(m, "Head", V3(0.14, 1.0, 1.0) * s, cf * CFrame.Angles(0, math.rad(90), 0), BRASS, Enum.Material.Metal, Enum.PartType.Cylinder)
	local tag
	if o.flat then
		tag = part(m, "Tag", V3(1.6, 0.06, 1.1) * s, cf * CFrame.new(0, 0, -1.3 * s), CREAM)
		label(tag, text, Enum.NormalId.Top, BLUE_INK, Enum.Font.Kalam, 110)
		part(m, "String", V3(0.05, 0.05, 0.5) * s, cf * CFrame.new(0, 0, -0.62 * s), C3(200, 60, 60))
	else
		tag = part(m, "Tag", V3(1.6, 1.1, 0.06) * s, cf * CFrame.new(0, -1.25 * s, -0.1 * s), CREAM)
		label(tag, text, Enum.NormalId.Front, BLUE_INK, Enum.Font.Kalam, 110)   -- Front = local -Z = behind the key (toward the street for the lock key)
		part(m, "String", V3(0.05, 0.55, 0.05) * s, cf * CFrame.new(0, -0.55 * s, -0.05 * s), C3(200, 60, 60))
	end
	m.PrimaryPart = shaft
	m.Parent = parent
	return m
end

---------------------------------------------------------------- the shop
local function buildShop(Set)
	local old = Set:FindFirstChild("KeyShop"); if old then old:Destroy() end
	local m = Instance.new("Model"); m.Name = "KeyShop"
	local O = KEY.SHOP
	local W, D, H, FY = 26, 22, 11, 1.0
	local function at(x, y, z) return CFrame.new(O + V3(x, y, z)) end
	local cream, wains, wood = C3(238, 226, 200), C3(120, 160, 150), C3(150, 105, 70)
	solid(part(m, "Floor", V3(W, 0.4, D), at(0, FY - 0.2, 0), C3(176, 132, 92), Enum.Material.WoodPlanks))
	local function wall(name, size, cf) return solid(part(m, name, size, cf, cream)) end
	wall("WallN", V3(W, H, 0.5), at(0, FY + H / 2, -D / 2))
	wall("WallE", V3(0.5, H, D), at(W / 2, FY + H / 2, 0))
	wall("WallW", V3(0.5, H, D), at(-W / 2, FY + H / 2, 0))
	wall("WallS1", V3((W - 4) / 2, H, 0.5), at(-(W + 4) / 4, FY + H / 2, D / 2))
	wall("WallS2", V3((W - 4) / 2, H, 0.5), at((W + 4) / 4, FY + H / 2, D / 2))
	wall("WallS3", V3(4, H - 7.5, 0.5), at(0, FY + 7.5 + (H - 7.5) / 2, D / 2))
	part(m, "ShopDoor", V3(3.6, 7.2, 0.3), at(0, FY + 3.6, D / 2 - 0.1), C3(120, 70, 45), Enum.Material.Wood)
	for _, s in ipairs({{V3(W, 3, 0.1), at(0, FY + 1.5, -D / 2 + 0.3)}, {V3(0.1, 3, D), at(W / 2 - 0.3, FY + 1.5, 0)}, {V3(0.1, 3, D), at(-W / 2 + 0.3, FY + 1.5, 0)}}) do
		part(m, "Wainscot", s[1], s[2], wains)
	end
	-- KEY WALL (north wall, faces +Z): pegboard + 5 rows x 11 hooks. Six hooks hold only a red tag ("one tag").
	local wallM = Instance.new("Model"); wallM.Name = "KeyWall"; wallM.Parent = m
	local board = part(wallM, "KeyBoard", V3(18, 6.6, 0.2), at(0, FY + 5.6, -D / 2 + 0.35), C3(206, 160, 108), Enum.Material.Wood)
	local gap = {["2,3"] = true, ["2,9"] = true, ["3,6"] = true, ["4,2"] = true, ["4,8"] = true, ["5,5"] = true}
	local rows = {8.4, 7.4, 6.4, 5.4, 4.4}   -- hook height above the floor top
	for r, hy in ipairs(rows) do
		for c = 1, 11 do
			local x, z = -8 + (c - 1) * 1.6, -D / 2 + 0.5
			local gapped = gap[r .. "," .. c]
			local hk = Instance.new("Model"); hk.Name = gapped and ("RT_" .. r .. c) or ((r == 1 and c == 6) and "HookKey" or "KeyHang"); hk.Parent = wallM
			part(hk, "Hook", V3(0.08, 0.08, 0.3), at(x, FY + hy + 0.55, z + 0.15), C3(60, 60, 64), Enum.Material.Metal)
			if gapped then
				part(hk, "RedTag", V3(0.55, 0.7, 0.04), at(x, FY + hy, z + 0.3), C3(210, 40, 40))
			else
				part(hk, "KeyHead", V3(0.34, 0.34, 0.08), at(x, FY + hy + 0.3, z + 0.3), BRASS, Enum.Material.Metal, Enum.PartType.Cylinder).CFrame = at(x, FY + hy + 0.3, z + 0.3) * CFrame.Angles(0, math.rad(90), 0)
				part(hk, "KeyShaft", V3(0.1, 0.85, 0.06), at(x, FY + hy - 0.15, z + 0.3), BRASS, Enum.Material.Metal)
				part(hk, "KeyTag", V3(0.5, 0.35, 0.03), at(x, FY + hy - 0.62, z + 0.3), CREAM)
			end
		end
	end
	local sign = part(m, "ShopSign", V3(9, 1.5, 0.15), at(0, FY + 9.9, -D / 2 + 0.4), C3(40, 90, 80)); label(sign, "KEYS CUT WHILE U WAIT", Enum.NormalId.Front, C3(250, 244, 225), Enum.Font.GothamBlack, 80)
	-- counter (x -9..5, z -4) with the machine; the shopkeeper stands behind it (z -7), customers in front (z +1)
	solid(part(m, "Counter", V3(14, 2.3, 2), at(-2, FY + 1.15, -4), C3(240, 238, 230)))   -- low (waist high) so the shopkeeper films chest-up over it
	part(m, "CounterTop", V3(14.4, 0.25, 2.4), at(-2, FY + 2.425, -4), C3(110, 74, 48), Enum.Material.Wood)
	local top = FY + 2.55
	local mx, mz = -3, -4.2
	local mach = Instance.new("Model"); mach.Name = "Machine"; mach.Parent = m
	local body = part(mach, "Body", V3(3.2, 2.2, 1.6), at(mx, top + 1.1, mz), C3(104, 160, 170), Enum.Material.Metal)
	part(mach, "TopPlate", V3(3.3, 0.18, 1.7), at(mx, top + 2.25, mz), C3(78, 120, 128), Enum.Material.Metal)
	part(mach, "Slot", V3(1.3, 0.14, 0.08), at(mx + 0.6, top + 0.9, mz + 0.82), C3(10, 10, 12))
	part(mach, "Panel", V3(1.0, 0.6, 0.06), at(mx - 0.9, top + 0.55, mz + 0.82), C3(230, 230, 225));
	label(mach.Panel, "KEYS", Enum.NormalId.Front, C3(190, 30, 30), Enum.Font.GothamBlack, 60)
	local wheelBase = CFrame.new(O + V3(mx - 0.8, top + 1.55, mz + 0.95)) * CFrame.Angles(0, math.rad(90), 0)
	local wheel = part(mach, "Wheel", V3(0.3, 1.4, 1.4), wheelBase, C3(160, 160, 168), Enum.Material.Metal, Enum.PartType.Cylinder)
	part(mach, "WheelHub", V3(0.4, 0.3, 0.3), wheelBase * CFrame.new(0.05, 0, 0), C3(60, 60, 64), Enum.Material.Metal, Enum.PartType.Cylinder)
	local vise = part(mach, "Vise", V3(1.0, 0.7, 0.5), at(mx + 0.9, top + 1.3, mz + 0.95), C3(120, 120, 128), Enum.Material.Metal)
	local trayCF = at(mx + 0.6, top + 0.05, mz + 1.55)
	part(m, "Tray", V3(1.9, 0.1, 1.0), trayCF, C3(200, 200, 205), Enum.Material.Metal)
	part(m, "TrayRimF", V3(1.9, 0.22, 0.08), trayCF * CFrame.new(0, 0.1, 0.5), C3(200, 200, 205), Enum.Material.Metal)
	part(m, "TrayRimL", V3(0.08, 0.22, 1.0), trayCF * CFrame.new(-0.95, 0.1, 0), C3(200, 200, 205), Enum.Material.Metal)
	part(m, "TrayRimR", V3(0.08, 0.22, 1.0), trayCF * CFrame.new(0.95, 0.1, 0), C3(200, 200, 205), Enum.Material.Metal)
	-- side shelves with boxes (low density, only for texture)
	for _, side in ipairs({-1, 1}) do
		local sx = side * (W / 2 - 1.0)
		solid(part(m, "Shelf", V3(1.6, 5.4, 12), at(sx, FY + 2.7, 3.5), wood, Enum.Material.Wood))
		for i = 0, 5 do
			local c = ({C3(200, 60, 50), C3(60, 120, 190), C3(235, 190, 60), C3(80, 160, 90)})[i % 4 + 1]
			part(m, "ShelfBox", V3(1.2, 1.0, 1.4), at(sx - side * 0.9, FY + 3.2 + (i % 2) * 1.3, -1.5 + i * 2.1), c)
		end
	end
	m.Parent = Set
	KEY._wheel, KEY._wheelBase, KEY._mach = wheel, wheelBase, mach
	KEY._trayCF = trayCF
	return m
end

function KEY.shopSlot() return KEY.SHOP + V3(-3 + 0.6, 1.0 + 2.55 + 0.9, -4.2 + 0.9) end
function KEY.shopTray() return KEY.SHOP + V3(-3 + 0.6, 1.0 + 2.55 + 0.2, -4.2 + 1.55) end

-- the machine grinds: the wheel spins and the body shakes (on = true/false). Also run by the Director through KEY.machine(true).
local grindConn
function KEY.machine(on)
	if grindConn then grindConn:Disconnect(); grindConn = nil end
	local shop = workspace.Set:FindFirstChild("KeyShop") or game.ServerStorage:FindFirstChild("Hidden") and game.ServerStorage.Hidden:FindFirstChild("KeyShop")
	local mach = shop and shop:FindFirstChild("Machine"); local wheel = mach and mach:FindFirstChild("Wheel"); local body = mach and mach:FindFirstChild("Body")
	if not (wheel and body) then return end
	local wb = wheel:GetAttribute("BaseCF") or wheel.CFrame; wheel:SetAttribute("BaseCF", wb)
	local bb = body:GetAttribute("BaseCF") or body.CFrame; body:SetAttribute("BaseCF", bb)
	if not on then wheel.CFrame = wb; body.CFrame = bb; return end
	local a = 0
	grindConn = RunService.Heartbeat:Connect(function(dt)
		a += dt * 40
		wheel.CFrame = wb * CFrame.Angles(a, 0, 0)
		body.CFrame = bb * CFrame.new(math.sin(a * 2.3) * 0.03, math.cos(a * 3.1) * 0.025, 0)
	end)
end

-- a flat key (text up) falls from `from` to `to` in `dur` s and stays as FX.<name>. tip = world direction of the key tip.
local function fall(name, text, from, to, dur, tip)
	local fx = workspace.FX
	local old = fx:FindFirstChild(name); if old then old:Destroy() end
	local k = KEY.key(fx, name, text, KEY.orient(to, tip or V3(1, 0, 0)), {flat = true})
	local goal = k:GetPivot()
	local a = KEY.orient(from, tip or V3(1, 0, 0)) * CFrame.Angles(0, 0, 0.9)
	k:PivotTo(a)
	local t0, d = os.clock(), dur or 0.3
	local c; c = RunService.Heartbeat:Connect(function()
		local u = math.min(1, (os.clock() - t0) / d); u = u * u
		if k.Parent then k:PivotTo(a:Lerp(goal, u)) end
		if u >= 1 then c:Disconnect() end
	end)
	return k
end
-- a freshly cut key falls out of the slot into the tray (FX.TrayKey)
function KEY.dropKey(text, dur) return fall("TrayKey", text, KEY.shopSlot(), KEY.shopTray(), dur) end
-- the key falls out of the lock onto the porch (FX.FallenKey)
function KEY.fallKey(text, dur) return fall("FallenKey", text, V3(-30.4, 5.0, 67.0), V3(-32.3, 1.16, 65.6), dur, V3(0, 0, 1)) end

---------------------------------------------------------------- the house (Nine Birch / Twelve Birch)
local function buildHouse(Set)
	local old = Set:FindFirstChild("NineBirch"); if old then old:Destroy() end
	local m = Instance.new("Model"); m.Name = "NineBirch"
	local H = KEY.H
	local function at(x, y, z) return CFrame.new(V3(-30 + x, y, 68 + z)) end    -- x: +x = into the house, y: world, z: along the street
	local brick = C3(176, 96, 72)
	-- path from the sidewalk (x -52) to the porch, porch slab (top y 1.0)
	part(m, "Path", V3(16, 0.15, 3.6), at(-15, 0.575, 0), C3(196, 192, 186))
	solid(part(m, "Porch", V3(7, 0.5, 11), at(-3.5, 0.75, 0), C3(200, 196, 188)))
	local function wall(name, size, cf) return solid(part(m, name, size, cf, brick, Enum.Material.Brick)) end
	wall("WallL", V3(1, 9, 6), at(0, 5.0, -5)); wall("WallR", V3(1, 9, 6), at(0, 5.0, 5)); wall("Lintel", V3(1, 1.5, 4), at(0, 8.75, 0))
	for _, z in ipairs({-5, 5}) do   -- windows
		part(m, "WinFrame", V3(0.15, 3.6, 3.6), at(-0.55, 5.6, z), C3(245, 245, 240))
		part(m, "WinGlass", V3(0.12, 3.0, 3.0), at(-0.62, 5.6, z), C3(170, 205, 230), Enum.Material.Glass)
	end
	part(m, "Cornice", V3(1.6, 0.5, 17), at(-0.3, 9.75, 0), C3(60, 50, 50))
	local hn = Instance.new("Model"); hn.Name = "HouseNumber"; hn.Parent = m
	local plate = part(hn, "NumberPlate", V3(1.6, 1.1, 0.1), CFrame.lookAt(V3(-30.62, 8.8, 68), V3(-31.62, 8.8, 68)), CREAM)
	label(plate, "9", Enum.NormalId.Front, C3(30, 30, 30), Enum.Font.GothamBlack, 100)
	for _, z in ipairs({-3.4, 3.4}) do part(m, "Pot", V3(1.3, 1.1, 1.3), at(-6, 1.55, z), C3(190, 90, 60), Enum.Material.Concrete, Enum.PartType.Cylinder).CFrame = at(-6, 1.55, z) * CFrame.Angles(0, 0, math.rad(90))
		part(m, "Bloom", V3(1.7, 1.2, 1.7), at(-6, 2.6, z), C3(230, 90, 140), nil, Enum.PartType.Ball) end
	-- hallway stub behind the door (dark, closed on top so it reads as an interior)
	local dark = C3(84, 68, 64)
	solid(part(m, "HallFloor", V3(9, 0.4, 12), at(4.5, 0.8, 0), C3(104, 80, 62), Enum.Material.WoodPlanks))
	part(m, "HallWallL", V3(9, 8, 0.4), at(4.5, 5.0, -6), dark); part(m, "HallWallR", V3(9, 8, 0.4), at(4.5, 5.0, 6), dark)
	part(m, "HallBack", V3(0.4, 8, 12.4), at(9, 5.0, 0), dark)   -- no ceiling: it lifted the camera (WORKFLOW 3l)
	-- family photo on the back wall facing the door (-X): 3 slots, the third is EMPTY (Juno's)
	local phm = Instance.new("Model"); phm.Name = "FamilyPhoto"; phm.Parent = m
	local ph = part(phm, "Photo", V3(0.12, 3.6, 5.2), at(8.75, 5.4, 0), C3(60, 40, 30))
	local gui = Instance.new("SurfaceGui"); gui.Name = "PhotoGui"; gui.Face = Enum.NormalId.Left; gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; gui.PixelsPerStud = 60; gui.LightInfluence = 0; gui.Parent = ph
	local bg = Instance.new("Frame"); bg.Size = UDim2.fromScale(0.92, 0.9); bg.Position = UDim2.fromScale(0.04, 0.05); bg.BackgroundColor3 = C3(150, 196, 226); bg.BorderSizePixel = 0; bg.Parent = gui
	local function fig(x, w, h, col, skin)
		local b = Instance.new("Frame"); b.Size = UDim2.fromScale(w, h); b.Position = UDim2.fromScale(x, 1 - h); b.BackgroundColor3 = col; b.BorderSizePixel = 0; b.Parent = bg
		local hd = Instance.new("Frame"); hd.Size = UDim2.fromScale(w * 0.8, w * 0.8 * (5.2 / 3.6)); hd.Position = UDim2.fromScale(x + w * 0.1, 1 - h - w * 0.8 * (5.2 / 3.6)); hd.BackgroundColor3 = skin
		hd.BorderSizePixel = 0; hd.Parent = bg; Instance.new("UICorner", hd).CornerRadius = UDim.new(1, 0)
	end
	fig(0.08, 0.22, 0.38, C3(120, 70, 130), C3(160, 110, 80)); fig(0.34, 0.22, 0.42, C3(90, 90, 140), C3(141, 95, 69))
	local gapf = Instance.new("Frame"); gapf.Name = "Gap"; gapf.Size = UDim2.fromScale(0.2, 0.3); gapf.Position = UDim2.fromScale(0.68, 0.7); gapf.BackgroundTransparency = 1; gapf.Parent = bg
	local st = Instance.new("UIStroke"); st.Color = C3(245, 245, 235); st.Thickness = 3; st.Transparency = 0.55; st.Parent = gapf
	part(m, "CoatHook", V3(0.2, 0.2, 2.6), at(8.8, 6.6, -1.8), C3(60, 60, 64), Enum.Material.Metal)
	local cm = Instance.new("Model"); cm.Name = "MomCoat"; cm.Parent = m
	part(cm, "Coat", V3(0.5, 3.2, 1.6), at(8.5, 5.0, -1.8), C3(120, 70, 130), Enum.Material.Fabric)
	local sm = Instance.new("Model"); sm.Name = "Shoes"; sm.Parent = m
	part(sm, "ShoeA", V3(1.4, 0.5, 0.6), at(7.6, 1.25, 0.9), C3(200, 60, 50)); part(sm, "ShoeB", V3(1.4, 0.5, 0.6), at(7.5, 1.25, -0.2), C3(200, 60, 50))
	-- the door: hinged at z = HINGE_Z, opens INTO the house; the model's pivot is the leaf centre
	local door = Instance.new("Model"); door.Name = "NB_Door"; door.Parent = m
	local leaf = part(door, "Leaf", V3(0.4, 7, 4), CFrame.new(V3(-29.9, 4.5, 68)), C3(240, 196, 52), Enum.Material.SmoothPlastic)
	part(door, "Panel1", V3(0.1, 2.6, 2.6), CFrame.new(V3(-30.14, 6.4, 68)), C3(225, 178, 40)); part(door, "Panel2", V3(0.1, 2.6, 2.6), CFrame.new(V3(-30.14, 2.9, 68)), C3(225, 178, 40))
	part(door, "Knob", V3(0.45, 0.45, 0.45), CFrame.new(V3(-30.3, 4.4, 67.0)), C3(214, 172, 60), Enum.Material.Metal, Enum.PartType.Ball)
	part(door, "Keyhole", V3(0.1, 0.5, 0.5), CFrame.new(V3(-30.15, 5.2, 67.0)), C3(214, 172, 60), Enum.Material.Metal)
	door.PrimaryPart = leaf
	-- doormat in front of the door
	local mat = part(m, "Mat", V3(3.6, 0.1, 2.4), at(-1.8, 1.05, 0), C3(150, 112, 76), Enum.Material.Fabric)
	label(mat, "WELCOME", Enum.NormalId.Top, C3(250, 244, 225), Enum.Font.GothamBlack, 60)
	m.Parent = Set
	return m
end

local function doorCF(theta) return CFrame.new(V3(-29.9, 0, KEY.HINGE_Z)) * CFrame.Angles(0, theta, 0) * CFrame.new(0, 4.5, -2) end
local function house() return workspace.Set:FindFirstChild("NineBirch") or (game.ServerStorage:FindFirstChild("Hidden") and game.ServerStorage.Hidden:FindFirstChild("NineBirch")) end

-- turn the door (open = true swings it 100 deg inward over `secs`; false closes it). Sets the leaf instantly when secs is 0/nil.
local doorTok = 0
function KEY.door(open, secs, deg)
	local h = house(); local d = h and h:FindFirstChild("NB_Door"); if not d then return end
	doorTok += 1; local tok = doorTok
	local a0 = d:GetAttribute("Theta") or 0
	local a1 = open and -math.rad(deg or 100) or 0
	if not secs or secs <= 0 then d:PivotTo(doorCF(a1)); d:SetAttribute("Theta", a1); return end
	local t0 = os.clock()
	local c; c = RunService.Heartbeat:Connect(function()
		if tok ~= doorTok then c:Disconnect(); return end
		local a = math.min(1, (os.clock() - t0) / secs); local e = a * a * (3 - 2 * a)
		local th = a0 + (a1 - a0) * e
		d:PivotTo(doorCF(th)); d:SetAttribute("Theta", th)
		if a >= 1 then c:Disconnect() end
	end)
end

-- which house this is: number on the plate + door colour. KEY.house("9", YELLOW) / KEY.house("12", WOOD)
KEY.YELLOW, KEY.WOOD = C3(240, 196, 52), C3(120, 70, 45)
function KEY.house(num, doorColor)
	local h = house(); if not h then return end
	setText(h:FindFirstChild("NumberPlate", true), num)
	for _, n in ipairs({"Leaf"}) do h.NB_Door[n].Color = doorColor end
	for _, n in ipairs({"Panel1", "Panel2"}) do h.NB_Door[n].Color = doorColor:Lerp(C3(0, 0, 0), 0.12) end
end

-- the tagged key sitting in the lock (on the door, moves with it). off = true removes it.
function KEY.lockKey(text)
	local h = house(); local d = h and h:FindFirstChild("NB_Door"); if not d then return end
	local old = d:FindFirstChild("LockKey")
	if old and text and old:GetAttribute("Txt") == text then return old end   -- keep it: a re-created tag flashes blank for a frame
	if old then old:Destroy() end
	if not text then return end
	local k = KEY.key(d, "LockKey", text, KEY.orient(V3(-30.25, 5.2, 67.0), V3(1, 0, 0), V3(0, 1, 0)), {scale = 0.95})   -- tag text faces the street (-X)
	k:SetAttribute("Txt", text)
	return k
end
-- the key on the doormat (Twelve Birch): the tag text readable from the street, key lying on the mat
function KEY.matKey(text)
	local fx = workspace.FX
	local old = fx:FindFirstChild("MatKey"); if old then old:Destroy() end
	if not text then return end
	local k = KEY.key(fx, "MatKey", text, KEY.orient(V3(-32.4, 1.16, 68), V3(0, 0, 1), V3(0, 1, 0)), {flat = true, scale = 1.1})
	return k
end

---------------------------------------------------------------- props: Juno's jacket (held by Sam)
local function buildProps()
	local Props = game.ServerStorage:FindFirstChild("Props") or Instance.new("Folder", game.ServerStorage); Props.Name = "Props"
	local old = Props:FindFirstChild("JunoJacket"); if old then old:Destroy() end
	local m = Instance.new("Model"); m.Name = "JunoJacket"
	local body = part(m, "Body", V3(1.3, 0.35, 1.6), CFrame.new(), C3(66, 104, 168), Enum.Material.Fabric)
	part(m, "SleeveL", V3(0.4, 0.3, 1.1), CFrame.new(-0.7, 0, 0.7) * CFrame.Angles(0, math.rad(-20), 0), C3(60, 96, 158), Enum.Material.Fabric)
	part(m, "SleeveR", V3(0.4, 0.3, 1.1), CFrame.new(0.7, 0, 0.7) * CFrame.Angles(0, math.rad(20), 0), C3(60, 96, 158), Enum.Material.Fabric)
	part(m, "Collar", V3(0.9, 0.2, 0.3), CFrame.new(0, 0.2, -0.75), C3(210, 210, 205), Enum.Material.Fabric)
	for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = false; local w = Instance.new("WeldConstraint"); w.Part0 = body; w.Part1 = d; w.Parent = d end end
	m.PrimaryPart = body; m.Parent = Props
	local oldk = Props:FindFirstChild("SpareKey"); if oldk then oldk:Destroy() end
	local k = KEY.key(Props, "SpareKey", "Twelve Birch Street. SAM.", CFrame.new(), {scale = 0.8})
	local root = k.PrimaryPart
	for _, d in ipairs(k:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = false; if d ~= root then local w = Instance.new("WeldConstraint"); w.Part0 = root; w.Part1 = d; w.Parent = d end end end
end

function KEY.buildAll()
	local Set = workspace.Set
	buildShop(Set); buildHouse(Set); buildProps()
	return "built KeyShop, NineBirch, Props.JunoJacket"
end

-- clear everything transient this module creates in FX and put the machine/door back at rest
function KEY.reset()
	KEY.machine(false)
	KEY.door(false, 0); KEY.house("9", KEY.YELLOW); KEY.lockKey(nil)
end

return KEY
