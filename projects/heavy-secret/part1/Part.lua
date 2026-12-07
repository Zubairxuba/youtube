-- "Every Secret Gets Heavier By The Hour" (39 lines). Sets: RC kitchen, Room Nine, LK hall (+ coat closet), YD lunch table, MN Birch Street
-- (back gate, Sam's front steps, neighbour's porch). Plan: PLAN.md. Props: HSProps.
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
local IA = require(RS:WaitForChild("IAProps"))
local HS = require(RS:WaitForChild("HSProps"))
local T = require(RS:WaitForChild("Timeline"))
local KitM = require(RS:WaitForChild("Kit"))
-- one pose for this video: crawling on hands and knees (server and camera both load this Part, so both Kits get it)
local function A(x, y, z) return CFrame.Angles(math.rad(x), math.rad(y or 0), math.rad(z or 0)) end
KitM.POSES.crawl = {Root = CFrame.new(0, -1.5, 0), LeftHip = A(80), LeftKnee = A(-110), RightHip = A(55), RightKnee = A(-95), Waist = A(-48), Neck = A(42),
	LeftShoulder = A(96, 0, 6), RightShoulder = A(74, 0, -6), LeftElbow = A(6), RightElbow = A(10)}

local FL = 0.9
local ORG = {hall = V3(0, 0, 200), kit = V3(80, 0, 100), r9 = V3(0, 0, 100), st = V3(0, 0, -250), yd = V3(0, 0, -120)}
local function w(e, x, h, z) local o = ORG[e]; return V3(o.X + x, FL + h, o.Z + z) end   -- world point: local x, height above floor, local z
local function ease(u) return u * u * (3 - 2 * u) end

---------------------------------------------------------------------------------------------------------- basics
local conns, extras, faded, moved = {}, {}, {}, {}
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

local function glow(pos, color, bright, range)
	local p = part("Glow", V3(0.2, 0.2, 0.2), CF(pos), color); p.Transparency = 1; p.CastShadow = false
	local l = Instance.new("PointLight"); l.Color = color; l.Brightness = bright or 2; l.Range = range or 10; l.Parent = p
	return p
end
local function keep(inst)   -- remember a set piece before moving or hiding it; stage() puts it back
	if inst:IsA("Model") then moved[#moved + 1] = {inst, inst:GetPivot()} else moved[#moved + 1] = {inst, inst.CFrame, inst.Transparency} end
	return inst
end
local function slide(S, t, get, offset, dur)   -- move a model (or actor) by `offset` (a CFrame in world space: translation, or a rotation after it)
	fx(S, t, function()
		local m = get(); local c0 = m:GetPivot(); local t0 = os.clock()
		hb(function()
			local u = math.clamp((os.clock() - t0) / dur, 0, 1)
			m:PivotTo(c0 + offset * ease(u))
			return u >= 1 or not m.Parent
		end)
	end)
end
local function act(K, who) return function() return K.actor(who) end end
local function tween(S, t, obj, key, to, dur, apply)   -- one number on a prop rig
	fx(S, t, function()
		local from, t0 = obj[key], os.clock()
		hb(function()
			local u = math.clamp((os.clock() - t0) / dur, 0, 1)
			obj[key] = from + (to - from) * ease(u)
			if apply then obj.apply() end
			return u >= 1
		end)
	end)
end
local function buzz(S, t, K, who, a, b, every, n)   -- a head shake / struggle: two poses alternating
	for i = 0, n - 1 do fx(S, t + i * every, function() K.pose(who, i % 2 == 0 and a or b, 0.12) end) end
end

---------------------------------------------------------------------------------------------------------- the Weigher
-- head standing at (x, z) of set e, facing the point (fx, fz); up = face centre above the floor
local function weigher(e, x, z, fx_, fz, up, val)
	local rig = HS.weigher(CFrame.lookAt(w(e, x, 0, z), w(e, fx_, 0, fz)))
	rig.up = up or 1.9; rig.val = val or "20"; rig.talk = 0
	local t0 = os.clock()
	hb(function()   -- never a statue: it bobs, the needle mouth works, faster while it talks
		if not rig.m.Parent then return true end
		local t = os.clock() - t0
		local up0, g0, s0 = rig.up, rig.grin, rig.swing
		rig.up = up0 + math.sin(t * 2.1) * 0.07
		if os.clock() < rig.talk then rig.grin = math.sin(t * 17) * 0.9 end
		rig.swing = s0 + math.sin(t * (rig.shake or 1.3)) * (rig.shake and 0.12 or 0.04)
		rig.apply()
		rig.up, rig.grin, rig.swing = up0, g0, s0
	end)
	glow(w(e, x, up or 1.9, z) + (w(e, fx_, 0, fz) - w(e, x, 0, z)).Unit * 2.2, C3(255, 214, 190), 0.9, 7)
	mark("FM_Face", w(e, x, up or 1.9, z), V3(2, 2, 2))
	return rig
end
local function say(S, rig, t, dur) fx(S, t, function() rig.talk = os.clock() + dur end) end
local function dial(S, t, rig, from, to, dur)   -- the number on the face counts
	fx(S, t, function()
		local t0 = os.clock()
		hb(function()
			local u = math.clamp((os.clock() - t0) / dur, 0, 1)
			rig.val = tostring(math.floor(from + (to - from) * u + 0.5))
			return u >= 1
		end)
	end)
end
local function count(S, t, label, from, to, dur)   -- the bathroom scale counts
	fx(S, t, function()
		local t0 = os.clock()
		hb(function()
			local u = math.clamp((os.clock() - t0) / dur, 0, 1)
			label.Text = tostring(math.floor(from + (to - from) * u + 0.5))
			return u >= 1 or not label.Parent
		end)
	end)
end
local function spike(e, x, z, h)
	local r = HS.spike(w(e, x, 0, z)); r.h = h or 0.1; r.apply()
	local t0 = os.clock()
	hb(function()
		if not r.m.Parent then return true end
		local l0 = r.lean; r.lean = l0 + math.sin((os.clock() - t0) * 9) * 0.035; r.apply(); r.lean = l0
	end)
	glow(w(e, x, 1.2, z), C3(255, 70, 60), 1.4, 7)
	mark("FM_Needle", w(e, x, 1.4, z), V3(1, 2.4, 1))
	return r
end
local function aim(S, t, r, e, x, z, lean, dur)   -- the needle swings to point at (x, z)
	fx(S, t, function()
		local from, to = V3(r.dir.X, 0, r.dir.Z).Unit, (w(e, x, 0, z) - V3(r.pos.X, FL, r.pos.Z)).Unit
		local l0, t0 = r.lean, os.clock()
		hb(function()
			local u = math.clamp((os.clock() - t0) / dur, 0, 1)
			local d = from:Lerp(to, ease(u)); if d.Magnitude < 0.01 then d = to end
			r.dir = d; r.lean = l0 + (lean - l0) * ease(u)
			return u >= 1
		end)
	end)
end
local function grab(S, t, arm, a, b0, b1, dur, c0, c1)   -- the arm's hand travels b0 -> b1 while its fingers curl c0 -> c1
	fx(S, t, function()
		local t0 = os.clock()
		hb(function()
			local u = math.clamp((os.clock() - t0) / dur, 0, 1)
			arm.set(a, b0:Lerp(b1, ease(u)), c0 + (c1 - c0) * u)
			return u >= 1 or not arm.m.Parent
		end)
	end)
end

---------------------------------------------------------------------------------------------------------- stage
-- at = {Name = {x, z, lookX, lookZ, f = face, sit = seat height above floor, pose = pose, up = lift above floor}}
local function stage(K, e, at)
	sunOff(); hideNames()
	for _, c in ipairs(conns) do c:Disconnect() end; conns = {}
	for _, q in ipairs(faded) do q[1][q[2]] = q[3] end; faded = {}
	for i = #moved, 1, -1 do
		local q = moved[i]
		if q[1]:IsA("Model") then q[1]:PivotTo(q[2]) else q[1].CFrame = q[2]; q[1].Transparency = q[3] end
	end
	moved = {}
	for _, s in ipairs(extras) do s:Destroy() end; extras = {}
	K.clearFX()
	local iff = workspace.Set:FindFirstChild("IF")
	if iff then for _, n in ipairs({"StreetIF", "KitchenIF"}) do local f = iff:FindFirstChild(n); if f then f:Destroy() end end end
	if e == "st" then pcall(function() MN.truck(1, false); MN.truck(2, false) end) end
	if e == "hall" then LK.reset() end
	local names = {}
	for n in pairs(at) do names[#names + 1] = n end
	K.only(table.unpack(names))
	for n, p in pairs(at) do
		local pos, lk = w(e, p[1], 0, p[2]), w(e, p[3], 0, p[4])
		if p.sit then
			K.place(n, pos, lk); K.noFidget(n); K.sit(n, w(e, p[1], p.sit, p[2]), lk)
		else
			spot(K, n, pos, lk)
			if p.up then local m = K.actor(n); m:PivotTo(m:GetPivot() + V3(0, p.up, 0)) end
		end
		K.face(n, p.f or "neutral", 0)
		K.pose(n, p.pose, 0)
	end
end

---------------------------------------------------------------------------------------------------------- camera
local function clampCam(a, l, fov)
	local x0, x1, z0, z1
	if math.abs(l.X - 80) < 10 and math.abs(l.Z - 100) < 9 then x0, x1, z0, z1 = 70.6, 89.4, 91.6, 108.4
	elseif math.abs(l.X) < 30 and math.abs(l.Z - 200) < 9 then x0, x1, z0, z1 = -29, 29, 191.8, 208.2
	elseif math.abs(l.X - 22) < 6 and l.Z > -226 and l.Z < -216 then x0, x1, z0, z1 = -50, 90, -330, -216.6   -- Sam's porch: in front of the house wall
	else return a, fov end
	local d, u = a - l, 1
	if d.X > 0.01 then u = math.min(u, (x1 - l.X) / d.X) elseif d.X < -0.01 then u = math.min(u, (x0 - l.X) / d.X) end
	if d.Z > 0.01 then u = math.min(u, (z1 - l.Z) / d.Z) elseif d.Z < -0.01 then u = math.min(u, (z0 - l.Z) / d.Z) end
	if u >= 1 then return a, fov end
	u = math.max(u, 0.35)
	return l + d * u, math.min(80, math.deg(2 * math.atan(math.tan(math.rad(fov) / 2) / u)))
end
local OC = 0
local function key(subj, a, l, fov, push, orb)   -- every hand key pushes 22% and arcs 14 degrees round its look point
	OC = OC + 1
	if orb == nil then orb = (OC % 2 == 0) and 14 or -14 end
	local a0, f0 = clampCam(a, l, fov)
	local a1, f1 = clampCam((l + CFA(0, math.rad(orb), 0) * (a0 - l)):Lerp(l, push or 0.22), l, f0)
	local k = {{0, a0, l, f0}, {1, a1, l, f1}, linear = true, trust = true, tight = true}
	if type(subj) == "table" then k.actors = subj elseif subj:sub(1, 3) == "FM_" then k.focus = subj else k.actor = subj end
	return k
end
local function kk(subj, e, a, l, fov, orb) return key(subj, w(e, a[1], a[2], a[3]), w(e, l[1], l[2], l[3]), fov, 0.22, orb) end
local function ins(k) k.ins = true; return k end
-- face-on shot computed from the actor's staged position. kind: "m" medium, "c" close, "r" reaction.
-- deg = camera angle off the actor's front (keep within 25 so the face stays on the head); hh = head height above the floor
local DIST = {m = 11.5, c = 9, r = 7.2}
local function f(e, at, who, kind, deg, hh, rise, fov)
	local p = at[who]
	hh = hh or p.hh or (p.sit and p.sit + 3.5) or (p.pose == "kneel" and 3.7) or (p.pose == "crawl" and 3.0) or (p.pose == "flop" and 3.0) or 4.8
	deg = deg or 0
	local dir = V3(p[3] - p[1], 0, p[4] - p[2]).Unit
	local d = CFA(0, math.rad(deg), 0) * dir * DIST[kind]
	local orb; if deg > 4 then orb = -14 elseif deg < -4 then orb = 14 end
	local k = key(who, w(e, p[1] + d.X, hh + (rise or 0.2), p[2] + d.Z), w(e, p[1], hh - 0.1, p[2]), fov or 34, 0.22, orb)
	k.frame = (kind == "m") and "medium" or "close"
	return k
end
-- the Weigher's face from the front: (x, z) head, (fx, fz) the point it faces, up = face height
local function wf(e, x, z, fx_, fz, up, dist, rise, deg, fov)
	local d = CFA(0, math.rad(deg or 0), 0) * V3(fx_ - x, 0, fz - z).Unit * (dist or 13)
	return key("FM_Face", w(e, x + d.X, up + (rise or 1), z + d.Z), w(e, x, up, z), fov or 36, 0.2)
end

--<TIMING>
local CUE = {
}
local TALK = {
	[6] = {{"Mom", 1.33, 0.87, "hs6_1"}},
	[7] = {{"Mom", -0.00, 1.96, "hs7_1"}, {"Sam", 3.56, 0.25, "hs7_2"}},
	[16] = {{"Sam", 0.02, 1.28, "hs16_1"}, {"Sam", 1.75, 1.80, "hs16_2"}},
	[17] = {{"Leo", 0.08, 0.63, "hs17_1"}},
	[21] = {{"Leo", 2.12, 0.46, "hs21_1"}, {"Leo", 3.12, 0.87, "hs21_2"}},
	[24] = {{"Sam", 0.14, 0.25, "hs24_1"}, {"Mom", 1.81, 2.13, "hs24_2"}},
	[28] = {{"Sam", 0.15, 1.00, "hs28_1"}, {"Sam", 1.83, 2.59, "hs28_2"}},
	[32] = {{"Sam", 1.67, 1.20, "hs32_1"}},
	[33] = {{"Mom", 0.08, 0.77, "hs33_1"}, {"Mom", 1.39, 1.60, "hs33_2"}},
	[34] = {{"Sam", 0.16, 0.94, "hs34_1"}},
	[35] = {{"Mom", -0.07, 0.49, "hs35_1"}, {"Mom", 0.93, 2.95, "hs35_2"}},
}
--</TIMING>

local SPEC = {SET_KEEP = {"Hall", "KitchenRC", "RoomNine", "Street", "Yard"}}
local function line(n, setup, run, look, beats) SPEC[n] = {setup = setup, run = run, beats = beats, look = look} end

---------------------------------------------------------------------------------------------------------- kitchen
local MOMF = {3.7, 0.9, 1.4, -5, sit = 2.0}
local function mom(face, sit, pose) return {3.7, 0.9, 1.4, -5, sit = sit or 2.0, f = face, pose = pose} end
local function sam(face, pose) return {0, 3.6, 0, -8, sit = 2.0, f = face, pose = pose} end
local function KCH() return workspace.Set.KitchenRC end
local RIG = {}
-- o.momsink = studs Mom's chair has gone into the floor
local function kitchen(K, at, o)
	o = o or {}
	stage(K, "kit", at)
	pcall(RC.bowl, false)
	HS.sign(CFrame.lookAt(w("kit", 0, 7.65, 5.2), w("kit", 0, 7.65, -5)), 2.65, 0.55)
	for _, x in ipairs({-1.1, 1.1}) do part("String", V3(0.05, 26, 0.05), CF(w("kit", x, 21.5, 5.25)), C3(70, 60, 50)).CastShadow = false end
	local m = at.Mom
	if m then
		local pos = w("kit", 3.7, -(o.momsink or 0), 0.9)
		RIG.momChair = HS.chair(CFrame.lookAt(pos, pos + V3(-2.3, 0, -5.9)), C3(176, 92, 84))
		if o.momsink then HS.crack(w("kit", 3.7, 0, 0.9), 9, 2.8, 11) end
	end
	-- the window on the back wall (L35 pays off here)
	part("WinFrame", V3(3.6, 3.4, 0.2), CF(w("kit", 5.6, 6.4, 8.6)), C3(250, 246, 236))
	part("WinGlass", V3(3.1, 2.9, 0.1), CF(w("kit", 5.6, 6.4, 8.48)), C3(60, 74, 120), Enum.Material.Neon)
	part("WinBar", V3(0.15, 2.9, 0.1), CF(w("kit", 5.6, 6.4, 8.4)), C3(250, 246, 236))
end
local function chairDrop(S, t, dy, tilt, dur)   -- Sam's chair gives way, Sam drops with it
	fx(S, t, function()
		local ch = keep(KCH().KChair); local c0 = ch:GetPivot(); local t0 = os.clock()
		hb(function()
			local u = math.clamp((os.clock() - t0) / dur, 0, 1)
			ch:PivotTo((c0 - V3(0, dy * u, 0)) * CFrame.Angles(math.rad(tilt * u), 0, math.rad(tilt * 0.6 * u)))
			return u >= 1
		end)
	end)
end

local L1 = {Sam = sam("scared"), Mom = mom("neutral")}
line(1, function(K)
	kitchen(K, {Sam = sam("worried"), Mom = mom("neutral")})
	HS.crack(w("kit", -1.9, 0, 2.5), 8, 2.2, 5)
	RIG.sp = spike("kit", -1.9, 2.5, 0.1)
	RIG.scale = HS.scale(CFrame.lookAt(w("kit", 0, 0, 2.7), w("kit", -6, 0, 0.9)), "0")
	glow(w("kit", 0, 7.4, 0), C3(255, 226, 190), 1.1, 12)
end, function(K, S)
	chairDrop(S, 0.05, 0.6, 7, 0.3)
	slide(S, 0.05, act(K, "Sam"), V3(0, -0.6, 0), 0.3)
	cue(K, S, "Sam", 0.05, nil, "scared", "carry")
	tween(S, 0.4, RIG.sp, "h", 2.3, 0.5)
	count(S, ev(S, "twenty1", 2.4) - 0.5, RIG.scale, 0, 20, 0.5)
end, "if_dinner", {
	{{0, w("kit", 0.9, 5.9, -6.75), w("kit", 0, 5.7, 3.6), 34}, {1, w("kit", -0.9, 5.85, -4.5), w("kit", 0, 5.7, 3.6), 34}, linear = true, trust = true, tight = true, actor = "Sam", frame = "close"},
	kk("FM_Needle", "kit", {-7.2, 2.8, 1.2}, {-1.1, 1.3, 2.5}, 40),
	f("kit", L1, "Sam", "r", 10, 4.9),
	ins(kk("FM_Needle", "kit", {-6.6, 3.8, 1.4}, {-0.4, 0.9, 2.75}, 42, 6)),
})
local L2 = {Sam = sam("scared"), Mom = mom("neutral")}
line(2, function(K)
	kitchen(K, L2)
	HS.crack(w("kit", -4.6, 0, 3.6), 10, 3.2, 9)
	RIG.w = weigher("kit", -4.6, 3.6, -3.4, -4, -0.6, "100")
	RIG.arm = HS.arm(); RIG.arm.set(w("kit", -3.4, -3, 2.8), w("kit", -3.0, -1.5, 2.6), 0)
end, function(K, S)
	tween(S, 0.0, RIG.w, "up", 2.0, 0.55)
	grab(S, bt(S, 2, 1.6) - 0.3, RIG.arm, w("kit", -3.4, -0.8, 2.8), w("kit", -3.0, -0.5, 2.7), w("kit", -0.7, 0.8, 2.9), 1.2, 0, 0.5)
	cue(K, S, "Sam", bt(S, 3, 3.0), nil, "worried", "shakeR")
end, "if_dinner", {
	wf("kit", -4.6, 3.6, -3.4, -4, 2.0, 8.5, -0.2, 0, 40),
	kk("Sam", "kit", {-2.0, 7.2, -7.0}, {-3.1, 2.8, 3.4}, 52),
	f("kit", L2, "Sam", "c", -8),
})

---------------------------------------------------------------------------------------------------------- 3-4: the back gate at night
local GZ = 61
local function backyard(K, at, open)
	stage(K, "st", at)
	for _, d in ipairs(workspace.Set.Street.Far:GetDescendants()) do
		if d:IsA("BasePart") then local pp = d.Position; if pp.X > -8 and pp.X < 44 and pp.Z + 250 > 46 and pp.Z + 250 < 84 then keep(d); d.Transparency = 1; d.CFrame = d.CFrame - V3(0, 60, 0) end end
	end
	local WOOD = C3(166, 122, 80)
	for i = -12, 28 do
		local x = 16 + i * 0.9
		if x < 14 or x > 18 then part("Picket", V3(0.7, 2.6, 0.25), CF(w("st", x, 1.3, GZ)), WOOD, Enum.Material.WoodPlanks) end
	end
	for _, q in ipairs({{7.2, 13.7}, {18.3, 30}}) do for _, h in ipairs({0.8, 2.0}) do part("Rail", V3(q[2] - q[1], 0.25, 0.2), CF(w("st", (q[1] + q[2]) / 2, h, GZ - 0.2)), WOOD) end end
	for _, x in ipairs({13.85, 18.15}) do part("Post", V3(0.45, 3.2, 0.45), CF(w("st", x, 1.6, GZ)), C3(122, 88, 58), Enum.Material.Wood) end
	local g = Instance.new("Model"); g.Name = "Gate"; g.Parent = workspace.FX
	for i = 0, 4 do IA.P(g, "B", V3(0.65, 2.5, 0.2), CF(w("st", 14.45 + i * 0.78, 1.35, GZ)), C3(188, 142, 96), Enum.Material.WoodPlanks) end
	for _, h in ipairs({0.8, 2.0}) do IA.P(g, "R", V3(3.9, 0.25, 0.15), CF(w("st", 16, h, GZ - 0.18)), C3(122, 88, 58)) end
	g.WorldPivot = CF(w("st", 14.1, 0, GZ))
	g:PivotTo(CF(w("st", 14.1, 0, GZ)) * CFrame.Angles(0, math.rad(-(open or 0)), 0))
	RIG.gate = g
	-- the lit window with Mom watching (the twist, planted)
	part("Win", V3(4.2, 3.8, 0.15), CF(w("st", 18.5, 8.2, 48.35)), C3(255, 204, 116), Enum.Material.Neon)
	part("SilHead", V3(0.15, 1.5, 1.5), CF(w("st", 17.9, 8.6, 48.5)) * CFrame.Angles(0, math.pi / 2, 0), C3(30, 20, 22), nil, Enum.PartType.Cylinder)
	part("SilHat", V3(1.5, 0.5, 0.14), CF(w("st", 17.9, 9.35, 48.55)), C3(150, 30, 34))
	part("SilBody", V3(2.8, 1.5, 0.1), CF(w("st", 17.9, 7.0, 48.5)), C3(30, 20, 22))
	part("WinBar", V3(0.2, 3.8, 0.1), CF(w("st", 19.6, 8.2, 48.55)), C3(120, 90, 60))
	glow(w("st", 14, 7, 65), C3(150, 175, 255), 1.3, 18)
	glow(w("st", 20, 6, 57), C3(255, 200, 130), 1.2, 14)
	mark("FM_Gate", w("st", 16, 2.5, GZ), V3(4, 4, 1))
end
local function gateSwing(S, t, deg0, deg1, dur)
	fx(S, t, function()
		local g = RIG.gate; local t0 = os.clock()
		hb(function()
			local u = math.clamp((os.clock() - t0) / dur, 0, 1)
			g:PivotTo(CF(w("st", 14.1, 0, GZ)) * CFrame.Angles(0, math.rad(-(deg0 + (deg1 - deg0) * ease(u))), 0))
			return u >= 1 or not g.Parent
		end)
	end)
end
local function pepper(e, x, z, lx, lz)
	local d = HS.dog(CFrame.lookAt(w(e, x, 0, z), w(e, lx, 0, lz)))
	local t0 = os.clock()
	hb(function() if not d.m.Parent then return true end d.t = os.clock() - t0; d.apply() end)
	mark("FM_Dog", w(e, x, 1.1, z), V3(1.4, 1.6, 2))
	return d
end
local L3 = {Sam = {13.2, 59.4, 15, 70, f = "neutral"}}
line(3, function(K)
	backyard(K, L3, 0)
	RIG.dog = pepper("st", 16, 58.6, 16, 70)
end, function(K, S)
	cue(K, S, "Sam", 0.1, nil, "neutral", "reach")
	local t = ev(S, "gate3", 0.9)
	gateSwing(S, t, 0, 100, 0.8)
	cue(K, S, "Sam", t + 0.4, nil, "worried", "none")
	local r = ev(S, "run3", 2.4)
	fx(S, r - 0.3, function()
		local d = RIG.dog; local t0 = os.clock(); local a, b = w("st", 16, 0, 58.6), w("st", 23, 0, 78)
		hb(function()
			local u = math.clamp((os.clock() - t0) / math.max(1.4, S.dur - r + 0.3), 0, 1)
			local p = a:Lerp(b, u) + V3(0, math.abs(math.sin(u * 24)) * 0.35, 0)
			d.cf = CFrame.lookAt(p, p + (b - a)); return u >= 1
		end)
	end)
	cue(K, S, "Sam", r + 0.4, nil, "scared", "shove")
end, "od_night", {
	kk({"Sam"}, "st", {11.0, 5.4, 70.5}, {15.2, 3.8, 60}, 44),
	kk("FM_Dog", "st", {19.5, 6.4, 72.0}, {16.8, 1.4, 62}, 46),
	f("st", L3, "Sam", "c", 18),
})
local L4 = {Sam = {13.4, 59.2, 14.4, 70, f = "worried"}, Mom = {18.6, 59.4, 17.2, 70, f = "neutral"}}
local function torch(K, who) local p = weld(K, who, "RightHand", V3(0.35, 0.35, 1.1), CF(0, -0.3, -0.4), C3(60, 62, 70)); local l = Instance.new("SpotLight"); l.Face = Enum.NormalId.Front; l.Brightness = 6; l.Range = 24; l.Angle = 55; l.Color = C3(255, 240, 205); l.Parent = p; return p end
line(4, function(K)
	backyard(K, L4, 100)
	torch(K, "Mom")
end, function(K, S)
	cue(K, S, "Mom", 0.1, nil, "neutral", "holdup")
	gateSwing(S, 0.4, 100, 62, 1.2)
	cue(K, S, "Mom", bt(S, 2, 1.4), nil, "neutral", "handup")
	cue(K, S, "Sam", bt(S, 2, 1.4), nil, "worried", "headdown")
	gateSwing(S, bt(S, 2, 1.4) + 0.3, 62, 95, 1.4)
end, "od_night", {
	f("st", L4, "Mom", "c", -10),
	kk({"Sam", "Mom"}, "st", {16, 5.4, 72}, {16, 3.9, 59.3}, 54),
	f("st", L4, "Sam", "c", 12, 4.6, 0.5),
})

---------------------------------------------------------------------------------------------------------- 5-8: breakfast
local L5 = {Sam = sam("neutral"), Mom = mom("neutral")}
line(5, function(K)
	kitchen(K, L5)
	part("Plate", V3(1.5, 0.12, 1.5), CF(w("kit", 0, 3.28, 0.6)), C3(240, 240, 245)); part("Toast", V3(0.8, 0.14, 0.8), CF(w("kit", 0, 3.4, 0.6)), C3(204, 140, 62))
end, function(K, S)
	local t = ev(S, "crack5", 1.1)
	chairDrop(S, t, 1.5, 16, 0.22)
	slide(S, t, act(K, "Sam"), V3(0, -1.2, 0), 0.22)
	cue(K, S, "Sam", t, nil, "shocked", "carry")
	fx(S, t, function() HS.crack(w("kit", 0, 0, 3.6), 9, 2.6, 21) end)
	cue(K, S, "Sam", t + 1.0, nil, "scared")
	slide(S, t + 1.2, act(K, "Sam"), V3(0, 0.5, 0), 0.7)
end, "if_dinner", {
	kk("Sam", "kit", {-6.4, 5.0, -4.8}, {0, 3.7, 3.2}, 44),
	f("kit", L5, "Sam", "m", 6, 4.9, 1.0),
	f("kit", L5, "Sam", "r", -12, 4.4, 0.7),
})
local L6 = {Sam = {-3.4, 0.6, -1, -6, f = "worried"}, Mom = mom("worried")}
line(6, function(K)
	kitchen(K, L6)
	HS.crack(w("kit", 3.7, 0, 0.9), 7, 2.0, 11)
	mark("FM_Legs", w("kit", 3.7, 0.8, 0.9), V3(2.4, 1.6, 2.4))
end, function(K, S)
	cue(K, S, "Mom", 0.2, nil, "worried", "armrub")
	slide(S, bt(S, 2, 1.4), function() return keep(RIG.momChair) end, V3(0, -0.18, 0), 0.4)
	slide(S, bt(S, 2, 1.4), act(K, "Mom"), V3(0, -0.18, 0), 0.4)
end, "if_dinner", {
	f("kit", L6, "Mom", "c", 6),
	ins(kk("FM_Legs", "kit", {7.4, 2.2, -3.4}, {3.7, 0.9, 0.9}, 42)),
	f("kit", L6, "Sam", "c", -12),
})
local L7 = {Sam = {-3.4, 0.6, -1.6, -6, f = "sad", up = 0.3}, Mom = mom("worried")}
local function onScale(str)
	RIG.scale = HS.scale(CFrame.lookAt(w("kit", -3.4, 0, 0.6), w("kit", -2.4, 0, -6)), str)
	mark("FM_Scale", w("kit", -3.4, 0.7, -0.4), V3(2, 1.4, 1))
end
line(7, function(K)
	kitchen(K, L7)
	onScale("20")
end, function(K, S)
	cue(K, S, "Mom", 0.05, nil, "sad", "reachL")
	cue(K, S, "Sam", bt(S, 3, 2.6), nil, "worried", "shakeL")
	cue(K, S, "Sam", bt(S, 3, 2.6) + 0.25, nil, "worried", "shakeR")
	cue(K, S, "Sam", bt(S, 3, 2.6) + 0.5, nil, "sad", "none")
	local t = ev(S, "thirty7", S.dur - 1.0)
	count(S, t, RIG.scale, 20, 30, 0.35)
	slide(S, t, act(K, "Sam"), V3(0, -0.2, 0), 0.15)
end, "if_dinner", {
	f("kit", L7, "Mom", "c", -8),
	f("kit", L7, "Mom", "r", 12),
	f("kit", L7, "Sam", "r", 8, 5.1),
	f("kit", L7, "Mom", "m", 24, nil, 1.6),
	ins(kk("FM_Scale", "kit", {-2.4, 2.9, -4.6}, {-3.4, 0.8, -0.3}, 34)),
})
local L8 = {Sam = {-3.4, 0.6, -1.6, -6, f = "worried"}, Mom = mom("neutral")}
local function planks()
	local t = {}
	for i = -2, 2 do t[#t + 1] = part("Plank", V3(0.8, 0.14, 4), CF(w("kit", -3.4 + i * 0.86, 0.05, 0.4)), C3(150, 112, 76), Enum.Material.WoodPlanks) end
	return t
end
line(8, function(K)
	kitchen(K, L8)
	RIG.planks = planks()
	mark("FM_Feet", w("kit", -3.4, 0.5, 0.6), V3(3, 1, 2))
end, function(K, S)
	local t = ev(S, "knock8", 0.9)
	for n = 0, 2 do
		fx(S, t + n * 0.45, function()
			for i, p in ipairs(RIG.planks) do
				local c = p.CFrame
				TS:Create(p, TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, true), {CFrame = c + V3(0, i % 2 == 0 and 0.55 or 0.28, 0)}):Play()
			end
		end)
		slide(S, t + n * 0.45, act(K, "Sam"), V3(0, 0.22, 0), 0.09); slide(S, t + n * 0.45 + 0.1, act(K, "Sam"), V3(0, -0.22, 0), 0.09)
	end
	cue(K, S, "Sam", t, nil, "shocked", "flinch")
	cue(K, S, "Sam", t + 0.9, nil, "scared", "headdown")
end, "if_dinner", {
	kk("FM_Feet", "kit", {-6.8, 1.9, -4.4}, {-3.2, 1.0, 0.6}, 44),
	f("kit", L8, "Sam", "r", -10),
	kk("FM_Feet", "kit", {-4.6, 7.4, -6.2}, {-3.4, 2.4, 0.6}, 44),
})

---------------------------------------------------------------------------------------------------------- 9-11: cracked tiles at school
local L9 = {Sam = {-13, 0, 20, 0, f = "worried"}, OK1 = {6, -5, -14, -5}, OK2 = {-2, 5, 20, 5}}
line(9, function(K)
	stage(K, "hall", L9)
end, function(K, S)
	go(K, S, 0.0, "Sam", w("hall", 3, 0, 0), 5.2)
	go(K, S, 0.1, "OK1", w("hall", -15, 0, -5), 4.5); go(K, S, 0.2, "OK2", w("hall", 14, 0, 5), 4.5)
	for i = 0, 6 do fx(S, 0.25 + i * 0.5, function() local p = K.actor("Sam").HumanoidRootPart.Position; HS.crack(V3(p.X - 0.4, FL, p.Z + (i % 2 - 0.5) * 1.1), 7, 1.5, 30 + i) end) end
	cue(K, S, "Sam", 1.4, nil, "scared")
end, "ss_day", {
	{{0, w("hall", -4, 5.2, -2.4), w("hall", -12, 3.2, 0), 40}, {1, w("hall", 8, 5.0, -2.6), w("hall", -1, 3.2, 0), 40}, linear = true, trust = true, tight = true, actor = "Sam"},
	{{0, w("hall", -3, 2.8, 2.6), w("hall", -10, 0.8, 0), 42}, {1, w("hall", 5, 2.6, 2.4), w("hall", -3, 0.8, 0), 42}, linear = true, trust = true, tight = true, actor = "Sam"},
	{{0, w("hall", 0, 5.2, 1.2), w("hall", -10, 4.4, 0), 30}, {1, w("hall", 9, 5.0, 1.0), w("hall", 0, 4.4, 0), 30}, linear = true, trust = true, tight = true, actor = "Sam"},
})
-- Sam kneels over a crack; the face is in it
local L10 = {Sam = {2.0, 0.4, 7.0, 5.5, f = "worried", pose = "kneel"}}
local function crackHall(K, val)
	stage(K, "hall", L10)
	HS.crack(w("hall", 5.4, 0, -0.8), 11, 3.4, 44)
	RIG.w = weigher("hall", 5.4, -0.8, 1.0, 6.0, 1.2, val)
	RIG.w.tilt = 0.5
end
line(10, function(K)
	crackHall(K, "40")
	RIG.w.up = -2.3
end, function(K, S)
	cue(K, S, "Sam", 0.1, nil, "worried", "kneel")
	tween(S, math.max(0, ev(S, "face10", 1.0) - 0.8), RIG.w, "up", 1.2, 0.4)
	cue(K, S, "Sam", ev(S, "face10", 1.0) + 0.3, nil, "scared")
end, "ss_day", {
	f("hall", L10, "Sam", "m", -14, 3.7, 1.8),
	wf("hall", 5.4, -0.8, 1.0, 6.0, 1.2, 10, 4.0, 0, 38),
	wf("hall", 5.4, -0.8, 1.0, 6.0, 1.2, 8, 2.6, 12, 36),
	wf("hall", 5.4, -0.8, 1.0, 6.0, 1.2, 7.4, 1.6, -10, 36),
})
line(11, function(K)
	crackHall(K, "40")
end, function(K, S)
	local t = ev(S, "fifty11", 0.7)
	dial(S, t - 0.3, RIG.w, 40, 50, 0.4)
	tween(S, t - 0.3, RIG.w, "swing", 0.45, 0.25); tween(S, t + 0.1, RIG.w, "swing", -0.2, 0.3)
	say(S, RIG.w, bt(S, 2, 1.4), math.max(1, S.dur - 1.6))
	cue(K, S, "Sam", 0.1, nil, "scared", "kneel")
end, "ss_day", {
	wf("hall", 5.4, -0.8, 1.0, 6.0, 1.2, 8.5, 2.4, -6, 36),
	wf("hall", 5.4, -0.8, 1.0, 6.0, 1.2, 9, 3.4, 14, 36),
	f("hall", L10, "Sam", "r", 10, 3.7, 0.8),
})

---------------------------------------------------------------------------------------------------------- 12: Room Nine, the desk sinks
local L12 = {Sam = {6, 3.8, 6, -8, sit = 2.0, f = "worried"}, Leo = {0, 3.8, 0, -8, sit = 2.0}, OK2 = {-6, 3.8, -6, -8, sit = 2.0}}
line(12, function(K)
	stage(K, "r9", L12)
	local R9 = workspace.Set.RoomNine
	if R9:FindFirstChild("Clipboard") then keep(R9.Clipboard); R9.Clipboard:PivotTo(R9.Clipboard:GetPivot() - V3(0, 30, 0)) end
end, function(K, S)
	local R9 = workspace.Set.RoomNine
	local t = ev(S, "sink12", 0.8)
	for _, n in ipairs({"Desk_Sam", "Chair_Sam", "NP_Sam"}) do slide(S, t, function() return keep(R9[n]) end, V3(0, -1.7, 0), 0.9) end
	slide(S, t, act(K, "Sam"), V3(0, -1.7, 0), 0.9)
	fx(S, t, function() HS.crack(w("r9", 6, 0, 2.4), 12, 3.4, 61) end)
	cue(K, S, "Sam", t, nil, "shocked", "carry")
	cue(K, S, "Leo", t + 0.7, nil, "shocked", "shakeR"); cue(K, S, "OK2", t + 1.0, nil, "shocked", "shakeR")
	cue(K, S, "Sam", t + 1.6, nil, "sad", "headdown")
end, "ss_day", {
	kk("Sam", "r9", {12.6, 5.8, -6.4}, {6, 3.0, 2.6}, 40),
	kk({"Leo", "OK2"}, "r9", {3.4, 5.8, -8.6}, {-2.6, 4.9, 3.8}, 40),
	f("r9", L12, "Sam", "r", -10, 4.0, 0.9),
	kk("Sam", "r9", {1.2, 8.4, -5.2}, {6, 2.6, 3.4}, 40),
})

---------------------------------------------------------------------------------------------------------- 13: Pepper's bowl
local L13 = {Sam = {-3.4, 0.2, -1.2, -6, f = "sad"}, Mom = mom("sad")}
line(13, function(K)
	kitchen(K, L13)
	part("Bowl", V3(0.55, 1.6, 1.6), CF(w("kit", 2.7, 0.3, -1.0)) * CFrame.Angles(0, 0, math.rad(90)), C3(196, 40, 44), nil, Enum.PartType.Cylinder)
	local tag = part("BowlTag", V3(1.3, 0.42, 0.06), CF(w("kit", 2.7, 0.32, -1.86)), C3(250, 246, 232))
	IA.text(tag, Enum.NormalId.Front, "PEPPER", C3(120, 22, 20), 90)
	mark("FM_Bowl", w("kit", 2.7, 0.6, -1.2), V3(1.8, 1, 1.6))
end, function(K, S)
	cue(K, S, "Mom", 1.0, nil, "sad", "headdown")
	cue(K, S, "Sam", bt(S, 3, 3.2), nil, "sad", "headdown")
end, "if_dinner", {
	ins(kk("FM_Bowl", "kit", {0.8, 2.6, -5.8}, {3.0, 0.9, -0.6}, 36)),
	f("kit", L13, "Mom", "c", 8),
	f("kit", L13, "Sam", "c", -10),
	kk("Mom", "kit", {-1.4, 6.8, -7.6}, {3.2, 4.0, -0.2}, 40),
})

---------------------------------------------------------------------------------------------------------- 14: the plan
local L14 = {Sam = {0, -2, -2.5, 8, f = "determined"}, Leo = {4.6, -3.6, 2.4, 7, f = "neutral"}}
line(14, function(K)
	stage(K, "hall", L14)
end, function(K, S)
	cue(K, S, "Sam", 0.2, nil, "determined", "clutch")
	cue(K, S, "Sam", bt(S, 2, 1.4), nil, "determined", "reachL")
	cue(K, S, "Leo", bt(S, 3, 2.6), nil, "worried", "handup")
end, "ss_day", {
	f("hall", L14, "Sam", "c", -10),
	f("hall", L14, "Leo", "c", 12),
	kk({"Sam", "Leo"}, "hall", {-0.4, 5.6, 7.4}, {2.3, 3.9, -2.8}, 48),
})

---------------------------------------------------------------------------------------------------------- 15-20: the coat closet
local function closet()
	local WD = C3(112, 78, 54)
	for _, x in ipairs({3.2, 8.9}) do part("Side", V3(0.3, 8.4, 3.6), CF(w("hall", x, 4.2, 6.8)), WD, Enum.Material.Wood) end
	part("Top", V3(6.0, 0.4, 3.6), CF(w("hall", 6.05, 8.6, 6.8)), WD, Enum.Material.Wood)
	part("Back", V3(5.4, 8.2, 0.15), CF(w("hall", 6.05, 4.1, 8.4)), C3(74, 52, 40), Enum.Material.WoodPlanks)
	part("Rod", V3(5.4, 0.18, 0.18), CF(w("hall", 6.05, 6.9, 8.1)), C3(180, 184, 192), Enum.Material.Metal)
	for i, c in ipairs({C3(170, 48, 52), C3(52, 92, 156), C3(214, 160, 44), C3(70, 128, 84), C3(130, 76, 142)}) do
		local x = 3.9 + (i - 1) * 1.07
		part("Coat", V3(0.9, 3.0 + (i % 2) * 0.4, 0.5), CF(w("hall", x, 5.2, 8.0)), c, Enum.Material.Fabric)
		part("Shoulder", V3(1.0, 0.35, 0.55), CF(w("hall", x, 6.75, 8.0)), c, Enum.Material.Fabric)
	end
	local sg = part("ClosetSign", V3(2.6, 0.7, 0.1), CF(w("hall", 6.05, 8.6, 4.95)), C3(250, 240, 214))
	IA.text(sg, Enum.NormalId.Front, "COATS", C3(70, 40, 30), 90)
	glow(w("hall", 6.05, 7.6, 5.4), C3(255, 210, 160), 1.3, 9)
end
local function boys(face, face2, pose, pose2)
	return {Sam = {4.9, 6.4, 6.0, 0, f = face, pose = pose}, Leo = {7.2, 6.4, 6.1, 0, f = face2, pose = pose2}}
end
local L15 = boys("determined", "worried")
line(15, function(K)
	stage(K, "hall", {Sam = {1.4, 2.4, 5, 6.4, f = "determined"}, Leo = {0, 0.6, 5, 6.4, f = "shocked"}})
	closet()
end, function(K, S)
	go(K, S, 0.0, "Sam", w("hall", 4.9, 0, 6.4), 6.5); go(K, S, 0.15, "Leo", w("hall", 7.2, 0, 6.4), 7)
	cue(K, S, "Sam", 0.0, nil, "determined", "pull")
	local t = bt(S, 3, 2.6)
	fx(S, t - 0.55, function() spot(K, "Sam", w("hall", 4.9, 0, 6.4), w("hall", 6.0, 0, 0)); spot(K, "Leo", w("hall", 7.2, 0, 6.4), w("hall", 6.1, 0, 0)) end)
	cue(K, S, "Sam", t - 0.6, "idle", "determined", "none")
	cue(K, S, "Leo", t, "idle", "worried", "armrub")
end, "if_dinner", {
	kk("Sam", "hall", {6.4, 7.8, 7.9}, {3.0, 3.4, 2.6}, 52),
	kk({"Sam", "Leo"}, "hall", {2.0, 5.4, -4.2}, {5.8, 3.8, 5.6}, 44),
	f("hall", L15, "Leo", "c", 6),
	f("hall", L15, "Sam", "c", -6),
})
local L16 = {Sam = {4.9, 6.4, 7.0, 1.6, f = "worried"}, Leo = {7.2, 6.4, 6.1, 0, f = "worried"}}
line(16, function(K)
	stage(K, "hall", L16); closet()
end, function(K, S)
	cue(K, S, "Sam", 0.1, nil, "worried", "reach")
	cue(K, S, "Leo", bt(S, 2, 1.8), nil, "shocked")
end, "if_dinner", {
	kk({"Sam", "Leo"}, "hall", {6.0, 5.4, -5.6}, {6.05, 4.3, 6.4}, 32),
	f("hall", L16, "Sam", "c", -6),
	f("hall", L16, "Leo", "c", -8),
})
local L17 = boys("neutral", "neutral")
line(17, function(K)
	stage(K, "hall", L17); closet()
end, function(K, S)
	cue(K, S, "Leo", 0.1, nil, "neutral", "armrub")
	local t = bt(S, 2, 1.6)
	cue(K, S, "Sam", t, nil, "grin", "handup")
	slide(S, t + 0.1, act(K, "Sam"), V3(0, 0.55, 0), 0.5); slide(S, t + 0.7, act(K, "Sam"), V3(0, -0.2, 0), 0.5); slide(S, t + 1.25, act(K, "Sam"), V3(0, 0.2, 0), 0.5)
end, "if_dinner", {
	f("hall", L17, "Leo", "c", -6),
	f("hall", L17, "Sam", "c", 8, 5.0),
	kk("Sam", "hall", {1.8, 2.6, -3.0}, {5.4, 4.4, 6.4}, 38),
})
local L18 = boys("shocked", "shocked", "kneel", "kneel")
line(18, function(K)
	stage(K, "hall", boys("grin", "neutral")); closet()
end, function(K, S)
	local t = ev(S, "buckle18", 0.7)
	cue(K, S, "Leo", t, nil, "shocked", "kneel")
	cue(K, S, "Sam", t, nil, "worried")
	cue(K, S, "Sam", t + 0.8, nil, "shocked", "kneel")
	fx(S, t, function() HS.crack(w("hall", 7.2, 0, 6.2), 8, 1.8, 71) end)
	fx(S, t + 0.8, function() HS.crack(w("hall", 4.9, 0, 6.2), 8, 1.8, 72) end)
end, "if_dinner", {
	kk({"Sam", "Leo"}, "hall", {6.0, 4.2, -6.6}, {6.05, 3.2, 6.4}, 38),
	f("hall", L18, "Leo", "c", -8, 3.7),
	f("hall", L18, "Sam", "c", 8, 3.7),
})
local L19 = boys("scared", "scared", "kneel", "kneel")
line(19, function(K)
	stage(K, "hall", L19); closet()
	RIG.sp = spike("hall", 6.05, 4.6, 0.1)
	HS.crack(w("hall", 6.05, 0, 4.6), 9, 2.2, 80)
end, function(K, S)
	tween(S, 0.1, RIG.sp, "h", 3.4, 0.7)
	aim(S, ev(S, "pointa19", 1.8) - 0.2, RIG.sp, "hall", 4.9, 6.4, 0.65, 0.35)
	aim(S, ev(S, "pointb19", 3.0) - 0.2, RIG.sp, "hall", 7.2, 6.4, 0.65, 0.35)
end, "if_dinner", {
	kk("FM_Needle", "hall", {6.0, 2.0, -3.4}, {6.05, 2.2, 5.0}, 40),
	kk({"Sam", "Leo"}, "hall", {5.4, 5.8, -4.6}, {6.05, 2.8, 5.8}, 38),
	f("hall", L19, "Sam", "c", 10, 3.7, 0.9),
	f("hall", L19, "Leo", "c", -10, 3.7, 0.9),
})
line(20, function(K)
	stage(K, "hall", L19); closet()
	HS.crack(w("hall", 6.05, 0, 3.0), 12, 3.2, 83)
	RIG.w = weigher("hall", 6.05, 3.0, 6.05, -6, 0.9, "55")
	RIG.w.tilt = 0.25
end, function(K, S)
	say(S, RIG.w, 0.1, S.dur - 0.3)
	dial(S, bt(S, 3, 3.2), RIG.w, 55, 60, 0.4)
	tween(S, 0.2, RIG.w, "up", 1.4, 1.2)
	buzz(S, 1.6, K, "Leo", "flinch", "kneel", 0.9, 1)
end, "if_dinner", {
	wf("hall", 6.05, 3.0, 6.05, -6, 1.2, 10.5, 1.4, 0, 36),
	kk({"Sam", "Leo"}, "hall", {6.0, 8.4, -3.4}, {6.05, 2.6, 6.2}, 38),
	wf("hall", 6.05, 3.0, 6.05, -6, 1.3, 9.5, 0.6, 14, 36),
	f("hall", L19, "Leo", "c", -10, 3.7, 1.4),
})

---------------------------------------------------------------------------------------------------------- 21: lunch
local L21 = {Leo = {1.4, 13.9, 1.4, 30, sit = 1.85, f = "worried"}, Sam = {-1.2, 13.9, -0.4, 30, sit = 1.85, f = "worried"}, OK1 = {-9.5, 11.9, -9.5, 30, sit = 1.85}, OK5 = {8.4, 13.9, 8.4, 30, sit = 1.85}}
line(21, function(K)
	stage(K, "yd", L21)
	for _, x in ipairs({1.4, -1.2}) do part("Tray", V3(1.4, 0.12, 1.0), CF(w("yd", x, 3.12, 15.3)), C3(200, 90, 60)); part("Food", V3(0.45, 0.3, 0.45), CF(w("yd", x - 0.4, 3.3, 15.3)), C3(230, 190, 90)) end
	RIG.spoon = part("Spoon", V3(0.18, 0.1, 1.1), CF(w("yd", 2.2, 3.24, 15.2)), C3(205, 208, 218), Enum.Material.Metal)
	part("SpoonBowl", V3(0.42, 0.12, 0.42), CF(w("yd", 2.2, 3.25, 15.85)), C3(205, 208, 218), Enum.Material.Metal)
	mark("FM_Spoon", w("yd", 2.2, 3.4, 15.5), V3(1.4, 0.6, 1.6))
end, function(K, S)
	cue(K, S, "Leo", 0.1, nil, "worried", "reach")
	buzz(S, 0.6, K, "Leo", "carry", "reach", 0.35, 4)
	cue(K, S, "Leo", bt(S, 3, 2.8), nil, "cry", "headdown")
	cue(K, S, "Sam", bt(S, 4, 3.8), nil, "scared")
end, "nc_grey", {
	f("yd", L21, "Leo", "m", 8, 5.2, 0.5),
	ins(kk("FM_Spoon", "yd", {3.8, 5.6, 19.6}, {2.0, 3.2, 15.4}, 34)),
	f("yd", L21, "Leo", "c", -10, 5.2),
	f("yd", L21, "Sam", "c", 12, 5.3),
})

---------------------------------------------------------------------------------------------------------- 22: crawling up the front steps
local L22 = {Sam = {20.7, 24.6, 20.7, 40, f = "scared", pose = "crawl"}, Leo = {23.3, 23.8, 23.3, 40, f = "cry", pose = "crawl"}}
local function haul(S, K, who, dz, dy, dur)   -- crawl: jerky pulls forward
	for i = 0, 3 do slide(S, 0.1 + i * dur / 4, act(K, who), V3(0, dy / 4, dz / 4), dur / 4 * 0.7) end
end
line(22, function(K)
	stage(K, "st", L22)
	glow(w("st", 22, 6, 28), C3(255, 190, 140), 1.2, 14)
end, function(K, S)
	haul(S, K, "Sam", 2.6, 0.45, S.dur - 0.2); haul(S, K, "Leo", 2.4, 0.3, S.dur - 0.2)
	buzz(S, 1.8, K, "Leo", "headdown", "crawl", 0.5, 2)
end, "tf_sunset", {
	kk({"Sam", "Leo"}, "st", {23.6, 4.8, 33.6}, {22, 2.4, 24.8}, 56),
	f("st", L22, "Sam", "c", 14, 3.2, 1.0),
	f("st", L22, "Leo", "c", -14, 3.2, 1.0),
	kk({"Sam", "Leo"}, "st", {23.6, 4.8, 33.6}, {22, 2.4, 25.8}, 54),
})

---------------------------------------------------------------------------------------------------------- 23-36: the kitchen floor gives way
local function kneelers(face, face2)
	return {Sam = {-3.4, -2.6, -2.0, -8, f = face, pose = "kneel"}, Leo = {-6.2, -1.2, -4.4, -7, f = face2, pose = "kneel"}}
end
local function both(a, b) local t = {} for k, v in pairs(a) do t[k] = v end for k, v in pairs(b) do t[k] = v end return t end
local function momAt(face, sink, pose) return {Mom = mom(face, 2.0 - sink, pose)} end
local function sunk(K, at, s)
	kitchen(K, at, {momsink = s})
	glow(w("kit", 3, 7, -3), C3(255, 180, 130), 0.8, 12)
	HS.crack(w("kit", 0, 0, -0.5), 14, 6, 91)
end
local L23 = both(momAt("worried", 1.0, "carry"), kneelers("worried", "scared"))
line(23, function(K)
	sunk(K, L23, 1.0)
	mark("FM_Legs", w("kit", 3.7, 0.4, 0.9), V3(2.4, 1.2, 2.4))
end, function(K, S)
	slide(S, 0.8, function() return keep(RIG.momChair) end, V3(0, -0.12, 0), 0.2)
	slide(S, 0.8, act(K, "Mom"), V3(0, -0.12, 0), 0.2)
	go(K, S, 0.2, "Sam", w("kit", -2.6, 0, -2.6), 2.2)
end, "tf_sunset", {
	kk("FM_Legs", "kit", {7.4, 2.0, -3.4}, {3.7, 0.8, 0.9}, 44),
	f("kit", L23, "Mom", "c", 8),
	kk({"Sam", "Leo"}, "kit", {-1.0, 5.4, -8.4}, {-4.6, 2.8, -1.8}, 48),
})
local L24 = both(momAt("worried", 1.0, "carry"), kneelers("worried", "scared"))
line(24, function(K)
	sunk(K, L24, 1.0)
end, function(K, S)
	cue(K, S, "Mom", bt(S, 2, 1.2), nil, "worried", "carry")
	cue(K, S, "Mom", bt(S, 3, 2.8), nil, "angry", "reachL")
	cue(K, S, "Sam", bt(S, 3, 2.8) + 0.3, nil, "shocked")
end, "tf_sunset", {
	f("kit", L24, "Sam", "c", -8),
	f("kit", L24, "Mom", "c", -6),
	f("kit", L24, "Mom", "r", 14),
	f("kit", L24, "Sam", "r", 12),
})
-- the arm takes Leo's leg
local L25 = both(momAt("scared", 1.0), {Sam = {-2.4, -3.4, -2.0, -9, f = "scared", pose = "kneel"}, Leo = {-5.6, -1.6, -4.0, -7, f = "scared", pose = "flop"}})
local ARMA = V3(-8.3, -1.0, -3.4)
local function armAt() return w("kit", ARMA.X, ARMA.Y, ARMA.Z) end
local ANKLE = V3(-5.1, 0.8, -2.6)
local function ankle() return w("kit", ANKLE.X, ANKLE.Y, ANKLE.Z) end
line(25, function(K)
	sunk(K, L25, 1.0)
	HS.crack(w("kit", ARMA.X, 0, ARMA.Z), 9, 2.6, 95)
	RIG.arm = HS.arm(); RIG.arm.set(armAt(), w("kit", -8.3, -1.6, -3.4), 0)
	mark("FM_Arm", w("kit", -6.3, 1.0, -3.0), V3(2.4, 1.4, 2.4))
end, function(K, S)
	local t = ev(S, "burst25", 0.5)
	grab(S, t - 0.2, RIG.arm, armAt(), w("kit", -8.3, -0.6, -3.4), w("kit", -7.4, 3.0, -3.2), 0.25, 0, 0)
	grab(S, t + 0.2, RIG.arm, armAt(), w("kit", -7.4, 3.0, -3.2), ankle(), 0.4, 0, 1)
	cue(K, S, "Leo", t + 0.5, nil, "cry", "flop")
	grab(S, t + 1.2, RIG.arm, armAt(), ankle(), ankle() + V3(-1.0, -0.2, 0), 1.2, 1, 1)
	slide(S, t + 1.2, act(K, "Leo"), V3(-1.0, 0, 0), 1.2)
	cue(K, S, "Sam", t + 0.4, nil, "shocked", "reachL")
end, "tf_sunset", {
	kk("FM_Arm", "kit", {-6.0, 4.6, -8.4}, {-6.4, 1.2, -3.0}, 52),
	kk("FM_Arm", "kit", {-7.4, 5.4, -7.8}, {-5.8, 0.9, -2.8}, 46),
	f("kit", L25, "Leo", "r", 22, 3.0, 1.2),
	f("kit", L25, "Sam", "c", -12, 3.7, 0.8),
})
local function arm25(K, a)   -- the arm already holding Leo
	RIG.arm = HS.arm(); RIG.arm.set(armAt(), a or ankle(), 1)
	HS.crack(w("kit", ARMA.X, 0, ARMA.Z), 9, 2.6, 95)
	mark("FM_Arm", w("kit", -6.3, 1.0, -3.0), V3(2.4, 1.4, 2.4))
end
local WX, WZ = -6.2, 3.4   -- where the Weigher's head comes up in the kitchen
local function wk(val, up)
	HS.crack(w("kit", WX, 0, WZ), 10, 3.0, 99)
	RIG.w = weigher("kit", WX, WZ, -8.0, -6, up or 1.9, val)
end
local L26 = both(momAt("scared", 1.0), {Sam = {-2.4, -3.4, -2.0, -9, f = "scared", pose = "kneel"}, Leo = {-4.9, -0.2, -3.6, -6, f = "cry", pose = "flop"}})
line(26, function(K)
	sunk(K, L26, 1.0); arm25(K, ankle() + V3(-1.0, -0.2, 0)); wk("80")
end, function(K, S)
	dial(S, ev(S, "ninety26", 0.4) - 0.4, RIG.w, 80, 95, 0.6)
	RIG.w.shake = 8
	buzz(S, 0.8, K, "Sam", "shakeL", "kneel", 0.5, 2)
end, "tf_sunset", {
	wf("kit", WX, WZ, -8.0, -6, 1.9, 9.5, 0.6, 0, 38),
	f("kit", L26, "Sam", "r", -10, 3.7, 0.8),
	f("kit", L26, "Leo", "c", 22, 3.0, 1.6),
})
local L27 = both(momAt("worried", 1.0, "carry"), {Sam = {-3.0, -2.6, 0.2, -7.6, f = "worried"}})
line(27, function(K)
	sunk(K, both(L27, {Leo = {-6.4, 0.4, -5, -6, f = "cry", pose = "flop"}}), 1.0)
end, function(K, S)
	local t = bt(S, 2, 1.8)
	turn(S, 0.05, K, "Sam", w("kit", -4.6, 0, -7.4), 0.01)
	turn(S, t - 0.4, K, "Sam", w("kit", 0.2, 0, -7.6), 0.7)
	cue(K, S, "Mom", t + 0.4, nil, "sad", "carry")
end, "tf_sunset", {
	kk("Sam", "kit", {-4.6, 5.6, -9.0}, {-3.0, 4.2, -2.6}, 38),
	f("kit", L27, "Sam", "r", 6),
	f("kit", L27, "Mom", "c", 6),
})
local L28 = both(momAt("sad", 1.0, "carry"), {Sam = {-3.0, -2.4, 0.4, -7.2, f = "determined"}})
line(28, function(K)
	sunk(K, L28, 1.0)
end, function(K, S)
	cue(K, S, "Sam", 0.05, nil, "angry", "clutch")
	cue(K, S, "Sam", bt(S, 2, 1.5), nil, "cry", "handup")
	cue(K, S, "Mom", bt(S, 3, 2.8), nil, "sad")
	cue(K, S, "Sam", bt(S, 4, 4.0), nil, "cry", "clutch")
end, "tf_sunset", {
	f("kit", L28, "Sam", "r", 4),
	f("kit", L28, "Mom", "c", -8),
	f("kit", L28, "Sam", "r", -16, 4.8, -0.9),
	f("kit", L28, "Sam", "c", 16),
})
local L29 = both(momAt("worried", 1.0), {Sam = {-3.0, -2.4, 0.4, -7.2, f = "shocked"}, Leo = {-5.6, -1.6, -4.0, -7, f = "scared", pose = "flop"}})
line(29, function(K)
	sunk(K, L29, 1.0); arm25(K)
end, function(K, S)
	local t = ev(S, "free29", 1.6)
	cue(K, S, "Sam", 0.1, nil, "shocked", "handup")
	slide(S, 0.2, act(K, "Sam"), V3(0, 1.3, 0), 0.25); slide(S, 0.48, act(K, "Sam"), V3(0, -1.3, 0), 0.25)
	buzz(S, t - 0.7, K, "Leo", "stompA", "flop", 0.22, 3)
	grab(S, t, RIG.arm, armAt(), ankle(), w("kit", -8.3, -1.6, -3.4), 0.4, 1, 0)
	cue(K, S, "Leo", t + 0.2, nil, "grin", "none")
	slide(S, t + 0.2, act(K, "Leo"), V3(-0.6, 0, -0.6), 0.3)
	cue(K, S, "Sam", t + 0.5, nil, "grin", "none")
end, "tf_sunset", {
	f("kit", L29, "Sam", "m", -6, 5.0),
	kk("FM_Arm", "kit", {-6.4, 4.8, -8.2}, {-6.2, 1.0, -3.0}, 50),
	f("kit", L29, "Leo", "m", 8, 4.2, 0.8),
})
local L30 = both(momAt("scared", 1.0, "carry"), {Sam = {-3.0, -2.4, 0.4, -7.2, f = "shocked"}})
local MARMA = V3(6.6, -1.0, 2.8)
local function marm() return w("kit", MARMA.X, MARMA.Y, MARMA.Z) end
local function chairGrip() return w("kit", 4.5, 0.7, 0.4) end
local function momArm(held)
	RIG.marm = HS.arm()
	HS.crack(w("kit", MARMA.X, 0, MARMA.Z), 9, 2.4, 105)
	RIG.marm.set(marm(), held and chairGrip() or w("kit", 6.4, -1.6, 2.4), held and 1 or 0)
	mark("FM_Marm", w("kit", 4.8, 1.0, 0.8), V3(2.4, 1.6, 2.4))
end
line(30, function(K)
	sunk(K, L30, 1.0); momArm(false)
end, function(K, S)
	local t = ev(S, "drop30", 1.0)
	slide(S, t, function() return keep(RIG.momChair) end, V3(0, -0.8, 0), 0.2)
	slide(S, t, act(K, "Mom"), V3(0, -0.8, 0), 0.2)
	cue(K, S, "Mom", t, nil, "shocked", "flinch")
	grab(S, t + 0.5, RIG.marm, marm(), w("kit", 6.4, -1.2, 2.4), w("kit", 5.6, 2.6, 1.0), 0.45, 0, 0)
	grab(S, t + 0.95, RIG.marm, marm(), w("kit", 5.6, 2.6, 1.0), chairGrip() - V3(0, 0.6, 0), 0.45, 0, 1)
end, "tf_sunset", {
	kk("Mom", "kit", {-1.2, 5.6, -8.0}, {3.6, 3.2, 0.8}, 44),
	kk("FM_Marm", "kit", {8.6, 3.4, -4.6}, {4.6, 1.2, 0.8}, 42),
	f("kit", L30, "Mom", "r", 8, 3.7, 0.9),
})
local function low(face, pose) return momAt(face, 1.8, pose) end
local L31 = both(low("scared", "carry"), {Sam = {-3.0, -2.4, 0.4, -7.2, f = "scared"}})
line(31, function(K)
	sunk(K, L31, 1.8); momArm(true); wk("96")
	RIG.sp = spike("kit", 1.2, -2.8, 0.1)
end, function(K, S)
	say(S, RIG.w, 0.1, math.max(1.5, bt(S, 3, 3.4) - 0.3))
	tween(S, 0.1, RIG.w, "grin", 1, 0.5)
	tween(S, 0.4, RIG.sp, "h", 3.0, 0.4)
	aim(S, 0.9, RIG.sp, "kit", 3.7, 0.9, 0.8, 0.6)
	turn(S, bt(S, 4, 4.4), K, "Sam", w("kit", 1.8, 0, -6.6), 0.4)
end, "tf_sunset", {
	wf("kit", WX, WZ, -8.0, -6, 1.9, 10.5, 0.6, -8, 36),
	kk("FM_Needle", "kit", {-2.6, 1.6, -8.0}, {2.2, 2.4, -0.8}, 50),
	kk("Mom", "kit", {-3.4, 4.8, -7.6}, {2.4, 2.8, -0.8}, 48),
	f("kit", L31, "Sam", "r", 14),
})
-- Sam pulls her wrists; both turned toward the camera side
local L32 = both(low("sad", "reachL"), {Sam = {0.4, -2.4, 5.6, -4.6, f = "determined", pose = "pull"}})
line(32, function(K)
	sunk(K, L32, 1.8); momArm(true)
end, function(K, S)
	for i = 0, 3 do slide(S, 0.3 + i * 0.8, act(K, "Sam"), V3(-0.35, 0, -0.2), 0.3); slide(S, 0.65 + i * 0.8, act(K, "Sam"), V3(0.35, 0, 0.2), 0.3) end
	cue(K, S, "Sam", bt(S, 2, 1.6), nil, "cry")
	buzz(S, S.dur - 1.3, K, "Mom", "shakeL", "shakeR", 0.28, 4)
end, "tf_sunset", {
	kk({"Sam", "Mom"}, "kit", {1.2, 6.4, -8.4}, {2.0, 3.4, -0.8}, 58),
	f("kit", L32, "Sam", "r", 6),
	f("kit", L32, "Mom", "c", 8),
	kk({"Sam", "Mom"}, "kit", {3.0, 7.6, -8.4}, {2.0, 3.0, -0.8}, 54),
})
local L33 = both(low("cry", "carry"), {Sam = {-0.6, -2.4, 3.6, -6.0, f = "worried"}})
line(33, function(K)
	sunk(K, L33, 1.8); momArm(true)
end, function(K, S)
	cue(K, S, "Mom", 0.1, nil, "sad")
	cue(K, S, "Mom", bt(S, 3, 2.8), nil, "cry")
end, "tf_sunset", {
	f("kit", L33, "Mom", "c", 4, 3.7, 2.0),
	f("kit", L33, "Mom", "r", -22, 3.7, 3.0, 26),
	f("kit", L33, "Sam", "c", 10),
})
local L34 = both(low("cry", "carry"), {Sam = {-0.6, -2.4, 3.6, -6.0, f = "angry"}})
line(34, function(K)
	sunk(K, L34, 1.8); momArm(true); wk("97")
	RIG.w.shake = 16
end, function(K, S)
	cue(K, S, "Sam", 0.05, nil, "angry", "handup")
	cue(K, S, "Sam", 0.7, nil, "cry", "reach")
	dial(S, ev(S, "nine34", 2.0) - 0.4, RIG.w, 97, 99, 0.4)
end, "tf_sunset", {
	f("kit", L34, "Sam", "r", 6),
	f("kit", L34, "Sam", "m", -22, 4.4, -1.6, 38),
	wf("kit", WX, WZ, -8.0, -6, 1.9, 9.5, 0.4, 6, 38),
	wf("kit", WX, WZ, -8.0, -6, 1.9, 8.2, 0.2, -10, 36),
})
local L35 = both(low("cry"), {Sam = {-0.6, -2.4, 3.6, -6.0, f = "worried"}})
line(35, function(K)
	sunk(K, L35, 1.8); momArm(true)
	mark("FM_Win", w("kit", 5.6, 6.4, 8.4), V3(3.4, 3, 0.4))
end, function(K, S)
	cue(K, S, "Mom", 0.1, nil, "sad")
	cue(K, S, "Mom", bt(S, 2, 1.6) - 0.2, nil, "sad", "shakeL")
	cue(K, S, "Mom", bt(S, 3, 3.0) - 0.2, nil, "cry", "none")
	cue(K, S, "Sam", bt(S, 3, 3.0), nil, "cry")
end, "tf_sunset", {
	f("kit", L35, "Mom", "r", -6, 3.7, 1.8, 24),
	kk("FM_Win", "kit", {3.8, 7.0, -3.0}, {5.4, 5.8, 6.0}, 42),
	f("kit", L35, "Mom", "r", 12, 3.7, 1.8),
	f("kit", L35, "Sam", "c", -8),
})
local L36 = both(low("sad"), {Sam = {1.6, -0.9, 3.0, -7, f = "grin", pose = "sidehug"}})
line(36, function(K)
	sunk(K, L36, 1.8); momArm(true); wk("99")
	mark("FM_Marm", w("kit", 4.8, 1.0, 0.8), V3(2.4, 1.6, 2.4))
end, function(K, S)
	grab(S, 0.2, RIG.marm, marm(), chairGrip() - V3(0, 0.6, 0), w("kit", 6.4, -1.8, 2.4), 0.8, 1, 0)
	local t = ev(S, "zero36", 1.6)
	dial(S, math.max(0.1, t - 1.3), RIG.w, 99, 0, 0.6)
	tween(S, t + 0.8, RIG.w, "up", -2.4, 1.2)
	cue(K, S, "Mom", t + 0.8, nil, "grin")
end, "tf_sunset", {
	kk("FM_Marm", "kit", {8.6, 3.6, -4.8}, {4.8, 1.0, 0.8}, 42),
	wf("kit", WX, WZ, -8.0, -6, 1.9, 9.5, 0.6, 0, 38),
	wf("kit", WX, WZ, -8.0, -6, 1.2, 8.4, 2.4, 10, 38),
	kk({"Sam", "Mom"}, "kit", {3.0, 6.8, -8.4}, {2.7, 4.4, 0}, 58),
})

---------------------------------------------------------------------------------------------------------- 37: Pepper under the neighbour's porch
local L37 = {Sam = {46.4, 27.2, 45.8, 18, f = "grin", pose = "kneel"}, Mom = {49.7, 27.4, 49.9, 18, f = "grin"}}
line(37, function(K)
	stage(K, "st", L37)
	local WD = C3(150, 116, 82)
	part("Deck", V3(9, 0.5, 4), CF(w("st", 48, 2.9, 31)), WD, Enum.Material.WoodPlanks)
	for _, x in ipairs({43.7, 48, 52.3}) do part("DPost", V3(0.4, 2.7, 0.4), CF(w("st", x, 1.35, 29.2)), WD, Enum.Material.Wood) end
	torch(K, "Mom"); torch(K, "Sam")
	RIG.dog = pepper("st", 48, 29.6, 47.6, 18)
	glow(w("st", 48, 2.0, 28.4), C3(255, 232, 190), 1.8, 7)
	glow(w("st", 48, 7, 23), C3(170, 190, 255), 0.9, 16)
end, function(K, S)
	cue(K, S, "Sam", 0.1, nil, "worried", "kneel")
	cue(K, S, "Mom", 0.1, nil, "neutral", "reach")
	local t = bt(S, 3, 2.8)
	cue(K, S, "Sam", t, nil, "grin"); cue(K, S, "Mom", t, nil, "grin")
	fx(S, bt(S, 2, 1.0) - 0.5, function() local d = RIG.dog; local c = d.cf; local t0 = os.clock(); hb(function() local u = math.clamp((os.clock() - t0) / 0.8, 0, 1); d.cf = c + V3(0, math.sin(u * math.pi) * 0.4, -3.0 * u); return u >= 1 end) end)
end, "if_midnight", {
	kk({"Sam", "Mom"}, "st", {48, 4.6, 15.5}, {48, 2.8, 28}, 52),
	kk("FM_Dog", "st", {48.6, 3.6, 17.0}, {48, 1.6, 27.0}, 30, 6),
	f("st", L37, "Sam", "c", 14, 3.7, 0.4),
	kk({"Sam", "Mom"}, "st", {48.6, 3.6, 17.0}, {48, 3.4, 26.8}, 50),
})

---------------------------------------------------------------------------------------------------------- 38-39: Dad comes home
local L38 = {Dad = {22, 14, 22, 40, f = "grin"}, Sam = {19.0, 31.0, 20.6, 18, f = "grin", up = 0}, Mom = {25.2, 31.0, 23.8, 18, f = "grin"}}
local function porch(K, at)
	stage(K, "st", at)
	glow(w("st", 22, 6.6, 29), C3(255, 206, 140), 1.6, 14)
	glow(w("st", 22, 7, 18), C3(160, 180, 255), 0.8, 18)
end
line(38, function(K)
	porch(K, L38)
	RIG.box = weld(K, "Dad", "RightHand", V3(0.5, 0.9, 1.4), CF(0, -0.55, 0), C3(60, 110, 190))
end, function(K, S)
	go(K, S, 0.0, "Dad", w("st", 22, 0, 24.5), 4.2)
	buzz(S, 0.2, K, "Dad", "shakeL", "shakeR", 0.55, 4)
	cue(K, S, "Sam", bt(S, 3, 2.4), nil, "shocked"); cue(K, S, "Mom", bt(S, 3, 2.4), nil, "worried")
end, "tf_dusk", {
	{{0, w("st", 22.4, 5.2, 27.8), w("st", 22, 4.0, 15), 34}, {1, w("st", 21.6, 5.4, 31.6), w("st", 22, 4.4, 22), 34}, linear = true, trust = true, tight = true, actor = "Dad"},
	{{0, w("st", 23.8, 4.8, 24.8), w("st", 22, 4.6, 17.5), 32}, {1, w("st", 21.0, 5.0, 29.4), w("st", 22, 4.6, 22.5), 32}, linear = true, trust = true, tight = true, actor = "Dad"},
	f("st", L38, "Sam", "c", 8, 6.6, 0),
	f("st", L38, "Mom", "c", -8, 6.6, 0),
})
local L39 = {Dad = {22, 27.4, 22, 40, f = "grin", up = 0.45}, Sam = {19.0, 31.0, 20.6, 18, f = "worried"}, Mom = {25.2, 31.0, 23.8, 18, f = "worried"}}
line(39, function(K)
	porch(K, L39)
	local ps = workspace.Set.Street:FindFirstChild("PorchStep", true)
	if ps then keep(ps); ps.Transparency = 1 end
	RIG.halves = {}
	for i, x in ipairs({20.25, 23.75}) do RIG.halves[i] = part("Half", V3(3.5, 0.45, 1.5), CF(w("st", x, 0.23, 27.45)), C3(204, 190, 166), Enum.Material.Concrete) end
	RIG.sp = spike("st", 22, 26.4, 0.05)
	RIG.sp.m.Hole.Transparency = 1
	mark("FM_Step", w("st", 22, 0.6, 27.2), V3(4, 1, 2))
end, function(K, S)
	local t = ev(S, "split39", 0.7)
	fx(S, t, function()
		for i, p in ipairs(RIG.halves) do
			local s = i == 1 and 1 or -1
			TS:Create(p, TweenInfo.new(0.16), {CFrame = p.CFrame * CF(-s * 0.6, -0.08, 0) * CFrame.Angles(0, 0, math.rad(-s * 14))}):Play()
		end
		glow(w("st", 22, 0.6, 27.0), C3(255, 60, 40), 3, 5)
		part("Gap", V3(1.4, 0.05, 1.9), CF(w("st", 22, 0.03, 27.45)), C3(16, 12, 14))
		RIG.sp.m.Hole.Transparency = 0
	end)
	slide(S, t, act(K, "Dad"), V3(0, -0.35, 0), 0.15)
	cue(K, S, "Dad", t + 0.1, nil, "shocked", "headdown")
	tween(S, t + 0.45, RIG.sp, "h", 2.2, 0.4)
	cue(K, S, "Sam", t + 0.3, nil, "scared")
end, "tf_dusk", {
	ins(kk("FM_Step", "st", {26.0, 6.4, 19.8}, {22.0, 0.4, 27.2}, 40)),
	f("st", L39, "Dad", "c", -6, 5.0, -0.4),
	ins(kk("FM_Needle", "st", {25.2, 2.4, 21.0}, {22.0, 1.3, 26.6}, 34)),
	f("st", L39, "Sam", "r", 6, 6.6, 0),
})

---------------------------------------------------------------------------------------------------------- beat counts, lip-sync
local BEATN = {}
for _, b in ipairs(T.beats or {}) do BEATN[b.line] = math.max(BEATN[b.line] or 0, b.k) end
-- a line with more beats than planned shots gets a tighter / wider angle of one of its own computed shots
local function variant(k, i)
	local s = (i % 2 == 0) and 1 or -1
	local rot, scale = CFA(0, math.rad(13 * s), 0), (i % 2 == 0) and 0.86 or 1.14
	local out = {}
	for key2, v in pairs(k) do out[key2] = v end
	for n = 1, 2 do
		local q = k[n]
		local a, fov = clampCam(q[3] + rot * (q[2] - q[3]) * scale, q[3], q[4])
		out[n] = {q[1], a, q[3], fov}
	end
	return out
end
for n, spec in pairs(SPEC) do
	if type(n) == "number" and BEATN[n] then
		local bs, N = spec.beats, BEATN[n]
		while #bs > N do table.remove(bs) end
		local planned, i = #bs, 0
		while #bs < N do
			i += 1
			local src
			for j = 0, planned - 1 do local c = bs[((i + j) % planned) + 1]; if not c.ins then src = c; break end end
			table.insert(bs, bs[planned].ins and #bs or #bs + 1, variant(src or bs[1], i))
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
