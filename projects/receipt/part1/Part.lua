-- "Every Kid In This Town Has A Receipt" (38 lines). Sets: RC kitchen (1-5), Store (RSProps; 1 flash-forward, 6-38). Plan: PLAN.md.
local V3 = Vector3.new
local C3 = Color3.fromRGB
local CF = CFrame.new
local CFA = CFrame.Angles
local RS = game:GetService("ReplicatedStorage")
local TS = game:GetService("TweenService")
local Run = game:GetService("RunService")
local IA = require(RS:WaitForChild("IAProps"))
local RP = require(RS:WaitForChild("RSProps"))
local T = require(RS:WaitForChild("Timeline"))

local FL = 0.9
local ORG = {kit = V3(80, 0, 100), store = RP.ORG}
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


---------------------------------------------------------------------------------------------------------- the Clerk (RSProps rig)
local CL
local function clNew(feet, look)
	local rig = RP.clerk(CFrame.lookAt(feet, V3(look.X, feet.Y, look.Z)))
	CL = rig
	local t0 = os.clock()
	hb(function()   -- never a statue: slow breathing, the arms sway
		if CL ~= rig or not rig.m.Parent then return true end
		local t = os.clock() - t0
		if not rig.busy then rig.armL = 0.1 + math.sin(t * 1.7) * 0.07; rig.armR = 0.1 - math.sin(t * 1.7) * 0.07 end
		rig.yaw = rig.yaw0 and (rig.yaw0 + math.sin(t * 0.9) * 0.05) or rig.yaw
		rig.apply()
	end)
	return rig
end
local function clAt(target, face, arm)   -- Clerk base so the right glove (arm angle `arm`) lands on target; facing direction `face`
	local F = V3(face.X, 0, face.Z).Unit
	local R = F:Cross(V3(0, 1, 0))
	local p = target - R * 2.3 - F * (5 * math.sin(arm))
	return V3(p.X, FL, p.Z), F
end
local function clWalk(S, t, a, b, dur, look)
	fx(S, t, function()
		local rig = CL; if not rig then return end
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
local function clSet(S, t, key, to, dur)   -- tween one rig value (yaw, armL, armR, lean)
	fx(S, t, function()
		local rig = CL; if not rig then return end
		if key == "armL" or key == "armR" or key == "lean" then rig.busy = true end
		local from, t0 = rig[key], os.clock()
		hb(function()
			local u = math.clamp((os.clock() - t0) / dur, 0, 1)
			rig[key] = from + (to - from) * ease(u)
			return u >= 1
		end)
	end)
end
local function gunPos() return CL.hand("armR") + CL.base.LookVector * 1.6 + V3(0, 0.6, 0) end
local function beep(S, t) fx(S, t, function() if CL then RP.beep(gunPos()) end end) end
-- Sam (or anyone) hangs from the Clerk's right glove by the collar until `HG` changes
local HG = 0
local function hang(K, S, t, who, dur)
	fx(S, t, function()
		HG += 1; local tok = HG
		local m = K.actor(who); local r = m.HumanoidRootPart; r.Anchored = true; K.stopWalk(m)
		local off = r.CFrame:ToObjectSpace(m:GetPivot()); local t0 = os.clock()
		hb(function()
			if HG ~= tok or not m.Parent or not CL then return true end
			local hp = CL.hand("armR"); local F = CL.base.LookVector
			local tt = os.clock() - t0
			local p = hp + V3(0, -3.0 + math.sin(tt * 4) * 0.12, 0)
			m:PivotTo(CFrame.lookAt(p, p + V3(F.X, 0, F.Z)) * CFA(math.sin(tt * 5) * 0.06, 0, 0) * off)
			return dur and tt > dur
		end)
	end)
end
local function unhang() HG += 1 end
local function clockText(s) local f = workspace.Set:FindFirstChild("Store"); f = f and f:FindFirstChild("ClockFace"); local g = f and f:FindFirstChildOfClass("SurfaceGui"); if g then g:FindFirstChildOfClass("TextLabel").Text = s end end
local function countdown(S, t, from, to, dur)   -- wall clock 0:10 .. 0:02 on the clock face
	for n = from, to, -1 do fx(S, t + (from - n) * dur / math.max(1, from - to + 1), function() clockText(string.format("0:%02d", n)) end) end
end

---------------------------------------------------------------------------------------------------------- stage
-- o.at = {Name = {x, z, lookX, lookZ, f = face, sit = seat height above floor, pose = pose, up = lift, e = set (default the stage's)}}
local function stage(K, e, o)
	o = o or {}
	sunOff(); hideNames()
	for _, c in ipairs(conns) do c:Disconnect() end; conns = {}; CL = nil; HG += 1
	for _, q in ipairs(faded) do q[1][q[2]] = q[3] end; faded = {}
	for _, s in ipairs(extras) do s:Destroy() end; extras = {}
	K.clearFX()
	RP.build()
	local names = {}
	for n in pairs(o.at or {}) do names[#names + 1] = n end
	K.only(table.unpack(names))
	for n, p in pairs(o.at or {}) do
		local ee = p.e or e
		local at, lk = w(ee, p[1], 0, p[2]), w(ee, p[3], 0, p[4])
		if p.sit then
			K.place(n, at, lk); K.noFidget(n); K.sit(n, w(ee, p[1], p.sit, p[2]), lk)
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
local function key(subj, a, l, fov, push, orb)
	OC = OC + 1
	if orb == nil then orb = (OC % 2 == 0) and ((OC % 4 == 0) and 8 or -8) or 0 end
	local k = {{0, a, l, fov}, {1, (l + CFA(0, math.rad(orb), 0) * (a - l)):Lerp(l, push or 0.08), l, fov}, linear = true, trust = true, tight = true}
	if type(subj) == "table" then k.actors = subj elseif subj:sub(1, 3) == "FM_" then k.focus = subj else k.actor = subj end
	return k
end
local function kkh(subj, e, a, l, fov, push, orb) return key(subj, w(e, a[1], a[2], a[3]), w(e, l[1], l[2], l[3]), fov, push, orb) end   -- hand-placed key
local SW, YAWB = 0, 24
local function kk(subj, e, a, l, fov, push, orb)   -- store people shots go to the planner (it keeps the camera out of shelves and heads); inserts and FM_ marks stay hand keys
	if e == "store" and (type(subj) == "table" or subj:sub(1, 3) ~= "FM_") then
		SW += 1; local yaw = (SW % 2 == 0) and YAWB or -YAWB
		if type(subj) == "table" then return {frame = "medium", actors = subj, angle = yaw} end
		return med(subj, yaw)
	end
	return kkh(subj, e, a, l, fov, push, orb)
end
local function fk(who, e, x, z, lx, lz, deg, h, dist, fov)   -- face-on helper from Ignored All Day: camera in front of an actor standing at x,z looking at lx,lz
	if e == "store" and who ~= "Kid1" then SW += 1; return close(who, (SW % 2 == 0) and YAWB or -YAWB) end   -- store: planner close-up with a three-quarter yaw
	local d = CFA(0, math.rad(deg or 0), 0) * V3(lx - x, 0, lz - z).Unit * (dist or 7)
	local k = key(who, w(e, x + d.X, h or 4.9, z + d.Z), w(e, x, h or 4.7, z), fov or 34, 0.12, 0)
	k.frame = "close"
	return k
end
local function fs(who, x, z, deg, dist, fov, h, fz)   -- store: actor at x,z facing +z (fz = facing z, default z+10)
	return fk(who, "store", x, z, x, fz or (z + 10), deg, h or 5.0, dist or 4.2, fov or 36)
end


-- counter scene cameras (the aisle side of the counter; hand keys with clear lines: Sam hangs facing -z, Mom faces the counter)
local function CA() return kkh("Sam", "store", {-1.0, 6.0, 14.0}, {-0.3, 6.2, 21.8}, 42, 0.08, 0) end
local function CB() return kkh("Mom", "store", {-5.0, 5.8, 22.6}, {1.8, 5.2, 20.0}, 42, 0.08, 0) end
local function CC() return kkh({"Mom", "Sam"}, "store", {4.6, 6.4, 15.0}, {0.3, 6.2, 21.5}, 58, 0.08, 0) end
local COUNTER = {CA, CB, CC}

--<TIMING>
local CUE = {
}
local TALK = {
	[1] = {{"Sam", 0.00, 0.78, "bv1_0"}},
	[5] = {{"Mom", 0.01, 1.00, "bv5_1"}, {"Mom", 1.45, 1.16, "bv5_2"}},
	[11] = {{"Sam", 0.08, 1.42, "bv11_1"}, {"Mom", 1.85, 0.64, "bv11_2"}},
	[19] = {{"Sam", 0.05, 0.25, "bv19_1"}, {"Sam", 2.05, 1.54, "bv19_2"}},
	[20] = {{"Mom", 2.70, 0.25, "bv20_1"}, {"Mom", 3.25, 0.89, "bv20_2"}},
	[24] = {{"Mom", 1.32, 0.56, "bv24_1"}},
	[32] = {{"Kid1", 0.15, 0.42, "bv32_1"}},
}
--</TIMING>

local SPEC = {SET_KEEP = {"KitchenRC", "Store"}}
local function line(n, setup, run, look, beats) SPEC[n] = {setup = setup, run = run, beats = beats, look = look} end
local LOOK = "if_dinner"

---------------------------------------------------------------------------------------------------------- shared bits
local KIT_TABLE = V3(5.4, 0, -3.0)   -- kitchen table centre (local x, _, z); top at 2.6
local function kitchen(K, purse, slip)
	part("Table", V3(7, 0.4, 4.4), CF(w("kit", KIT_TABLE.X, 2.4, KIT_TABLE.Z)), C3(120, 82, 52), Enum.Material.Wood)
	for _, sx in ipairs({-3, 3}) do for _, sz in ipairs({-1.8, 1.8}) do part("Leg", V3(0.4, 2.4, 0.4), CF(w("kit", KIT_TABLE.X + sx, 1.2, KIT_TABLE.Z + sz)), C3(96, 64, 40)) end end
	if purse then
		RP.purse(CF(w("kit", KIT_TABLE.X, 2.6, KIT_TABLE.Z)), workspace.FX)
		CH = RP.receipt(CF(w("kit", KIT_TABLE.X, 6.7, KIT_TABLE.Z - 0.9)))
		mark("FM_Receipt", w("kit", KIT_TABLE.X, 6.7, KIT_TABLE.Z), V3(2, 4, 1))
	end
	if slip then
		CH = RP.receipt(CF(w("kit", 3.6, 2.66, -3.4)) * CFA(math.pi / 2, 0, 0))
	end
end
local function sticker(K, who)
	local m = K.actor(who); local h = m:FindFirstChild("ClassicHead") or m.Head
	local s = RP.sticker(h); extras[#extras + 1] = s
	return s
end
local function queue(after)
	local at, z = {}, 21.5
	local names = after and {"OK2", "OK3", "OK4"} or {"OK1", "OK2", "OK3", "OK4"}
	for i, n in ipairs(names) do at[n] = {0, z - (i - 1) * 4.5, 0, z - (i - 1) * 4.5 + 10, f = "neutral"} end
	return at
end
local MZ = {b = 3.5, a = 8.0}   -- Mom's queue z before / after the shuffle (Sam stands at x 1.7 beside her)
local function sat(o)   -- store `at` table
	local at = {Kid1 = {7, 29.0, 7, 20, sit = 4.45, f = "sad"}}
	if o.q then for k, v in pairs(queue(o.q == "a")) do at[k] = v end end
	for k, v in pairs(o.extra or {}) do at[k] = v end
	return at
end
local function sstage(K, o)
	YAWB = o.yaw or 24
	stage(K, "store", {at = sat(o)})
	sticker(K, "Kid1")
	mark("FM_Boy", w("store", 7, 6.4, 29), V3(2, 3, 2))
	clockText(o.clock or "8:15")
end
local function queueMom(q, z, face) return {Mom = {0, MZ[q], 0, MZ[q] + 10, f = face or "worried"}, Sam = {1.7, MZ[q], 1.7, MZ[q] + 10, f = "scared"}} end
local function shreds(K, n, c, spread, seed)   -- n receipt shreds on the floor round c = {x, z}
	local r = Random.new(seed or 5); local out = {}
	for i = 1, n do
		local p = w("store", c[1] + r:NextNumber(-spread, spread), 0.06, c[2] + r:NextNumber(-spread, spread))
		out[i] = RP.shreds(p, 1)[1]
	end
	return out
end
local function tween(p, t, props) TS:Create(p, TweenInfo.new(t, Enum.EasingStyle.Quad), props):Play() end
local SAMHANG = nil

---------------------------------------------------------------------------------------------------------- 1: flash-forward + the receipt in the purse
line(1, function(K)
	stage(K, "store", {at = {Sam = {2.3, 9.3, 2.3, 0, f = "scared", pose = "handup"}, Mom = {1.5, -2.6, 0, -9, e = "kit", f = "sad"}}})
	clockText("8:15")
	kitchen(K, true, false)
	clNew(w("store", 0, 0, 14), w("store", 0, 0, 0)); CL.busy = true; CL.armR = 1.25; CL.armL = 0.3
	mark("FM_Er", w("store", 0, 9.6, 14), V3(2, 3, 2))
end, function(K, S)
	hang(K, S, 0, "Sam")
	beep(S, 0.05)
	local t2 = bt(S, 2, 1.0)
	fx(S, t2 - 0.03, function()
		unhang(); spot(K, "Sam", w("kit", -1.5, 0, -2.8), w("kit", 5, 0, -3)); K.face("Sam", "worried", 0.1); K.pose("Sam", nil, 0)
	end)
	cue(K, S, "Mom", t2, nil, nil, "reach")
	fx(S, t2 + 0.25, function() if CH then tween(CH, 0.7, {CFrame = CH.CFrame + V3(0, 0.5, 0.3)}) end end)
end, LOOK, {
	kkh("Sam", "store", {4.6, 4.8, 3.6}, {2.2, 8.0, 9.3}, 48, 0.1, 0),
	kkh("FM_Receipt", "kit", {5.2, 6.9, -8.2}, {5.2, 6.9, -3.0}, 72, 0.1, 0),
	fk("Mom", "kit", 1.5, -2.6, 0, -9, 0, 4.9, 4.6, 40),
	fk("Sam", "kit", -1.5, -2.8, 1.5, -8, 0, 4.7, 4.6, 40),
})

---------------------------------------------------------------------------------------------------------- 2-5 kitchen
line(2, function(K)
	stage(K, "kit", {at = {Sam = {-1.5, -2.8, 1.5, -8, f = "worried"}, Mom = {1.5, -2.6, 0, -9, f = "sad", pose = "reach"}}})
	kitchen(K, true, false)
end, function(K, S)
	fx(S, 0.3, function() if CH then tween(CH, 1.0, {CFrame = CH.CFrame + V3(-3.2, -3.4, 0.2) * 0.5}) end end)
	cue(K, S, "Sam", bt(S, 2, 1.0), nil, "scared", "flinch")
end, LOOK, {
	kk({"Sam", "Mom"}, "kit", {1.4, 5.8, -9.2}, {2.2, 4.4, -2.7}, 58),
	fk("Sam", "kit", -1.5, -2.8, 1.5, -8, 12, 4.7, 4.4, 40),
	fk("Mom", "kit", 1.5, -2.6, 0, -9, -12, 4.9, 4.6, 40),
})
line(3, function(K)
	stage(K, "kit", {at = {Sam = {-1.5, -2.8, 1.5, -8, f = "worried"}, Mom = {1.5, -2.6, 0, -9, f = "neutral"}}})
	kitchen(K, true, false)
	local b = weld(K, "Sam", "RightHand", V3(1.5, 0.8, 1.5), CF(0, -0.7, -0.6), C3(240, 238, 230)); b.Shape = Enum.PartType.Cylinder
end, function(K, S)
	cue(K, S, "Sam", 0.2, nil, "worried", "holdup")
	cue(K, S, "Sam", bt(S, 2, 1.4), nil, "sad", "reach")
	cue(K, S, "Mom", bt(S, 3, 2.6), nil, "sad")
end, LOOK, {
	fk("Sam", "kit", -1.5, -2.8, 1.5, -8, 0, 4.7, 5.2, 44),
	fk("Mom", "kit", 1.5, -2.6, 0, -9, 10, 4.9, 4.6, 40),
	kk({"Sam", "Mom"}, "kit", {0, 5.6, -8.6}, {0, 4.0, -2.6}, 62),
})
line(4, function(K)
	stage(K, "kit", {at = {Sam = {-1.5, -2.8, 3.6, -3.4, f = "worried"}, Mom = {2.0, -2.6, 3.6, -3.4, f = "sad", pose = "headdown"}}})
	kitchen(K, false, true)
	mark("FM_Slip", w("kit", 3.6, 2.8, -3.4), V3(2, 1, 2))
end, function(K, S)
	cue(K, S, "Mom", 0.4, nil, "cry")
	cue(K, S, "Sam", bt(S, 2, 1.4), nil, "sad", "stiff")
end, LOOK, {
	fk("Mom", "kit", 2.0, -2.6, 0, -9, 0, 4.9, 4.2, 38),
	kk("FM_Slip", "kit", {3.6, 6.0, -8.0}, {3.6, 2.7, -3.4}, 46, 0.1),
	fk("Sam", "kit", -1.5, -2.8, 1.5, -8, 10, 4.7, 4.6, 40),
})
line(5, function(K)
	stage(K, "kit", {at = {Sam = {-1.5, -2.8, 1.5, -8, f = "scared", pose = "tie"}, Mom = {1.5, -2.6, 0, -9, f = "worried"}}})
	kitchen(K, true, false)
	card(CFrame.lookAt(w("kit", 0, 9.6, 8.6), w("kit", 0, 9.6, 0)), V3(5.4, 2.4, 0.2), "8:15  STORE CLOSES 9:00", C3(30, 30, 36), C3(255, 120, 90))
	mark("FM_Clock", w("kit", 0, 9.6, 8.0), V3(3, 2, 1))
end, function(K, S)
	local t2 = bt(S, 2, 1.2)
	fx(S, t2, function()
		K.pose("Mom", "grab", 0.15)
		for _, d in ipairs(workspace.FX:GetChildren()) do if d.Name == "Purse" then d:Destroy() end end
		if CH then CH:Destroy() end
		local pu = weld(K, "Mom", "LeftHand", V3(2.4, 1.8, 1.0), CF(0, -1.0, -0.2), C3(120, 70, 50))
		weld(K, "Mom", "LeftHand", V3(0.7, 2.2, 0.08), CF(0, -0.2, -0.7), C3(250, 248, 240))
	end)
	cue(K, S, "Sam", bt(S, 3, 2.4), nil, "determined", "none")
end, LOOK, {
	kk({"Sam", "Mom"}, "kit", {0, 5.6, -8.6}, {0, 5.0, -2.6}, 66),
	fk("Mom", "kit", 1.5, -2.6, 0, -9, 0, 4.9, 4.6, 40),
	fk("Sam", "kit", -1.5, -2.8, 1.5, -8, 0, 4.7, 4.6, 40),
	kk("FM_Clock", "kit", {0, 8.6, -5.0}, {0, 9.6, 8.0}, 46, 0.1),
})

---------------------------------------------------------------------------------------------------------- 6-12 the store
line(6, function(K)
	sstage(K, {q = "b", extra = {Mom = {0, -24, 0, 4, f = "worried"}, Sam = {1.7, -24, 1.7, 4, f = "scared"}}})
	clNew(w("store", -2, 0, 27.4), w("store", -2, 0, 0)); mark("FM_Clerk", w("store", -2, 9.0, 27.4), V3(4, 8, 4))
end, function(K, S)
	go(K, S, 0.0, "Mom", w("store", 0, 0, MZ.b), 6.5); go(K, S, 0.1, "Sam", w("store", 1.7, 0, MZ.b), 6.6)
end, LOOK, {
	kkh({"Mom", "Sam"}, "store", {0, 8.4, -30.4}, {0, 5.5, 12}, 62, 0.1, 0),
	kkh("Sam", "store", {-5.4, 5.4, -10}, {1.7, 4.8, -2}, 48, 0.1),
	kk("FM_Clerk", "store", {4, 7.0, 6}, {-2, 8.5, 27.4}, 40, 0.12),
})
line(7, function(K)
	sstage(K, {q = "b", extra = queueMom("b")})
	clNew(w("store", -2, 0, 27.4), w("store", -2, 0, 0)); CL.yaw0 = 0; mark("FM_Clerk", w("store", -2, 9.6, 27.4), V3(4, 8, 4))
end, function(K, S)
	clSet(S, 0.3, "yaw", 0.4, 0.8); clSet(S, 1.4, "yaw", -0.2, 0.9)
	cue(K, S, "Sam", 0.5, nil, "scared", "flinch")
end, LOOK, {
	kk("FM_Clerk", "store", {-2, 2.8, 14}, {-2, 9.5, 27.4}, 60, 0.12, 0),
	fs("Sam", 1.7, MZ.b, 30, 4.0, 38, 5.0),
	kk("FM_Clerk", "store", {-2.5, 10.4, 19}, {-2, 10.8, 27.4}, 34, 0.1, 0),
})
line(8, function(K)
	sstage(K, {q = "b", extra = queueMom("b")})
	clNew(w("store", -2, 0, 27.4), w("store", -2, 0, 0))
end, function(K, S)
	cue(K, S, "Kid1", 0.2, nil, "scared", "headdown")
	cue(K, S, "Sam", bt(S, 2, 1.2), nil, "shocked", "none")
end, LOOK, {
	fk("Kid1", "store", 7, 29, 7, 20, 0, 8.4, 4.4, 40),
	kk("FM_Boy", "store", {3, 8.0, 19}, {7, 6.8, 29}, 46, 0.1, 0),
	fs("Sam", 1.7, MZ.b, -25, 4.0, 38, 5.0),
})
line(9, function(K)
	sstage(K, {q = "b", extra = queueMom("b")})
	clNew(w("store", -2, 0, 27.4), w("store", -2, 0, 0))
	for i = 1, 3 do weld(K, "Mom", "RightHand", V3(0.7, 0.12, 0.7), CF(0.25 * (i - 2), -0.7, -0.5 - 0.1 * i), C3(236, 196, 60)).Shape = Enum.PartType.Cylinder end
end, function(K, S)
	cue(K, S, "Mom", 0.2, nil, "worried", "reach")
	cue(K, S, "Sam", bt(S, 2, 1.2), nil, "scared", "none")
end, LOOK, {
	fs("Mom", 0, MZ.b, 30, 4.2, 38, 5.2),
	kk({"OK4", "Mom"}, "store", {5.2, 6.2, -2.0}, {0, 5.0, 8}, 52, 0.1),
	fs("Sam", 1.7, MZ.b, 40, 4.0, 38, 5.0),
})
line(10, function(K)
	sstage(K, {q = "b", extra = queueMom("b")})
	clNew(w("store", -2, 0, 27.4), w("store", -2, 0, 0))
end, function(K, S)
	cue(K, S, "Sam", 0.2, nil, "worried", "none")
	cue(K, S, "Sam", bt(S, 2, 1.2), nil, "scared", "lookup")
end, LOOK, {
	fs("Sam", 1.7, MZ.b, 35, 4.0, 38, 5.0),
	kkh("Sam", "store", {1.4, 5.6, -1.6}, {1.7, 5.2, 12}, 40, 0.1, 0),
	fs("Mom", 0, MZ.b, -30, 4.2, 38, 5.2),
})
line(11, function(K)
	sstage(K, {q = "b", extra = queueMom("b")})
	clNew(w("store", -2, 0, 27.4), w("store", -2, 0, 0))
	for i = 1, 3 do weld(K, "Mom", "RightHand", V3(0.7, 0.12, 0.7), CF(0.25 * (i - 2), -0.7, -0.5 - 0.1 * i), C3(236, 196, 60)).Shape = Enum.PartType.Cylinder end
end, function(K, S)
	cue(K, S, "Sam", 0.1, nil, "sad", "holdup")
	cue(K, S, "Mom", bt(S, 2, 1.8), nil, "worried", "reach")
end, LOOK, {
	fs("Sam", 1.7, MZ.b, 30, 4.0, 40, 5.0),
	fs("Mom", 0, MZ.b, -30, 4.2, 38, 5.2),
	med("Sam", 30),
})
line(12, function(K)
	sstage(K, {q = "b", extra = queueMom("b")})
	clNew(w("store", -2, 0, 27.4), w("store", -2, 0, 0)); CL.busy = true; CL.armR = 0.3
	mark("FM_Clerk", w("store", -2, 7.0, 27.4), V3(4, 6, 4))
end, function(K, S)
	local t2 = bt(S, 2, 1.0)
	clSet(S, t2 - 0.3, "armR", 1.4, 0.3); beep(S, t2); clSet(S, t2 + 0.2, "armR", 0.3, 0.5)
	go(K, S, t2 + 0.1, "OK1", w("store", -6, 0, -20), 6)
	for _, n in ipairs({"OK2", "OK3", "OK4"}) do go(K, S, t2 + 0.6, n, w("store", 0, 0, 0) + (K.actor(n).HumanoidRootPart.Position - w("store", 0, 0, 0)) + V3(0, 0, 4.5), 5) end
	go(K, S, t2 + 0.9, "Mom", w("store", 0, 0, MZ.a), 5); go(K, S, t2 + 0.9, "Sam", w("store", 1.7, 0, MZ.a), 5)
end, LOOK, {
	kk("FM_Clerk", "store", {-7.0, 7.4, 14}, {-1.5, 6.6, 26.5}, 46, 0.1, 0),
	kk({"OK2", "OK3", "OK4", "Mom"}, "store", {6, 6.5, -1}, {0, 4.5, 11}, 56, 0.1),
	fs("Mom", 0, MZ.b, 25, 4.2, 38, 5.2),
})

---------------------------------------------------------------------------------------------------------- 13-16 the receipt
local function beside(K)   -- the Clerk stoops beside Sam
	clNew(w("store", 8.3, 0, MZ.a), w("store", 1.7, 0, MZ.a)); CL.busy = true; CL.lean = 0.45; CL.yaw0 = 0
end
local function purseOnMom(K)
	weld(K, "Mom", "LeftHand", V3(2.4, 1.8, 1.0), CF(0, -1.0, -0.2), C3(120, 70, 50))
	return weld(K, "Mom", "LeftHand", V3(0.7, 2.2, 0.08), CF(0, -0.2, -0.7), C3(250, 248, 240))
end
line(13, function(K)
	sstage(K, {q = "a", extra = queueMom("a")}); beside(K); purseOnMom(K)
end, function(K, S)
	clSet(S, 0.2, "lean", 0.5, 0.8); clSet(S, 0.2, "yaw", 0.35, 0.8)
	cue(K, S, "Sam", 0.4, nil, "scared", "flinch")
end, LOOK, {
	kk({"Sam"}, "store", {-1.8, 5.6, 13.0}, {3.2, 6.0, MZ.a}, 44, 0.1, 0),
	fs("Sam", 1.7, MZ.a, 40, 4.0, 38, 5.0),
	fs("Mom", 0, MZ.a, -30, 4.2, 38, 5.2),
})
line(14, function(K)
	sstage(K, {q = "a", extra = queueMom("a")}); beside(K); purseOnMom(K)
end, function(K, S)
	local t = bt(S, 2, 1.4)
	clSet(S, 0.0, "armR", 1.0, 0.4); clSet(S, t, "armR", 0.75, 0.15); clSet(S, t + 0.25, "armR", 1.0, 0.15); clSet(S, t + 0.5, "armR", 0.75, 0.15)
	cue(K, S, "Sam", 0.3, nil, "scared", "none"); cue(K, S, "Sam", t + 0.5, nil, "worried", "lookup")
end, LOOK, {
	kk("Mom", "store", {5.8, 7.0, 12.5}, {-0.8, 5.0, MZ.a}, 44, 0.1, 0),
	fs("Sam", 1.7, MZ.a, 40, 4.0, 38, 5.0),
	fs("Mom", 0, MZ.a, -35, 4.2, 38, 5.2),
})
line(15, function(K)
	sstage(K, {q = "a", extra = queueMom("a")}); purseOnMom(K)
	clNew(w("store", -2, 0, 27.4), w("store", -2, 0, 0))
end, function(K, S)
	cue(K, S, "Sam", 0.1, nil, "determined", "stiff")
end, LOOK, {
	fs("Sam", 1.7, MZ.a, 20, 3.8, 36, 5.0),
	fs("Sam", 1.7, MZ.a, -30, 4.0, 38, 5.0),
})
line(16, function(K)
	sstage(K, {q = "a", extra = queueMom("a")}); CH = purseOnMom(K)
	clNew(w("store", -2, 0, 27.4), w("store", -2, 0, 0))
end, function(K, S)
	cue(K, S, "Mom", 0.1, nil, "worried", "pockets")
	local t2 = bt(S, 2, 1.2)
	fx(S, t2, function()
		if CH then CH:Destroy() end
		weld(K, "Sam", "RightHand", V3(0.7, 2.2, 0.08), CF(0, -0.3, -0.5), C3(250, 248, 240))
		K.pose("Sam", "reach", 0.2); K.face("Sam", "determined", 0.1)
	end)
end, LOOK, {
	kk("Sam", "store", {-1.4, 6.2, 5.0}, {1.5, 4.6, MZ.a}, 46, 0.1, 0),
	fs("Mom", 0, MZ.a, 45, 4.2, 38, 5.2),
	fs("Sam", 1.7, MZ.a, -25, 3.8, 36, 5.0),
})

---------------------------------------------------------------------------------------------------------- 17-19 tearing
local CAN = {-8.6, 7.2}
line(17, function(K)
	sstage(K, {q = "a", extra = {Mom = {0, MZ.a, 0, MZ.a + 10, f = "worried"}, Sam = {CAN[1], CAN[2], 0, CAN[2], f = "determined", pose = "kneel"}}})
	clNew(w("store", -2, 0, 27.4), w("store", -2, 0, 0))
	weld(K, "Sam", "RightHand", V3(0.7, 2.2, 0.08), CF(0, -0.3, -0.5), C3(250, 248, 240))
	mark("FM_Hands", w("store", CAN[1] + 1.0, 3.8, CAN[2]), V3(1, 1, 1))
end, function(K, S)
	local t2, t3 = bt(S, 2, 1.0), bt(S, 3, 2.0)
	for _, t in ipairs({t2, t3}) do
		fx(S, t, function()
			K.pose("Sam", "tie", 0.1)
			for _, d in ipairs(K.actor("Sam"):GetChildren()) do if d.Name == "HandProp" then d.Size = V3(d.Size.X, d.Size.Y * 0.5, d.Size.Z) end end
		end)
	end
end, LOOK, {
	kk("Sam", "store", {-4.5, 7.6, 9.6}, {CAN[1], 3.8, CAN[2]}, 40, 0.1, 0),
	fk("Sam", "store", CAN[1], CAN[2], 0, CAN[2], 20, 3.8, 4.0, 36),
	kk("FM_Hands", "store", {-5.0, 4.6, 12.0}, {CAN[1] + 1.0, 3.8, CAN[2]}, 36, 0.08),
})
line(18, function(K)
	sstage(K, {q = "a", extra = {Mom = {0, MZ.a, 0, MZ.a + 10, f = "worried"}, Sam = {-5.6, 13.2, 6, 13.2, f = "determined"}}})
	clNew(w("store", -2, 0, 27.4), w("store", -2, 0, 0))
end, function(K, S)
	local t2 = bt(S, 2, 1.0)
	cue(K, S, "Sam", t2 - 0.3, nil, "angry", "handup")
	fx(S, t2, function()
		local n = 13; local r = Random.new(9)
		local hand = K.actor("Sam").RightHand.Position
		for i = 1, n do
			local s = RP.shreds(hand + V3(0, 1.5, 0), 1)[1]
			local to = w("store", -5.6 + r:NextNumber(-3.5, 3.5), 0.1, 13.2 + r:NextNumber(-3.5, 3.5))
			tween(s, 0.5, {Position = hand + V3(r:NextNumber(-2, 2), 6, r:NextNumber(-2, 2))})
			task.delay(0.5, function() if s.Parent then tween(s, 1.4 + r:NextNumber(), {Position = to, CFrame = CF(to) * CFA(r:NextNumber() * 6, r:NextNumber() * 6, 0)}) end end)
		end
	end)
end, LOOK, {
	kk("Sam", "store", {-2.6, 1.8, 11.6}, {-5.6, 7.4, 13.2}, 54, 0.1, 0),
	fk("Sam", "store", -5.6, 13.2, 6, 13.2, 25, 5.4, 4.2, 38),
	kk("Sam", "store", {-1.2, 9.5, 14.0}, {-5.6, 4.2, 13.2}, 46, 0.1, 0),
})
local function floorShreds(K, n) return shreds(K, n, {-5.6, 13.2}, 3.2, 9) end
line(19, function(K)
	sstage(K, {q = "a", extra = {Mom = {0, MZ.a, 0, MZ.a + 10, f = "worried"}, Sam = {-5.6, 13.2, 6, 13.2, f = "angry"}}})
	clNew(w("store", -2, 0, 27.4), w("store", -2, 0, 0)); floorShreds(K, 13)
end, function(K, S)
	local t = 0.1
	for i = 0, 7 do fx(S, t + i * 0.3, function() K.pose("Sam", i % 2 == 0 and "stompA" or "stompB", 0.08) end) end
end, LOOK, {
	kk("Sam", "store", {-1.2, 2.4, 9.5}, {-5.6, 3.2, 13.2}, 52, 0.1, 0),
	fk("Sam", "store", -5.6, 13.2, 6, 13.2, 25, 5.4, 4.0, 36),
	kk("Sam", "store", {-3.0, 8.0, 8.0}, {-5.6, 3.0, 13.2}, 50, 0.1, 0),
})

---------------------------------------------------------------------------------------------------------- 20-24 the Clerk takes him
local SAMV = V3(-5.6, 0, 13.2)
local function clerkAtSam(arm) return clAt(w("store", -5.6, 6.9, 13.2), V3(0.35, 0, -1), arm) end
line(20, function(K)
	sstage(K, {q = "a", extra = {Mom = {0, MZ.a, 0, MZ.a + 10, f = "worried"}, Sam = {-5.6, 13.2, 6, 13.2, f = "angry"}}})
	clNew(w("store", -2, 0, 27.4), w("store", -2, 0, 0)); floorShreds(K, 13)
end, function(K, S)
	turn(S, 0.2, K, "Mom", w("store", -5.6, 0, 13.2), 0.35)
	cue(K, S, "Mom", 0.5, nil, "shocked", "stiff"); cue(K, S, "Sam", bt(S, 2, 1.0), nil, "scared", "flinch")
	local p0 = clerkAtSam(1.25)
	clWalk(S, 0.4, w("store", -2, 0, 27.4), V3(p0.X, FL, p0.Z) + V3(-0.8, 0, 3.5), math.max(2.0, S.dur - 0.5), V3(-0.4, 0, -1))
end, LOOK, {
	fs("Mom", 0, MZ.a, 40, 3.6, 36, 5.2, MZ.a + 10),
	fk("Mom", "store", 0, MZ.a, -5.6, 13.2, 35, 5.2, 4.0, 36),
	fk("Sam", "store", -5.6, 13.2, 6, 13.2, 25, 5.4, 4.0, 38),
})
line(21, function(K)
	local tgt = w("store", -5.6, 6.4, 13.2)
	local base, F = clerkAtSam(1.25)
	sstage(K, {q = "a", extra = {Mom = {0, MZ.a, 0, MZ.a + 10, f = "shocked"}, Sam = {-5.6, 13.2, 6, 13.2, f = "scared"}}})
	clNew(base, base + F * 5); CL.busy = true; CL.armR = 0.4
	floorShreds(K, 13)
end, function(K, S)
	local t2 = bt(S, 1, 0.9)
	clSet(S, 0.0, "armR", 1.25, 0.5); beep(S, 0.5)
	fx(S, 0.5, function() sticker(K, "Sam"); K.face("Sam", "shocked", 0.05) end)
end, LOOK, {
	kk({"Sam"}, "store", {-1.6, 7.2, 18.0}, {-5.6, 6.8, 13.2}, 42, 0.1, 0),
	fk("Sam", "store", -5.6, 13.2, 6, 13.2, 20, 5.6, 3.6, 36),
})
line(22, function(K)
	local base, F = clerkAtSam(1.25)
	sstage(K, {q = "a", extra = {Mom = {0, MZ.a, 0, MZ.a + 10, f = "scared"}, Sam = {-5.6, 13.2, 6, 13.2, f = "scared"}}})
	clNew(base, base + F * 5); CL.busy = true; CL.armR = 0.5; CL.yaw0 = 0
	sticker(K, "Sam"); floorShreds(K, 13)
	mark("FM_Clerk", w("store", base.X - FL * 0 - w("store", 0, 0, 0).X, 9.8, base.Z - w("store", 0, 0, 0).Z), V3(2, 3, 2))
end, function(K, S)
	clSet(S, 0.6, "armL", -1.2, 0.5); clSet(S, 0.6, "yaw", 0.5, 0.6)
	cue(K, S, "Sam", 0.5, nil, "cry", "flinch")
end, LOOK, {
	kk("FM_Clerk", "store", {-1.0, 8.0, 8.0}, {-4.4, 9.8, 17.5}, 40, 0.1, 0),
	kk({"Sam", "Kid1"}, "store", {-0.5, 6.4, 6.0}, {-1.0, 6.0, 20}, 54, 0.1, 0),
	fk("Sam", "store", -5.6, 13.2, 6, 13.2, -25, 5.4, 4.0, 38),
})
line(23, function(K)
	local base, F = clerkAtSam(0.4)
	sstage(K, {q = "a", extra = {Mom = {-1.4, 11.2, -3.8, 17.0, f = "scared"}, Sam = {-5.6, 13.2, 6, 13.2, f = "cry"}}})
	clNew(base, base + F * 5); CL.busy = true; CL.armR = 0.4
	sticker(K, "Sam")
end, function(K, S)
	clSet(S, 0.1, "armR", 1.25, 0.9); hang(K, S, 0.12, "Sam")
	cue(K, S, "Sam", 0.1, nil, "scared", "handup")
	cue(K, S, "Mom", 0.4, nil, "scared", "reach")
end, LOOK, {
	kk("Sam", "store", {-0.2, 2.2, 14.5}, {-4.5, 6.4, 14.4}, 56, 0.1, 0),
	kk("Sam", "store", {-1.3, 5.0, 9.0}, {-4.4, 6.8, 14.0}, 44, 0.1, 0),
	kk("Sam", "store", {0.6, 8.6, 16.0}, {-4.6, 5.8, 14.0}, 52, 0.1, 0),
})
line(24, function(K)
	local base, F = clerkAtSam(1.25)
	sstage(K, {q = "a", extra = {Mom = {-2.2, 11.6, -3.8, 17.0, f = "scared"}, Sam = {-5.6, 13.2, 6, 13.2, f = "cry"}}})
	clNew(base, base + F * 5); CL.busy = true; CL.armR = 1.25
	sticker(K, "Sam")
	mark("FM_Clerk", w("store", base.X - w("store", 0, 0, 0).X, 9.8, base.Z - w("store", 0, 0, 0).Z), V3(2, 3, 2))
end, function(K, S)
	hang(K, S, 0.12, "Sam")
	cue(K, S, "Mom", bt(S, 1, 0.2), nil, "angry", "grab")
	cue(K, S, "Mom", bt(S, 2, 1.4), nil, "angry", "grab")
end, LOOK, {
	fk("Mom", "store", -2.2, 11.6, -3.8, 17.0, 25, 5.2, 4.0, 38),
	kk("FM_Clerk", "store", {-1.6, 8.2, 8.6}, {-4.4, 9.8, 17.6}, 42, 0.1, 0),
})

---------------------------------------------------------------------------------------------------------- 25-27 at the counter
local CBASE = V3(-2.8, 0, 26.5)
local function counterStage(K, f1, f2, sam, clk)
	sstage(K, {yaw = 62, extra = {Mom = {1.8, 20.4, 1.8, 30, f = f1 or "angry"}, Sam = {0.4, 18.5, 0.4, 30, f = f2 or "scared"}}, clock = clk})
	clNew(V3(CBASE.X + w("store", 0, 0, 0).X, FL, CBASE.Z), w("store", -2.8, 0, 0)); CL.busy = true; CL.armR = 1.25
	if sam then sticker(K, "Sam") end
end
line(25, function(K)
	counterStage(K, "angry", "scared", true)
	for i = 1, 4 do weld(K, "Mom", "RightHand", V3(0.8, 0.14, 0.8), CF(0.2 * (i - 2), -0.7, -0.5), C3(236, 196, 60)).Shape = Enum.PartType.Cylinder end
end, function(K, S)
	hang(K, S, 0.12, "Sam")
	local t2 = bt(S, 2, 1.0)
	cue(K, S, "Mom", t2 - 0.3, nil, "angry", "reach")
	fx(S, t2, function()
		for _, d in ipairs(K.actor("Mom"):GetChildren()) do
			if d.Name == "HandProp" then
				d.Anchored = true; local to = w("store", 0.4 + math.random() * 2, 4.5, 23.4 + math.random()); d:FindFirstChildOfClass("WeldConstraint"):Destroy()
				tween(d, 0.18, {Position = to})
			end
		end
	end)
	cue(K, S, "Mom", t2 + 1.0, nil, "worried", "lookup")
end, LOOK, {
	CC(),
	CB(),
	CA(),
})
line(26, function(K)
	counterStage(K, "worried", "scared", true)
	mark("FM_Sign", w("store", 1, 5.7, 22.8), V3(3, 2, 1))
end, function(K, S)
	hang(K, S, 0.12, "Sam")
	cue(K, S, "Mom", 0.2, nil, "shocked", "reach")
end, LOOK, {
	kk("FM_Sign", "store", {0.4, 6.0, 17.6}, {1, 5.7, 22.8}, 36, 0.06, 0),
	CA(),
	CB(),
})
line(27, function(K)
	counterStage(K, "sad", "worried", true)
end, function(K, S)
	hang(K, S, 0.12, "Sam")
	cue(K, S, "Mom", 0.2, nil, "sad", "reach")
	cue(K, S, "Sam", bt(S, 2, 1.4), nil, "sad", "handup")
end, LOOK, {
	CB(),
	CA(),
	CC(),
})

---------------------------------------------------------------------------------------------------------- 28-30 the paper
line(28, function(K)
	counterStage(K, "scared", "scared", true, "8:56")
end, function(K, S)
	hang(K, S, 0.12, "Sam")
	local t2 = bt(S, 2, 1.2)
	local y0
	fx(S, 0.05, function() y0 = K.actor("Sam").HumanoidRootPart.Position.Y end)
	fx(S, t2, function()
		unhang(); local m = K.actor("Sam"); local r = m.HumanoidRootPart
		local off = r.CFrame:ToObjectSpace(m:GetPivot()); local p0 = r.Position; local t0 = os.clock()
		local to = V3(w("store", 0.4, 0, 18.5).X, y0 or 3.0, w("store", 0.4, 0, 18.5).Z)
		K.pose("Sam", "kneel", 0.1)
		hb(function()
			local u = math.clamp((os.clock() - t0) / 0.35, 0, 1)
			local pp = p0:Lerp(to, u * u)
			m:PivotTo(CFrame.lookAt(pp, pp + V3(0, 0, -1)) * off)
			return u >= 1
		end)
	end)
	cue(K, S, "Sam", t2 - 0.5, nil, "angry", "flinch")
end, LOOK, {
	CA(),
	CC(),
	CB(),
})
line(29, function(K)
	sstage(K, {q = "a", extra = {Mom = {-5, 15.2, -5, 8, f = "worried", pose = "kneel"}, Sam = {-5, 11.4, -5, 18, f = "determined", pose = "kneel"}}, clock = "8:57"})
	clNew(w("store", -2, 0, 27.4), w("store", -2, 0, 0))
	CH = floorShreds(K, 13)
end, function(K, S)
	for i = 1, 12 do fx(S, 0.3 + (i - 1) * math.max(0.25, (S.dur - 0.8) / 12), function() local s = CH[i]; if s and s.Parent then tween(s, 0.2, {Transparency = 1}) end end) end
end, LOOK, {
	kkh({"Sam", "Mom"}, "store", {0.5, 3.6, 13.2}, {-5.0, 2.4, 13.3}, 52, 0.08, 0),
	kkh("Sam", "store", {-1.5, 3.2, 8.0}, {-5, 2.6, 11.4}, 40, 0.08, 0),
	kkh("Mom", "store", {-1.5, 3.4, 18.5}, {-5, 2.8, 15.2}, 40, 0.08, 0),
})
line(30, function(K)
	sstage(K, {yaw = 62, extra = {Mom = {1.2, 20.4, 1.2, 30, f = "worried", pose = "reach"}, Sam = {-1.8, 20.2, 1.2, 30, f = "worried"}}, clock = "8:58"})
	clNew(V3(w("store", -2.8, 0, 0).X, FL, w("store", 0, 0, 26.5).Z), w("store", -2.8, 0, 0))
	-- taped receipt on the counter: pieces fade in, one corner missing
	local cx, cz = 0.4, 23.6
	local pcs = {{-0.6, 0.0, 1.0, 1.2}, {0.6, 0.0, 1.0, 1.2}, {-0.6, 1.1, 1.0, 1.0}, {0.6, 1.1, 1.0, 1.0}}   -- the 4th (far right) corner stays missing
	for i, q in ipairs(pcs) do
		local p = part("Piece", V3(q[3], 0.05, q[4]), CF(w("store", cx + q[1], 3.6, cz + q[2])), C3(250, 248, 240)); p.Transparency = i == 4 and 1 or 0.9
		CH = CH or {}; CH[i] = p
	end
	mark("FM_Tape", w("store", cx, 3.8, cz), V3(3, 1, 3))
end, function(K, S)
	local d = math.max(0.4, (S.dur - 0.6) / 3)
	for i = 1, 3 do fx(S, 0.3 + (i - 1) * d, function() if CH[i] then tween(CH[i], 0.25, {Transparency = 0}) end end) end
end, LOOK, {
	CB(),
	CC(),
	CA(),
})

---------------------------------------------------------------------------------------------------------- 31-35
local SHOE
line(31, function(K)
	counterStage(K, "worried", "scared", true, "0:10")
	SHOE = weld(K, "Sam", "RightFoot", V3(1.2, 0.6, 2.0), CF(0, -0.2, -0.2), C3(30, 30, 36))
	weld(K, "Sam", "RightFoot", V3(0.7, 0.05, 0.7), CF(0, -0.55, 0.2), C3(250, 248, 240))
end, function(K, S)
	hang(K, S, 0.12, "Sam")
	clSet(S, 0.2, "armR", 1.45, 0.8); clSet(S, 0.2, "yaw", 0.6, 0.6)
	countdown(S, 0.3, 10, 8, S.dur - 0.4)
	cue(K, S, "Sam", 0.3, nil, "cry", "flinch")
end, LOOK, {
	CA(),
	CC(),
	CB(),
})
line(32, function(K)
	counterStage(K, "worried", "scared", true, "0:07")
	SHOE = weld(K, "Sam", "RightFoot", V3(1.2, 0.6, 2.0), CF(0, -0.2, -0.2), C3(30, 30, 36))
	weld(K, "Sam", "RightFoot", V3(0.7, 0.05, 0.7), CF(0, -0.55, 0.2), C3(250, 248, 240))
	mark("FM_Shoe", w("store", 0.4, 3.4, 21.6), V3(2, 2, 2))
end, function(K, S)
	hang(K, S, 0.12, "Sam")
	countdown(S, 0.1, 7, 5, S.dur - 0.2)
	cue(K, S, "Kid1", 0.1, nil, "scared", "reach")
	cue(K, S, "Sam", bt(S, 2, 1.0), nil, "shocked", "flinch")
end, LOOK, {
	fk("Kid1", "store", 7, 29, 7, 20, 0, 8.4, 4.2, 40),
	CA(),
	kk("FM_Shoe", "store", {-1.4, 2.4, 16.6}, {0.4, 3.2, 21.6}, 40, 0.1, 0),
})
line(33, function(K)
	counterStage(K, "worried", "scared", true, "0:03")
	SHOE = weld(K, "Sam", "RightFoot", V3(1.2, 0.6, 2.0), CF(0, -0.2, -0.2), C3(30, 30, 36))
end, function(K, S)
	hang(K, S, 0.12, "Sam")
	local t2 = bt(S, 1, 0.8)
	cue(K, S, "Sam", t2 - 0.3, nil, "angry", "flinch")
	fx(S, t2, function()
		if SHOE and SHOE.Parent then
			for _, c in ipairs(SHOE:GetChildren()) do if c:IsA("WeldConstraint") then c:Destroy() end end
			SHOE.Anchored = true
			tween(SHOE, 0.45, {CFrame = CFrame.new(K.actor("Mom").RightHand.Position + V3(0, 0.8, -0.2)) * CFA(1, 2, 0)})
		end
		K.pose("Mom", "reach", 0.1)
	end)
	fx(S, 0.0, function() clockText("0:03") end)
	fx(S, bt(S, 2, 1.8), function() clockText("0:02"); K.pose("Mom", "reach", 0.1) end)
end, LOOK, {
	CA(),
	CB(),
	CC(),
})
line(34, function(K)
	counterStage(K, "worried", "worried", false, "0:02")
	CL.armR = 1.3; CL.prop("stamp"); sticker(K, "Sam")
	K.place("Sam", w("store", -1.6, 0, 19.8), w("store", 0.4, 0, 30)); K.pose("Sam", nil, 0)
	CH = part("Slip", V3(2.2, 0.05, 2.8), CF(w("store", 0.5, 3.62, 23.9)), C3(250, 248, 240))
	mark("FM_Stamp", w("store", 0.5, 3.8, 23.9), V3(3, 1, 3))
end, function(K, S)
	local t2 = bt(S, 2, 1.0)
	clSet(S, t2 - 0.5, "armR", 0.45, 0.45)
	fx(S, t2, function()
		local p = part("FinalMark", V3(1.8, 0.06, 0.9), CF(w("store", 0.5, 3.7, 23.9)), C3(200, 30, 36))
		IA.text(p, Enum.NormalId.Top, "FINAL SALE", C3(255, 240, 240), 80)
	end)
end, LOOK, {
	kk("FM_Stamp", "store", {-0.2, 5.2, 18.5}, {0.5, 3.8, 23.9}, 46, 0.1, 0),
	CB(),
	CA(),
})
line(35, function(K)
	sstage(K, {yaw = 62, extra = {Mom = {1.8, 20.4, 1.8, 30, f = "sad"}, Sam = {-0.6, 19.6, -0.6, 28, f = "worried"}}, clock = "0:00"})
	clNew(V3(w("store", -2.8, 0, 0).X, FL, w("store", 0, 0, 26.5).Z), w("store", -2.8, 0, 0)); CL.armR = 0.4
	sticker(K, "Sam")
end, function(K, S)
	cue(K, S, "Sam", 0.4, nil, "grin", "none")
	fx(S, 0.5, function()
		for _, d in ipairs(K.actor("Sam"):GetDescendants()) do
			if d.Name == "Sticker" then
				for _, c in ipairs(d:GetChildren()) do if c:IsA("WeldConstraint") then c:Destroy() end end
				d.Anchored = false; d.CanCollide = false; d.AssemblyLinearVelocity = V3(0, -3, 0.5)
				task.delay(1.2, function() if d.Parent then tween(d, 0.2, {Transparency = 1}) end end)
			end
		end
	end)
end, LOOK, {
	CA(),
	CB(),
})

---------------------------------------------------------------------------------------------------------- 36-38 out
local function carry(K, S, t, dur)   -- Sam rides on Mom's arm
	fx(S, t, function()
		local m = K.actor("Sam"); local r = m.HumanoidRootPart; r.Anchored = true; K.stopWalk(m)
		local off = r.CFrame:ToObjectSpace(m:GetPivot()); local mom = K.actor("Mom").HumanoidRootPart
		hb(function()
			if not m.Parent then return true end
			local cf = mom.CFrame
			m:PivotTo(cf * CF(0.9, 0.5, -0.6) * CFA(0, 0, 0.0) * (S.__back and CFA(0, math.pi, 0) or CFA(0, 0, 0)) * off * CFA(0, 0, 0))
			return false
		end)
	end)
end
line(36, function(K)
	sstage(K, {extra = {Mom = {0.8, 14.0, 0.8, 0, f = "sad", pose = "carry"}, Sam = {0.8, 14.0, 0.8, 0, f = "grin"}}, clock = "9:01"})
	clNew(V3(w("store", -2.8, 0, 0).X, FL, w("store", 0, 0, 26.5).Z), w("store", -2.8, 0, 0))
end, function(K, S)
	go(K, S, 0.2, "Mom", w("store", 0.8, 0, 6), 5.0)
	carry(K, S, 0.2)
	cue(K, S, "Sam", 0.3, nil, "grin", "carry")
end, LOOK, {
	med("Mom", 20),
	kkh("Sam", "store", {2.4, 6.2, 8.4}, {0.8, 5.6, 12.0}, 40, 0.1, 0),
})
line(37, function(K)
	sstage(K, {extra = {Mom = {0.8, 6.0, 0.8, 0, f = "sad", pose = "carry"}, Sam = {0.8, 6.0, 0.8, 0, f = "sad"}}, clock = "9:01"})
	clNew(V3(w("store", -2.8, 0, 0).X, FL, w("store", 0, 0, 26.5).Z), w("store", -2.8, 0, 0))
end, function(K, S)
	go(K, S, 0.1, "Mom", w("store", 0.8, 0, 1.5), 3.0)
	fx(S, 0.0, function() S.__back = true end); carry(K, S, 0.1)
	cue(K, S, "Kid1", 0.8, "wave", "sad")
end, LOOK, {
	kkh("Sam", "store", {2.4, 6.2, 1.2}, {0.8, 5.6, 4.6}, 40, 0.1, 0),
	kk("FM_Boy", "store", {1.6, 6.8, 3.0}, {7, 6.9, 29}, 26, 0.06, 0),
})
line(38, function(K)
	sstage(K, {q = nil, extra = {}, clock = "9:01"})
	clNew(V3(w("store", -2.8, 0, 0).X, FL, w("store", 0, 0, 26.5).Z), w("store", -2.8, 0, 0))
end, function(K, S)
	cue(K, S, "Kid1", 0.0, "wave", "sad")
	cue(K, S, "Kid1", bt(S, 2, 1.8), "idle", "sad", "headdown")
end, LOOK, {
	fk("Kid1", "store", 7, 29, 7, 20, 0, 8.4, 4.6, 40),
	fk("Kid1", "store", 7, 29, 7, 20, 10, 8.4, 3.6, 38),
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
			if n == 29 then bs[#bs + 1] = kkh("Sam", "store", {-1.5, 3.2, 8.0}, {-5, 2.6, 11.4}, 40, 0.08, 0)
			elseif n == 36 or n == 37 then
				local zz = (n == 36) and 9.0 or 4.0
				bs[#bs + 1] = kkh((i % 2 == 0) and "Sam" or "Mom", "store", {(i % 2 == 0) and 2.4 or -0.8, 6.2, zz - 3.6}, {0.8, 5.6, zz}, 40, 0.1, 0)
			elseif n >= 25 and n <= 35 then bs[#bs + 1] = COUNTER[(i % 3) + 1]()
			else bs[#bs + 1] = (i % 2 == 0) and med(who, 28) or close(who, -22) end
		end
	end
end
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
