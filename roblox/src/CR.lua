-- "The Carousel" set (ReplicatedStorage.CR): night fairground. Needs ServerStorage.CarouselAsset (cleaned asset 115160694770913),
-- ServerStorage.CRAssets (fair props, scripts removed) and ServerStorage.Scenery (trees). Build once in Edit: require(CR).build() -> workspace.Set.CR.
-- Models: Car (rotating ride, 30 horses), World (everything outside), Desk (bedroom corner). CR.R(x, z) ground, CR.W(x, y, z). The camera side is -z.
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local V3, C3 = Vector3.new, Color3.fromRGB
local CR = {}
CR.O = V3(170, 0.5, -170)          -- ride centre
local BASE = 0.5                   -- ground surface
CR.DECK = BASE + 2.0               -- ride platform surface
-- ground layers, each clearly apart: coplanar tops flicker (2026-11-26: grass == Baseplate top 0.5; the Street's FarLawn is at 0.62 in Edit)
local GRASS, RING, PATH, RINGR = BASE + 0.25, BASE + 0.37, BASE + 0.49, 52
local FRONT = -90                  -- angle (deg, atan2(z, x)) that faces the camera side

local function W(x, y, z) return V3(CR.O.X + x, y, CR.O.Z + z) end
CR.W = W
function CR.R(x, z) return W(x, BASE + 0.4, z) end
function CR.D(x, z) return W(x, CR.DECK, z) end
local function polar(r, deg, y) local a = math.rad(deg); return W(r * math.cos(a), y or BASE, r * math.sin(a)) end
CR.polar = polar

local function part(parent, name, size, cf, color, mat, shape)
	local p = Instance.new("Part")
	p.Name = name; p.Anchored = true; p.CanCollide = false; p.Size = size; p.CFrame = cf; p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic; p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = parent
	return p
end
local function box(parent, name, w, h, d, x, y, z, color, mat) return part(parent, name, V3(w, h, d), CFrame.new(W(x, y, z)), color, mat) end
local function model(parent, name) local m = Instance.new("Model"); m.Name = name; m.Parent = parent; return m end
local function gui(p, ppu, face, glow)
	local sg = Instance.new("SurfaceGui"); sg.Name = "Gui"; sg.Face = face or Enum.NormalId.Front; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = ppu or 80
	sg.LightInfluence = glow or 0.35; sg.Parent = p
	return sg
end
local function text(sg, name, y, h, str, color, font, x, w)
	local t = Instance.new("TextLabel"); t.Name = name; t.Position = UDim2.fromScale(x or 0.04, y); t.Size = UDim2.fromScale(w or 0.92, h); t.BackgroundTransparency = 1
	t.TextScaled = true; t.Font = font or Enum.Font.GothamBlack; t.TextColor3 = color or C3(30, 30, 40); t.Text = str; t.Parent = sg
	return t
end
local function lamp(parent, pos, color, bright, range, shadows)
	local p = part(parent, "Light", V3(0.2, 0.2, 0.2), CFrame.new(pos), color); p.Transparency = 1; p.CanQuery = false; p.CastShadow = false
	local l = Instance.new("PointLight"); l.Color = color; l.Brightness = bright; l.Range = range; l.Shadows = shadows or false; l.Parent = p
	return p
end
local function mark(parent, name, cf, w, h, d)
	local mm = model(parent, name)
	local p = part(mm, "P", V3(w, h, d), cf, C3(255, 255, 255)); p.Transparency = 1; p.CanQuery = false; p.CastShadow = false
	mm.PrimaryPart = p
	return mm
end
-- stand a model on the ground at (x, z), turned by yaw about the world's up axis only (never tipped over)
local function drop(m, x, z, yaw, y)
	local lo, hi = V3(1e9, 1e9, 1e9), V3(-1e9, -1e9, -1e9)
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then
			local c, sz = d.CFrame, d.Size / 2
			local r, u, l = c.RightVector, c.UpVector, c.LookVector
			local h = V3(math.abs(r.X) * sz.X + math.abs(u.X) * sz.Y + math.abs(l.X) * sz.Z, math.abs(r.Y) * sz.X + math.abs(u.Y) * sz.Y + math.abs(l.Y) * sz.Z,
				math.abs(r.Z) * sz.X + math.abs(u.Z) * sz.Y + math.abs(l.Z) * sz.Z)
			lo = lo:Min(c.Position - h); hi = hi:Max(c.Position + h)
		end
	end
	local centre = (lo + hi) / 2
	local pv = m:GetPivot()
	local move = CFrame.new(W(x, (y or BASE) + (hi.Y - lo.Y) / 2, z)) * CFrame.Angles(0, math.rad(yaw or 0), 0) * CFrame.new(-centre)
	m:PivotTo(move * pv)
end
local function fromStore(parent, name, scale, x, z, yaw, y)
	local src = game:GetService("ServerStorage").CRAssets:FindFirstChild(name); if not src then warn("no asset " .. name) return end
	local m = src:Clone(); m.Parent = parent
	if scale and scale ~= 1 then m:ScaleTo(scale) end
	drop(m, x, z, yaw, y)
	for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true; d.CanCollide = false end end
	if name == "Food" then   -- the stall's roof pieces hang detached in the sky
		for _, d in ipairs(m:GetDescendants()) do if d:IsA("UnionOperation") and d.Position.Y > BASE + 28 * (scale or 1) then d:Destroy() end end
	end
	return m
end

---------------------------------------------------------------------------------------------------------- horses
CR.N = 30
CR.NEW = nil      -- horse index that appears after Juno rides (attribute on the set: New)
local function horseList(car)
	local list = {}
	for _, g in ipairs(car["All Horses"]:GetChildren()) do
		for _, h in ipairs(g:GetChildren()) do if h:IsA("Model") then list[#list + 1] = h end end
	end
	return list
end
local function angR(p) local d = p - CR.O; return math.deg(math.atan2(d.Z, d.X)), math.sqrt(d.X ^ 2 + d.Z ^ 2) end
local function head(h) return h:FindFirstChild("Bridle", true) end
local function forward(pos) local a = math.rad((angR(pos))); return V3(math.sin(a), 0, -math.cos(a)) end   -- travel direction (toward the head)
local function horse(i) return workspace.Set.CR.Car:FindFirstChild(string.format("H%02d", i), true) end
CR.horse = horse
-- {head = position of the horse's head, f = forward, out = radial outward, seat = saddle top, pos = body centre}
function CR.info(i)
	local h = horse(i); local hd = head(h).Position
	local a = math.rad((angR(hd)))
	local f, out = forward(hd), V3(math.cos(a), 0, math.sin(a))
	local seat = hd - f * 2.6; seat = V3(seat.X, h:GetAttribute("SeatY"), seat.Z)
	return {head = hd, f = f, out = out, seat = seat, pos = h:GetBoundingBox().Position}
end

local function bow(parent, at, f, out)   -- red ribbon bow on the mane
	local m = model(parent, "Ribbon")
	local base = CFrame.lookAt(at, at + out)
	for _, s in ipairs({-1, 1}) do
		part(m, "Loop", V3(0.54, 0.36, 0.16), base * CFrame.new(s * 0.34, 0, 0) * CFrame.Angles(0, 0, s * 0.45), C3(232, 30, 44), Enum.Material.Fabric)
		part(m, "Tail", V3(0.2, 0.8, 0.12), base * CFrame.new(s * 0.18, -0.5, 0) * CFrame.Angles(0, 0, s * 0.3), C3(232, 30, 44), Enum.Material.Fabric)
	end
	part(m, "Knot", V3(0.32, 0.32, 0.28), base, C3(190, 20, 34), Enum.Material.Fabric)
	return m
end
local function grin(parent, at, normal, chipped)   -- a painted wooden smile on the side of the muzzle
	local p = part(parent, "Grin", V3(0.76, 0.32, 0.05), CFrame.lookAt(at, at + normal), C3(120, 28, 36)); p.CastShadow = false; p.CanQuery = false
	local sg = gui(p, 100, Enum.NormalId.Front, 0.2)
	for k = 0, 3 do
		local t = Instance.new("Frame"); t.BorderSizePixel = 0; t.BackgroundColor3 = C3(255, 252, 240)
		local broken = chipped and k == 1
		t.Position = UDim2.fromScale(0.04 + k * 0.236, 0.08); t.Size = UDim2.fromScale(0.215, broken and 0.44 or 0.82); t.Parent = sg
		local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0.12, 0); c.Parent = t
	end
	return p
end
-- one smile on each side of the muzzle, laid on the mesh surface (found with a ray from the side)
local function smiles(h, parent, chipped)
	local hd = head(h).Position; local f = forward(hd)
	local a = math.rad((angR(hd))); local out = V3(math.cos(a), 0, math.sin(a))
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Include; rp.FilterDescendantsInstances = {h}
	for _, s in ipairs({1, -1}) do
		local at = hd + f * 0.34 + V3(0, -0.34, 0)
		local hit = workspace:Raycast(at + out * (s * 3), -out * (s * 3.2), rp)
		local depth = hit and math.abs((hit.Position - at):Dot(out)) or 0.35
		grin(parent, at + out * (s * (depth + 0.07)), out * s, chipped)
	end
end
local function crown(parent, at)
	local m = model(parent, "Crown")
	for i = 0, 9 do
		local a = i / 10 * math.pi * 2
		local cf = CFrame.new(at + V3(math.cos(a) * 0.62, 0, math.sin(a) * 0.62)) * CFrame.Angles(0, -a + math.pi / 2, 0)
		part(m, "Band", V3(0.42, 0.42, 0.08), cf, C3(255, 222, 60))
		local w = Instance.new("WedgePart"); w.Anchored = true; w.CanCollide = false; w.Size = V3(0.08, 0.5, 0.2); w.Color = C3(255, 222, 60); w.Material = Enum.Material.SmoothPlastic
		w.CFrame = cf * CFrame.new(-0.1, 0.45, 0) * CFrame.Angles(0, math.pi / 2, 0); w.Parent = m
		local w2 = w:Clone(); w2.CFrame = cf * CFrame.new(0.1, 0.45, 0) * CFrame.Angles(0, -math.pi / 2, 0); w2.Parent = m
	end
	return m
end

local function buildCar(set)
	local src = game:GetService("ServerStorage").CarouselAsset:Clone(); src.Parent = set; src.Name = "Raw"
	local car
	for _, d in ipairs(src:GetDescendants()) do if d.Name == "Car" and d:IsA("Model") then car = d break end end
	-- centre on CR.O, bottom on the ground
	local cf, sz = src:GetBoundingBox()
	local centre = car.Canopy:GetBoundingBox().Position
	local delta = V3(CR.O.X - centre.X, BASE - (cf.Position.Y - sz.Y / 2), CR.O.Z - centre.Z)
	src:PivotTo(src:GetPivot() + delta)
	-- the two chariots become two more groups of horses: 24 + 6 = 30
	local groups = car["All Horses"]:GetChildren()
	for _, c in ipairs(car:GetChildren()) do
		if c.Name == "Chariot" then
			local ca = angR(c:GetBoundingBox().Position)
			local best, bd
			for _, g in ipairs(groups) do
				local d = (ca - angR(g:GetBoundingBox().Position) + 540) % 360 - 180
				if not bd or math.abs(d) < math.abs(bd) then best, bd = g, d end
			end
			local g = best:Clone(); g.Name = "Extra"; g.Parent = car["All Horses"]
			local rot = CFrame.new(CR.O) * CFrame.Angles(0, math.rad(-bd), 0) * CFrame.new(-CR.O)
			g:PivotTo(rot * g:GetPivot())
			c:Destroy()
		end
	end
	local list = horseList(car)
	table.sort(list, function(a, b)
		local aa, ar = angR(a:GetBoundingBox().Position); local ba, br = angR(b:GetBoundingBox().Position)
		if math.abs(aa - ba) > 12 then return aa < ba end
		return ar > br
	end)
	assert(#list == CR.N, "expected 30 horses, got " .. #list)
	for i, h in ipairs(list) do
		h.Name = string.format("H%02d", i)
		local hd = head(h)
		assert(hd, "horse without a head " .. i)
		local f = forward(hd.Position)
		local a = math.rad((angR(hd.Position))); local out = V3(math.cos(a), 0, math.sin(a))
		h:SetAttribute("SeatY", hd.Position.Y - 1.5)
		local decor = model(h, "Decor")
		bow(decor, hd.Position - f * 1.15 + out * 0.75 + V3(0, 0.15, 0), f, out)
		smiles(h, model(decor, "Grins"), false)
	end
	-- fixed roles: the newest horse (appears after Juno rides), the crowned horse Otto polishes, the horses riders use
	local function nearest(deg, r, taken)
		local best, bd
		for i, h in ipairs(list) do
			local a, rr = angR(h:GetBoundingBox().Position)
			local d = math.abs((a - deg + 540) % 360 - 180) + math.abs(rr - r) * 4
			if not (taken and taken[i]) and (not bd or d < bd) then best, bd = i, d end
		end
		return best
	end
	local taken = {}
	local function role(name, deg, r) local i = nearest(deg, r, taken); taken[i] = true; set:SetAttribute(name, i) end
	role("Crowned", FRONT - 5, 21); role("New", -130, 21); role("Juno", -58, 21); role("Sam", -130, 17)   -- beside the new horse, so Sam can reach it
	local crowned = list[set:GetAttribute("Crowned")]
	crown(crowned.Decor, head(crowned).Position + V3(0, 1.15, 0))
	local nw = list[set:GetAttribute("New")]
	local hd = head(nw).Position; local f = forward(hd); local a = math.rad((angR(hd))); local out = V3(math.cos(a), 0, math.sin(a))
	nw.Decor.Grins:ClearAllChildren()
	smiles(nw, nw.Decor.Grins, true)
	-- bulbs glow warm at night
	for _, d in ipairs(car:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored = true; d.CanCollide = false
			if d:IsA("Seat") then d.Disabled = true end   -- an enabled seat grabs any actor that touches it
			if d.Material == Enum.Material.Neon then d.CastShadow = false
				if d.Size.Magnitude > 4 then d.Color = C3(206, 150, 86) else d.Color = C3(255, 206, 128) end   -- the long ceiling tubes glow softer than the bulbs
			end
		end
	end
	car.Name = "Car"; car.Parent = set
	-- deck collision for walking actors
	local deck = part(car, "Deck", V3(0.4, 50, 50), CFrame.new(W(0, CR.DECK - 0.2, 0)) * CFrame.Angles(0, 0, math.pi / 2), C3(150, 70, 60), Enum.Material.WoodPlanks, Enum.PartType.Cylinder)
	deck.CanCollide = true
	local rim = part(car, "Rim", V3(1.5, 50.6, 50.6), CFrame.new(W(0, CR.DECK - 1.2, 0)) * CFrame.Angles(0, 0, math.pi / 2), C3(170, 40, 48), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
	rim.CanCollide = false
	for i = 0, 5 do lamp(car, polar(14, i * 60, 17), C3(255, 188, 112), 0.55, 24, i % 3 == 0) end
	for i = 0, 7 do lamp(car, polar(26, i * 45 + 20, 18), C3(255, 180, 104), 0.4, 16, false) end
	return src
end

---------------------------------------------------------------------------------------------------------- crowd
local EXTRAS = {"Kid1", "Kid2", "Kid3", "Kid4", "Kid5", "Kid6", "Kid7", "Kid8", "Kid9", "Kid10", "Kid11", "Kid12", "Kid13", "Kid14", "Zest", "Leo"}
local OLD = {"Dad", "Hale", "Okafor", "Ava", "Extra", "Mia"}
local function extra(parent, i, pos, lookAt)
	local pool = {}
	for _, n in ipairs(EXTRAS) do local m = workspace.Cast:FindFirstChild(n); if m then pool[#pool + 1] = m end end
	for _, n in ipairs(OLD) do local m = game:GetService("ServerStorage").OldCast:FindFirstChild(n); if m then pool[#pool + 1] = m end end
	local m = pool[(i * 7) % #pool + 1]:Clone(); m.Name = "P" .. i
	for _, d in ipairs(m:GetDescendants()) do if d:IsA("BaseScript") then d:Destroy() end end
	local hum = m:FindFirstChildOfClass("Humanoid"); hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	local grown = (i % 3 == 0) and 1.18 or 1
	m.Parent = parent
	if grown ~= 1 then m:ScaleTo(m:GetScale() * grown) end
	local root = m.HumanoidRootPart
	local hip = hum.HipHeight + root.Size.Y / 2
	local lx, lz = pos.X - CR.O.X, pos.Z - CR.O.Z
	local top = (math.abs(lx) < 11 and lz < -45) and PATH or (math.sqrt(lx * lx + lz * lz) < RINGR) and RING or GRASS
	local at = V3(pos.X, top + hip, pos.Z)
	m:PivotTo(CFrame.lookAt(at, V3(lookAt.X, at.Y, lookAt.Z)) * root.CFrame:ToObjectSpace(m:GetPivot()))
	for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true; d.CanCollide = false end end
	-- keep the original head parts so CR.heads can bow them later
	local h = m:FindFirstChild("Head")
	if h then h:SetAttribute("Up", h.CFrame) end
	return m
end
-- bow (true) or raise (false) every extra's head, hats and hair included (server; parts are anchored)
function CR.heads(down)
	for _, m in ipairs(workspace.Set.CR.World.Crowd:GetChildren()) do
		local h = m:FindFirstChild("Head")
		if h then
			local up = h:GetAttribute("Up")
			local neck = up * CFrame.new(0, -h.Size.Y / 2, 0)
			local target = down and (neck * CFrame.Angles(math.rad(-34), 0, 0) * neck:ToObjectSpace(up)) or up
			local move = target * h.CFrame:Inverse()
			for _, d in ipairs(m:GetDescendants()) do
				if d:IsA("BasePart") and (d == h or d.Name == "ClassicHead" or d:FindFirstAncestorOfClass("Accessory")) then d.CFrame = move * d.CFrame end
			end
		end
	end
end

---------------------------------------------------------------------------------------------------------- build
function CR.build()
	local set = workspace:FindFirstChild("Set") or Instance.new("Folder", workspace); set.Name = "Set"
	local old = set:FindFirstChild("CR"); if old then old:Destroy() end
	local m = Instance.new("Model"); m.Name = "CR"; m.Parent = set
	local raw = buildCar(m)
	local world = model(m, "World")
	-- the asset's static parts (fence, height signs) stay in the world
	for _, d in ipairs(raw:GetDescendants()) do
		if d:IsA("Model") and (d.Name == "Regen Button" or d.Name == "Number of Tickets" or d.Name == "Alarm") then d:Destroy() end
	end
	for _, d in ipairs(raw:GetDescendants()) do if d:IsA("Model") and (d.Name == "Green" or d.Name == "Yellow" or d.Name == "Red") then d:Destroy() end end   -- height pole in the entrance
	for _, d in ipairs(raw:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true end end
	raw.Name = "Fence"; raw.Parent = world

	-- ground: dark grass, a cobble ring round the ride, a dirt midway to the front
	local g = part(world, "Ground", V3(320, 1, 320), CFrame.new(W(0, GRASS - 0.5, 0)), C3(62, 104, 58), Enum.Material.Grass); g.CanCollide = true
	local ring = part(world, "Ring", V3(0.4, RINGR * 2, RINGR * 2), CFrame.new(W(0, RING - 0.2, 0)) * CFrame.Angles(0, 0, math.pi / 2), C3(96, 84, 78), Enum.Material.Cobblestone, Enum.PartType.Cylinder)
	ring.CanCollide = true
	local mid = box(world, "Midway", 22, 0.5, 110, 0, PATH - 0.25, -100, C3(86, 70, 62), Enum.Material.Cobblestone); mid.CanCollide = true

	-- fairground props (Creator Store, scripts removed)
	fromStore(world, "Wheel2", 1.15, 10, 108, 0)
	fromStore(world, "Tent2", 0.42, -78, 70, 20)
	fromStore(world, "Tent1", 0.5, 82, 62, -30)
	fromStore(world, "Tent2", 0.3, 96, -10, -70)
	fromStore(world, "Food", 0.75, -66, 14, 90)
	fromStore(world, "Booth1", 1.1, -52, -34, 245)
	fromStore(world, "Booth1", 1.1, 54, 24, 80)
	fromStore(world, "Darts", 1.3, 56, -8, -80)
	fromStore(world, "Pop1", 1.0, 44, -36, -40)
	fromStore(world, "Pop2", 1.1, -44, 40, 110)
	fromStore(world, "Booth1", 1.1, -30, -78, 20)
	fromStore(world, "Darts", 1.3, 30, -80, -20)
	fromStore(world, "Food", 0.65, 58, -66, -55)

	-- lamp posts + strings of bulbs between them
	local posts = {}
	for i = 0, 11 do
		local deg = i * 30 + 15
		local p = polar(46, deg)
		if i ~= 8 then fromStore(world, "Lamp", 0.52, p.X - CR.O.X, p.Z - CR.O.Z, -deg + 180) end   -- post 8 stood across the sign
		local top = polar(44.2, deg, BASE + 13.2)
		lamp(world, top, C3(255, 184, 108), 0.9, 22, i % 2 == 0)
		if i ~= 8 then part(world, "Bulb", V3(0.9, 0.9, 0.9), CFrame.new(top), C3(255, 210, 130), Enum.Material.Neon, Enum.PartType.Ball).CastShadow = false end
		posts[#posts + 1] = polar(46, deg, BASE + 14.5)
	end
	local cols = {C3(255, 90, 70), C3(255, 205, 80), C3(90, 200, 255), C3(140, 230, 110)}
	local n = 0
	local function garland(a, b, count)
		for k = 1, count do
			local u = k / (count + 1)
			local p = a:Lerp(b, u) - V3(0, math.sin(u * math.pi) * 1.8, 0)
			n += 1
			local bulb = part(world, "Fairy", V3(0.3, 0.3, 0.3), CFrame.new(p), cols[n % #cols + 1]:Lerp(C3(0, 0, 0), 0.2), Enum.Material.Neon, Enum.PartType.Ball); bulb.CastShadow = false; bulb.CanQuery = false
		end
	end
	for i = 1, #posts do if i ~= 9 then garland(posts[i], posts[i % #posts + 1], 14) end end   -- (the span over the front entrance stays open)
	for _, z in ipairs({-66, -112}) do
		for _, x in ipairs({-15, 15}) do box(world, "Pole", 0.5, 20, 0.5, x, BASE + 10, z, C3(60, 44, 36), Enum.Material.Wood) end
		garland(W(-15, BASE + 20, z), W(15, BASE + 20, z), 18)
		lamp(world, W(0, BASE + 12, z), C3(255, 190, 120), 0.45, 22, false)
	end
	-- stall light
	for _, p in ipairs({{-60, 14}, {-48, -32}, {48, 22}, {50, -8}, {42, -34}, {-40, 38}, {-28, -74}, {28, -76}, {54, -62}}) do
		lamp(world, W(p[1], BASE + 9, p[2]), C3(255, 200, 130), 0.7, 18, false)
	end

	-- trees all round (mesh trees from ServerStorage.Scenery)
	local scen = game:GetService("ServerStorage"):FindFirstChild("Scenery")
	if scen then
		local names = {"Oak", "Pine", "Pine"}
		for i = 0, 47 do
			local src = scen:FindFirstChild(names[i % 3 + 1])
			if src then
				local t = src:Clone(); t.Parent = world
				local deg, r = i * 7.5, 128 + (i % 4) * 7
				local p = polar(r, deg)
				local s = 1.2 + (i % 3) * 0.25
				if t:IsA("Model") then t:ScaleTo(s); drop(t, p.X - CR.O.X, p.Z - CR.O.Z, i * 47)
				else t.Size = t.Size * s; t.CFrame = CFrame.new(p.X, BASE + t.Size.Y / 2, p.Z) * CFrame.Angles(0, i, 0); t.Anchored = true end
			end
		end
	end

	-- THE SIGN (left of the entrance) with its own lantern
	local sg = model(world, "Sign")
	local board = box(sg, "Board", 9, 6.2, 0.4, -12, BASE + 6.4, -37, C3(92, 56, 36), Enum.Material.Wood)
	for _, dx in ipairs({-4, 4}) do box(sg, "Leg", 0.45, 3.4, 0.45, -12 + dx, BASE + 1.7, -36.8, C3(70, 44, 30), Enum.Material.Wood) end
	local face = box(sg, "Face", 8.4, 5.6, 0.05, -12, BASE + 6.4, -37.23, C3(246, 232, 196))
	local s = gui(face, 80, Enum.NormalId.Front, 0.55)
	text(s, "a", 0.03, 0.27, "AFTER SUNSET,", C3(60, 30, 24), Enum.Font.GothamBlack)
	text(s, "b", 0.33, 0.27, "ONE RIDER", C3(60, 30, 24), Enum.Font.GothamBlack)
	text(s, "c", 0.63, 0.33, "TURNS TO WOOD.", C3(170, 24, 24), Enum.Font.GothamBlack)
	sg.PrimaryPart = board
	lamp(sg, W(-12, BASE + 11, -40), C3(255, 200, 130), 1.4, 14, false)
	part(sg, "Lantern", V3(1, 1.2, 1), CFrame.new(W(-12, BASE + 10.3, -37.6)), C3(255, 206, 120), Enum.Material.Neon).CastShadow = false
	mark(world, "FM_CRSign", CFrame.new(W(-12, BASE + 6.4, -37.5)), 8.6, 6, 0.2)

	-- THE LEVER (operator's post, right of the entrance)
	local lv = model(world, "Lever")
	local LX, LZ = 15, -36
	box(lv, "Desk", 2.2, 2.2, 1.6, LX, BASE + 1.1, LZ, C3(120, 30, 38), Enum.Material.Wood)
	box(lv, "Top", 2.4, 0.25, 1.8, LX, BASE + 2.32, LZ, C3(230, 190, 80), Enum.Material.Metal)
	part(lv, "Rod", V3(0.25, 2.0, 0.25), CFrame.new(W(LX, BASE + 3.2, LZ)) * CFrame.Angles(0, 0, math.rad(-24)), C3(190, 190, 200), Enum.Material.Metal)
	part(lv, "Knob", V3(0.6, 0.6, 0.6), CFrame.new(W(LX + 0.42, BASE + 4.1, LZ)), C3(226, 40, 40), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
	lamp(lv, W(LX, BASE + 7, LZ - 3), C3(255, 196, 130), 0.8, 10, false)
	mark(world, "FM_CRLever", CFrame.new(W(LX + 0.2, BASE + 3.2, LZ)), 2.6, 2.6, 1.2)

	-- THE CLOCK
	local ck = model(world, "Clock")
	box(ck, "Post", 0.5, 8, 0.5, -24, BASE + 4, -33, C3(34, 44, 40), Enum.Material.Metal)
	local rimc = part(ck, "Rim", V3(0.8, 5, 5), CFrame.new(W(-24, BASE + 10, -33)) * CFrame.Angles(0, math.pi / 2, 0), C3(34, 44, 40), Enum.Material.Metal, Enum.PartType.Cylinder)
	local cf = box(ck, "Face", 3.9, 2.4, 0.1, -24, BASE + 10, -33.46, C3(255, 246, 214))
	text(gui(cf, 80, Enum.NormalId.Front, 0.4), "Time", 0.05, 0.9, "7:58", C3(24, 24, 30), Enum.Font.GothamBlack)
	ck.PrimaryPart = rimc
	lamp(ck, W(-24, BASE + 12, -36), C3(255, 220, 160), 0.8, 9, false)
	mark(world, "FM_CRClock", CFrame.new(W(-24, BASE + 10, -33.6)), 5, 4, 0.2)

	-- bench for the morning
	local bn = model(world, "Bench")
	box(bn, "Seat", 6, 0.4, 1.8, 24, BASE + 1.9, -38, C3(150, 96, 56), Enum.Material.WoodPlanks)
	box(bn, "Back", 6, 1.8, 0.35, 24, BASE + 3.2, -37.1, C3(150, 96, 56), Enum.Material.WoodPlanks)
	for _, dx in ipairs({-2.6, 2.6}) do box(bn, "Leg", 0.35, 1.7, 1.6, 24 + dx, BASE + 0.85, -38, C3(40, 40, 44), Enum.Material.Metal) end

	-- half the town: groups outside the fence, the centre line from the camera to the entrance stays open
	local crowd = model(world, "Crowd")
	local k = 0
	for _, band in ipairs({{37, -165, -118, 9}, {41, -162, -122, 8}, {37, -62, -15, 9}, {41, -58, -18, 8}, {38, 5, 175, 22}, {55, -150, -116, 6}, {55, -64, -30, 6},
		{35.5, -114, -101, 3}, {35.5, -79, -66, 3}, {40, -112, -102, 3}, {40, -78, -68, 3}, {49, -112, -101, 4}, {49, -79, -68, 4}, {62, -108, -97, 3}, {62, -83, -72, 3}}) do
		local r, a0, a1, cnt = table.unpack(band)
		for j = 0, cnt - 1 do
			k += 1
			local deg = a0 + (a1 - a0) * j / math.max(cnt - 1, 1) + ((k % 3) - 1) * 1.2
			local p = polar(r + (k % 2) * 1.6, deg)
			local lx, lz = p.X - CR.O.X, p.Z - CR.O.Z
			local nearProp = (math.abs(lx + 24) < 5 and math.abs(lz + 33) < 6) or (math.abs(lx + 12) < 7 and math.abs(lz + 37) < 5) or (math.abs(lx - 14) < 8 and math.abs(lz + 37) < 6)
			local nearBench = math.abs(lx - 24) < 6 and math.abs(lz + 38) < 6
			if (math.abs(lx + 12) < 8 and lz > -60 and lz < -30) or (math.abs(lx + 24) < 6 and lz > -50 and lz < -28) then nearProp = true end   -- the sign and the clock stay clear
			if lx > -4 and lx < 24 and lz > -60 and lz < -30 then nearProp = true end   -- Otto walks here, filmed from the front
			if not nearProp and not nearBench then extra(crowd, k, p, V3(CR.O.X, BASE, CR.O.Z)) end
		end
	end

	-- the bedroom desk corner (morning insert), far from the fair
	local dk = model(m, "Desk")
	local function d(name, w, h, dd, x, y, z, col, mat) local p = part(dk, name, V3(w, h, dd), CFrame.new(W(-110 + x, y, -110 + z)), col, mat); p.CanCollide = (name == "Floor"); return p end
	d("Floor", 22, 0.4, 20, 0, BASE + 0.35, 0, C3(150, 108, 72), Enum.Material.WoodPlanks)
	d("Wall", 22, 16, 0.5, 0, BASE + 8.4, 7, C3(122, 160, 190), Enum.Material.Plaster)
	d("Window", 6, 5, 0.1, 5, BASE + 8, 6.7, C3(255, 226, 160), Enum.Material.Neon)
	for _, dx in ipairs({-3.1, 0, 3.1}) do d("Frame", 0.3, 5.4, 0.2, 5 + dx, BASE + 8, 6.6, C3(250, 250, 244)) end
	d("Sill", 6.6, 0.3, 0.6, 5, BASE + 5.4, 6.5, C3(250, 250, 244))
	d("Poster", 4, 5, 0.1, -5, BASE + 8.4, 6.7, C3(226, 70, 80))
	d("Top", 8, 0.4, 3.4, 0, BASE + 3.4, -0.5, C3(176, 122, 80), Enum.Material.Wood)
	for _, x in ipairs({-3.6, 3.6}) do d("Leg", 0.4, 3, 3, x, BASE + 1.9, -0.5, C3(120, 82, 54), Enum.Material.Wood) end
	d("Book", 1.8, 0.35, 1.3, -2.4, BASE + 3.8, -0.2, C3(70, 130, 220))
	d("Mug", 0.7, 0.9, 0.7, 2.6, BASE + 4.05, 0.2, C3(240, 90, 80))
	local hand = model(dk, "KnockHand")
	local skin = C3(234, 184, 146)
	local function h(name, w, hh, dd, x, y, z, col, mat) return part(hand, name, V3(w, hh, dd), CFrame.new(W(-110 + x, y, -110 + z)), col, mat) end
	h("Arm", 0.9, 0.7, 2.6, 0.2, BASE + 4.35, 1.0, C3(250, 210, 40))
	h("Palm", 1.3, 0.55, 1.1, 0.2, BASE + 4.2, -0.75, skin)
	for i, x in ipairs({-0.25, 0.65}) do h("Finger" .. i, 0.28, 0.3, 0.8, x, BASE + 3.8, -1.55, skin) end
	h("Finger3", 0.28, 0.3, 0.8, 0.95, BASE + 3.82, -1.4, skin)
	h("Wood", 0.34, 0.34, 1.35, 0.18, BASE + 3.82, -1.85, C3(150, 98, 54), Enum.Material.Wood)
	hand.PrimaryPart = hand.Palm
	lamp(dk, W(-106, BASE + 9, -118), C3(255, 214, 160), 1.0, 22, true)
	mark(dk, "FM_CRKnock", CFrame.new(W(-109.8, BASE + 4.2, -111.2)), 3, 1.6, 2.4)

	for _, p in ipairs(m:GetDescendants()) do
		if p:IsA("BasePart") and p.Material ~= Enum.Material.Neon and p.Transparency < 0.5 then p.CastShadow = true end
	end
	CR.reset()
	return m
end

---------------------------------------------------------------------------------------------------------- state
local function vis(inst, on)
	for _, d in ipairs(inst:GetDescendants()) do
		if d:IsA("BasePart") then
			if d:GetAttribute("T") == nil then d:SetAttribute("T", d.Transparency) end
			d.Transparency = on and d:GetAttribute("T") or 1
		elseif d:IsA("SurfaceGui") then d.Enabled = on
		elseif d:IsA("Decal") then d.Transparency = on and 0 or 1 end
	end
end
CR.vis = vis
-- o: new (30th horse shown), ribbons ("all" | "new" | nil), grins (bool), clock ("7:58"), heads (bool: crowd looks down), crowd (false hides it)
function CR.reset(o)
	o = o or {}
	local m = workspace.Set.CR
	local nw = m:GetAttribute("New")
	for i = 1, CR.N do
		local h = horse(i)
		vis(h, i ~= nw or o.new == true)
		if i ~= nw or o.new then
			vis(h.Decor.Ribbon, o.ribbons == "all" or (o.ribbons == "new" and i == nw))
			vis(h.Decor.Grins, o.grins == true)
		end
	end
	CR.clock(o.clock or "7:58")
	CR.heads(o.heads == true)
	vis(m.World.Crowd, o.crowd ~= false)
	CR.lights(o.dark ~= true)
	if o.noCrown then   -- the horse is gone, its pole stays
		local h = horse(m:GetAttribute("Crowned")); vis(h, false)
		for _, d in ipairs(h:GetDescendants()) do if d:IsA("BasePart") and d.Name:find("Pole") then d.Transparency = d:GetAttribute("T") or 0 end end
	end
	workspace:SetAttribute("Spin", ""); workspace:SetAttribute("SpinStamp", (workspace:GetAttribute("SpinStamp") or 0) + 1)
end
function CR.clock(str) workspace.Set.CR.World.Clock.Face.Gui.Time.Text = str end

-- the ride's own lamps and bulbs, off or on (server)
function CR.lights(on)
	for _, d in ipairs(workspace.Set.CR.Car:GetDescendants()) do
		if d:IsA("PointLight") then d.Enabled = on
		elseif d:IsA("BasePart") and d.Material == Enum.Material.Neon then
			if d:GetAttribute("Lit") == nil then d:SetAttribute("Lit", d.Color) end
			d.Color = on and d:GetAttribute("Lit") or C3(70, 58, 44)
		end
	end
end
-- the horse sneezes: its head jolts twice and a puff flies out
function CR.sneeze(i)
	local h = horse(i); local base = h:GetPivot(); local info = CR.info(i)
	local axis = base:VectorToObjectSpace(info.out)
	task.spawn(function()
		for _, a in ipairs({-5, -9, 12, 16, 7, 0}) do
			h:PivotTo(base * CFrame.fromAxisAngle(axis, math.rad(a))); task.wait(0.07)
		end
		h:PivotTo(base)
	end)
	task.delay(0.2, function()
		local at = info.head + info.f * 0.9 + V3(0, -0.4, 0)
		for k = 1, 16 do
			local p = part(workspace.FX, "Puff", V3(0.22, 0.22, 0.22), CFrame.new(at), C3(245, 245, 250), Enum.Material.SmoothPlastic, Enum.PartType.Ball); p.CastShadow = false; p.CanQuery = false
			local a = k / 16 * math.pi * 2
			local goal = at + info.f * (1.2 + (k % 4) * 0.35) + V3(math.cos(a) * 0.8, math.sin(a) * 0.7, 0)
			game:GetService("TweenService"):Create(p, TweenInfo.new(0.55), {Position = goal, Transparency = 1, Size = V3(0.5, 0.5, 0.5)}):Play()
			game:GetService("Debris"):AddItem(p, 0.6)
		end
	end)
end
-- an old man's wooden hand (the keepsake in the little girl's lap)
function CR.woodHand(cf)
	local m = Instance.new("Model"); m.Name = "WoodHand"
	local function w(size, off) return part(m, "W", size, cf * off, C3(150, 98, 54), Enum.Material.Wood) end
	m.PrimaryPart = w(V3(1.0, 0.4, 1.0), CFrame.identity)
	for k = -1, 2 do w(V3(0.2, 0.28, 0.8), CFrame.new(k * 0.25 - 0.12, 0, -0.85)) end
	w(V3(0.28, 0.28, 0.7), CFrame.new(-0.62, 0, -0.2) * CFrame.Angles(0, math.rad(35), 0))
	part(m, "Cuff", V3(1.05, 0.55, 0.5), cf * CFrame.new(0, 0, 0.7), C3(236, 236, 240))
	m.Parent = workspace.FX
	return m
end

-- spin: "car" = the ride turns (seen from outside); "world" = the fair turns round a rider who stays still (same picture from the saddle)
function CR.spin(mode, rate, riders)
	workspace:SetAttribute("SpinRate", rate or 18); workspace:SetAttribute("SpinRiders", table.concat(riders or {}, ","))
	workspace:SetAttribute("SpinT0", workspace:GetServerTimeNow()); workspace:SetAttribute("Spin", mode or "")
	workspace:SetAttribute("SpinStamp", (workspace:GetAttribute("SpinStamp") or 0) + 1)
end

-- client (called once by DirectorCam through the part's CLIENT hook)
function CR.client()
	local m = workspace:WaitForChild("Set"):WaitForChild("CR")
	task.wait(1)   -- let the set replicate
	local function capture(inst)
		local parts, bases = {}, {}
		for _, d in ipairs(inst:GetDescendants()) do if d:IsA("BasePart") then parts[#parts + 1] = d; bases[#parts] = d.CFrame end end
		return {parts = parts, bases = bases}
	end
	local sets = {car = capture(m:WaitForChild("Car")), world = capture(m:WaitForChild("World"))}
	local riders = {}
	local active = nil
	local out = {}
	local function apply(s, rot)
		table.clear(out)
		for i = 1, #s.parts do out[i] = rot * s.bases[i] end
		workspace:BulkMoveTo(s.parts, out, Enum.BulkMoveMode.FireCFrameChanged)
	end
	local stamp
	RunService:BindToRenderStep("CRSpin", Enum.RenderPriority.Camera.Value - 1, function()
		local st = workspace:GetAttribute("SpinStamp")
		if st ~= stamp then
			stamp = st
			if active then apply(sets[active], CFrame.identity) end
			riders = {}
			local mode = workspace:GetAttribute("Spin")
			active = sets[mode] and mode or nil
			for name in string.gmatch(workspace:GetAttribute("SpinRiders") or "", "[^,]+") do
				local r = workspace.Cast:FindFirstChild(name) or workspace.FX:FindFirstChild(name)
				if r then riders[#riders + 1] = {m = r, base = r:GetPivot()} end
			end
		end
		if not active then return end
		local t = workspace:GetServerTimeNow() - workspace:GetAttribute("SpinT0")
		local a = math.rad(workspace:GetAttribute("SpinRate")) * math.max(t, 0) * (active == "car" and 1 or -1)
		local rot = CFrame.new(CR.O) * CFrame.Angles(0, a, 0) * CFrame.new(-CR.O)
		apply(sets[active], rot)
		for _, r in ipairs(riders) do if r.m.Parent then r.m:PivotTo(rot * r.base) end end
	end)
end

---------------------------------------------------------------------------------------------------------- actors and props
-- sit an actor on horse i, facing the head (or the tail when back = true)
function CR.ride(K, name, i, back)
	local h = CR.info(i)
	local look = h.seat + h.f * (back and -8 or 8)
	K.place(name, h.seat, look)
	K.sit(name, h.seat, look)
	K.pose(name, "ride", 0.05)
end
function CR.balloon(at, name, lift)
	lift = lift or 0
	local m = Instance.new("Model"); m.Name = name or "Balloon"
	local b = part(m, "Ball", V3(1.9, 2.3, 1.9), CFrame.new(at + V3(0, 3.2 + lift, 0)), C3(236, 30, 40))
	local mesh = Instance.new("SpecialMesh"); mesh.MeshType = Enum.MeshType.Sphere; mesh.Parent = b
	b.Reflectance = 0.15
	part(m, "Knot", V3(0.3, 0.25, 0.3), CFrame.new(at + V3(0, 2.0 + lift, 0)), C3(190, 20, 30))
	part(m, "String", V3(0.07, 2.1 + lift, 0.07), CFrame.new(at + V3(0, 0.95 + lift / 2, 0)), C3(240, 240, 240))
	local l = Instance.new("PointLight"); l.Color = C3(255, 90, 80); l.Brightness = 0.7; l.Range = 6; l.Parent = b
	m.PrimaryPart = b; m.Parent = workspace.FX
	return m
end
function CR.fly(name, to, dur)   -- tween a whole FX model by moving its pivot (server)
	local m = workspace.FX:FindFirstChild(name); if not m then return end
	local from = m:GetPivot(); local goal = from + (to - from.Position)
	local t0 = os.clock()
	local c; c = RunService.Heartbeat:Connect(function()
		local u = math.clamp((os.clock() - t0) / dur, 0, 1)
		if not m.Parent then c:Disconnect() return end
		m:PivotTo(from:Lerp(goal, u * u * (3 - 2 * u)))
		if u >= 1 then c:Disconnect() end
	end)
end
function CR.knock(times, gap)
	local hand = workspace.Set.CR.Desk.KnockHand
	local base = hand:GetPivot()
	task.spawn(function()
		for _ = 1, times or 3 do
			for _, y in ipairs({0.25, 0.55, 0.3, 0}) do hand:PivotTo(base + V3(0, y, 0)); task.wait(0.06) end
			task.wait(gap or 0.25)
		end
		hand:PivotTo(base)
	end)
end

-- WOOD: how far the wood has taken an actor. 0 skin, 1 sneakers, 2 legs, 3 up to the chest, "finger" = only one wooden finger left
local WOODC = C3(150, 98, 54)
local LEVEL = {LeftFoot = 1, RightFoot = 1, LeftLowerLeg = 2, RightLowerLeg = 2, LeftUpperLeg = 2, RightUpperLeg = 2,
	LowerTorso = 3, UpperTorso = 3, LeftUpperArm = 3, RightUpperArm = 3, LeftLowerArm = 3, RightLowerArm = 3, LeftHand = 3, RightHand = 3}
function CR.wood(K, name, level)
	local m = K.actor(name); if not m then return end
	local store = m:FindFirstChild("Clothes") or Instance.new("Folder"); store.Name = "Clothes"; store.Parent = m
	local n = type(level) == "number" and level or 0
	for _, c in ipairs(m:GetChildren()) do
		if (c:IsA("Pants") and n >= 1) or (c:IsA("Shirt") and n >= 3) then c.Parent = store end
	end
	for _, c in ipairs(store:GetChildren()) do
		if (c:IsA("Pants") and n < 1) or (c:IsA("Shirt") and n < 3) then c.Parent = m end
	end
	for pn, lv in pairs(LEVEL) do
		local p = m:FindFirstChild(pn)
		if p then
			if p:GetAttribute("Col") == nil then p:SetAttribute("Col", p.Color) end
			if n >= lv then p.Material = Enum.Material.Wood; p.Color = WOODC
			else
				p.Material = Enum.Material.SmoothPlastic
				p.Color = (n >= 1 and pn:find("Leg")) and C3(38, 52, 88) or (n >= 1 and pn:find("Foot")) and C3(38, 52, 88) or p:GetAttribute("Col")   -- jeans colour while the pants are off
			end
		end
	end
	local old = m:FindFirstChild("WoodFinger"); if old then old:Destroy() end
	if level == "finger" then
		local h = m.RightHand
		local f = part(m, "WoodFinger", V3(0.28, 0.75, 0.28) * m:GetScale(), h.CFrame * CFrame.new(-0.18, -h.Size.Y / 2 - 0.28, -0.2), WOODC, Enum.Material.Wood)
		f.Anchored = false; f.Massless = true; f.CanQuery = false
		local w = Instance.new("WeldConstraint"); w.Part0 = h; w.Part1 = f; w.Parent = f
	end
end

return CR
