-- "Never Let Ten Fingers Point At You" (34 lines). Sets: MN Birch Street (L1-10, L34), YD yard (L11), SL playground (L12-17), CAL square on the same Birch Street origin (L18-34).
-- Plan: PLAN.md. Local coords: street/square (x along the street, camera side -z, screen-left = +x), YD.R, SL.R. Absolute heights via ENV[e].fl.
local V3 = Vector3.new
local C3 = Color3.fromRGB
local CF = CFrame.new
local RS = game:GetService("ReplicatedStorage")
local TS = game:GetService("TweenService")
local Run = game:GetService("RunService")
local MN = require(RS:WaitForChild("MN"))
local YD = require(RS:WaitForChild("YD"))
local SL = require(RS:WaitForChild("SL"))
local CAL = require(RS:WaitForChild("CAL"))
local TFP = require(RS:WaitForChild("TFProps"))
local T = require(RS:WaitForChild("Timeline"))

local ENV = {
	st = {R = function(x, z) return MN.R(x, z) end, fl = 0.9},
	sq = {R = function(x, z) return MN.R(x, z) end, fl = 1.3},
	yd = {R = function(x, z) return YD.R(x, z) end, fl = 0.9},
	sl = {R = function(x, z) return SL.R(x, z) end, fl = 0.9},
}
local function wp(e, x, h, z) local p = ENV[e].R(x, z); return V3(p.X, ENV[e].fl + h, p.Z) end   -- world point from local x, height above floor, local z
local function ease(u) return u * u * (3 - 2 * u) end
local function ap(cx, cz, r, deg, s) local a = math.rad(deg); return cx + r * math.sin(a), cz + (s or -1) * r * math.cos(a) end   -- point on a ring round (cx, cz)

---------------------------------------------------------------------------------------------------------- basics
local function sunOff()
	local L = game:GetService("Lighting")
	local sky = L:FindFirstChildOfClass("Sky"); if sky then sky.CelestialBodiesShown = false end
	local sr = L:FindFirstChildOfClass("SunRaysEffect"); if sr then sr.Intensity = 0 end
	local at = L:FindFirstChildOfClass("Atmosphere"); if at then at.Glare = 0 end
end
local function sunOn()   -- L6: the sun over the roofs
	local L = game:GetService("Lighting")
	local sky = L:FindFirstChildOfClass("Sky"); if sky then sky.CelestialBodiesShown = true end
	local sr = L:FindFirstChildOfClass("SunRaysEffect"); if sr then sr.Intensity = 0.12 end
end
local function hideNames()
	for _, m in ipairs(workspace.Cast:GetChildren()) do local h = m:FindFirstChildOfClass("Humanoid"); if h then h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end end
end
local function rootOf(n) return workspace.Cast[n].HumanoidRootPart end
local conns, pointed, extras = {}, {}, {}
local CN, MB, CAT = nil, nil, nil   -- the Counter rig, the mailbox rig, the cat rig of this line
local function hb(fn) local c; c = Run.Heartbeat:Connect(function() if fn() then c:Disconnect() end end); conns[#conns + 1] = c; return c end
local function stopAll() for _, c in ipairs(conns) do c:Disconnect() end; conns = {}; CN = nil; MB = nil; CAT = nil end
local function fx(S_, t, f) S_.at(math.max(0, t), f) end
local function bt(S_, k, d) local ok, v = pcall(S_.beat, k); return (ok and type(v) == "number") and v or d end
local function spot(K, name, pos, look)
	K.place(name, pos, look); K.noFidget(name)
	local m = K.actor(name); local r = m.HumanoidRootPart
	local p = V3(pos.X, r.Position.Y, pos.Z)
	r.Anchored = true
	m:PivotTo(CFrame.lookAt(p, V3(look.X, p.Y, look.Z)) * r.CFrame:ToObjectSpace(m:GetPivot()))
	K.anim(name, "idle", 0)
end
local function cue(K, S_, who, t, anim, face, pose)
	fx(S_, t, function()
		if anim then K.anim(who, anim, 0.15) end
		if face then K.face(who, face, 0.15) end
		if pose then K.pose(who, pose ~= "none" and pose or nil, 0.2) end
	end)
end
local function go(K, S_, t, who, pos, speed)
	fx(S_, t, function()
		rootOf(who).Anchored = false; K.walk(who, pos, speed or 6.5)
	end)
end
local function path(K, S_, t, who, pts, speed, from)
	local prev = from
	for _, p in ipairs(pts) do
		go(K, S_, t, who, p, speed)
		t += prev and (V3(p.X - prev.X, 0, p.Z - prev.Z).Magnitude / speed) or 0.6
		prev = p
	end
end
local function arc(K, S_, t, who, to, h, dur)   -- anchored hop to `to`
	fx(S_, t, function()
		local m = K.actor(who); local r = m.HumanoidRootPart
		K.stopWalk(m); r.Anchored = true
		local p0 = r.Position; local p1 = V3(to.X, p0.Y, to.Z)
		local dir = V3(p1.X - p0.X, 0, p1.Z - p0.Z); if dir.Magnitude < 0.1 then dir = r.CFrame.LookVector end
		local off = r.CFrame:ToObjectSpace(m:GetPivot()); local t0 = os.clock()
		hb(function()
			local u = math.clamp((os.clock() - t0) / dur, 0, 1)
			local p = p0:Lerp(p1, u) + V3(0, 4 * h * u * (1 - u), 0)
			m:PivotTo(CFrame.lookAt(p, p + dir) * off)
			return u >= 1 or not m.Parent
		end)
	end)
end
local function stand(K, who) local m = K.actor(who); m:SetAttribute("Sitting", nil); K.anim(who, "idle", 0.1) end
local function part(name, size, cf, color, mat, shape)
	local p = Instance.new("Part"); p.Name = name; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CastShadow = true
	if shape then p.Shape = shape end
	p.Size = size; p.CFrame = cf; p.Color = color; p.Material = mat or Enum.Material.SmoothPlastic; p.Parent = workspace.FX
	return p
end
local function mark(name, pos, size)
	local m = Instance.new("Model"); m.Name = name
	local p = part("P", size or V3(1, 1, 1), CF(pos), C3(255, 255, 255)); p.Transparency = 1; p.CastShadow = false; p.Parent = m; m.PrimaryPart = p; m.Parent = workspace.FX
	return m
end
local function label(p, str, color, face, ppu, font)
	local g = Instance.new("SurfaceGui"); g.Face = face or Enum.NormalId.Front; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud = ppu or 80; g.LightInfluence = 0.2; g.Parent = p
	local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(0.94, 0.92); t.Position = UDim2.fromScale(0.03, 0.04); t.BackgroundTransparency = 1
	t.TextScaled = true; t.TextWrapped = true; t.Text = str; t.Font = font or Enum.Font.GothamBlack; t.TextColor3 = color; t.Parent = g
	return t
end
local function sparks(pos)
	for i = 1, 10 do
		local d = part("Spark", V3(0.22, 0.22, 0.22), CF(pos), C3(255, 236, 170), Enum.Material.Neon, Enum.PartType.Ball)
		local a = i * 0.63
		TS:Create(d, TweenInfo.new(0.4, Enum.EasingStyle.Quad), {Position = pos + V3(math.cos(a) * 1.8, 0.4 + (i % 3) * 0.6, math.sin(a) * 1.8), Transparency = 1}):Play()
	end
end

---------------------------------------------------------------------------------------------------------- the held pointing pose (no fp_point clip yet: Motor6D/C0 + a finger part)
-- the right shoulder's C0 is turned about X (90 = arm straight ahead, 180 = straight up, -80 = out behind); the animator's Transform adds on top.
-- Clip = true keeps the actor out of the client ACT layer (K.anim clears it, so go() sets it again).
local function jointOf(m, nm)
	for _, d in ipairs(m:GetDescendants()) do if d.Name == nm and (d:IsA("Motor6D") or d:IsA("AnimationConstraint")) then return d end end
end
local PT = {4, 40, 60, 88, -80}   -- the pose angles in Kit K.POSES (pt<angle>, ptm80)
local function ptName(ang) local best = PT[1]; for _, a in ipairs(PT) do if math.abs(a - ang) < math.abs(best - ang) then best = a end end; return best < 0 and ("ptm" .. -best) or ("pt" .. best) end
local function unpoint(K, who)
	local p = pointed[who]; if not p then return end
	pointed[who] = nil
	K.pose(who, nil, 0.2)
	if p.finger then p.finger:Destroy() end
end
local function unpointAll(K) for n in pairs(pointed) do unpoint(K, n) end end
local function point(K, who, ang)
	unpoint(K, who)
	local m = K.actor(who)
	local hand = m:FindFirstChild("RightHand")
	local f
	if hand then
		f = Instance.new("Part"); f.Name = "PointFinger"; f.Size = V3(0.25, 0.25, 0.7); f.Color = hand.Color; f.Material = Enum.Material.SmoothPlastic
		f.CanCollide = false; f.CanQuery = false; f.Massless = true; f.CastShadow = false
		f.CFrame = hand.CFrame * CF(0, -(hand.Size.Y / 2 + 0.3), 0) * CFrame.Angles(math.pi / 2, 0, 0)
		local w = Instance.new("WeldConstraint"); w.Part0 = f; w.Part1 = hand; w.Parent = f
		f.Parent = m
	end
	pointed[who] = {ang = ang, finger = f}
	K.noFidget(who); K.pose(who, ptName(ang), 0.15)
end
local function armL(K, who, rx, rz)   -- L23: the free left hand tugs at the locked elbow (pose pt88tug)
	if not pointed[who] then return end
	K.pose(who, "pt88tug", 0.3)
end
local function armTo(S_, t, who, to, dur, K_)   -- switch a pointing arm to another angle at time t (poses blend on the client)
	fx(S_, t, function()
		local p = pointed[who]; if not p then return end
		p.ang = to; local KK = K_ or require(RS:WaitForChild("Kit"))
		KK.pose(who, ptName(to), dur or 0.4)
	end)
end
local function turn(S_, t, K, who, pos, dur)   -- the whole body yaws toward pos
	fx(S_, t, function()
		local m = K.actor(who); local r = m.HumanoidRootPart
		local off = r.CFrame:ToObjectSpace(m:GetPivot()); local c0 = r.CFrame; local p = c0.Position
		local c1 = CFrame.lookAt(p, V3(pos.X, p.Y, pos.Z)); local t0 = os.clock()
		hb(function()
			local u = math.clamp((os.clock() - t0) / dur, 0, 1)
			m:PivotTo(c0:Lerp(c1, ease(u)) * off)
			return u >= 1 or not m.Parent
		end)
	end)
end
local function follow(S_, t, dur, K, list, target)   -- pointers keep turning to a walking target
	fx(S_, t, function()
		local tr = rootOf(target); local t0 = os.clock()
		hb(function()
			for _, n in ipairs(list) do
				local m = K.actor(n); local r = m.HumanoidRootPart; local p = r.Position
				local off = r.CFrame:ToObjectSpace(m:GetPivot())
				m:PivotTo(r.CFrame:Lerp(CFrame.lookAt(p, V3(tr.Position.X, p.Y, tr.Position.Z)), 0.12) * off)
			end
			return os.clock() - t0 > dur
		end)
	end)
end
local function dropArms(S_, t, K, list, dur)
	for _, n in ipairs(list) do armTo(S_, t, n, 4, dur) end
	fx(S_, t + dur + 0.1, function() for _, n in ipairs(list) do unpoint(K, n) end end)
end

---------------------------------------------------------------------------------------------------------- the Counter (TFProps rig: rigid parts)
local SHOULDER = V3(1.0, 9.3, 0)
local function cnApply()
	local c = CN; if not c or not c.m.Parent then return end
	local root = CF(0, c.bob, 0) * c.base * CFrame.Angles(-c.lean, 0, 0)
	for _, q in ipairs(c.parts) do
		local rel = q[2]
		if q[3] == "arm" then rel = CF(SHOULDER) * CFrame.Angles(math.rad(c.raise), 0, 0) * CF(-SHOULDER) * rel
		elseif q[3] == "lL" or q[3] == "lR" then
			local H = V3(q[3] == "lL" and -0.5 or 0.5, 5.2, 0)
			rel = CF(H) * CFrame.Angles(math.sin(c.ph) * 0.45 * (q[3] == "lL" and 1 or -1), 0, 0) * CF(-H) * rel
		end
		q[1].CFrame = root * rel
	end
end
local function cnSet(f) if CN then for k, v in pairs(f) do CN[k] = v end; cnApply() end end
-- feet = world point on the floor, look = world point he faces; raise: -38 arm hangs forward-down, 0 straight out
local function cnNew(feet, look, raise, lean)
	local m = TFP.counter(CF(), workspace.FX)
	local kinds = {ArmLong = "arm", HandLong = "arm", Finger = "arm", FingerTip = "arm", LegL = "lL", ShoeL = "lL", CoatL = "lL", LegR = "lR", ShoeR = "lR", CoatR = "lR"}
	local c = {m = m, parts = {}, base = CFrame.lookAt(feet, V3(look.X, feet.Y, look.Z)), lean = lean or 0, raise = raise or -38, ph = 0, bob = 0}
	for _, p in ipairs(m:GetChildren()) do if p:IsA("BasePart") then c.parts[#c.parts + 1] = {p, p.CFrame, kinds[p.Name]}; p.CastShadow = true end end
	CN = c; cnApply()
	return c
end
local function cnWalk(S_, t, a, b, dur, raise)   -- steps with a bob, never slides; a, b world floor points
	fx(S_, t, function()
		if not CN then return end
		local t0 = os.clock(); local d = (b - a).Magnitude; local dir = (b - a).Unit
		if raise then CN.raise = raise end
		hb(function()
			local u = math.clamp((os.clock() - t0) / dur, 0, 1)
			local ph = u * d / 3.2 * math.pi
			cnSet({base = CFrame.lookAt(a:Lerp(b, u), a:Lerp(b, u) + dir), ph = ph, bob = u < 1 and math.abs(math.sin(ph)) * 0.45 or 0})
			return u >= 1 or not CN
		end)
	end)
end
local function cnRaise(S_, t, to, dur)
	fx(S_, t, function()
		if not CN then return end
		local a0, t0 = CN.raise, os.clock()
		hb(function() local u = math.clamp((os.clock() - t0) / dur, 0, 1); cnSet({raise = a0 + (to - a0) * ease(u)}); return u >= 1 or not CN end)
	end)
end
local function cnTap(S_, t, n, dur)   -- the long finger taps the air n times (or trembles: n large, dur short)
	fx(S_, t, function()
		if not CN then return end
		local a0, t0 = CN.raise, os.clock()
		hb(function() local u = math.clamp((os.clock() - t0) / dur, 0, 1); cnSet({raise = a0 + 7 * math.abs(math.sin(u * n * math.pi)) * (1 - u * 0.3)}); return u >= 1 or not CN end)
	end)
end
local function cnIdle(S_, t, dur)   -- a slow sway so the villain is never a frozen pose
	fx(S_, t, function()
		if not CN then return end
		local t0 = os.clock()
		hb(function() cnSet({bob = 0.12 * math.abs(math.sin((os.clock() - t0) * 2.2)), ph = math.sin((os.clock() - t0) * 2.2) * 0.12}); return os.clock() - t0 > dur or not CN end)
	end)
end
local function camAround(feet, dir, dist, deg, h)   -- camera position `dist` in front of the Counter's face (feet + 11), turned `deg`
	local a = math.rad(deg); local d = V3(dir.X * math.cos(a) - dir.Z * math.sin(a), 0, dir.X * math.sin(a) + dir.Z * math.cos(a)).Unit
	return feet + d * dist + V3(0, h, 0)
end

---------------------------------------------------------------------------------------------------------- props
local function greenhouse()
	local s = workspace.Set
	if s:FindFirstChild("Greenhouse") then return end
	TFP.greenhouse(CF(MN.O.X + 8.5, 1.02, MN.O.Z + 29), s)
end
local function board(pos, w, h, str, bg, fg, ppu, py)   -- a post board facing -z; returns the label and the plate
	part("BPost", V3(0.35, h + (py or 2.2), 0.35), CF(pos + V3(0, (h + (py or 2.2)) / 2, 0.25)), C3(70, 74, 86), Enum.Material.Metal)
	local p = part("BPlate", V3(w, h, 0.2), CF(pos + V3(0, (py or 2.2) + h / 2, 0)), bg)
	return label(p, str, fg, Enum.NormalId.Front, ppu or 80), p
end
local function tally(e, x, z, str)   -- the chalk tally board (world object, never a floating counter)
	local p = ENV[e].R(x, z)
	local pos = V3(p.X, ENV[e].fl, p.Z)
	local l, pl = board(pos, 3.2, 2.4, str, C3(34, 60, 48), C3(250, 246, 238), 90)
	mark("FM_Tally", pl.Position, V3(3.4, 2.6, 0.3))
	return l
end
local function namesBoard(x, z, str)   -- the square's board (CAL): "SAM n / LEO m"
	local p = ENV.sq.R(x, z)
	local l, pl = board(V3(p.X, ENV.sq.fl, p.Z), 5.2, 3.2, str, C3(34, 60, 48), C3(250, 246, 238), 80, 3.2)
	mark("FM_Names", pl.Position, V3(5.4, 3.4, 0.3))
	return l
end
local function ruleBoard()   -- 3 lines on Hale's fence post, behind Sam on the steps
	local base = ENV.st.R(22, 29.4)
	for _, dx in ipairs({-2.5, 2.5}) do part("HalePost", V3(0.5, 8.2, 0.5), CF(base.X + dx, 5.0, base.Z), C3(236, 232, 222), Enum.Material.Wood) end
	for _, dx in ipairs({-1.5, 1.5}) do part("HaleFoot", V3(0.4, 1.9, 0.4), CF(base.X + dx, 10.5, base.Z + 0.1), C3(236, 232, 222), Enum.Material.Wood) end   -- the sign stands on the porch roof (top 9.6), over Sam's hair
	local pl = part("RulePlate", V3(3.9, 1.9, 0.2), CF(base.X, 11.1, base.Z - 0.3), C3(246, 238, 214), Enum.Material.WoodPlanks)
	local g = Instance.new("SurfaceGui"); g.Face = Enum.NormalId.Front; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud = 80; g.LightInfluence = 0.2; g.Parent = pl
	for i, str in ipairs({"NEVER LET TEN", "FINGERS", "POINT AT YOU"}) do   -- three own labels: a 3-line label clipped the third line
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(0.94, 0.3); t.Position = UDim2.fromScale(0.03, 0.04 + (i - 1) * 0.31); t.BackgroundTransparency = 1
		t.TextScaled = true; t.Text = str; t.Font = Enum.Font.GothamBlack; t.TextColor3 = C3(170, 24, 24); t.Parent = g
	end
	mark("FM_Rule", pl.Position, V3(4.8, 2.5, 0.3))
end
local function fence(e, x0, x1, z)   -- low white picket fence (the yard's fence, L11)
	for x = x0, x1, 1.6 do
		local p = ENV[e].R(x, z); part("Picket", V3(0.4, 3.4, 0.2), CF(V3(p.X, ENV[e].fl + 1.7, p.Z)), C3(246, 244, 238), Enum.Material.Wood)
	end
	local a, b = ENV[e].R(x0, z), ENV[e].R(x1, z)
	for _, y in ipairs({1.0, 2.5}) do part("Rail", V3(b.X - a.X, 0.3, 0.3), CF(V3((a.X + b.X) / 2, ENV[e].fl + y, a.Z)), C3(236, 232, 222), Enum.Material.Wood) end
end
-- mailbox (steel, flag): rigid parts, the whole thing rocks about the post foot, the flag hinge swings
local function mailbox(x, z)
	local p = ENV.st.R(x, z)
	local steel = C3(120, 128, 140)
	local rig = {pos = V3(p.X, ENV.st.fl, p.Z), parts = {}, flag = 180, rx = 0, rz = 0}
	local function add(nm, size, rel, col, mat, shape, kind) rig.parts[#rig.parts + 1] = {part(nm, size, CF(), col, mat, shape), rel, kind} end
	add("MBPost", V3(0.35, 4.2, 0.35), CF(0, 2.1, 0), C3(90, 96, 108), Enum.Material.Metal)
	add("MBBox", V3(1.7, 1.4, 3.2), CF(0, 4.9, 0), steel, Enum.Material.Metal)
	add("MBLid", V3(3.2, 1.7, 1.7), CF(0, 5.6, 0) * CFrame.Angles(0, math.pi / 2, 0), steel, Enum.Material.Metal, Enum.PartType.Cylinder)
	add("MBFlagArm", V3(0.12, 1.5, 0.12), CF(0, 0.75, 0), C3(200, 30, 36), Enum.Material.Metal, nil, "flag")
	add("MBFlag", V3(0.1, 0.6, 0.9), CF(0, 1.35, 0.45), C3(220, 40, 44), Enum.Material.Metal, nil, "flag")
	MB = rig
	return rig
end
local HINGE = V3(0.95, 5.0, 0.3)
local function mbApply()
	local m = MB; if not m then return end
	local root = CF(m.pos) * CFrame.Angles(m.rx, 0, m.rz)
	for _, q in ipairs(m.parts) do
		local rel = q[2]
		if q[3] == "flag" then rel = CF(HINGE) * CFrame.Angles(0, 0, math.rad(m.flag)) * rel end
		q[1].CFrame = root * rel
	end
end
local function mbHit(S_, t)   -- clang: sparks, the box rocks, the flag jumps up and wobbles to rest
	fx(S_, t, function()
		if not MB then return end
		local m, t0 = MB, os.clock()
		sparks(m.pos + V3(0, 4.9, -1.9))
		hb(function()
			local s = os.clock() - t0; local u = math.clamp(s / 1.0, 0, 1)
			m.flag = u < 0.12 and (180 - 160 * u / 0.12) or (20 * (1 - ease((u - 0.12) / 0.88)) + 18 * math.sin(s * 38) * math.exp(-5 * s))
			m.rx = 0.07 * math.sin(s * 34) * math.exp(-5 * s); m.rz = 0.05 * math.sin(s * 29) * math.exp(-5 * s)
			mbApply()
			return u >= 1 or MB ~= m
		end)
	end)
end
-- Mrs. Hale's cat: a few rigid parts, legs hinge, the flowerpot rides on her back
local function catNew()
	local rig = {parts = {}, base = CF(), ph = 0}
	local orange = C3(224, 150, 70)
	local function add(nm, size, rel, col, mat, shape, kind) rig.parts[#rig.parts + 1] = {part(nm, size, CF(), col, mat, shape), rel, kind} end
	add("CatBody", V3(0.8, 0.8, 1.9), CF(0, 1.0, 0), orange)
	add("CatHead", V3(0.7, 0.7, 0.7), CF(0, 1.3, -1.15), orange)
	add("CatEarL", V3(0.2, 0.3, 0.12), CF(-0.22, 1.78, -1.15), orange); add("CatEarR", V3(0.2, 0.3, 0.12), CF(0.22, 1.78, -1.15), orange)
	add("CatTail", V3(0.18, 0.18, 1.5), CF(0, 1.6, 1.3) * CFrame.Angles(math.rad(35), 0, 0), orange, nil, nil, "tail")
	for i, q in ipairs({{-0.28, -0.65}, {0.28, -0.65}, {-0.28, 0.65}, {0.28, 0.65}}) do add("CatLeg" .. i, V3(0.2, 0.7, 0.2), CF(q[1], 0.35, q[2]), orange, nil, nil, i % 3 == 1 and "lA" or "lB") end
	add("Pot", V3(0.7, 0.6, 0.7), CF(0, 1.75, 0.1), C3(176, 92, 60), Enum.Material.Concrete)
	add("PotLeaf", V3(0.8, 0.6, 0.8), CF(0, 2.2, 0.1), C3(60, 130, 70), Enum.Material.Grass, Enum.PartType.Ball)
	CAT = rig
	return rig
end
local function catApply()
	local c = CAT; if not c then return end
	for _, q in ipairs(c.parts) do
		local rel = q[2]
		if q[3] == "lA" or q[3] == "lB" then
			local H = V3(rel.X, 0.7, rel.Z); rel = CF(H) * CFrame.Angles(math.sin(c.ph) * 0.6 * (q[3] == "lA" and 1 or -1), 0, 0) * CF(-H) * rel
		elseif q[3] == "tail" then rel = CF(0, 1.0, 1.1) * CFrame.Angles(0, math.sin(c.ph * 0.5) * 0.5, 0) * CF(0, -1.0, -1.1) * rel end
		q[1].CFrame = c.base * CF(0, math.abs(math.sin(c.ph)) * 0.12, 0) * rel
	end
end
local function catWalk(S_, t, a, b, dur)   -- a, b world floor points
	fx(S_, t, function()
		if not CAT then return end
		local c, t0 = CAT, os.clock(); local d = (b - a).Magnitude; local dir = (b - a).Unit
		hb(function()
			local u = math.clamp((os.clock() - t0) / dur, 0, 1)
			c.base = CFrame.lookAt(a:Lerp(b, u), a:Lerp(b, u) + dir); c.ph = u * d / 0.7 * math.pi
			catApply()
			return u >= 1 or CAT ~= c
		end)
	end)
end
local function tube(e, cx, cz, r, len)   -- orange/yellow tube slide lying along x; the camera-side (-z) half is left out so shots see through
	local n, p0 = 14, ENV[e].R(cx, cz)
	local y0 = ENV[e].fl + r + 0.12
	for i = 0, n - 1 do
		local a = i * 2 * math.pi / n
		local dy, dz = r * math.sin(a), r * math.cos(a)
		if dy > -0.95 * r and dz > -0.3 * r then
			local p = part("TubeSlat", V3(len, 0.22, 2 * r * math.tan(math.pi / n) + 0.15), CF(p0.X, y0 + dy, p0.Z + dz) * CFrame.Angles(math.pi / 2 - a, 0, 0), i % 2 == 0 and C3(235, 120, 60) or C3(250, 196, 70))
			p.Transparency = 0.35; p.CanQuery = false   -- a faint tube: opaque slats filled the lens in the tube shots (2026-12-06 stills)
		end
	end
end
local function shards(K)   -- tiny green glass pieces stuck in Leo's soles
	local m = K.actor("Leo"); local rng = Random.new(7)
	for _, fn in ipairs({"LeftFoot", "RightFoot"}) do
		local foot = m:FindFirstChild(fn)
		if foot then
			for _ = 1, 4 do
				local s = Instance.new("Part"); s.Name = "TFShard"; s.Size = V3(0.5, 0.1, 0.4); s.Color = C3(40, 230, 90); s.Material = Enum.Material.Neon; s.Transparency = 0
				s.CanCollide = false; s.CanQuery = false; s.Massless = true; s.CastShadow = false
				s.CFrame = foot.CFrame * CF(rng:NextNumber(-0.35, 0.35), -foot.Size.Y / 2 - 0.02, rng:NextNumber(-0.4, 0.4)) * CFrame.Angles(0, rng:NextNumber() * 6, 0.2)
				local w = Instance.new("WeldConstraint"); w.Part0 = s; w.Part1 = foot; w.Parent = s
				s.Parent = m; extras[#extras + 1] = s
				local t = s:Clone(); t.Size = V3(0.12, 0.45, 0.4)   -- the same glass sticking out of the shoe's side, so it shows from the side too
				t.CFrame = foot.CFrame * CF((_ % 2 == 0 and 1 or -1) * (foot.Size.X / 2 + 0.04), -foot.Size.Y / 4, rng:NextNumber(-0.4, 0.4))
				for _, c in ipairs(t:GetChildren()) do c:Destroy() end
				local w2 = Instance.new("WeldConstraint"); w2.Part0 = t; w2.Part1 = foot; w2.Parent = t
				t.Parent = m; extras[#extras + 1] = t
			end
		end
	end
end

---------------------------------------------------------------------------------------------------------- stages
local function envset(e)
	local cal = workspace.Set:FindFirstChild("CAL")
	if cal then
		for _, d in ipairs(cal:GetChildren()) do CAL.vis(d, e == "sq" and (d.Name == "Square" or d.Name == "Clock")) end
		if e == "sq" then for _, n in ipairs({"Hat", "Puddle", "Stool"}) do local s = cal.Square:FindFirstChild(n); if s then CAL.vis(s, false) end end end
		-- the square is a Christmas set from another story (user 2026-12-06: snow and a sunny theme do not fit): hide the pines, bulbs, snow caps, cocoa stall
		if e == "sq" then
			local WINTER = {Pine = true, TreeBulb = true, Bulb = true, SnowCap = true, RoofSnow = true, F1 = true, F2 = true, Counter = true, Pole = true, Awn = true, StallSign = true, Mug = true, StallBulb = true}
			for _, d in ipairs(cal:GetDescendants()) do
				if WINTER[d.Name] and d:IsA("BasePart") then d.Transparency = 1; d.CanQuery = false; d.CastShadow = false end
			end
			local sk = cal.Square:FindFirstChild("SnowSky"); if sk and sk:FindFirstChild("E") then sk.E.Enabled = false end
		end
	end
	local st = workspace.Set:FindFirstChild("Street")
	if st and (e == "st" or e == "sq") then
		MN.truck(1, false); MN.truck(2, false)
		local sd = st:FindFirstChild("Stand"); if sd then CAL.vis(sd, false) end
	end
end
-- o.at = {Name = {x, z, lookX, lookZ, f = face, pt = arm angle (held pointing), sit = seat height, pose = pose}}; o.sun, o.board (street tally text, nil = "6")
local function stage(K, e, o)
	o = o or {}
	if o.sun then sunOn() else sunOff() end
	hideNames(); stopAll(); K.clearFX(); unpointAll(K)
	for _, s in ipairs(extras) do if s.Parent then s:Destroy() end end; extras = {}
	envset(e)
	local names = {}
	for n in pairs(o.at or {}) do names[#names + 1] = n end
	K.only(table.unpack(names))
	local E = ENV[e]
	for n, p in pairs(o.at or {}) do
		local at, lk = E.R(p[1], p[2]), E.R(p[3], p[4])
		if p.sit then
			K.place(n, at, lk); K.noFidget(n)
			K.sit(n, V3(at.X, E.fl + p.sit, at.Z), lk)
		else spot(K, n, at, lk) end
		if p.f then K.face(n, p.f, 0) end
		if p.pose then K.pose(n, p.pose, 0) end
		if p.pt then point(K, n, p.pt) end
	end
	if e == "st" or e == "sq" then greenhouse() end
	if e == "st" then tally("st", 36, 22, o.board or "6") end
end
local function crowd(at, cx, cz, s, spec)   -- spec = {{name, r, deg, f=, pt=}, ...}: pointers on a ring round (cx, cz), all aimed at it
	for _, q in ipairs(spec) do
		local x, z = ap(cx, cz, q[2], q[3], s)
		at[q.n or q[1]] = {x, z, cx, cz, pt = q.pt or 88, f = q.f or "angry"}
	end
	return at
end
local function Xt(t, extra) for k, v in pairs(extra or {}) do t[k] = v end return t end

---------------------------------------------------------------------------------------------------------- camera helpers
local function med(a, yaw, e) return Xt({frame = "medium", actor = a, angle = yaw or 0}, e) end
local function close(a, yaw, e) return Xt({frame = "close", actor = a, angle = yaw or 0, dist = 0.75, tight = true}, e) end
local function react(a, yaw, e) return Xt({frame = "close", actor = a, angle = yaw or 0, react = true, tight = true}, e) end
local function tt(k) k.tight = true; return k end   -- head-and-shoulders hand key: arms may be cropped
local OC = 0
local function key(subj, a, l, fov, push, orb)   -- orb = degrees the camera swings round the look point during the shot (user 2026-12-07: not only zoom); default: every second key arcs 12 degrees, left then right
	OC = OC + 1
	if orb == nil then orb = (OC % 2 == 0) and ((OC % 4 == 0) and 12 or -12) or 0 end
	local off = a - l
	local rot = CFrame.Angles(0, math.rad(orb), 0)
	local k = {{0, a, l, fov}, {1, (l + rot * off):Lerp(l, push or 0.08), l, fov}, linear = true, trust = true}
	if type(subj) == "table" then k.actors = subj elseif subj:sub(1, 3) == "FM_" then k.focus = subj else k.actor = subj end
	return k
end
local function kk(subj, e, a, l, fov, push, orb) return key(subj, wp(e, a[1], a[2], a[3]), wp(e, l[1], l[2], l[3]), fov, push, orb) end   -- a, l = {x, height above floor, z}
local function fp(x, z) return V3(ENV.st.R(x, z).X, ENV.st.fl, ENV.st.R(x, z).Z) end   -- world floor point (street / square)
local function fps(x, z) local p = ENV.sq.R(x, z); return V3(p.X, ENV.sq.fl, p.Z) end   -- world floor point on the square (floor 1.3)
local function ckey(feet, dir, dist, deg, h, fov, lh)   -- camera in front of the Counter's face (focus FM_CFace); lh = height of the aim point above his feet
	return key("FM_CFace", camAround(feet, dir, dist, deg, h), feet + V3(0, lh or 11, 0), fov or 36, 0.1)
end

--<TIMING>
local CUE = {
}
local TALK = {
	[5] = {{"Sam", 0.02, 1.06, "bv5_1"}},
	[14] = {{"Leo", 1.69, 0.84, "bv14_1"}, {"Leo", 3.00, 1.16, "bv14_2"}},
	[16] = {{"Sam", 0.03, 0.73, "bv16_1"}, {"Leo", 2.35, 1.15, "bv16_2"}},
	[18] = {{"Sam", 4.00, 0.51, "bv18_1"}},
	[24] = {{"Leo", 0.09, 0.25, "bv24_1"}},
	[28] = {{"Sam", 3.58, 0.44, "bv28_3"}, {"Sam", 4.41, 0.80, "bv28_4"}},
}
--</TIMING>

local SPEC = {SET_KEEP = {"Street", "Yard", "SL", "CAL", "Greenhouse"}}
local function line(n, setup, run, look, beats) SPEC[n] = {setup = setup, run = run, beats = beats, look = look or "nc_grey"} end
local function nop() end

-- fixed positions
local SAM_STEP = {22, 27.4}
local SAM_STREET = {22, 21.2}
local GH = {8.5, 29}   -- greenhouse centre
local ALL5 = {"OK1", "OK2", "OK3", "OK4", "OK5"}
local C7, C8, C10 = {-41, 6}, {-34, 6}, {9.5, 13.5}   -- the Counter on Birch Street (feet x, z)
local FACE10 = V3(0.73, 0, 0.68)

---------------------------------------------------------------------------------------------------------- 1-6: Birch Street morning
line(1, function(K)
	local at = crowd({}, SAM_STEP[1], SAM_STEP[2], -1, {{"Hale", 5.5, 50, pt = 25}, {"OK1", 9, -71}, {"OK2", 9, -45}, {"OK3", 9, -19}, {"OK4", 9, 19}, {"OK5", 9, 76}})
	at.Sam = {SAM_STEP[1], SAM_STEP[2], 22, 10, f = "scared"}
	stage(K, "st", {at = at}); ruleBoard()
end, function(K, S_)
	fx(S_, 0.02, function() K.pose("Sam", "flinch", 0.12) end); fx(S_, 0.7, function() K.pose("Sam", nil, 0.3) end)   -- flinches on frame 1 (the arc turned his back to the lens)
	armTo(S_, 0.0, "Hale", 88, 0.5)                           -- Hale's finger comes into frame
end, "nc_grey", {
	tt(kk("Sam", "st", {22.0, 4.6, 13.0}, {22.0, 6.9, 27.4}, 48, 0.15)),   -- Sam on the steps, the 3-line sign over his hair (board 9.9-12), Hale's finger from the lower left
	tt(kk("Sam", "st", {22.0, 10.0, 11.0}, {22.0, 5.0, 25.0}, 56, 0.1)),   -- behind and above Sam's shoulder: Hale's arm nearest, OK4 beyond
	react("Sam", 10),
	kk("FM_Tally", "st", {36, 4.2, 14}, {36, 4.2, 22}, 30),
})
line(2, function(K)
	stage(K, "st", {at = {Sam = {SAM_STEP[1], SAM_STEP[2], GH[1], GH[2], f = "worried"}}})
	mark("FM_GH", V3(MN.O.X + GH[1], 4.2, MN.O.Z + GH[2] - 3), V3(12, 6, 1))
	mark("FM_Ball", V3(MN.O.X + GH[1] + 0.5, 2.42, MN.O.Z + GH[2] - 5.8), V3(1.8, 1.8, 1.8))
end, function(K, S_)
	cue(K, S_, "Sam", 0.1, nil, "shocked")
	go(K, S_, 0.3, "Sam", ENV.st.R(19, 27.4), 3.2)
end, "nc_grey", {
	kk("FM_GH", "st", {14, 4.0, 14}, {8.5, 3.6, 26}, 50),
	kk("FM_Ball", "st", {9.6, 3.2, 16.5}, {9, 2.2, 23.2}, 38, 0.1),
	close("Sam", 28),
})
line(3, function(K)
	local at = crowd({}, SAM_STEP[1], SAM_STEP[2], -1, {{"Hale", 5.5, 50, pt = 18}})
	at.Sam = {SAM_STEP[1], SAM_STEP[2], 26.2, 23.9, f = "worried"}
	stage(K, "st", {at = at})
end, function(K, S_)
	armTo(S_, 0.3, "Hale", 88, 0.7)   -- the arm goes stiff and cannot come down
	cue(K, S_, "Sam", 1.1, nil, "scared")
end, "nc_grey", {
	close("Hale", -22, {dist = 0.9}),
	react("Sam", 18),
	kk("Hale", "st", {28.8, 5.8, 28.0}, {23.7, 5.0, 22.2}, 40, nil, 0),   -- front three-quarter of Hale, her arm locking
})
line(4, function(K)
	local at = crowd({}, SAM_STEP[1], SAM_STEP[2], -1, {{"OK1", 9, -71, pt = 20}, {"OK2", 9, -45, pt = 20}, {"OK3", 9, -19, pt = 20}, {"OK4", 9, 19, pt = 20}, {"OK5", 9, 76, pt = 20}})
	at.Sam = {SAM_STEP[1], SAM_STEP[2], 22, 10, f = "scared"}
	stage(K, "st", {at = at})
end, function(K, S_)
	for i, n in ipairs(ALL5) do armTo(S_, 0.2 + i * 0.38, n, 88, 0.45) end   -- one arm after another locks like a street sign
end, "nc_grey", {
	close("OK2", 25),
	close("OK4", -25),
	med("OK1", 20),
	kk(ALL5, "st", {22, 6.5, 12}, {22, 4.4, 20}, 56),
})
line(5, function(K)
	local at = crowd({}, SAM_STEP[1], SAM_STEP[2], -1, {{"Hale", 5.5, 50}, {"OK1", 9, -71}, {"OK2", 9, -45}, {"OK3", 9, -19}, {"OK4", 9, 19}, {"OK5", 9, 76}})
	at.Sam = {SAM_STEP[1], SAM_STEP[2], 22, 10, f = "shocked"}
	stage(K, "st", {at = at})
end, function(K, S_)
	cue(K, S_, "Sam", 0.05, nil, "shocked")
	path(K, S_, 0.5, "Sam", {ENV.st.R(22, 25.4), ENV.st.R(SAM_STREET[1], SAM_STREET[2])}, 5.4, ENV.st.R(SAM_STEP[1], SAM_STEP[2]))
	follow(S_, 0.5, 4.5, K, {"Hale", "OK1", "OK2", "OK3", "OK4", "OK5"}, "Sam")   -- the six turn their whole bodies to keep pointing
end, "nc_grey", {
	react("Sam", 10),
	tt(kk("Sam", "st", {22, 4.0, 13.5}, {22, 5.6, 23}, 46, 0.1)),   -- front, through the gap between OK3 and OK4
	med("Sam", -30),
})
line(6, function(K)
	local at = crowd({}, SAM_STREET[1], SAM_STREET[2], -1, {{"Hale", 8, 50}, {"OK1", 8, -70}, {"OK2", 8, -42}, {"OK3", 8, -14}, {"OK4", 8, 14}, {"OK5", 8, 76}})
	at.Sam = {SAM_STREET[1], SAM_STREET[2], 22, 4, f = "determined"}
	stage(K, "st", {at = at, sun = true})
end, function(K, S_)
	cue(K, S_, "Sam", 0.3, "agree", "worried")   -- a small nod: the squint at the sun
end, "nc_grey", {
	med("Sam", 12),
	tt(kk("Sam", "st", {22, 1.8, 15}, {22, 9, 34}, 54, 0.1)),
	kk("Sam", "st", {27.0, 6.0, 13.1}, {22, 5.4, 21.2}, 38, 0.1),   -- through the gap between OK4 and Hale, slightly high
})

---------------------------------------------------------------------------------------------------------- 7-10: the Counter and the mailbox
line(7, function(K)
	local at = crowd({}, SAM_STREET[1], SAM_STREET[2], -1, {{"Hale", 8, 50}, {"OK1", 8, -70}, {"OK2", 8, -42}, {"OK3", 8, -14}, {"OK4", 8, 14}, {"OK5", 8, 76}})
	at.Sam = {SAM_STREET[1], SAM_STREET[2], C7[1], C7[2], f = "scared"}
	stage(K, "st", {at = at})
	cnNew(fp(C7[1] - 6, C7[2]), fp(C7[1] + 30, C7[2]), -38)
	mark("FM_Counter", V3(MN.O.X + C7[1], 7, MN.O.Z + C7[2]), V3(4, 14, 4))
end, function(K, S_)
	cnWalk(S_, 0.3, fp(C7[1] - 6, C7[2]), fp(C7[1], C7[2]), 3.2)
	cue(K, S_, "Sam", 0.1, "cower", "shocked")
end, "nc_grey", {
	kk("FM_Counter", "st", {27, 10.5, 17}, {C7[1], 8.5, C7[2]}, 22, 0.12),   -- over the pointers' heads
	kk("FM_Counter", "st", {C7[1] + 10, 1.5, C7[2] - 3}, {C7[1], 10.5, C7[2]}, 46),
})
line(8, function(K)
	local at = crowd({}, SAM_STREET[1], SAM_STREET[2], -1, {{"OK1", 8, -70}, {"OK2", 8, -42}, {"OK3", 8, -14}, {"OK4", 8, 14}, {"OK5", 8, 76}})
	at.Sam = {SAM_STREET[1], SAM_STREET[2], C8[1], C8[2], f = "scared"}
	stage(K, "st", {at = at})
	cnNew(fp(C8[1], C8[2]), fp(C8[1] + 30, C8[2]), -38)
	mark("FM_CFace", V3(MN.O.X + C8[1], 12, MN.O.Z + C8[2]), V3(3, 3, 3))
	mark("FM_Finger", V3(MN.O.X + C8[1] + 12.0, 10.9, MN.O.Z + C8[2] + 1), V3(3, 2.5, 3))
end, function(K, S_)
	cnRaise(S_, 0.3, 0, 1.0)         -- one arm twice as long as the other goes up
	cnTap(S_, 1.5, 6, 2.4)           -- the long finger taps the air, counting
end, "nc_grey", {
	kk("FM_CFace", "st", {C8[1] + 7, 5.2, C8[2] - 6}, {C8[1], 8.6, C8[2]}, 50, 0.1),
	kk("FM_Finger", "st", {C8[1] + 9.5, 5.0, C8[2] - 5.5}, {C8[1] + 12.4, 10.0, C8[2] + 1}, 30, 0.1),   -- the counting finger against the sky, low
	close("Sam", -25),
	tt(kk("Sam", "st", {15.8, 3.0, 25.0}, {22, 5.4, 21.2}, 36, 0.1)),   -- low from his front-right, a different angle to 8.3
})
local function mailboxScene(K, flagUp)
	local at = crowd({}, 22.6, 23.6, -1, {{"OK1", 5.2, -33}, {"OK2", 5.2, 0}, {"OK3", 5.2, 33}, {"OK4", 8.6, -17}, {"OK5", 8.6, 17}, {"Hale", 8.6, 50}})
	at.Sam = {22.6, 25.8, 22.6, 12, f = "scared"}
	at.Mom = {24.8, 25.4, 22.6, 12, f = "worried"}
	return at
end
line(9, function(K)
	local at = mailboxScene(K)
	at.Sam = {19.5, 21.5, 19.5, 10, f = "scared"}
	at.Mom = {21.4, 26.8, 19.5, 21.5, f = "worried"}   -- behind the box, where she pulls him
	for _, n in ipairs({"OK1", "OK2", "OK3", "OK4", "OK5", "Hale"}) do at[n].pt = 70; at[n][3], at[n][4] = 19.5, 21.5 end
	stage(K, "st", {at = at})
	mailbox(22.6, 23.6)
	mbApply()
	mark("FM_Mailbox", V3(MN.O.X + 22.6, 4.9, MN.O.Z + 23.6), V3(2, 2, 3.4))
end, function(K, S_)
	fx(S_, 0.2, function() K.clip("Mom", "fp_pull") end)                 -- Mom yanks Sam
	go(K, S_, 0.45, "Sam", ENV.st.R(22.6, 25.8), 9)
	for _, n in ipairs({"OK1", "OK2", "OK3", "OK4", "OK5", "Hale"}) do turn(S_, 1.0, K, n, ENV.st.R(22.6, 23.6), 0.3); armTo(S_, 1.0, n, 88, 0.3) end
	mbHit(S_, 1.5)                                                       -- all the fingers clang against the metal
	cue(K, S_, "Sam", 1.6, nil, "shocked")
end, "nc_grey", {
	kk({"Mom", "Sam"}, "st", {34, 5.8, 26.5}, {22, 5.0, 25.6}, 40),   -- side view down the street: Mom yanks Sam behind the box, her face to us
	tt(kk("FM_Mailbox", "st", {26.5, 7.0, 29.5}, {22.6, 5.0, 20.0}, 40, 0.1)),   -- high over the pointers: fingertips hit the box front, it rocks, the flag jumps
	react("Sam", -15),
})
line(10, function(K)
	local at = mailboxScene(K)
	at.Mom = {24.8, 25.4, 22.6, 12, f = "worried"}
	stage(K, "st", {at = at})
	mailbox(22.6, 23.6); MB.flag = 0; mbApply()
	cnNew(fp(C10[1], C10[2]), fp(22.6, 25.8), -38)
	mark("FM_CFace", V3(MN.O.X + C10[1], 12, MN.O.Z + C10[2]), V3(3, 3, 3))
end, function(K, S_)
	cnIdle(S_, 0.2, 5)
	cue(K, S_, "Sam", 0.2, nil, "scared")
end, "nc_grey", {
	ckey(fp(C10[1], C10[2]), FACE10, 6.5, 28, 10.5, 36),
	ckey(fp(C10[1], C10[2]), FACE10, 9, -30, 3, 44),
	tt(kk("Sam", "st", {16.0, 5.8, 23.6}, {22.6, 5.4, 25.8}, 34, 0.1, 0)),   -- Sam's face from his side, clear of the box
})

---------------------------------------------------------------------------------------------------------- 11: school yard fence
local function yardCrowd(K)
	local at = {Sam = {-1, 14, -1, 33, f = "scared"}}
	local spec = {{"Hale", -14, 34}, {"OK1", -10, 32.5}, {"OK2", -6.2, 34.5}, {"OK6", -2, 32.2, f = "suspicious"}, {"OK3", 3.2, 34.5}, {"OK4", 7.2, 32.5}, {"OK5", 11, 34.5}}
	for _, q in ipairs(spec) do at[q[1]] = {q[2], q[3], -1, 14, pt = 88, f = q.f or "angry"} end
	return at
end
line(11, function(K)
	local at = yardCrowd(K)
	at.OK6.pt = 20
	stage(K, "yd", {at = at})
	fence("yd", -22, 20, 30)
	tally("yd", 12, 21, "7")
end, function(K, S_)
	armTo(S_, 0.3, "OK6", 88, 0.6)   -- the school girl points too: seven
	turn(S_, 0.2, K, "OK6", ENV.yd.R(-1, 14), 0.4)
	cue(K, S_, "Sam", 0.9, nil, "shocked")
end, "nc_grey", {
	close("OK6", 20, {dist = 0.85}),
	kk({"OK2", "OK6", "OK3"}, "yd", {-1.5, 5.6, 2}, {-1.5, 5.0, 33}, 56),
	react("Sam", -20),
})

---------------------------------------------------------------------------------------------------------- 12-17: playground and the tube
line(12, function(K)
	stage(K, "sl", {at = {
		Sam = {-8, -3, -23, 6, f = "scared"},
		OK7 = {-25.2, 6.2, -9, -3, sit = 2.08, f = "angry", pt = 88},
		OK8 = {-21.4, 6.2, -9, -3, sit = 2.08, f = "suspicious", pt = 88}}})
	local rb = workspace.Set.SL:FindFirstChild("RideBoard", true)
	for _, d in ipairs(rb and rb:GetDescendants() or {}) do if d:IsA("BasePart") then d.Transparency = 1; d.CanQuery = false elseif d:IsA("SurfaceGui") then d.Enabled = false end end
	tally("sl", -11.5, 15.5, "9")
end, function(K, S_)
	cue(K, S_, "Sam", 0.4, "cower", "worried")
end, "nc_grey", {
	med("OK7", 25, {dist = 1.1}),
	react("Sam", 15),
	kk({"OK7", "OK8"}, "sl", {-6, 4.8, -8}, {-23.3, 4.4, 6.2}, 46),
})
local TUBE = {0, 0}   -- tube axis centre (SL / CAL local), radius 3, length 10, along x
local function tubeScene(K, o)
	local at = {Sam = {-3.6, 0, 12, 0, sit = 0.25, f = o.samFace or "worried"}}
	if o.leo then at.Leo = {o.leoX or 1.5, o.leoZ or 0.2, -3.6, 0, sit = 0.25, f = o.leoFace or "worried"} end
	stage(K, "sl", {at = at})
	tube("sl", TUBE[1], TUBE[2], 3.0, 10)
	if o.glass then shards(K) end
	if o.counter then
		local feet = V3(ENV.sl.R(16, 0).X, ENV.sl.fl, ENV.sl.R(16, 0).Z)
		cnNew(feet, V3(feet.X - 10, feet.Y, feet.Z), 40, math.rad(76))
	end
end
line(13, function(K)
	stage(K, "sl", {at = {Sam = {9, -3, 4, 0, f = "scared"}}})
	tube("sl", TUBE[1], TUBE[2], 3.0, 10)
end, function(K, S_)
	path(K, S_, 0.2, "Sam", {ENV.sl.R(7, -2.4), ENV.sl.R(4.2, 0), ENV.sl.R(-3.6, 0)}, 7.4, ENV.sl.R(9, -3))
	fx(S_, 2.1, function() local m = K.actor("Sam"); m.HumanoidRootPart.Anchored = true; K.stopWalk(m); K.place("Sam", ENV.sl.R(-3.6, 0), ENV.sl.R(12, 0)); K.noFidget("Sam"); K.sit("Sam", V3(ENV.sl.R(-3.6, 0).X, 1.15, ENV.sl.R(-3.6, 0).Z), ENV.sl.R(12, 0)); K.face("Sam", "worried", 0.1) end)
end, "nc_grey", {
	med("Sam", 35),   -- auto: follows him running to the tube
	tt(kk("Sam", "sl", {7.6, 3.0, 0.1}, {-3.6, 2.6, 0}, 40)),   -- down the tube from its open end: Sam inside, knees up
})
line(14, function(K)
	stage(K, "sl", {at = {Sam = {-3.6, 0, 12, 0, sit = 0.25, f = "worried"}, Leo = {12, -1, 5, 0, f = "worried"}}})
	tube("sl", TUBE[1], TUBE[2], 3.0, 10)
end, function(K, S_)
	path(K, S_, 0.2, "Leo", {ENV.sl.R(5.6, 0), ENV.sl.R(1.5, 0.2)}, 5.2, ENV.sl.R(12, -1))
	fx(S_, 1.9, function() local m = K.actor("Leo"); K.stopWalk(m); m.HumanoidRootPart.Anchored = true; K.place("Leo", ENV.sl.R(1.5, 0.2), ENV.sl.R(-3.6, 0)); K.noFidget("Leo"); K.sit("Leo", V3(ENV.sl.R(1.5, 0.2).X, 1.15, ENV.sl.R(1.5, 0.2).Z), ENV.sl.R(-3.6, 0)); K.face("Leo", "grin", 0.1) end)
	cue(K, S_, "Sam", 2.0, nil, "worried")
end, "nc_grey", {
	med("Leo", -30),   -- auto: follows Leo to the tube
	kk({"Sam", "Leo"}, "sl", {10.5, 3.3, 0.2}, {-3.6, 2.7, 0.1}, 44),   -- two-shot down the tube
	close("Leo", 25, {dist = 0.8}),
})
line(15, function(K)
	tubeScene(K, {leo = true, glass = true, leoFace = "worried", samFace = "worried"})
	local lp = ENV.sl.R(1.5, 0.2)
	mark("FM_Shoe", V3(lp.X - 2.2, 1.6, lp.Z), V3(1.4, 1, 1.4))
end, function(K, S_)
	cue(K, S_, "Sam", 0.9, nil, "shocked")
	cue(K, S_, "Leo", 0.5, "shy")
end, "nc_grey", {
	kk("FM_Shoe", "sl", {-2.6, 1.8, -2.2}, {-0.5, 0.9, 0.2}, 34, 0.1),   -- low between Sam and Leo, looking at the soles: green glass
	react("Sam", -18),
})
line(16, function(K)
	tubeScene(K, {leo = true, glass = true, samFace = "angry", leoFace = "uhoh"})
end, function(K, S_)
	cue(K, S_, "Sam", 0.1, nil, "angry")
	cue(K, S_, "Leo", 2.2, "cower", "shocked")
end, "nc_grey", {
	close("Sam", 18, {dist = 0.8}),
	close("Leo", -20, {dist = 0.8}),
	med("Leo", 45),   -- Leo pale, a new angle
	med("Sam", -40),
})
line(17, function(K)
	tubeScene(K, {leo = true, leoZ = 1.8, glass = true, counter = true, samFace = "scared", leoFace = "scared"})
	local f = V3(ENV.sl.R(16, 0).X, ENV.sl.fl, ENV.sl.R(16, 0).Z)
	mark("FM_CFace", V3(f.X - 10.7, f.Y + 3.2, f.Z), V3(3, 3, 3))
end, function(K, S_)
	cue(K, S_, "Sam", 0.15, "cower", "scared")
	cue(K, S_, "Leo", 0.15, "cower", "scared")
	cnIdle(S_, 0.1, 4)
end, "nc_grey", {
	key("FM_CFace", V3(ENV.sl.R(16, 0).X - 3.0, ENV.sl.fl + 3.0, ENV.sl.R(16, 0).Z - 6.8), V3(ENV.sl.R(16, 0).X - 10.7, ENV.sl.fl + 2.8, ENV.sl.R(16, 0).Z), 40, 0.1),   -- measured: his head is at feet-10.7, face pointing +x (hat toward the tube)   -- the Counter's head in the tube mouth, from the side clear of Sam and Leo
	react("Sam", -15),
})

---------------------------------------------------------------------------------------------------------- 18-21: the square
local ROW9 = {{"OK1", -12, 5.5}, {"OK2", -8.5, 5.5}, {"OK3", -5, 5.5}, {"Hale", -1.5, 5.5}, {"OK4", 2, 5.5}, {"OK5", 5.5, 5.5}, {"OK6", 9, 5.5}, {"OK7", -3.25, 9}, {"OK8", 0.25, 9}}
local SAMA, LEOA = {3, -2.5}, {-7, -3.2}
local function rowAt(at, tx, tz, pt)   -- the nine neighbours in two rows, all aimed at (tx, tz)
	for _, q in ipairs(ROW9) do at[q[1]] = {q[2], q[3], tx, tz, pt = pt or 88, f = "angry"} end
	return at
end
local function square(K, at, names)
	stage(K, "sq", {at = at})
	CAL.clock("5:58")
	if names then namesBoard(-3, 13, names) end
end
line(18, function(K)
	local at = rowAt({Sam = {9, -9, 0, -9, sit = 0.25, f = "scared"}, Leo = {11.4, -9, 0, -9, sit = 0.25, f = "worried"}}, -1, -4, 70)
	square(K, at, "SAM  9\nLEO  0")
	tube("sq", 11, -9, 3.0, 10)
end, function(K, S_)
	fx(S_, 0.2, function() stand(K, "Sam"); K.face("Sam", "scared", 0.1) end)
	go(K, S_, 0.4, "Sam", ENV.sq.R(-1, -4.2), 9)
	fx(S_, 1.0, function() stand(K, "Leo") end)
	go(K, S_, 1.2, "Leo", ENV.sq.R(5, -6), 6)
	cue(K, S_, "Sam", 2.4, nil, "angry")
end, "tf_sunset", {
	kk({"Sam", "Leo"}, "sq", {18, 5.2, -20}, {7, 7.2, -6}, 50),
	react("Sam", 15),
})
line(19, function(K)
	local at = rowAt({Sam = {SAMA[1], SAMA[2], LEOA[1], LEOA[2], f = "angry", pt = 12}, Leo = {LEOA[1], LEOA[2], SAMA[1], SAMA[2], f = "shocked"}}, SAMA[1], SAMA[2])
	square(K, at, "SAM  9\nLEO  0")
end, function(K, S_)
	armTo(S_, 0.2, "Sam", 88, 0.6)   -- Sam points and his arm locks
	cue(K, S_, "Leo", 0.9, nil, "shocked")
end, "tf_sunset", {
	close("Sam", 28, {dist = 0.85}),
	kk({"Sam", "Leo"}, "sq", {14.0, 6.4, 0.5}, {-5, 4.4, -3.2}, 46),   -- over Sam's shoulder along the locked arm to Leo
	react("Leo", -12),
})
line(20, function(K)
	local at = rowAt({Sam = {SAMA[1], SAMA[2], LEOA[1], LEOA[2], f = "worried", pt = 88}, Leo = {LEOA[1], LEOA[2], SAMA[1], SAMA[2], f = "scared"}}, SAMA[1], SAMA[2])
	square(K, at, "SAM  9\nLEO  0")
end, function(K, S_)
	for i, q in ipairs(ROW9) do turn(S_, 0.3 + i * 0.12, K, q[1], ENV.sq.R(LEOA[1], LEOA[2]), 0.6) end   -- one by one the fingers swing away from Sam onto Leo
	cue(K, S_, "Leo", 1.4, "cower", "scared")
end, "tf_sunset", {
	kk({"Hale", "OK3", "OK4", "OK2"}, "sq", {-3, 7.8, -19}, {-3, 4.6, 4}, 62),
	close("Leo", -18, {dist = 0.8}),
	med("Sam", -30),
})
line(21, function(K)
	local at = rowAt({Sam = {SAMA[1], SAMA[2], LEOA[1], LEOA[2], f = "shocked", pt = 88}, Leo = {LEOA[1], LEOA[2], SAMA[1], SAMA[2], f = "scared"}}, LEOA[1], LEOA[2])
	at.OK7[1], at.OK8[1], at.OK3[1], at.Hale[1] = -9, 4, -6.5, 0.5   -- keep the sight line to the board clear
	square(K, at, "SAM  0\nLEO 10")
end, function(K, S_)
	cue(K, S_, "Sam", 0.9, nil, "shocked")
end, "tf_sunset", {
	kk("FM_Names", "sq", {-3, 10.5, -4}, {-3, 5.0, 13}, 36, 0.1),   -- the LEO 10 board, high over the pointers' heads
	react("Sam", 12),
})

---------------------------------------------------------------------------------------------------------- 22-25: the Counter walks in
local CQ0, CQ1 = {17.5, -5.5}, {13, -5.5}   -- he starts close to his mark so he is in frame from the first beat
line(22, function(K)
	local at = rowAt({Sam = {SAMA[1], SAMA[2], LEOA[1], LEOA[2], f = "scared", pt = 88}, Leo = {LEOA[1], LEOA[2], CQ1[1], CQ1[2], f = "scared"}}, LEOA[1], LEOA[2])
	square(K, at, "SAM  0\nLEO 10")
	cnNew(fps(CQ0[1], CQ0[2]), fps(CQ1[1] - 20, CQ1[2]), -38)
	mark("FM_CFace", V3(MN.O.X + CQ1[1], 12.3, MN.O.Z + CQ1[2]), V3(3, 3, 3))
end, function(K, S_)
	cnWalk(S_, 0.3, fps(CQ0[1], CQ0[2]), fps(CQ1[1], CQ1[2]), 3.0)
	cnRaise(S_, 2.2, 0, 1.0)   -- reaching out the long arm toward Leo (tip stays 7 studs from him)
end, "tf_sunset", {
	kk("FM_CFace", "sq", {CQ1[1] - 10.5, 6.4, CQ1[2] - 4}, {CQ1[1] + 2, 8.6, CQ1[2]}, 46, 0.1),   -- waist-up and the head, walking toward us
	kk("FM_CFace", "sq", {CQ1[1] - 6, 3.0, CQ1[2] - 8}, {CQ1[1] - 0.5, 7.8, CQ1[2]}, 46, 0.1),   -- low, the reaching arm looming
})
line(23, function(K)
	local at = rowAt({Sam = {SAMA[1], SAMA[2], LEOA[1], LEOA[2], f = "scared", pt = 88}, Leo = {LEOA[1], LEOA[2], SAMA[1], SAMA[2], f = "scared"}}, LEOA[1], LEOA[2])
	square(K, at, "SAM  0\nLEO 10")
	armL(K, "Sam", 70, 40)
end, function(K, S_)
	cue(K, S_, "Sam", 0.1, nil, "scared")
	fx(S_, 0.5, function() K.face("Sam", "grimace", 0.1) end)
end, "tf_sunset", {
	kk("Sam", "sq", {2.0, 5.0, -12.5}, {2.0, 4.4, -2.5}, 50, 0.1),   -- side on: the pointing arm and the hand tugging at the elbow
	react("Sam", 20),
})
line(24, function(K)
	local at = rowAt({Sam = {SAMA[1], SAMA[2], LEOA[1], LEOA[2], f = "sad", pt = 88}, Leo = {LEOA[1], LEOA[2], SAMA[1], SAMA[2], f = "cry"}}, LEOA[1], LEOA[2])
	square(K, at, "SAM  0\nLEO 10")
end, function(K, S_)
	cue(K, S_, "Leo", 0.2, "sad", "cry", "headdown")
end, "tf_sunset", {
	close("Leo", -22, {dist = 0.8}),
	med("Leo", 35),   -- tilted up: shoes at the bottom, face above
	react("Leo", 14),
})
line(25, function(K)
	local at = rowAt({Sam = {SAMA[1], SAMA[2], SAMA[1] - 6, SAMA[2], f = "determined", pt = 88, pose = "headdown"}, Leo = {LEOA[1], LEOA[2], SAMA[1], SAMA[2], f = "cry"}}, SAMA[1], SAMA[2])
	square(K, at, "SAM  0\nLEO 10")
	mark("FM_SamFeet", V3(MN.O.X + 1, 2.0, MN.O.Z - 2.5), V3(3, 1.4, 2))
end, function(K, S_)
	cue(K, S_, "Sam", 1.4, nil, "determined", "none")
	go(K, S_, 1.7, "Sam", ENV.sq.R(-1, -2.4), 4)
end, "tf_sunset", {
	react("Sam", 20),
	kk("FM_SamFeet", "sq", {1.0, 2.4, -9.0}, {1.0, 3.6, -2.4}, 40, 0.1),   -- low side: his feet step
})

---------------------------------------------------------------------------------------------------------- 26-28: Sam steps in front
local SAMC, LEOC = {-6.8, -1.0}, {-7, -3.4}
local CQ28 = {12, -3.8}
local function ring9(K, o)   -- nine fingers round Sam: three near (touch the chest), six behind them
	local at = crowd({}, SAMC[1], SAMC[2], 1, {{"Hale", 3.6, 0}, {"OK1", 3.6, 55}, {"OK2", 3.6, -55}, {"OK3", 7, -14}, {"OK4", 7, 14}, {"OK5", 7, -42}, {"OK6", 7, 42}, {"OK7", 7, -70}, {"OK8", 7, 70}})
	at.Sam = {SAMC[1], SAMC[2], SAMC[1], 30, f = o.samFace or "determined", pt = -80}
	at.Leo = {LEOC[1], LEOC[2], SAMC[1], 30, f = "cry"}
	square(K, at, o.names or "SAM  9\nLEO  1")
	if o.counter then
		cnNew(fps(CQ28[1], CQ28[2]), fps(SAMC[1], SAMC[2]), -38)
		mark("FM_CFace", V3(MN.O.X + CQ28[1], 12.3, MN.O.Z + CQ28[2]), V3(3, 3, 3))
	end
end
line(26, function(K)
	local at = rowAt({Sam = {-1, -2.4, LEOA[1], LEOA[2], f = "determined", pt = 88}, Leo = {LEOA[1], LEOA[2], -1, -2.4, f = "cry"}}, LEOA[1], LEOA[2])
	square(K, at, "SAM  0\nLEO 10")
end, function(K, S_)
	go(K, S_, 0.2, "Sam", ENV.sq.R(SAMC[1], SAMC[2]), 5)
	armTo(S_, 0.5, "Sam", -80, 1.4)   -- the arm swings out behind him, toward Leo
	turn(S_, 1.3, K, "Sam", ENV.sq.R(SAMC[1], 30), 0.5)
end, "tf_sunset", {
	med("Sam", 25),   -- auto: follows him as he walks in front of Leo
	kk({"Sam", "Leo"}, "sq", {-6.9, 5.0, -9.0}, {-6.9, 4.4, -1.5}, 46),
})
line(27, function(K)
	ring9(K, {})
	mailbox(-11.5, -6.5); mbApply()
end, function(K, S_)
	for _, n in ipairs({"Hale", "OK1", "OK2", "OK3", "OK4", "OK5", "OK6", "OK7", "OK8"}) do pointed[n].ang = 60; armTo(S_, 0.25, n, 88, 0.25) end
	fx(S_, 0.5, function() K.clip("Sam", "fp_startle") end)   -- same angle as L9, Sam jolts
	mbHit(S_, 0.5)
end, "tf_sunset", {
	kk({"Sam", "OK1", "OK2", "Hale"}, "sq", {5.5, 6.4, -2.5}, {-6.8, 4.4, 0.2}, 46, 0.1),   -- the L9 side angle: arms hit Sam's chest, he jolts
	react("Sam", 18),
})
line(28, function(K)
	ring9(K, {counter = true, samFace = "determined"})
end, function(K, S_)
	cnIdle(S_, 0.1, 5)
	cue(K, S_, "Sam", 2.4, "disagree", "determined")   -- "I'm not moving"
end, "tf_sunset", {
	ckey(fps(CQ28[1], CQ28[2]), V3(-1, 0, 0.1), 7.5, 25, 10.8, 36, 9.5),
	react("Sam", 18),
	kk("Sam", "sq", {-5.5, 9.0, -9}, {-6.8, 4.6, -0.5}, 42, 0.1),   -- high over Leo: Sam alone against the ring
	med("Sam", 95),
	close("Sam", -95, {dist = 0.9}),
})

---------------------------------------------------------------------------------------------------------- 29-33: the neighbours take the fingers
local function bunch(at, c, spec, s)   -- spec names the takers' pointers around centre c
	for _, q in ipairs(spec) do
		local x, z = ap(c[1], c[2], 3.6, q[2], s or 1)
		at[q[1]] = {x, z, c[1], c[2], pt = 88, f = "angry"}
	end
end
local MOMP = {-6.8, 1.3}
local FOUR = {{"OK1", -84}, {"OK2", -28}, {"OK3", 28}, {"OK4", 84}}
line(29, function(K)
	local at = {Sam = {SAMC[1], -1.2, SAMC[1], 30, f = "determined", pt = -80}, Leo = {LEOC[1], LEOC[2], SAMC[1], 30, f = "cry"}, Mom = {-22, -4.5, MOMP[1], MOMP[2], f = "angry"}}
	bunch(at, MOMP, FOUR)
	for _, n in ipairs({"OK1", "OK2", "OK3", "OK4"}) do at[n][3], at[n][4] = SAMC[1], -1.2 end
	for i, n in ipairs({"Hale", "OK5", "OK6", "OK7", "OK8"}) do at[n] = {-14 + (i - 1) * 3.6, 8, SAMC[1], -1.2, pt = 88, f = "angry"} end
	square(K, at, "SAM  9\nLEO  1")
end, function(K, S_)
	path(K, S_, 0.1, "Mom", {ENV.sq.R(-12, -2), ENV.sq.R(MOMP[1], MOMP[2])}, 9.5, ENV.sq.R(-22, -4.5))   -- Mom runs in
	for _, q in ipairs(FOUR) do turn(S_, 1.9, K, q[1], ENV.sq.R(MOMP[1], MOMP[2]), 0.4) end                 -- four fingers hit her instead
end, "tf_sunset", {
	med("Mom", -30),   -- auto: follows Mom running in
	tt(kk({"Mom", "OK2", "OK3"}, "sq", {-1.5, 4.8, -6}, {-6.8, 4.2, 2.0}, 54, 0.1)),   -- high behind the four, over the row: their arms reach Mom
	close("Mom", 24, {dist = 0.85}),
})
line(30, function(K)
	local at = {Sam = {SAMC[1], -1.2, SAMC[1], 30, f = "determined", pt = -80}, Leo = {LEOC[1], LEOC[2], SAMC[1], 30, f = "cry"}, Mom = {MOMP[1], MOMP[2], MOMP[1], 30, f = "angry"}, Hale = {-14, 6, -1, 0.4, f = "sad"}}
	bunch(at, MOMP, FOUR)
	local hx, hz = 1.5, 0.4
	bunch(at, {hx, hz}, {{"OK5", -30}, {"OK7", 30}})
	at.OK5[3], at.OK5[4], at.OK7[3], at.OK7[4] = SAMC[1], -1.2, SAMC[1], -1.2
	at.OK6 = {-12, 8, SAMC[1], -1.2, pt = 88, f = "angry"}; at.OK8 = {-7.5, 8, SAMC[1], -1.2, pt = 88, f = "angry"}
	square(K, at, "SAM  5\nLEO  1")
end, function(K, S_)
	go(K, S_, 0.2, "Hale", ENV.sq.R(1.5, 0.4), 2.6)   -- she walks over, slow
	cue(K, S_, "Hale", 0.1, nil, "sad")
	turn(S_, 3.5, K, "OK5", ENV.sq.R(1.5, 0.4), 0.4); turn(S_, 3.5, K, "OK7", ENV.sq.R(1.5, 0.4), 0.4)   -- and takes two
end, "tf_sunset", {
	med("Hale", -25),   -- auto: follows Hale walking over
	close("Hale", 22, {dist = 0.85}),
	med("Hale", 40),   -- auto: Hale takes two
})
line(31, function(K)
	local at = {Sam = {SAMC[1], -1.2, SAMC[1], 30, f = "determined", pt = -80}, Leo = {LEOC[1], LEOC[2], SAMC[1], 30, f = "cry"}, Mom = {MOMP[1], MOMP[2], MOMP[1], 30, f = "angry"},
		OK6 = {-13.5, 0.4, -13.5, 30, f = "stare"}, OK7 = {9, 0.4, 9, 30, f = "stare"}}
	bunch(at, MOMP, FOUR)
	bunch(at, {-13.5, 0.4}, {{"OK8", 0}})
	bunch(at, {9, 0.4}, {{"OK5", -30}, {"OK9", 30}})
	for _, n in ipairs({"OK8", "OK5", "OK9"}) do at[n][3], at[n][4] = SAMC[1], -1.2 end
	square(K, at, "SAM  4\nLEO  1")
end, function(K, S_)
	turn(S_, 0.4, K, "OK8", ENV.sq.R(-13.5, 0.4), 0.5)                                    -- the girl takes one
	turn(S_, 1.5, K, "OK5", ENV.sq.R(9, 0.4), 0.5); turn(S_, 1.5, K, "OK9", ENV.sq.R(9, 0.4), 0.5)   -- the dad takes two
end, "tf_sunset", {
	close("OK6", 20, {dist = 0.85}),
	close("OK7", -20, {dist = 0.85}),
	kk("FM_Names", "sq", {-3, 11.5, -4}, {-3, 4.9, 13}, 36, 0.1),   -- the board "4", high over the heads
})
line(32, function(K)
	local at = {Sam = {SAMC[1], -1.2, SAMC[1] + 8, -3, f = "determined", pt = -80}, Leo = {LEOC[1], LEOC[2], SAMC[1] + 8, -3, f = "scared"}, Mom = {MOMP[1], MOMP[2], MOMP[1], 30, f = "angry"}}
	bunch(at, MOMP, FOUR)
	square(K, at, "SAM  4\nLEO  1")
	cnNew(fps(CQ28[1], CQ28[2]), fps(SAMC[1], SAMC[2]), 0)
	mark("FM_CFace", V3(MN.O.X + CQ28[1], 12.3, MN.O.Z + CQ28[2]), V3(3, 3, 3))
end, function(K, S_)
	cnTap(S_, 0.3, 14, 1.8)    -- counting every one of us: the finger shakes
	cnTap(S_, 2.4, 20, 1.8)
end, "tf_sunset", {
	ckey(fps(CQ28[1], CQ28[2]), V3(-1, 0, 0.1), 7, 30, 10.8, 36, 9.8),
	med("Sam", -30),
})
local GROUP = {{"OK1", -7.2}, {"Hale", -4.8}, {"Mom", -2.4}, {"Sam", 0}, {"Leo", 2.4}, {"OK2", 4.8}, {"OK3", 7.2}}
line(33, function(K)
	local at = {Sam = {-1.5, -2, -1.5, 30, f = "determined", pt = 88}, Leo = {-5, -4, -1.5, 30, f = "sad"}, Mom = {-9.5, -5.5, -5, 30, f = "worried"}}
	local spec = {{"Hale", 3.6, 0}, {"OK1", 3.6, 55}, {"OK2", 3.6, -55}, {"OK3", 7, -14}, {"OK4", 7, 14}, {"OK5", 7, -42}, {"OK6", 7, 42}, {"OK7", 7, -70}, {"OK8", 7, 70}}
	crowd(at, -1.5, -2, 1, spec)
	square(K, at, "SAM  0\nLEO  0")
end, function(K, S_)
	local list = {"Sam", "Hale", "OK1", "OK2", "OK3", "OK4", "OK5", "OK6", "OK7", "OK8"}
	dropArms(S_, 1.0, K, list, 0.8)   -- the sun goes down and all the arms fall
	cue(K, S_, "Leo", 2.2, nil, "sad")
end, "tf_dusk", {
	kk({"Mom", "Hale", "OK1", "OK2", "Sam", "Leo"}, "sq", {-3, 9.0, -22.5}, {-3, 4.4, 1}, 62),
	close("Leo", 25),   -- Leo face-on, three-quarter
	med("Mom", 25),
})

---------------------------------------------------------------------------------------------------------- 34: the cat, then the square
line(34, function(K)
	local at = {}
	for _, q in ipairs(GROUP) do at[q[1]] = {q[2], -4, q[2], 30, f = (q[1] == "Sam" or q[1] == "Leo") and "grin" or "neutral"} end
	at.OK3.pt = 4
	stage(K, "sq", {at = at}); CAL.clock("6:00")
	catNew(); CAT.base = CFrame.lookAt(fps(GH[1] - 0.5, 25.4), fps(GH[1], 18)); catApply()
	mark("FM_GH", V3(MN.O.X + GH[1], 4.2, MN.O.Z + GH[2] - 3), V3(12, 6, 1))
end, function(K, S_)
	catWalk(S_, 0.6, fps(GH[1] - 0.5, 25.4), fps(GH[1] + 1.2, 19), 3.2)
	local t2 = bt(S_, 2, 3.0)
	armTo(S_, t2 + 0.7, "OK3", 40, 0.35)    -- one person half-raises an arm
	armTo(S_, t2 + 1.2, "OK3", 4, 0.35)     -- and lowers it
end, "tf_dusk", {
	kk("FM_GH", "sq", {8.9, 3.4, 11.5}, {9.0, 2.2, 22}, 42, 0.1),   -- the cat with the pot onto the ball, centred in the strip
	kk({"OK1", "Hale", "Mom", "Sam", "Leo", "OK2", "OK3"}, "sq", {0, 5.6, 20}, {0, 4.2, -4}, 66, 0.08),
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
