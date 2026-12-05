-- "An Empty Chair Gets Filled At Six" (32 lines). Sets: EC dining room + yard, IF hall (line 2), Birch Street (line 4). Plan: PLAN.md.
-- Coordinates are EC-local (EC.R / EC.W). Camera side -z; screen-right = -x. Back door in the +x wall (z 0.5..9.5), yard beyond.
-- The Guest is a clone of Sam: always the "creepy" grin until line 26. Copies = copy(): Sam at t, Guest at t + LAG.
local V3 = Vector3.new
local C3 = Color3.fromRGB
local RS = game:GetService("ReplicatedStorage")
local EC = require(RS:WaitForChild("EC"))
local IF = require(RS:WaitForChild("IF"))
local R, W = EC.R, EC.W
local LAG = 0.5
local KIDS = {"Kid1", "Kid2", "Kid4", "Kid5", "Kid6", "Kid7"}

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
-- exact spot (K.place's spread rule would shove close actors): placed, then anchored and moved by hand until the next K.place / walk
local function spot(K, name, pos, look)
	K.place(name, pos, look); K.noFidget(name)
	local m = K.actor(name); local r = m.HumanoidRootPart
	local p = V3(pos.X, r.Position.Y, pos.Z)
	r.Anchored = true
	m:PivotTo(CFrame.lookAt(p, V3(look.X, p.Y, look.Z)) * r.CFrame:ToObjectSpace(m:GetPivot()))
end
local function sitAt(K, name, k)
	local seat, look = EC.seat(k)
	K.place(name, seat, look); K.noFidget(name)
	K.sit(name, seat + V3(0, 1.8, 0), look + V3(0, 1.8, 0))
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
local function copy(S_, t, fn) fx(S_, t, function() fn("Sam") end); fx(S_, t + LAG, function() fn("Guest") end) end   -- the half-second tell
local function fxPart(name, size, cf, color, mat, shape)
	local m = Instance.new("Model"); m.Name = name
	local p = Instance.new("Part"); p.Name = "Body"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	if shape then p.Shape = shape end
	p.Size = size; p.CFrame = cf; p.Color = color; p.Material = mat or Enum.Material.SmoothPlastic
	p.Parent = m; m.PrimaryPart = p; m.Parent = workspace.FX
	return m, p
end
local function board(name, cf, size, str)
	local m, p = fxPart(name, size, cf, C3(244, 232, 206), Enum.Material.Wood)
	local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Front; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 60; sg.Parent = p
	local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundTransparency = 1; t.Text = str; t.TextScaled = true
	t.Font = Enum.Font.GothamBlack; t.TextColor3 = C3(160, 36, 40); t.Parent = sg
	return m
end
-- steam: the Guest bursts into it (line 27)
local function steam(pos)
	local _, p = fxPart("EC_Steam", V3(2.5, 4, 2.5), CFrame.new(pos), C3(255, 255, 255)); p.Transparency = 1
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/smoke_main.dds"; e.Color = ColorSequence.new(C3(235, 238, 245))
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 1.2), NumberSequenceKeypoint.new(1, 3.6)})
	e.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(1, 1)})
	e.Lifetime = NumberRange.new(0.7, 1.5); e.Speed = NumberRange.new(1.5, 5); e.SpreadAngle = Vector2.new(60, 60); e.Rate = 0; e.Parent = p
	e:Emit(70)
end
-- the Guest's wink: hide one bold-face eye and draw a line over it
local function wink(K)
	local head = K.actor("Guest"):FindFirstChild("ClassicHead"); local plate = head and head:FindFirstChild("BoldPlate")
	local g = plate and plate:FindFirstChild("Bold"); if not g then return end
	local eye = g:FindFirstChild("Eye2"); if not eye then return end
	for _, n in ipairs({"Eye2", "Pupil2", "Lid2", "LidLine2"}) do local f = g:FindFirstChild(n); if f then f.Visible = false end end
	local l = Instance.new("Frame"); l.Name = "Wink"; l.AnchorPoint = eye.AnchorPoint; l.Position = eye.Position
	l.Size = UDim2.fromOffset(eye.Size.X.Offset, 18); l.BackgroundColor3 = C3(20, 14, 12); l.BorderSizePixel = 0; l.Rotation = -8; l.ZIndex = 3; l.Parent = g
end
local function hallDoor(shut, dur)   -- the IF hall door (hinge at x -3): open for line 2, slammed by Sam
	local d = IF.S().MomHall.Door
	local hinge = CFrame.new(IF.Hl(-3, 4, 2.2))
	local goal = hinge * CFrame.Angles(0, math.rad(shut and 0 or -100), 0) * CFrame.new(2.3, 0, 0)
	if (dur or 0) > 0 then game:GetService("TweenService"):Create(d, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {CFrame = goal}):Play() else d.CFrame = goal end
end

---------------------------------------------------------------------------------------------------------- staging
-- o.sit = {name = seat key}; o.at = {name = {pos, look}}; o.faces; o.clock; o.extra (the sting chair shows); o.noplate (Sam's place cleared)
-- Every line is self-contained. The Guest keeps its grin unless o.faces says otherwise.
local function stage(K, o)
	sunOff(); hideNames(); K.clearFX(); EC.reset()
	EC.clock(o.clock or "5:59")
	if o.extra then EC.extra(true) end
	local names = {}
	for n in pairs(o.sit or {}) do names[#names + 1] = n end
	for n in pairs(o.at or {}) do names[#names + 1] = n end
	K.only(table.unpack(names))
	for n, k in pairs(o.sit or {}) do sitAt(K, n, k) end
	for n, p in pairs(o.at or {}) do spot(K, n, p[1], p[2]); K.anim(n, "idle", 0) end
	for _, n in ipairs(names) do K.face(n, (o.faces and o.faces[n]) or (n == "Guest" and "creepy") or "neutral", 0) end
end
local function at(x, z, lx, lz) return {R(x, z), R(lx or x, lz or -20)} end
local FAMILY = {Mom = "mom", Dad = "dad", Juno = "juno"}
local function fam(extra) local t = table.clone(FAMILY); for k, v in pairs(extra or {}) do t[k] = v end return t end
local SAMSPOT = function() return at(4.8, -1.0, 3.0, -12) end   -- Sam beside the table, behind the Guest's shoulder
local function eat(K, S_, who, from, every)   -- a seated diner lifts a spoon on a rhythm
	local t = from
	while t < S_.dur do cue(K, S_, who, t, nil, nil, "reach"); cue(K, S_, who, t + 0.45, nil, nil, "none"); t += every end
end

---------------------------------------------------------------------------------------------------------- camera helpers
local function X(t, extra) for k, v in pairs(extra or {}) do t[k] = v end return t end
local function med(a, yaw, e) return X({frame = "medium", actor = a, angle = yaw or 0}, e) end
local function close(a, yaw, e) return X({frame = "close", actor = a, angle = yaw or 0, dist = 0.75}, e) end
local function react(a, yaw, e) return X({frame = "close", actor = a, angle = yaw or 0, react = true}, e) end
local function two(a, b, e) return X({frame = "medium", actors = {a, b}, side = V3(0, 0, -1)}, e) end
local function grp(list, e) return X({frame = "medium", actors = list, side = V3(0, 0, -1)}, e) end
local function ins(focus, fx_, fy, fz, e) return X({frame = "insert", focus = focus, from = V3(fx_, fy, fz)}, e) end
local function hand(e, a, la, fov, b, lb) return X({{0, W(table.unpack(a)), W(table.unpack(la)), fov}, {1, W(table.unpack(b or a)), W(table.unpack(lb or la)), fov}, linear = true}, e) end
local function clk(yaw) return ins("FM_ECClock", yaw or 0, 0, -1) end
-- computed hand keys: camera `dist` studs from the head along (dx, dz), 8% push-in. Head heights measured 2026-12-04 (studs above the floor):
-- seated kid 5.15, seated adult 5.6, standing Sam 4.56 / Mom 5.27 / extra 4.44. conv = the set's local -> world.
local function hk(subj, x, y, z, dx, dz, dist, o)
	o = o or {}
	local conv = o.conv or W
	local n = math.sqrt(dx * dx + dz * dz); dx, dz = dx / n, dz / n
	local cx, cy, cz, ly = x + dx * dist, y + (o.lift or 0.2), z + dz * dist, y + (o.dy or 0)
	local look = conv(x, ly, z)
	local from = conv(cx, cy, cz)
	local k = {{0, from, look, o.fov or 40}, {1, from:Lerp(look, 0.08), look, o.fov or 40}, linear = true}
	if type(subj) == "table" then k.actors = subj else k.actor = subj end
	k.tight = true   -- checked on heads: cropped arms are intended (waves sit high enough to stay in)
	return k
end
local function CU(subj, x, y, z, dx, dz, o) return hk(subj, x, y, z, dx, dz, 9.6, o) end                 -- head about 30%
local function RE(subj, x, y, z, dx, dz, o) return hk(subj, x, y, z, dx, dz, 7.4, o) end                 -- face-filling react
local function MD(subj, x, y, z, dx, dz, o) o = o or {}; o.dy = o.dy or -1.0; return hk(subj, x, y, z, dx, dz, o.dist or 13, o) end
local function fk(subj, a, l, fov, o)   -- verified on stills: from a to look point l, 8% push, never replaced by the planner
	local conv = (o and o.conv) or W
	local from, look = conv(a[1], a[2], a[3]), conv(l[1], l[2], l[3])
	local k = {{0, from, look, fov}, {1, from:Lerp(look, 0.08), look, fov}, linear = true, trust = true}
	if type(subj) == "table" then k.actors = subj else k.actor = subj end
	return k
end
local function mg(dx, d) return fk({"Mom", "Guest"}, {3.4 + dx * d, 6.8, 6.8 - d}, {3.4, 4.9, 6.8}, 42) end   -- Mom holding the Guest, always from the front
local function hall(x, y, z) return IF.Hl(x, y, z) end
-- the family at the table, and Sam beside it (front, screen-left of the Guest)
local function guest(f, o) return f("Guest", 2.2, 5.15, 6.6, (o and o.dx) or -0.12, -1, o) end
local function sam(f, o) return f("Sam", 4.8, 4.56, -1.0, (o and o.dx) or -0.3, -0.95, o) end
local function mom(f, o) return f("Mom", 7.0, 5.6, 3.0, (o and o.dx) or -0.75, -0.66, o) end
local function dad(f, o) return f("Dad", -7.0, 5.6, 3.0, (o and o.dx) or 0.75, -0.66, o) end
local function seat(f, o) return f("Sam", 2.2, 5.15, 6.6, (o and o.dx) or -0.12, -1, o) end   -- Sam back in the chair
local function juno(f, o) return f("Juno", -3.0, 5.15, 6.6, (o and o.dx) or 0.12, -1, o) end
local function table_(o) o = o or {}; return hk({"Mom", "Guest"}, o.x or 1.5, 4.8, 5.5, o.dx or 0, -1, o.dist or 17.5, {lift = 3.2, fov = o.fov or 46}) end
local function stitchCU(f) return hk("Guest", 2.2, 6.2, 6.6, -0.05, -1, f or 12, {lift = -0.4, dy = 0.4, fov = 44}) end
-- Birch Street (line 4): extras stand in a wide row
local function stc(x, y, z) return IF.St(x, y, z) end
local function kid(n, x, z, f, o) o = o or {}; o.conv = stc; return f(n, x, 4.44, z, o.dx or 0.1, -1, o) end
local KX = {{0, 22}, {-6, 24}, {6, 24.5}, {-12, 22.5}, {12, 22.5}, {3, 30}}   -- Kid1, 2, 4, 5, 6, 7

--<TIMING>
local CUE = {
}
local TALK = {
	[2] = {{"Sam", 0.83, 0.61, "ec2_1"}},
	[6] = {{"Mom", 2.22, 0.79, "ec6_1"}},
	[18] = {{"Mom", 2.88, 0.56, "ec18_1"}},
	[20] = {{"Mom", -0.20, 1.29, "ec20_1"}},
	[26] = {{"Sam", 1.31, 1.76, "ec26_1"}},
	[28] = {{"Mom", 0.84, 1.85, "ec28_1"}},
}
--</TIMING>

local CAM = {
	[1] = {{{0, W(10.07, 6.24, -13.55), W(5.17, 5.08, 4.0), 34}, {1, W(9.68, 6.15, -12.15), W(5.17, 5.08, 4.0), 34}, actors = {"Sam", "Guest"}, tight = true, trust = true, linear = true},
		hk("Sam", 7.4, 4.56, -1.9, 0.15, -1, 7.4), clk(), guest(RE)},
	[2] = {fk("Sam", {0, 5.0, -3.6}, {0, 4.6, 4.4}, 38, {conv = hall}), fk("Sam", {-3.2, 3.6, -3.5}, {0, 4.4, 4.4}, 40, {conv = hall}), fk("Sam", {9.5, 5.6, 6.5}, {0, 4.0, 2.6}, 46, {conv = hall})},
	[3] = {med("Sam", 10), guest(RE, {dx = 0.2}), close("Sam", 0)},
	[4] = {hk("Kid1", 0, 4.4, 23, 0.05, -1, 24, {conv = stc, lift = 2.4, fov = 50}), kid("Kid2", -6, 24, MD, {dx = 0.2}), kid("Kid4", 6, 24.5, CU, {dx = -0.2}),
		{{0, stc(-3, 2.6, 9), stc(-3, 2.0, 17), 36}, {1, stc(-3, 2.55, 9.6), stc(-3, 2.0, 17), 36}, focus = "EC_41", linear = true}, kid("Kid1", 0, 22, MD, {dx = -0.3, dist = 10})},
	[5] = {juno(CU), table_(), sam(CU, {dx = 0.1}), dad(MD)},
	[6] = {mom(CU), hk({"Mom", "Guest"}, 4.6, 5.2, 5.0, -0.2, -1, 17, {lift = 2.6, fov = 46}), hk("Sam", 4.8, 4.56, -1.0, -0.3, -0.95, 7.4, {lift = -0.6})},
	[7] = {hk({"Dad", "Sam"}, -5.6, 4.8, 1.2, 0.1, -1, 15, {lift = 1.4, fov = 44}), dad(CU, {dx = 0.9}), hk({"Dad", "Sam"}, -5.6, 4.8, 1.2, 0.4, -1, 14, {lift = 1.0, fov = 44})},
	[8] = {juno(CU), ins("FM_ECPeas", 0.2, 0.7, -1), hk({"Juno", "Guest"}, -0.4, 5.0, 6.6, 0, -1, 15, {lift = 1.6, fov = 44}), juno(MD, {dx = 0.4})},
	[9] = {guest(MD), guest(CU, {dx = 0.15}), guest(RE)},
	[10] = {sam(CU), sam(MD, {dx = 0.25}), guest(MD, {dx = -0.35})},
	[11] = {clk(-0.4), fk({"Sam", "Guest"}, {6.5, 11.5, -5.0}, {2.8, 3.8, 9.0}, 36), fk("Guest", {7.5, 10.0, -2.5}, {4.6, 3.0, 8.8}, 30),
		hk("Guest", 4.8, 3.2, 8.6, -0.3, -1, 13, {lift = 6.5, fov = 40})},
	[12] = {hk("Mom", 4.7, 5.27, 7.4, -0.5, -0.87, 11, {lift = 1.4}), hk({"Mom", "Guest"}, 3.4, 5.0, 6.8, -0.1, -1, 13, {lift = 1.8, fov = 44}), mg(-0.3, 11)},
	[13] = {hk({"Mom", "Guest"}, 3.4, 5.0, 6.8, 0.1, -1, 15, {lift = 1.8, fov = 44}), hk("Sam", -4.4, 4.56, -1.0, 0.25, -0.97, 7.4), mg(0.25, 10.5)},
	[14] = {hk("Sam", -4.4, 4.56, -1.0, 0.1, -1, 12, {dy = -1.0}), hk({"Mom", "Guest"}, 3.4, 5.0, 6.8, -0.1, -1, 12, {lift = 1.8, fov = 44}), guest(RE)},
	[15] = {hk("Sam", 9.5, 3.0, 9.5, -0.35, -0.94, 11, {lift = 5.5}), guest(MD), hk("Sam", 9.5, 3.0, 9.5, -0.2, -1, 8, {lift = 4.4}),
		guest(CU, {dx = 0.3})},
	[16] = {hk({"Sam", "Guest"}, 4.1, 4.0, -1.5, 0, -1, 13.5, {lift = 1.0, fov = 54}), hk({"Sam", "Guest"}, 4.1, 4.2, -1.5, -0.2, -1, 13, {lift = 0.8, fov = 54}),
		hk("Sam", 6.2, 4.56, -1.5, -0.1, -1, 9)},
	[17] = {hk("Sam", 4.8, 4.56, -1.0, -0.3, -0.95, 9.6, {lift = -0.6}), mom(CU, {dx = -0.9}), sam(MD, {dx = 0.2})},
	[18] = {hk({"Mom", "Guest"}, 3.4, 5.0, 6.8, -0.1, -1, 14, {lift = 1.8, fov = 44}), mg(-0.28, 10), hk("Sam", -4.4, 4.56, -1.0, 0.2, -1, 7.4, {lift = -0.6})},
	[19] = {clk(), hk("Sam", 5.2, 4.56, 8.4, -0.1, -1, 12, {lift = 1.8, dy = -0.6}), hk({"Sam", "Guest"}, 3.9, 4.6, 9.0, 0, -1, 17, {lift = 2.8, fov = 44})},
	[20] = {mom(CU), med("Sam", 40), fk({"Sam", "Guest"}, {11.5, 6.8, -8.0}, {11.0, 3.8, 6.0}, 48)},
	[21] = {two("Sam", "Guest", {dist = 1.25}), two("Sam", "Guest", {dist = 1.1, pad = 2})},
	[22] = {hand({actor = "Sam"}, {31, 4.2, 1.5}, {22, 4.6, 3.6}, 55, {30, 4.3, 1.8}, {22, 4.8, 3.6}),   -- from the yard: Sam in the lit doorway
		two("Sam", "Guest", {side = V3(0, 0, -1)}), close("Guest", 70), med("Sam", 70)},
	[23] = {fk("Sam", {19.2, 5.6, 3.0}, {25.0, 4.3, 3.0}, 46), fk({"Sam", "Guest"}, {9.0, 6.5, 1.0}, {20.0, 4.0, 4.6}, 44),
		{{0, W(34, 6, 14), W(21, 4.4, 6), 44}, {1, W(33, 5.8, 13.4), W(21, 4.4, 6), 44}, actor = "Guest", tight = true, linear = true}},
	[24] = {fk("Sam", {-1.0, 10.0, -3.0}, {7.5, 3.4, 9.4}, 46), clk(), seat(CU, {dx = -0.05})},
	[25] = {clk(-0.5), fk({"Sam", "Guest"}, {4.3, 6.6, -3.2}, {3.3, 4.8, 7.6}, 46), seat(CU, {dx = 0.3})},
	[26] = {fk("Guest", {5.0, 6.4, 0.0}, {4.6, 4.8, 9.2}, 34), seat(CU, {dx = -0.1}), fk("Guest", {5.0, 7.4, -2.5}, {4.6, 4.8, 9.2}, 36), fk("Guest", {5.0, 6.0, 2.2}, {4.6, 4.8, 9.2}, 32)},
	[27] = {hk("Sam", 3.4, 4.8, 8.0, 0.05, -1, 13, {lift = 3.4, fov = 44}), seat(CU)},
	[28] = {hk("Mom", 6.8, 5.27, 6.6, -0.45, -0.9, 9.6), hk({"Mom", "Sam"}, 4.5, 5.0, 6.6, -0.1, -1, 14, {lift = 1.6, fov = 44}),
		hk("Mom", 6.8, 5.27, 6.6, -0.6, -0.8, 7.4)},
	[29] = {hk({"Mom", "Sam"}, 3.6, 5.0, 6.7, 0, -1, 14, {lift = 1.6, fov = 44}), hk("Mom", 5.0, 5.27, 6.9, -0.4, -0.92, 9, {lift = 1.4}), seat(CU, {dx = -0.25})},
	[30] = {hk({"Sam", "Juno"}, -0.4, 5.0, 6.6, 0, -1, 17, {lift = 3.0, fov = 46}), juno(CU), seat(MD, {dx = -0.3})},
	[31] = {hk("Mom", -6.8, 5.27, -1.6, 0.7, -0.7, 11, {lift = 2.2, dy = -1.0}), ins("FM_ECPlate", 0.2, 0.8, -1), hk("Mom", -6.8, 5.27, -1.6, 0.9, -0.45, 8.5)},
	[32] = {clk(), fk("Sam", {-9.8, 8.6, -9.0}, {-3.4, 2.4, -0.6}, 44), seat(RE), fk("Sam", {-3.0, 9.5, -12.5}, {-3.5, 2.6, 0.0}, 40)},
}
-- END CAM

local SPEC = {SET_KEEP = {"EC", "IF", "Street"}}
local function line(n, setup, run, look) SPEC[n] = {setup = setup, run = run, beats = CAM[n], look = look or "if_dinner"} end

---------------------------------------------------------------------------------------------------------- 1-3: replaced
local function opening(K, o)
	o = o or {}
	stage(K, {sit = fam({Guest = "sam"}), at = {Sam = at(7.4, -1.9, 9.8, -13)}, clock = o.clock or "5:59", faces = {Sam = "scared", Mom = "glee", Dad = "neutral", Juno = "stare"}})
end
line(1, function(K) opening(K) end, function(K, S_)
	fx(S_, 0.05, function() K.wave("Sam", 2.6) end)
	eat(K, S_, "Guest", 0.1, 1.4); eat(K, S_, "Dad", 0.6, 1.7)
	cue(K, S_, "Mom", S_.beat(3), "agree", nil, nil)
end)
line(2, function(K)
	stage(K, {at = {Sam = {IF.Hl(0, 0, 4.4), IF.Hl(0, 0, -10)}}, faces = {Sam = "angry"}}); hallDoor(false)
end, function(K, S_)
	cue(K, S_, "Sam", 0.05, "louder", "angry", nil)
	cue(K, S_, "Sam", S_.beat(3) - 0.35, nil, nil, "shove")
	fx(S_, S_.beat(3) + 0.1, function() hallDoor(true, 0.3) end)
end, "if_bed")
line(3, function(K)
	stage(K, {sit = fam({Guest = "sam"}), at = {Sam = at(-13.6, 14.4, -6, 2)}, clock = "5:59", faces = {Sam = "neutral"}})
end, function(K, S_)
	local b2, b3 = S_.beat(2), S_.beat(3)
	go(K, S_, 0.05, "Sam", R(-12.4, 10.5), 4)                                -- steps in from the stairs
	cue(K, S_, "Sam", b2 - 0.1, nil, "shocked", nil)
	fx(S_, b2 + 0.1, function() K.pose("Guest", "shakeL", 0.5) end)          -- it turns its head to him
	cue(K, S_, "Sam", b3, nil, "scared", "flinch")
end)

---------------------------------------------------------------------------------------------------------- 4: forty-one chairs
line(4, function(K)
	sunOff(); hideNames(); IF.reset(); K.clearFX()   -- reset hides the street crowd of another video
	K.only(table.unpack(KIDS))
	for i, n in ipairs(KIDS) do
		local x, z = KX[i][1], KX[i][2]
		spot(K, n, IF.St(x, 0, z), IF.St(x, 0, -10)); K.face(n, "blank", 0)
		fxPart("EC_T" .. i, V3(1.8, 2.2, 1.8), CFrame.new(IF.St(x + 2.7, 1.1, z + 0.6)), C3(150, 100, 66), Enum.Material.Wood)
		local _, l = fxPart("EC_L" .. i, V3(0.6, 0.8, 0.6), CFrame.new(IF.St(x + 2.7, 2.6, z + 0.6)), C3(255, 214, 140), Enum.Material.Neon)
		local pl = Instance.new("PointLight"); pl.Color = C3(255, 206, 140); pl.Range = 11; pl.Brightness = 1.6; pl.Parent = l
	end
	board("EC_41", CFrame.new(IF.St(-3, 2.0, 17)), V3(3.4, 2.2, 0.3), "FILLED\n41 CHAIRS")
end, function(K, S_)
	for i, n in ipairs(KIDS) do fx(S_, 0.05 + i * 0.07, function() K.wave(n, 1 + (i % 3) * 0.25) end) end
end, "if_street")

---------------------------------------------------------------------------------------------------------- 5-9: nobody sees him
local function dinner(K, o)
	o = o or {}
	local faces = {Sam = o.sam or "worried", Mom = o.mom or "glee", Dad = "neutral", Juno = o.juno or "stare"}
	stage(K, {sit = fam({Guest = "sam"}), at = {Sam = SAMSPOT()}, clock = o.clock or "6:00", faces = faces})
end
line(5, function(K) dinner(K, {clock = "6:00"}) end, function(K, S_)
	eat(K, S_, "Dad", 0.2, 1.3); eat(K, S_, "Guest", 0.7, 1.5); eat(K, S_, "Mom", 1.1, 1.8)
	cue(K, S_, "Sam", S_.beat(3) - 0.1, nil, "scared", "reach")
	cue(K, S_, "Sam", S_.beat(4), nil, "sad", nil)
end)
line(6, function(K) dinner(K) end, function(K, S_)
	cue(K, S_, "Mom", 0.1, nil, "glee", "reach")                             -- serves it
	eat(K, S_, "Guest", 0.8, 1.2)
	cue(K, S_, "Sam", S_.beat(3) - 0.1, nil, "sad", nil)
end)
line(7, function(K)
	stage(K, {sit = fam({Guest = "sam"}), at = {Sam = at(-4.4, -0.6, -7, -6)}, clock = "6:00", faces = {Sam = "scared", Mom = "glee", Dad = "neutral", Juno = "stare"}})
end, function(K, S_)
	fx(S_, 0.05, function() K.wave("Sam", 2.8) end)
	eat(K, S_, "Dad", 0.1, 0.9)                                             -- Dad keeps chewing
	cue(K, S_, "Sam", S_.beat(3), nil, "cry", nil)
end)
line(8, function(K) dinner(K, {juno = "suspicious", sam = "worried"}) end, function(K, S_)
	local b2, b3 = S_.beat(2), S_.beat(3)
	fx(S_, 0.2, function() K.pose("Juno", "shakeL", 0.3) end)                 -- Juno looks at the Guest
	cue(K, S_, "Juno", b3 - 0.1, nil, "suspicious", "straight")
	fx(S_, S_.beat(4) - 0.2, function() K.pose("Juno", "shakeR", 0.3) end)    -- ... then at Sam: only she sees both
	eat(K, S_, "Guest", b2, 1.2)
	cue(K, S_, "Sam", S_.beat(4), nil, "glee", nil)
end)
line(9, function(K)
	dinner(K, {juno = "scared"}); K.pose("Guest", "headdown", 0)
end, function(K, S_)
	cue(K, S_, "Guest", 0.15, nil, nil, "none")                              -- looks up
	cue(K, S_, "Guest", S_.beat(2) - 0.15, nil, nil, "stiff")                -- tilts its head the way Sam does
	cue(K, S_, "Sam", S_.beat(3), nil, "shocked", "flinch")
end)

---------------------------------------------------------------------------------------------------------- 10-14: the plan backfires
line(10, function(K) dinner(K, {sam = "determined", clock = "5:57"}) end, function(K, S_)
	cue(K, S_, "Sam", 0.1, nil, "determined", nil)
	eat(K, S_, "Guest", 0.4, 1.3)
	cue(K, S_, "Sam", S_.beat(3) - 0.2, nil, "smirk", "reach")
end)
line(11, function(K)
	stage(K, {sit = fam({Guest = "sam"}), at = {Sam = at(0.2, 9.6, 3, 2)}, clock = "5:58", faces = {Sam = "determined", Mom = "glee", Juno = "stare"}})
	K.pose("Sam", "reach", 0)
end, function(K, S_)
	local b2, b3 = S_.beat(2), S_.beat(3)
	fx(S_, b2 + 0.2, function()                                              -- the yank
		K.pose("Sam", "pull", 0.12); EC.chair("sam", 0, 3.2, 0.25)
		spot(K, "Guest", R(4.8, 8.8), R(4.8, -10)); K.pose("Guest", "flop", 0.1); K.face("Guest", "shocked", 0)
	end)
	cue(K, S_, "Mom", b3, nil, "shocked", "flinch")
	fx(S_, b3 + 0.1, function() K.talk("Guest", 0.9) end)                     -- screams in Sam's voice
end)
local function onChair(K, faces)   -- Guest back in the chair, Mom crouched behind holding it
	stage(K, {sit = {Dad = "dad", Juno = "juno", Guest = "sam"}, at = {Mom = at(4.7, 7.4, 2.2, 5), Sam = at(-4.4, -1.0, -1, -12)}, clock = "6:00", faces = faces})
	K.pose("Mom", "reachL", 0)
end
line(12, function(K)
	onChair(K, {Mom = "shocked", Sam = "shocked", Juno = "stare"})
	fxPart("EC_Soup", V3(0.5, 1.1, 1.1), CFrame.new(W(4.4, 4.2, 6.4)) * CFrame.Angles(0, 0, math.rad(90)), C3(214, 120, 52), nil, Enum.PartType.Cylinder)
end, function(K, S_)
	local soup = workspace.FX.EC_Soup.Body
	soup.Anchored = false                                                    -- she drops the soup
	cue(K, S_, "Mom", S_.beat(2) - 0.1, nil, "worried", "carry")
	fx(S_, S_.beat(3), function() K.face("Mom", "sad", 0.2) end)
end)
line(13, function(K) onChair(K, {Mom = "sad", Sam = "sad", Juno = "stare"}); K.pose("Mom", "carry", 0) end, function(K, S_)
	cue(K, S_, "Mom", S_.beat(2) - 0.1, nil, "glee", nil)
	cue(K, S_, "Sam", S_.beat(3) - 0.1, nil, "cry", nil)
end)
line(14, function(K) onChair(K, {Mom = "glee", Sam = "angry", Juno = "worried"}); K.pose("Mom", "carry", 0) end, function(K, S_)
	cue(K, S_, "Sam", 0.1, "point", "angry", nil)
	fx(S_, math.max(0.2, S_.beat(3) + 0.15), function() wink(K) end)
end)

---------------------------------------------------------------------------------------------------------- 15-18: the lag
line(15, function(K)
	stage(K, {sit = {Guest = "sam"}, at = {Sam = at(9.5, 9.5, 2.2, 6)}, clock = "6:00", faces = {Sam = "sad"}})
	K.pose("Sam", "flop", 0); EC.lamp(0.6)
end, function(K, S_)
	eat(K, S_, "Guest", 0.2, 1.0)                                             -- eats his dessert
	cue(K, S_, "Sam", S_.beat(3) - 0.1, nil, "suspicious", "lookup")
end)
line(16, function(K)
	stage(K, {at = {Sam = at(6.2, -1.5, 6.2, -20), Guest = at(2.0, -1.5, 2.0, -20)}, clock = "6:00", faces = {Sam = "suspicious"}})
	EC.lamp(0.6)
end, function(K, S_)
	local b2, b3 = S_.beat(2), S_.beat(3)
	copy(S_, 0.1, function(n) K.wave(n, 1.6) end)
	copy(S_, b2 - 0.1, function(n) K.wave(n, 0); K.pose(n, "flinch", 0.15) end)   -- rubs the eyes
	copy(S_, b3 + 0.3, function(n) K.pose(n, nil, 0.2) end)
	cue(K, S_, "Sam", S_.beat(4) - 0.1, nil, "shocked", nil)
end)
line(17, function(K) dinner(K, {clock = "6:00", sam = "sad", mom = "neutral"}) end, function(K, S_)
	cue(K, S_, "Sam", 0.2, nil, "cry", nil)
	fx(S_, S_.beat(3), function() K.turn("Mom", R(12, 12)) end)              -- looks right past him
end)
line(18, function(K) onChair(K, {Mom = "glee", Sam = "cry", Juno = "sad"}) end, function(K, S_)
	cue(K, S_, "Mom", 0.3, nil, "glee", "carry")
	cue(K, S_, "Sam", S_.beat(3) - 0.1, nil, "sad", nil)
end)

---------------------------------------------------------------------------------------------------------- 19-23: lead it out
line(19, function(K)
	stage(K, {sit = fam({Guest = "sam"}), at = {Sam = at(5.2, 8.4, 5.2, -10)}, clock = "5:57", faces = {Sam = "neutral", Juno = "stare", Mom = "glee"}})
end, function(K, S_)
	local b2, b3 = S_.beat(2), S_.beat(3)
	go(K, S_, b2, "Sam", R(6.0, 10.8), 5)                                    -- one step back
	fx(S_, b2 + LAG, function() spot(K, "Guest", R(2.2, 8.6), R(2.2, -10)); EC.chair("sam", 0, 0.6, 0.2) end)   -- half a second later it stands
	fx(S_, math.max(b3, b2 + LAG + 0.2), function() rootOf("Guest").Anchored = false; K.walk("Guest", R(2.2, 10.8), 5) end)
	fx(S_, b2 + 0.7, function() K.turn("Sam", R(4.5, -10)) end)   -- facing the room again
	fx(S_, math.max(b3, b2 + LAG + 0.2) + 0.6, function() K.turn("Guest", R(2.2, -10)) end)
end)
line(20, function(K)
	stage(K, {sit = fam(), at = {Sam = at(8.0, 9.8, 14, 4), Guest = at(7.4, 13.0, 14, 7)}, clock = "5:58", faces = {Sam = "worried", Mom = "worried", Juno = "stare"}})
end, function(K, S_)
	local b2 = S_.beat(2)
	cue(K, S_, "Mom", 0.1, nil, "worried", "reach")
	copy(S_, b2 - 0.1, function(n) rootOf(n).Anchored = false; K.walk(n, n == "Sam" and R(12.5, 3.2) or R(11.6, 7.4), 5) end)
end)
line(21, function(K)
	stage(K, {sit = fam(), at = {Sam = at(12.6, 3.0, 18, 3.0), Guest = at(12.6, 7.4, 18, 7.4)}, clock = "5:58", faces = {Sam = "determined", Mom = "worried", Juno = "stare"}})
end, function(K, S_)
	local b2 = S_.beat(2)
	copy(S_, 0.05, function(n) rootOf(n).Anchored = false; K.walk(n, V3(R(15.8, 0).X, 0, R(0, n == "Sam" and 3.0 or 7.4).Z), 4.5) end)
	copy(S_, b2 + 0.1, function(n) K.pose(n, "reach", 0.15) end)             -- opens the door; it turns a handle in empty air
	fx(S_, b2 + 0.35, function() EC.door(true, 0.6) end)
end)
line(22, function(K)
	stage(K, {sit = fam(), at = {Sam = at(16.0, 3.0, 30, 3.0), Guest = at(16.0, 7.2, 30, 7.2)}, clock = "5:59", faces = {Sam = "determined", Mom = "worried"}})
	EC.door(true, 0)
end, function(K, S_)
	copy(S_, 0.1, function(n) rootOf(n).Anchored = false; K.walk(n, V3(R(25, 0).X, 0, R(0, n == "Sam" and 3.0 or 7.2).Z), 6) end)
end, "if_street")
line(23, function(K)
	stage(K, {sit = fam(), at = {Sam = at(25, 3.0, 40, 3.0), Guest = at(25, 7.2, 40, 7.2)}, clock = "5:59", faces = {Sam = "scared", Mom = "worried"}})
	EC.door(true, 0)
end, function(K, S_)
	local b2, b3 = S_.beat(2), S_.beat(3)
	fx(S_, 0.15, function() K.turn("Sam", R(10, 3.0)); K.face("Sam", "determined", 0) end)   -- spins
	go(K, S_, b2 - 0.3, "Sam", R(13, 3.0), 15)
	fx(S_, 0.15 + LAG, function() K.turn("Guest", R(10, 7.2)) end)           -- it spins late
	go(K, S_, b3, "Guest", R(15, 7.2), 12)
end, "if_street")

---------------------------------------------------------------------------------------------------------- 24-27: the chair is full
line(24, function(K)
	stage(K, {sit = fam(), at = {Sam = at(13, 9.4, 2.2, 8.4), Guest = at(17, 7.2, 10, 9)}, clock = "5:59", faces = {Sam = "determined", Mom = "shocked", Juno = "shocked"}})
	EC.door(true, 0)
end, function(K, S_)
	local b2, b3 = S_.beat(2), S_.beat(3)
	go(K, S_, 0.02, "Sam", R(3.4, 9.0), 17)                                  -- slides across the floor
	fx(S_, 0, function() EC.clock("5:59:58") end)
	fx(S_, math.max(b2, b3 - 0.1), function() sitAt(K, "Sam", "sam"); K.face("Sam", "scared", 0) end)
end)
local function full(K, faces, from)   -- Sam in the chair, the Guest behind it with nowhere to sit
	stage(K, {sit = fam({Sam = "sam"}), at = {Guest = from or at(4.6, 9.2, 4.8, -10)}, clock = "6:00", faces = faces})
end
line(25, function(K) full(K, {Sam = "worried", Mom = "shocked", Juno = "shocked"}, at(11, 9.6, 4.6, 9.2)) end, function(K, S_)
	go(K, S_, 0.1, "Guest", R(4.6, 9.2), 9)                                 -- it arrives too late
	cue(K, S_, "Guest", S_.beat(2), nil, nil, "reach")                       -- reaches for a seat that is taken
	cue(K, S_, "Sam", S_.beat(3) - 0.1, nil, "angry", nil)
end)
line(26, function(K) full(K, {Sam = "determined", Juno = "shocked"}) end, function(K, S_)
	local b2 = S_.beat(2)
	cue(K, S_, "Guest", 0.35, nil, "shocked", nil)                           -- the smile slips
	cue(K, S_, "Sam", b2, nil, "determined", nil)
	cue(K, S_, "Guest", S_.beat(3), nil, "worried", "flinch")
end)
line(27, function(K) full(K, {Sam = "shocked", Guest = "shocked", Juno = "shocked"}) end, function(K, S_)
	fx(S_, 0.35, function() steam(W(4.6, 3.6, 9.2)) end)
	fx(S_, 0.55, function() K.offstage("Guest") end)
	cue(K, S_, "Sam", S_.beat(2), nil, "worried", nil)
end)

---------------------------------------------------------------------------------------------------------- 28-32: home, and the sting
local function home(K, faces, mom)
	stage(K, {sit = {Dad = "dad", Juno = "juno", Sam = "sam"}, at = {Mom = mom or at(6.8, 6.6, 2.2, 6.4)}, clock = "6:01", faces = faces})
end
line(28, function(K)
	home(K, {Mom = "shocked", Sam = "worried", Juno = "glee"})
	fxPart("EC_Spoon", V3(0.15, 0.15, 1.2), CFrame.new(W(6.0, 4.4, 5.6)), C3(214, 214, 224), Enum.Material.Metal)
end, function(K, S_)
	workspace.FX.EC_Spoon.Body.Anchored = false
	cue(K, S_, "Mom", S_.beat(2) - 0.1, nil, "worried", "reach")
	cue(K, S_, "Sam", S_.beat(3), nil, "glee", nil)
end)
line(29, function(K) home(K, {Mom = "cry", Sam = "shocked", Juno = "glee"}, at(5.0, 6.9, 2.2, 6.4)); K.pose("Mom", "carry", 0) end, function(K, S_)
	cue(K, S_, "Mom", S_.beat(2) - 0.1, nil, "glee", nil)
	cue(K, S_, "Sam", S_.beat(3) - 0.1, nil, "glee", nil)
end)
line(30, function(K)
	stage(K, {sit = fam({Sam = "sam"}), clock = "6:00", faces = {Mom = "glee", Sam = "glee", Juno = "glee", Dad = "glee"}})
end, function(K, S_)
	eat(K, S_, "Sam", 0.2, 1.1); eat(K, S_, "Juno", 0.7, 1.3); eat(K, S_, "Dad", 0.4, 1.5)
end)
line(31, function(K)
	stage(K, {sit = {Dad = "dad", Juno = "juno", Sam = "sam"}, at = {Mom = at(-6.8, -1.6, -4.0, -6)}, clock = "5:59", extra = true, faces = {Mom = "neutral", Sam = "neutral"}})
end, function(K, S_)
	cue(K, S_, "Mom", 0.1, nil, nil, "reach")                                 -- sets one extra place
	cue(K, S_, "Mom", S_.beat(3) - 0.2, nil, "worried", "none")
end)
line(32, function(K)
	stage(K, {sit = fam({Sam = "sam"}), clock = "6:00", extra = true, faces = {Mom = "neutral", Sam = "neutral", Juno = "neutral", Dad = "neutral"}})
end, function(K, S_)
	local b2, b3 = S_.beat(2), S_.beat(3)
	fx(S_, b2 + 0.15, function() EC.chair("extra", -0.4, -2.8, 1.0) end)      -- the chair pulls itself out
	cue(K, S_, "Sam", b3 - 0.1, nil, "scared", nil)
	cue(K, S_, "Juno", b3 + 0.2, nil, "scared", nil)
end)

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
