-- "The Calendar" set (ReplicatedStorage.CAL): a town square on Birch Street. Build once in Edit AFTER MN.build() and LM.build(),
-- and AFTER cast_calendar.lua (the crowd is cloned from the Cast, the chocolate mom wears a copy of Mom's hair):
--   require(CAL).build()  -> workspace.Set.CAL (Square, Calendar, Doors, Cards, Figures, Stand, Clock, Crowd, Cell, Crack)
-- CAL.W(x, y, z): y = studs ABOVE the square. CAL.R(x, z) = a standing spot. CAL.cw / CAL.cell = the room behind door nine.
-- The camera side is -z (screen-right = -x). Part.lua calls CAL.reset(o) at every line, then the state functions.
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local V3, C3 = Vector3.new, Color3.fromRGB
local CAL = {}
CAL.O = V3(0, 0.5, -250)      -- the Birch Street origin (MN.O)
local GY = 1.3                -- the square's surface (just over the street curbs, top 1.2)
local ZC, D = 14, 4.6         -- calendar front plane and compartment depth
CAL.ZC = ZC
local CX, CY, CZ = 0, 60, 70  -- the room behind door nine, high above the back gardens (never in a street shot)

local function W(x, y, z) return V3(CAL.O.X + x, GY + y, CAL.O.Z + z) end
CAL.W = W
function CAL.R(x, z) return W(x, 0.4, z) end
function CAL.cw(x, y, z) return W(CX + x, CY + y, CZ + z) end
function CAL.cell(x, z) return CAL.cw(x, 0.4, z) end

local CHOC, CHOCD = C3(104, 62, 38), C3(66, 38, 24)
local GOLD, CREAM, WHITE = C3(255, 204, 66), C3(250, 240, 214), C3(246, 246, 250)
local RED, GREEN, WOOD, IRON = C3(168, 30, 42), C3(30, 104, 62), C3(120, 82, 54), C3(42, 42, 52)
local WARM = C3(255, 188, 110)

---------------------------------------------------------------------------------------------------------- helpers
local function part(parent, name, size, cf, color, mat, shape)
	local p = Instance.new("Part")
	p.Name = name; p.Anchored = true; p.CanCollide = false; p.Size = size; p.CFrame = cf; p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic; p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = parent
	return p
end
local function box(parent, name, w, h, d, x, y, z, color, mat) return part(parent, name, V3(w, h, d), CFrame.new(W(x, y, z)), color, mat) end
local function ball(parent, name, s, pos, color, mat) return part(parent, name, V3(s, s, s), CFrame.new(pos), color, mat, Enum.PartType.Ball) end
-- an upright cylinder: diameter d, height h
local function can(parent, name, d, h, cf, color, mat) return part(parent, name, V3(h, d, d), cf * CFrame.Angles(0, 0, math.pi / 2), color, mat, Enum.PartType.Cylinder) end
local function ghost(p) p.CanQuery = false; p.CastShadow = false; return p end
local function model(parent, name) local m = Instance.new("Model"); m.Name = name; m.Parent = parent; return m end
local function sphere(p) local s = Instance.new("SpecialMesh"); s.MeshType = Enum.MeshType.Sphere; s.Parent = p; return p end
local function gui(p, ppu, glow)
	local sg = Instance.new("SurfaceGui"); sg.Name = "Gui"; sg.Face = Enum.NormalId.Front; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = ppu or 40; sg.LightInfluence = glow or 0.35; sg.ClipsDescendants = true; sg.Parent = p
	return sg
end
local function text(sg, str, x, y, w, h, color, font)
	local t = Instance.new("TextLabel"); t.Name = "T"; t.Position = UDim2.fromScale(x, y); t.Size = UDim2.fromScale(w, h); t.BackgroundTransparency = 1
	t.TextScaled = true; t.Font = font or Enum.Font.GothamBlack; t.TextColor3 = color; t.Text = str; t.Parent = sg
	return t
end
local function frame(sg, x, y, w, h, color, rot, round)
	local f = Instance.new("Frame"); f.BorderSizePixel = 0; f.AnchorPoint = Vector2.new(0.5, 0.5); f.Position = UDim2.fromScale(x, y); f.Size = UDim2.fromScale(w, h)
	f.BackgroundColor3 = color; f.Rotation = rot or 0; f.Parent = sg
	if round then local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(round, 0); c.Parent = f end
	return f
end
local function light(p, color, bright, range)
	local l = Instance.new("PointLight"); l.Color = color; l.Brightness = bright; l.Range = range; l.Shadows = false; l.Parent = p
	return l
end
local function glow(parent, name, pos, color, bright, range)   -- an invisible light holder; always put it next to a visible bulb or flame
	local p = ghost(part(parent, name, V3(0.2, 0.2, 0.2), CFrame.new(pos), color)); p.Transparency = 1
	light(p, color, bright, range)
	return p
end
-- hidden focus mark for insert shots, sized like the frame wanted (names are unique across workspace.Set: FM_CAL_*)
local function mark(parent, name, pos, w, h, d)
	local m = model(parent, name)
	local p = ghost(part(m, "P", V3(w, h, d), CFrame.new(pos), WHITE)); p.Transparency = 1
	m.PrimaryPart = p
end
local function emitter(p, rate, life, speed, size, color, tex, spread)
	local e = Instance.new("ParticleEmitter"); e.Name = "E"; e.Rate = rate; e.Lifetime = NumberRange.new(life, life * 1.2); e.Speed = NumberRange.new(speed, speed * 1.3)
	e.Size = NumberSequence.new(size); e.Color = ColorSequence.new(color); e.Texture = tex or "rbxasset://textures/particles/sparkles_main.dds"
	e.SpreadAngle = Vector2.new(spread or 12, spread or 12); e.LightInfluence = 0.7; e.Parent = p
	return e
end

---------------------------------------------------------------------------------------------------------- doors: 24, shuffled
local DOORS = {}   -- n -> {x, y (bottom), w, h}
do
	for _, b in ipairs({{21, 12, 5.2}, {1, 6, 5.2}, {9, 0, 5.4}, {2, -6, 5.2}, {5, -12, 5.2}}) do DOORS[b[1]] = {x = b[2], y = 0.2, w = b[3], h = 7.2} end
	local six, seven = {12.5, 7.5, 2.5, -2.5, -7.5, -12.5}, {15, 10, 5, 0, -5, -10, -15}
	for _, r in ipairs({{8.3, six, {14, 3, 22, 11, 18, 7}}, {12.9, seven, {12, 20, 4, 24, 16, 6, 19}}, {17.5, six, {8, 15, 23, 10, 17, 13}}}) do
		for i, n in ipairs(r[3]) do DOORS[n] = {x = r[2][i], y = r[1], w = 4.4, h = 4.0} end
	end
	local count = 0
	for n = 1, 24 do if DOORS[n] then count += 1 end end
	assert(count == 24, "the calendar needs doors 1..24, got " .. count)
end
local FEATURED = {9, 1, 2, 5}   -- these hold a chocolate and a card

local function buildDoor(parent, n)
	local d = DOORS[n]
	local m = model(parent, "D" .. n)
	local side = d.x >= 0 and 1 or -1      -- hinge on the outer edge (door nine: screen-left)
	local cy = d.y + d.h / 2
	local col = (n == 9 and RED) or ((n % 2 == 0) and GREEN or RED)
	local p = box(m, "Panel", d.w, d.h, 0.4, d.x, cy, ZC - 0.2, col, Enum.Material.Wood)
	local sg = gui(p, 40, 0.5)
	local t = text(sg, tostring(n), 0.08, n == 9 and 0.2 or 0.12, 0.84, n == 9 and 0.55 or 0.76, GOLD, Enum.Font.FredokaOne)
	local st = Instance.new("UIStroke"); st.Thickness = 3; st.Color = C3(60, 24, 10); st.Parent = t
	for _, s in ipairs({-1, 1}) do
		box(m, "Trim", d.w, 0.16, 0.14, d.x, cy + s * (d.h / 2 - 0.08), ZC - 0.46, GOLD, Enum.Material.Metal).CanQuery = false
		box(m, "Trim", 0.16, d.h, 0.14, d.x + s * (d.w / 2 - 0.08), cy, ZC - 0.46, GOLD, Enum.Material.Metal).CanQuery = false
	end
	ghost(ball(m, "Knob", 0.45, W(d.x - side * (d.w / 2 - 0.55), cy - d.h * 0.12, ZC - 0.55), GOLD, Enum.Material.Metal))
	for _, q in ipairs(m:GetChildren()) do q:SetAttribute("C0", q.CFrame) end
	m:SetAttribute("Hinge", W(d.x + side * d.w / 2, cy, ZC - 0.35)); m:SetAttribute("Side", side); m:SetAttribute("Deg", 0)
end

---------------------------------------------------------------------------------------------------------- chocolate figures
local ICING_PURPLE = C3(136, 74, 172)
local MOM_LILAC = C3(222, 170, 220)
local function mini(parent, name, x, kind)
	local m = model(parent, name)
	local base = CFrame.new(W(x, 0.2, ZC + 1.4))
	local function P(n, size, off, color, mat, shape) local p = part(m, n, size, base * off, color, mat, shape); p.Reflectance = 0.04; p.CanQuery = false; return p end
	local function C(n, dia, h, off, color, mat) return P(n, V3(h, dia, dia), off * CFrame.Angles(0, 0, math.pi / 2), color, mat, Enum.PartType.Cylinder) end
	local root = P("Base", V3(0.2, 0.05, 0.2), CFrame.new(0, 0.02, 0), GOLD); root.Transparency = 1; m.PrimaryPart = root
	C("Plinth", 2.0, 0.3, CFrame.new(0, 0.15, 0), GOLD, Enum.Material.Metal)
	for _, s in ipairs({-1, 1}) do P("Leg", V3(0.46, 0.9, 0.5), CFrame.new(s * 0.3, 0.75, 0), CHOC) end
	local coat = ({mom = MOM_LILAC, baker = WHITE, sam = C3(255, 208, 36), mail = C3(52, 92, 176), teacher = C3(58, 146, 96)})[kind]
	P("Body", V3(1.25, 1.2, 0.7), CFrame.new(0, 1.8, 0), coat)
	for i = -2, 2 do P("Drip", V3(0.27, 0.27, 0.27), CFrame.new(i * 0.27, 1.22 - (i % 2) * 0.08, -0.3), coat, nil, Enum.PartType.Ball) end
	for _, s in ipairs({-1, 1}) do
		P("Sleeve", V3(0.36, 0.85, 0.42), CFrame.new(s * 0.82, 1.9, 0) * CFrame.Angles(0, 0, s * 0.14), coat)
		P("Hand", V3(0.36, 0.36, 0.36), CFrame.new(s * 0.9, 1.34, 0), CHOC, nil, Enum.PartType.Ball)
	end
	local head = P("MiniHead", V3(1.7, 0.85, 0.85), CFrame.new(0, 2.92, 0), CHOC)
	local sm = Instance.new("SpecialMesh"); sm.MeshType = Enum.MeshType.Head; sm.Scale = V3(1.25, 1.25, 1.25); sm.Parent = head
	local face = Instance.new("Decal"); face.Face = Enum.NormalId.Front; face.Texture = "rbxassetid://7074780"; face.Parent = head
	if kind == "mom" then
		P("Blouse", V3(0.34, 1.16, 0.04), CFrame.new(0, 1.82, -0.37), CREAM)
		for i = 0, 2 do P("Button", V3(0.13, 0.13, 0.13), CFrame.new(0.27, 2.15 - i * 0.34, -0.37), GOLD, nil, Enum.PartType.Ball) end
		-- her real hair, shrunk onto the chocolate head
		local mom = workspace.Cast:FindFirstChild("Mom")
		local mh = mom and (mom:FindFirstChild("ClassicHead") or mom:FindFirstChild("Head"))
		local got = false
		if mh then
			local k = head.Size.Y / mh.Size.Y
			for _, a in ipairs(mom:GetChildren()) do
				local h = a:IsA("Accessory") and a:FindFirstChild("Handle")
				if h and h.Position.Y > mh.Position.Y - 1.5 and not a:FindFirstChildWhichIsA("WrapLayer", true) then
					local c = h:Clone()
					for _, q in ipairs(c:GetChildren()) do if not (q:IsA("SpecialMesh") or q:IsA("SurfaceAppearance")) then q:Destroy() end end
					local cm = c:FindFirstChildOfClass("SpecialMesh"); if cm then cm.Scale *= k; cm.Offset *= k end
					local rel = mh.CFrame:ToObjectSpace(h.CFrame)
					c.Size = h.Size * k; c.Anchored = true; c.CanCollide = false; c.CanQuery = false; c.Massless = true
					c.CFrame = head.CFrame * (CFrame.new(rel.Position * k) * rel.Rotation); c.Name = "Hair"; c.Parent = m
					got = true
				end
			end
		end
		if not got then   -- fallback: shoulder-length hair from parts
			sphere(P("Hair", V3(1.35, 0.7, 1.3), CFrame.new(0, 3.3, 0.05), C3(40, 26, 20)))
			P("Hair", V3(1.25, 0.95, 0.3), CFrame.new(0, 2.8, 0.5), C3(40, 26, 20))
			for _, s in ipairs({-1, 1}) do P("Hair", V3(0.24, 0.95, 0.6), CFrame.new(s * 0.62, 2.8, 0.15), C3(40, 26, 20)) end
		end
	elseif kind == "baker" then
		P("Apron", V3(0.9, 1.3, 0.05), CFrame.new(0, 1.55, -0.39), C3(232, 232, 240))
		C("ChefBand", 0.86, 0.42, CFrame.new(0, 3.55, 0), WHITE)
		for _, o in ipairs({{-0.3, 3.92}, {0.3, 3.92}, {0, 4.08}}) do P("ChefPuff", V3(0.7, 0.7, 0.7), CFrame.new(o[1], o[2], 0), WHITE, nil, Enum.PartType.Ball) end
	elseif kind == "sam" then
		sphere(P("Beanie", V3(1.22, 0.78, 1.22), CFrame.new(0, 3.38, 0.02), C3(244, 118, 24)))
		C("Band", 1.18, 0.14, CFrame.new(0, 3.3, 0.02), C3(206, 88, 14))
		for _, s in ipairs({-1, 1}) do P("Flap", V3(0.16, 0.55, 0.42), CFrame.new(s * 0.62, 2.98, 0.05), C3(244, 118, 24)) end
		local badge = P("Smiley", V3(0.66, 0.66, 0.04), CFrame.new(0, 1.85, -0.38), C3(255, 240, 120))
		badge.Transparency = 1
		local sg = gui(badge, 80, 0.5)
		frame(sg, 0.5, 0.5, 1, 1, C3(255, 244, 150), 0, 0.5)
		for _, s in ipairs({-1, 1}) do frame(sg, 0.5 + s * 0.17, 0.37, 0.12, 0.18, C3(40, 26, 10), 0, 0.5) end
		text(sg, ")", 0.2, 0.42, 0.6, 0.6, C3(40, 26, 10)).Rotation = 90
	elseif kind == "mail" then
		C("Cap", 1.05, 0.3, CFrame.new(0, 3.45, 0), C3(36, 62, 130))
		P("Brim", V3(0.8, 0.07, 0.4), CFrame.new(0, 3.33, -0.6), IRON)
		P("Satchel", V3(0.55, 0.6, 0.3), CFrame.new(0.6, 1.35, -0.45), C3(186, 128, 70))
		P("Strap", V3(0.12, 1.5, 0.05), CFrame.new(0.05, 1.85, -0.38) * CFrame.Angles(0, 0, math.rad(-38)), C3(186, 128, 70))
	elseif kind == "teacher" then
		sphere(P("Hair", V3(1.25, 0.6, 1.25), CFrame.new(0, 3.35, 0.05), C3(150, 140, 140)))
		P("Bun", V3(0.55, 0.55, 0.55), CFrame.new(0, 3.65, 0.35), C3(150, 140, 140), nil, Enum.PartType.Ball)
		for _, s in ipairs({-1, 1}) do
			for _, e in ipairs({{0, 0.14, 0.34, 0.05}, {0, -0.14, 0.34, 0.05}, {-0.17, 0, 0.05, 0.3}, {0.17, 0, 0.05, 0.3}}) do
				P("Glasses", V3(e[3], e[4], 0.04), CFrame.new(s * 0.23 + e[1], 3.0 + e[2], -0.6), IRON)
			end
		end
	end
	for _, q in ipairs(m:GetDescendants()) do if q:IsA("BasePart") then q:SetAttribute("C0", q.CFrame); q:SetAttribute("Z0", q.Size); q:SetAttribute("T", q.Transparency) end end
	m:SetAttribute("Home", base)
	return m
end

---------------------------------------------------------------------------------------------------------- cards
local function card(parent, name, cf, w, h)
	local p = part(parent, name, V3(w, h, 0.12), cf, C3(232, 222, 200))
	p.CanQuery = false
	local sg = gui(p, 40, 0.6)
	sg:SetAttribute("W", w * 40); sg:SetAttribute("H", h * 40)
	return p, sg
end

---------------------------------------------------------------------------------------------------------- crowd (cloned extras; the client sways them: K.clientCrowd)
local POOL = {"Kid1", "Kid2", "Kid3", "Kid4", "Kid5", "Kid6", "Kid7", "Kid8", "Kid9", "Kid10", "Kid11", "Kid12", "Kid13", "Kid14", "Zest", "Pell"}   -- no story actors
local OLD = {"Dad", "Hale", "Okafor", "Ava", "Extra", "Mia"}
local pool
local function extra(parent, i, x, z, lift, lookX, lookZ)
	if not pool then
		pool = {}
		for _, n in ipairs(POOL) do local m = workspace.Cast:FindFirstChild(n); if m then pool[#pool + 1] = m end end
		local oc = game:GetService("ServerStorage"):FindFirstChild("OldCast")
		for _, n in ipairs(OLD) do local m = oc and oc:FindFirstChild(n); if m then pool[#pool + 1] = m end end
		assert(#pool >= 6, "crowd pool: only " .. #pool .. " extras found in workspace.Cast / ServerStorage.OldCast")
	end
	local m = pool[(i * 7) % #pool + 1]:Clone(); m.Name = "P" .. i
	for _, d in ipairs(m:GetDescendants()) do if d:IsA("BaseScript") then d:Destroy() end end
	local hum = m:FindFirstChildOfClass("Humanoid"); hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	m.Parent = parent
	if i % 3 == 0 then m:ScaleTo(m:GetScale() * 1.16) end
	local root = m.HumanoidRootPart
	local feet = W(x, lift or 0, z)
	local at = feet + V3(0, hum.HipHeight + root.Size.Y / 2, 0)
	local look = W(lookX or 0, 0, lookZ or ZC)
	m:PivotTo(CFrame.lookAt(at, V3(look.X, at.Y, look.Z)) * root.CFrame:ToObjectSpace(m:GetPivot()))
	-- the Humanoid turns collision back on in play (hidden extras lifted walking actors), so a collision group keeps them out of physics and rays
	local ps = game:GetService("PhysicsService"); ps:RegisterCollisionGroup("CALCrowd"); ps:CollisionGroupSetCollidable("CALCrowd", "Default", false)
	for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true; d.CanCollide = false; d.CanQuery = false; d.CollisionGroup = "CALCrowd" end end
	local ch = m:FindFirstChild("ClassicHead")
	if ch and ch:FindFirstChild("face") then ch:SetAttribute("F0", ch.face.Texture) end
	m:SetAttribute("Feet", feet)
	return m
end

---------------------------------------------------------------------------------------------------------- build
local function lamp(parent, x, z)
	can(parent, "Post", 0.45, 10, CFrame.new(W(x, 5, z)), IRON, Enum.Material.Metal)
	box(parent, "Cap", 1.7, 0.3, 1.7, x, 11.35, z, IRON, Enum.Material.Metal)
	ghost(box(parent, "Lantern", 1.1, 1.2, 1.1, x, 10.6, z, C3(255, 214, 140), Enum.Material.Neon))
	ghost(box(parent, "SnowCap", 1.75, 0.18, 1.75, x, 11.6, z, WHITE, Enum.Material.Snow))
	glow(parent, "Light", W(x, 10.0, z), WARM, 1.1, 26)
end

local function buildCalendar(m)
	local c = model(m, "Calendar")
	local deep = C3(120, 24, 34)
	box(c, "Back", 34, 22.4, 0.5, 0, 11.2, ZC + D + 0.25, deep, Enum.Material.Wood)
	for _, s in ipairs({-1, 1}) do box(c, "Side", 0.6, 22.4, D, s * 17.3, 11.2, ZC + D / 2, deep, Enum.Material.Wood) end
	-- CanQuery off on everything above a compartment: K.place and the camera's ground ray must never land on an overhang
	ghost(box(c, "Upper", 34, 14.6, D, 0, 15.1, ZC + D / 2, deep, Enum.Material.Wood)).CastShadow = true
	ghost(box(c, "Header", 34, 0.4, D, 0, 7.6, ZC + D / 2, GOLD, Enum.Material.Metal))
	for _, r in ipairs({{-17, -14.6}, {-9.4, -8.6}, {-3.4, -2.7}, {2.7, 3.4}, {8.6, 9.4}, {14.6, 17}}) do
		box(c, "Divider", r[2] - r[1], 7.4, D, (r[1] + r[2]) / 2, 3.7, ZC + D / 2, deep, Enum.Material.Wood)
	end
	for _, n in ipairs({21, 1, 9, 2, 5}) do
		local d = DOORS[n]
		local floor = box(c, "Floor" .. n, d.w, 0.2, D, d.x, 0.1, ZC + D / 2, CHOCD); floor.CanCollide = true
		box(c, "Paper" .. n, d.w, 7.2, 0.1, d.x, 3.8, ZC + D - 0.05, C3(128, 100, 104))
		local comp = model(c, "Comp" .. n)
		ghost(box(comp, "Strip", d.w - 1.2, 0.18, 0.3, d.x, 7.28, ZC + 0.6, C3(214, 186, 140), Enum.Material.Neon))
		glow(comp, "Light", W(d.x, 6.2, ZC + 0.9), C3(255, 214, 170), 0.45, 9)
	end
	-- gold frame, gable roof with snow, a star, the string of bulbs
	for _, y in ipairs({8.05, 12.65, 17.25, 21.9}) do ghost(box(c, "Rail", 34, 0.14, 0.1, 0, y, ZC - 0.08, GOLD, Enum.Material.Metal)) end
	for _, s in ipairs({-1, 1}) do
		local a = math.rad(14)
		local cf = CFrame.new(W(s * 8.8, 24.7, ZC + 1.8)) * CFrame.Angles(0, 0, -s * a)
		ghost(part(c, "Roof", V3(18.6, 0.6, 7.4), cf, C3(60, 40, 34), Enum.Material.Wood))
		ghost(part(c, "RoofSnow", V3(18.6, 0.4, 7.6), cf * CFrame.new(0, 0.45, 0), WHITE, Enum.Material.Snow))
	end
	for i = 0, 5 do ghost(box(c, "Gable", 32 - i * 5.6, 0.62, 0.4, 0, 22.7 + i * 0.55, ZC + 0.2 + i * 0.01, deep, Enum.Material.Wood)) end
	local star = ghost(part(c, "Star", V3(2.2, 2.2, 0.4), CFrame.new(W(0, 28, ZC)) * CFrame.Angles(0, 0, math.pi / 4), C3(255, 224, 90), Enum.Material.Neon))
	ghost(part(c, "Star", V3(2.2, 2.2, 0.4), star.CFrame * CFrame.Angles(0, 0, math.pi / 4), C3(255, 224, 90), Enum.Material.Neon))
	local banner = ghost(box(c, "Banner", 14, 1.6, 0.2, 0, 23.1, ZC - 0.25, CREAM))
	text(gui(banner, 30, 0.2), "ADVENT  CALENDAR", 0.03, 0.06, 0.94, 0.88, RED, Enum.Font.FredokaOne)
	local cols = {C3(255, 210, 90), C3(255, 80, 70), C3(90, 220, 110), C3(100, 170, 255)}
	local k = 0
	local function bulb(x, y) k += 1; ghost(ball(c, "Bulb", 0.45, W(x, y, ZC - 0.5), cols[k % 4 + 1], Enum.Material.Neon)) end
	for i = 0, 14 do bulb(-16.8 + i * 2.4, 22.35) end
	for i = 0, 8 do bulb(-17.35, 1.2 + i * 2.4); bulb(17.35, 1.2 + i * 2.4) end
	for i = 0, 11 do bulb(-15.4 + i * 2.8, 7.85) end
	for _, q in ipairs({{-14, 22}, {0, 22.4}, {14, 22}, {-17.4, 10}, {17.4, 10}, {-9, 8}, {9, 8}}) do glow(c, "StringLight", W(q[1], q[2], ZC - 1.4), C3(255, 196, 120), 0.45, 15) end
	local doors = model(m, "Doors")
	for n = 1, 24 do buildDoor(doors, n) end
	-- focus marks (inserts look from the front: from = (0, 0.1, -1))
	for _, n in ipairs(FEATURED) do
		local x = DOORS[n].x
		mark(m, "FM_CAL_Door" .. n, W(x, 3.8, ZC - 0.7), 5.4, 7.4, 0.2)
		mark(m, "FM_CAL_Choc" .. n, W(x, 2.4, ZC + 1.2), 2.8, 4.4, 0.2)
		mark(m, "FM_CAL_Card" .. n, W(x, 5.9, ZC + D - 0.4), 4.6, 2.8, 0.1)
		mark(m, "FM_CAL_Both" .. n, W(x, 3.8, ZC + 1.4), 4.8, 6.8, 0.2)
	end
end

local function buildStand(m)
	local s = model(m, "Stand")
	box(s, "Top", 7.8, 0.4, 2.6, 12, 2.4, 6.5, WOOD, Enum.Material.WoodPlanks)
	for _, x in ipairs({8.5, 15.5}) do box(s, "Leg", 0.4, 2.2, 2.2, x, 1.1, 6.5, WOOD, Enum.Material.Wood) end
	box(s, "Cloth", 7.8, 1.9, 0.12, 12, 1.4, 5.2, GREEN, Enum.Material.Fabric)
	box(s, "Hem", 7.9, 0.18, 0.16, 12, 0.55, 5.18, GOLD, Enum.Material.Metal)
	-- the red box with the gold letters
	box(s, "Box", 3.6, 2.2, 2.0, 13.9, 3.7, 6.6, C3(186, 20, 32))
	box(s, "Lid", 3.75, 0.24, 2.15, 13.9, 4.9, 6.6, C3(140, 12, 24))
	ghost(box(s, "Slot", 1.6, 0.06, 0.28, 13.9, 5.04, 6.4, C3(20, 8, 8)))
	local plate = ghost(box(s, "Plate", 3.46, 1.96, 0.06, 13.9, 3.7, 5.57, C3(170, 16, 28)))
	local sg = gui(plate, 60, 0.4)
	text(sg, "NO TAKE-BACKS", 0.03, 0.08, 0.94, 0.4, GOLD, Enum.Font.GothamBlack)
	text(sg, "SWAPS ALLOWED", 0.03, 0.54, 0.94, 0.4, GOLD, Enum.Font.GothamBlack)
	local frost = model(s, "Frost")   -- the letters hide under frost until Juno wipes it off
	ghost(box(frost, "F1", 3.5, 0.98, 0.1, 13.9, 4.19, 5.48, C3(226, 236, 248), Enum.Material.Snow))
	ghost(box(frost, "F2", 3.5, 0.98, 0.1, 13.9, 3.21, 5.48, C3(226, 236, 248), Enum.Material.Snow))
	for _, q in ipairs(frost:GetChildren()) do q:SetAttribute("C0", q.CFrame) end
	-- the card the names are written on, on a little easel
	local cf = CFrame.new(W(9.9, 4.35, 6.2)) * CFrame.Angles(math.rad(12), 0, 0)
	card(s, "Easel", cf, 3.8, 2.6)
	ghost(part(s, "EaselBack", V3(4.1, 2.9, 0.12), cf * CFrame.new(0, 0, 0.14), WOOD, Enum.Material.Wood))
	box(s, "EaselFoot", 3.0, 0.3, 0.9, 9.9, 2.75, 6.5, WOOD, Enum.Material.Wood)
	local cols = {C3(230, 30, 40), C3(40, 110, 230), C3(40, 170, 70), C3(255, 110, 180), C3(255, 190, 30)}
	for i, col in ipairs(cols) do
		ghost(part(s, "Crayon", V3(1.0, 0.2, 0.2), CFrame.new(W(8.8 + i * 0.36, 2.72, 5.55)) * CFrame.Angles(0, math.rad(70 + i * 9), 0), col, nil, Enum.PartType.Cylinder))
	end
	-- a lantern on a post behind the stand lights the box and the card
	ghost(box(s, "LanternPost", 0.3, 8.2, 0.3, 17, 4.1, 8.9, IRON, Enum.Material.Metal))
	ghost(box(s, "LanternArm", 0.2, 0.2, 2.2, 17, 8.2, 7.9, IRON, Enum.Material.Metal))
	ghost(ball(s, "Lantern", 0.7, W(17, 7.8, 6.9), C3(255, 214, 140), Enum.Material.Neon))
	glow(s, "Light", W(14, 7.0, 4.6), WARM, 0.65, 12)
	local pad = ghost(box(s, "Pad", 1.9, 0.06, 1.4, 11.4, 2.66, 7.2, C3(232, 222, 200)))
	local pg = gui(pad, 60, 0.6); pg.Face = Enum.NormalId.Top
	for i = 0, 2 do frame(pg, 0.5, 0.25 + i * 0.25, 0.7 - i * 0.12, 0.07, C3(214, 22, 34), i * 7 - 6, 0.5) end
	mark(m, "FM_CAL_Box", W(13.9, 3.7, 5.4), 3.8, 2.4, 0.1)
	mark(m, "FM_CAL_Easel", W(9.9, 4.35, 5.9), 4.0, 2.8, 0.2)
	mark(m, "FM_CAL_Crayons", W(9.9, 2.9, 5.4), 2.8, 1.6, 0.3)
end

local function buildClock(m)
	local t = model(m, "Clock")
	local x, z, y = -23, 12, 20.5
	box(t, "Tower", 6, 25, 6, x, 12.5, z, C3(150, 92, 76), Enum.Material.Brick)
	box(t, "Ledge", 7, 0.6, 7, x, 16.4, z, CREAM, Enum.Material.Concrete); box(t, "Ledge", 7, 0.6, 7, x, 24.8, z, CREAM, Enum.Material.Concrete)
	for i = 0, 5 do ghost(box(t, "Spire", 6.8 - i * 1.15, 0.8, 6.8 - i * 1.15, x, 25.5 + i * 0.8, z, i % 2 == 0 and C3(52, 60, 92) or WHITE, Enum.Material.Slate)) end
	ghost(ball(t, "Tip", 0.9, W(x, 30.7, z), GOLD, Enum.Material.Metal))
	local face = box(t, "Face", 6.2, 6.2, 0.3, x, y, z - 3.15, C3(150, 92, 76))
	local sg = gui(face, 50, 0.45)
	frame(sg, 0.5, 0.5, 1, 1, GOLD, 0, 0.5); frame(sg, 0.5, 0.5, 0.91, 0.91, C3(250, 244, 224), 0, 0.5)
	for i = 1, 12 do
		local a = math.rad(i * 30)
		local px, py = 0.5 + math.sin(a) * 0.35, 0.5 - math.cos(a) * 0.35
		if i % 3 == 0 then text(sg, tostring(i), px - 0.09, py - 0.08, 0.18, 0.16, C3(20, 18, 24), Enum.Font.GothamBlack)
		else frame(sg, px, py, 0.018, 0.06, C3(20, 18, 24), i * 30) end
	end
	ghost(part(t, "Hour", V3(0.42, 1.8, 0.1), face.CFrame, C3(18, 16, 20)))
	ghost(part(t, "Minute", V3(0.24, 2.7, 0.1), face.CFrame, C3(150, 20, 26)))
	ghost(ball(t, "Pin", 0.45, W(x, y, z - 3.55), GOLD, Enum.Material.Metal))
	t:SetAttribute("Center", W(x, y, z - 3.38))
	for _, s in ipairs({-1, 1}) do ghost(ball(t, "FaceBulb", 0.5, W(x + s * 3.2, y - 3.4, z - 3.4), C3(255, 214, 140), Enum.Material.Neon)) end
	glow(t, "Light", W(x, y - 2.5, z - 6), C3(255, 214, 160), 0.8, 10)
	mark(m, "FM_CAL_Clock", W(x, y, z - 3.7), 6.8, 7.4, 0.1)
end

local function buildSquare(m)
	local s = model(m, "Square")
	local g = box(s, "Ground", 70, 0.4, 47, 0, -0.2, -2.5, C3(128, 118, 122), Enum.Material.Cobblestone); g.CanCollide = true
	for _, q in ipairs({{-15, -9}, {17.8, -9.5}, {-28, 3}, {27, 13}, {-10.5, -23.5}, {10.5, -23.5}}) do lamp(s, q[1], q[2]) end
	-- the cocoa stall (screen right): counter, posts, a striped awning, mugs and a lantern
	local x, z = -17.5, 0
	box(s, "Counter", 7, 2.6, 2, x, 1.3, z, WOOD, Enum.Material.WoodPlanks)
	for _, sx in ipairs({-3.4, 3.4}) do box(s, "Pole", 0.35, 8.4, 0.35, x + sx, 4.2, z + 1.0, WOOD, Enum.Material.Wood) end
	for i = 0, 6 do ghost(part(s, "Awn", V3(1.1, 0.3, 3.6), CFrame.new(W(x - 3.3 + i * 1.1, 8.5, z)) * CFrame.Angles(math.rad(-12), 0, 0), i % 2 == 0 and RED or WHITE, Enum.Material.Fabric)) end
	local sign = ghost(box(s, "StallSign", 5.4, 1.1, 0.15, x, 7.3, z - 1.1, CREAM))
	text(gui(sign, 40, 0.2), "COCOA & CRAYONS", 0.04, 0.1, 0.92, 0.8, RED, Enum.Font.FredokaOne)
	for i = 0, 3 do ghost(can(s, "Mug", 0.55, 0.65, CFrame.new(W(x - 2.4 + i * 1.5, 2.93, z - 0.3)), i % 2 == 0 and RED or GREEN)) end
	ghost(ball(s, "StallBulb", 0.6, W(x + 2.8, 6.6, z - 0.8), C3(255, 214, 140), Enum.Material.Neon)); glow(s, "Light", W(x + 1, 6.0, z - 2.4), WARM, 1.0, 16)
	-- two decorated pines at the back corners
	local sc = game:GetService("ServerStorage"):FindFirstChild("Scenery")
	local pine = sc and sc:FindFirstChild("Pine")
	if pine then
		for _, sx in ipairs({-30, 30}) do
			local p = pine:Clone(); p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.Size = pine.Size * 0.9
			p.CFrame = CFrame.new(W(sx, p.Size.Y / 2 - 0.2, 17)); p.Parent = s
			for i = 1, 14 do
				local a, h = i * 2.4, 1.5 + i * p.Size.Y * 0.05
				local r = p.Size.X * 0.42 * (1 - h / p.Size.Y)
				ghost(ball(s, "TreeBulb", 0.4, W(sx + math.cos(a) * r, h, 17 - math.abs(math.sin(a)) * r - 0.3), i % 2 == 0 and C3(255, 90, 80) or C3(255, 214, 90), Enum.Material.Neon))
			end
		end
	end
	local sky = ghost(box(s, "SnowSky", 66, 0.4, 44, 0, 32, -1, WHITE)); sky.Transparency = 1
	local e = emitter(sky, 90, 8, 3.8, 0.2, WHITE); e.Enabled = false; e.EmissionDirection = Enum.NormalId.Bottom; e.LightEmission = 0.25
	-- the baker's hat, left on the ground in front of door one
	local hat = model(s, "Hat")
	local hcf = CFrame.new(W(6.2, 0.5, 11.4)) * CFrame.Angles(0, math.rad(18), math.rad(16))
	can(hat, "Band", 1.3, 0.8, hcf, WHITE, Enum.Material.Fabric)
	for _, o in ipairs({{-0.45, 0.7, 0}, {0.45, 0.7, 0}, {0, 0.95, 0.1}, {0, 0.7, -0.35}}) do ball(hat, "Puff", 1.0, (hcf * CFrame.new(o[1], o[2], o[3])).Position, WHITE, Enum.Material.Fabric) end
	mark(m, "FM_CAL_Hat", W(6.2, 1.1, 11.0), 3.0, 2.4, 0.4)
	local st = model(s, "Stool")
	can(st, "Seat", 2.2, 0.3, CFrame.new(W(0.3, 1.55, 7.6)), RED, Enum.Material.Fabric)
	for _, q in ipairs({{-0.7, -0.7}, {0.7, -0.7}, {-0.7, 0.7}, {0.7, 0.7}}) do box(st, "Leg", 0.22, 1.4, 0.22, 0.3 + q[1] * 0.8, 0.7, 7.6 + q[2] * 0.8, WOOD, Enum.Material.Wood) end
	for _, q in ipairs(st:GetChildren()) do ghost(q) end
	-- the chocolate Leo stomps flat
	local pud = model(s, "Puddle")
	local base = can(pud, "Base", 1.0, 0.05, CFrame.new(W(0, -5, 0)), CHOC); pud.PrimaryPart = base
	for i = 1, 7 do
		local a = i * 0.9
		can(pud, "Splat", 0.35 + (i % 3) * 0.18, 0.06, CFrame.new(W(math.cos(a) * (0.5 + i % 2 * 0.35), -4.98, math.sin(a) * (0.5 + i % 3 * 0.2))), i % 3 == 0 and ICING_PURPLE or CHOCD)
	end
	for _, q in ipairs(pud:GetChildren()) do ghost(q); q:SetAttribute("Z0", q.Size) end
end

local function buildCrowd(m)
	local c = model(m, "Crowd")
	local i = 0
	local function add(group, x, z, lift, lx, lz) i += 1; return extra(c:FindFirstChild(group) or model(c, group), i, x, z, lift, lx, lz) end
	-- half the town behind the camera line (an aisle stays open in the middle)
	for r, z in ipairs({-12.5, -16, -19.8}) do
		for _, x in ipairs({4.6, 8.2, 11.8, 15.4}) do
			for _, s in ipairs({-1, 1}) do add("Back", s * x + (r % 2) * 0.7, z + ((i % 3) - 1) * 0.4, 0, s * 2, ZC) end
		end
	end
	-- both flanks
	for _, q in ipairs({{21, -5}, {24.5, -3}, {25.5, -1}, {24, 1.5}, {24.8, 3.6}, {25, 5.5}, {21.5, 10}, {24.5, 8}, {23, -13}, {27, -8}}) do add("Side", q[1], q[2], 0, 4, ZC) end
	for _, q in ipairs({{-22, -17}, {-26, -14}, {-22.5, -12}, {-25.5, -8}, {-23, -4.5}, {-27, 0}, {-23.5, 4.5}, {-18.5, 7.5}}) do add("Side", q[1], q[2], 0, -4, ZC) end
	-- the queue at the red box (December first), beyond Mrs. Frost so it never crosses the box shots; flank extras it overlaps hide while it shows
	for _, q in ipairs({{21.2, 2.2}, {22.0, -1.4}, {20.9, -5.0}, {21.8, -8.6}, {20.8, -12.0}}) do
		local e = add("Queue", q[1], q[2], 0, 18, 6.5)
		for _, g in ipairs({c.Back, c.Side}) do
			for _, d in ipairs(g:GetChildren()) do if (d:GetAttribute("Feet") - e:GetAttribute("Feet")).Magnitude < 3.6 then d:SetAttribute("InQueue", true) end end
		end
	end
	-- "half the town lined up": two files from the box toward the front (December first, line 4 only)
	for k = 0, 15 do
		local right = k % 2
		add("Line", 12.2 + right * 3.0 + ((k % 3) - 1) * 0.3, 2.4 - math.floor(k / 2) * 2.4 - right * 1.2, 0, 13.9, 12)
	end
	-- the cold open: shocked faces low in the frame in front of and beside Mom; the middle above them stays clear for door nine
	for _, q in ipairs({{-2.5, 7.2}, {-3.0, 10.2}, {2.9, 8.0}, {3.3, 5.2}, {-4.4, 8.4}, {4.6, 7.6}, {-3.9, 4.4}, {5.0, 3.0}}) do
		add("Hook", q[1], q[2], 0, q[1] * 0.3, -10)
	end
end

local function buildCell(m)
	local c = model(m, "Cell")
	local function P(n, w, h, d, x, y, z, col, mat) return part(c, n, V3(w, h, d), CFrame.new(CAL.cw(x, y, z)), col, mat) end
	local wall, groove = C3(124, 78, 48), C3(80, 48, 30)
	local floor = P("Floor", 15, 0.6, 21, 0, -0.3, -2, C3(96, 58, 36)); floor.CanCollide = true
	P("Back", 15, 12, 0.6, 0, 6, 8.6, wall); P("Front", 15, 12, 0.6, 0, 6, -12.6, wall)
	for _, s in ipairs({-1, 1}) do P("Side", 0.6, 12, 21, s * 7.6, 6, -2, wall) end
	ghost(P("Ceiling", 15, 0.6, 21, 0, 12.1, -2, groove))
	for x = -6, 6, 3 do ghost(P("Groove", 0.12, 12, 0.1, x, 6, 8.25, groove)) end
	for y = 2, 11, 3 do
		ghost(P("Groove", 15, 0.12, 0.1, 0, y, 8.25, groove))
		for _, s in ipairs({-1, 1}) do ghost(P("Groove", 0.1, 0.12, 21, s * 7.25, y, -2, groove)) end
	end
	local function candle(x, z, h)
		P("Crate", 2.2, h, 1.8, x, h / 2, z, WOOD, Enum.Material.WoodPlanks)
		ghost(can(c, "Wax", 0.55, 1.2, CFrame.new(CAL.cw(x, h + 0.6, z)), CREAM))
		local f = ghost(sphere(P("Flame", 0.34, 0.6, 0.34, x, h + 1.5, z, C3(255, 170, 50), Enum.Material.Neon)))
		light(f, C3(255, 172, 96), 1.5, 18)
	end
	candle(-5.4, 4.8, 1.8); candle(5.5, 2.6, 2.6)
	ghost(can(c, "Mug", 0.8, 0.9, CFrame.new(CAL.cw(-4.6, 2.25, 4.4)), RED))
	ghost(can(c, "Cocoa", 0.66, 0.05, CFrame.new(CAL.cw(-4.6, 2.72, 4.4)), CHOCD))
	local steam = ghost(P("Steam", 0.4, 0.1, 0.4, -4.6, 2.85, 4.4, WHITE)); steam.Transparency = 1
	emitter(steam, 7, 1.6, 0.9, 0.28, C3(255, 238, 220), "rbxasset://textures/particles/smoke_main.dds", 8)
	ghost(P("DoorCrack", 0.16, 7, 0.1, 0.4, 4, -12.2, C3(255, 214, 150), Enum.Material.Neon))
	mark(m, "FM_CAL_Cocoa", CAL.cw(-4.8, 2.9, 4.2), 2.8, 2.8, 0.4)
end

-- the view from inside: two dark door halves with a narrow gap, just inside door nine's compartment
local function buildCrack(m)
	local c = model(m, "Crack")
	for _, s in ipairs({-1, 1}) do
		ghost(box(c, "Half", 2.2, 7.4, 0.14, s * 1.55, 3.7, ZC + 0.2, C3(38, 20, 12), Enum.Material.Wood))
		for i = 0, 5 do ghost(box(c, "Splinter", 0.14, 0.5 + (i % 3) * 0.25, 0.1, s * (0.45 + (i % 2) * 0.04), 0.8 + i * 1.2, ZC + 0.22, C3(52, 28, 16), Enum.Material.Wood)) end
	end
end

function CAL.build()
	local set = workspace:FindFirstChild("Set") or Instance.new("Folder", workspace); set.Name = "Set"
	local old = set:FindFirstChild("CAL"); if old then old:Destroy() end
	local m = Instance.new("Model"); m.Name = "CAL"
	m.Parent = set
	buildSquare(m); buildCalendar(m); buildStand(m); buildClock(m); buildCrowd(m); buildCell(m); buildCrack(m)
	local cards = model(m, "Cards")
	for _, n in ipairs(FEATURED) do card(cards, "Card" .. n, CFrame.new(W(DOORS[n].x, 5.9, ZC + D - 0.22)), 4.4, 2.6) end
	local function fixed(n, lines, color)
		local sg = cards["Card" .. n].Gui
		for i, l in ipairs(lines) do
			local t = text(sg, l[1], 0.04, l[2], 0.92, l[3], color, Enum.Font.PermanentMarker); t.Rotation = (i % 2 == 0) and 3 or -4
		end
	end
	fixed(1, {{"DADDY", 0.06, 0.56}, {"\u{2665} \u{2665} \u{2665}", 0.64, 0.3}}, C3(255, 76, 164))   -- his little girl's pink crayon
	fixed(2, {{"MY PETE", 0.08, 0.52}, {"\u{2665}", 0.62, 0.32}}, C3(36, 74, 180))
	fixed(5, {{"MISS", 0.04, 0.46}, {"BELL", 0.5, 0.46}}, C3(30, 130, 70))
	local figs = model(m, "Figures")
	mini(figs, "ChocMom", 0, "mom"); mini(figs, "ChocFresh", 0, "mom"); mini(figs, "ChocSam", 0, "sam")
	mini(figs, "ChocBaker", DOORS[1].x, "baker"); mini(figs, "ChocMail", DOORS[2].x, "mail"); mini(figs, "ChocTeacher", DOORS[5].x, "teacher")
	box(figs, "Shelf", 2.4, 0.25, 1.8, -0.5, 2.68, ZC + 1.4, GOLD, Enum.Material.Metal).CanQuery = false
	CAL.reset({editing = true})
	return m
end

---------------------------------------------------------------------------------------------------------- state (server)
local function S() return workspace.Set.CAL end
local function vis(inst, on)
	local list = inst:GetDescendants(); list[#list + 1] = inst
	for _, d in ipairs(list) do
		if d:IsA("BasePart") then
			if d:GetAttribute("T") == nil then d:SetAttribute("T", d.Transparency) end
			d.Transparency = on and d:GetAttribute("T") or 1
		elseif d:IsA("SurfaceGui") or d:IsA("PointLight") or d:IsA("ParticleEmitter") then d.Enabled = on
		elseif d:IsA("Decal") then d.Transparency = on and 0 or 1 end
	end
end
CAL.vis = vis
-- one running animation per key; CAL.reset cancels them all. f(u, seconds) with u 0..1; dur = nil loops until cancelled
local epoch, toks = 0, {}
local function run(key, dur, f)
	toks[key] = (toks[key] or 0) + 1
	local my, ep = toks[key], epoch
	task.spawn(function()
		local t0 = os.clock()
		while epoch == ep and toks[key] == my do
			local t = os.clock() - t0
			local u = dur and (dur > 0 and math.min(t / dur, 1) or 1) or 0
			f(u, t)
			if dur and u >= 1 then break end
			task.wait()
		end
	end)
end
local function ease(u) return u * u * (3 - 2 * u) end

-- doors
local function doorAt(n, deg)
	local m = S().Doors["D" .. n]
	local h = CFrame.new(m:GetAttribute("Hinge"))
	local rot = h * CFrame.Angles(0, math.rad(-m:GetAttribute("Side") * deg), 0) * h:Inverse()
	for _, p in ipairs(m:GetChildren()) do p.CFrame = rot * p:GetAttribute("C0") end
	m:SetAttribute("Deg", deg)
	local comp = S().Calendar:FindFirstChild("Comp" .. n)
	if comp then comp.Light.PointLight.Enabled = deg > 5 end
end
-- swing door n to deg (0 shut, 96 open) over dur seconds
function CAL.door(n, deg, dur)
	local from = S().Doors["D" .. n]:GetAttribute("Deg") or 0
	run("door" .. n, dur or 0, function(u) doorAt(n, from + (deg - from) * ease(u)) end)
end
-- slam: accelerates shut, one small bounce, a puff of snow
function CAL.slam(n, dur)
	dur = dur or 0.35
	local from = S().Doors["D" .. n]:GetAttribute("Deg") or 96
	run("door" .. n, dur + 0.3, function(_, t)
		if t < dur then doorAt(n, from * (1 - (t / dur) ^ 2)) else doorAt(n, math.max(0, math.sin((t - dur) / 0.3 * math.pi)) * 5) end
	end)
	local d = DOORS[n]
	task.delay(dur, function()
		local p = ghost(part(workspace.FX, "Puff", V3(d.w, 0.2, 0.3), CFrame.new(W(d.x, 0.4, ZC - 0.7)), WHITE)); p.Transparency = 1
		local e = emitter(p, 0, 0.7, 5, 0.5, WHITE, "rbxasset://textures/particles/smoke_main.dds", 70); e:Emit(26)
		game:GetService("Debris"):AddItem(p, 1.4)
	end)
end

-- chocolate figures: "ChocMom" "ChocFresh" "ChocSam" "ChocBaker" "ChocMail" "ChocTeacher"
local function fig(name) return S().Figures[name] end
local function figReset(m)
	for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then p.CFrame = p:GetAttribute("C0"); p.Size = p:GetAttribute("Z0"); p.Transparency = p:GetAttribute("T") end end
end
function CAL.choc(name, on) figReset(fig(name)); vis(fig(name), on) end
-- move a figure dx studs sideways (to show the card behind it)
function CAL.shift(name, dx, dur)
	local m = fig(name); local a = m:GetPivot(); local b = m:GetAttribute("Home") + V3(dx, 0, 0)
	run(name, dur or 0.5, function(u) m:PivotTo(a:Lerp(b, ease(u))) end)
end
-- a fresh one slides into the place from behind
function CAL.slideIn(name, dur)
	CAL.choc(name, true)
	local m = fig(name); local b = m:GetAttribute("Home")
	run(name, dur or 0.7, function(u) m:PivotTo((b + V3(2.4, 0, 2.4) * (1 - ease(u))) * CFrame.Angles(0, (1 - ease(u)) * 1.2, 0)) end)
end
-- melt a figure down into its plinth
function CAL.melt(name, dur)
	local m = fig(name)
	local floorY = m:GetAttribute("Home").Position.Y
	local list = {}
	for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then list[#list + 1] = {p, p.CFrame, p.Size} end end
	run(name, dur or 1.2, function(u)
		for _, e in ipairs(list) do
			local p, cf, size = e[1], e[2], e[3]
			local h = cf.Position.Y - floorY
			p.CFrame = cf - V3(0, h * 0.82 * ease(u), 0)
			if p.Name ~= "MiniHead" and p.Name ~= "Hair" then p.Size = size * (1 - 0.35 * ease(u)) end
			if u >= 1 and p.Name ~= "Plinth" and p.Name ~= "Body" then p.Transparency = 1 end
		end
	end)
end
-- a figure follows an actor's hand (server follows the root: poses are client-side). offset is relative to the root.
function CAL.grab(name, actor, offset)
	local m = fig(name); local a = workspace.Cast[actor]
	run(name, nil, function(_, t)
		local goal = a.HumanoidRootPart.CFrame * (offset or CFrame.new(0.6, 0.2, -2.0)) * CFrame.Angles(0, math.pi, 0)
		m:PivotTo(m:GetPivot():Lerp(goal, math.min(t * 3, 1)))
	end)
end
function CAL.throw(name, from, to, dur)   -- fling a figure from a point down to the ground
	local m = fig(name); local a = CFrame.new(from); local b = CFrame.new(to) * CFrame.Angles(math.rad(86), 0, 0)
	run(name, dur or 0.35, function(u) m:PivotTo(a:Lerp(b, u * u)) end)
end
-- the flat brown puddle with icing splats at ground (x, z); grows over dur
function CAL.stomp(x, z, dur)
	local p = S().Square.Puddle
	vis(p, true)
	p:PivotTo(CFrame.new(W(x, 0.06, z)) * CFrame.Angles(0, 0, math.pi / 2))
	local parts = p:GetChildren()
	run("puddle", dur or 0.25, function(u)
		local k = 1 + 1.6 * ease(u)
		local base = p.PrimaryPart; local z0 = base:GetAttribute("Z0")
		for _, q in ipairs(parts) do if q == base then q.Size = V3(z0.X, z0.Y * k, z0.Z * k) end end
	end)
end

-- cards: "nine" (behind door nine) and "easel" (beside the red box). One TextLabel per letter, so letters can slide.
local function sgOf(which) if which == "easel" then return S().Stand.Easel.Gui end return S().Cards.Card9.Gui end
local CRAYON = C3(214, 22, 34)
local function wipe(sg, group) for _, c in ipairs(sg:GetChildren()) do if not group or c:GetAttribute("G") == group then c:Destroy() end end end
local function letters(sg, group, str, cy, h)
	local wpx, hpx = sg:GetAttribute("W"), sg:GetAttribute("H")
	local n = #str
	local cw = math.min(0.94 / n, h * hpx * 0.86 / wpx)
	local size = math.floor(math.min(100, h * hpx, cw * wpx * 1.3))
	local out = {}
	for i = 1, n do
		local ch = str:sub(i, i)
		if ch ~= " " then
			local t = Instance.new("TextLabel"); t.Name = "L" .. i; t.AnchorPoint = Vector2.new(0.5, 0.5); t.BackgroundTransparency = 1
			t.Position = UDim2.fromScale(0.5 + (i - (n + 1) / 2) * cw, cy + ((i * 37) % 5 - 2) * 0.008); t.Size = UDim2.fromScale(cw * 1.3, h)
			t.Font = Enum.Font.PermanentMarker; t.TextColor3 = CRAYON; t.Text = ch; t.TextSize = size; t.Rotation = (i * 47) % 13 - 6
			t:SetAttribute("G", group); t:SetAttribute("Home", t.Position); t.Parent = sg
			out[#out + 1] = t
		end
	end
	return out
end
-- state: "blank" | "m" | "mo" | "mom" (spelled out, big) | "crossed" (MOM struck through at the top, room for a new name)
function CAL.card(which, state)
	local sg = sgOf(which)
	toks["card" .. which] = (toks["card" .. which] or 0) + 1
	wipe(sg)
	if state == "blank" then return end
	local small = state == "crossed"
	local l = letters(sg, "mom", "MOM", small and 0.2 or 0.5, small and 0.3 or 0.78)
	local first = l[1]   -- a kid's first M, leaning the wrong way with a tail (a mirrored M looks like an M, so this is the clue)
	first.Rotation = -17; first.Position += UDim2.fromScale(0, 0.04)
	local tail = frame(sg, first.Position.X.Scale - (small and 0.07 or 0.13), first.Position.Y.Scale + (small and 0.1 or 0.27), small and 0.06 or 0.13, small and 0.03 or 0.06, CRAYON, -28, 0.5)
	tail:SetAttribute("G", "tail")
	if state == "m" then l[2].Visible = false; l[3].Visible = false elseif state == "mo" then l[3].Visible = false end
	if small then local f = frame(sg, 0.5, 0.21, 0.6, 0.045, CRAYON, -5, 0.5); f:SetAttribute("G", "strike") end
end
-- show one more letter of MOM (i = 2 or 3)
function CAL.spell(which, i)
	local n = 0
	for _, c in ipairs(sgOf(which):GetChildren()) do if c:GetAttribute("G") == "mom" then n = tonumber(c.Name:sub(2)); if n <= i then c.Visible = true end end end
end
-- write a new name under the crossed-out MOM, letter by letter over dur seconds (dur 0 = already there)
function CAL.write(which, name, dur)
	local sg = sgOf(which)
	wipe(sg, "new"); wipe(sg, "scratch")
	local first, second = name:match("^(%S+) (%S+)$")   -- "MRS. FROST" goes on two lines so each letter is big enough for a phone
	local l = letters(sg, "new", first or name, first and 0.52 or 0.69, first and 0.31 or 0.48)
	if second then for _, t in ipairs(letters(sg, "new", second, 0.82, 0.31)) do l[#l + 1] = t end end
	if dur and dur > 0 then
		for _, t in ipairs(l) do t.Visible = false end
		run("card" .. which, dur, function(u) for i, t in ipairs(l) do if t.Parent and u >= (i - 1) / #l then t.Visible = true end end end)
	end
end
-- the new letters slide down by `to` card heights over dur (>= 0.8 = clean off the card)
function CAL.slip(which, to, dur)
	local sg = sgOf(which)
	for _, t in ipairs(sg:GetChildren()) do
		if t:GetAttribute("G") == "new" then
			local home = t:GetAttribute("Home"); local i = tonumber(t.Name:sub(2))
			local d = (dur or 1) * (0.7 + (i % 3) * 0.15)
			TweenService:Create(t, TweenInfo.new(d, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
				{Position = home + UDim2.fromScale(((i % 2) * 2 - 1) * 0.03, to), Rotation = t.Rotation + ((i % 2) * 2 - 1) * 50 * to}):Play()
		end
	end
end
-- the letters snap back into place and stick (gold flash)
function CAL.stick(which, dur)
	for _, t in ipairs(sgOf(which):GetChildren()) do
		if t:GetAttribute("G") == "new" then
			TweenService:Create(t, TweenInfo.new(dur or 0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Position = t:GetAttribute("Home"), Rotation = 0}):Play()
			local s = t:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
			s.Color = C3(255, 206, 40); s.Thickness = 7; s.Transparency = 0; s.Parent = t
			TweenService:Create(s, TweenInfo.new(1.1), {Thickness = 1}):Play()
		end
	end
end
-- scratch the new name out
function CAL.scratch(which, dur)
	local sg = sgOf(which)
	wipe(sg, "scratch")
	local l = {}
	for i = 0, 9 do
		local f = frame(sg, 0.16 + i * 0.075, 0.7 + ((i % 3) - 1) * 0.04, 0.045, 0.5, C3(70, 8, 12), (i % 2 == 0) and 38 or -34, 0.5)
		f:SetAttribute("G", "scratch"); f.ZIndex = 3; f.Visible = false; l[#l + 1] = f
	end
	run("card" .. which, dur or 0.6, function(u) for i, f in ipairs(l) do if f.Parent and u >= (i - 1) / #l then f.Visible = true end end end)
end

-- Juno wipes the frost off the box lettering (dur 0 = already clean)
function CAL.gold(dur)
	local f = S().Stand.Frost
	if not dur or dur <= 0 then vis(f, false) return end
	run("frost", dur, function(u)
		for _, p in ipairs(f:GetChildren()) do
			local k = math.clamp(u * 2 - (p.Name == "F2" and 0.8 or 0), 0, 1)
			p.CFrame = p:GetAttribute("C0") + V3(0, -k * 1.6, -k * 0.3); p.Transparency = k
		end
	end)
end
-- a card drops from the easel into the slot of the red box
function CAL.dropCard(dur)
	local p = ghost(part(workspace.FX, "Drop", V3(1.3, 0.9, 0.08), CFrame.new(W(10.5, 5.6, 5.4)), CREAM))
	local a, mid, b = W(10.5, 5.2, 5.4), W(13.9, 7.2, 6.4), W(13.9, 4.6, 6.4)
	run("drop", dur or 0.9, function(u)
		local pos = a:Lerp(mid, u):Lerp(mid:Lerp(b, u), u)
		p.CFrame = CFrame.new(pos) * CFrame.Angles(0, ease(u) * 0.2, math.sin(u * 6) * 0.2) * CFrame.Angles(-ease(u) * 1.3, 0, 0)
		if u >= 1 then p.Transparency = 1 end
	end)
end
-- pink perfume drifting off the mailman's card
function CAL.perfume()
	local p = ghost(part(workspace.FX, "Perfume", V3(3, 0.2, 0.2), CFrame.new(W(DOORS[2].x, 5.2, ZC + D - 0.9)), WHITE)); p.Transparency = 1
	local e = emitter(p, 14, 1.4, 1.2, 0.5, C3(255, 150, 214), "rbxasset://textures/particles/smoke_main.dds", 30)
	e.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1)}); e:Emit(5)
end

-- the clock: "H:MM"; dur sweeps the hands forward from where they are
local function hands(t)
	local c = S().Clock
	local o = CFrame.new(c:GetAttribute("Center"))
	-- seen from -z, a positive turn about +z moves a hand clockwise
	c.Hour.CFrame = o * CFrame.Angles(0, 0, math.rad(t / 60 * 30)) * CFrame.new(0, 0.65, 0)
	c.Minute.CFrame = o * CFrame.new(0, 0, -0.14) * CFrame.Angles(0, 0, math.rad((t % 60) * 6)) * CFrame.new(0, 1.05, 0)
	c:SetAttribute("Time", t)
end
function CAL.clock(str, dur)
	local h, mm = str:match("^(%d+):(%d+)$")
	local to = (tonumber(h) % 12) * 60 + tonumber(mm)
	if not dur or dur <= 0 then toks.clock = (toks.clock or 0) + 1; hands(to) return end
	local from = S().Clock:GetAttribute("Time") or to
	if to < from then to += 720 end
	run("clock", dur, function(u) hands(from + (to - from) * ease(u)) end)
end
function CAL.hat(on) vis(S().Square.Hat, on) end
function CAL.crackOn(on) vis(S().Crack, on); if on then S().Calendar.Comp9.Light.PointLight.Enabled = false end end
function CAL.pullCard() S().Cards.Card9.Gui.Enabled = false; S().Cards.Card9.Transparency = 1 end   -- Sam takes the card out of door nine
function CAL.snow(on)
	local e = S().Square.SnowSky.E
	e.Enabled = on
	if on then e:Emit(220) end
end

-- hand props (built into workspace.FX as Held_<actor>, so K.drop / K.clearFX remove them); they follow the actor's root
local function build(kind, m)
	local list = {}
	local function P(size, off, color, mat, shape) local p = ghost(part(m, kind, size, CFrame.identity, color, mat, shape)); list[#list + 1] = {p, off}; return p end
	if kind == "Crayon" then   -- all red: darker paper band, pointed tip
		local red, dark = C3(228, 20, 32), C3(138, 8, 18)
		local function cyl(len, d, y, col) P(V3(len, d, d), CFrame.new(0, y, 0) * CFrame.Angles(0, 0, math.pi / 2), col, nil, Enum.PartType.Cylinder) end
		cyl(1.9, 0.46, 0, red); cyl(1.0, 0.5, -0.12, dark); cyl(0.05, 0.52, 0.2, C3(40, 4, 8)); cyl(0.05, 0.52, -0.44, C3(40, 4, 8))
		cyl(0.16, 0.36, 1.02, red); cyl(0.16, 0.25, 1.17, red); cyl(0.16, 0.13, 1.32, red)
	elseif kind == "Card" then
		local p = P(V3(1.7, 1.15, 0.06), CFrame.identity, CREAM)
		text(gui(p, 60, 0.15), "?", 0.2, 0.05, 0.6, 0.9, CRAYON, Enum.Font.PermanentMarker)
	elseif kind == "MomCard" then
		local p = P(V3(2.5, 1.6, 0.06), CFrame.identity, C3(232, 222, 200))
		text(gui(p, 60, 0.15), "MOM", 0.04, 0.08, 0.92, 0.84, CRAYON, Enum.Font.PermanentMarker).Rotation = -5
	elseif kind == "Soup" then
		P(V3(0.45, 1.25, 1.25), CFrame.Angles(0, 0, math.pi / 2), C3(80, 130, 200), nil, Enum.PartType.Cylinder)
		local top = P(V3(0.06, 1.08, 1.08), CFrame.new(0, 0.24, 0) * CFrame.Angles(0, 0, math.pi / 2), C3(238, 142, 40), nil, Enum.PartType.Cylinder)
		P(V3(0.12, 0.12, 1.0), CFrame.new(0.45, 0.45, 0) * CFrame.Angles(math.rad(35), 0, 0), C3(205, 205, 215), Enum.Material.Metal)
		local e = emitter(top, 6, 1.2, 1.0, 0.22, WHITE, "rbxasset://textures/particles/smoke_main.dds", 6); e.EmissionDirection = Enum.NormalId.Right
	elseif kind == "Brush" then
		P(V3(0.34, 1.2, 0.22), CFrame.new(0, -0.75, 0), C3(60, 200, 220))
		P(V3(0.85, 1.1, 0.3), CFrame.new(0, 0.38, 0), C3(60, 200, 220))
		for i = -3, 3 do P(V3(0.07, 0.9, 0.3), CFrame.new(i * 0.12, 0.38, -0.24), C3(40, 28, 30)) end
	end
	return list
end
function CAL.carry(actor, kind, offset, from, scribble)
	local old = workspace.FX:FindFirstChild("Held_" .. actor); if old then old:Destroy() end
	local a = workspace.Cast[actor]
	local m = Instance.new("Model"); m.Name = "Held_" .. actor
	local list = build(kind, m); m.Parent = workspace.FX
	run("held" .. actor, nil, function(_, t)
		local cf = a.HumanoidRootPart.CFrame * (offset or CFrame.new(0, 0.5, -1.5))
		if scribble then cf = cf + a.HumanoidRootPart.CFrame.RightVector * (math.sin(t * 13) * 0.2) end
		if from and t < 0.8 then cf = from:Lerp(cf, ease(t / 0.8)) end
		for _, e in ipairs(list) do e[1].CFrame = cf * e[2] end
	end)
	return m
end
-- the hairbrush strokes down the side of an actor's head
function CAL.brush(holder, head)
	local old = workspace.FX:FindFirstChild("Held_" .. holder); if old then old:Destroy() end
	local m = Instance.new("Model"); m.Name = "Held_" .. holder
	local list = build("Brush", m); m.Parent = workspace.FX
	local h = workspace.Cast[head].Head
	run("held" .. holder, nil, function(_, t)
		local s = (t * 0.9) % 1
		local cf = h.CFrame * CFrame.new(1.05, 0.7 - s * 1.1, -0.45) * CFrame.Angles(0, math.rad(-20), math.rad(34))
		for _, e in ipairs(list) do e[1].CFrame = cf * e[2] end
	end)
end
-- an axe swung at the door in front of the actor: raised, strike at `hit` seconds, and it snaps in half
function CAL.axe(actor, hit)
	local a = workspace.Cast[actor]
	local m = Instance.new("Model"); m.Name = "Held_" .. actor; m.Parent = workspace.FX
	local function P(name, size, off, color, mat) local p = ghost(part(m, name, size, CFrame.identity, color, mat)); return {p, off} end
	local grip = P("Grip", V3(0.3, 1.7, 0.3), CFrame.new(0, 0.85, 0), WOOD, Enum.Material.Wood)
	local top = {P("Shaft", V3(0.3, 1.5, 0.3), CFrame.new(0, 2.45, 0), WOOD, Enum.Material.Wood), P("Blade", V3(0.22, 1.1, 1.1), CFrame.new(0, 2.9, -0.5), C3(120, 124, 134), Enum.Material.Metal),
		P("Edge", V3(0.14, 1.5, 0.35), CFrame.new(0, 2.9, -1.15), C3(214, 220, 232), Enum.Material.Metal)}
	local broken = false
	run("held" .. actor, nil, function(_, t)
		local d = t - hit
		local ang = (d < -0.22) and (52 + math.sin(t * 5) * 6) or (d < 0 and (52 - 150 * ((d + 0.22) / 0.22) ^ 2) or -98 + math.min(d * 60, 24))
		local cf = a.HumanoidRootPart.CFrame * CFrame.new(0.25, 0.3, -1.1) * CFrame.Angles(math.rad(ang), 0, 0)
		grip[1].CFrame = cf * grip[2]
		if d < 0 then for _, e in ipairs(top) do e[1].CFrame = cf * e[2] end
		elseif not broken then
			broken = true
			for i, e in ipairs(top) do
				e[1].CFrame = cf * e[2]
				if i > 1 then local w = Instance.new("WeldConstraint"); w.Part0 = top[1][1]; w.Part1 = e[1]; w.Parent = e[1] end
			end
			for _, e in ipairs(top) do e[1].Anchored = false; e[1].CanCollide = true end
			local back = -a.HumanoidRootPart.CFrame.LookVector
			top[1][1].AssemblyLinearVelocity = back * 14 + V3(((#actor % 2) * 2 - 1) * 7, 22, 0)
			top[1][1].AssemblyAngularVelocity = V3(9, 3, 7)
			local e = emitter(grip[1], 0, 0.45, 9, 0.28, C3(255, 214, 120), nil, 70); e:Emit(24)
		end
	end)
end

-- crowd groups on/off ("Back" "Side" "Queue" "Hook") and one face for all of them ("smile" "shocked" "worried" ... nil = their own)
function CAL.crowd(show, face)
	local id
	if face then id = "rbxassetid://" .. require(RS.Kit).FACE_IMG[face] end
	for _, g in ipairs(S().Crowd:GetChildren()) do
		local on = show[g.Name] == true
		vis(g, on)
		for _, m in ipairs(g:GetChildren()) do
			if m:IsA("Model") then
				local mine = on and not (show.Queue and m:GetAttribute("InQueue"))
				if on and not mine then vis(m, false) end
				m:SetAttribute("Off", not mine)
				local ch = m:FindFirstChild("ClassicHead")
				if ch and ch:FindFirstChild("face") then ch.face.Texture = id or ch:GetAttribute("F0") or ch.face.Texture end
			end
		end
	end
end

-- wardrobe (runtime only, like GB.dress: the saved cast is untouched). Sam and Mom are never restyled.
local function wear(name, shirt, pants)
	local m = workspace.Cast:FindFirstChild(name); if not m then return end
	local s = m:FindFirstChildOfClass("Shirt") or Instance.new("Shirt", m)
	s.ShirtTemplate = "rbxassetid://" .. shirt
	if pants then local p = m:FindFirstChildOfClass("Pants") or Instance.new("Pants", m); p.PantsTemplate = "rbxassetid://" .. pants end
end

-- hide the street pieces that stand in the square (Play only: the saved street is untouched)
local function clearStreet()
	local st = workspace.Set:FindFirstChild("Street"); if not st then return end
	for _, d in ipairs(st:GetChildren()) do
		if d.Name:match("^Truck") or d.Name == "Stand" or d.Name == "LaneDash" then d.Parent = nil end
	end
end

-- everything back to the default night square, then the given state:
--   open = {[door] = degrees}, choc = {ChocMom = true, ...}, high = true (the chocolate mom on the high shelf), cards = true,
--   nine / easel = card state, gold = true (box lettering bare), nostand, noeasel (the card lies on the table), hat, stool, crack, snow, clock = "6:00", crowd = {Back = true, ...}, mood = "shocked"
function CAL.reset(o)
	o = o or {}
	epoch += 1
	if not o.editing then clearStreet(); wear("Leo", 398633582); wear("Juno", 8779566814, 11344241864) end
	for n = 1, 24 do doorAt(n, (o.open and o.open[n]) or 0) end
	for _, m in ipairs(S().Figures:GetChildren()) do
		if m:IsA("Model") then CAL.choc(m.Name, o.choc ~= nil and o.choc[m.Name] == true) end
	end
	vis(S().Figures.Shelf, o.high == true)
	if o.high then fig("ChocMom"):PivotTo(fig("ChocMom"):GetAttribute("Home") + V3(-0.5, 2.6, 0)) end
	for _, c in ipairs(S().Cards:GetChildren()) do vis(c, o.cards == true) end
	CAL.card("nine", o.nine or "mom"); sgOf("nine").Enabled = o.cards == true
	CAL.card("easel", o.easel or "blank")
	vis(S().Stand, o.nostand ~= true)
	if o.noeasel then for _, n in ipairs({"Easel", "EaselBack", "EaselFoot"}) do vis(S().Stand[n], false) end end
	vis(S().Stand.Pad, o.noeasel == true)
	local fr = S().Stand.Frost
	for _, p in ipairs(fr:GetChildren()) do p.CFrame = p:GetAttribute("C0"); p.Transparency = 0 end
	if o.gold or o.nostand then vis(fr, false) end
	vis(S().Square.Hat, o.hat == true)
	vis(S().Square.Puddle, false)
	vis(S().Square.Stool, o.stool == true)
	vis(S().Crack, o.crack == true)
	if o.crack then S().Calendar.Comp9.Light.PointLight.Enabled = false end
	if not o.editing then CAL.snow(o.snow == true) end
	CAL.clock(o.clock or "6:00")
	if o.editing then CAL.crowd({Back = true, Side = true}) else CAL.crowd(o.crowd or {Back = true, Side = true}, o.mood) end
end

-- client (called once by DirectorCam through the part's CLIENT hook): the extras breathe and look around
function CAL.client()
	local m = workspace:WaitForChild("Set"):WaitForChild("CAL")
	local crowd = m:WaitForChild("Crowd")
	task.wait(1.5)   -- let the set replicate
	require(RS:WaitForChild("Kit")).clientCrowd(crowd)
end

return CAL
