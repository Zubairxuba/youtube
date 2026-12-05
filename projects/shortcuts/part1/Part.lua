-- "Every Shortcut Moves Your House Away" (35 lines). Sets: SC (long street + town square, new), SL playground, CR fairground, Yard.
-- SC local coords: x along the road (the yellow house slides toward +x), z across. Plan: PLAN.md.
local V3 = Vector3.new
local C3 = Color3.fromRGB
local RS = game:GetService("ReplicatedStorage")
local TS = game:GetService("TweenService")
local Run = game:GetService("RunService")
local SC = require(RS:WaitForChild("SC"))
local SLM = require(RS:WaitForChild("SL"))
local CRM = require(RS:WaitForChild("CR"))
local YDM = require(RS:WaitForChild("YD"))
local T = require(RS:WaitForChild("Timeline"))
local MAN = "Coach"          -- the Surveyor
local GY, LIFT = 0.9, 4.6
local W, R = SC.W, SC.R
local SQ = SC.SQ

---------------------------------------------------------------------------------------------------------- basics
local function sunOff()
	local L = game:GetService("Lighting")
	local sky = L:FindFirstChildOfClass("Sky"); if sky then sky.CelestialBodiesShown = false end
	local sr = L:FindFirstChildOfClass("SunRaysEffect"); if sr then sr.Intensity = 0 end
	local at = L:FindFirstChildOfClass("Atmosphere"); if at then at.Glare = 0 end
end
local function hideNames()
	for _, m in ipairs(workspace.Cast:GetChildren()) do local h = m:FindFirstChildOfClass("Humanoid"); if h then h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end end
end
local function rootOf(n) return workspace.Cast[n].HumanoidRootPart end
local arcs, slideConn = {}, nil
local function stopSlide() if slideConn then slideConn:Disconnect(); slideConn = nil end end
local function spot(K, name, pos, look)
	if arcs[name] then arcs[name]:Disconnect(); arcs[name] = nil end
	K.place(name, pos, look); K.noFidget(name)
	local m = K.actor(name); local r = m.HumanoidRootPart
	local p = V3(pos.X, r.Position.Y, pos.Z)
	r.Anchored = true
	m:PivotTo(CFrame.lookAt(p, V3(look.X, p.Y, look.Z)) * r.CFrame:ToObjectSpace(m:GetPivot()))
	K.anim(name, "idle", 0)
end
local function fx(S_, t, f) S_.at(math.max(0, t), f) end
local function cue(K, S_, who, t, anim, face, pose)
	fx(S_, t, function()
		if anim then K.anim(who, anim, 0.15) end
		if face then K.face(who, face, 0.15) end
		if pose then K.pose(who, pose ~= "none" and pose or nil, 0.2) end
	end)
end
local function go(K, S_, t, who, pos, speed) fx(S_, t, function() rootOf(who).Anchored = false; K.walk(who, pos, speed or 6.5) end) end
local function path(K, S_, t, who, pts, speed, from)   -- walk through points one after another (world positions)
	local prev = from
	for _, p in ipairs(pts) do
		go(K, S_, t, who, p, speed)
		t += prev and (V3(p.X - prev.X, 0, p.Z - prev.Z).Magnitude / speed) or 0.6
		prev = p
	end
end
-- an anchored jump from where the actor stands to `to` (world), `h` studs high
local function arc(K, S_, t, who, to, h, dur, pose)
	fx(S_, t, function()
		local m = K.actor(who); local r = m.HumanoidRootPart
		K.stopWalk(m); r.Anchored = true; m:SetAttribute("Float", true)
		local p0 = r.Position; local p1 = V3(to.X, p0.Y, to.Z)
		local dir = V3(p1.X - p0.X, 0, p1.Z - p0.Z)
		if dir.Magnitude < 0.1 then dir = r.CFrame.LookVector end
		K.pose(who, pose or "stompA", 0.1)
		local t0 = os.clock()
		local c; c = Run.Heartbeat:Connect(function()
			local u = math.clamp((os.clock() - t0) / dur, 0, 1)
			local p = p0:Lerp(p1, u) + V3(0, 4 * h * u * (1 - u), 0)
			m:PivotTo(CFrame.lookAt(p, p + dir) * r.CFrame:ToObjectSpace(m:GetPivot()))
			if u >= 1 or not m.Parent then c:Disconnect(); arcs[who] = nil; K.pose(who, nil, 0.15) end
		end)
		arcs[who] = c
	end)
end
local function part(name, size, cf, color, mat, shape)
	local p = Instance.new("Part"); p.Name = name; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CastShadow = false
	if shape then p.Shape = shape end
	p.Size = size; p.CFrame = cf; p.Color = color; p.Material = mat or Enum.Material.SmoothPlastic; p.Parent = workspace.FX
	return p
end
local function mark(name, pos, size)
	local m = Instance.new("Model"); m.Name = name
	local p = part("P", size or V3(1, 1, 1), CFrame.new(pos), C3(255, 255, 255)); p.Transparency = 1; p.Parent = m; m.PrimaryPart = p; m.Parent = workspace.FX
	return m
end
local function label(p, str, color, face, ppu, font)
	local g = Instance.new("SurfaceGui"); g.Face = face or Enum.NormalId.Front; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud = ppu or 80; g.LightInfluence = 0.2; g.Parent = p
	local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(0.94, 0.92); t.Position = UDim2.fromScale(0.03, 0.04); t.BackgroundTransparency = 1
	t.TextScaled = true; t.TextWrapped = true; t.Text = str; t.Font = font or Enum.Font.GothamBlack; t.TextColor3 = color; t.Parent = g
	return t
end

---------------------------------------------------------------------------------------------------------- the yellow house
local function home() return workspace.Set.SC.Home end
local function homeCF(x) return CFrame.new(W(x, GY, 0)) * CFrame.Angles(0, math.rad(90), 0) end
local function homeAt(x) home():PivotTo(homeCF(x)); home():SetAttribute("X", x) end
local function porchX(x) return x - 3 end   -- where someone stands on the porch when the facade is at x
-- slide the house to facade x at time t over dur; riders move with it. count = the counter's number when it lands.
local function slideTo(K, S_, t, x, dur, riders, count)
	fx(S_, t, function()
		local h = home(); local x0 = h:GetAttribute("X"); local t0 = os.clock()
		local ms = {}
		for _, n in ipairs(riders or {}) do local m = K.actor(n); m:SetAttribute("Float", true); ms[#ms + 1] = {m, m:GetPivot()} end
		stopSlide()
		if count then SC.count(count) end   -- the number flips with the groan
		local c; c = Run.Heartbeat:Connect(function()
			local u = math.clamp((os.clock() - t0) / dur, 0, 1)
			local e = 1 - (1 - u) * (1 - u)
			local cur = x0 + (x - x0) * e
			homeAt(cur)
			for _, q in ipairs(ms) do q[1]:PivotTo(q[2] + V3(cur - x0, 0, 0)) end
			if u >= 1 then c:Disconnect() end
		end)
		slideConn = c
		for i = 0, 7 do   -- dust where it drags
			local d = part("Dust", V3(0.5, 0.5, 0.5), CFrame.new(W(x0 - 5 + (i % 3), GY + 0.3, -8 + i * 2.3)), C3(150, 132, 110), nil, Enum.PartType.Ball); d.Transparency = 0.45
			TS:Create(d, TweenInfo.new(dur + 0.5), {Position = d.Position + V3(2, 1.2, 0), Size = V3(1.4, 1.4, 1.4), Transparency = 1}):Play()
		end
	end)
end
local function slide(K, S_, t, n, riders, dur) slideTo(K, S_, t, SC.D(n), dur or 0.7, riders, n) end

---------------------------------------------------------------------------------------------------------- the Surveyor
local function surveyor(K)   -- Coach restyled once: dark long coat, wide flat hat, yellow tape belt, no ordinary legs
	local m = K.actor(MAN)
	if m:GetAttribute("Surveyor") then return m end
	m:SetAttribute("Surveyor", true)
	for _, d in ipairs(m:GetChildren()) do if d.Name:sub(1, 7) == "LP_Dial" then d:Destroy() end end   -- another video's clock eyes covered the face
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("Shirt") or d:IsA("Pants") or d:IsA("ShirtGraphic") then d:Destroy()
		elseif d:IsA("BasePart") and not d:FindFirstAncestorOfClass("Accessory") then
			local n = d.Name
			if n:find("Leg") or n:find("Foot") then d.Transparency = 1
			elseif n:find("Torso") or (n:find("Arm") and not n:find("Hand")) then d.Color = C3(44, 40, 58); d.Material = Enum.Material.Fabric end
		end
	end
	local function weld(name, size, base, off, color, shape)
		local p = Instance.new("Part"); p.Name = name; p.Size = size; p.Color = color; p.Material = Enum.Material.SmoothPlastic; p.CanCollide = false; p.CanQuery = false; p.Massless = true
		if shape then p.Shape = shape end
		p.CFrame = base.CFrame * off; p.Parent = m
		local w = Instance.new("WeldConstraint"); w.Part0 = p; w.Part1 = base; w.Parent = p
		return p
	end
	local head = m:FindFirstChild("Head")
	local flat = CFrame.Angles(0, 0, math.rad(90))
	weld("Brim", V3(0.18, 3.2, 3.2), head, CFrame.new(0, 0.86, 0) * flat, C3(26, 22, 30), Enum.PartType.Cylinder)
	weld("Crown", V3(0.9, 2.2, 2.2), head, CFrame.new(0, 1.35, 0) * flat, C3(26, 22, 30), Enum.PartType.Cylinder)
	weld("Band", V3(0.22, 2.26, 2.26), head, CFrame.new(0, 1.05, 0) * flat, C3(246, 204, 46), Enum.PartType.Cylinder)
	local lt = m:FindFirstChild("LowerTorso")
	local belt = weld("TapeBelt", V3(lt.Size.X + 0.2, 0.5, lt.Size.Z + 0.2), lt, CFrame.new(0, 0.1, 0), C3(255, 214, 32))
	for i = -4, 4 do weld("Tick", V3(0.05, i % 2 == 0 and 0.4 or 0.24, 0.05), belt, CFrame.new(i * 0.2, 0.08, -(belt.Size.Z / 2 + 0.01)), C3(30, 20, 10)) end
	return m
end
-- put him at SC/world floor position `at`, facing `look`; legs `spread` studs apart, `swing` fore/aft
local function manPose(at, look, spread, swing, lift)
	local m = workspace.Cast[MAN]; local r = m.HumanoidRootPart; local hum = m:FindFirstChildOfClass("Humanoid")
	local y = at.Y + hum.HipHeight + r.Size.Y / 2 + LIFT + (lift or 0)
	local p = V3(at.X, y, at.Z)
	local dir = V3(look.X - at.X, 0, look.Z - at.Z).Unit
	r.Anchored = true
	m:PivotTo(CFrame.lookAt(p, p + dir) * r.CFrame:ToObjectSpace(m:GetPivot()))
	local right = dir:Cross(V3(0, 1, 0))
	local lt = m.LowerTorso
	local hipC = lt.Position - V3(0, 0.15, 0)
	local f = workspace.FX
	local function rod(name, a, b, th, color)
		local q = f:FindFirstChild(name) or part(name, V3(1, 1, 1), CFrame.new(), color, Enum.Material.Metal)
		q.Name = name; q.CastShadow = true
		q.Size = V3(th, th, (b - a).Magnitude); q.CFrame = CFrame.lookAt((a + b) / 2, b)
	end
	for i, s in ipairs({-1, 1}) do
		local hip = hipC + right * s * 0.45
		local foot = V3(hipC.X, at.Y + (lift or 0), hipC.Z) + right * s * spread / 2 + dir * swing * s
		local knee = hip:Lerp(foot, 0.55)
		rod("LegUp" .. i, hip, knee, 0.62, C3(150, 156, 170))
		rod("LegLo" .. i, knee, foot:Lerp(knee, 0.14), 0.4, C3(176, 182, 196))
		rod("Needle" .. i, foot:Lerp(knee, 0.16), foot, 0.14, C3(40, 40, 46))
		local k = f:FindFirstChild("Knee" .. i) or part("Knee" .. i, V3(0.75, 0.75, 0.75), CFrame.new(), C3(246, 204, 46), Enum.Material.Metal, Enum.PartType.Ball)
		k.CFrame = CFrame.new(knee)
	end
	local hinge = f:FindFirstChild("Hinge") or part("Hinge", V3(1.4, 1.4, 1.4), CFrame.new(), C3(246, 204, 46), Enum.Material.Metal, Enum.PartType.Ball)
	hinge.CFrame = CFrame.new(hipC)
end
local function man(K, at, look, spread)
	surveyor(K); K.noFidget(MAN); K.anim(MAN, "idle", 0)
	K.actor(MAN):SetAttribute("Float", true)
	manPose(at, look, spread or 1.8, 0)
end
local function manWalk(S_, t, a, b, dur, look, hop)
	fx(S_, t, function()
		local t0 = os.clock()
		local c; c = Run.Heartbeat:Connect(function()
			local u = math.clamp((os.clock() - t0) / dur, 0, 1)
			local d = (b - a).Magnitude
			local ph = u * d * 0.9
			manPose(a:Lerp(b, u), look or (b + (b - a).Unit * 30), 1.8, u < 1 and math.sin(ph) * 1.7 or 0, hop and 4 * hop * u * (1 - u) or 0)
			if u >= 1 then c:Disconnect() end
		end)
	end)
end
local function manSpread(S_, t, at, look, a, b, dur)
	fx(S_, t, function()
		local t0 = os.clock()
		local c; c = Run.Heartbeat:Connect(function()
			local u = math.clamp((os.clock() - t0) / dur, 0, 1)
			manPose(at, look, a + (b - a) * u, 0)
			if u >= 1 then c:Disconnect() end
		end)
	end)
end

---------------------------------------------------------------------------------------------------------- props
local function mom(K)   -- the red sweater the script names
	local m = K.actor("Mom")
	if m:GetAttribute("Red") then return end
	m:SetAttribute("Red", true)
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("Shirt") or d:IsA("ShirtGraphic") then d:Destroy()
		elseif d:IsA("BasePart") and not d:FindFirstAncestorOfClass("Accessory") and (d.Name:find("Torso") or (d.Name:find("Arm") and not d.Name:find("Hand"))) then d.Color = C3(214, 36, 40); d.Material = Enum.Material.Fabric end
	end
end
local function ruleSign()
	local at = W(7, GY, 0)
	local face = CFrame.lookAt(at, at + V3(-1, 0, -0.12))
	part("SignPost", V3(0.35, 13.4, 0.35), face * CFrame.new(0, 6.7, 0.3), C3(90, 62, 38), Enum.Material.Wood)
	local a = part("SignA", V3(6, 4.2, 0.2), face * CFrame.new(0, 15.1, 0), C3(246, 238, 214))
	label(a, "EVERY SHORTCUT\nMOVES YOUR\nHOUSE AWAY", C3(170, 24, 24), Enum.NormalId.Front, 80)
	mark("FM_Rule", W(6.7, 16, 0))
end
local function hedge(x, z, w)
	part("Hedge", V3(1.6, 2.2, w), CFrame.new(W(x, GY + 1.1, z)), C3(66, 124, 58), Enum.Material.Grass)
	for i = 0, math.floor(w) do part("HedgeBump", V3(1.9, 1.2, 1.5), CFrame.new(W(x, GY + 2.1, z - w / 2 + i * 0.95)), C3(78, 142, 66), Enum.Material.Grass, Enum.PartType.Ball) end
end
local function snail(cf)
	part("SnailFoot", V3(0.35, 0.18, 1.1), cf * CFrame.new(0, 0.09, 0), C3(190, 170, 120))
	part("SnailShell", V3(0.42, 0.8, 0.8), cf * CFrame.new(0, 0.55, 0.12), C3(206, 110, 50), nil, Enum.PartType.Cylinder)
	part("SnailSwirl", V3(0.46, 0.36, 0.36), cf * CFrame.new(0, 0.55, 0.12), C3(250, 200, 120), nil, Enum.PartType.Cylinder)
	for _, s in ipairs({-0.12, 0.12}) do part("SnailEye", V3(0.12, 0.12, 0.12), cf * CFrame.new(s, 0.5, -0.52), C3(20, 20, 24), nil, Enum.PartType.Ball); part("SnailStalk", V3(0.05, 0.35, 0.05), cf * CFrame.new(s, 0.3, -0.52), C3(190, 170, 120)) end
end
-- the Surveyor's map: houses crossed out; `line` draws the red line after t
local function map(cf, S_, t)
	local p = part("Map", V3(4.2, 3.0, 0.12), cf, C3(238, 222, 184))
	local g = Instance.new("SurfaceGui"); g.Face = Enum.NormalId.Front; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud = 80; g.LightInfluence = 0.2; g.Parent = p
	local function fr(x, y, w, h, col, rot)
		local f = Instance.new("Frame"); f.AnchorPoint = Vector2.new(0.5, 0.5); f.Position = UDim2.fromScale(x, y); f.Size = UDim2.fromScale(w, h); f.BackgroundColor3 = col; f.BorderSizePixel = 0; f.Rotation = rot or 0; f.Parent = g
		return f
	end
	for _, y in ipairs({0.3, 0.68}) do fr(0.5, y, 0.96, 0.025, C3(150, 130, 96)) end
	for _, x in ipairs({0.26, 0.52, 0.76}) do fr(x, 0.5, 0.017, 0.94, C3(150, 130, 96)) end
	for _, h in ipairs({{0.12, 0.16}, {0.4, 0.5}, {0.65, 0.14}, {0.88, 0.48}, {0.14, 0.84}, {0.64, 0.84}, {0.4, 0.16}, {0.88, 0.86}}) do
		fr(h[1], h[2], 0.11, 0.1, C3(240, 190, 50)); fr(h[1], h[2] - 0.07, 0.075, 0.075, C3(170, 70, 50), 45)
		fr(h[1], h[2], 0.17, 0.022, C3(40, 30, 26), 45); fr(h[1], h[2], 0.17, 0.022, C3(40, 30, 26), -45)
	end
	local red = fr(0.04, 0.58, 0, 0.055, C3(226, 20, 30), -9); red.AnchorPoint = Vector2.new(0, 0.5); red.ZIndex = 3
	if S_ then fx(S_, t, function() TS:Create(red, TweenInfo.new(0.9), {Size = UDim2.fromScale(0.93, 0.055)}):Play() end) else red.Size = UDim2.fromScale(0.93, 0.055) end
	return p
end
local function booth(pos, face)   -- ticket booth: counter, striped roof, TICKETS board; face = direction its window looks
	local cf = CFrame.lookAt(pos, pos + face)
	part("Booth", V3(3.4, 5.6, 3.0), cf * CFrame.new(0, 2.8, 0), C3(196, 40, 48), Enum.Material.WoodPlanks)
	part("BoothWin", V3(2.4, 1.9, 0.1), cf * CFrame.new(0, 3.5, -1.55), C3(255, 214, 140), Enum.Material.Neon)
	part("BoothSill", V3(3.0, 0.25, 0.6), cf * CFrame.new(0, 2.4, -1.7), C3(250, 246, 238))
	for i = 0, 5 do part("BoothRoof", V3(0.7, 0.7, 3.8), cf * CFrame.new(-1.75 + i * 0.7, 6.0, 0), i % 2 == 0 and C3(250, 246, 238) or C3(214, 40, 48), Enum.Material.Fabric) end
	local s = part("BoothSign", V3(3.2, 1.0, 0.15), cf * CFrame.new(0, 7.0, -1.2), C3(40, 40, 70))
	label(s, "TICKETS", C3(255, 224, 120), Enum.NormalId.Front, 80)
end
local function rope(a, b)
	for _, p in ipairs({a, b}) do part("RopePost", V3(0.4, 4.6, 0.4), CFrame.new(p + V3(0, 2.3, 0)), C3(222, 180, 70), Enum.Material.Metal) end
	part("Rope", V3(0.3, 0.3, (b - a).Magnitude), CFrame.lookAt((a + b) / 2 + V3(0, 4.3, 0), b + V3(0, 4.3, 0)), C3(200, 20, 36), Enum.Material.Fabric)
end
local function splash(pos)
	for i = 1, 16 do
		local d = part("Drop", V3(0.4, 0.4, 0.4), CFrame.new(pos), C3(170, 220, 255), Enum.Material.Neon, Enum.PartType.Ball)
		local a = i * 0.4
		TS:Create(d, TweenInfo.new(0.55, Enum.EasingStyle.Quad), {Position = pos + V3(math.cos(a) * 2.6, 1.2 + (i % 4) * 0.7, math.sin(a) * 2.6), Transparency = 1}):Play()
	end
end
local function counterSign(pos, face, str)   -- a number board in the yard (the count is a world object)
	local cf = CFrame.lookAt(pos, pos + face)
	part("CPost", V3(0.35, 4.6, 0.35), cf * CFrame.new(0, 2.3, 0.2), C3(70, 74, 86), Enum.Material.Metal)
	local p = part("CPlate", V3(3.2, 2.4, 0.2), cf * CFrame.new(0, 5.4, 0), C3(30, 110, 70))
	return label(p, str, C3(250, 246, 238), Enum.NormalId.Front, 80)
end

---------------------------------------------------------------------------------------------------------- stages
-- street. o.n = streets the house is away (nil = 3), o.x = facade x override, o.at = {name = {x, z, lx, lz}}, o.mom = false hides Mom,
-- o.man = {x, z, lx, lz, spread}, o.hidden = no house, o.faces
local function street(K, o)
	sunOff(); hideNames(); stopSlide(); K.clearFX()
	local x = o.x or SC.D(o.n or 3)
	for _, d in ipairs(home():GetChildren()) do if d.Name == "HomeDoor" or d.Name == "HomeDoorWin" or d.Name == "HomeDoorPanel" or d.Name == "HomeKnob" then d.Transparency = 0 end end
	homeAt(x); SC.hide(o.hidden == true); SC.count(o.n or 3); SC.clock(o.clock or "6:05")
	local names = {}
	for n in pairs(o.at or {}) do names[#names + 1] = n end
	local momOn = o.mom ~= false and not o.hidden and not (o.at and o.at.Mom)
	if momOn then names[#names + 1] = "Mom" end
	if o.man then names[#names + 1] = MAN end
	K.only(table.unpack(names))
	if momOn then mom(K); spot(K, "Mom", W(porchX(x), GY, o.momz or -1), W(porchX(x) - 30, GY, o.momz or -1)); K.face("Mom", o.momface or "grin", 0) end
	for n, p in pairs(o.at or {}) do if n == "Mom" then mom(K) end; spot(K, n, R(p[1], p[2]), R(p[3], p[4])) end
	if o.man then man(K, R(o.man[1], o.man[2]), R(o.man[3], o.man[4]), o.man[5]) end
	for n, f in pairs(o.faces or {}) do K.face(n, f, 0) end
	mark("FM_Home", W(x, 8, 0))
end
local function elsewhere(K, o, R_)   -- other sets: o.at = {name = {x, z, lx, lz}} in that set's coords
	sunOff(); hideNames(); stopSlide(); K.clearFX()
	local names = {}
	for n in pairs(o.at) do names[#names + 1] = n end
	if o.man then names[#names + 1] = MAN end
	K.only(table.unpack(names))
	for n, p in pairs(o.at) do spot(K, n, R_(p[1], p[2]), R_(p[3], p[4])) end
	if o.man then man(K, R_(o.man[1], o.man[2]), R_(o.man[3], o.man[4]), o.man[5]) end
	for n, f in pairs(o.faces or {}) do K.face(n, f, 0) end
end
local function fair(K)
	local w = workspace.Set.CR.World
	for _, n in ipairs({"Sign", "Clock", "Crowd", "Bench", "Lever"}) do
		local m = w:FindFirstChild(n)
		for _, d in ipairs(m and m:GetDescendants() or {}) do
			if d:IsA("BasePart") then d.Transparency = 1; d.CanQuery = false; d.CanCollide = false; d.CastShadow = false elseif d:IsA("SurfaceGui") or d:IsA("Light") then d.Enabled = false end
		end
	end
end

---------------------------------------------------------------------------------------------------------- camera helpers
local function X(t, extra) for k, v in pairs(extra or {}) do t[k] = v end return t end
local function med(a, yaw, e) return X({frame = "medium", actor = a, angle = yaw or 0}, e) end
local function close(a, yaw, e) return X({frame = "close", actor = a, angle = yaw or 0, dist = 0.75}, e) end
local function react(a, yaw, e) return X({frame = "close", actor = a, angle = yaw or 0, react = true}, e) end
-- hand key: subject (actor name, {actors} or "FM_*" focus), camera a -> look l (world), fov; pushes 8% toward the look point
local function key(subj, a, l, fov, push)
	local k = {{0, a, l, fov}, {1, a:Lerp(l, push or 0.08), l, fov}, linear = true, trust = true}
	if type(subj) == "table" then k.actors = subj elseif subj:sub(1, 3) == "FM_" then k.focus = subj else k.actor = subj end
	return k
end
local function k(subj, a, l, fov, push) return key(subj, W(a[1], a[2], a[3]), W(l[1], l[2], l[3]), fov, push) end   -- SC local
local function ks(subj, a, l, fov, R_) return key(subj, R_(a[1], a[3]) + V3(0, a[2] - GY, 0), R_(l[1], l[3]) + V3(0, l[2] - GY, 0), fov) end
-- the view down the road to the house at n streets (the story's counter shot)
local function road(n, o)
	o = o or {}
	local x = SC.D(n)
	return k(o.subj or "FM_Home", {x - (o.back or 34), o.y or 8, o.z or -3}, {x + 2, o.ly or 7.5, 0}, o.fov or 44, o.push or 0.1)
end
local CLOCK = {SQ - 8, 22.9, 23.8}
local function clockKey(i)
	if i == 1 then return k("FM_Home", {SQ - 8, 20, 2}, CLOCK, 24)
	elseif i == 2 then return k("FM_Home", {SQ - 20, 10, 6}, CLOCK, 30)
	else return k("FM_Home", {SQ - 8, 18, 12}, {SQ - 8, 21.2, 23.8}, 24, 0.18) end
end
local function counter(i)   -- the street sign "HOME n STREETS"
	if i == 2 then return k("FM_Home", {-1, 7.4, -13}, {8.8, 7.7, -8.6}, 22) end
	return k("FM_Home", {-4.5, 7.2, -8}, {8.8, 7.7, -8.6}, 20)
end

--<TIMING>
local CUE = {
}
local TALK = {
	[3] = {{"Mom", 1.86, 0.57, "bv3_1"}},
	[6] = {{"Sam", 0.08, 0.42, "bv6_1"}},
	[7] = {{"Leo", 0.03, 0.61, "bv7_1"}, {"Leo", 2.48, 0.61, "bv7_2"}},
	[12] = {{"Coach", -0.01, 0.72, "bv12_1"}, {"Coach", 2.99, 1.12, "bv12_2"}},
	[15] = {{"Sam", 0.08, 1.06, "bv15_1"}, {"Coach", 1.64, 0.79, "bv15_2"}, {"Coach", 2.84, 0.98, "bv15_3"}},
	[17] = {{"Coach", 2.42, 1.76, "bv17_1"}},
	[21] = {{"Sam", 0.05, 1.00, "bv21_1"}, {"Leo", 2.49, 0.92, "bv21_2"}},
	[25] = {{"Coach", 0.09, 0.80, "bv25_1"}, {"Coach", 1.69, 1.48, "bv25_2"}},
	[30] = {{"Coach", -0.00, 1.41, "bv30_1"}},
	[33] = {{"Mom", 0.98, 0.93, "bv33_1"}},
	[35] = {{"Sam", 0.18, 0.25, "bv35_1"}, {"Sam", 2.25, 0.81, "bv35_2"}},
}
--</TIMING>

local SPEC = {SET_KEEP = {"SC", "SL", "CR", "Yard"}}
local function line(n, setup, run, look, beats) SPEC[n] = {setup = setup, run = run, beats = beats, look = look or "golden"} end
local function nop() end

---------------------------------------------------------------------------------------------------------- 1-9: the first shortcuts
line(1, function(K)
	street(K, {n = 2, at = {Sam = {1.5, -1.3, -20, -2.6}}, faces = {Sam = "shocked"}})
	SC.count(3)
	ruleSign(); hedge(0.4, -1.2, 5)
	local m = K.actor("Sam"); m:PivotTo(m:GetPivot() + V3(0, 2.2, 0))
	K.pose("Sam", "stompA", 0)
end, function(K, S_)
	arc(K, S_, 0.02, "Sam", R(-2.4, -1.5), 0.7, 0.5)
	fx(S_, 0.55, function() K.face("Sam", "scared", 0.1) end)   -- no head turn: the face stays to the camera
	slideTo(K, S_, 0.5, SC.D(3), 0.9, {"Mom"}, 3)
	fx(S_, S_.beat(3) - 0.05, function() K.pose("Sam", nil, 0.15); K.face("Sam", "scared", 0.1) end)
end, "golden", {
	k("Sam", {-11, 5.0, -3.4}, {1, 8.6, -1.0}, 48),
	k("Mom", {-5, 8.4, -4}, {SC.D(3), 6.5, 0}, 30),
	close("Sam", 25),
	k("Sam", {-7, 3.6, -9}, {0, 5.6, -1}, 48),
})
line(2, function(K)
	street(K, {n = 3, at = {Sam = {-2, -2, -12, -6}}, faces = {Sam = "worried"}, clock = "6:05"})
end, function(K, S_)
	cue(K, S_, "Sam", 0.05, nil, "scared")
end, "golden", {
	med("Sam", -35),
	clockKey(1),
	road(3, {subj = "Mom", back = 24, y = 5.5, fov = 36}),
	react("Sam", -20),
})
line(3, function(K)
	street(K, {n = 3, at = {Sam = {-1, -1, 30, -1}}, faces = {Sam = "worried", Mom = "grin"}})
	K.pose("Mom", "handup", 0)
end, function(K, S_)
	for i = 1, 7 do
		fx(S_, i * 0.55, function() K.pose("Mom", i % 2 == 1 and "holdup" or "handup", 0.22) end)
	end
end, "golden", {
	road(3, {subj = "Mom", back = 26, y = 6, fov = 40}),
	close("Mom", 15),
	k("Mom", {SC.D(3) - 14, 3, -9}, {SC.D(3) - 3, 5.6, -1}, 36),
	react("Sam", 15),
	k("Sam", {-8, 7.6, -4}, {SC.D(3), 6, 0}, 34),
})
line(4, function(K)
	street(K, {n = 3, at = {Sam = {-6, 7, -6, 30}}, faces = {Sam = "worried"}})
end, function(K, S_)
	cue(K, S_, "Sam", 0.05, nil, "determined")
	go(K, S_, S_.beat(2) - 0.1, "Sam", R(-6, 22), 8)
	slide(K, S_, S_.ev("slid4"), 4, {"Mom"})
end, "golden", {
	med("Sam", -35),
	k("Sam", {-15, 7.5, 3}, {-6, 3.8, 15}, 48),
	k("Sam", {2.5, 5.5, 9}, {-6, 4, 18}, 46),
	road(3, {back = 30}),
	counter(1),
})
line(5, function(K)
	street(K, {n = 4, at = {Leo = {6, -12, 4, -22}}, faces = {Leo = "grin"}})
	K.pose("Leo", "kneel", 0)
	snail(CFrame.lookAt(R(5.2, -14.3), R(8, -14.3)))
	mark("FM_Snail", W(5.2, GY + 0.45, -14.3))
end, nop, "golden", {
	k("Leo", {0, 4.6, -19.5}, {6, 3.2, -12.4}, 46),
	med("Leo", -30),
	close("Leo", 20),
	k("FM_Snail", {2.8, 2.6, -17.2}, {5.2, 1.35, -14.3}, 26, 0.14),
})
line(6, function(K)
	street(K, {n = 4, at = {Sam = {18, 8, 12, -8}, Leo = {6, -12, 18, 8}}, faces = {Sam = "scared", Leo = "grin"}})
	K.pose("Leo", "kneel", 0)
	snail(CFrame.lookAt(R(5.2, -14.3), R(8, -14.3)))
end, function(K, S_)
	cue(K, S_, "Sam", S_.beat(2) - 0.1, nil, "determined")
	arc(K, S_, S_.ev("hop6"), "Sam", R(18, 19), 3.6, 0.8)
	slide(K, S_, S_.ev("slid6"), 5, {"Mom"})
end, "golden", {
	react("Sam", 15),
	k("Sam", {9, 5.5, 0}, {18, 4.6, 8}, 48),
	k("Sam", {5, 8, 14.5}, {18, 5, 16}, 60),
	road(4, {back = 32, z = 3}),
	counter(2),
})
line(7, function(K)
	street(K, {n = 5, at = {Leo = {8, -12, 20, -12}}, faces = {Leo = "grin"}})
	mark("FM_Puddle", W(14, GY + 0.2, -12))
end, function(K, S_)
	path(K, S_, S_.beat(2) - 0.2, "Leo", {R(11, -8.4), R(14, -7.6), R(17, -8.6), R(20, -12)}, 4.2, R(8, -12))
end, "golden", {
	k("Leo", {14, 5, -5}, {8.5, 3.8, -12}, 46),
	k("Leo", {5, 8, 3}, {11, 2.4, -9}, 48),
	k("Leo", {20, 8, 2}, {13, 2.4, -9}, 48),
	med("Leo", -15),
})
line(8, function(K)
	elsewhere(K, {at = {Sam = {5.5, 2, 4, 20}}, faces = {Sam = "determined"}}, SLM.R)
	homeAt(SC.D(5)); SC.hide(false); SC.count(5); mark("FM_Home", W(SC.D(5), 8, 0))
	K.pose("Sam", "headdown", 0)
	local board = workspace.Set.SL:FindFirstChild("RideBoard", true)
	for _, d in ipairs(board and board:GetDescendants() or {}) do if d:IsA("BasePart") then d.Transparency = 1; d.CanQuery = false elseif d:IsA("SurfaceGui") then d.Enabled = false end end
end, function(K, S_)
	path(K, S_, 0.05, "Sam", {SLM.R(3.5, 16)}, 7, SLM.R(5.5, 2))
	fx(S_, S_.beat(3) - 0.15, function() K.pose("Sam", nil, 0.1); rootOf("Sam").Anchored = true; spot(K, "Sam", SLM.R(-5.5, 6.5), SLM.R(-30, 6.5)) end)
	arc(K, S_, S_.beat(3), "Sam", SLM.R(-18.5, 6.5), 2.8, 0.85)
	fx(S_, S_.beat(4) - 0.05, function() mom(K); spot(K, "Mom", W(porchX(SC.D(5)), GY, -1), W(0, GY, -1)) end)
	slideTo(K, S_, S_.beat(4) + 0.15, SC.D(7), 0.7, {"Mom"}, 7)
end, "golden", {
	ks("Sam", {-4, 5, -3}, {5, 4, 8}, 46, SLM.R),
	ks("Sam", {-9, 5, 17}, {3.5, 3.8, 15}, 54, SLM.R),
	ks("Sam", {-12, 5.6, -13}, {-12, 5.4, 6.5}, 58, SLM.R),
	road(5, {back = 36, y = 10}),
})
line(9, function(K)
	street(K, {n = 7, at = {Sam = {10, -2, -20, -2}}, faces = {Sam = "worried"}})
end, function(K, S_)
	cue(K, S_, "Sam", S_.beat(2) - 0.4, nil, "scared", "lookback")
end, "golden", {
	k("FM_Home", {20, 12, -4}, {SC.D(7) + 4, 13, 0}, 26, 0.22),
	close("Sam", 30),
})

---------------------------------------------------------------------------------------------------------- 10-15: the Surveyor
line(10, function(K)
	street(K, {n = 7, at = {Sam = {15, -3, 30, 8}}, man = {30, 15.5, 30, -10}, faces = {Sam = "scared", Coach = "creepy"}})
end, function(K, S_)
	manWalk(S_, 0.15, R(30, 14.5), R(30, -0.5), 2.2, R(18, -3), 4.2)
end, "sunset", {
	k(MAN, {16, 3, -7}, {30, 6.4, 6}, 54),
	k(MAN, {22, 2.2, -6}, {30, 4, 2}, 50),
	k(MAN, {21, 4, -6}, {30, 11, 0}, 40),
	k(MAN, {14, 7, -5}, {30, 6.2, -0.5}, 46),
})
line(11, function(K)
	street(K, {n = 7, at = {Sam = {15, -3, 26, 0}}, man = {26, 0, 15, -3}, faces = {Sam = "scared", Coach = "grin"}})
	mark("FM_Belt", W(25.3, 7.5, -0.2))
end, function(K, S_)
	cue(K, S_, MAN, 0.15, nil, nil, "clutch")
	fx(S_, S_.beat(3) - 0.05, function()
		K.pose(MAN, "carry", 0.2)
		local c = rootOf(MAN).CFrame
		map(c * CFrame.new(0, 0.2, -2.1), nil)
		mark("FM_Map", (c * CFrame.new(0, 0.2, -2.1)).Position)
	end)
end, "sunset", {
	med(MAN, 20),
	k(MAN, {19, 7, -2.6}, {26, 7.7, -0.2}, 30),
	k(MAN, {17, 8.5, -6}, {26, 9, 0}, 40),
	k(MAN, {20, 10, -4}, {25, 8.6, -0.8}, 30),
	react("Sam", -20),
})
local function flatMap(x, z, S_, t) return map(CFrame.new(W(x, GY + 0.12, z)) * CFrame.Angles(math.rad(90), math.rad(90), 0), S_, t) end
line(12, function(K)
	street(K, {n = 7, at = {Sam = {15, -2, 26, 0}}, man = {26, 0, 15, -2}, faces = {Sam = "worried", Coach = "grin"}})
	mark("FM_Road", W(20.5, GY + 0.2, -1))
end, function(K, S_)
	fx(S_, S_.beat(3) - 0.1, function()
		local p = flatMap(20.5, -1); local full = p.Size
		p.Size = V3(0.2, full.Y, full.Z); TS:Create(p, TweenInfo.new(0.5), {Size = full * 1.5}):Play()
	end)
	cue(K, S_, MAN, S_.beat(4) - 0.1, nil, "creepy", "reach")
end, "sunset", {
	close(MAN, 20),
	react("Sam", 25),
	k("FM_Road", {15.5, 7, -4}, {20.5, 1, -1}, 48),
	k(MAN, {13, 5, -6}, {26, 8, 0}, 46),
	close(MAN, -15),
})
line(13, function(K)
	elsewhere(K, {at = {Sam = {SQ + 3, -3, SQ - 4, -3}}, man = {SQ - 4, -3, SQ + 3, -3}, faces = {Sam = "worried", Coach = "grin"}}, R)
	SC.count(7)
	K.pose(MAN, "carry", 0)
	local at = CFrame.lookAt(W(SQ - 2.0, 7.6, -3), W(SQ + 3, 8.2, -9))
	map(at, nil).Name = "HeldMap"
	mark("FM_Map", at.Position)
end, function(K, S_)
	local red = workspace.FX:FindFirstChild("HeldMap")
	if red then local f = red:FindFirstChildOfClass("SurfaceGui"):GetChildren(); local line_ = f[#f]; line_.Size = UDim2.fromScale(0, 0.055)
		fx(S_, 0.2, function() TS:Create(line_, TweenInfo.new(1.2), {Size = UDim2.fromScale(0.93, 0.055)}):Play() end) end
	cue(K, S_, "Sam", S_.beat(3) - 0.1, nil, "determined", "grab")
	fx(S_, S_.beat(4) - 0.1, function() K.pose("Sam", nil, 0.1) end)
	go(K, S_, S_.beat(4) - 0.1, "Sam", R(SQ - 1, 14), 12)
end, "sunset", {
	k("FM_Map", {SQ + 0.4, 8.1, -6.4}, {SQ - 2.0, 7.6, -3}, 36),
	k(MAN, {SQ + 6, 7, -12}, {SQ - 2.5, 7.5, -3}, 46),
	react("Sam", -25),
	k("Sam", {SQ + 10, 6, -9}, {SQ + 1, 4, 2}, 48),
})
line(14, function(K)
	elsewhere(K, {at = {Sam = {SQ - 6.5, 6, SQ + 6, 6}}, faces = {Sam = "determined"}}, R)
	homeAt(SC.D(7)); SC.hide(false); SC.count(7)
	mom(K); spot(K, "Mom", W(porchX(SC.D(7)), GY, -1), W(0, GY, -1)); K.face("Mom", "worried", 0)
	mark("FM_Home", W(SC.D(7), 8, 0))
end, function(K, S_)
	arc(K, S_, 0.05, "Sam", R(SQ + 6.5, 6), 3.6, 0.9)
	fx(S_, 0.45, function() splash(W(SQ, GY + 1.4, 6)) end)
	fx(S_, S_.beat(2) - 0.05, function() spot(K, "Sam", R(SQ + 11, -6), R(SQ + 11, 8)) end)
	arc(K, S_, S_.beat(2) + 0.1, "Sam", R(SQ + 11, 3.5), 2.4, 0.55)
	fx(S_, S_.beat(3) - 0.05, function() spot(K, "Sam", R(SQ, -15), R(SQ, 0)) end)
	go(K, S_, S_.beat(3) + 0.15, "Sam", R(SQ, -2), 9)
	slide(K, S_, S_.ev("eight14"), 8, {"Mom"}, 0.35)
	slide(K, S_, S_.ev("nine14"), 9, {"Mom"}, 0.35)
	slide(K, S_, S_.ev("ten14"), 10, {"Mom"}, 0.35)
end, "sunset", {
	k("Sam", {SQ - 2, 6.5, -8}, {SQ, 4.4, 6}, 48),
	k("Sam", {SQ - 1, 6, -7}, {SQ + 11, 4.4, -1}, 56),
	k("Sam", {SQ + 0.4, 5, 3}, {SQ, 3.6, -12}, 50),
	k("Sam", {SQ + 8, 7, 5}, {SQ, 3.2, -6}, 54),
	road(7, {back = 40, y = 10}),
})
line(15, function(K)
	elsewhere(K, {at = {Sam = {SQ + 5, -5, SQ - 3, -3}}, man = {SQ - 4, -3, SQ + 5, -5}, faces = {Sam = "angry", Coach = "grin"}}, R)
end, function(K, S_)
	cue(K, S_, "Sam", 0.05, nil, "angry", "reach")
	cue(K, S_, MAN, S_.beat(3) - 0.1, nil, "creepy")
end, "sunset", {
	react("Sam", 15),
	med("Sam", -30),
	close(MAN, 20),
	react(MAN, -10),
})

---------------------------------------------------------------------------------------------------------- 16-23: the fairground and the curb
line(16, function(K)
	street(K, {n = 10, at = {Sam = {8, -2, 40, -2}}, faces = {Sam = "scared", Mom = "worried"}, clock = "6:40"})
end, function(K, S_)
	K.pose("Mom", "handup", 0.3)
end, "sunset", {
	clockKey(2),
	k("Sam", {1, 7.4, -3.5}, {40, 6.5, 0}, 40),
	k("Mom", {SC.D(10) - 105, 11, -3}, {SC.D(10), 6.5, 0}, 18, 0.15),
})
local CRR = CRM.R
line(17, function(K)
	elsewhere(K, {at = {Sam = {6, -47, -3, -47}}, man = {-3.5, -47, 6, -47}, faces = {Sam = "worried", Coach = "grin"}}, CRR)
	fair(K)
	local at = CFrame.lookAt(CRR(-1.4, -47) + V3(0, 6.8, 0), CRR(4, -53) + V3(0, 7.2, 0))
	map(at, nil); mark("FM_Map", at.Position)
	K.pose(MAN, "carry", 0)
end, function(K, S_)
	cue(K, S_, MAN, S_.beat(4) - 0.1, nil, "creepy", "reach")
end, "sunset", {
	ks(MAN, {3, 7, -61}, {-3, 7.5, -47}, 46, CRR),
	ks("FM_Map", {1.4, 8, -50.6}, {-1.4, 7.7, -47}, 38, CRR),
	close(MAN, 20),
	ks({"Sam", MAN}, {1, 6, -64}, {1, 6.5, -47}, 60, CRR),
})
local function fairCorner(K)   -- SC: booth + ticket rope beside the curb, across from Leo's blue door
	booth(R(50, -6.6), V3(-0.4, 0, -1).Unit)
	rope(R(44, -8), R(44, -14))
	mark("FM_Booth", W(50, 4, -6.6))
end
line(18, function(K)
	street(K, {x = SC.D(10), n = 10, at = {Sam = {39, -11, 60, -11}}, faces = {Sam = "scared"}})
	fairCorner(K); fair(K)
	K.pose("Sam", "headdown", 0)
end, function(K, S_)
	go(K, S_, S_.ev("duck18") - 0.35, "Sam", R(50, -11), 7)
	fx(S_, S_.beat(4) - 0.1, function()
		K.pose("Sam", nil, 0.1)
		spot(K, "Sam", CRR(-14, -46), CRR(20, -46)); K.face("Sam", "determined", 0)
		rootOf("Sam").Anchored = false
		K.walk("Sam", CRR(14, -46), 11)
	end)
	slide(K, S_, S_.ev("eleven18"), 11, {"Mom"}, 0.5)
	fx(S_, S_.ev("twelve18"), function() stopSlide(); SC.hide(true); SC.count(12); K.offstage("Mom") end)
end, "sunset", {
	close("Sam", 25),
	k("Sam", {33, 6, -17}, {44, 4.4, -11}, 46),
	k("Sam", {47, 5, -19}, {46.5, 3.6, -11}, 48),
	ks("Sam", {-8, 5.5, -62}, {-9, 4.4, -46}, 50, CRR),
	ks("Sam", {20, 8, -60}, {2, 5, -44}, 50, CRR),
	road(10, {back = 40, y = 10}),
})
local function curb(K, o)   -- Sam sits on the curb at the fair corner, facing the road
	street(K, {n = 12, hidden = o.hidden ~= false, at = o.at, faces = o.faces, clock = o.clock})
	fairCorner(K)
	K.sit("Sam", W(40, 0.9, -10.1), W(40, 0.9, 20))
end
line(19, function(K)
	curb(K, {at = {Sam = {40, -10.1, 40, 20}}, faces = {Sam = "cry"}, clock = "6:52"})
end, function(K, S_)
	cue(K, S_, "Sam", S_.beat(2) - 0.1, nil, "cry", "headdown")
end, "sunset", {
	k("Sam", {32, 6, 2}, {40, 2.8, -10}, 46),
	react("Sam", 10),
	clockKey(3),
	road(12, {back = 190, y = 22, fov = 34}),
})
line(20, function(K)
	curb(K, {at = {Sam = {40, -10.1, 40, 20}, Leo = {27, -9, 40, -9}}, faces = {Sam = "cry", Leo = "grin"}, clock = "6:52"})
	mark("FM_LeoDoor", W(42, 4.4, 21.6))
end, function(K, S_)
	go(K, S_, 0.05, "Leo", R(36.4, -9), 3.6)
	fx(S_, S_.beat(2) - 0.15, function()
		local h = K.actor("Leo"):FindFirstChild("RightHand")
		if h then
			K.pose("Leo", "holdup", 0.2)
			task.wait(0.25)
			snail(CFrame.new(h.Position + V3(0, 0.2, 0)) * CFrame.Angles(0, math.rad(90), 0))
		end
	end)
	cue(K, S_, "Sam", S_.beat(3) - 0.1, nil, "stare", "none")
end, "sunset", {
	k("Leo", {34, 5.4, 4}, {29.5, 4, -9}, 46),
	close("Leo", 25),
	k("FM_LeoDoor", {40, 6, 1}, {42, 4.8, 22}, 34, 0.14),
	k({"Sam", "Leo"}, {41, 5.5, 3.5}, {37.4, 3.4, -9.6}, 56),
})
local function pair(K, faces)
	curb(K, {at = {Sam = {40, -10.1, 40, 20}, Leo = {35.6, -9.4, 40, 4}}, faces = faces, clock = "6:52"})
	snail(CFrame.new(W(37.4, 3.6, -8.2)) * CFrame.Angles(0, math.rad(90), 0))
end
line(21, function(K)
	pair(K, {Sam = "worried", Leo = "grin"})
end, function(K, S_)
	cue(K, S_, "Leo", S_.beat(3) - 0.1, "disagree", "neutral")
	cue(K, S_, "Leo", S_.beat(4) - 0.1, nil, "grin")
end, "sunset", {
	close("Sam", 25),
	k({"Sam", "Leo"}, {37, 5.4, 3.5}, {37.8, 3.6, -9.6}, 49),
	med("Leo", -15),
	close("Leo", 25),
})
line(22, function(K)
	curb(K, {at = {Sam = {40, -10.1, 40, 20}}, faces = {Sam = "stare"}, clock = "6:53"})
	-- memory: Mom on the porch the way she waves every morning
	homeAt(SC.D(2)); SC.hide(false)
	mom(K); spot(K, "Mom", W(porchX(SC.D(2)), GY, -1), W(0, GY, -1)); K.face("Mom", "grin", 0); K.pose("Mom", "handup", 0)
end, function(K, S_)
	for i = 1, 5 do fx(S_, S_.beat(2) + i * 0.4, function() K.pose("Mom", i % 2 == 1 and "holdup" or "handup", 0.2) end) end
	cue(K, S_, "Sam", S_.beat(4) - 0.1, nil, "shocked")
	cue(K, S_, "Sam", S_.beat(5) - 0.1, nil, "determined")
end, "sunset", {
	med("Sam", 25),
	road(2, {subj = "Mom", back = 20, y = 5.5, fov = 36}),
	med("Mom", 28),
	react("Sam", 10),
	close("Sam", -25),
})
line(23, function(K)
	street(K, {n = 12, hidden = true, at = {Sam = {40, -8, 20, -4}}, faces = {Sam = "determined"}})
	fairCorner(K)
end, function(K, S_)
	cue(K, S_, "Sam", S_.beat(4) - 0.1, nil, "determined", "reach")
	fx(S_, S_.beat(4) + 0.7, function() K.pose("Sam", nil, 0.15); K.turn("Sam", R(50, -6.6)); K.face("Sam", "determined", 0.1) end)
end, "sunset", {
	close("Sam", 25),
	road(12, {back = 190, y = 24, fov = 34}),
	med("Sam", -30),
	k("Sam", {30, 6.4, -12}, {44, 4.6, -7}, 46),
})

---------------------------------------------------------------------------------------------------------- 24-28: the long way
line(24, function(K)
	street(K, {n = 12, hidden = true, at = {Sam = {46, -8, 52, -6}}, faces = {Sam = "determined"}})
	fairCorner(K)
end, function(K, S_)
	-- a full loop round the booth (x 50, z -6.6)
	path(K, S_, S_.beat(2) - 0.3, "Sam", {R(47, -1.6), R(53, -1.8), R(54.5, -7), R(52, -11.6), R(46, -10), R(45.4, -6)}, 7.5, R(46, -8))
	fx(S_, S_.ev("groan24"), function()
		homeAt(SC.D(12)); SC.hide(false); mom(K); spot(K, "Mom", W(porchX(SC.D(12)), GY, -1), W(0, GY, -1)); K.face("Mom", "shocked", 0)
	end)
	slideTo(K, S_, S_.ev("groan24") + 0.1, SC.D(11), 0.9, {"Mom"}, 11)
	fx(S_, S_.beat(6) - 0.1, function() local r = rootOf("Sam"); r.Anchored = true; K.stopWalk(K.actor("Sam")); K.turn("Sam", R(30, -12)); K.face("Sam", "grin", 0.1) end)
end, "sunset", {
	k("Sam", {47.5, 5.6, -17}, {46.4, 4.2, -8}, 40),
	k("Sam", {33, 22, -16}, {50, 2.5, -6}, 46),
	k("Sam", {64, 19, -24}, {50, 2.5, -6}, 46),
	road(11, {back = 120, y = 18, fov = 30, push = 0.15}),
	k("FM_Home", {120, 14, -3}, {SC.D(11) + 5, 16, 0}, 22, 0.2),
	react("Sam", 15),
})
line(25, function(K)
	street(K, {n = 11, at = {Sam = {46, -5, 36, -1}}, man = {36, -1, 46, -5}, faces = {Sam = "determined", Coach = "angry", Mom = "worried"}})
	fairCorner(K)
end, function(K, S_)
	cue(K, S_, MAN, 0.05, nil, "angry", "reach")
end, "sunset", {
	react(MAN, 10),
	k(MAN, {47, 5, -9}, {36, 9, -1}, 44),
	close("Sam", -25),
	close(MAN, 30),
})
line(26, function(K)
	elsewhere(K, {at = {Sam = {SQ - 6, 1, SQ + 5, 1}}, faces = {Sam = "determined"}}, R)
	homeAt(SC.D(11)); SC.hide(false); SC.count(11)
	mom(K); spot(K, "Mom", W(porchX(SC.D(11)), GY, -1), W(0, GY, -1)); K.face("Mom", "worried", 0)
	mark("FM_Home", W(SC.D(11), 8, 0))
end, function(K, S_)
	path(K, S_, 0.05, "Sam", {R(SQ - 4, 1.6), R(SQ, 0.8), R(SQ + 4.6, 3), R(SQ + 5, 7), R(SQ + 3, 11)}, 7, R(SQ - 6, 1))
	fx(S_, S_.beat(3) - 0.05, function() spot(K, "Sam", R(SQ - 14.5, -3.4), R(SQ - 8, -3.4)); rootOf("Sam").Anchored = false end)
	path(K, S_, S_.beat(3), "Sam", {R(SQ - 11, -3.6), R(SQ - 8, -1)}, 7, R(SQ - 14.5, -3.4))
	fx(S_, S_.beat(4) - 0.05, function() spot(K, "Sam", R(SQ + 7, -3.2), R(SQ + 16, -3.2)) end)
	path(K, S_, S_.beat(4), "Sam", {R(SQ + 11, -3.8), R(SQ + 15, -2)}, 7, R(SQ + 7, -3.2))
	slide(K, S_, S_.ev("ten26"), 10, {"Mom"}, 0.3)
	slide(K, S_, S_.ev("nine26"), 9, {"Mom"}, 0.4)
	slide(K, S_, S_.ev("eight26"), 8, {"Mom"}, 0.4)
end, "sunset", {
	med("Sam", 25),
	k("Sam", {SQ - 9, 11, -9}, {SQ - 2.5, 2.4, 4}, 50),
	k("Sam", {SQ - 11, 6.4, -18}, {SQ - 11, 3.8, -2}, 48),
	k("Sam", {SQ + 11, 6.4, -18}, {SQ + 11, 3.8, -2}, 48),
	road(8, {subj = "Mom", back = 40, y = 9}),
})
local YR = YDM.R
local function yardProps()
	-- lamppost, hopscotch, bike rack, hydrant, trash can
	part("LampPole", V3(0.5, 10, 0.5), CFrame.new(YR(6, -6) + V3(0, 5, 0)), C3(46, 46, 56), Enum.Material.Metal)
	part("LampBulb", V3(1.4, 1.4, 1.4), CFrame.new(YR(6, -6) + V3(0, 10.4, 0)), C3(255, 236, 170), Enum.Material.Neon, Enum.PartType.Ball)
	for i = 0, 6 do
		local both = i == 2 or i == 5
		for _, dx in ipairs(both and {-1.1, 1.1} or {0}) do
			local p = part("Hop", V3(2.0, 0.06, 1.6), CFrame.new(YR(-10 + dx, -9 + i * 1.7) + V3(0, 0.1, 0)), i % 2 == 0 and C3(250, 220, 90) or C3(120, 200, 240))
			label(p, tostring(i + 1), C3(40, 40, 50), Enum.NormalId.Top, 40)
		end
	end
	for i = 0, 5 do part("RackBar", V3(0.2, 2.4, 0.2), CFrame.new(YR(-2 + i * 1.0, -8) + V3(0, 1.2, 0)), C3(120, 124, 132), Enum.Material.Metal) end
	part("RackTop", V3(5.4, 0.2, 0.2), CFrame.new(YR(0.5, -8) + V3(0, 2.4, 0)), C3(120, 124, 132), Enum.Material.Metal)
	part("Hydrant", V3(2.4, 1.1, 1.1), CFrame.new(YR(11, -7) + V3(0, 1.2, 0)) * CFrame.Angles(0, 0, math.rad(90)), C3(224, 44, 36), nil, Enum.PartType.Cylinder)
	part("HydrantCap", V3(1.2, 1.2, 1.2), CFrame.new(YR(11, -7) + V3(0, 2.5, 0)), C3(224, 44, 36), nil, Enum.PartType.Ball)
	part("HydrantArm", V3(1.8, 0.5, 0.5), CFrame.new(YR(11, -7) + V3(0, 1.5, 0)), C3(240, 200, 60), nil, Enum.PartType.Cylinder)
	part("Can", V3(2.8, 1.9, 1.9), CFrame.new(YR(16, -5) + V3(0, 1.4, 0)) * CFrame.Angles(0, 0, math.rad(90)), C3(110, 120, 128), Enum.Material.CorrodedMetal, Enum.PartType.Cylinder)
	part("CanLid", V3(0.25, 2.1, 2.1), CFrame.new(YR(16, -5) + V3(0, 2.95, 0)) * CFrame.Angles(0, 0, math.rad(90)), C3(150, 156, 164), Enum.Material.Metal, Enum.PartType.Cylinder)
end
local function yard(K, sam, leo, faces, n)
	elsewhere(K, {at = {Sam = sam, Leo = leo}, faces = faces}, YR)
	yardProps()
	homeAt(SC.D(n)); SC.hide(false); SC.count(n)
	mom(K); spot(K, "Mom", W(porchX(SC.D(n)), GY, -1), W(0, GY, -1)); K.face("Mom", "grin", 0)
	mark("FM_Home", W(SC.D(n), 8, 0))
end
local function ring(K, S_, name, c, r, t, from)   -- walk a loop round a thing at yard coords c
	local pts = {}
	for i = 1, 6 do local a = math.rad(from + i * 55); pts[#pts + 1] = YR(c[1] + math.cos(a) * r, c[2] + math.sin(a) * r) end
	path(K, S_, t, name, pts, 10, YR(c[1] + math.cos(math.rad(from)) * r, c[2] + math.sin(math.rad(from)) * r))
end
line(27, function(K)
	yard(K, {14, 12, 20, 4}, {17, 12, 14, 12}, {Sam = "determined", Leo = "grin"}, 8)
	K.pose("Leo", "reach", 0)
end, function(K, S_)
	fx(S_, S_.beat(3) - 0.1, function() K.pose("Leo", nil, 0.1); spot(K, "Leo", YR(13, 4), YR(20, 4)); spot(K, "Sam", YR(14.5, 8), YR(20, 4)) end)
	ring(K, S_, "Leo", {20, 4}, 7.4, S_.beat(3), 180); ring(K, S_, "Sam", {20, 4}, 7.4, S_.beat(3), 145)
	fx(S_, S_.beat(4) - 0.1, function() spot(K, "Sam", YR(-17, 10), YR(-24, 18)); spot(K, "Leo", YR(-18.5, 14), YR(-24, 18)) end)
	ring(K, S_, "Sam", {-24, 10}, 7.5, S_.beat(4), 0); ring(K, S_, "Leo", {-24, 10}, 7.5, S_.beat(4), 35)
	fx(S_, S_.beat(5) - 0.1, function() spot(K, "Sam", YR(10, -6), YR(6, -2)); spot(K, "Leo", YR(9, -9), YR(6, -2)) end)
	ring(K, S_, "Sam", {6, -6}, 4, S_.beat(5), 0); ring(K, S_, "Leo", {6, -6}, 4, S_.beat(5), 40)
	slide(K, S_, S_.ev("seven27"), 7, {"Mom"}, 0.35)
	slide(K, S_, S_.ev("six27"), 6, {"Mom"}, 0.35)
	slide(K, S_, S_.ev("five27"), 5, {"Mom"}, 0.35)
end, "dusk", {
	med("Leo", 20),
	ks({"Sam", "Leo"}, {13, 7, 22}, {15.5, 4.6, 11}, 58, YR),
	ks("Sam", {6, 9, 24}, {16, 4, 6}, 62, YR),
	ks("Sam", {-13, 8, 28}, {-23, 3.8, 11}, 60, YR),
	ks("Sam", {5, 6, 9}, {7, 4.6, -6}, 50, YR),
	road(6, {subj = "Mom", back = 36, y = 8}),
})
line(28, function(K)
	yard(K, {-13.5, -4, -10, -2}, {-6.5, -10, -10, -2}, {Sam = "determined", Leo = "grin"}, 5)
	SC.clock("6:58")
end, function(K, S_)
	path(K, S_, 0.05, "Sam", {YR(-10, -1.2), YR(-6.5, -3.5)}, 8, YR(-13.5, -4))
	fx(S_, S_.beat(2) - 0.05, function() spot(K, "Sam", YR(-4, -4.6), YR(2, -4.6)); spot(K, "Leo", YR(-5.5, -4), YR(2, -5)) end)
	path(K, S_, S_.beat(2), "Sam", {YR(0.5, -4.6), YR(4.5, -7)}, 9, YR(-4, -4.6))
	fx(S_, S_.beat(3) - 0.05, function() spot(K, "Sam", YR(8, -7), YR(11, -4)) end)
	ring(K, S_, "Sam", {11, -7}, 3, S_.beat(3), 180)
	fx(S_, S_.beat(4) - 0.05, function() spot(K, "Sam", YR(13, -5), YR(16, -2)) end)
	ring(K, S_, "Sam", {16, -5}, 3, S_.beat(4), 180)
	local t4, t1 = S_.ev("four28"), S_.ev("one28")
	for i, n in ipairs({4, 3, 2, 1}) do slide(K, S_, t4 + (t1 - t4) * (i - 1) / 3, n, {"Mom"}, 0.3) end
	fx(S_, S_.ev("ring28") - 0.1, function() SC.clock("7:00") end)
end, "dusk", {
	ks("Sam", {-3, 8.5, 9}, {-10.8, 2.4, -3.5}, 52, YR),
	ks("Sam", {1, 6.5, 9}, {-0.5, 3.6, -7}, 52, YR),
	ks("Sam", {10, 5.5, 7}, {11, 3.6, -7}, 48, YR),
	ks("Sam", {14, 6, 10}, {14.4, 3.6, -5}, 54, YR),
	road(3, {subj = "Mom", back = 30, y = 7}),
	counter(1),
	clockKey(3),
})

---------------------------------------------------------------------------------------------------------- 29-33: through or around
line(29, function(K)
	street(K, {n = 1, at = {Sam = {-6, 0, 20, 0}}, man = {9, 0, -6, 0}, faces = {Sam = "scared", Coach = "creepy", Mom = "scared"}})
end, nop, "dusk", {
	road(1, {subj = "Mom", back = 18, y = 5, z = -7, fov = 46}),
	med("Sam", 25),
	react(MAN, -10),
	k({"Sam", MAN}, {-19, 6.5, -5}, {6, 6.6, 0}, 46),
	k(MAN, {-6, 2.5, -7}, {9, 7.6, 0}, 62),
})
line(30, function(K)
	street(K, {n = 1, at = {Sam = {-6, 0, 20, 0}}, man = {9, 0, -6, 0}, faces = {Sam = "scared", Coach = "grin", Mom = "scared"}})
end, function(K, S_)
	manSpread(S_, S_.beat(3) - 0.15, R(9, 0), R(-6, 0), 1.8, 7.5, 0.6)
end, "dusk", {
	close(MAN, 15),
	k(MAN, {-4, 6.5, -4}, {9, 9.5, 0}, 44),
	k(MAN, {-3.5, 3, -1}, {9, 6.4, 0}, 64),
	k("Mom", {-3.5, 3.6, 0}, {SC.D(1), 5.4, 0}, 40, 0.14),
})
line(31, function(K)
	street(K, {n = 1, at = {Sam = {-3, -1, 20, -1}}, man = {9, 0, -6, 0, 7.5}, faces = {Sam = "determined", Coach = "creepy", Mom = "worried"}})
end, function(K, S_)
	path(K, S_, S_.beat(2) - 0.2, "Sam", {R(3, 6.6), R(9, 8.6), R(14, 6.6), R(17, 1)}, 6, R(-3, -1))
	cue(K, S_, MAN, S_.beat(4) - 0.1, nil, "angry")
	fx(S_, S_.beat(4) - 0.1, function() manPose(R(9, 0), R(14, 8), 7.5, 0) end)
end, "dusk", {
	close("Sam", 20),
	k("Sam", {-8, 13, 16}, {2.2, 3, 3}, 56),
	k("Sam", {1, 13, 22}, {5.8, 3.5, 4.5}, 58),
	react(MAN, 5),
})
line(32, function(K)
	street(K, {n = 1, at = {Sam = {17, -0.5, -10, -0.5}}, man = {6, 0, 17, -1}, faces = {Sam = "shocked", Coach = "angry", Mom = "shocked"}, clock = "7:00"})
	mark("FM_Shoes", W(17.4, GY + 0.5, -0.5))
	part("Inside", V3(0.1, 6.3, 3.3), CFrame.new(W(SC.D(1) + 0.15, GY + 4.1, 0)), C3(255, 190, 100), Enum.Material.Neon)
end, function(K, S_)
	fx(S_, 0.1, function() K.turn("Sam", R(30, -0.5)) end)
	slideTo(K, S_, S_.ev("slam32") - 0.45, 23.4, 0.45, {"Mom"}, 0)
	for _, n in ipairs({"HomeDoor", "HomeDoorWin", "HomeDoorPanel", "HomeKnob"}) do
		for _, d in ipairs(home():GetChildren()) do if d.Name == n then d.Transparency = 1 end end
	end
	fx(S_, 0, function() local p = workspace.FX:FindFirstChild("Inside"); if p then p.CFrame = CFrame.new(W(24.1, GY + 4.1, 0)) end end)
	arc(K, S_, S_.ev("fall32"), "Sam", R(21.5, -0.2), 1.6, 0.6, "flinch")
end, "dusk", {
	k("Sam", {8, 6, -8}, {20, 4.4, 0}, 48),
	k("FM_Shoes", {11, 4, -8}, {18, 2.8, -0.5}, 46),
	k("Sam", {9, 7, -5}, {22, 4.4, 0}, 40),
	k("Mom", {-6, 8, -9}, {22, 6, 0}, 40),
})
local function porch(K, faces)
	street(K, {x = 23.4, n = 0, mom = false, at = {Sam = {19.6, 1.2, 19.6, -10}, Mom = {19.6, -1.8, 19.6, 10}}, faces = faces, clock = "7:00"})
end
line(33, function(K)
	porch(K, {Sam = "shocked", Mom = "cry"})
	K.pose("Mom", "reach", 0); K.turn("Mom", R(19.6, 1.2)); K.turn("Sam", R(19.6, -1.8))
end, function(K, S_)
	cue(K, S_, "Mom", S_.beat(2) - 0.15, nil, "grin", "carry")
	cue(K, S_, "Sam", S_.beat(4) - 0.15, nil, "grin", "carry")
end, "dusk", {
	k({"Sam", "Mom"}, {8, 5.6, -1}, {19.6, 4.8, -0.3}, 40),
	k("Mom", {14, 6.4, 5}, {19.6, 6, -1.8}, 36),
	k({"Sam", "Mom"}, {10, 7, -7}, {19.6, 4.8, 0}, 38),
})

---------------------------------------------------------------------------------------------------------- 34-35: the morning after
local function morning(K, faces)
	street(K, {x = 23.4, n = 0, mom = false, at = {Sam = {20.4, 0, -10, 0}, Mom = {12, 3, 6, -22}}, faces = faces, clock = "8:00"})
end
line(34, function(K)
	morning(K, {Sam = "grin", Mom = "worried"})
end, function(K, S_)
	go(K, S_, S_.beat(2) - 0.3, "Mom", R(6, 17), 6)
	slideTo(K, S_, S_.ev("slid34"), SC.D(1) + 18, 1.0, {"Sam"}, 1)
	cue(K, S_, "Sam", S_.ev("slid34") + 0.1, nil, "shocked", "flinch")
end, "day", {
	k({"Sam", "Mom"}, {-6, 8, -9}, {18, 4.4, 2}, 46),
	med("Mom", 25),
	k("Mom", {4, 6, -8}, {7.5, 4.4, 9}, 50),
	k("Sam", {6, 6, -6}, {23, 5, 0}, 42),
	k("Sam", {8, 8, -3}, {SC.D(1) + 12, 5, 0}, 40),
	close("Sam", 10),
})
line(35, function(K)
	street(K, {x = SC.D(1) + 18, n = 1, mom = false, at = {Sam = {SC.D(1) + 15, 0, -10, 0}, Mom = {8, 14, 60, 0}}, faces = {Sam = "scared", Mom = "shocked"}, clock = "8:00"})
	K.pose("Sam", "reach", 0)
end, function(K, S_)
	slideTo(K, S_, S_.ev("carried35"), SC.D(4), 2.2, {"Sam"}, 4)
	fx(S_, S_.beat(4) - 0.1, function() K.pose("Sam", "handup", 0.15) end)
end, "day", {
	react("Sam", 10),
	med("Sam", -25),
	k("Mom", {0, 8.5, 14}, {40, 6, 0}, 40),
	k("Mom", {2, 15, -9}, {SC.D(4), 7, 0}, 34, 0.2),
})

-- pad or trim each line's camera list to the generated beat count (views of the line's main actor fill extra beats)
local BEATN = {}
for _, b in ipairs(T.beats or {}) do BEATN[b.line] = math.max(BEATN[b.line] or 0, b.k) end
local function mainActor(b) if b.actor then return b.actor end if b.actors then return b.actors[1] end return nil end
for n, spec in pairs(SPEC) do
	if type(n) == "number" and BEATN[n] then
		local bs, N = spec.beats, BEATN[n]
		while #bs > N do table.remove(bs) end
		local i = #bs
		while #bs < N do
			i += 1
			local who
			for j = #bs, 1, -1 do who = mainActor(bs[j]); if who then break end end
			who = who or "Sam"
			bs[#bs + 1] = (i % 2 == 0) and med(who, 30) or close(who, -25)
		end
	end
end

local function talk(K, S_)
	for _, q in ipairs(TALK[S_.line] or {}) do S_.at(math.max(0, q[2]), function() K.talk(q[1], q[3], q[4]) end) end
end
for n, spec in pairs(SPEC) do
	if type(n) == "number" then
		local run = spec.run
		spec.run = function(K, S_) talk(K, S_); if run then run(K, S_) end end
	end
end
return SPEC
