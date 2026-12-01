-- "Locker Thirteen" sets (ReplicatedStorage.LK). Built once in Edit: require(LK).build() -> workspace.Set.Hall / StairsLK. Room Nine + KitchenRC come from RC.lua (reused).
-- Hall: a long corridor along x (60 x 18, open-top). 12 red lockers on the -z wall (Sam walks +x, they are on his LEFT), a 13th hidden inside the wall at x = 16.
-- Stairs: 12 steps + a low 13th step at the bottom, going down toward -x.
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
local LK = {}
LK.O = V3(0, 0.5, 200)       -- hall centre
LK.SO = V3(160, 0.5, 200)    -- stairs room centre
local FLOOR = 0.9
LK.LX = function(i) return -20 + (i - 1) * 3.0 end   -- locker i centre x (13 -> 16)
local LZ = -8.7   -- inner face of the locker wall (z, local)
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
local RED, DARKIN = C3(176, 38, 44), C3(28, 28, 34)
local function locker(m, i)
	local x = LK.LX(i); local o = LK.O
	local lm = Instance.new("Model"); lm.Name = "L" .. i; lm.Parent = m
	local body = part(lm, "Body", V3(3.0, 7.0, 1.4), CFrame.new(o + V3(x, FLOOR - o.Y + 3.5, LZ + 0.7)), DARKIN)
	local door = part(lm, "Door", V3(2.8, 6.6, 0.12), CFrame.new(o + V3(x, FLOOR - o.Y + 3.5, LZ + 1.46)), RED)
	local g = gui(door, Enum.NormalId.Back, 50)
	label(g, tostring(i), UDim2.fromScale(0.2, 0.04), UDim2.fromScale(0.6, 0.14), C3(250, 245, 235), Enum.Font.GothamBlack)
	for k = 0, 2 do part(lm, "Vent" .. k, V3(1.6, 0.12, 0.05), CFrame.new(o + V3(x, FLOOR - o.Y + 5.6 - k * 0.35, LZ + 1.54)), C3(90, 18, 22)) end
	part(lm, "Handle", V3(0.3, 0.7, 0.2), CFrame.new(o + V3(x + 0.9, FLOOR - o.Y + 3.0, LZ + 1.62)), C3(200, 200, 205), Enum.Material.Metal)
	lm.PrimaryPart = body
	return lm
end
local function hall(set)
	local o = LK.O
	local m = room(set, "Hall", o, 60, 18, C3(222, 228, 232), C3(168, 160, 146))
	local function at(x, y, z) return o + V3(x, y, z) end
	for i = 1, 12 do locker(m, i) end
	-- the dented door (1) and the cat sticker (2)
	part(m.L1, "Dent", V3(1.3, 1.2, 0.08), CFrame.new(at(LK.LX(1), FLOOR - o.Y + 2.6, LZ + 1.55)) * CFrame.Angles(0, 0, math.rad(25)), C3(120, 22, 28))
	local cat = part(m.L2, "Cat", V3(1.4, 1.4, 0.06), CFrame.new(at(LK.LX(2), FLOOR - o.Y + 4.4, LZ + 1.54)), C3(240, 170, 60))
	label(gui(cat, Enum.NormalId.Back, 60), "CAT", UDim2.fromScale(0, 0.1), UDim2.fromScale(1, 0.8), C3(40, 30, 20))
	-- locker 13: hidden INSIDE the wall until LK.slide13()
	local l13 = locker(m, 13); l13.Name = "L13"
	local lab = part(l13, "Label", V3(2.0, 0.9, 0.05), CFrame.new(at(LK.LX(13), FLOOR - o.Y + 4.7, LZ + 1.58)), C3(250, 250, 244))
	label(gui(lab, Enum.NormalId.Back, 70), "LEO PARK", UDim2.fromScale(0.04, 0.05), UDim2.fromScale(0.92, 0.9), C3(25, 50, 190)).Name = "T"
	l13:PivotTo(l13:GetPivot() * CFrame.new(0, 0, -1.6))
	-- the grey sleeve out of locker 13 (LK.sleeve): hidden until used
	local sl = Instance.new("Model"); sl.Name = "Sleeve"; sl.Parent = m
	local arm = part(sl, "Arm", V3(0.9, 0.9, 4.0), CFrame.new(at(LK.LX(13), FLOOR - o.Y + 3.8, LZ + 2.2)), C3(78, 82, 80))
	part(sl, "Hand", V3(0.7, 0.5, 0.9), CFrame.new(at(LK.LX(13), FLOOR - o.Y + 3.8, LZ + 4.4)), C3(225, 215, 205))
	sl.PrimaryPart = arm
	for _, d in ipairs(sl:GetChildren()) do d.Transparency = 1 end
	-- far end: the office door
	part(m, "OfficeFrame", V3(0.3, 7.6, 4.4), CFrame.new(at(29.7, FLOOR - o.Y + 3.8, 0)), C3(120, 80, 50))
	local od = part(m, "OfficeDoor", V3(0.2, 7.0, 3.8), CFrame.new(at(29.55, FLOOR - o.Y + 3.5, 0)), C3(205, 168, 120))
	label(gui(od, Enum.NormalId.Left, 60), "OFFICE", UDim2.fromScale(0.05, 0.08), UDim2.fromScale(0.9, 0.12), C3(40, 40, 60))
	-- classroom doors on the +z wall
	for k, d in ipairs({{-18, "ROOM 7"}, {-2, "ROOM 9"}, {14, "ROOM 11"}}) do
		part(m, "ClassFrame" .. k, V3(4.4, 7.6, 0.3), CFrame.new(at(d[1], FLOOR - o.Y + 3.8, 8.7)), C3(120, 80, 50))
		local cd = part(m, "ClassDoor" .. k, V3(3.8, 7.0, 0.2), CFrame.new(at(d[1], FLOOR - o.Y + 3.5, 8.55)), C3(205, 168, 120))
		label(gui(cd, Enum.NormalId.Front, 60), d[2], UDim2.fromScale(0.05, 0.08), UDim2.fromScale(0.9, 0.1), C3(40, 40, 60))
	end
	return m
end

local function stairs(set)
	local o = LK.SO
	local m = room(set, "StairsLK", o, 40, 20, C3(236, 222, 196), C3(160, 130, 100))
	local function at(x, y, z) return o + V3(x, y, z) end
	part(m, "Landing", V3(4.0, 7.2, 7.0), CFrame.new(at(10, FLOOR - o.Y + 3.6, 0)), C3(190, 150, 105)).CanCollide = true
	for n = 1, 12 do
		local top = 7.2 - (n - 1) * 0.6   -- height above the floor
		part(m, "Step" .. n, V3(1.4, top, 6.0), CFrame.new(at(8 - (n - 1) * 1.4, FLOOR - o.Y + top / 2, 0)), C3(190, 150, 105)).CanCollide = true
	end
	part(m, "Step13", V3(1.6, 0.35, 6.0), CFrame.new(at(8 - 12 * 1.4 - 0.2, FLOOR - o.Y + 0.175, 0)), C3(222, 190, 140)).CanCollide = true
	part(m, "WallPanel", V3(0.15, 4.0, 3.0), CFrame.new(at(-19.6, FLOOR - o.Y + 3.2, 0)), C3(214, 198, 172))
	return m
end

function LK.build()
	local set = workspace:FindFirstChild("Set") or Instance.new("Folder", workspace)
	set.Name = "Set"
	for _, n in ipairs({"Hall", "StairsLK"}) do local old = set:FindFirstChild(n); if old then old:Destroy() end end
	hall(set); stairs(set)
	-- the hall pass prop (K.hold / K.prop)
	local SS = game:GetService("ServerStorage"); local props = SS:FindFirstChild("Props") or Instance.new("Folder", SS); props.Name = "Props"
	local old = props:FindFirstChild("HallPass"); if old then old:Destroy() end
	local hp = Instance.new("Model"); hp.Name = "HallPass"
	local b = part(hp, "Block", V3(0.35, 1.3, 0.9), CFrame.new(), C3(190, 140, 80), Enum.Material.Wood)
	for _, f in ipairs({Enum.NormalId.Right, Enum.NormalId.Left}) do label(gui(b, f, 120), "12", UDim2.fromScale(0, 0.1), UDim2.fromScale(1, 0.8), C3(60, 30, 10)) end
	hp.PrimaryPart = b; hp.Parent = props
end

-- ---------------------------------------------------------------------------------------------------------------- runtime helpers (server)
local function H() return workspace.Set.Hall end
function LK.R(x, z) return LK.O + V3(x, 0, z) end        -- hall local -> world (K.place finds the floor)
function LK.S(x, z) return LK.SO + V3(x, 0, z) end       -- stairs room local -> world

-- open (deg > 0) or close (deg = 0) locker i's door over dur seconds (hinge on its -x edge, swings toward +z)
local function closedCF(lm) return lm.Body.CFrame * CFrame.new(0, 0, 0.76) end   -- the door shut, relative to its (possibly sliding) body
function LK.door(i, deg, dur)
	local lm = H()["L" .. i]; local d = lm.Door
	local base = closedCF(lm)
	local hinge = base * CFrame.new(-d.Size.X / 2, 0, 0)
	task.spawn(function()
		local t0 = os.clock()
		while true do
			local u = math.clamp((os.clock() - t0) / math.max(dur or 0.3, 0.05), 0, 1); u = u * u * (3 - 2 * u)
			d.CFrame = hinge * CFrame.Angles(0, -math.rad(deg * u), 0) * hinge:Inverse() * base
			if u >= 1 then break end
			RunService.Heartbeat:Wait()
		end
	end)
end
function LK.reset()   -- all doors shut, locker 13 back in the wall, sleeve hidden
	local l13 = H().L13
	if not l13:GetAttribute("InZ") then l13:SetAttribute("InZ", l13:GetPivot().Position.Z) end
	local p = l13:GetPivot().Position
	l13:PivotTo(CFrame.new(p.X, p.Y, l13:GetAttribute("InZ")))
	for i = 1, 13 do local lm = H()["L" .. i]; lm.Door.CFrame = closedCF(lm) end
	for _, d in ipairs(H().Sleeve:GetChildren()) do d.Transparency = 1 end
end

-- locker 13 slides out of the wall (out = true) or back in
function LK.slide13(out, dur)
	local lm = H().L13
	if not lm:GetAttribute("InZ") then lm:SetAttribute("InZ", lm:GetPivot().Position.Z) end
	local z0 = lm:GetAttribute("InZ"); local z1 = out and z0 + 1.6 or z0
	local p0 = lm:GetPivot().Position; local zs = p0.Z
	task.spawn(function()
		local t0 = os.clock()
		while true do
			local u = math.clamp((os.clock() - t0) / (dur or 0.9), 0, 1); u = u * u * (3 - 2 * u)
			lm:PivotTo(CFrame.new(p0.X, p0.Y, zs + (z1 - zs) * u))
			if u >= 1 then break end
			RunService.Heartbeat:Wait()
		end
	end)
end
function LK.label13(text) H().L13.Label.SurfaceGui.T.Text = text end
function LK.sleeve(on) for _, d in ipairs(H().Sleeve:GetChildren()) do d.Transparency = on and 0 or 1 end end
-- locker 13 shakes from inside (n knocks)
function LK.rattle(n)
	local lm = H().L13; local p0 = lm:GetPivot()
	task.spawn(function() for _ = 1, n or 4 do lm:PivotTo(p0 * CFrame.new(0, 0, 0.14)); task.wait(0.07); lm:PivotTo(p0); task.wait(0.2) end end)
end
-- the wall behind the stairs knocks: three short hops
function LK.knock()
	local p = workspace.Set.StairsLK.WallPanel; local base = p.CFrame
	task.spawn(function() for _ = 1, 3 do p.CFrame = base * CFrame.new(0.2, 0, 0); task.wait(0.06); p.CFrame = base; task.wait(0.22) end end)
end

return LK
