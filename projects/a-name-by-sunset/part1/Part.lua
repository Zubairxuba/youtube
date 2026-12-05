-- "Every Broken Thing Needs A Name By Sunset" (32 lines). Sets: EC kitchen (1-8, 29-32), Birch Street = Set.Street + CAL clock post (9-28). Plan: PLAN.md.
-- Kitchen coordinates are EC-local (EC.R / EC.W; camera side -z; screen-right = -x). Street coordinates are MN.R(x, z) world.
local V3 = Vector3.new
local C3 = Color3.fromRGB
local RS = game:GetService("ReplicatedStorage")
local EC = require(RS:WaitForChild("EC"))
local MN = require(RS:WaitForChild("MN"))
local MBX = require(RS:WaitForChild("MBX"))
local CAL = require(RS:WaitForChild("CAL"))
local R, W = EC.R, EC.W
local function ST(x, z) return V3(x, 0.5, z) end   -- Birch Street WORLD coordinates (Set.Street sits at z -250)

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
	local m0 = K.actor(name)
	if not m0 or not m0:FindFirstChild("HumanoidRootPart") then warn("SPOT missing root: " .. name .. " parent=" .. tostring(m0 and m0.Parent) .. " kids=" .. tostring(m0 and #m0:GetChildren())) end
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
local function mark(name, pos)   -- invisible focus target for an insert
	local _, p = fxPart(name, V3(1, 1, 1), CFrame.new(pos), C3(255, 255, 255)); p.Transparency = 1; p.CastShadow = false
end
local function label(p, str, color, bg, font, face)
	local g = Instance.new("SurfaceGui"); g.Face = face or Enum.NormalId.Front; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud = 80; g.LightInfluence = 0.3; g.Parent = p
	local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundTransparency = bg and 0 or 1
	if bg then t.BackgroundColor3 = bg end
	t.TextScaled = true; t.TextWrapped = true; t.Text = str; t.Font = font or Enum.Font.GothamBlack; t.TextColor3 = color; t.Parent = g
	return t
end

---------------------------------------------------------------------------------------------------------- props
local BLUE = C3(60, 110, 200)
local function vase(cf, whole)   -- the blue vase; cf = its base centre. whole=false -> shards
	local m = Instance.new("Model"); m.Name = "BV_Vase"; m.Parent = workspace.FX
	if whole then
		local b = Instance.new("Part"); b.Name = "Body"; b.Shape = Enum.PartType.Cylinder; b.Size = V3(2.0, 1.7, 1.7); b.CFrame = cf * CFrame.new(0, 1.0, 0) * CFrame.Angles(0, 0, math.rad(90))
		b.Color = BLUE; b.Material = Enum.Material.Glass; b.Reflectance = 0.1; b.Anchored = true; b.CanCollide = false; b.CanQuery = false; b.Parent = m
		local n = b:Clone(); n.Name = "Neck"; n.Size = V3(1.1, 0.8, 0.8); n.CFrame = cf * CFrame.new(0, 2.3, 0) * CFrame.Angles(0, 0, math.rad(90)); n.Parent = m
		local rim = b:Clone(); rim.Name = "Rim"; rim.Size = V3(0.2, 1.1, 1.1); rim.CFrame = cf * CFrame.new(0, 2.8, 0) * CFrame.Angles(0, 0, math.rad(90)); rim.Parent = m
		m.PrimaryPart = b
	else
		local rng = Random.new(7)
		for i = 1, 22 do
			local p = Instance.new("Part"); p.Name = "Shard"; p.Size = V3(0.3 + rng:NextNumber() * 0.5, 0.08, 0.3 + rng:NextNumber() * 0.5)
			p.CFrame = cf * CFrame.new((rng:NextNumber() - 0.5) * 4.6, 0.06, (rng:NextNumber() - 0.5) * 3.6) * CFrame.Angles(0, rng:NextNumber() * 6, 0)
			p.Color = BLUE; p.Material = Enum.Material.Glass; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.Parent = m
		end
		local big = Instance.new("Part"); big.Name = "Body"; big.Size = V3(1.3, 0.5, 0.9); big.CFrame = cf * CFrame.new(0.4, 0.3, 0.2) * CFrame.Angles(0.5, 0.3, 0.2)
		big.Color = BLUE; big.Material = Enum.Material.Glass; big.Anchored = true; big.CanCollide = false; big.CanQuery = false; big.Parent = m; m.PrimaryPart = big
	end
	return m
end
local function slip(cf, str)
	local _, p = fxPart("BV_Slip", V3(1.5, 0.05, 1.0), cf, C3(250, 244, 226), Enum.Material.Fabric)
	local t = label(p, str, C3(30, 28, 40), nil, Enum.Font.Kalam, Enum.NormalId.Top); t.Rotation = 0
	return p
end
-- the Collector: Grey restyled (tall, gray raincoat, white cracked head). Idempotent.
local function collector(K, placed)
	local m = K.actor("Grey")
	if not m:GetAttribute("Col") then
		m:SetAttribute("Col", true)
		m:ScaleTo(1.28)
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("BasePart") and not d:FindFirstAncestorOfClass("Accessory") then
				local n = d.Name
				if n == "Head" or n == "ClassicHead" then d.Color = C3(246, 244, 240); d.Material = Enum.Material.SmoothPlastic
				elseif n ~= "HumanoidRootPart" and n ~= "BoldPlate" then d.Color = C3(88, 94, 104); d.Material = Enum.Material.Fabric end
			elseif d:IsA("Shirt") or d:IsA("Pants") or d:IsA("ShirtGraphic") then d:Destroy() end
		end
	end
	return m
end
local function cracks(K)   -- black crack lines on the Collector's face plate
	local head = K.actor("Grey"):FindFirstChild("ClassicHead"); local plate = head and head:FindFirstChild("BoldPlate")
	local g = plate and plate:FindFirstChild("Bold"); if not g or g:FindFirstChild("Crack1") then return end
	local function line(n, x, y, w, h, rot)
		local f = Instance.new("Frame"); f.Name = n; f.AnchorPoint = Vector2.new(0.5, 0.5); f.Position = UDim2.fromScale(x, y); f.Size = UDim2.fromScale(w, h)
		f.BackgroundColor3 = C3(20, 18, 22); f.BorderSizePixel = 0; f.Rotation = rot; f.ZIndex = 6; f.Parent = g
	end
	line("Crack1", 0.34, 0.2, 0.025, 0.42, 18); line("Crack2", 0.30, 0.45, 0.02, 0.25, -30); line("Crack3", 0.66, 0.3, 0.02, 0.5, -14); line("Crack4", 0.7, 0.62, 0.02, 0.22, 35)
end

---------------------------------------------------------------------------------------------------------- staging
local SHELF = {x = -17.4, y = 6.25, z = 8.1}   -- the vase's place on the kitchen shelf (EC-local)
local function shelfStatues(on)
	for _, n in ipairs({"SamStatue", "HaleSon"}) do
		local m = workspace.Cast:FindFirstChild(n)
		if m then
			m:SetAttribute("NoBlink", true)   -- glazed statues never blink
			if on[n] then
				local p = on[n]; m:PivotTo(CFrame.lookAt(W(p[1], 7.2, p[2]), W(0, 7.2, p[2])))
				for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true end end
				m.Parent = workspace.Cast
			else m:PivotTo(CFrame.new(260, -40, 226)) end
		end
	end
end
-- kitchen stage. o.at = {name = {pos, look}}; o.faces; o.vase = "whole" | "shards" | nil; o.hale / o.sam = statues shown; o.card = fridge card on; o.collector = window figure
local function kit(K, o)
	sunOff(); hideNames(); K.clearFX(); EC.reset()
	EC.clock(o.clock or "4:20"); EC.samPlace(false); EC.extra(false)
	local set = workspace.Set.EC
	-- the rule on the wall (retexted cross-stitch), sunset-orange window
	local st, fr = set:FindFirstChild("Stitch"), set:FindFirstChild("StitchFrame")
	if st then
		st.Size = V3(4.8, 2.5, 0.1); st.CFrame = CFrame.new(W(0.8, 7.45, 15.4)); fr.Size = V3(5.4, 3.1, 0.3); fr.CFrame = CFrame.new(W(0.8, 7.45, 15.6))
		local t = st:FindFirstChildWhichIsA("SurfaceGui", true); if t then t.T.Text = "EVERY BROKEN THING\nNEEDS A NAME\nBY SUNSET" end
	end
	local ji = 0
	for _, d in ipairs(set:GetChildren()) do if d.Name == "Jar" then d.Transparency = (ji == 2) and 0 or 1; ji += 1 end end
	local gl = set:FindFirstChild("Glass")
	if gl then gl.Color = C3(236, 120, 52); gl.Material = Enum.Material.SmoothPlastic; gl.Transparency = o.collector and 0.5 or 0 end
	local names = {}
	for n in pairs(o.at or {}) do names[#names + 1] = n end
	if o.collector then names[#names + 1] = "Grey" end
	K.only(table.unpack(names))
	for n, p in pairs(o.at or {}) do spot(K, n, p[1], p[2]); K.anim(n, "idle", 0) end
	for n, f in pairs(o.faces or {}) do K.face(n, f, 0) end
	if o.collector then
		collector(K); spot(K, "Grey", W(11, 0, 14.0), W(11, 0, -20)); K.anim("Grey", "idle", 0); K.face("Grey", "creepy", 0); cracks(K)
	end
	-- props
	if o.vase == "whole" then vase(CFrame.new(W(SHELF.x, SHELF.y, SHELF.z)), true)
	elseif o.vase == "shards" then vase(CFrame.new(W(-11.5, 0.5, 7.0)), false) end
	if o.vase == "shelf" then vase(CFrame.new(W(SHELF.x, SHELF.y, SHELF.z)), true) end
	shelfStatues({HaleSon = o.hale and {-17.0, 3.3} or nil, SamStatue = o.sam and {-17.0, 4.6} or nil})
	if o.card then
		local _, p = fxPart("BV_Card", V3(2.2, 3.0, 0.1), CFrame.new(W(16.2, 4.4, 13.1)), C3(250, 240, 214), Enum.Material.Fabric)
		label(p, "BREAK IT?\nNAME IT.\nSLIP IN THE\nMAILBOX\nBEFORE\nSUNSET", C3(150, 30, 36), nil, Enum.Font.GothamBlack, Enum.NormalId.Front)
		-- Front faces -Z in local; the fridge front looks toward the camera side (-z world-local)
		p.CFrame = CFrame.new(W(16.2, 4.4, 13.1))
	end
	mark("FM_Shards", W(-11.5, 0.8, 7.0)); mark("FM_Card", W(16.2, 4.4, 13.1)); mark("FM_Vase", W(SHELF.x, SHELF.y + 1.2, SHELF.z))
	mark("FM_Hale", W(-17.0, 7.2, 3.3)); mark("FM_SamSt", W(-17.0, 7.2, 4.6))
end
local function at(x, z, lx, lz) return {R(x, z), R(lx or x, lz or -20)} end

-- street stage. o.at = {name = {pos, look}}; o.box = mailbox state; o.slip = slip lying on the street
local MB = ST(-2, -223.4)
local function street(K, o)
	sunOff(); hideNames(); K.clearFX()
	local calset = workspace.Set:FindFirstChild("CAL")
	if calset then   -- the calendar and the square's crowd are not in this story
		for _, n in ipairs({"Calendar", "Cards", "Doors", "Figures", "Crowd", "Square", "Stand", "Cell", "Crack"}) do
			local c = calset:FindFirstChild(n); if c then for _, d in ipairs(c:GetDescendants()) do if d:IsA("BasePart") then d.Transparency = 1; d.CanQuery = false end if d:IsA("SurfaceGui") then d.Enabled = false end end end
		end
	end
	local names = {}
	for n in pairs(o.at or {}) do names[#names + 1] = n end
	K.only(table.unpack(names))
	for n, p in pairs(o.at or {}) do spot(K, n, p[1], p[2]); K.anim(n, "idle", 0) end
	for n, f in pairs(o.faces or {}) do K.face(n, f, 0) end
	if o.at and o.at.Grey then collector(K); K.face("Grey", o.faces and o.faces.Grey or "creepy", 0); cracks(K) end
	local _, mp = fxPart("BV_Mail", V3(0.1, 0.1, 0.1), CFrame.new(MB), C3(255, 255, 255)); mp.Transparency = 1
	local mbs = workspace.Set:FindFirstChild("Mailboxes"); local old = mbs and mbs:FindFirstChild("MB_SLIP"); if old then old:Destroy() end
	MBX.build("SLIP", MB, V3(0, 0, -1), C3(60, 90, 160), {flagUp = o.flagUp})
	if o.sealed then local _, w = fxPart("BV_Wax", V3(0.9, 0.5, 0.35), CFrame.new(MB + V3(0, 4.2, -1.6)), C3(150, 20, 24), Enum.Material.SmoothPlastic, Enum.PartType.Ball); end
	mark("FM_Box", MB + V3(0, 4.4, -1.6)); mark("FM_Wax", MB + V3(0, 4.2, -1.6)); mark("FM_Clock", ST(-23, -242) + V3(0, 21, 0))
	mark("FM_Door", ST(-26, -216) + V3(0, 3, -1))
end
local function sx(x, z, lx, lz) return {ST(x, z), ST(lx or x, lz or -300)} end

---------------------------------------------------------------------------------------------------------- camera helpers
local function X(t, extra) for k, v in pairs(extra or {}) do t[k] = v end return t end
local function med(a, yaw, e) return X({frame = "medium", actor = a, angle = yaw or 0}, e) end
local function close(a, yaw, e) return X({frame = "close", actor = a, angle = yaw or 0, dist = 0.75}, e) end
local function react(a, yaw, e) return X({frame = "close", actor = a, angle = yaw or 0, react = true}, e) end
local function two(a, b, e) return X({frame = "medium", actors = {a, b}, side = V3(0, 0, -1)}, e) end
local function ins(focus, fx_, fy, fz, e) return X({frame = "insert", focus = focus, from = V3(fx_, fy, fz)}, e) end
local function prof(a, e) return X({frame = "medium", actor = a, angle = "profile"}, e) end
local function fk(subj, a, l, fov, o, conv)
	conv = conv or W
	local from, look = conv(a[1], a[2], a[3]), conv(l[1], l[2], l[3])
	local k = {{0, from, look, fov}, {1, from:Lerp(look, 0.08), look, fov}, linear = true, trust = true}
	if type(subj) == "table" then k.actors = subj else k.actor = subj end
	return k
end

--<TIMING>
local CUE = {
}
local TALK = {
	[7] = {{"Juno", 2.41, 0.80, "bv7_1"}, {"Juno", 3.93, 0.75, "bv7_2"}},
	[12] = {{"Juno", 1.20, 1.00, "bv12_1"}, {"Sam", 2.20, 0.64, "bv12_2"}, {"Sam", 3.20, 1.14, "bv12_3"}},
	[26] = {{"Sam", 0.13, 0.46, "bv26_1"}, {"Sam", 1.10, 1.53, "bv26_2"}},
	[28] = {{"Grey", 0.17, 0.36, "bv28_1"}, {"Grey", 0.85, 1.16, "bv28_2"}},
	[32] = {{"Mom", 1.22, 2.15, "bv32_1"}},
}
--</TIMING>

local CAM = {}
local SPEC = {SET_KEEP = {"EC", "Street", "CAL"}}
local function line(n, setup, run, look, beats) SPEC[n] = {setup = setup, run = run, beats = beats, look = look or "if_dinner"} end

---------------------------------------------------------------------------------------------------------- 1-8: the kitchen
line(1, function(K)
	kit(K, {at = {Sam = at(0.8, 12.4, 0.8, -20)}, faces = {Sam = "scared"}, vase = "shards", collector = true, clock = "4:20"})
end, function(K, S_)
	cue(K, S_, "Sam", S_.beat(4) - 0.1, nil, "shocked", "clutch")
end, "if_dinner", {
	fk("Sam", {-0.6, 6.7, 3.4}, {0.8, 6.2, 12.4}, 46),
	med("Grey", 25),
	react("Sam", 8),
})
line(2, function(K)
	kit(K, {at = {Sam = at(-13.9, 5.9, -20, 5.9)}, faces = {Sam = "worried"}, vase = "whole"})
	K.pose("Sam", "reach", 0)
end, function(K, S_)
	local tHit = S_.ev("vase2")
	fx(S_, tHit - 0.5, function()   -- the vase tips off the shelf and falls
		local v = workspace.FX:FindFirstChild("BV_Vase"); if not v then return end
		for _, p in ipairs(v:GetChildren()) do p.Anchored = false; p.CanCollide = true end
	end)
	fx(S_, tHit, function()
		local v = workspace.FX:FindFirstChild("BV_Vase"); if v then v:Destroy() end
		vase(CFrame.new(W(-15.2, 0.5, 8.0)), false)
	end)
	cue(K, S_, "Sam", tHit, nil, "shocked", "flinch")
end, "if_dinner", {
	prof("Sam"),
	ins("FM_Vase", 1, 0.2, -0.35),
	close("Sam", 25, {react = true}),
})
line(3, function(K)
	kit(K, {at = {Juno = at(11.8, 9.0, 13, -20), Sam = at(2.0, 8.0, 3, -20)}, faces = {Juno = "stare", Sam = "worried"}, card = true, vase = "shards"})
end, function(K, S_)
	cue(K, S_, "Juno", 0.2, nil, "stare", "shove")
	cue(K, S_, "Juno", S_.beat(2) - 0.1, nil, nil, "none")
end, "if_dinner", {
	close("Juno", 20),
	ins("FM_Card", 0, 0.05, -1),
	two("Juno", "Sam"),
})
line(4, function(K)
	kit(K, {at = {Sam = at(3.0, 7.0, 3, -20), Juno = at(7.5, 7.0, 3, -20)}, faces = {Sam = "scared", Juno = "stare"}, card = true, vase = "shards", collector = true})
end, function(K, S_)
	cue(K, S_, "Sam", S_.beat(2), nil, "scared", "flinch")
end, "if_dinner", {
	med("Grey", -20),
	react("Sam", 10),
	close("Grey", 15),
})
line(5, function(K)
	kit(K, {at = {Juno = at(7.0, 7.0, 3, -20), Sam = at(2.0, 7.0, 3, -20)}, faces = {Juno = "stare", Sam = "worried"}, vase = "shards"})
end, function(K, S_)
	fx(S_, 0.3, function() K.pose("Juno", "shakeL", 0.3) end)
	fx(S_, S_.beat(2) - 0.1, function() K.pose("Juno", "shakeR", 0.3) end)
end, "if_dinner", {
	close("Juno", 15),
	two("Juno", "Sam", {dist = 1.1}),
	close("Sam", 20),
	close("Juno", -15),
})
line(6, function(K)
	kit(K, {at = {Juno = at(-13.4, 6.0, -20, 6.0), Sam = at(-8.0, 3.0, -20, 6)}, faces = {Juno = "worried", Sam = "sad"}, hale = true, vase = "shards"})
	K.pose("Juno", "holdcard", 0)
end, function(K, S_)
	cue(K, S_, "Sam", S_.beat(3) - 0.1, nil, "scared", nil)
end, "if_dinner", {
	prof("Juno"),
	react("Sam", 0),
	ins("FM_Hale", 0.9, 0.2, -0.4),
})
line(7, function(K)
	kit(K, {at = {Juno = at(-2.0, 10.0, -2, -20), Sam = at(4.0, 6.0, -2, 10)}, faces = {Juno = "scared", Sam = "worried"}, vase = "shards"})
end, function(K, S_)
	fx(S_, 0.2, function() K.pose("Juno", "clutch", 0.3) end)
	cue(K, S_, "Sam", S_.beat(3) - 0.2, nil, "scared", "flinch")
end, "if_dinner", {
	close("Juno", 20),
	med("Juno", -20),
	close("Juno", 10),
	close("Sam", 15),
	react("Sam", -15),
})
line(8, function(K)
	kit(K, {at = {Sam = at(10.4, 11.0, 11, 20)}, faces = {Sam = "worried"}, vase = "shards", clock = "4:20"})
end, function(K, S_)
	cue(K, S_, "Sam", S_.beat(3) - 0.1, nil, "scared", nil)
	fx(S_, S_.beat(3) - 0.15, function() K.turn("Sam", W(10.4, 0, -20)) end)
end, "if_dinner", {
	fk("Sam", {10.2, 5.4, 6.2}, {10.4, 4.9, 11.0}, 42),
	fk("Sam", {6.0, 6.0, 5.0}, {11.0, 6.4, 15.6}, 46),
	react("Sam", 10),
})

---------------------------------------------------------------------------------------------------------- 9-13: Birch Street
local LEO = sx(-26, -224.5, -26, -216)
line(9, function(K)
	street(K, {at = {Sam = sx(-46, -229, -26, -229)}, faces = {Sam = "determined"}})
end, function(K, S_)
	go(K, S_, 0.1, "Sam", ST(-31, -229), 11)
end, "sp_dusk", {
	prof("Sam"),
	med("Sam", 40, {dist = 1.5}),
})
line(10, function(K)
	street(K, {at = {Leo = LEO, Sam = sx(-12, -233, -26, -224)}, faces = {Leo = "grin", Sam = "worried"}})
end, function(K, S_)
	go(K, S_, 0.1, "Sam", ST(-18, -229), 5)
	cue(K, S_, "Leo", S_.beat(2) - 0.1, nil, "sly", "reach")
end, "sp_dusk", {
	med("Leo", 35),
	close("Leo", 30),
	prof("Sam"),
})
line(11, function(K)
	street(K, {at = {Sam = sx(-20, -227, -26, -224), Leo = sx(-26, -224.5, -30, -224)}, faces = {Sam = "scared", Leo = "grin"}})
end, function(K, S_)
	cue(K, S_, "Sam", 0.1, nil, nil, "reach")
	fx(S_, S_.beat(2) - 0.1, function() slip(CFrame.new(ST(-19.2, -226.0) + V3(0, 3.6, 0)), "LEO"); mark("FM_Slip", ST(-19.2, -226.0) + V3(0, 3.6, 0)) end)
end, "sp_dusk", {
	close("Sam", 35),
	ins("FM_Slip", 0, 1, -0.3),
	close("Sam", -30),
	ins("FM_Slip", 0.3, 1, -0.3),
})
line(12, function(K)
	street(K, {at = {Sam = sx(-16, -227, -8, -227), Juno = sx(-18.5, -227, -8, -227)}, faces = {Sam = "determined", Juno = "worried"}})
end, function(K, S_)
	cue(K, S_, "Juno", 0.2, nil, nil, "grab")
	cue(K, S_, "Juno", S_.beat(2), nil, "angry", nil)
	cue(K, S_, "Sam", S_.beat(3) - 0.1, nil, "determined", nil)
end, "sp_dusk", {
	two("Juno", "Sam"),
	close("Juno", 25),
	close("Sam", 25),
	med("Sam", -20),
})
line(13, function(K)
	street(K, {at = {Sam = sx(-12, -227, -2, -227), Juno = sx(-14.5, -227.5, -2, -227)}, faces = {Sam = "scared", Juno = "worried"}})
end, function(K, S_)
	go(K, S_, 0.1, "Sam", ST(-4, -227), 6)
	fx(S_, S_.beat(2) - 0.1, function() MBX.flag("SLIP", true, 0.25) end)
end, "sp_dusk", {
	prof("Sam"),
	ins("FM_Box", -0.7, 0.2, -1),
})

---------------------------------------------------------------------------------------------------------- 14-21: he comes
line(14, function(K)
	street(K, {flagUp = true, at = {Sam = sx(-5, -228, -2, -240)}, faces = {Sam = "scared"}})
end, function(K, S_)
	fx(S_, 0.2, function() CAL.clock("6:59", 0) end)
	cue(K, S_, "Sam", S_.beat(2) - 0.1, nil, "shocked", "flinch")
end, "cal_eve", {
	med("Sam", 20),
	ins("FM_Clock", 0, -0.2, -1),
	react("Sam", 10),
})
line(15, function(K)
	street(K, {flagUp = true, at = {Grey = sx(-23.5, -241.5, -23.5, -270), Sam = sx(-5, -228, -23, -241)}, faces = {Grey = "creepy", Sam = "scared"}})
end, function(K, S_)
	fx(S_, 0.2, function() K.pose("Grey", "stiff", 0.6) end)
	cue(K, S_, "Sam", S_.beat(2) - 0.1, nil, "shocked", "flinch")
end, "cal_eve", {
	fk("Grey", {-18, 3.2, -246.2}, {-23.5, 7.0, -241.5}, 46, nil, function(x, y, z) return MN.O + V3(x, y - 0.5, z + 250) end),
	ins("FM_Clock", 0.3, -0.2, -1),
	fk("Grey", {-14, 2.4, -247}, {-23.5, 8.0, -241.5}, 52, nil, function(x, y, z) return MN.O + V3(x, y - 0.5, z + 250) end),
})
line(16, function(K)
	street(K, {flagUp = true, at = {Grey = sx(-23.5, -241.5, -26, -224), Sam = sx(-5, -228, -23, -241)}, faces = {Grey = "creepy", Sam = "scared"}})
end, function(K, S_)
	go(K, S_, 0.1, "Grey", ST(-24, -229), 3.4)
end, "cal_eve", {
	med("Grey", 35, {dist = 1.4}),
	prof("Grey"),
	close("Grey", 30),
})
line(17, function(K)
	street(K, {flagUp = true, at = {Grey = sx(-26, -221, -26, -216), Sam = sx(-12, -228, -26, -221)}, faces = {Grey = "creepy", Sam = "scared"}})
end, function(K, S_)
	fx(S_, 0.3, function() K.pose("Grey", "knockA", 0.1) end)
	fx(S_, 0.9, function() K.pose("Grey", "knockB", 0.1) end)
	fx(S_, 1.5, function() K.pose("Grey", "knockA", 0.1) end)
	cue(K, S_, "Sam", S_.beat(2) - 0.1, nil, "scared", "flinch")
end, "cal_eve", {
	prof("Grey"),
	ins("FM_Door", 0, 0, -1),
	close("Sam", 20),
})
line(18, function(K)
	street(K, {flagUp = true, at = {Grey = sx(-26, -221, -26, -216), Rosie = sx(-26, -217.5, -26, -224), Leo = sx(-30, -226, -26, -222)}, faces = {Grey = "creepy", Rosie = "shocked", Leo = "scared"}})
end, function(K, S_)
	cue(K, S_, "Rosie", S_.beat(2) - 0.1, nil, "blank", nil)
	go(K, S_, S_.beat(2), "Rosie", ST(-31, -217.5), 3)
end, "cal_eve", {
	close("Rosie", 15),
	med("Rosie", 25),
	react("Rosie", -10),
	med("Rosie", -30),
})
line(19, function(K)
	street(K, {flagUp = true, at = {Grey = sx(-26, -222.5, -26, -226), Leo = sx(-26, -225.5, -26, -222), Sam = sx(-12, -228, -26, -222)}, faces = {Grey = "creepy", Leo = "scared", Sam = "scared"}})
end, function(K, S_)
	fx(S_, 0.2, function() K.pose("Grey", "reachL", 0.3) end)
	fx(S_, S_.beat(2) - 0.4, function() K.turn("Grey", ST(-12, -228)) end)
end, "cal_eve", {
	two("Grey", "Leo", {dist = 1.2}),
	close("Grey", 20),
	react("Grey", 20),
	close("Sam", 15),
})
line(20, function(K)
	street(K, {flagUp = true, at = {Sam = sx(-12, -228, -26, -222), Grey = sx(-24, -224.5, -12, -228)}, faces = {Sam = "shocked", Grey = "creepy"}})
end, function(K, S_)
	cue(K, S_, "Sam", S_.beat(2) - 0.1, nil, "scared", "stiff")
end, "cal_eve", {
	react("Sam", 5),
	close("Sam", -20),
	prof("Sam"),
	med("Sam", -15),
})
line(21, function(K)
	street(K, {flagUp = true, at = {Sam = sx(-12, -228, -26, -222), Grey = sx(-21, -226, -12, -228)}, faces = {Sam = "scared", Grey = "creepy"}})
end, function(K, S_)
	cue(K, S_, "Sam", 0.1, nil, nil, "pockets")
	go(K, S_, 0.4, "Grey", ST(-15, -227.5), 3.4)
end, "cal_eve", {
	med("Sam", 30),
	med("Grey", 30, {dist = 1.4}),
})

---------------------------------------------------------------------------------------------------------- 22-28: the chase and the true name
line(22, function(K)
	street(K, {flagUp = true, at = {Sam = sx(-14, -227.5, -4, -227.5), Grey = sx(-21, -227.5, -4, -227.5)}, faces = {Sam = "scared", Grey = "creepy"}})
end, function(K, S_)
	go(K, S_, 0.1, "Sam", ST(-4.5, -227.5), 12)
	go(K, S_, 0.1, "Grey", ST(-12, -227.5), 3.6)
end, "cal_eve", {
	med("Sam", 35),
	two("Sam", "Grey", {dist = 1.4}),
	close("Sam", -30),
	prof("Grey"),
})
line(23, function(K)
	street(K, {flagUp = true, at = {Sam = sx(-5, -227, -2, -226), Grey = sx(-14, -227.5, -5, -227)}, faces = {Sam = "scared", Grey = "creepy"}, sealed = true})
end, function(K, S_)
	cue(K, S_, "Sam", 0.1, nil, nil, "pull")
	go(K, S_, 0.3, "Grey", ST(-9.5, -227.5), 3.4)
end, "cal_eve", {
	med("Sam", 25),
	prof("Sam"),
	med("Sam", 35),
})
line(24, function(K)
	street(K, {flagUp = true, at = {Sam = sx(-5, -227, -14, -227.5), Grey = sx(-9.5, -227.5, -5, -227), Juno = sx(22, -222, -2, -227)}, faces = {Sam = "scared", Grey = "creepy", Juno = "scared"}, sealed = true})
end, function(K, S_)
	fx(S_, 0.1, function() K.talk("Juno", 1.2) end)
	fx(S_, S_.beat(2) - 0.3, function() K.pose("Grey", "reach", 0.4) end)
end, "cal_eve", {
	react("Juno", 15),
	fk({"Sam", "Grey"}, {-3.0, 6.2, -233.5}, {-6.5, 5.0, -227.3}, 40, nil, function(x, y, z) return MN.O + V3(x, y - 0.5, z + 250) end),
})
line(25, function(K)
	street(K, {flagUp = true, at = {Sam = sx(-5, -227, -14, -227.5), Grey = sx(-8.8, -227.5, -5, -227)}, faces = {Sam = "determined", Grey = "creepy"}, sealed = true})
	K.pose("Grey", "reach", 0)
end, function(K, S_)
	cue(K, S_, "Sam", S_.beat(2) - 0.4, nil, nil, "none")
end, "cal_eve", {
	close("Sam", 25),
	med("Grey", 30),
})
line(26, function(K)
	street(K, {flagUp = true, at = {Sam = sx(-5, -227, -14, -227.5), Grey = sx(-8.8, -227.5, -5, -227), Leo = sx(-26, -224.5, -5, -227)}, faces = {Sam = "determined", Grey = "creepy", Leo = "scared"}, sealed = true})
end, function(K, S_)
	cue(K, S_, "Sam", 0.2, nil, "angry", "clutch")
end, "cal_eve", {
	react("Sam", 15),
	two("Sam", "Leo", {dist = 1.3}),
})
line(27, function(K)
	street(K, {flagUp = true, at = {Sam = sx(-5, -227, -14, -227.5), Grey = sx(-8.0, -227.5, -5, -227)}, faces = {Sam = "shocked", Grey = "grin"}, sealed = true})
	K.pose("Grey", "reach", 0)
end, function(K, S_)
	cue(K, S_, "Grey", S_.beat(2) - 0.1, nil, "grin", "none")
end, "cal_eve", {
	med("Grey", 160, {dist = 1.3}),
	react("Sam", 15),
	react("Grey", 15),
})
line(28, function(K)
	street(K, {flagUp = true, at = {Sam = sx(-5, -227, -14, -227.5), Grey = sx(-8.0, -227.5, -5, -227)}, faces = {Sam = "shocked", Grey = "grin"}, sealed = true})
end, function(K, S_)
	cue(K, S_, "Sam", S_.beat(2) - 0.1, nil, "scared", nil)
end, "cal_eve", {
	close("Grey", 20),
	react("Sam", 15),
})

---------------------------------------------------------------------------------------------------------- 29-32: the shelf
local function glaze(on)
	local m = workspace.Cast:FindFirstChild("SamStatue"); if not m then return end
	m:SetAttribute("glaze", on)
end
line(29, function(K)
	kit(K, {at = {Sam = at(-8.0, 5.0, -20, 5.0)}, faces = {Sam = "scared"}, vase = "shards", clock = "5:00"})
	K.pose("Sam", "holdup", 0)
end, function(K, S_)
	fx(S_, S_.ev("click29") - 0.1, function()   -- shards click together
		local v = workspace.FX:FindFirstChild("BV_Vase"); if v then v:Destroy() end
		vase(CFrame.new(W(-11.5, 0.5, 7.0)), true)
	end)
	fx(S_, S_.ev("stiff29") - 0.3, function()   -- Sam goes stiff and glaze-white
		local m = K.actor("Sam")
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then d.Reflectance = 0.28; d.Material = Enum.Material.SmoothPlastic end
		end
		K.pose("Sam", "stiff", 0.8); K.face("Sam", "scared", 0)
	end)
end, "if_dinner", {
	med("Sam", 20),
	ins("FM_Shards", 0.7, 0.8, -0.7),
	close("Sam", 15),
	react("Sam", 8),
})
line(30, function(K)
	kit(K, {at = {Mom = at(-13.0, 5.6, -20, 5.6)}, faces = {Mom = "glee"}, vase = "shelf", clock = "5:00", hale = true})
	K.pose("Mom", "carry", 0)
end, function(K, S_)
	cue(K, S_, "Mom", S_.beat(2) - 0.1, nil, nil, "none")
end, "if_dinner", {
	prof("Mom"),
	ins("FM_Vase", 1, 0.3, -0.35),
})
line(31, function(K)
	kit(K, {at = {Juno = at(-12.8, 6.4, -20, 6.4)}, faces = {Juno = "cry"}, vase = "shelf", clock = "5:00", hale = true, sam = true})
	K.pose("Juno", "reach", 0)
end, function(K, S_)
	cue(K, S_, "Juno", S_.beat(2) - 0.1, nil, "cry", "armrub")
end, "if_dinner", {
	prof("Juno"),
	ins("FM_SamSt", 0.9, 0.2, -0.4),
	close("Juno", 20),
})
line(32, function(K)
	kit(K, {at = {Mom = at(-12.0, 4.0, -20, 4.0)}, faces = {Mom = "glee"}, vase = "shelf", clock = "5:00", hale = true, sam = true})
end, function(K, S_)
	cue(K, S_, "Mom", 0.1, nil, nil, "clutch")
end, "if_dinner", {
	close("Mom", 20),
	close("Mom", -15),
	ins("FM_SamSt", 0.9, 0.2, -0.4),
})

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
