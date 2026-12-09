-- B3DM: motion for Keep Dancing (set B3D). CLIENT ONLY. A pure function of story time (stills and retakes match).
-- Story data: projects/keep-dancing/Part.lua. Rigs and the clock come from B3A. Everything is placed with A3.put / A3.flush (BulkMoveTo).
local RS = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local A3 = require(RS:WaitForChild("B3A"))
local P = require(RS:WaitForChild("B3D"))
local L3 = require(RS:WaitForChild("B3P"))
local T = require(RS:WaitForChild("Timeline"))
local V3, CF, rad, sin, cos, pi = Vector3.new, CFrame.new, math.rad, math.sin, math.cos, math.pi
local function ang(x, y, z) return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0)) end
local GONE = V3(0, -4000, 0)
local B = {t = 0}
local story, root
local put = A3.put
local BH, S = 32, P.BIG
local ORIGIN = P.at(0, BH + 5.2, 0)

---------------------------------------------------------------- key lists: numbers and vectors blend, anything else holds
local function at(keys, t, f)
	local a, b, u = A3.span(keys, t)
	local x, y = a[f], b[f]
	if type(x) == "number" then return x + (y - x) * u end
	if typeof(x) == "Vector3" and typeof(y) == "Vector3" then return x:Lerp(y, u) end
	if type(x) == "function" then return x(t) end
	return x
end
local function smooth(u) return u * u * (3 - 2 * u) end

---------------------------------------------------------------- integrated clocks: yaw (deg) and music phase (beats), pure functions of t
local YAW, BEAT = {}, {}
local DT = 1 / 60
local function integrate(tab, keys, rate, setField, hold)
	local acc = 0
	tab[0] = 0
	local ki = 1
	for i = 1, math.ceil((T.END + 14) / DT) do
		local t = (i - 0.5) * DT
		while keys[ki + 1] and keys[ki + 1][1] <= t do
			ki += 1
			if setField and keys[ki][setField] ~= nil then acc = keys[ki][setField] end
		end
		local w = hold and keys[ki][rate] or at(keys, t, rate)
		acc += math.max(-4000, math.min(4000, w)) * DT
		tab[i] = acc
	end
end
local function lookup(tab, t)
	local x = math.clamp(t, 0, T.END + 13) * 60
	local i = math.floor(x)
	return tab[i] + ((tab[i + 1] or tab[i]) - tab[i]) * (x - i)
end

---------------------------------------------------------------- faces: every one drawn once, then only moved
local faces = {}
local function addFaces(name, head, moods)
	local f = {head = head, plates = {}}
	for mood in pairs(moods) do f.plates[mood] = P.face(head, mood) end
	faces[name] = f
end
local function showFace(name, headCF, mood, always)
	local f = faces[name]
	local seen = headCF.LookVector:Dot((workspace.CurrentCamera.CFrame.Position - headCF.Position).Unit)
	f.seen = always or seen > (f.seen and 0.45 or 0.52)
	for m, rec in pairs(f.plates) do
		if m == mood and f.seen then
			put(rec.plate, headCF * rec.offset)
		else
			put(rec.plate, headCF * CF(0, 0, 0.02) * rec.offset.Rotation)
		end
	end
end

---------------------------------------------------------------- the ballerina: parts made once here, solved every frame
local bal = {parts = {}}
local PORCELAIN, PINK, PINK2, TUTU, GOLD = Color3.fromRGB(252, 232, 218), Color3.fromRGB(238, 120, 156), Color3.fromRGB(255, 176, 200), Color3.fromRGB(255, 236, 244), Color3.fromRGB(244, 192, 72)
local function mk(shape, size, color, mat, mesh)
	local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false
	p.Size = size; p.Color = color; p.Material = mat or Enum.Material.SmoothPlastic; p.Name = "Bal"
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if shape == "ball" then p.Shape = Enum.PartType.Ball elseif shape == "cyl" then p.Shape = Enum.PartType.Cylinder end
	if shape == "blob" then local m = Instance.new("SpecialMesh"); m.MeshType = Enum.MeshType.Sphere; m.Parent = p end
	p.CFrame = CF(GONE); p.Parent = bal.model
	return p
end
local function newCap(d, color, mat)
	return {rod = mk("cyl", V3(1, d * S, d * S), color, mat), a = mk("ball", V3(d * S, d * S, d * S), color, mat), b = mk("ball", V3(d * S, d * S, d * S), color, mat), d = d}
end
local function capPut(c, a, b)
	local len = math.max((b - a).Magnitude, 0.05)
	c.rod.Size = V3(len, c.d * S, c.d * S)
	put(c.rod, CFrame.lookAt((a + b) / 2, b) * ang(0, 90, 0))
	put(c.a, CF(a)); put(c.b, CF(b))
end
local function newHand()
	local h = {palm = mk("blob", V3(8, 2.6, 8) * S, PORCELAIN), fingers = {}}
	for i = 1, 5 do h.fingers[i] = newCap(i == 5 and 2.2 or 1.9, PORCELAIN) end
	return h
end
local function handPut(h, cf, curl)
	local function w(x, y, z) return (cf * CF(x * S, y * S, z * S)).Position end
	put(h.palm, cf)
	for i, x in ipairs({-3, -1, 1, 3}) do
		capPut(h.fingers[i], w(x, 0, -3.6), w(x * 1.15, -curl * 2, -9.5 + curl * 3))
	end
	capPut(h.fingers[5], w(-4.2, 0, 0), w(-7, 0, -4))
end

local function buildBallerina()
	bal.model = Instance.new("Model"); bal.model.Name = "BalRT"; bal.model.Parent = workspace
	local k = P.HEAD
	bal.stand = newCap(4.8, PORCELAIN); bal.knee = newCap(5.2, PORCELAIN)
	bal.leg1, bal.leg2 = newCap(5.4, PORCELAIN), newCap(4.6, PORCELAIN)
	bal.slip1 = mk("blob", V3(5, 5, 8) * S, PINK, Enum.Material.Fabric)
	bal.slip2 = mk("blob", V3(4.4, 4.4, 7) * S, PINK, Enum.Material.Fabric)
	bal.tutu = {}
	for i = 0, 5 do
		local d = 25 - i * 2.6
		local p = mk("cyl", V3(1.5 * S, d * 2 * S, d * 2 * S), i % 2 == 0 and TUTU or PINK2, Enum.Material.Fabric)
		bal.tutu[i] = p
	end
	bal.scal = {}
	for a = 0, 345, 15 do bal.scal[#bal.scal + 1] = {mk("ball", V3(3, 3, 3) * S, a % 30 == 0 and PINK2 or TUTU, Enum.Material.Fabric), a} end
	bal.bodice = mk("blob", V3(13, 16, 10) * S, PINK, Enum.Material.Fabric)
	bal.neck = mk("blob", V3(9, 3, 9) * S, PORCELAIN)
	bal.lace = {}
	for _, y in ipairs({3, 7, 11}) do bal.lace[#bal.lace + 1] = {mk("block", V3(12, 0.5, 0.4) * S, GOLD, Enum.Material.Metal), y} end
	bal.head = mk("blob", V3(1.83, 0.87, 0.96) * k * S, PORCELAIN)
	local m = bal.head:FindFirstChildOfClass("SpecialMesh"); m.MeshType = Enum.MeshType.Head; m.Scale = V3(1.25, 1.25, 1.25)
	bal.hair = mk("blob", V3(1.3, 1.1, 0.9) * k * S, Color3.fromRGB(70, 44, 36))
	bal.bun = mk("ball", V3(0.5, 0.5, 0.5) * k * S, Color3.fromRGB(70, 44, 36))
	bal.tiara = {}
	for a = -50, 50, 25 do bal.tiara[#bal.tiara + 1] = {mk("blob", V3(0.14, 0.26, 0.08) * k * S, GOLD, Enum.Material.Metal), a} end
	bal.keyStem = newCap(1.6, GOLD, Enum.Material.Metal)
	bal.keyW = {mk("blob", V3(8, 6.5, 1.4) * S, GOLD, Enum.Material.Metal), mk("blob", V3(8, 6.5, 1.4) * S, GOLD, Enum.Material.Metal)}
	bal.keyK = mk("ball", V3(3.2, 3.2, 3.2) * S, GOLD, Enum.Material.Metal)
	bal.arm, bal.fore, bal.puff, bal.hand = {}, {}, {}, {}
	for i = 1, 2 do
		bal.arm[i], bal.fore[i] = newCap(5.2, PORCELAIN), newCap(4.6, PORCELAIN)
		bal.puff[i] = mk("ball", V3(7, 7, 7) * S, PINK, Enum.Material.Fabric)
		bal.hand[i] = newHand()
	end
	-- the head's faces: drawn once on the head part, as plates
	bal.head.CFrame = CF()
	addFaces("Ballerina", bal.head, story.balFaces)
	for _, f in pairs(faces.Ballerina.plates) do
		for _, d in ipairs(f.gui:GetDescendants()) do
			if d.Name:match("^Brow") then d.BackgroundColor3 = Color3.fromRGB(120, 70, 50) end
		end
	end
end

local GLOWC = Color3.fromRGB(226, 160, 110)
local ARM_UP = {V3(-9, 36, 4), V3(9, 36, 4)}
local function solveBallerina(t)
	local yaw = lookup(YAW, t) + at(story.bal, t, "sway") * sin(lookup(BEAT, t) * pi)
	local F0 = CF(ORIGIN) * ang(0, yaw, 0)
	bal.F0 = F0
	local function L(x, y, z) return (F0 * CF(x * S, y * S, z * S)).Position end
	local function toLocal(w) return F0:PointToObjectSpace(w) / S end
	local cr = at(story.bal, t, "crouch")
	local up = at(story.bal, t, "leg")
	local bend = at(story.bal, t, "bend")
	-- legs
	if cr > 0.5 then
		local kneeL = V3(0, 12, 0):Lerp(V3(5, 11, 7), math.min(1, cr / 6))
		capPut(bal.stand, L(0, 1, 0), L(kneeL.X, kneeL.Y, kneeL.Z))
		capPut(bal.knee, L(kneeL.X, kneeL.Y, kneeL.Z), L(0, 24 - cr, 0))
	else
		capPut(bal.stand, L(0, 1, 0), L(0, 24 - cr, 0))
		put(bal.knee.rod, CF(GONE)); put(bal.knee.a, CF(GONE)); put(bal.knee.b, CF(GONE))
	end
	put(bal.slip1, F0 * CF(0, 1.2 * S, -1 * S))
	capPut(bal.leg1, L(3, 26 - cr, -1), L(5, 28 + up * 12 - cr, -14 - up * 6))
	capPut(bal.leg2, L(5, 28 + up * 12 - cr, -14 - up * 6), L(5, 24 + up * 24 - cr, -26 - up * 10))
	put(bal.slip2, F0 * CF(5 * S, (24 + up * 24 - cr) * S, (-29 - up * 10) * S))
	-- tutu
	local glow = at(story.bal, t, "glow")
	for i = 0, 5 do
		local p = bal.tutu[i]
		put(p, F0 * CF(0, (27 + i * 1.1 - cr) * S, 0) * ang(0, 0, 90))
		p.Material = glow > 0.5 and Enum.Material.Neon or Enum.Material.Fabric
		p.Color = glow > 0.5 and GLOWC or (i % 2 == 0 and TUTU or PINK2)
	end
	for _, sc in ipairs(bal.scal) do
		put(sc[1], F0 * CF(sin(rad(sc[2])) * 24.5 * S, (27 - cr) * S, cos(rad(sc[2])) * 24.5 * S))
		sc[1].Material = glow > 0.5 and Enum.Material.Neon or Enum.Material.Fabric
		sc[1].Color = glow > 0.5 and GLOWC or (sc[2] % 30 == 0 and PINK2 or TUTU)
	end
	-- upper body
	local U = F0 * CF(0, (31 - cr) * S, 0) * ang(bend)
	local function ub(x, y, z) return (U * CF(x * S, y * S, z * S)).Position end
	put(bal.bodice, U * CF(0, 8 * S, 0)); put(bal.neck, U * CF(0, 17 * S, 0))
	for _, l in ipairs(bal.lace) do put(l[1], U * CF(0, l[2] * S, 5.1 * S)) end
	local k = P.HEAD
	local hcf = U * CF(0, 24 * S, 0.5 * S)
	local headCF = hcf * ang(0, 180)
	put(bal.head, headCF)
	put(bal.hair, hcf * CF(0, 0.12 * k * S, -0.2 * k * S))
	put(bal.bun, hcf * CF(0, 0.62 * k * S, -0.34 * k * S))
	for _, tr in ipairs(bal.tiara) do
		put(tr[1], hcf * CF(sin(rad(tr[2])) * 0.5 * k * S, (0.5 * k + cos(rad(tr[2])) * 0.05 * k) * S, 0.02 * k * S) * ang(0, 0, -tr[2]))
	end
	bal.headCF = headCF
	showFace("Ballerina", headCF, at(story.bal, t, "face"), true)
	-- the key in her back
	local kc = U * CF(0, 6 * S, -5.2 * S) * ang(0, 0, at(story.bal, t, "key"))
	local function kp(x, y, z) return (kc * CF(x * S, y * S, z * S)).Position end
	capPut(bal.keyStem, kp(0, 0, 1), kp(0, 0, -9))
	put(bal.keyW[1], kc * CF(-4.8 * S, 0, -10 * S)); put(bal.keyW[2], kc * CF(4.8 * S, 0, -10 * S))
	put(bal.keyK, kc * CF(0, 0, -9.4 * S))
	bal.keyAt = kp(0, 0, -11)
	bal.keyCF = kc
	-- arms: mode up (arms over her head) / point (at a live person) / world (a world point)
	bal.palm = {}
	for i = 1, 2 do
		local key = i == 1 and "L" or "R"
		local s = i == 1 and -1 or 1
		local sh = ub(s * 7.5, 14.5, 0)
		local function armTgt(row)
			local mode, v = row[key .. "m"], row[key .. "w"]
			if type(v) == "function" then v = v(t) end
			if mode == "world" then return v
			elseif mode == "point" then return sh + (v - sh).Unit * row[key .. "len"] * S
			elseif mode == "local" then return ub(v.X, v.Y, v.Z) end
			local u = ARM_UP[i]
			return ub(u.X, u.Y, u.Z)
		end
		local ra, rb, ru = A3.span(story.bal, t)
		local tgt = armTgt(ra)
		if rb ~= ra and ru > 0 then tgt = tgt:Lerp(armTgt(rb), ru) end
		local dist = (sh - tgt).Magnitude
		local bow = at(story.bal, t, key .. "bow") or dist * 0.07 / S
		local el = (sh + tgt) / 2 + (U.RightVector * s * 2.5 + U.LookVector * -1) * bow * S
		capPut(bal.arm[i], sh, el); capPut(bal.fore[i], el, tgt)
		put(bal.puff[i], CF(sh))
		local dirv = (tgt - el)
		dirv = dirv.Magnitude > 1e-3 and dirv.Unit or V3(0, 1, 0)
		local hc = CFrame.lookAt(tgt, tgt + dirv) * ang(at(story.bal, t, key .. "roll"), 0, 0)
		handPut(bal.hand[i], hc, at(story.bal, t, key .. "curl"))
		bal.palm[i] = tgt + hc.UpVector * 1.4 + dirv * -0.5
	end
	bal.U = U
end

---------------------------------------------------------------- the dancers (every other figure on the plaza)
local crowd = {}
local function member(m, i)
	local list, sum, n = {}, V3(), 0
	local minY = 1e9
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored = true; d.CanQuery = false
			list[#list + 1] = d
			sum += d.Position; n += 1
			minY = math.min(minY, d.Position.Y - d.Size.Y / 2)
		end
	end
	local c = sum / n
	local feet = V3(c.X, minY, c.Z)
	local F = CF(feet)
	local bits = {}
	for _, d in ipairs(list) do bits[#bits + 1] = {d, F:ToObjectSpace(d.CFrame)} end
	return {m = m, feet = feet, bits = bits, ph = i * 1.37, kind = m:GetAttribute("Kind"), out = m:GetAttribute("Exit"), back = m:GetAttribute("Back") and (51.45 + (m:GetAttribute("Back") - 51.6) * 0.28), name = m.Name}
end
local HATCH = P.at(22, 37, 14)
local function dancerStep(c, t, beat, stamp, amp)
	local m = c.m
	local pos = c.feet
	local bob, sway, twist = 0, 0, 0
	local alive = true
	local function dancing(tt)
		local ph = lookup(BEAT, tt) + c.ph
		local b = math.abs(sin(ph * pi)) * 0.5 * amp
		b += stamp * (1 - smooth(math.min(1, (lookup(BEAT, tt) * 2 + c.ph) % 1))) * 0.9
		return b, sin(ph * pi) * 5, sin(ph * pi * 0.5) * 9
	end
	local out, back = c.out, c.back
	if out and t >= out then
		local u0 = t - out
		if back and t >= back then
			local u = math.clamp((t - back) / 1.1, 0, 1)
			local e = smooth(u)
			pos = HATCH:Lerp(c.feet, e) + V3(0, sin(u * pi) * 34, 0)
			if u < 1 then bob, sway, twist = 0, 0, 0 else bob, sway, twist = dancing(t) end
		elseif u0 < 0.4 then
			bob = 0
		elseif u0 < 1.3 then
			local u = (u0 - 0.4) / 0.9
			pos = c.feet:Lerp(HATCH, smooth(u)) + V3(0, sin(u * pi) * 34, 0)
		else
			alive = false
		end
	else
		bob, sway, twist = dancing(t)
	end
	if not alive then
		for _, b in ipairs(c.bits) do put(b[1], CF(GONE)) end
		return
	end
	local F = CF(pos + V3(0, bob, 0)) * ang(0, twist, sway)
	for _, b in ipairs(c.bits) do put(b[1], F * b[2]) end
end

---------------------------------------------------------------- the heroes (Sam, Mom, Dad): joint poses plus a dance cycle
local heroes = {}
local function heroPlace(f, ph, dance)
	local feet = P.at(f("x"), (f("h") or 0), f("z"))
	if f("ride") == "L" or f("ride") == "R" then
		feet = bal.palm[f("ride") == "L" and 1 or 2] + V3(0, f("rideh") or 0, 0)
	elseif f("ride") == "key" then
		feet = bal.keyAt + V3(0, f("rideh") or -1, 0)
	end
	feet += V3(0, math.abs(sin(ph * pi)) * 0.3 * dance, 0)
	return CFrame.lookAt(feet, feet + V3(0, 0, 1)) * ang(0, f("yaw") or 0) * ang(f("pitch") or 0, 0, f("roll") or 0)
end
local function heroStep(h, t)
	local keys = h.keys
	local a, b, u = A3.span(keys, t)
	local function f(name)
		local x, y = a[name], b[name]
		if type(x) == "number" and type(y) == "number" then return x + (y - x) * u end
		return x
	end
	if f("gone") == 1 then
		for _, x in ipairs(h.rig.joints) do put(x[3], CF(GONE)) end
		put(h.rig.joints[1][2], CF(GONE))
		for _, x in ipairs(h.rig.extras) do put(x[1], CF(GONE)) end
		for _, rec in pairs(faces[h.name].plates) do put(rec.plate, CF(GONE)) end
		return
	end
	local r = h.rig
	local e = smooth(u)
	local dance = f("dance") or 0
	local ph = lookup(BEAT, t) + h.phase
	local arc = (a.arc or 0) * 4 * u * (1 - u)
	local function f2(name) if name == "h" then return (f("h") or 0) + arc end return f(name) end
	local rootCF = heroPlace(f2, ph, dance) * CF(0, r.height, 0)
	local pa, pb = a.pose or {}, b.pose or {}
	local function joint(name)
		local x, y = pa[name] or CF(), pb[name] or CF()
		return x:Lerp(y, e)
	end
	local sw = sin(ph * pi)
	local extra = {
		LeftHip = ang(14 * sw * dance), RightHip = ang(-14 * sw * dance),
		LeftKnee = ang(-12 * math.max(0, -sw) * dance), RightKnee = ang(-12 * math.max(0, sw) * dance),
		Waist = ang(5 * sin(ph * pi * 0.5) * dance, 0, 6 * sw * dance),
		LeftShoulder = ang(12 * sw * dance, 0, 8 * sw * dance), RightShoulder = ang(-12 * sw * dance, 0, -8 * sw * dance),
	}
	local world = {[r.joints[1][2]] = rootCF}
	put(r.joints[1][2], rootCF)
	for _, j in ipairs(r.joints) do
		local c = world[j[2]] * j[4] * joint(j[1]) * (extra[j[1]] or CF()) * j[5]
		world[j[3]] = c
		put(j[3], c)
	end
	for _, x in ipairs(r.extras) do put(x[1], world[x[2]] * x[3]) end
	r.world = world
	local a2, b2, u2 = A3.span(keys, t + 0.1)
	local mood = (u2 < 1 and a2.mood) or b2.mood
	showFace(h.name, world[r.head] * r.classic, mood)
end
function B.head(name)
	local h = heroes[name]
	return h and h.rig.world and h.rig.world[h.rig.head].Position or P.at(0, 5, 0)
end
function B.hand(name, side) return A3.hand(name, side) end

---------------------------------------------------------------- props: hatch flap, glow, plaque, shoe, dust ring, sparkles
local X = {}
local function setupProps()
	local ex = root:WaitForChild("Extras")
	ex.Plaque.SurfaceGui.Face = Enum.NormalId.Front
	X.plaque = ex.Plaque.SurfaceGui.Count
	if not ex.Glow:FindFirstChild("GlowLight") then local l = Instance.new("PointLight"); l.Name = "GlowLight"; l.Color = Color3.fromRGB(255, 214, 120); l.Range = 70; l.Brightness = 0; l.Parent = ex.Glow end
	X.glow = ex.Glow
	X.shoe = {ex.Shoe.ShoeTop, ex.Shoe.ShoeSole}
	X.ring = ex.Ring
	X.sparks = {}
	for _, d in ipairs(ex:GetChildren()) do
		if d.Name == "Spark" then d.Anchored = true; d.CanQuery = false; X.sparks[#X.sparks + 1] = d end
	end
	for _, d in ipairs(ex:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true; d.CanQuery = false end end
	local hinge = CF(P.at(22, BH + 3.2, 9))
	X.hinge, X.flap = hinge, {}
	for _, d in ipairs(root.Act.Box.Hatch:GetChildren()) do
		d.Anchored = true; d.CanQuery = false
		X.flap[#X.flap + 1] = {d, hinge:ToObjectSpace(d.CFrame)}
	end
	local lh = CF(P.at(0, BH + 3, -30))
	X.lidH, X.lid = lh, {}
	for _, d in ipairs(root.Act.Box:GetChildren()) do
		if d.Name == "BackLid" or d.Name == "Mirror" or d.Name == "MirrorFrame" then
			d.Anchored = true; d.CanQuery = false
			X.lid[#X.lid + 1] = {d, lh:ToObjectSpace(d.CFrame)}
		end
	end
end
local function propsStep(t, exited, returned)
	-- hatch flap angle
	local open = at(story.props, t, "flap")
	for _, e in ipairs(story.flaps) do
		if t >= e[1] and t < e[2] then open = math.max(open, e[3] * math.max(0, math.min(1, (t - e[1]) / 0.12, (e[2] - t) / 0.12))) end
	end
	for _, x in ipairs(X.flap) do put(x[1], X.hinge * ang(-open * 112) * x[2]) end
	-- the mirror lid: springs a little wider at the end
	local lid = at(story.props, t, "lid")
	for _, x in ipairs(X.lid) do put(x[1], X.lidH * ang(lid) * x[2]) end
	local g = at(story.props, t, "glowOn")
	X.glow.Transparency = 1 - 0.05 * g
	X.glow.GlowLight.Brightness = 2.5 * g
	-- dancer counter
	local n = 200 - exited + returned
	if X.plaque.Text ~= tostring(n) then X.plaque.Text = tostring(n) end
	-- shoe: flies in an arc, then lies where it lands
	local s = story.shoe
	local su = math.clamp((t - s.t0) / s.dt, 0, 1)
	local sp = s.from:Lerp(s.to, su) + V3(0, sin(su * pi) * s.h, 0)
	if t < s.t0 then sp = GONE end
	put(X.shoe[1], CF(sp) * ang(su * 400, su * 200, 0)); put(X.shoe[2], CF(sp) * ang(su * 400, su * 200, 0) * CF(0, -0.4, 0))
	-- dust ring of the stamp
	local ru = (t - story.stamp.t0) / story.stamp.dt
	if ru >= 0 and ru < 1 then
		local r = 12 + ru * 150
		X.ring.Size = V3(0.4, r * 2, r * 2); X.ring.Transparency = 0.45 + 0.55 * ru
		put(X.ring, CF(P.at(story.stamp.x, 0.9, story.stamp.z)) * ang(0, 0, 90))
	else
		put(X.ring, CF(GONE))
	end
	-- sparkles round her at the lit-up moment
	local sk = at(story.props, t, "spark")
	for i, d in ipairs(X.sparks) do
		if sk > 0 then
			local a = t * 2.2 + i * 0.7
			local rr = (14 + (i % 5) * 4) * S
			put(d, CF(bal.F0.Position + V3(cos(a) * rr, (20 + (i * 3.7) % 50) * S + sin(t * 3 + i) * 2, sin(a) * rr)))
		else
			put(d, CF(GONE))
		end
	end
end

---------------------------------------------------------------- one frame
local counts = {}
local function step()
	local raw = A3.now()
	workspace:SetAttribute("ClockT", raw)
	local t = math.max(0, raw)
	B.t = t; A3.t = t
	local cam = workspace.CurrentCamera
	local warm = story.warm and (not workspace:GetAttribute("Go") or raw < (workspace:GetAttribute("From") or 0))
	if warm then
		local pos, look, fov = story.warm()
		cam.CFrame = CFrame.lookAt(pos, look); cam.FieldOfView = fov
	end
	local name = at(story.light, t, "look")
	if name ~= B.look then
		B.look = name
		L3.light(name)
		Lighting:SetAttribute("Fill", story.fill[name])
	end
	A3.begin()
	solveBallerina(t)
	local stamp = at(story.crowd, t, "stamp")
	local amp = at(story.crowd, t, "amp")
	local exited, returned = 0, 0
	for _, c in ipairs(crowd) do
		dancerStep(c, t, 0, stamp, amp)
		if c.kind == "A" or c.kind == "B" then
			if t >= c.out + 1.3 then exited += 1 end
			if c.back and t >= c.back + 1.1 then returned += 1 end
		end
	end
	for _, h in pairs(heroes) do heroStep(h, t) end
	if warm then
		local i = 0
		for _, f in pairs(faces) do
			for _, rec in pairs(f.plates) do
				put(rec.plate, cam.CFrame * CF(-6 + (i % 9) * 1.5, 2.2 - math.floor(i / 9) * 2, -7) * ang(0, 180))
				i += 1
			end
		end
	end
	propsStep(t, exited, returned)
	A3.flush()
	local a = 0.02
	for _, k in ipairs(story.shakes) do
		if t >= k[1] and t < k[1] + k[3] then a += k[2] * (1 - (t - k[1]) / k[3]) end
	end
	B.shake = V3(math.noise(t * 11, 1.5), math.noise(t * 11, 7.5), math.noise(t * 11, 3.5)) * a
end

local function arcPos(feet, out, t)
	local u0 = t - out
	if u0 < 0.4 then return feet end
	local u = math.clamp((u0 - 0.4) / 0.9, 0, 1)
	return feet:Lerp(HATCH, smooth(u)) + V3(0, sin(u * pi) * 34, 0)
end
-- where the stopper (kind S) is at time t, for the hand that scoops it
function B.stopperAt(t)
	for _, c in ipairs(crowd) do
		if c.kind == "S" then return arcPos(c.feet, c.out, t) + V3(0, 3, 0) end
	end
	return HATCH
end
function B.dancer(kind, i)
	local n = 0
	for _, c in ipairs(crowd) do
		if c.kind == kind then n += 1; if n == i then return c.feet end end
	end
end
-- getters for camera keys
function B.balAt(x, y, z) return bal.F0 * CF(x * S, y * S, z * S) end
function B.balFace() return bal.headCF.Position end
function B.balKey() return bal.keyAt end
function B.palm(i) return bal.palm[i] end
function B.balWorld(x, y, z) return (bal.U * CF(x * S, y * S, z * S)).Position end

local function warmFont()
	local g = Instance.new("ScreenGui"); g.Name = "FontWarm"; g.ResetOnSpawn = false
	local t = Instance.new("TextLabel"); t.Font = Enum.Font.LuckiestGuy; t.Text = "KEEP DANCING 0123456789"; t.Size = UDim2.fromOffset(200, 40)
	t.Position = UDim2.fromOffset(0, 0); t.BackgroundTransparency = 1; t.TextTransparency = 0.999; t.Parent = g
	g.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
	pcall(function() game:GetService("ContentProvider"):PreloadAsync({t}) end)
end

function B.start(s)
	story = s
	root = workspace:WaitForChild("Set"):WaitForChild("B3D", 30)
	assert(root, "B3DM: workspace.Set.B3D is missing (build it in Edit and call play())")
	root:WaitForChild("Extras", 30)
	task.wait(1)
	warmFont()
	pcall(function() require(RS.BoldFace).preload() end)
	A3.setStory(s)
	for _, k in ipairs({"bal", "crowd", "props", "light"}) do A3.prepare(s[k]); A3.snap(s[k], T.beats) end
	for _, keys in pairs(s.actors) do A3.prepare(keys); A3.snap(keys, T.beats) end
	integrate(YAW, s.spin, "w", "set", true)
	integrate(BEAT, s.tempo, "hz")
	L3.LOOKS.noon = {clock = 12.6, bright = 3.0, exp = 0.1, amb = {128, 128, 140}, out = {152, 152, 168}, atm = {0.28, 0.2, {206, 226, 246}, {160, 184, 220}, 1.2}, cc = {0.12, 0.2, {255, 250, 244}}, clouds = 0.45, cloud = {255, 255, 255}}
	buildBallerina()
	setupProps()
	-- dancers
	for i, m in ipairs(root.Crowd:GetChildren()) do crowd[#crowd + 1] = member(m, i) end
	-- heroes
	for name, keys in pairs(s.actors) do
		local m = root.Heroes:WaitForChild(name)
		local ch = m:FindFirstChild("ClassicHead")
		local old = ch and ch:FindFirstChild("BoldPlate"); if old then old:Destroy() end
		local rig = A3.add(m)
		for _, x in ipairs(rig.extras) do if x[1] == ch then rig.classic = x[3] end end
		assert(rig.classic, "B3DM: no classic head on " .. name)
		local moods = {}
		for _, k in ipairs(keys) do if k.mood then moods[k.mood] = true end end
		addFaces(name, ch, moods)
		heroes[name] = {name = name, keys = keys, rig = rig, phase = (#crowd * 0.31 + #name) % 2}
	end
	for _, d in ipairs(root:GetDescendants()) do if d:IsA("BasePart") then d.CanQuery = false end end
	step()
	B.ready = true
	Run:BindToRenderStep("B3DM", Enum.RenderPriority.Camera.Value, step)
	print(string.format("[B3DM] ready: %d dancers, %d heroes, %d ballerina parts", #crowd, 3, #bal.model:GetChildren()))
end
return B
