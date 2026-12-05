-- "Every Fight Builds A Fence" (34 lines). Sets: Birch Street (MN, local coords via MN.R / WL), SL playground (11), YD school yard (12), Sam's garage + Mom's backyard (props on the MN lawn, z > 48). Plan: PLAN.md.
-- Birch Street local coords (x, z): the fence runs along z at x = 0 starting at the sidewalk (z = 25.4) and grows toward the houses (z = 34 is the house wall).
-- Sam stands at x = -2.2 (faces +x), Juno at x = +2.2 (faces -x). Cameras stay on the road side (z < 25).
local V3 = Vector3.new
local C3 = Color3.fromRGB
local RS = game:GetService("ReplicatedStorage")
local TS = game:GetService("TweenService")
local MN = require(RS:WaitForChild("MN"))
local SLM = require(RS:WaitForChild("SL"))
local YDM = require(RS:WaitForChild("YD"))
local CARP = "Axer1"
local function WL(x, y, z) return V3(x, y, z - 250) end            -- Birch Street local -> world (y absolute, ground top 0.9)
local function R(x, z) return MN.R(x, z) end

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
local function spot(K, name, pos, look)
	K.place(name, pos, look); K.noFidget(name)
	local m = K.actor(name); local r = m.HumanoidRootPart
	local p = V3(pos.X, r.Position.Y, pos.Z)
	r.Anchored = true
	m:PivotTo(CFrame.lookAt(p, V3(look.X, p.Y, look.Z)) * r.CFrame:ToObjectSpace(m:GetPivot()))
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
local function fxPart(name, size, cf, color, mat, shape)
	local m = Instance.new("Model"); m.Name = name
	local p = Instance.new("Part"); p.Name = "Body"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	if shape then p.Shape = shape end
	p.Size = size; p.CFrame = cf; p.Color = color; p.Material = mat or Enum.Material.SmoothPlastic
	p.Parent = m; m.PrimaryPart = p; m.Parent = workspace.FX
	return m, p
end
local function mark(name, pos)
	local _, p = fxPart(name, V3(1, 1, 1), CFrame.new(pos), C3(255, 255, 255)); p.Transparency = 1; p.CastShadow = false
end
local function label(p, str, color, bg, font, face, ppu)
	local g = Instance.new("SurfaceGui"); g.Face = face or Enum.NormalId.Front; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud = ppu or 80; g.LightInfluence = 0.2; g.Parent = p
	local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundTransparency = bg and 0 or 1
	if bg then t.BackgroundColor3 = bg end
	t.TextScaled = true; t.TextWrapped = true; t.Text = str; t.Font = font or Enum.Font.GothamBlack; t.TextColor3 = color
	t.TextStrokeTransparency = 0.2; t.TextStrokeColor3 = C3(30, 20, 10); t.Parent = g
	return t
end

---------------------------------------------------------------------------------------------------------- the fence
local FX0, FZ0, STEP = 0, 25.4, 1.05            -- fence line x, first board z, board spacing (local)
local BH, BW, BT, GAP = 6.5, 0.96, 0.4, 0.4    -- height, width (along z), thickness (along x), gap under the bottom edge
local GY = 0.9
local WOOD = {C3(176, 126, 74), C3(166, 116, 66), C3(184, 134, 82)}
-- one board: ground position (x, z) world; k = number painted on both faces; sunk = start underground
local function board(k, x, zWorld, sunk, grey, parent)
	local m = Instance.new("Model"); m.Name = "BD_" .. tostring(k)
	local p = Instance.new("Part"); p.Name = "Body"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Size = V3(BT, BH, BW); p.Material = grey and Enum.Material.Wood or Enum.Material.WoodPlanks
	p.Color = grey and C3(128, 126, 120) or WOOD[(k % 3) + 1]
	local up = CFrame.new(x, GY + GAP + BH / 2, zWorld)
	p.CFrame = sunk and (up - V3(0, BH + GAP + 0.5, 0)) or up
	p.Parent = m; m.PrimaryPart = p; m.Parent = parent or workspace.FX
	if k == 1 then
		for _, sx in ipairs({-1, 1}) do
			local kh = Instance.new("Part"); kh.Name = "Knothole"; kh.Shape = Enum.PartType.Cylinder; kh.Size = V3(0.06, 0.7, 0.7); kh.Color = C3(18, 12, 8); kh.CanCollide = false; kh.CanQuery = false; kh.Anchored = true; kh.Material = Enum.Material.SmoothPlastic
			kh.CFrame = up * CFrame.new(sx * (BT / 2 + 0.01), -0.6, 0); kh.Parent = m
		end
	end
	if k and not grey then
		label(p, tostring(k), C3(255, 250, 240), nil, Enum.Font.GothamBlack, Enum.NormalId.Right, 60)
		label(p, tostring(k), C3(255, 250, 240), nil, Enum.Font.GothamBlack, Enum.NormalId.Left, 60)
	end
	return m, p, up
end
local function fenceZ(k) return FZ0 + (k - 1) * STEP - 250 end
local function fence(n)   -- boards 1..n standing on Birch Street
	for k = 1, n do board(k, FX0, fenceZ(k), false) end
end
local function pop(S_, t, k, snd)   -- board k rises at time t
	local m, p, up = board(k, FX0, fenceZ(k), true)
	fx(S_, t, function() TS:Create(p, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {CFrame = up}):Play() end)
	return m
end
-- a lone pop-up board beside a speaker elsewhere (playground, school): ground pos world (x, z)
local function popAway(S_, t, k, x, z, yaw)
	local m, p, up = board(k, x, z, true)
	p.CFrame = p.CFrame * CFrame.Angles(0, yaw or 0, 0); up = up * CFrame.Angles(0, yaw or 0, 0)
	fx(S_, t, function() TS:Create(p, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {CFrame = up}):Play() end)
end
local function sign()   -- the rule, behind Sam: plate + second plate with the deadline
	local base = WL(-4.6, GY, 25.2)
	local face = CFrame.lookAt(base, base + V3(1, 0, -0.9))        -- plates face the camera side (+x, -z)
	local _, post = fxPart("SignPost", V3(0.35, 7.4, 0.35), face * CFrame.new(0, 3.7, 0.3), C3(90, 62, 38), Enum.Material.Wood)
	local _, a = fxPart("SignA", V3(2.5, 2.7, 0.18), face * CFrame.new(0, 8.0, 0), C3(246, 238, 214), Enum.Material.SmoothPlastic)
	label(a, "EVERY FIGHT\nBUILDS\nA FENCE", C3(170, 30, 30), nil, Enum.Font.GothamBlack, Enum.NormalId.Front, 80)
	local _, b = fxPart("SignB", V3(2.5, 1.0, 0.18), face * CFrame.new(0, 6.0, 0), C3(60, 44, 34), Enum.Material.SmoothPlastic)
	label(b, "10 BOARDS AT SUNSET\n= FOREVER", C3(255, 224, 120), nil, Enum.Font.GothamBlack, Enum.NormalId.Front, 80)
	mark("FM_SignA", WL(-4.6, 7.2, 25.2) + V3(0.9, 0, -0.8)); mark("FM_SignB", WL(-4.6, 6.0, 25.2) + V3(0.9, 0, -0.8))
end
local function carpenter(K)   -- Axer1 restyled once: tall, leather apron, red work shirt, nails in the grin. Idempotent.
	local m = K.actor(CARP)
	if m:GetAttribute("Carp") then return m end
	m:SetAttribute("Carp", true)
	m:ScaleTo(1.25)
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") and not d:FindFirstAncestorOfClass("Accessory") then
			local n = d.Name
			if n:find("Torso") or n:find("Arm") or n:find("Hand") then d.Color = C3(150, 52, 44); d.Material = Enum.Material.Fabric
			elseif n:find("Leg") or n:find("Foot") then d.Color = C3(66, 56, 48); d.Material = Enum.Material.Fabric end
		elseif d:IsA("Shirt") or d:IsA("Pants") or d:IsA("ShirtGraphic") then d:Destroy() end
	end
	local ut = m:FindFirstChild("UpperTorso"); local lt = m:FindFirstChild("LowerTorso")
	if ut then
		local ap = Instance.new("Part"); ap.Name = "Apron"; ap.Size = V3(ut.Size.X * 0.92, ut.Size.Y + 0.9, 0.12); ap.Color = C3(88, 56, 34); ap.Material = Enum.Material.Leather
		ap.CanCollide = false; ap.Massless = true; ap.CFrame = ut.CFrame * CFrame.new(0, -0.5, -(ut.Size.Z / 2 + 0.07)); ap.Parent = m
		local w = Instance.new("WeldConstraint"); w.Part0 = ap; w.Part1 = ut; w.Parent = ap
		local belt = ap:Clone(); belt.Name = "Belt"; belt.Size = V3(ut.Size.X * 0.98, 0.22, 0.2); belt.Color = C3(44, 30, 20); belt.CFrame = ut.CFrame * CFrame.new(0, -0.62, -(ut.Size.Z / 2 + 0.1)); belt.Parent = m
		local w2 = Instance.new("WeldConstraint"); w2.Part0 = belt; w2.Part1 = ut; w2.Parent = belt
	end
	local head = m:FindFirstChild("ClassicHead") or m:FindFirstChild("Head")
	if head then   -- nails in the mouth: six small grey pins sticking forward from the lower face
		for i = 1, 6 do
			local nl = Instance.new("Part"); nl.Name = "Nail"; nl.Size = V3(0.07, 0.07, 0.6); nl.Color = C3(170, 170, 176); nl.Material = Enum.Material.Metal; nl.CanCollide = false; nl.Massless = true
			nl.CFrame = head.CFrame * CFrame.new(-0.45 + i * 0.15, -head.Size.Y * 0.22, -(head.Size.Z / 2 + 0.2)) * CFrame.Angles(math.rad((i - 3.5) * 5), 0, 0)
			nl.Parent = m
			local w = Instance.new("WeldConstraint"); w.Part0 = nl; w.Part1 = head; w.Parent = nl
		end
	end
	return m
end
local function hammer(K, who)   -- the Carpenter's hammer: handle + head, welded to the right hand of `who` (default the Carpenter)
	local c = K.actor(who or CARP); local hand = c:FindFirstChild("RightHand")
	local m = Instance.new("Model"); m.Name = "FP_Hammer"; m.Parent = workspace.FX
	local h = Instance.new("Part"); h.Name = "Body"; h.Size = V3(0.28, 2.6, 0.28); h.Color = C3(120, 80, 44); h.Material = Enum.Material.Wood; h.CanCollide = false; h.CanQuery = false; h.Massless = true; h.Parent = m
	local hd = Instance.new("Part"); hd.Name = "Head"; hd.Size = V3(1.5, 0.7, 0.6); hd.Color = C3(80, 82, 88); hd.Material = Enum.Material.Metal; hd.CanCollide = false; hd.CanQuery = false; hd.Massless = true; hd.Parent = m
	m.PrimaryPart = h
	if hand then
		h.CFrame = hand.CFrame * CFrame.new(0, -0.3, -1.1) * CFrame.Angles(math.rad(90), 0, 0)
		hd.CFrame = h.CFrame * CFrame.new(0, 1.3, 0)
		for _, p in ipairs({h, hd}) do local w = Instance.new("WeldConstraint"); w.Part0 = p; w.Part1 = hand; w.Parent = p end
	end
	return m
end

---------------------------------------------------------------------------------------------------------- garage, bike, backyard
local GAR = {x = 14, z = 52}   -- shed local position
local function bike(cf)   -- red bike from parts; cf = ground point + heading (the bike points along -Z of cf)
	local m = Instance.new("Model"); m.Name = "FP_Bike"; m.Parent = workspace.FX
	local function P(n, size, off, col, shape, rot)
		local p = Instance.new("Part"); p.Name = n; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.Size = size; p.Color = col; p.Material = Enum.Material.SmoothPlastic
		if shape then p.Shape = shape end
		p.CFrame = cf * CFrame.new(off) * (rot or CFrame.new()); p.Parent = m; return p
	end
	local RED, BLK = C3(210, 36, 36), C3(28, 28, 32)
	local cyl = Enum.PartType.Cylinder
	local w1 = P("WheelF", V3(0.3, 2.4, 2.4), V3(0, 1.3, -1.7), BLK, cyl, CFrame.Angles(0, 0, math.rad(90)) * CFrame.Angles(0, math.rad(90), 0))
	w1.CFrame = cf * CFrame.new(0, 1.3, -1.7) * CFrame.Angles(0, math.rad(90), 0)
	local w2 = P("WheelB", V3(0.3, 2.4, 2.4), V3(0, 1.3, 1.7), BLK, cyl); w2.CFrame = cf * CFrame.new(0, 1.3, 1.7) * CFrame.Angles(0, math.rad(90), 0)
	P("Bar1", V3(0.25, 0.25, 3.0), V3(0, 2.2, 0), RED)
	P("Bar2", V3(0.25, 1.6, 0.25), V3(0, 1.9, 1.2), RED)
	P("Fork", V3(0.25, 2.0, 0.25), V3(0, 1.8, -1.6), RED)
	P("Handle", V3(1.7, 0.2, 0.2), V3(0, 2.9, -1.6), BLK)
	P("Seat", V3(0.5, 0.18, 1.0), V3(0, 2.75, 1.25), BLK)
	m.PrimaryPart = m:FindFirstChild("Bar1")
	return m
end
local function garageBack(K)   -- Sam's garage: a shed box with a door facing the street; the bike leans behind it
	local gx, gz = GAR.x, GAR.z
	fxPart("Garage", V3(9, 7.5, 7), CFrame.new(WL(gx, GY + 3.75, gz)), C3(206, 190, 160), Enum.Material.Brick)
	fxPart("GarageRoof", V3(10, 0.6, 8), CFrame.new(WL(gx, GY + 7.8, gz)), C3(92, 66, 58), Enum.Material.Slate)
	local _, d = fxPart("GarageDoor", V3(6, 5.6, 0.2), CFrame.new(WL(gx, GY + 2.8, gz - 3.55)), C3(238, 234, 226), Enum.Material.WoodPlanks)
	bike(CFrame.lookAt(WL(gx, GY, gz + 5.0), WL(gx, GY, gz + 5.0) + V3(1, 0, 0)) * CFrame.Angles(0, 0, math.rad(8)))
	mark("FM_Bike", WL(gx, GY + 1.8, gz + 5.0))
end
local MX = {x0 = 6, x1 = 24, z = 64}
local MOM = {x = 11.25, z = 62.0}   -- Mom stands at board 5 (x = x0 + 5 * 1.05)      -- Mom's old fence across her backyard
local function momFence(knocked)
	for i = 0, 17 do
		local x = MX.x0 + i * 1.05
		local m, p = board(nil, x, MX.z - 250, false, true)
		p.Size = V3(BW, BH - 1, BT); p.CFrame = CFrame.new(x, GY + (BH - 1) / 2, MX.z - 250) * CFrame.Angles(0, 0, math.rad(((i * 7) % 5 - 2) * 0.8))
		m.Name = "MF_" .. i
	end
	mark("FM_MomBoard", WL(MX.x0 + 5 * 1.05, 3.4, MX.z - 0.6))
end

---------------------------------------------------------------------------------------------------------- staging
local SAMP, JUNP = {-2.2, 25.4}, {2.2, 25.4}
local function look(x, z) return R(x, z) end
-- street stage. o.n = boards standing; o.at = {name = {x, z, lookx, lookz}}; o.faces; o.sign; o.garage; o.mom
local function street(K, o)
	sunOff(); hideNames(); K.clearFX()
	pcall(function() MN.truck(1, false); MN.truck(2, false) end)
	local names = {}
	for n in pairs(o.at or {}) do names[#names + 1] = n end
	K.only(table.unpack(names))
	if o.at and o.at[CARP] then carpenter(K) end
	for n, p in pairs(o.at or {}) do spot(K, n, R(p[1], p[2]), R(p[3] or p[1], p[4] or p[2] + 20)); K.anim(n, "idle", 0) end
	for n, f in pairs(o.faces or {}) do K.face(n, f, 0) end
	if o.sign ~= false then sign() end
	fence(o.n or 0)
	if o.garage or o.mom then   -- clear the tree line behind the houses for the backyard and the garage
		for _, d in ipairs(workspace.Set.Street.Far:GetDescendants()) do
			if d:IsA("BasePart") then local pp = d.Position; if pp.X > -4 and pp.X < 36 and pp.Z + 250 > 46 and pp.Z + 250 < 82 then d.Transparency = 1; d.CanQuery = false; d.CastShadow = false end end
		end
	end
	if not o.garage and not o.mom then   -- the empty bike rack
		for i = 0, 4 do fxPart("Rack", V3(0.2, 1.8, 0.2), CFrame.new(WL(-10 + i * 0.9, GY + 0.9, 24.4)), C3(110, 114, 120), Enum.Material.Metal) end
		fxPart("RackBase", V3(4.4, 0.2, 0.5), CFrame.new(WL(-8.2, GY + 0.1, 24.4)), C3(110, 114, 120), Enum.Material.Metal)
	end
	if o.garage then garageBack(K) end
	if o.mom then momFence() end
	if o.hammer then hammer(K, o.hammer ~= true and o.hammer or nil) end
	mark("FM_Sneakers", WL(FX0 + 1.2, GY + 0.5, 25.4 + 0.5)); mark("FM_Knot", WL(FX0 + 0.3, GY + GAP + BH / 2 - 0.6, FZ0))
	mark("FM_Fence", WL(FX0, 4.0, FZ0 + 4)); mark("FM_Rack", WL(-9, 2.5, 22)); mark("FM_Nail", R(-5, 21) + V3(0, 3.6, 0))
end
local function at4(name, x, z, lx, lz, t) t = t or {}; t[name] = {x, z, lx, lz}; return t end

---------------------------------------------------------------------------------------------------------- camera helpers
local function X(t, extra) for k, v in pairs(extra or {}) do t[k] = v end return t end
local function med(a, yaw, e) return X({frame = "medium", actor = a, angle = yaw or 0}, e) end
local function close(a, yaw, e) return X({frame = "close", actor = a, angle = yaw or 0, dist = 0.75}, e) end
local function react(a, yaw, e) return X({frame = "close", actor = a, angle = yaw or 0, react = true}, e) end
local function two(a, b, e) return X({frame = "medium", actors = {a, b}, side = V3(0, 0, -1)}, e) end
local function ins(focus, fx_, fy, fz, e) return X({frame = "insert", focus = focus, from = V3(fx_, fy, fz)}, e) end
local function prof(a, e) return X({frame = "medium", actor = a, angle = "profile"}, e) end
-- hand key (subject named): a, l = {x, y, z} Birch Street local, fov; pushes 8% toward the look point
local function fk(subj, a, l, fov, conv)
	conv = conv or WL
	local from, lk = conv(a[1], a[2], a[3]), conv(l[1], l[2], l[3])
	local k = {{0, from, lk, fov}, {1, from:Lerp(lk, 0.08), lk, fov}, linear = true, trust = true}
	if type(subj) == "table" then k.actors = subj else k.actor = subj end
	return k
end
local function fkf(focus, a, l, fov)   -- hand key on a focus mark
	local from, lk = WL(a[1], a[2], a[3]), WL(l[1], l[2], l[3])
	return {{0, from, lk, fov}, {1, from:Lerp(lk, 0.08), lk, fov}, linear = true, trust = true, focus = focus}
end

local function SAMV(i)   -- varied Sam views at the fence (road side only)
	if i == 1 then return fk("Sam", {4.2, 3.4, 20.8}, {-2.2, 5.8, 25.4}, 36)
	elseif i == 2 then return fk("Sam", {5.6, 8.4, 18.0}, {-2.2, 5.4, 25.4}, 46)
	elseif i == 3 then return fk("Sam", {0.8, 5.6, 15.5}, {-2.2, 5.6, 25.4}, 40)
	elseif i == 5 then return fk("Sam", {0.3, 2.4, 15.0}, {-2.2, 5.0, 25.4}, 40)
	else return fk("Sam", {3.0, 5.8, 21.6}, {-2.2, 5.9, 25.4}, 34) end
end

local function MOMV(kind)   -- Mom at her backyard fence (she faces +z while knocking; the camera stays behind or beside her)
	if kind == "back" then return fk("Mom", {MOM.x + 3.0, 5.6, MOM.z - 6.0}, {MOM.x, 5.3, MOM.z}, 44)
	elseif kind == "side" then return fk("Mom", {MOM.x + 6.0, 5.0, MOM.z - 0.8}, {MOM.x, 5.0, MOM.z}, 40)
	else return fk("Mom", {MOM.x + 0.6, 5.5, MOM.z - 6.5}, {MOM.x, 5.5, MOM.z}, 34) end   -- face: she has turned to the house
end
--<TIMING>
local CUE = {
}
local TALK = {
	[3] = {{"Sam", 0.05, 0.56, "bv3_1"}},
	[4] = {{"Juno", 0.06, 0.47, "bv4_1"}},
	[7] = {{"Juno", 1.26, 1.19, "bv7_1"}, {"Sam", 3.32, 1.51, "bv7_2"}},
	[10] = {{"Axer1", -0.01, 0.72, "bv10_1"}, {"Axer1", 2.79, 1.13, "bv10_2"}},
	[15] = {{"Axer1", 2.69, 0.91, "bv15_1"}},
	[18] = {{"Juno", 0.10, 0.92, "bv18_1"}, {"Sam", 2.54, 0.97, "bv18_2"}},
	[26] = {{"Sam", -0.07, 0.96, "bv26_1"}, {"Sam", 2.01, 1.46, "bv26_2"}},
	[28] = {{"Sam", -0.00, 4.04, "bv28_1"}},
	[29] = {{"Axer1", 2.03, 0.29, "bv29_1"}, {"Axer1", 2.88, 1.41, "bv29_2"}},
	[31] = {{"Juno", -0.06, 0.89, "bv31_1"}, {"Juno", 1.78, 1.41, "bv31_2"}},
	[34] = {{"Mom", -0.01, 0.55, "bv34_1"}, {"Mom", 1.11, 0.64, "bv34_2"}},
}
--</TIMING>

local CAM = {}
local SPEC = {SET_KEEP = {"Street", "SL", "Yard"}}
local function line(n, setup, run, look_, beats) SPEC[n] = {setup = setup, run = run, beats = beats, look = look_ or "golden"} end
local function stamp(K, S_, who, t) fx(S_, t, function() K.pose(who, "stompA", 0.1) end); fx(S_, t + 0.25, function() K.pose(who, "stompB", 0.1) end); fx(S_, t + 0.5, function() K.pose(who, nil, 0.2) end) end

local S0, J0 = at4("Sam", -2.2, 25.4, 10, 25.4), nil
J0 = at4("Juno", 2.2, 25.4, -10, 25.4, {Sam = {-2.2, 25.4, 10, 25.4}})
local function SJ(extra) local t = {Sam = {-2.2, 25.4, 10, 25.4}, Juno = {2.2, 25.4, -10, 25.4}}; for k, v in pairs(extra or {}) do t[k] = v end return t end

---------------------------------------------------------------------------------------------------------- 1-7: the fight
line(1, function(K)
	street(K, {at = SJ({[CARP] = {-24, 24.6, 10, 24.6}}), faces = {Sam = "angry", Juno = "shocked", [CARP] = "grin"}, n = 0})
	K.pose("Sam", "reach", 0)
end, function(K, S_)
	pop(S_, 0.05, 1)
	fx(S_, 0.05, function() end)
end, "golden", {
	fk("Sam", {2.6, 3.6, 19.0}, {-3.4, 6.3, 25.4}, 46),                  -- 1a low three-quarter, sign behind him
	fk(CARP, {-9, 5.4, 21.5}, {-24, 5.8, 24.6}, 46),                       -- 1b the threat down the sidewalk (placeholder: carp stand-in lamp shot)
	fk("Juno", {-3.4, 5.4, 20.0}, {2.2, 5.8, 25.4}, 42),                  -- 1c Juno shocked
	fkf("FM_Fence", {-6, 3.4, 20.2}, {0, 3.6, 25.8}, 38),                  -- 1d board 1 shaking
})
line(2, function(K)
	street(K, {at = SJ(), faces = {Sam = "angry", Juno = "worried"}, n = 1})
	K.pose("Sam", "reach", 0)
end, function(K, S_)
	cue(K, S_, "Juno", S_.beat(3) - 0.1, nil, nil, "handup")
end, "golden", {
	fk("Sam", {3.0, 5.0, 19.0}, {-5.0, 4.2, 24.8}, 48),
	fk("Juno", {-3.4, 5.4, 20.0}, {2.2, 5.8, 25.4}, 44),
	close("Juno", 25),
})
line(3, function(K)
	street(K, {at = SJ(), faces = {Sam = "angry", Juno = "angry"}, n = 1})
end, function(K, S_) end, "golden", {
	fk({"Sam", "Juno"}, {0, 6.2, 13.5}, {0, 5.4, 27.0}, 46),
	close("Sam", 30),
	fkf("FM_Fence", {-7, 3.4, 18.0}, {0, 3.8, 25.6}, 38),
})
line(4, function(K)
	street(K, {at = SJ(), faces = {Sam = "angry", Juno = "angry"}, n = 1})
end, function(K, S_)
	pop(S_, S_.ev("board2") - S_.beat(1) + 0.0 - 0.05, 2)
	stamp(K, S_, "Juno", 0.2)
end, "golden", {
	react("Juno", -25),
	fk({"Sam", "Juno"}, {2.5, 6.2, 14}, {0, 5.4, 27.0}, 46),
})
line(5, function(K)
	street(K, {at = SJ(), faces = {Sam = "worried", Juno = "worried"}, n = 2})
end, function(K, S_) end, "golden", {
	ins("FM_SignA", 0.9, -0.1, -0.9),
	close("Sam", 25),
})
line(6, function(K)
	street(K, {at = at4("Mom", MOM.x, MOM.z, MOM.x, 45), faces = {Mom = "sad"}, n = 0, mom = true, sign = false})
	K.pose("Mom", "reachL", 0)
end, function(K, S_) end, "golden", {
	fk("Mom", {14.5, 5.2, 55.0}, {MOM.x, 5.0, MOM.z}, 44),
	close("Mom", 25),
})
line(7, function(K)
	street(K, {at = SJ(), faces = {Sam = "worried", Juno = "angry"}, n = 2})
end, function(K, S_)
	stamp(K, S_, "Juno", 0.1)
	pop(S_, S_.ev("board3") - S_.beat(1), 3)
	pop(S_, S_.ev("board4") - S_.beat(1), 4)
end, "golden", {
	fk({"Sam", "Juno"}, {0, 6.2, 13.5}, {0, 5.4, 27.0}, 46),
	close("Juno", -30),
	close("Sam", 25),
})

---------------------------------------------------------------------------------------------------------- 8-10: the Carpenter
local LAMP = {-38, 21.5}
line(8, function(K)
	street(K, {at = at4(CARP, -40, 22.4, 0, 22.4, SJ()), faces = {Sam = "scared", Juno = "scared", [CARP] = "grin"}, n = 4})
end, function(K, S_)
	go(K, S_, 0.2, CARP, R(-30, 22.4), 6.5)
	cue(K, S_, "Sam", S_.beat(2) - 0.1, nil, "scared", "lookback")
end, "golden", {
	fk("Sam", {6, 5.4, 18}, {-40, 4.6, 22.4}, 26),
	react("Sam", 20),
})
line(9, function(K)
	street(K, {at = at4(CARP, -38, 22.4, 0, 22.4, SJ()), faces = {[CARP] = "grin", Sam = "scared", Juno = "scared"}, n = 4})
	K.pose(CARP, "tie", 0)
end, function(K, S_)
	cue(K, S_, CARP, S_.beat(2) - 0.1, nil, "grin", "none")
end, "golden", {
	fk(CARP, {-34, 3.0, 18}, {-38, 6.4, 22.4}, 44),
	close(CARP, 20),
})
line(10, function(K)
	street(K, {at = at4(CARP, -5, 21.5, -5, 5, SJ()), faces = {[CARP] = "grin", Sam = "scared", Juno = "scared"}, n = 4})
end, function(K, S_)
	cue(K, S_, CARP, S_.ev("spit10") - S_.beat(1) - 0.05, nil, nil, "showL")
end, "golden", {
	close(CARP, 25),
	med(CARP, -30),
})

---------------------------------------------------------------------------------------------------------- 11-12: away
line(11, function(K)
	local s = SLM.R
	sunOff(); hideNames(); K.clearFX()
	K.only("Sam", "Kid1", "Kid2", "Kid3")
	spot(K, "Sam", s(-2, 6), s(2, 6)); spot(K, "Kid1", s(3, 6), s(-2, 6)); spot(K, "Kid2", s(5, 8.5), s(0, 6)); spot(K, "Kid3", s(4.5, 3.5), s(0, 6))
	K.face("Sam", "angry", 0); K.face("Kid1", "shocked", 0); K.face("Kid2", "worried", 0); K.face("Kid3", "stare", 0)
	K.pose("Sam", "reach", 0)
end, function(K, S_)
	local p = SLM.R(-2.8, 3.5)
	popAway(S_, S_.ev("board5") - S_.beat(1), 5, p.X, p.Z, 0)
end, "golden", {
	med("Sam", 30),
	med("Kid1", -35),
})
line(12, function(K)
	local s = YDM.R
	sunOff(); hideNames(); K.clearFX()
	K.only("Juno", "Kid4", "Kid5", "Sam")
	spot(K, "Juno", s(-2, 4), s(2, 4)); spot(K, "Kid4", s(3, 4), s(-2, 4)); spot(K, "Kid5", s(5, 6.5), s(0, 4)); spot(K, "Sam", s(7, 0.5), s(0, 4))
	K.face("Juno", "angry", 0); K.face("Kid4", "laugh", 0); K.face("Kid5", "shocked", 0); K.face("Sam", "sad", 0)
end, function(K, S_)
	local p6, p7 = YDM.R(-2.8, 2.2), YDM.R(-4.0, 5.4)
	popAway(S_, S_.ev("board6") - S_.beat(1), 6, p6.X, p6.Z, 0)
	popAway(S_, S_.ev("board7") - S_.beat(1), 7, p7.X, p7.Z, 0)
end, "golden", {
	med("Juno", 30),
	close("Sam", 20),
})

---------------------------------------------------------------------------------------------------------- 13-20: the fence at sunset
line(13, function(K)
	street(K, {at = SJ({[CARP] = {-8.6, 22.4, -2.2, 25.4}}), faces = {Sam = "sad", Juno = "cry", [CARP] = "grin"}, n = 7})
end, function(K, S_) end, "sunset", {
	fkf("FM_Sneakers", {-3, 1.6, 20.5}, {2.6, 1.3, 25.9}, 36),
	close("Sam", 25),
})
line(14, function(K)
	street(K, {at = SJ({[CARP] = {-8.6, 22.4, -2.2, 25.4}}), faces = {Sam = "angry", Juno = "cry", [CARP] = "grin"}, n = 7})
end, function(K, S_)
	cue(K, S_, "Sam", S_.ev("kick14") - S_.beat(1), nil, "shocked", "stompA")
	cue(K, S_, "Sam", S_.ev("kick14") - S_.beat(1) + 0.4, nil, "scared", "clutch")
end, "sunset", {
	fk("Sam", {4, 2.4, 18}, {-2.2, 4.6, 25.4}, 50),
	med("Sam", 25),
	close("Sam", 20),
})
line(15, function(K)
	street(K, {at = SJ({[CARP] = {-5.2, 21.5, -2.2, 25.4}}), faces = {Sam = "worried", Juno = "sad", [CARP] = "grin"}, n = 7, hammer = true})
	K.pose(CARP, "kneel", 0)
end, function(K, S_)
	cue(K, S_, CARP, S_.beat(2) - 0.1, nil, nil, "showL")
end, "sunset", {
	fk(CARP, {-1.5, 3.0, 15.5}, {-5.2, 4.6, 21.5}, 52),
	close("Sam", 25),
})
line(16, function(K)
	street(K, {at = SJ({[CARP] = {-8.6, 22.4, -2.2, 25.4}}), hammer = "Sam", faces = {Sam = "angry", Juno = "sad", [CARP] = "grin"}, n = 7})
	K.pose("Sam", "holdup", 0)
end, function(K, S_)
	cue(K, S_, "Sam", S_.ev("swing16") - S_.beat(1) - 0.3, nil, nil, "shove")
	cue(K, S_, "Sam", S_.ev("swing16") - S_.beat(1) + 0.2, nil, "shocked", "flinch")
end, "sunset", {
	fk("Sam", {3.2, 5.4, 18.6}, {-2.2, 5.4, 25.4}, 46),
	fkf("FM_Fence", {-4.6, 3.4, 19.5}, {0, 3.6, 25.6}, 36),
})
line(17, function(K)
	street(K, {at = SJ({[CARP] = {-8.6, 22.4, -2.2, 25.4}}), hammer = "Sam", faces = {Sam = "shocked", Juno = "scared", [CARP] = "grin"}, n = 7})
end, function(K, S_)
	pop(S_, S_.ev("board8") - S_.beat(1), 8)
end, "sunset", {
	fkf("FM_Fence", {-4.6, 3.8, 19.5}, {0, 3.8, 25.8}, 36),
	react("Sam", 15),
})
line(18, function(K)
	street(K, {at = SJ({[CARP] = {-8.6, 22.4, -2.2, 25.4}}), hammer = "Sam", faces = {Sam = "angry", Juno = "cry", [CARP] = "grin"}, n = 8})
end, function(K, S_)
	pop(S_, S_.ev("board9") - S_.beat(1), 9)
end, "sunset", {
	fk("Juno", {-3.4, 5.2, 20.5}, {2.2, 5.0, 25.4}, 44),
	close("Sam", 30),
})
line(19, function(K)
	street(K, {at = SJ({[CARP] = {-4.8, 21.5, -4.8, 5}}), hammer = true, faces = {Sam = "scared", Juno = "cry", [CARP] = "grin"}, n = 9})
end, function(K, S_)
	cue(K, S_, CARP, S_.beat(2) - 0.2, nil, nil, "grab")
end, "sunset", {
	close(CARP, 15),
	fk({"Sam", CARP}, {0.5, 8.6, 12.0}, {-2.5, 4.8, 24.0}, 52),
})
line(20, function(K)
	street(K, {at = SJ({[CARP] = {-4.8, 21.5, -4.8, 5}}), hammer = true, faces = {Sam = "scared", Juno = "cry", [CARP] = "grin"}, n = 9})
	K.pose(CARP, "holdup", 0)
end, function(K, S_) end, "sunset", {
	fk({"Sam", CARP}, {0, 6.0, 12.0}, {-2.2, 5.4, 26.0}, 52),
	close(CARP, 20),
})

---------------------------------------------------------------------------------------------------------- 21-22: the bike
line(21, function(K)
	street(K, {at = {Sam = {-2.2, 25.4, 10, 25.4}}, faces = {Sam = "worried"}, n = 9, garage = true, hammer = false})
end, function(K, S_)
	go(K, S_, 0.2, "Sam", R(GAR.x + 6, 44), 11)
	fx(S_, S_.beat(2) - 0.05, function()
		local r = rootOf("Sam"); r.Anchored = true; K.place("Sam", R(GAR.x - 5, GAR.z + 6), R(GAR.x, GAR.z + 5)); K.noFidget("Sam"); K.face("Sam", "shocked", 0)
		rootOf("Sam").Anchored = true
	end)
end, "sunset", {
	fk("Sam", {2, 5.6, 28.0}, {-2.2, 5.0, 25.4}, 50),
	fk("Sam", {GAR.x - 11, 5.4, GAR.z + 4.0}, {GAR.x - 5, 4.8, GAR.z + 6}, 46),
	fkf("FM_Bike", {GAR.x - 3, 2.4, GAR.z + 9.8}, {GAR.x, 2.4, GAR.z + 5}, 40),
})
line(22, function(K)
	street(K, {at = {Sam = {GAR.x - 3, GAR.z + 7.5, GAR.x + 5, GAR.z + 7.5}}, faces = {Sam = "shocked"}, n = 0, garage = true, sign = false})
end, function(K, S_)
	cue(K, S_, "Sam", S_.beat(2) - 0.1, nil, "shocked", "lookback")
end, "if_street", {
	fk("Sam", {GAR.x - 10, 5.4, GAR.z + 3.0}, {GAR.x - 3, 4.6, GAR.z + 7.5}, 46),
	react("Sam", 10),
})

---------------------------------------------------------------------------------------------------------- 23-30: the knothole
line(23, function(K)
	street(K, {at = {Sam = {-9, 10.0, 0, 25.4}, [CARP] = {3.4, 28.0, 0, 26}}, faces = {Sam = "determined", [CARP] = "creepy"}, n = 9})
end, function(K, S_)
	go(K, S_, 0.1, "Sam", R(-3.4, 21.8), 12)
	cue(K, S_, CARP, 0.2, nil, nil, "kneel")
end, "dusk", {
	fk("Sam", {-8, 6.0, 8.0}, {-9, 4.8, 10.0}, 50),
	fk(CARP, {7, 5.2, 21.0}, {3.4, 4.8, 28.0}, 52),
})
line(24, function(K)
	street(K, {at = {Sam = {-2.2, 25.4, 10, 25.4}, [CARP] = {3.4, 28.0, 0, 26}}, faces = {Sam = "determined", [CARP] = "creepy"}, n = 9})
end, function(K, S_)
	local t0 = S_.ev("knock24a") - S_.beat(1)
	for i, t in ipairs({S_.ev("knock24a"), S_.ev("knock24b"), S_.ev("knock24c")}) do
		fx(S_, t - 0.1, function() K.pose("Sam", i % 2 == 1 and "knockA" or "knockB", 0.08) end)
	end
end, "dusk", {
	fkf("FM_Knot", {-4.2, 3.6, 20.2}, {0, 3.5, FZ0}, 36),
	SAMV(1),
})
line(25, function(K)
	street(K, {at = {Sam = {-2.2, 25.4, 10, 25.4}, [CARP] = {3.4, 28.0, 0, 26}}, faces = {Sam = "worried", [CARP] = "creepy"}, n = 9})
end, function(K, S_) end, "dusk", {
	fk(CARP, {7, 5.2, 21.0}, {3.4, 4.8, 28.0}, 50),
	SAMV(3),
})
line(26, function(K)
	street(K, {at = {Sam = {-2.2, 25.4, 10, 25.4}, [CARP] = {3.4, 28.0, 0, 26}}, faces = {Sam = "sad", [CARP] = "creepy"}, n = 9})
end, function(K, S_)
	cue(K, S_, "Sam", 0.2, nil, "sad", "headdown")
end, "dusk", {
	SAMV(4),
})
line(27, function(K)
	street(K, {at = {Sam = {-2.2, 25.4, 10, 25.4}, [CARP] = {3.4, 28.0, 0, 26}}, faces = {Sam = "shocked", [CARP] = "creepy"}, n = 9})
end, function(K, S_)
	fx(S_, S_.ev("fall27") - S_.beat(1), function()
		local m = workspace.FX:FindFirstChild("BD_9"); if m then TS:Create(m.PrimaryPart, TweenInfo.new(0.5, Enum.EasingStyle.Quad), {CFrame = m.PrimaryPart.CFrame * CFrame.Angles(0, 0, math.rad(-90)) * CFrame.new(BH / 2, 0, 0)}):Play() end
	end)
end, "dusk", {
	fk({"Sam", CARP}, {-6, 6, 17}, {0, 4.4, 28}, 50),
})
line(28, function(K)
	street(K, {at = {Sam = {-2.2, 25.4, 10, 25.4}, [CARP] = {3.4, 28.0, 0, 26}}, faces = {Sam = "worried", [CARP] = "creepy"}, n = 8})
end, function(K, S_)
	for _, k in ipairs({8, 7}) do
		fx(S_, S_.ev("fall28") - S_.beat(1) + (8 - k) * 0.4, function()
			local m = workspace.FX:FindFirstChild("BD_" .. k); if m then TS:Create(m.PrimaryPart, TweenInfo.new(0.5, Enum.EasingStyle.Quad), {CFrame = m.PrimaryPart.CFrame - V3(0, BH + 1, 0)}):Play() end
		end)
	end
end, "dusk", {
	SAMV(2),
	react("Sam", 15),
})
line(29, function(K)
	street(K, {at = {Sam = {-2.2, 25.4, 10, 25.4}, [CARP] = {3.0, 27.0, -2, 27}}, faces = {Sam = "worried", [CARP] = "angry"}, n = 6})
end, function(K, S_)
	cue(K, S_, CARP, 0.3, nil, nil, "grab")
end, "dusk", {
	fk(CARP, {7, 5.2, 20.0}, {3.0, 5.0, 27}, 52),
	react(CARP, 20),
})
line(30, function(K)
	street(K, {at = {Sam = {-2.2, 25.4, 10, 25.4}, Juno = {2.2, 25.4, -10, 25.4}}, faces = {Sam = "worried", Juno = "sad"}, n = 4})
end, function(K, S_)
	for i, t in ipairs({S_.ev("knock30a"), S_.ev("knock30b"), S_.ev("knock30c")}) do
		fx(S_, t - 0.1, function() K.pose("Juno", i % 2 == 1 and "knockA" or "knockB", 0.08) end)
	end
end, "dusk", {
	fk("Juno", {-3.4, 4.8, 20.5}, {2.2, 4.6, 25.4}, 42),
	close("Sam", 25),
})
line(31, function(K)
	street(K, {at = {Sam = {-2.2, 25.4, 10, 25.4}, Juno = {2.2, 25.4, -10, 25.4}}, faces = {Sam = "sad", Juno = "cry"}, n = 4})
end, function(K, S_) end, "dusk", {
	fk("Juno", {-3.4, 5.4, 20.5}, {2.2, 5.6, 25.4}, 44),
})

---------------------------------------------------------------------------------------------------------- 32-34: the fall, Mom
line(32, function(K)
	street(K, {at = {Sam = {-2.2, 25.4, 10, 25.4}, Juno = {2.2, 25.4, -10, 25.4}, [CARP] = {3.4, 28.0, 0, 26}}, faces = {Sam = "shocked", Juno = "shocked", [CARP] = "angry"}, n = 4, hammer = true})
end, function(K, S_)
	fx(S_, S_.ev("collapse32") - S_.beat(1), function()
		for k = 1, 4 do
			local m = workspace.FX:FindFirstChild("BD_" .. k)
			if m then TS:Create(m.PrimaryPart, TweenInfo.new(0.6, Enum.EasingStyle.Quad), {CFrame = m.PrimaryPart.CFrame * CFrame.Angles(0, 0, math.rad((k % 2 == 0) and 90 or -90)) * CFrame.new((k % 2 == 0) and -BH / 2 or BH / 2, 0, 0) - V3(0, BH / 2, 0)}):Play() end
		end
	end)
	fx(S_, S_.ev("snap32") - S_.beat(1), function()
		local h = workspace.FX:FindFirstChild("FP_Hammer"); if h then local hd = h:FindFirstChild("Head"); if hd then for _, w in ipairs(hd:GetChildren()) do if w:IsA("WeldConstraint") then w:Destroy() end end hd.Anchored = false; hd.CanCollide = true end end
	end)
end, "dusk", {
	fk({"Sam", "Juno"}, {0, 6.2, 12.0}, {0, 5.0, 27.0}, 50),
	fk(CARP, {7, 5.2, 21.0}, {3.4, 5.0, 28.0}, 48),
})
line(33, function(K)
	street(K, {at = at4("Mom", 22, 31.5, 22, 20), faces = {Mom = "sad"}, n = 0, mom = true, sign = false})
end, function(K, S_)
	fx(S_, S_.beat(2) - 0.05, function() local r = rootOf("Mom"); r.Anchored = true; K.place("Mom", R(MOM.x - 5, MOM.z - 1.5), R(MOM.x, MOM.z + 4)); K.noFidget("Mom"); r.Anchored = false; K.walk("Mom", R(MOM.x, MOM.z), 5.5) end)
	for i, t in ipairs({S_.ev("knock33"), S_.ev("knock33") + 0.4}) do
		fx(S_, t - 0.1, function() K.pose("Mom", i % 2 == 1 and "knockA" or "knockB", 0.08) end)
	end
end, "dusk", {
	med("Mom", 20),
	MOMV("back"),
	MOMV("side"),
})
line(34, function(K)
	street(K, {at = at4("Mom", MOM.x, MOM.z, MOM.x, 70), faces = {Mom = "sad"}, n = 0, mom = true, sign = false})
	K.pose("Mom", "knockA", 0)
end, function(K, S_)
	fx(S_, S_.ev("knock34") + 0.5, function() K.pose("Mom", nil, 0.2); K.turn("Mom", R(MOM.x, MOM.z - 8)); K.face("Mom", "cry", 0.2) end)
	fx(S_, S_.ev("knock34") - S_.beat(1), function()
		local m = workspace.FX:FindFirstChild("MF_5")
		if m then
			local p = m.PrimaryPart; local c0 = p.CFrame
			TS:Create(p, TweenInfo.new(0.1, Enum.EasingStyle.Quad), {CFrame = c0 * CFrame.new(0, 0.8, 0)}):Play()
			task.delay(0.12, function() TS:Create(p, TweenInfo.new(0.15), {CFrame = c0}):Play() end)
			for i = 1, 6 do   -- dust puff from Mom's side
				local d = Instance.new("Part"); d.Shape = Enum.PartType.Ball; d.Size = V3(0.5, 0.5, 0.5); d.Color = C3(214, 204, 188); d.Material = Enum.Material.SmoothPlastic; d.Transparency = 0.2
				d.Anchored = true; d.CanCollide = false; d.CanQuery = false; d.Position = V3(p.Position.X + (i - 3.5) * 0.15, GY + 0.3, p.Position.Z - 0.6); d.Parent = workspace.FX
				TS:Create(d, TweenInfo.new(0.9), {Position = d.Position + V3((i - 3.5) * 0.35, 1.8, -0.8), Size = V3(1.6, 1.6, 1.6), Transparency = 1}):Play()
			end
		end
	end)
end, "dusk", {
	MOMV("back"),
	fkf("FM_MomBoard", {7.6, 3.4, 60.6}, {MOM.x + 0.4, 3.4, MOM.z + 1.6}, 38),
	MOMV("face"),
})

local BEATN = {[1] = 4, [2] = 3, [3] = 3, [4] = 3, [5] = 3, [6] = 4, [7] = 4, [8] = 2, [9] = 3, [10] = 3, [11] = 3, [12] = 2, [13] = 3, [14] = 3, [15] = 3, [16] = 2, [17] = 4, [18] = 4, [19] = 2, [20] = 4, [21] = 4, [22] = 2, [23] = 3, [24] = 4, [25] = 2, [26] = 3, [27] = 2, [28] = 4, [29] = 3, [30] = 2, [31] = 3, [32] = 3, [33] = 3, [34] = 3}
-- pad or trim each line's camera list to the generated beat count (alternate side views of the line's main actor fill extra beats)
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
			local alt = (i % 2 == 0) and 30 or -30
			bs[#bs + 1] = (who == "Sam" and n >= 23 and n <= 30) and SAMV(i % 4 + 1) or ((i % 3 == 0) and react(who, alt) or med(who, alt))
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
