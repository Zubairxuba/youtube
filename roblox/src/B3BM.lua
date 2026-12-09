-- B3BM: motion for Keep Pedaling (set B3B). CLIENT ONLY. A pure function of story time (stills and retakes match).
-- Story data: projects/keep-pedaling/Part.lua. Rigs and the clock come from B3A. Everything is placed with A3.put / A3.flush (BulkMoveTo).
local RS = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local A3 = require(RS:WaitForChild("B3A"))
local P = require(RS:WaitForChild("B3B"))
local L3 = require(RS:WaitForChild("B3P"))
local T = require(RS:WaitForChild("Timeline"))
local V3, CF, rad, sin, cos, pi = Vector3.new, CFrame.new, math.rad, math.sin, math.cos, math.pi
local function ang(x, y, z) return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0)) end
local GONE = V3(0, -4000, 0)
local B = {t = 0, F = {}}
local story, root, act
local put = A3.put
local function hide(p) put(p, CF(GONE)) end
local function smooth(u) return u * u * (3 - 2 * u) end

-- value of field f at time t: numbers blend linearly between keys, strings hold until the next key
local function at(keys, t, f)
	local a, b, u = A3.span(keys, t)
	local x, y = a[f], b[f]
	if type(x) == "number" then return x + (y - x) * u end
	return x
end

---------------------------------------------------------------- ride phase: studs the wheels have rolled, a pure function of t
local PH = {}
local function buildPhase()
	local dt, acc = 1 / 60, 0
	PH[0] = 0
	for i = 1, math.ceil((T.END + 14) / dt) do
		acc += math.max(0, at(story.spd, (i - 0.5) * dt, "v")) * dt
		PH[i] = acc
	end
end
local function phaseAt(t)
	local x = math.clamp(t, 0, T.END + 13) * 60
	local i = math.floor(x)
	return PH[i] + ((PH[i + 1] or PH[i]) - PH[i]) * (x - i)
end

---------------------------------------------------------------- two-bone limb solved from the rig (shoulder/hip, elbow/knee, wrist/ankle)
local Z = V3(0, 0, 1)
local function basis(x, z) return CFrame.fromMatrix(V3(), x, z:Cross(x), z) end
local function limb(world, js, je, jw, tgt, pole, footRot)
	local base = world[js[2]] * js[4]
	local S = base.Position
	local a1s, a1e, a1w = js[5]:Inverse(), je[5]:Inverse(), jw[5]:Inverse()
	local v1 = je[4].Position - a1s.Position; v1 = V3(v1.X, v1.Y, 0)
	local v2 = jw[4].Position - a1e.Position; v2 = V3(v2.X, v2.Y, 0)
	local L1, L2 = v1.Magnitude, v2.Magnitude
	local d = tgt - S
	local dist = math.clamp(d.Magnitude, 0.1, L1 + L2 - 0.03)
	local dir = d.Magnitude > 1e-4 and d.Unit or V3(0, -1, 0)
	local along = (dist * dist + L1 * L1 - L2 * L2) / (2 * dist)
	local h = math.sqrt(math.max(L1 * L1 - along * along, 0))
	local perp = pole - dir * dir:Dot(pole)
	perp = perp.Magnitude > 1e-4 and perp.Unit or dir:Cross(V3(1, 0, 0)).Unit
	local E = S + dir * along + perp * h
	local W = S + dir * dist
	local dirU, dirL = (E - S).Unit, (W - E).Unit
	local n = dirU:Cross(dirL)
	n = n.Magnitude > 1e-3 and n.Unit or dirU:Cross(perp).Unit
	local Ru = basis(dirU, n) * basis(v1.Unit, Z):Inverse()
	local Rl = basis(dirL, n) * basis(v2.Unit, Z):Inverse()
	local up = base * (base.Rotation:Inverse() * Ru * a1s.Rotation) * js[5]
	world[js[3]] = up; put(js[3], up)
	local b2 = up * je[4]
	local lo = b2 * (b2.Rotation:Inverse() * Rl * a1e.Rotation) * je[5]
	world[je[3]] = lo; put(je[3], lo)
	local b3 = lo * jw[4]
	local hand = b3 * (footRot and (b3.Rotation:Inverse() * footRot * a1w.Rotation) or CF()) * jw[5]
	world[jw[3]] = hand; put(jw[3], hand)
	return W
end

---------------------------------------------------------------- faces: every one drawn once, then only moved
local faces = {}
local function addFaces(name, head, moods)
	local f = {head = head, plates = {}}
	for mood in pairs(moods) do f.plates[mood] = P.face(head, mood) end
	faces[name] = f
end
local function showFace(name, headCF, mood, t, phase)
	local f = faces[name]
	local seen = headCF.LookVector:Dot((workspace.CurrentCamera.CFrame.Position - headCF.Position).Unit)
	f.seen = seen > (f.seen and 0.45 or 0.52)
	for m, rec in pairs(f.plates) do
		if m == mood and f.seen then
			put(rec.plate, headCF * rec.offset)
		else
			put(rec.plate, headCF * CF(0, 0, 0.02) * rec.offset.Rotation) -- waits inside the head, already drawn
		end
	end
end

---------------------------------------------------------------- state shared inside a frame
local S = {}
local bikes, byName = {}, {}
local camPos = V3()
local REF = P.ROW0 - P.Z0
local BBv = P.BB
local PEDAL = {[1] = V3(0.55, 1.5 + 0.318, -0.2 + 0.318), [-1] = V3(-0.55, 1.5 - 0.318, -0.2 - 0.318)} -- rest pedals; 1 = left
local HEROES = {Sam = true, Dad = true, Juno = true, Baker = true}

local function kv(bk, n) -- an actor's key field at this frame
	local a, b, u = bk.a, bk.b, bk.u
	local x, y = a[n], b[n]
	if type(x) == "number" then return x + (y - x) * u end
	return x
end

local function bikeFrame(bk, t)
	local du, dx, roll, drop = 0, 0, 0, 0
	if bk.keys then
		bk.a, bk.b, bk.u = A3.span(bk.keys, t)
		du, dx, roll, drop = kv(bk, "du") or 0, kv(bk, "dx") or 0, kv(bk, "roll") or 0, kv(bk, "drop") or 0
	end
	local F = P.frame(S.Uf + bk.d + du, bk.x0 + dx)
	if roll ~= 0 then F = F * CFrame.Angles(0, 0, rad(roll)) end
	if drop ~= 0 then F += V3(0, drop, 0) end
	return F
end

---------------------------------------------------------------- hand and foot targets (world points)
local function target(name, side, bk, F, world, J)
	local UT, head = world[J[2][3]], world[J[3][3]]
	if name == "bar" then return F * V3(side * 1.1, 3.47, 1.25)
	elseif name == "hush" then return head * V3(side * 0.1, -0.75, -1.05)
	elseif name == "box" then return UT * V3(side * 0.9, -0.3, -1.4)
	elseif name == "boxUp" then return UT * V3(side * 0.8, 1.9, -0.9)
	elseif name == "throwBack" then return UT * V3(side * 0.9, 1.9, 0.7)
	elseif name == "throwOut" then return UT * V3(side * 0.9, 0.9, 2.4)
	elseif name == "duck" then return head * V3(side * 0.7, 0.3, -0.5)
	elseif name == "bellHold" then return UT * V3(side * 0.5, 0.9, -1.8)
	elseif name == "bell" then return S.bellAt + V3(0, 0.1, 0)
	elseif name == "junoGrip" then return B.F.Juno * V3(1.1, 3.47, 1.25)
	elseif name == "side" then return UT * V3(side * 1.6, -1.0, -0.2)
	end
	error("B3BM: no target " .. tostring(name))
end

local function pedalAnkle(side, th)
	local d = PEDAL[side] - BBv
	local c, s = cos(th), sin(th)
	local p = BBv + V3(d.X, d.Y * c - d.Z * s, d.Y * s + d.Z * c)
	return p + V3(0, 0.3, 0.05)
end

---------------------------------------------------------------- a bike with its rider
local function mkBike(m)
	local home = m:GetAttribute("Home")
	local rm
	for _, c in ipairs(m:GetChildren()) do if c:IsA("Model") and c:FindFirstChild("HumanoidRootPart") then rm = c end end
	assert(home and rm, "B3BM: bike without Home or rider: " .. m.Name)
	local bk = {m = m, home = home, name = rm.Name, hero = HEROES[rm.Name], bits = {}, rbits = {}}
	bk.u0 = home.Position.Z - P.O.Z - P.Z0
	bk.x0 = home.Position.X - P.O.X
	bk.d = bk.u0 - REF
	bk.ph = (#bikes * 1.7) % (2 * pi)
	bk.keys = story.actors[rm.Name]
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored = true; d.CanQuery = false
			local rel = home:ToObjectSpace(d.CFrame)
			if d:IsDescendantOf(rm) then
				bk.rbits[#bk.rbits + 1] = {d, rel}
			else
				local k = d:GetAttribute("K")
				local bit = {d, rel, k}
				if k == "wR" or k == "wF" then
					local ax = CF(0, 1.5, k == "wR" and -2.2 or 2.2)
					bit[4] = ax; bit[2] = ax:ToObjectSpace(rel)
				elseif k == "crank" then
					bit[4] = CF(BBv); bit[2] = CF(BBv):ToObjectSpace(rel)
				end
				bk.bits[#bk.bits + 1] = bit
			end
		end
	end
	if bk.hero then
		local ch = rm:FindFirstChild("ClassicHead")
		local old = ch and ch:FindFirstChild("BoldPlate"); if old then old:Destroy() end
	end
	bk.rig = A3.add(rm)
	bk.rootRel = home:ToObjectSpace(rm.HumanoidRootPart.CFrame)
	bk.rm = rm
	bk.J = {}
	for _, j in ipairs(bk.rig.joints) do bk.J[#bk.J + 1] = j end
	if bk.hero then
		for _, x in ipairs(bk.rig.extras) do if x[1] == rm.ClassicHead then bk.rig.classic = x[3] end end
		assert(bk.rig.classic, "B3BM: no classic head on " .. rm.Name)
		local moods = {}
		for _, k in ipairs(bk.keys) do moods[k.mood] = true end
		addFaces(rm.Name, rm.ClassicHead, moods)
	end
	bikes[#bikes + 1] = bk
	byName[rm.Name] = bk
	return bk
end

local function stepBike(bk, t)
	local F = bikeFrame(bk, t)
	B.F[bk.name] = F
	local gone = bk.keys and kv(bk, "gone") == 1
	if gone then
		if not bk.hidden then
			bk.hidden = true
			for _, b in ipairs(bk.bits) do hide(b[1]) end
			for _, b in ipairs(bk.rbits) do hide(b[1]) end
			if faces[bk.name] then for _, rec in pairs(faces[bk.name].plates) do hide(rec.plate) end end
		end
		return
	end
	bk.hidden = false
	local near = bk.hero or (F.Position - camPos).Magnitude < story.near
	local wheel, th
	if near then
		wheel = S.ph / 1.5
		th = (bk.freeze and phaseAt(math.min(t, bk.freeze)) or S.ph) / 3 + bk.ph
	end
	-- the bike
	for _, b in ipairs(bk.bits) do
		local k = b[3]
		if near and (k == "wR" or k == "wF") then put(b[1], F * b[4] * CFrame.Angles(wheel, 0, 0) * b[2])
		elseif near and k == "crank" then put(b[1], F * b[4] * CFrame.Angles(th, 0, 0) * b[2])
		elseif near and k == "pedal" then
			local d = b[2].Position - BBv
			local c, s = cos(th), sin(th)
			put(b[1], F * (CF(BBv + V3(d.X, d.Y * c - d.Z * s, d.Y * s + d.Z * c)) * b[2].Rotation))
		elseif b[4] then put(b[1], F * b[4] * b[2])
		else put(b[1], F * b[2]) end
	end
	-- the rider
	if not near then
		for _, b in ipairs(bk.rbits) do put(b[1], F * b[2]) end
		return
	end
	local r, J = bk.rig, bk.J
	local mass = not bk.hero and S.mass
	local f = bk.keys and function(n) return kv(bk, n) end or function(n) return mass and mass[n] end
	local rootCF = F * bk.rootRel
	local world = {[J[1][2]] = rootCF}
	put(J[1][2], rootCF)
	local function step(j, rot)
		local c = world[j[2]] * j[4] * rot * j[5]
		world[j[3]] = c; put(j[3], c)
	end
	step(J[1], CF())
	local lean = f("lean") or story.lean
	step(J[2], ang(lean + 1.5 * sin(t * 5 + bk.ph), f("twist") or 0, 0))
	step(J[3], ang(f("lookP") or 0, f("lookY") or 0, 0))
	-- arms: blend the targets named at the two keys
	for si, side in ipairs({1, -1}) do
		local fn = side == 1 and "armL" or "armR"
		local na, nb, e = "bar", "bar", 0
		if bk.keys then na, nb, e = bk.a[fn] or "bar", bk.b[fn] or "bar", smooth(bk.u)
		elseif mass then na, nb = mass[fn] or "bar", mass[fn] or "bar" end
		local tp = target(na, side, bk, F, world, J)
		if nb ~= na then tp = tp:Lerp(target(nb, side, bk, F, world, J), e) end
		local o = (side == 1) and 4 or 7
		limb(world, J[o], J[o + 1], J[o + 2], tp, F:VectorToWorldSpace(V3(side * 0.8, -0.5, -0.4)))
	end
	-- legs on the pedals (left = +x side); the foot stays flat
	local fwd = F:VectorToWorldSpace(V3(0, 0, 1))
	local flat = rootCF.Rotation
	for _, side in ipairs({1, -1}) do
		local o = (side == 1) and 10 or 13
		local ankle = F * pedalAnkle(side, th)
		limb(world, J[o], J[o + 1], J[o + 2], ankle, fwd + F:VectorToWorldSpace(V3(side * 0.15, 0.2, 0)), flat)
	end
	for _, x in ipairs(r.extras) do put(x[1], world[x[2]] * x[3]) end
	r.world = world
	if bk.hero then
		local a = bk.a
		showFace(bk.name, world[r.head] * r.classic, (bk.u < 1 and a.mood) or bk.b.mood, t, bk.ph)
	end
end

---------------------------------------------------------------- the Mouth (size s about its lower lip), its tail, road, props
local mbits, tbits, roadBits, signBits, bellBits, things, chunks, puffs = {}, {}, {}, {}, {}, {}, {}, {}
local O = CF(P.at(0, 0, P.Z0 - 8))
local MF, MFy = CF(), CF()
local function setSize(bit, size)
	if (bit.sz - size).Magnitude > 1e-3 then bit.sz = size; bit.p.Size = size end
end
local function setupMouth()
	for _, d in ipairs(act.Mouth:GetChildren()) do
		if d:IsA("BasePart") then
			local rel = O:ToObjectSpace(d.CFrame)
			local n = d.Name
			mbits[#mbits + 1] = {p = d, pos = rel.Position, rot = rel.Rotation, size = d.Size, sz = d.Size, name = n,
				kind = (n == "Lip") and "lip" or (n == "Tooth") and "tooth" or (n:sub(1, 6) == "Tongue") and "tongue" or (n == "Maw" or n == "Throat") and "cav" or "head"}
			d.Anchored = true; d.CanQuery = false
		end
	end
	for _, d in ipairs(act.Tail:GetChildren()) do
		if d:IsA("BasePart") then
			d.Anchored = true; d.CanQuery = false
			tbits[#tbits + 1] = {p = d, sp = d:GetAttribute("Sp"), dia = d:GetAttribute("Dia"), sz = d.Size}
		end
	end
end
local function mouthStep(t)
	local k = story.mouth
	local s, shut, lick, gulp, gone = at(k, t, "s"), at(k, t, "shut"), at(k, t, "lick"), at(k, t, "gulp"), at(k, t, "gone")
	local yaw = at(k, t, "yaw") + at(k, t, "sway") * sin(t * 3.3)
	local curl, eat, bulge = at(k, t, "curl"), at(k, t, "eat"), at(k, t, "bulge")
	S.um = S.Uf + at(story.gap, t, "g")
	MF = P.frame(S.um, at(story.gap, t, "x"))
	local pivot = V3(0, 22 * s, -40 * s)
	MFy = MF * CF(pivot) * ang(0, yaw, 0) * CF(-pivot)
	S.s, S.MF, S.MFy = s, MF, MFy
	local squash = (1 - 0.92 * shut) * (1 - 0.1 * gulp)
	for _, b in ipairs(mbits) do
		local pos, kind = b.pos, b.kind
		local vis = kind == "lip" and 1 or 1 - gone
		if vis <= 0.01 then
			hide(b.p)
		else
			local y = 22 + (pos.Y - 22) * squash
			local z = pos.Z
			if kind == "tongue" then
				local y0 = 22 + (pos.Y - 22) * (1 - 0.92 * math.max(shut, 0))
				y = y0 + lick * 4
				z = z + lick * (b.name == "Tongue" and 16 or 30)
			end
			local size = b.size
			if kind == "cav" then size = V3(size.X, size.Y * math.max(1 - 0.9 * shut, 0.05), size.Z) end
			setSize(b, size * s * vis)
			put(b.p, MFy * (CF(pos.X * s, y * s, z * s) * b.rot))
		end
	end
	-- the tail: control points blend from trailing to curled round the head into its own mouth
	local shift = V3(0, 22 * (s - 1), -110 * (s - 1))
	local pts = {}
	for i = 1, #P.TAIL do
		local ti = (i - 1) / (#P.TAIL - 1)
		local w = smooth(math.clamp((curl - (1 - ti) * 0.55) / 0.45, 0, 1))
		local rest = P.TAIL[i] + shift
		rest += V3(sin(t * 1.7 + i * 0.8) * 7 * ti, 0, 0) * (1 - w)
		if i == #P.TAIL then rest += V3(sin(t * 9) * 14 * at(k, t, "flick"), 0, 0) end
		pts[i] = rest:Lerp(P.TAILC[i], w)
	end
	local ext = P.ext(pts)
	S.tailTip = nil
	for _, b in ipairs(tbits) do
		local sp = b.sp + eat * 1.12
		if sp > 1.0 or gone >= 1 and eat >= 1 then
			hide(b.p)
		else
			local taper = eat > 0 and math.clamp((1 - sp) / 0.05, 0.05, 1) or 1
			local bump = bulge > 0 and (1 + 0.55 * math.exp(-((sp - bulge) / 0.045) ^ 2)) or 1
			local d = b.dia * taper * bump
			setSize(b, V3(d, d, d))
			local pos = P.spline(ext, sp)
			put(b.p, MFy * CF(pos))
			if b.sp == 1 then S.tailTip = MFy * pos end
		end
	end
	S.tailTip = S.tailTip or (MFy * pts[#pts])
	S.throat = MF * V3(0, 22 * s, 8 * s)
end

local function roadStep(t)
	local um = S.um
	for _, b in ipairs(roadBits) do
		local want = b.U >= um + 4
		if want ~= b.shown then
			b.shown = want
			put(b.p, want and b.home or b.home + GONE)
		end
	end
end

---------------------------------------------------------------- rigid props: sign (rides with Sam), bell, things thrown into the throat, falling road, the burp
local function bellStep(t)
	local sam, juno = byName.Sam, byName.Juno
	local junoBell = B.F.Juno * V3(-0.6, 3.8, 1.25)
	local samHand = sam.rig.world and sam.rig.world[sam.rig.joints[6][3]]
	local atSam = story.bellSam and t >= story.bellSam and samHand ~= nil
	local pos = atSam and (sam.rig.world[sam.rig.joints[3][2]] * V3(0.5, 0.9, -1.8)) or junoBell
	if atSam and t < story.bellSam + 0.12 then pos = junoBell:Lerp(pos, (t - story.bellSam) / 0.12) end
	S.bellAt = pos
	local shake = 0
	for _, r in ipairs(story.rings) do
		local dt = t - r
		if dt >= 0 and dt < 0.6 then shake = shake + sin(dt * 55) * (1 - dt / 0.6) * 0.5 end
	end
	local cf = CF(pos) * ang(0, 0, shake * 60) * CF(0, 0, 0)
	for _, b in ipairs(bellBits) do put(b[1], cf * b[2]) end
end

local function propsStep(t)
	local Fs = P.frame(S.Uf, 0)
	local showSign = not (t >= story.signFrom and t < story.signBack)
	for _, b in ipairs(signBits) do if showSign then put(b[1], Fs * b[2]) else hide(b[1]) end end
	-- things thrown from riders into the throat
	for i, th in ipairs(things) do
		local t0 = story.throwAt + (i - 1) * story.throwGap
		local bk = byName[th.who] or bikes[th.idx]
		local hold = story.holdFrom[th.who] or (t0 - 0.55)
		if t >= hold and t < t0 + story.throwFly then
			local F = B.F[bk.name] or bikeFrame(bk, t)
			local from = F * V3(th.side * 1.1, 4.4, -1.2)
			local p
			if t < t0 then p = from + F:VectorToWorldSpace(V3(0, 0.2 * sin(t * 9), 0))
			else
				local u = (t - t0) / story.throwFly
				p = from:Lerp(S.throat, u) + V3(0, 7 * sin(pi * u), 0)
			end
			put(th.p, CF(p) * ang(t * 260 * (th.i % 2 + 1), t * 190, 0))
			th.p.Transparency = 0
		else hide(th.p) end
	end
	-- road falling into the Mouth (and Juno's edge crumbling)
	for i, c in ipairs(chunks) do
		local ph = (t * 0.9 + i / #chunks) % 1
		local live = t < story.chunksUntil and S.s > 0
		if i <= 4 then
			local dt = t - story.edgeAt
			live = dt >= 0 and dt < 1.6
			if live then
				local F = B.F.Juno
				put(c, F * (CF(1.8 + i * 1.3, -0.4 - 14 * dt * dt * (0.6 + i * 0.2), -2.5 - i * 0.7) * ang(dt * 200 * i, dt * 120, 0)))
			end
		elseif live then
			local x = ((i * 7) % 13 - 6) * 4.5
			local start = MF * V3(x, 1.5, 10 + (i % 5) * 3)
			local p = start:Lerp(S.throat, ph * ph) + V3(0, 6 * sin(pi * ph), 0)
			put(c, CF(p) * ang(ph * 400, ph * 300, 0))
		end
		if not live then hide(c) end
	end
	-- burp
	local dt = t - story.burpAt
	for i, p in ipairs(puffs) do
		if dt >= 0 and dt < 1.4 then
			local u = dt / 1.4
			local a = i / #puffs * 2 * pi
			local r = (6 + 90 * (1 - (1 - u) ^ 2)) * (0.5 + (i % 3) * 0.3)
			local d = 10 + 34 * u
			p.Size = V3(d, d, d)
			put(p, MF * CF(sin(a) * r * 0.6, 22 * S.s * (1 - 0.85 * u) + cos(a) * r * 0.3, 14 + r))
		else hide(p) end
	end
end

---------------------------------------------------------------- run
local function step()
	local raw = A3.now()
	workspace:SetAttribute("ClockT", raw) -- DirectorCam cuts on this same value
	local t = math.max(0, raw)
	B.t = t; A3.t = t
	-- LEAD-IN WARM-UP: before Go the screen is black. Look at the opening shot so the sign and Sam's first face draw now, not on frame 1
	local cam = workspace.CurrentCamera
	local warm = story.warm and (not workspace:GetAttribute("Go") or raw < (workspace:GetAttribute("From") or 0))
	if warm then
		local pos, look, fov = story.warm()
		cam.CFrame = CFrame.lookAt(pos, look); cam.FieldOfView = fov
	end
	camPos = cam.CFrame.Position
	S.Uf = at(story.U, t, "u")
	S.ph = phaseAt(t)
	S.mass = nil
	do
		local a, b, u = A3.span(story.mass, t)
		S.mass = {armL = a.armL, armR = a.armR, lean = a.lean + (b.lean - a.lean) * u}
	end
	A3.begin()
	mouthStep(t)
	B.F.Juno = bikeFrame(byName.Juno, t)
	S.bellAt = B.F.Juno * V3(-0.6, 3.8, 1.25)
	for _, bk in ipairs(bikes) do stepBike(bk, t) end
	if warm then -- every hero face plate once in front of the lens (a first draw mid-shot shows blank)
		local i = 0
		for _, f in pairs(faces) do
			for _, rec in pairs(f.plates) do
				put(rec.plate, cam.CFrame * CF(-6 + (i % 9) * 1.5, 2.2 - math.floor(i / 9) * 2, -7) * CFrame.Angles(0, math.pi, 0))
				i += 1
			end
		end
	end
	bellStep(t)
	roadStep(t)
	propsStep(t)
	A3.flush()
	local a = 0.02
	for _, k in ipairs(story.shakes) do
		if t >= k[1] and t < k[1] + k[3] then a += k[2] * (1 - (t - k[1]) / k[3]) end
	end
	B.shake = V3(math.noise(t * 11, 1.5), math.noise(t * 11, 7.5), math.noise(t * 11, 3.5)) * a
end
function B.head(name) return A3.head(name) end
function B.mouth() return S.MF end
function B.mouthY() return S.MFy end
function B.throat() return S.throat end
function B.tailTip() return S.tailTip end
function B.bell() return S.bellAt end
function B.hand(name, side) return A3.hand(name, side) end
function B.bike(name) return B.F[name] end
function B.uf() return S.Uf end

local function warmFont()
	local g = Instance.new("ScreenGui"); g.Name = "FontWarm"; g.ResetOnSpawn = false
	local t = Instance.new("TextLabel"); t.Font = Enum.Font.LuckiestGuy; t.Text = "KEEP PEDALING"; t.Size = UDim2.fromOffset(200, 40)
	t.Position = UDim2.fromOffset(0, 0); t.BackgroundTransparency = 1; t.TextTransparency = 0.999; t.Parent = g
	g.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
	pcall(function() game:GetService("ContentProvider"):PreloadAsync({t}) end)
end

function B.start(s)
	story = s
	root = workspace:WaitForChild("Set"):WaitForChild("B3B", 30)
	assert(root, "B3BM: workspace.Set.B3B is missing (build it in Edit and call play())")
	act = root:WaitForChild("Act", 30)
	assert(act:FindFirstChild("Bell"), "B3BM: the set is not in its play state (call B3B.play() in Edit)")
	task.wait(1)
	warmFont()
	pcall(function() require(RS.BoldFace).preload() end)
	A3.setStory(s)
	for _, k in ipairs({"U", "gap", "spd", "mouth", "mass"}) do A3.prepare(s[k]); A3.snap(s[k], T.beats) end
	for _, keys in pairs(s.actors) do A3.prepare(keys); A3.snap(keys, T.beats) end
	buildPhase()
	L3.light("morning")
	Lighting:SetAttribute("Fill", s.fill)
	-- the sign and bell ride as rigid groups
	local samHome = root.Heroes.SamBike:GetAttribute("Home")
	for _, d in ipairs(act.Sign:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true; d.CanQuery = false; signBits[#signBits + 1] = {d, samHome:ToObjectSpace(d.CFrame)} end end
	local bref = CF(P.at(0, 40, 0))
	for _, d in ipairs(act.Bell:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true; d.CanQuery = false; bellBits[#bellBits + 1] = {d, bref:ToObjectSpace(d.CFrame)} end end
	for _, d in ipairs(act.Things:GetChildren()) do d.Anchored = true; d.CanQuery = false; things[#things + 1] = {p = d, i = #things + 1, side = (#things % 2 == 0) and 1 or -1} end
	for _, d in ipairs(act.Chunks:GetChildren()) do d.Anchored = true; d.CanQuery = false; chunks[#chunks + 1] = d end
	for _, d in ipairs(act.Puff:GetChildren()) do d.Anchored = true; d.CanQuery = false; puffs[#puffs + 1] = d end
	-- road pieces that the Mouth eats
	for _, g in ipairs({root.Road, root.Crumbs}) do
		for _, d in ipairs(g:GetDescendants()) do
			if d:IsA("BasePart") then
				d.Anchored = true
				local u = d:GetAttribute("U") or (g.Name == "Crumbs" and P.Z0 + 2) or nil
				if u then roadBits[#roadBits + 1] = {p = d, home = d.CFrame, U = u, shown = true} end
			end
		end
	end
	setupMouth()
	-- bikes: heroes first, then the crowd (the nearest rows throw)
	for _, n in ipairs({"SamBike", "DadBike", "JunoBike"}) do mkBike(root.Heroes[n]) end
	for _, m in ipairs(root.Crowd:GetChildren()) do mkBike(m) end
	for name, t0 in pairs(s.freeze) do byName[name].freeze = t0 end
	-- who throws: the three, then crowd riders in the first rows
	local order, k = {byName.Sam, byName.Dad, byName.Juno}, 0
	for _, bk in ipairs(bikes) do if not bk.hero and bk.d < 40 then order[#order + 1] = bk end end
	for i, th in ipairs(things) do
		local bk = order[(i - 1) % #order + 1]
		th.who = bk.name; th.idx = nil
		for j, b in ipairs(bikes) do if b == bk then th.idx = j end end
	end
	for _, d in ipairs(root:GetDescendants()) do if d:IsA("BasePart") then d.CanQuery = false end end -- keep the camera guard off the set
	-- first frame (bikes need B.F for the bell)
	S.Uf = at(story.U, 0, "u"); S.ph = 0
	for _, bk in ipairs(bikes) do B.F[bk.name] = bikeFrame(bk, 0) end
	step()
	B.ready = true
	Run:BindToRenderStep("B3BM", Enum.RenderPriority.Camera.Value, step)
	print(string.format("[B3BM] ready: %d bikes, %d road pieces, %d mouth parts, %d tail balls", #bikes, #roadBits, #mbits, #tbits))
end
return B
