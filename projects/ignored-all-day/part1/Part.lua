-- "Whoever Is Ignored All Day Gets Erased" (31 lines). Sets: LK Hall (1, 13, 18-27), RC kitchen (2), MN street (3-6, 29, 30),
-- RC Room Nine (7-12, 28), YD lunch tables (14-15), runtime library (16-17), IF bedroom (31). Plan: PLAN.md. Props: IAProps.
local V3 = Vector3.new
local C3 = Color3.fromRGB
local CF = CFrame.new
local CFA = CFrame.Angles
local RS = game:GetService("ReplicatedStorage")
local TS = game:GetService("TweenService")
local Run = game:GetService("RunService")
local MN = require(RS:WaitForChild("MN"))
local LK = require(RS:WaitForChild("LK"))
local RC = require(RS:WaitForChild("RC"))
local IF = require(RS:WaitForChild("IF"))
local IA = require(RS:WaitForChild("IAProps"))
local T = require(RS:WaitForChild("Timeline"))

local FL = 0.9
local ORG = {hall = V3(0, 0, 200), kit = V3(80, 0, 100), r9 = V3(0, 0, 100), st = V3(0, 0, -250), yd = V3(0, 0, -120), lib = V3(160, 0, 100), bed = V3(420, 0, 300)}
local function w(e, x, h, z) local o = ORG[e]; return V3(o.X + x, FL + h, o.Z + z) end   -- world point: local x, height above floor, local z
local function ease(u) return u * u * (3 - 2 * u) end

---------------------------------------------------------------------------------------------------------- basics
local conns, extras, faded, ER = {}, {}, {}, nil
local function hb(fn) local c; c = Run.Heartbeat:Connect(function() if fn() then c:Disconnect() end end); conns[#conns + 1] = c; return c end
local function fx(S, t, f) S.at(math.max(0, t), f) end
local function bt(S, k, d) local ok, v = pcall(S.beat, k); return (ok and type(v) == "number") and v or d end
local function ev(S, id, d) local ok, v = pcall(S.ev, id); return (ok and type(v) == "number") and v or d end
local function sunOff()
	local L = game:GetService("Lighting")
	local sky = L:FindFirstChildOfClass("Sky"); if sky then sky.CelestialBodiesShown = false end
	local sr = L:FindFirstChildOfClass("SunRaysEffect"); if sr then sr.Intensity = 0 end
	local at = L:FindFirstChildOfClass("Atmosphere"); if at then at.Glare = 0 end
end
local function hideNames()
	for _, m in ipairs(workspace.Cast:GetChildren()) do local h = m:FindFirstChildOfClass("Humanoid"); if h then h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end end
end
local function spot(K, name, pos, look)
	K.place(name, pos, look); K.noFidget(name)
	local m = K.actor(name); local r = m.HumanoidRootPart
	local p = V3(pos.X, r.Position.Y, pos.Z)
	r.Anchored = true
	m:PivotTo(CFrame.lookAt(p, V3(look.X, p.Y, look.Z)) * r.CFrame:ToObjectSpace(m:GetPivot()))
	K.anim(name, "idle", 0)
end
local function cue(K, S, who, t, anim, face, pose)
	fx(S, t, function()
		if anim then K.anim(who, anim, 0.15) end
		if face then K.face(who, face, 0.15) end
		if pose then K.pose(who, pose ~= "none" and pose or nil, 0.2) end
	end)
end
local function go(K, S, t, who, pos, speed)
	fx(S, t, function() K.actor(who).HumanoidRootPart.Anchored = false; K.walk(who, pos, speed or 6.5) end)
end
local function turn(S, t, K, who, pos, dur)   -- the whole body yaws toward pos
	fx(S, t, function()
		local m = K.actor(who); local r = m.HumanoidRootPart; r.Anchored = true
		local off = r.CFrame:ToObjectSpace(m:GetPivot()); local c0 = r.CFrame; local p = c0.Position
		local c1 = CFrame.lookAt(p, V3(pos.X, p.Y, pos.Z)); local t0 = os.clock()
		hb(function()
			local u = math.clamp((os.clock() - t0) / dur, 0, 1)
			m:PivotTo(c0:Lerp(c1, ease(u)) * off)
			return u >= 1 or not m.Parent
		end)
	end)
end
local function hop(K, S, t, who, to, h, dur)   -- anchored hop; `to` = new ROOT position
	fx(S, t, function()
		local m = K.actor(who); local r = m.HumanoidRootPart
		K.stopWalk(m); r.Anchored = true
		local p0 = r.Position; local dir = r.CFrame.LookVector
		local off = r.CFrame:ToObjectSpace(m:GetPivot()); local t0 = os.clock()
		hb(function()
			local u = math.clamp((os.clock() - t0) / dur, 0, 1)
			local p = p0:Lerp(to, u) + V3(0, 4 * h * u * (1 - u), 0)
			m:PivotTo(CFrame.lookAt(p, p + V3(dir.X, 0, dir.Z)) * off)
			return u >= 1 or not m.Parent
		end)
	end)
end
local function part(name, size, cf, color, mat, shape) return IA.P(workspace.FX, name, size, cf, color, mat, shape) end
local function mark(name, pos, size)
	local m = Instance.new("Model"); m.Name = name
	local p = IA.P(m, "P", size or V3(1, 1, 1), CF(pos), C3(255, 255, 255)); p.Transparency = 1; p.CastShadow = false
	m.PrimaryPart = p; m.Parent = workspace.FX
	return m
end
local function card(cf, size, str, bg, fg, face)   -- a flat card / screen / sign with text
	local p = part("Card", size, cf, bg or C3(250, 248, 240))
	IA.text(p, face or Enum.NormalId.Front, str, fg or C3(30, 30, 40), 90)
	return p
end
local function weld(K, who, limb, size, offset, color)   -- a small prop in an actor's hand
	local m = K.actor(who); local hand = m:FindFirstChild(limb)
	local p = Instance.new("Part"); p.Name = "HandProp"; p.Size = size; p.Color = color; p.Material = Enum.Material.SmoothPlastic
	p.CanCollide = false; p.CanQuery = false; p.Massless = true; p.CFrame = hand.CFrame * offset
	local wc = Instance.new("WeldConstraint"); wc.Part0 = p; wc.Part1 = hand; wc.Parent = p
	p.Parent = m; extras[#extras + 1] = p
	return p
end
local function phones(K, who) local m = IA.headphones(K.actor(who).Head); extras[#extras + 1] = m; return m end
local function fade(K, S, t, who, dur)   -- erased: every visible bit of the actor fades out (restored by the next stage)
	fx(S, t, function()
		for _, d in ipairs(K.actor(who):GetDescendants()) do
			if (d:IsA("BasePart") or d:IsA("Decal")) and d.Transparency < 1 then
				faded[#faded + 1] = {d, "Transparency", d.Transparency}
				TS:Create(d, TweenInfo.new(dur), {Transparency = 1}):Play()
			elseif d:IsA("SurfaceGui") and d.Enabled then
				faded[#faded + 1] = {d, "Enabled", true}
				task.delay(dur * 0.6, function() d.Enabled = false end)
			end
		end
	end)
end

---------------------------------------------------------------------------------------------------------- the Eraser
local function erNew(feet, look)
	local rig = IA.eraser(CFrame.lookAt(feet, V3(look.X, feet.Y, look.Z)))
	ER = rig
	local t0 = os.clock()
	hb(function()   -- never a statue: slow breathing, the pink hands sway
		if ER ~= rig or not rig.m.Parent then return true end
		local t = os.clock() - t0
		if not rig.busy then rig.armL = 0.12 + math.sin(t * 1.7) * 0.09; rig.armR = 0.12 - math.sin(t * 1.7) * 0.09 end
		rig.apply()
	end)
	return rig
end
local function erWalk(S, t, a, b, dur, look)
	fx(S, t, function()
		local rig = ER; if not rig then return end
		local t0 = os.clock(); local dir = look or (b - a)
		local steps = math.max(1, math.floor((b - a).Magnitude / 2.4 + 0.5))
		hb(function()
			local u = math.clamp((os.clock() - t0) / dur, 0, 1)
			local p = a:Lerp(b, u)
			rig.base = CFrame.lookAt(p, p + V3(dir.X, 0, dir.Z))
			rig.ph = u * steps * math.pi; rig.bob = math.abs(math.sin(rig.ph)) * 0.3
			if u >= 1 then rig.ph = 0; rig.bob = 0 end
			return u >= 1 or not rig.m.Parent
		end)
	end)
end
local function erSet(S, t, key, to, dur)   -- tween one rig value (yaw, armL, armR, lean)
	fx(S, t, function()
		local rig = ER; if not rig then return end
		if key == "armL" or key == "armR" or key == "lean" then rig.busy = true end
		local from, t0 = rig[key], os.clock()
		hb(function()
			local u = math.clamp((os.clock() - t0) / dur, 0, 1)
			rig[key] = from + (to - from) * ease(u)
			return u >= 1
		end)
	end)
end
local function erRub(S, t, dur)   -- both pink hands scrub back and forth
	fx(S, t, function()
		local rig = ER; if not rig then return end
		rig.busy = true; rig.lean = 0.45; local t0 = os.clock()
		hb(function()
			local x = os.clock() - t0
			rig.armR = 0.75 + math.sin(x * 14) * 0.28; rig.armL = 0.75 - math.sin(x * 14) * 0.28
			return x > dur
		end)
	end)
end
local function erCrumbs(S, t, dur, every)   -- crumbs keep falling from the hands
	for i = 0, math.floor(dur / every) do
		fx(S, t + i * every, function()
			local rig = ER; if not rig or not rig.m.Parent then return end
			local hands = {}
			for _, p in ipairs(rig.m:GetChildren()) do if p.Name == "Hand" then hands[#hands + 1] = p end end
			local h = hands[i % #hands + 1]
			if h then IA.drop(h.Position - V3(0, 1.6, 0), FL, 0.34) end
		end)
	end
end

---------------------------------------------------------------------------------------------------------- stage
-- o.at = {Name = {x, z, lookX, lookZ, f = face, sit = seat height above floor, pose = pose, up = lift above floor}}
local function stage(K, e, o)
	o = o or {}
	sunOff(); hideNames()
	for _, c in ipairs(conns) do c:Disconnect() end; conns = {}; ER = nil
	for _, q in ipairs(faded) do q[1][q[2]] = q[3] end; faded = {}
	for _, s in ipairs(extras) do s:Destroy() end; extras = {}
	K.clearFX()
	local iff = workspace.Set:FindFirstChild("IF")
	if iff then for _, n in ipairs({"StreetIF", "KitchenIF"}) do local f = iff:FindFirstChild(n); if f then f:Destroy() end end end
	local st = workspace.Set:FindFirstChild("Street")
	if st and e == "st" then MN.truck(1, false); MN.truck(2, false) end
	if e == "hall" then LK.reset() end
	local names = {}
	for n in pairs(o.at or {}) do names[#names + 1] = n end
	K.only(table.unpack(names))
	for n, p in pairs(o.at or {}) do
		local at, lk = w(e, p[1], 0, p[2]), w(e, p[3], 0, p[4])
		if p.sit then
			K.place(n, at, lk); K.noFidget(n); K.sit(n, w(e, p[1], p.sit, p[2]), lk)
		else
			spot(K, n, at, lk)
			if p.up then local m = K.actor(n); m:PivotTo(m:GetPivot() + V3(0, p.up, 0)) end
		end
		K.face(n, p.f or "neutral", 0)
		if p.pose then K.pose(n, p.pose, 0) else K.pose(n, nil, 0) end
	end
end

---------------------------------------------------------------------------------------------------------- camera helpers
local function Xt(t, extra) for k, v in pairs(extra or {}) do t[k] = v end return t end
local function med(a, yaw, e) return Xt({frame = "medium", actor = a, angle = yaw or 0}, e) end
local function close(a, yaw, e) return Xt({frame = "close", actor = a, angle = yaw or 0, dist = 0.75, tight = true}, e) end
local function react(a, yaw, e) return Xt({frame = "close", actor = a, angle = yaw or 0, react = true, tight = true}, e) end
local OC = 0
local function key(subj, a, l, fov, push, orb)   -- a = camera, l = look point; orb = degrees of arc round l (every second key)
	OC = OC + 1
	if orb == nil then orb = (OC % 2 == 0) and ((OC % 4 == 0) and 8 or -8) or 0 end
	local k = {{0, a, l, fov}, {1, (l + CFA(0, math.rad(orb), 0) * (a - l)):Lerp(l, push or 0.08), l, fov}, linear = true, trust = true, tight = true}
	if type(subj) == "table" then k.actors = subj elseif subj:sub(1, 3) == "FM_" then k.focus = subj else k.actor = subj end
	return k
end
local function kk(subj, e, a, l, fov, push, orb) return key(subj, w(e, a[1], a[2], a[3]), w(e, l[1], l[2], l[3]), fov, push, orb) end
local function trk(subj, e, a0, l0, a1, l1, fov)   -- a travelling camera
	local k = {{0, w(e, a0[1], a0[2], a0[3]), w(e, l0[1], l0[2], l0[3]), fov}, {1, w(e, a1[1], a1[2], a1[3]), w(e, l1[1], l1[2], l1[3]), fov}, linear = true, trust = true, tight = true}
	k.actor = subj
	return k
end
local function fk(who, e, x, z, lx, lz, deg, h, dist, fov)   -- camera in front of an actor standing at x,z looking at lx,lz
	local d = CFA(0, math.rad(deg or 0), 0) * V3(lx - x, 0, lz - z).Unit * (dist or 7)
	local k = key(who, w(e, x + d.X, h or 4.9, z + d.Z), w(e, x, h or 4.7, z), fov or 34, 0.12, 0)
	k.frame = "close"   -- head and shoulders: logged as a close-up
	return k
end
local function still(k) k[2][2] = k[1][2]; k.hold = true; return k end   -- locked match cut

--<TIMING>
local CUE = {
}
local TALK = {
	[12] = {{"Sam", 1.39, 1.18, "bv12_1"}},
	[22] = {{"Sam", 0.20, 0.87, "bv22_1"}, {"Sam", 1.39, 1.89, "bv22_2"}},
	[23] = {{"Mia", 2.30, 0.25, "bv23_1"}, {"Mia", 2.80, 1.93, "bv23_2"}},
	[25] = {{"Sam", 0.12, 0.64, "bv25_1"}},
}
--</TIMING>

local SPEC = {SET_KEEP = {"Hall", "KitchenRC", "RoomNine", "Street", "Yard", "IF"}}
local function line(n, setup, run, look, beats) SPEC[n] = {setup = setup, run = run, beats = beats, look = look} end

---------------------------------------------------------------------------------------------------------- 1: the flash-forward in the hall
local function banner() IA.banner(CFrame.lookAt(w("hall", 16, 12.4, -1.6), w("hall", 0, 12.4, -1.6)), 6, 7) end
local CH
line(1, function(K)
	stage(K, "hall", {at = {Sam = {0, 0, -10, 0, f = "scared"}, OK1 = {6, -6.4, -10, -6.4}, OK2 = {-1, -4.6, 10, -4.6}, OK3 = {9, 5.2, -10, 5.2}}})
	banner()
	erNew(w("hall", 13, 0, 3), w("hall", 0, 0, 1))
	CH = IA.chalk(w("hall", 0, 0, 0), 1.7, 1.7, 12, true)
	mark("FM_Er", w("hall", 13, 9, 3), V3(1, 5, 4))
end, function(K, S)
	fx(S, 0.02, function() K.pose("Sam", "flinch", 0.12) end); cue(K, S, "Sam", 0.6, nil, nil, "none")
	go(K, S, 0.0, "OK1", w("hall", -12, 0, -6.4), 5.5)
	go(K, S, 0.2, "OK2", w("hall", 12, 0, -4.6), 5.5)
	go(K, S, 0.8, "OK3", w("hall", -12, 0, 5.2), 5)
	erSet(S, 0.1, "yaw", 0.35, 0.8); erSet(S, 0.1, "armL", 1.45, 1.1); erSet(S, 0.1, "armR", 1.45, 1.1); erCrumbs(S, 0.1, 5, 0.3)
	erWalk(S, bt(S, 2, 1.1), w("hall", 13, 0, 3), w("hall", 8, 0, 2.2), 2.5, V3(-1, 0, 0))
	cue(K, S, "Sam", bt(S, 2, 1.1), nil, "worried", "none")
	cue(K, S, "Sam", bt(S, 3, 2.1), nil, "scared", "none")
	cue(K, S, "Sam", bt(S, 4, 3.2), "wave", "worried")
	go(K, S, bt(S, 4, 3.2), "OK1", w("hall", -16, 0, -6.4), 4)
end, "ss_party", {
	key("Sam", w("hall", -8.5, 4.6, 0), w("hall", 0, 5.6, 0), 35, 0.1, 0),
	key("Sam", w("hall", -7.6, 4.2, -1.2), w("hall", 0, 5.4, 0.4), 38, 0.16, 0),
	kk("Sam", "hall", {-9.5, 3.8, -3.4}, {1.5, 3.3, 0.6}, 54, 0.1),
	med("Sam", 25),
	react("Sam", 8),
})

---------------------------------------------------------------------------------------------------------- 2: Mom and her phone
line(2, function(K)
	stage(K, "kit", {at = {Sam = {-1.5, -2.8, 1.5, -8, f = "grin"}, Mom = {1.5, -2.6, 0, -9, f = "neutral", pose = "holdcard"}}})
	weld(K, "Mom", "RightHand", V3(0.7, 0.12, 1.1), CF(0, -0.35, -0.2), C3(30, 30, 38))
	card(CFrame.lookAt(w("kit", 0, 8.2, 8.6), w("kit", 0, 8.2, 0)), V3(3.6, 1.6, 0.2), "7:15 AM", C3(30, 30, 36), C3(255, 210, 120))
	CH = IA.chalk(w("kit", -1.5, 0, -2.8), 1.3, 1.3, 0, false)
end, function(K, S)
	cue(K, S, "Sam", 0.3, "wave", "grin")
	cue(K, S, "Sam", bt(S, 3, 3.0), "idle", "sad")
	fx(S, bt(S, 3, 3.0), function() CH.draw(3, 0.7) end)
end, "if_morning", {
	kk({"Sam", "Mom"}, "kit", {0, 5.6, -8.6}, {0, 4.0, -2.6}, 66),
	fk("Mom", "kit", 1.5, -2.6, 0, -9, 0, 4.9, 4.6, 40),
	kk({"Sam", "Mom"}, "kit", {-0.4, 9.5, -8.6}, {-0.4, 2.0, -2.8}, 52),
	fk("Sam", "kit", -1.5, -2.8, 1.5, -8, 0, 4.7, 4.6, 40),
})

---------------------------------------------------------------------------------------------------------- 3-6: Birch Street
line(3, function(K)
	stage(K, "st", {at = {Sam = {10, 21, 10, 8, f = "worried"}, OK4 = {18, 24, 0, 24}}})
	CH = IA.chalk(w("st", 10, 0, 21), 1.7, 1.7, 3, false)
end, function(K, S)
	go(K, S, 0, "OK4", w("st", -4, 0, 24), 5.5)
	fx(S, 0.5, function() CH.draw(6, 1.2) end)
	cue(K, S, "Sam", 0.9, nil, "shocked")
end, "nc_grey", {
	kk({"Sam", "OK4"}, "st", {10, 9.5, 11}, {10.5, 1.8, 22}, 48),
	kk("Sam", "st", {12.5, 7.5, 16}, {10, 0.6, 20.8}, 42, 0.12),
	close("Sam", -15),
})
line(4, function(K)
	stage(K, "st", {at = {OK5 = {5, 22, -2, 13, f = "scared"}}})
	CH = IA.chalk(w("st", 5, 0, 22), 1.7, 1.7, 12, true)
	erNew(w("st", -11, 0, 22), w("st", 5, 0, 22))
	mark("FM_Er", w("st", -4, 10.5, 22), V3(3, 3, 3))
end, function(K, S)
	local t2 = ev(S, "rise4", 1.0)
	erWalk(S, 0.2, w("st", -11, 0, 22), w("st", 0.6, 0, 22), math.max(3, S.dur - 1.4))
	erCrumbs(S, 0.3, S.dur - 0.5, 0.25)
	erSet(S, t2, "yaw", -0.5, 0.6); erSet(S, t2 + 1.2, "yaw", 0, 0.5)
	cue(K, S, "OK5", 1.2, nil, "cry", "holdup")
end, "tf_sunset", {
	kk("FM_Er", "st", {2, 2.2, 6}, {-6, 7.0, 22}, 55, 0.12),
	kk("OK5", "st", {8, 5.5, 8}, {2, 5.5, 22}, 52),
	trk("OK5", "st", {-1, 3.0, 12}, {-6.5, 3.5, 22}, {3.5, 3.0, 12}, {-2.0, 3.5, 22}, 42),
	kk("OK5", "st", {4, 9.0, 12}, {-1, 9.8, 22}, 36, 0.12),
	close("OK5", 15),
	kk("OK5", "st", {9, 4.0, 10}, {2.0, 6.0, 22}, 55),
})
line(5, function(K)
	stage(K, "st", {at = {OK5 = {3.2, 22, -4, 14, f = "cry", pose = "holdup"}}})
	CH = IA.chalk(w("st", 3.2, 0, 22), 1.7, 1.7, 12, true)
	erNew(w("st", -0.4, 0, 22), w("st", 3.2, 0, 22))
	mark("FM_Er", w("st", 1, 3, 22), V3(4, 4, 3))
end, function(K, S)
	local t = ev(S, "rub5", 0.3)
	erRub(S, 0.1, S.dur)
	fx(S, t + 0.25, function() CH.crack(0.9) end)
	erCrumbs(S, 0.2, S.dur - 0.4, 0.12)
	fade(K, S, t + 0.9, "OK5", 1.0)
end, "tf_sunset", {
	kk("FM_Er", "st", {4.5, 6.5, 12}, {2.0, 1.8, 22}, 44),
	kk("OK5", "st", {-0.5, 5.0, 12}, {3.2, 4.2, 22}, 42, 0.14),
	kk("OK5", "st", {7, 4.0, 10}, {1.4, 5.0, 22}, 52),
	kk("FM_Er", "st", {3.5, 3.0, 13}, {2.8, 2.4, 22}, 44, 0.12),
})
line(6, function(K)
	stage(K, "st", {at = {OK6 = {4, 22, 4, 8, f = "sad", pose = "kneel"}, OK7 = {-7, 19, 12, 19}}})
	for i, x in ipairs({4, 9, 14.5, -1.5, -8}) do IA.spot(w("st", x, 0, i == 1 and 20.2 or (21 + (i % 2) * 1.4)), 2.6 + (i % 3) * 0.4) end
	mark("FM_Spots", w("st", 6, 0.3, 21), V3(14, 0.6, 4))
	weld(K, "OK6", "RightHand", V3(0.25, 0.7, 0.25), CF(0, -0.4, 0), C3(250, 250, 244))
end, function(K, S)
	go(K, S, 0.1, "OK7", w("st", 14, 0, 18), 5)
	cue(K, S, "OK6", bt(S, 2, 1.6), "idle", "worried", "reach")
	cue(K, S, "OK6", bt(S, 3, 3.0), "shrug", "sad", "none")
end, "nc_grey", {
	trk("OK6", "st", {15, 7.5, 10}, {10, 0.4, 21}, {9, 7.5, 10}, {4, 0.4, 21}, 46),
	kk("OK6", "st", {6.5, 4.0, 11}, {4, 2.2, 21}, 42),
	kk({"OK6", "OK7"}, "st", {0, 6.0, 6}, {2, 3.0, 21}, 55),
	close("OK6", 20),
})

---------------------------------------------------------------------------------------------------------- 7-12: Room Nine
local function room(K, sam, extra)
	local R9 = workspace.Set:FindFirstChild("RoomNine")
	if R9 and R9:FindFirstChild("Clipboard") then R9.Clipboard:Destroy() end
	RC.plateNow("Leo", "LEO DIAZ"); RC.photo("ROOM 9")
	local at = {Sam = sam, Leo = {0, 3.8, 0, -8, sit = 2.0, f = "neutral"}, OK2 = {-6, 3.8, -6, -8, sit = 2.0}}
	for n, p in pairs(extra or {}) do at[n] = p end
	stage(K, "r9", {at = at})
	card(CFrame.lookAt(w("r9", 4.5, 8.2, 13.5), w("r9", 4.5, 8.2, 0)), V3(6.4, 3.2, 0.2), "SUNSET TODAY\n4:47 PM", C3(255, 236, 190), C3(150, 40, 20))
	for _, x in ipairs({-6, 0}) do part("Paper", V3(1.1, 0.05, 1.5), CF(w("r9", x + 0.6, 3.5, 1.0)), C3(252, 252, 248)).Transparency = 1 end
end
line(7, function(K)
	room(K, {3.6, -2.2, 0, 3.8, f = "grin"})
	phones(K, "Leo")
	CH = IA.chalk(w("r9", 3.6, 0, -2.2), 1.4, 1.4, 6, false)
	mark("FM_Two", w("r9", 1.5, 3.5, 0), V3(7, 5, 3))
end, function(K, S)
	cue(K, S, "Sam", 0.2, "wave", "grin")
	cue(K, S, "Leo", bt(S, 2, 1.2), nil, "neutral", "headdown")
	fx(S, bt(S, 3, 2.6), function() CH.draw(9, 0.8) end)
	cue(K, S, "Sam", bt(S, 3, 2.6), "idle", "sad", "headdown")
end, "ss_day", {
	kk({"Sam", "Leo"}, "r9", {-4.5, 6.2, -10}, {1.6, 4.0, 1}, 48),
	close("Leo", 15),
	kk({"Sam", "Leo"}, "r9", {8, 10.5, -8.5}, {1.8, 1.5, 0}, 48),
})
line(8, function(K)
	room(K, {4.2, -4.6, 2, -11, f = "worried"}, {Dottie = {-8, -2.1, 8, -2.1}, OK8 = {9.5, 2, 4, -6}})
	for _, x in ipairs({-6, 0}) do part("TestP", V3(1.1, 0.05, 1.5), CF(w("r9", x + 0.8, 3.5, 0.8)), C3(252, 252, 248)) end
	weld(K, "Dottie", "LeftHand", V3(1.1, 0.2, 1.5), CF(0, -0.4, 0), C3(252, 252, 248))
	CH = IA.chalk(w("r9", 4.2, 0, -4.6), 1.4, 1.4, 9, false)
	mark("FM_Chalk", w("r9", 4.2, 0.2, -4.6), V3(3, 0.4, 3))
end, function(K, S)
	local snap = ev(S, "snap8", 3.4)
	go(K, S, 0.0, "Dottie", w("r9", 11, 0, -2.1), 5)
	cue(K, S, "Sam", bt(S, 2, 1.2), nil, "worried", "reach")
	cue(K, S, "Sam", snap - 0.35, nil, "shocked", "none")
	fx(S, snap, function() CH.draw(12, 0.1); task.delay(0.15, function() CH.show(12, true) end) end)
	cue(K, S, "Sam", snap + 0.15, nil, "scared")
end, "ss_day", {
	kk({"Dottie", "Sam"}, "r9", {0.5, 6.5, -14}, {0.5, 3.8, -3}, 52),
	kk("Dottie", "r9", {-2, 6.0, -12}, {-1.4, 3.8, -2.1}, 50),
	kk({"Sam", "Dottie"}, "r9", {8.5, 7.5, -12}, {4.2, 3.2, -4}, 46),
	kk("FM_Chalk", "r9", {5.4, 8.5, -10}, {4.2, 0.3, -4.6}, 40, 0.16),
	fk("Sam", "r9", 4.2, -4.6, 2, -11, 0),
})
line(9, function(K)
	room(K, {4.2, -4.6, 4.2, -12, f = "scared"})
	CH = IA.chalk(w("r9", 4.2, 0, -4.6), 1.4, 1.4, 12, true)
	mark("FM_Chalk", w("r9", 4.2, 0.2, -4.6), V3(3, 0.4, 3))
end, function(K, S)
	for i = 0, 3 do cue(K, S, "Sam", 0.9 + i * 0.5, nil, "worried", i % 2 == 0 and "shove" or "none") end
	cue(K, S, "Sam", 2.9, nil, "scared", "clutch")
end, "ss_day", {
	kk("Sam", "r9", {6.5, 10, -11}, {4.2, 1.4, -4.6}, 40, 0.1),
	kk("FM_Chalk", "r9", {2.6, 7.4, -9.4}, {4.2, 0.8, -4.6}, 40, 0.12),
	fk("Sam", "r9", 4.2, -4.6, 4.2, -12, -8),
})
line(10, function(K)
	room(K, {4.2, -4.6, 4.2, -12, f = "sad"}, {OK3 = {10.4, -4.6, 0, -4.6}, OK5 = {-2.6, -4.8, 12, -4.8}, OK6 = {9, 1.5, -3, 1.5}})
	CH = IA.chalk(w("r9", 4.2, 0, -4.6), 1.4, 1.4, 12, true)
end, function(K, S)
	-- they bend round the outline
	go(K, S, 0.1, "OK3", w("r9", 7.4, 0, -3.2), 3); go(K, S, 1.3, "OK3", w("r9", 6.6, 0, -1.4), 3)
	go(K, S, 0.9, "OK5", w("r9", 1.0, 0, -3.4), 3); go(K, S, 2.4, "OK5", w("r9", -1.8, 0, -1.6), 3)
	go(K, S, 0.6, "OK6", w("r9", 7.4, 0, 0), 3); go(K, S, 1.6, "OK6", w("r9", 1.5, 0, 0), 3)
	cue(K, S, "Leo", 0.4, nil, "worried", "headdown"); cue(K, S, "OK2", 0.4, nil, "worried", "headdown")
	cue(K, S, "Sam", bt(S, 3, 3.0), nil, "cry")
end, "ss_day", {
	kk({"Sam", "OK3", "OK5"}, "r9", {4.2, 10, -13.4}, {3.8, 2.4, -4}, 52),
	kk("OK5", "r9", {-1.5, 7.0, -12.8}, {1.8, 3.2, -4}, 46),
	close("Leo", -12),
	kk("Sam", "r9", {3.2, 8.5, -11.5}, {4.2, 3.2, -4.6}, 40),
	fk("Sam", "r9", 4.2, -4.6, 4.2, -12, 6),
})
line(11, function(K)
	room(K, {4.2, -4.6, 3.4, -12, f = "worried"}, {OK3 = {-3, 8, -3, 20}, OK5 = {9, 7.5, 14, 14}, OK6 = {-9, 7, -16, 7}})
	CH = IA.chalk(w("r9", 4.2, 0, -4.6), 1.4, 1.4, 12, true)
end, function(K, S)
	cue(K, S, "Sam", 0.1, nil, "worried")
	cue(K, S, "Sam", bt(S, 2, 1.6), nil, "determined", "none")
	turn(S, bt(S, 3, 3.0), K, "Sam", w("r9", -6, 0, -3), 0.4); turn(S, bt(S, 4, 4.4), K, "Sam", w("r9", 8, 0, -9), 0.5)
end, "ss_day", {
	kk("Sam", "r9", {3.4, 4.6, -11.6}, {4.4, 6.2, 1}, 46),
	fk("Sam", "r9", 4.2, -4.6, 3.4, -12, 0),
	kk("Sam", "r9", {-1, 9, -13}, {2, 3, 2}, 58),
	fk("Sam", "r9", 4.2, -4.6, 8, -9, -12, 4.9, 6.5, 36),
	kk("Sam", "r9", {6.5, 6.4, -13}, {3, 3.8, -2}, 46),
})
line(12, function(K)
	room(K, {2.8, -1.6, 0, 3.8, f = "cry"})
	phones(K, "Leo")
	CH = IA.chalk(w("r9", 2.8, 0, -1.6), 1.4, 1.4, 12, true)
end, function(K, S)
	cue(K, S, "Sam", 0.5, nil, "cry", "reach")
	cue(K, S, "Leo", bt(S, 3, 3.4), nil, "neutral", "handup")
	turn(S, bt(S, 3, 3.4) + 0.2, K, "Leo", w("r9", -8, 0, 0), 0.4)
	cue(K, S, "Sam", bt(S, 3, 3.4) + 0.4, nil, "sad", "none")
end, "ss_day", {
	kk({"Sam", "Leo"}, "r9", {-4.5, 6.2, -9.5}, {1.4, 4.0, 1}, 46),
	close("Sam", 40),
	close("Leo", 10),
	react("Sam", 35),
})

---------------------------------------------------------------------------------------------------------- 13: the office phone
line(13, function(K)
	stage(K, "hall", {at = {Sam = {25, 1, 15, 5, f = "worried"}}})
	CH = IA.chalk(w("hall", 25, 0, 1), 1.5, 1.5, 12, true)
	weld(K, "Sam", "Head", V3(0.45, 1.3, 0.5), CF(1.35, -0.1, 0), C3(40, 40, 46))
	-- Mom's phone buzzing on her kitchen table, nobody picks it up
	local ph = card(CF(w("kit", 1.5, 3.7, -0.6)) * CFA(math.rad(90), 0, 0), V3(1.3, 2.4, 0.16), "SAM\nCALLING", C3(30, 90, 60), C3(255, 255, 255))
	mark("FM_Phone", ph.Position, V3(1.6, 0.3, 2.6))
	local c0, t0 = ph.CFrame, os.clock()
	hb(function() local t = os.clock() - t0; if ph.Parent then ph.CFrame = c0 + V3((t % 1.2 < 0.6) and math.sin(t * 60) * 0.05 or 0, 0, 0) end return not ph.Parent end)
end, function(K, S)
	cue(K, S, "Sam", bt(S, 3, 2.6), nil, "sad")
end, "ss_day", {
	med("Sam", 18),
	kk("FM_Phone", "kit", {1.5, 8.2, -3.6}, {1.5, 3.6, -0.6}, 40, 0.15),
	react("Sam", -8),
	med("Sam", -25),
})

---------------------------------------------------------------------------------------------------------- 14-15: the lunch table
local SEATS = {{"OK1", -9.5, 11.9}, {"OK2", -6.5, 11.9}, {"OK3", 1.4, 13.9}, {"OK8", 6.6, 13.9}, {"OK4", -0.6, 13.9}, {"OK5", 8.4, 13.9}, {"OK6", 14.5, 11.9}, {"OK7", 17.5, 11.9}}
local function lunch(K, extra)
	local at = {}
	for _, q in ipairs(SEATS) do at[q[1]] = {q[2], q[3], q[2], 30, sit = 1.85, f = "neutral"} end
	for n, p in pairs(extra) do at[n] = p end
	stage(K, "yd", {at = at})
	for _, q in ipairs(SEATS) do
		local z = q[3] + 1.4
		part("Tray", V3(1.4, 0.12, 1.0), CF(w("yd", q[2], 3.12, z)), C3(200, 90, 60))
		part("Food", V3(0.45, 0.3, 0.45), CF(w("yd", q[2] - 0.3, 3.3, z)), C3(230, 190, 90))
	end
end
local ONTOP = 3.05
line(14, function(K)
	lunch(K, {Sam = {4, 20.2, 4, 40, f = "determined"}})
end, function(K, S)
	local up = ev(S, "slam14", 1.2)
	fx(S, up, function()
		local r = K.actor("Sam").HumanoidRootPart
		local to = V3(w("yd", 4, 0, 16).X, r.Position.Y + ONTOP, w("yd", 4, 0, 16).Z)
		hop(K, S, up, "Sam", to, 1.6, 0.55)
	end)
	local sc = ev(S, "scream14", 2.6)
	cue(K, S, "Sam", sc - 0.1, "cheer", "shocked")
	fx(S, sc, function() K.talk("Sam", math.max(0.6, S.dur - sc - 0.2)) end)
end, "nc_grey", {
	kk("Sam", "yd", {13, 6.5, 30}, {4, 4.6, 17}, 48),
	kk("Sam", "yd", {-3.5, 6.0, 28}, {4, 5.4, 16}, 48),
	react("Sam", 8),
	kk("Sam", "yd", {4, 3.2, 27}, {4, 7.0, 16}, 52, 0.16),
	react("Sam", -14),
})
line(15, function(K)
	lunch(K, {Sam = {4, 16, 4, 40, f = "shocked", up = ONTOP}})
	for _, q in ipairs(SEATS) do K.pose(q[1], "headdown", 0) end
end, function(K, S)
	cue(K, S, "Sam", bt(S, 2, 1.4), nil, "sad")
	cue(K, S, "OK3", 0.8, nil, "worried"); cue(K, S, "OK8", 1.2, nil, "scared")
end, "nc_grey", {
	kk({"OK3", "OK8"}, "yd", {4, 8.5, 28}, {4, 4.4, 14}, 44),
	kk("Sam", "yd", {4, 7.5, 30}, {4, 6.6, 16}, 50),
	close("OK8", 15),
	react("Sam", 10),
})

---------------------------------------------------------------------------------------------------------- 16-17: the library
local GLASS
local function library(K, at)
	stage(K, "lib", {at = at})
	local _, glass = IA.library(CF(w("lib", 0, 0, 0)))
	GLASS = glass
end
line(16, function(K)
	library(K, {Sam = {-5, 8, -2, 0, f = "worried", pose = "kneel"}})
	card(CFrame.lookAt(w("lib", -4.8, 9.6, 12.2), w("lib", -4.8, 9.6, 0)), V3(2.8, 1.6, 0.2), "4:47", C3(20, 20, 24), C3(255, 80, 70))
	mark("FM_Win", w("lib", 0, 7, 12.2), V3(7, 9, 0.4))
end, function(K, S)
	local t = math.min(ev(S, "orange16", 2.4), bt(S, 3, 2.4))
	fx(S, t - 0.3, function() TS:Create(GLASS, TweenInfo.new(0.9), {Color = C3(214, 84, 10)}):Play() end)
	cue(K, S, "Sam", t + 0.2, nil, "scared", "lookup")
end, "if_dinner", {
	kk("Sam", "lib", {-2, 4.5, -3}, {-4.6, 3.6, 8}, 48),
	react("Sam", 15),
	kk("FM_Win", "lib", {1.5, 5.0, -7}, {-1.0, 7.4, 12}, 52, 0.14),
	close("Sam", -20),
})
line(17, function(K)
	library(K, {Sam = {4, 7, -13, 0, f = "scared", pose = "kneel"}})
	GLASS.Color = C3(214, 84, 10)
	erNew(w("lib", -13, 0, 0), w("lib", 0, 0, 0))
	ER.yaw = -0.9
	mark("FM_Er", w("lib", -13, 8, 0), V3(2, 10, 5))
end, function(K, S)
	erCrumbs(S, 0.1, S.dur, 0.18)
	erSet(S, bt(S, 3, 2.6), "yaw", 0.5, math.max(1.4, S.dur - bt(S, 3, 2.6) - 0.3))
	erSet(S, S.dur - 0.9, "lean", 0.12, 0.5)
end, "if_dinner", {
	kk("FM_Er", "lib", {1, 3.6, -1.5}, {-13, 7.2, 0}, 52, 0.1),
	kk("FM_Er", "lib", {-5, 3.2, -5}, {-12.6, 3.4, 0}, 45, 0.14),
	kk("FM_Er", "lib", {-3.5, 8.0, -2.5}, {-13, 10.4, 0}, 32, 0.18, 0),
	react("Sam", 8),
	kk("FM_Er", "lib", {-6.5, 9.4, -0.8}, {-13, 10.6, 0}, 30, 0.15, 0),
})

---------------------------------------------------------------------------------------------------------- 18-19: the run
line(18, function(K)
	stage(K, "hall", {at = {Sam = {12, 0, -12, 0, f = "scared"}}})
	erNew(w("hall", 23, 0, 0.6), w("hall", 0, 0, 0))
	mark("FM_Er", w("hall", 20, 8, 0.6), V3(3, 8, 4))
end, function(K, S)
	go(K, S, 0.0, "Sam", w("hall", -20, 0, -0.5), 8)
	erWalk(S, 0.2, w("hall", 23, 0, 0.6), w("hall", 3, 0, 0.6), S.dur - 0.2)
	erCrumbs(S, 0.2, S.dur, 0.22)
end, "ss_party", {
	trk("Sam", "hall", {2, 4.6, 0.4}, {12, 4.6, 0}, {-16, 4.6, 0.4}, {-6, 4.6, 0}, 50),
	trk("Sam", "hall", {6, 2.0, 6}, {14, 5.0, 0}, {-2, 2.0, 6}, {6, 5.0, 0}, 55),
	react("Sam", 10),
	kk("FM_Er", "hall", {2, 2.4, -3}, {16, 6.5, 0.6}, 52, 0.2),
})
local function bench() part("Bench", V3(3.2, 0.4, 1.5), CF(w("hall", -6, 1.5, -6.2)), C3(150, 108, 66), Enum.Material.Wood); for _, x in ipairs({-7.3, -4.7}) do part("BLeg", V3(0.3, 1.3, 1.3), CF(w("hall", x, 0.65, -6.2)), C3(80, 80, 88), Enum.Material.Metal) end end
local function tray() part("Tray", V3(1.4, 0.15, 1.0), CF(w("hall", -4.9, 1.85, -6.0)), C3(200, 90, 60)); part("Food", V3(0.45, 0.35, 0.45), CF(w("hall", -4.9, 2.1, -6.0)), C3(230, 190, 90)) end
local function miaChalk(k)   -- two lines thick: two arcs, one inside the other
	local a = IA.chalk(w("hall", -6, 0, -5.2), 2.4, 2.1, k, false); local b = IA.chalk(w("hall", -6, 0, -5.2), 1.9, 1.7, k, false)
	return {a, b}
end
local MIA = {-6, -5.8, -6, 4, sit = 1.7, f = "sad"}
line(19, function(K)
	stage(K, "hall", {at = {Sam = {9, 0, -20, 0, f = "scared"}, Mia = MIA}})
	bench(); tray(); miaChalk(5)
	mark("FM_Mia", w("hall", -6, 2.6, -5.6), V3(4, 5, 2))
end, function(K, S)
	go(K, S, 0.0, "Sam", w("hall", -3.4, 0, -1.6), 7)
	cue(K, S, "Mia", bt(S, 3, 3.4), nil, "worried")
end, "ss_party", {
	trk("Sam", "hall", {-1, 4.6, 1.5}, {9, 4.6, 0}, {-10, 4.6, 1.5}, {0, 4.6, -0.6}, 52),
	kk("Sam", "hall", {-12, 5.0, 4}, {0, 3.6, -3}, 55),
	kk("FM_Mia", "hall", {-3.5, 6.5, 5}, {-6, 2.2, -5.4}, 44, 0.14),
	close("Mia", 18),
})
line(20, function(K)
	stage(K, "hall", {at = {Mia = {-6, -5.8, 4, 1, sit = 1.7, f = "grin"}, Sam = {8, -1.4, -20, -1.4, f = "neutral"}}})
	bench(); tray(); miaChalk(8)
	mark("FM_Mia", w("hall", -6, 0.2, -5.2), V3(5, 0.4, 4.5))
end, function(K, S)
	go(K, S, 0.0, "Sam", w("hall", -18, 0, -1.4), 5.5)
	cue(K, S, "Mia", 0.5, "wave", "grin")
	cue(K, S, "Mia", bt(S, 3, 3.2), "idle", "sad")
end, "ss_day", {
	kk({"Mia", "Sam"}, "hall", {-6, 5.5, 9}, {-5, 3.4, -4}, 55),
	med("Mia", 20),
	kk({"Mia", "Sam"}, "hall", {-13, 5.0, 3}, {-4, 3.6, -4}, 52),
	kk("FM_Mia", "hall", {-9.5, 7.0, 2.0}, {-7.1, 0.2, -4.3}, 42, 0.16),
})

---------------------------------------------------------------------------------------------------------- 21-27: Mia answers
line(21, function(K)
	stage(K, "hall", {at = {Mia = {-6, -5.8, -3, 0, sit = 1.7, f = "neutral"}, Sam = {-2.6, -2.2, -6, -5.8, f = "scared"}}})
	bench(); tray(); miaChalk(8)
	CH = IA.chalk(w("hall", -2.6, 0, -2.2), 1.5, 1.5, 12, true)
end, function(K, S)
	cue(K, S, "Mia", 0.2, nil, "worried")
end, "ss_party", {
	close("Mia", 8),
	react("Mia", -14),
})
local function pair(K, mf, sf, er)   -- Mia stands left, Sam right (both turned 35 deg to the camera side), the Eraser behind Sam
	stage(K, "hall", {at = {Mia = {-6, -2, -2, 1, f = mf}, Sam = {-1.6, -2, -5.6, 1, f = sf}}})
	bench(); tray()
	if er then erNew(w("hall", er, 0, -1.4), w("hall", -8, 0, -1.4)); mark("FM_Er", w("hall", er, 7, -1.4), V3(3, 10, 4)) end
	mark("FM_Chalk", w("hall", -1.6, 0.3, -2), V3(3.4, 0.6, 3.4))
end
line(22, function(K)
	pair(K, "worried", "cry", 12)
	CH = IA.chalk(w("hall", -1.6, 0, -2), 1.5, 1.5, 12, true)
end, function(K, S)
	cue(K, S, "Sam", 0.2, nil, "cry", "reach")
	erWalk(S, 0.0, w("hall", 12, 0, -1.4), w("hall", 5.4, 0, -1.4), S.dur - 0.1)
	erCrumbs(S, 0.1, S.dur, 0.25)
end, "ss_party", {
	kk({"Sam", "Mia"}, "hall", {-9.5, 5.2, 4.5}, {-1.5, 4.8, -2}, 48),
	react("Sam", 30),
	kk("Sam", "hall", {-8.8, 5.6, 0.2}, {0.5, 6.0, -1.8}, 46, 0.1),
	med("Mia", -20),
})
line(23, function(K)
	pair(K, "neutral", "worried", 5.4)
	CH = IA.chalk(w("hall", -1.6, 0, -2), 1.5, 1.5, 12, true)
end, function(K, S)
	cue(K, S, "Mia", 0.1, nil, "neutral")
	local t = bt(S, 3, 2.6)
	cue(K, S, "Mia", t, "wave", "grin", "none")
	cue(K, S, "Sam", t + 0.5, nil, "shocked")
	erSet(S, t, "armR", 1.2, 1.0)
end, "ss_party", {
	kk("Mia", "hall", {-1.0, 6.4, 3.2}, {-5.4, 3.6, -2}, 44),
	close("Mia", -20),
	med("Mia", 25),
	close("Mia", 12),
	react("Sam", 28),
})
line(24, function(K)
	pair(K, "grin", "shocked", 5.4)
	CH = IA.chalk(w("hall", -1.6, 0, -2), 1.5, 1.5, 12, true)
end, function(K, S)
	local t = ev(S, "crack24", 0.7)
	fx(S, t, function() CH.crack(3.0) end)
	cue(K, S, "Sam", 0.1, nil, "shocked")
	cue(K, S, "Sam", t + 0.9, nil, "grin", "none")
end, "ss_party", {
	kk("FM_Chalk", "hall", {-7.6, 4.8, 2.9}, {-1.6, 3.0, -2}, 54, 0.2, 0),
	kk("FM_Chalk", "hall", {-6.4, 6.8, 3.0}, {-1.6, 0.8, -2}, 46, 0.1),
	react("Sam", 20),
})
line(25, function(K)
	pair(K, "grin", "grin", 5.4)
	CH = miaChalk(8)
	for _, c in ipairs(CH) do for _, s in ipairs(c.segs) do s.CFrame = s.CFrame + V3(0, 0, 3.2) end; c.c = c.c + V3(0, 0, 3.2) end
end, function(K, S)
	cue(K, S, "Sam", 0.05, "wave", "grin")
	local t = ev(S, "crack25", 1.8)
	fx(S, t, function() for _, c in ipairs(CH) do c.crack(1.2) end end)
	cue(K, S, "Mia", t + 0.1, nil, "shocked")
	cue(K, S, "Mia", t + 0.9, nil, "grin", "none")
end, "ss_party", {
	close("Sam", 28),
	kk("Mia", "hall", {-2.6, 6.0, 8.4}, {-6, 2.8, -1}, 46, 0.14),
	close("Mia", -22),
})
line(26, function(K)
	pair(K, "scared", "determined", 5.4)
	ER.lean = 0
end, function(K, S)
	local t = ev(S, "stop26", 0.5)
	erWalk(S, 0.0, w("hall", 6.8, 0, -1.4), w("hall", 3.6, 0, -1.4), math.max(0.4, t))
	erSet(S, t, "armL", 0.55, 0.4); erSet(S, t, "armR", 0.55, 0.4)
	erSet(S, t + 0.8, "yaw", 0.35, 0.8)
	turn(S, 0.1, K, "Sam", w("hall", 3.6, 0, 0), 0.5)
	turn(S, bt(S, 3, 2.6), K, "Sam", w("hall", -5, 0, 1), 0.5)
end, "ss_party", {
	kk({"Sam", "Mia"}, "hall", {-11.5, 4.2, 1.8}, {0, 6.0, -1.8}, 50, 0.12),
	kk("FM_Er", "hall", {-6.4, 4.0, 5.6}, {3.0, 4.2, -1.4}, 44, 0.12),
	kk("FM_Er", "hall", {-3.0, 9.0, 2.6}, {3.6, 10.2, -1.4}, 36, 0.1),
	close("Sam", -20),
})
line(27, function(K)
	pair(K, "worried", "worried", 3.8)
	local c = IA.crumb(w("hall", 4.2, 0.2, -0.2), 0.34); IA.setCrumb(c, 1)
	extras[#extras + 1] = c
	mark("FM_Crumb", c.Position, V3(1.2, 0.8, 1.2))
	CH = c
end, function(K, S)
	local rig = ER
	fx(S, 0.8, function()
		local p = rig.base.Position; local c0 = rig.base; local c1 = CFrame.lookAt(p, p + V3(1, 0, 0)); local t0 = os.clock()
		hb(function() local u = math.clamp((os.clock() - t0) / 0.7, 0, 1); rig.base = c0:Lerp(c1, ease(u)); return u >= 1 end)
	end)
	erWalk(S, 1.6, w("hall", 3.8, 0, -1.4), w("hall", 20, 0, -1.4), math.max(2.4, S.dur - 1.6), V3(1, 0, 0))
	fx(S, 1.9, function() IA.setCrumb(CH, 0) end)
end, "ss_party", {
	med("Sam", 30),
	kk("FM_Er", "hall", {-5.5, 5.5, 2.0}, {8, 5.5, -1.4}, 50, 0.1),
	kk("FM_Crumb", "hall", {-1.0, 3.4, 3.4}, {6.0, 1.4, -1.0}, 46, 0.2),
	kk("FM_Crumb", "hall", {1.8, 2.4, 2.4}, {4.4, 0.4, -0.3}, 34, 0.18),
})

---------------------------------------------------------------------------------------------------------- 28-30: after
local HP
line(28, function(K)
	room(K, {3.6, -3.4, 1, -12, f = "grin"}, {OK5 = {7.6, -3.2, 3, -11, f = "grin"}})
	HP = phones(K, "Leo")
end, function(K, S)
	cue(K, S, "OK5", 0.1, "wave", "grin")
	turn(S, 0.4, K, "Sam", w("r9", 5, 0, -12), 0.35); cue(K, S, "Sam", 0.7, "wave", "grin")
	local t = bt(S, 3, 2.6)
	turn(S, t - 0.3, K, "Sam", w("r9", 0, 0, 3.8), 0.35)
	cue(K, S, "Leo", t, nil, "grin", "handup")
	fx(S, t + 0.3, function() HP:Destroy(); print("PHONES OFF"); part("PhonesDown", V3(1.5, 0.4, 0.7), CF(w("r9", 1.6, 3.65, -0.2)), C3(30, 110, 220)) end)
	cue(K, S, "Leo", t + 0.9, "wave", "grin", "none")
end, "ss_day", {
	kk({"Sam", "OK5"}, "r9", {5.6, 6.0, -12.5}, {5.6, 4.0, -3.3}, 46),
	fk("Sam", "r9", 3.6, -3.4, 4, -12, -6),
	close("Leo", 12),
	kk({"Sam", "Leo"}, "r9", {-4.5, 6.2, -10}, {1.6, 4.0, 1}, 46),
})
line(29, function(K)
	stage(K, "st", {at = {Sam = {-3, 20, 8, 19, f = "grin", pose = "holdcard"}, OK6 = {7, 21, -3, 18, f = "sad"}}})
	CH = IA.chalk(w("st", 7, 0, 21), 1.7, 1.7, 7, false)
	local p = weld(K, "Sam", "RightHand", V3(1.7, 1.3, 0.08), CF(0, -0.5, -0.3), C3(252, 250, 240))
	IA.text(p, Enum.NormalId.Front, "ANSWERS\n312", C3(30, 40, 90), 90); IA.text(p, Enum.NormalId.Back, "ANSWERS\n312", C3(30, 40, 90), 90)
end, function(K, S)
	go(K, S, 0.0, "Sam", w("st", 3.2, 0, 20.4), 7)
	cue(K, S, "Sam", bt(S, 2, 1.6), "wave", "grin")
	fx(S, bt(S, 2, 1.6) + 0.4, function() CH.crack(1.2) end)
	cue(K, S, "OK6", bt(S, 2, 1.6) + 0.4, "wave", "grin")
end, "nc_grey", {
	kk({"Sam", "OK6"}, "st", {2, 6.0, 6}, {3, 3.4, 21}, 52),
	med("OK6", 25),
	close("Sam", -25),
	kk({"Sam", "OK6"}, "st", {5, 8.0, 10}, {4.6, 2.2, 21}, 48),
})
line(30, function(K)
	stage(K, "st", {at = {Sam = {-9, 20, 9, 20, f = "grin"}, Mia = {-9, 23, 9, 23, f = "grin"}}})
	mark("FM_Walk", w("st", 0, 0.3, 21.5), V3(14, 0.6, 5))
end, function(K, S)
	go(K, S, 0.0, "Sam", w("st", 9, 0, 20), 4.5); go(K, S, 0.0, "Mia", w("st", 9, 0, 23), 4.5)
end, "nc_grey", {
	trk("Sam", "st", {2, 5.5, 14}, {-7, 3.4, 21.5}, {8, 5.5, 14}, {-1, 3.4, 21.5}, 55),
	trk("Sam", "st", {6, 8.5, 12}, {-2, 0.4, 21.5}, {10, 8.5, 12}, {3, 0.4, 21.5}, 50),
})

---------------------------------------------------------------------------------------------------------- 31: the windowsill
line(31, function(K)
	stage(K, "bed", {at = {Sam = {10.4, 10.4, 10.4, 20, f = "neutral"}}})
	for _, n in ipairs({"Gums", "Mountain"}) do local g = workspace.Set.IF.Bedroom:FindFirstChild(n); if g then g:Destroy() end end
	part("Sill", V3(7.4, 0.3, 2.4), CF(w("bed", 8.4, 3.8, 13.0)), C3(214, 200, 176), Enum.Material.Wood)
	card(CFrame.lookAt(w("bed", 7.6, 5.9, 14.0), w("bed", 7.6, 5.9, 0)), V3(5.4, 3.8, 0.1), "", C3(224, 104, 34))
	part("Mull", V3(0.22, 3.8, 0.15), CF(w("bed", 7.35, 5.9, 13.9)), C3(90, 64, 48))
	IA.crumb(w("bed", 7.0, 4.1, 12.3), 0.36)
	local b = IA.crumb(w("bed", 7.75, 4.1, 12.3), 0.36); IA.setCrumb(b, 1)
	CH = b
	mark("FM_Sill", w("bed", 7.3, 4.1, 12.3), V3(2, 0.6, 1))
end, function(K, S)
	local two = bt(S, 3, 3.4)
	fx(S, two - 0.02, function() IA.setCrumb(CH, 0); K.look("tf_dusk", 0.2) end)
	cue(K, S, "Sam", two + 0.25, nil, "scared")
end, "if_dinner", {
	fk("Sam", "bed", 10.4, 10.4, 10.4, 20, 25, 5.0, 3.8, 50),
	still(kk("FM_Sill", "bed", {7.3, 5.9, 9.2}, {7.35, 4.1, 12.4}, 38, 0, 0)),
	still(kk("FM_Sill", "bed", {7.3, 5.9, 9.2}, {7.35, 4.1, 12.4}, 38, 0, 0)),
	kk("Sam", "bed", {10.4, 4.75, 14.0}, {10.4, 4.75, 10.4}, 46, 0.14, 0),
})

---------------------------------------------------------------------------------------------------------- beat counts, lip-sync
local BEATN = {}
for _, b in ipairs(T.beats or {}) do BEATN[b.line] = math.max(BEATN[b.line] or 0, b.k) end
local function mainActor(b) return b.actor or (b.actors and b.actors[1]) end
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
			bs[#bs + 1] = (i % 2 == 0) and med(who, 28) or close(who, -22)
		end
	end
end
-- camera pass 4 (after beat padding): flagged hand shots become planner close-ups, or are turned / widened by the logged framing
local function sam(deg) return fk("Sam", "hall", -1.6, -2, -5.6, 1, deg, 4.9, 6, 38) end
local SWAP = {["7.1"] = fk("Sam", "r9", 3.6, -2.2, 0, 3.8, 25, 4.9, 4.2, 54), ["7.3"] = fk("Sam", "r9", 3.6, -2.2, 0, 3.8, 5, 4.9, 4.2, 54),
	["8.2"] = close("Dottie", 15), ["12.1"] = close("Leo", -15), ["15.1"] = close("OK3", -10), ["20.1"] = close("Mia", 25),
	["22.1"] = sam(25), ["23.2"] = fk("Mia", "hall", -6, -2, -2, 1, -25, 4.9, 6, 38), ["25.1"] = sam(25), ["27.1"] = sam(15), ["30.2"] = close("Mia", 15)}
local NX = {["4.2"] = 0.12, ["6.1"] = 0.87, ["6.3"] = -0.12, ["14.1"] = 0.22, ["14.2"] = 0.91, ["19.2"] = 0.72, ["28.2"] = 0.28, ["30.1"] = 0.91}   -- where the subject sat across the 9:16 strip
local WIDE = {["9.1"] = 1.12, ["28.1"] = 1.12, ["29.1"] = 1.14, ["29.4"] = 1.14}
for key2, shot in pairs(SWAP) do
	local n, k = key2:match("(%d+)%.(%d+)"); local bs = SPEC[tonumber(n)].beats
	if bs[tonumber(k)] then bs[tonumber(k)] = shot end
end
local function adjust(key2, f)
	local n, k = key2:match("(%d+)%.(%d+)"); local shot = SPEC[tonumber(n)].beats[tonumber(k)]
	if shot and shot[1] then for _, q in ipairs(shot) do f(q) end end
end
for key2, nx in pairs(NX) do
	adjust(key2, function(q)   -- q = {u, camera, look, fov}: move the look point sideways until the subject is in the middle
		local d = q[3] - q[2]
		q[3] = q[3] + d:Cross(V3(0, 1, 0)).Unit * ((nx - 0.5) * 2 * d.Magnitude * math.tan(math.rad(q[4]) / 2) * 9 / 16)
	end)
end
for key2, m in pairs(WIDE) do adjust(key2, function(q) q[4] *= m end) end
for n, spec in pairs(SPEC) do
	if type(n) == "number" then
		local run = spec.run
		spec.run = function(K, S)
			for _, q in ipairs(TALK[S.line] or {}) do S.at(math.max(0, q[2]), function() K.talk(q[1], q[3], q[4]) end) end
			if run then run(K, S) end
		end
	end
end
return SPEC
