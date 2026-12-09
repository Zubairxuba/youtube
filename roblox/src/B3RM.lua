-- B3RM: motion for the Keep Rocking square (set B3R). CLIENT ONLY. A pure function of story time (stills and retakes match).
-- Rigs, key lists and the clock come from B3A. Story data: projects/keep-rocking/part1/Part.lua.
local RS = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local A3 = require(RS:WaitForChild("B3A"))
local C = require(RS:WaitForChild("B3R"))
local P = require(RS:WaitForChild("B3P"))
local T = require(RS:WaitForChild("Timeline"))
local V3, CF, C3, rad, sin, pi = Vector3.new, CFrame.new, Color3.fromRGB, math.rad, math.sin, math.pi
local function ang(x, y, z) return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0)) end
local GONE = V3(0, -3000, 0)
local B = {t = 0}
local story, root, act
local put = A3.put
local function park(p, cf) put(p, cf + GONE) end

-- value of field f at time t: numbers and vectors blend between keys, strings hold until the next key
local function at(keys, t, f)
	local a, b, u = A3.span(keys, t)
	local x, y = a[f], b[f]
	if type(x) == "number" then return x + (y - x) * u end
	if typeof(x) == "Vector3" then return x:Lerp(y, u * u * (3 - 2 * u)) end
	return x
end
B.at = at

---------------------------------------------------------------- the one rocking rhythm
local function phaseAt(t) -- story.rate = {{t, cycles a second}}, linear between keys
	local keys = story.rate
	local d, a = 0, keys[1]
	for i = 2, #keys do
		local b = keys[i]
		if t <= a[1] then return d end
		local e = math.min(t, b[1])
		if b[1] > a[1] then
			local ve = a[2] + (b[2] - a[2]) * (e - a[1]) / (b[1] - a[1])
			d += (a[2] + ve) / 2 * (e - a[1])
		end
		a = b
	end
	return d + math.max(0, t - a[1]) * a[2]
end
local S, F = 0, CF() -- this frame's swing (-1..1) and cradle frame
function B.swing() return S end
function B.frame() return F end

---------------------------------------------------------------- rigid groups
local function rigid(list, ref)
	local out = {}
	for _, d in ipairs(list) do
		if d:IsA("BasePart") then d.Anchored = true; out[#out + 1] = {d, ref:ToObjectSpace(d.CFrame), d} end
	end
	return out
end
local function move(bits, cf) for _, b in ipairs(bits) do put(b[1], cf * b[2]) end end
local function hide(bits) for _, b in ipairs(bits) do park(b[1], b[2]) end end

---------------------------------------------------------------- faces: every one drawn once, then only moved
local faces = {}
local function addFaces(name, head, moods, isBaby)
	local f = {head = head, plates = {}}
	for mood in pairs(moods) do f.plates[mood] = C.face(head, mood, isBaby) end
	faces[name] = f
end
local function mouth(gui, open)
	local i = math.clamp(math.floor(open * 3 + 0.5), 0, 3)
	local m = gui:FindFirstChild("Mouth")
	if m then m.ImageRectOffset = Vector2.new((i % 2) * 512, math.floor(i / 2) * 320) end
end
local function blink(rec, shut)
	if rec.shut == shut then return end
	rec.shut = shut
	for _, x in ipairs(rec.gui:GetChildren()) do
		local n = x.Name
		if n:sub(1, 5) == "Blink" then x.Visible = shut
		elseif n:match("^Eye%d") or n:match("^Pupil%d") or n:match("^Glint%d") or n:match("^LidLine%d") then x.Visible = not shut end
	end
end
local function nearCut(t)
	for _, b in ipairs(T.beats) do if math.abs(t - b.start) < 0.25 then return true end end
	return false
end
local function showFace(name, headCF, mood, open, t, phase)
	local f = faces[name]
	local seen = headCF.LookVector:Dot((workspace.CurrentCamera.CFrame.Position - headCF.Position).Unit)
	local limit = name == "Baby" and 0.45 or 0.72
	f.seen = seen > (f.seen and limit or limit + 0.06)
	for m, rec in pairs(f.plates) do
		if m == mood and f.seen then
			put(rec.plate, headCF * rec.offset)
			mouth(rec.gui, open)
			if m ~= "sleep" then blink(rec, t > 1.2 and ((t + phase) % 3.1) < 0.12 and not nearCut(t)) end
		else -- waits inside the head, already drawn
			put(rec.plate, headCF * CF(0, 0, 0.02) * rec.offset.Rotation)
		end
	end
end
local function talk(name, t)
	for _, w in ipairs(story.talk[name] or {}) do
		if t >= w[1] and t < w[2] then return 0.25 + 0.75 * math.abs(sin((t - w[1]) * 13)) end
	end
	return 0
end

---------------------------------------------------------------- cradle, baby
local cradleBits, legs, headBits, paciBits, sitBits, fists, arms = {}, {}, {}, {}, {}, {}, {}
local babyHead, headRef, paciRef
local BLUE, SKIN, CREAM = C3(108, 184, 240), C3(255, 204, 160), C3(250, 232, 196)
local function mk(name, size, color, shape)
	local p = Instance.new("Part"); p.Name = name; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Size = size; p.Color = color; p.Material = Enum.Material.SmoothPlastic; if shape then p.Shape = shape end
	p.Parent = act
	return p
end
local function setupBaby()
	local F0 = C.frame(0, 0)
	for _, name in ipairs({"Cradle", "Sign", "LieBody"}) do
		for _, d in ipairs(act[name]:GetDescendants()) do
			if d:IsA("BasePart") and not d:FindFirstAncestor("Leg1") and not d:FindFirstAncestor("Leg2") then
				cradleBits[#cradleBits + 1] = {d, F0:ToObjectSpace(d.CFrame), body = name == "LieBody"}
			end
		end
	end
	for i = 1, 2 do
		local leg = act.LieBody["Leg" .. i]
		local hip = CF(leg:GetAttribute("Hip"))
		legs[i] = {hip = F0:ToObjectSpace(hip), bits = rigid(leg:GetDescendants(), hip)}
	end
	babyHead = act.BabyHead.Head
	headRef = babyHead.CFrame
	headBits = rigid(act.BabyHead:GetDescendants(), headRef)
	paciRef = headRef
	paciBits = rigid(act.Paci:GetDescendants(), paciRef)
	local ref = CF(C.O + C.REF)
	sitBits = rigid(act.SitBody:GetDescendants(), ref)
	for _, side in ipairs({"L", "R"}) do
		for _, v in ipairs({"Open", "Shut"}) do fists[side .. v] = rigid(act["Fist" .. side .. v]:GetDescendants(), ref) end
		arms[side] = {
			upper = mk("Upper", V3(1, 9, 9), BLUE, Enum.PartType.Cylinder), a = mk("Sh", V3(9, 9, 9), BLUE, Enum.PartType.Ball),
			el = mk("El", V3(9, 9, 9), BLUE, Enum.PartType.Ball), fore = mk("Fore", V3(1, 7, 7), SKIN, Enum.PartType.Cylinder),
			wr = mk("Wr", V3(7, 7, 7), SKIN, Enum.PartType.Ball), cuff = mk("Cuff", V3(1.6, 9.6, 9.6), CREAM, Enum.PartType.Cylinder),
		}
	end
end
local function rod(p, a, b, d)
	local len = (b - a).Magnitude
	p.Size = V3(math.max(len, 0.05), d, d)
	put(p, CFrame.lookAt((a + b) / 2, b) * ang(0, 90))
end

local headPos = V3()
function B.babyHead() return headPos end
local hands = {L = V3(), R = V3()}
function B.babyHand(side) return hands[side] end

local function moveBaby(t)
	local sit = t >= story.sitFrom
	local legKick = at(story.kick, t, "k")
	for _, b in ipairs(cradleBits) do
		if b.body and sit then park(b[1], F * b[2]) else put(b[1], F * b[2]) end
	end
	for i, leg in ipairs(legs) do
		if sit then
			for _, b in ipairs(leg.bits) do park(b[1], F * leg.hip * b[2]) end
		else
			local a = legKick * rad(48 + 34 * sin(t * 15 + i * pi))
			move(leg.bits, F * CF(0, 13 * legKick, 0) * leg.hip * CFrame.Angles(0, 0, a))
		end
	end
	-- head
	local K = story.head
	local world = A3.span(K, t).w == 1
	local p, look, roll = at(K, t, "p"), at(K, t, "look"), at(K, t, "roll")
	local laugh = at(K, t, "laugh")
	local haul = at(K, t, "haul")
	p += V3(0, laugh * 1.4 * math.abs(sin(t * 17)) - 1.6 * haul * S, 3 * haul * S)
	local pos = world and C.O + p or (F * CF(p)).Position
	local dir = world and look or F:VectorToWorldSpace(look)
	local hc = CFrame.lookAt(pos, pos + dir) * ang(0, 0, roll)
	headPos = pos
	move(headBits, hc)
	local mood = A3.span(K, t).mood
	local open = math.max(at(K, t, "open"), talk("Baby", t))
	if laugh > 0.2 then open = 0.55 + 0.45 * math.abs(sin(t * 17)) end
	showFace("Baby", hc, mood, open, t, 0.9)
	-- pacifier: in the mouth while he sleeps, spat out when he wakes
	local shown = false
	for _, w in ipairs(story.paci) do
		local dt = t - w[2]
		if t >= w[1] and dt < 0 then
			move(paciBits, hc); shown = true
		elseif t >= w[1] and dt < 0.9 then
			move(paciBits, hc + hc.LookVector * (14 * dt) + V3(0, 9 * dt - 34 * dt * dt, 0)); shown = true
		end
	end
	if not shown then hide(paciBits) end
	-- sitting body
	if sit then move(sitBits, CF(pos)) else hide(sitBits) end
	-- arms and fists
	for _, side in ipairs({"L", "R"}) do
		local sx = side == "L" and -1 or 1
		local H = story["hand" .. side]
		local key = A3.span(H, t)
		local onGround = key.w == 1
		local clap, pull = at(H, t, "clap"), at(H, t, "haul")
		local hp = at(H, t, "p") + V3(sx * 8 * clap * math.abs(sin(t * 11)), -1.6 * pull * S, 3.4 * pull * S)
		local hand = onGround and C.O + hp or (F * CF(hp)).Position
		hands[side] = hand
		local rot = (onGround and CF() or F.Rotation) * ang(at(H, t, "pitch"), at(H, t, "yaw"), at(H, t, "roll"))
		local shut = at(H, t, "shut") >= 0.5
		for _, v in ipairs({"Open", "Shut"}) do
			local bits = fists[side .. v]
			if (v == "Shut") == shut then move(bits, CF(hand) * rot) else hide(bits) end
		end
		local sh = sit and pos + V3(sx * 11, -12, -6) or (F * CF(V3(sx * 11, 26, 5))).Position
		local sleeve = key.sleeve == 1
		local el = (sh + hand) / 2 + V3(sx * 4, at(H, t, "bend"), 0)
		local a = arms[side]
		rod(a.upper, sh, el, 9); put(a.a, CF(sh)); put(a.el, CF(el))
		local wrist = sleeve and hand:Lerp(el, 0.18) or hand
		local skin = sleeve and BLUE or SKIN
		if a.fore.Color ~= skin then a.fore.Color = skin; a.wr.Color = skin end
		rod(a.fore, el, wrist, sleeve and 8.6 or 7); put(a.wr, CF(wrist))
		if sleeve then rod(a.cuff, wrist, wrist:Lerp(el, 0.06), 9.8) else park(a.cuff, CF(wrist)) end
	end
end

---------------------------------------------------------------- the three hundred
local crowd = {}
local function member(m, n)
	local list, minY = {}, 1e9
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then list[#list + 1] = d; d.Anchored = true; minY = math.min(minY, d.Position.Y - d.Size.Y / 2) end
	end
	local hrp = m:FindFirstChild("HumanoidRootPart")
	local p = hrp and hrp.Position or m:GetBoundingBox().Position
	local feet = V3(p.X, minY, p.Z)
	local F0 = CFrame.lookAt(feet, feet + V3(0, 0, 1))
	local r = Random.new(n * 97)
	local c = {F = F0, bits = {}, x = p.X - C.O.X, z = p.Z - C.O.Z, off = r:NextNumber(-0.05, 0.05), r = r:NextNumber(),
		fly = r:NextNumber(0, 0.5), dur = r:NextNumber(0.85, 1.15), up = r:NextNumber(24, 46), spin = V3(r:NextNumber(-1, 1), r:NextNumber(-1, 1), r:NextNumber(-1, 1)).Unit,
		to = V3(r:NextNumber(-28, 28), 20, r:NextNumber(-9, 11))}
	local hips = {}
	for _, side in ipairs({"Left", "Right"}) do
		local up = m:FindFirstChild(side .. "UpperLeg")
		if up then hips[side] = up.Position + V3(0, up.Size.Y / 2, 0) end
	end
	local leg = 0
	for _, d in ipairs(list) do
		local side
		if d.Name:match("^Left.*Leg$") or d.Name == "LeftFoot" then side = 1
		elseif d.Name:match("^Right.*Leg$") or d.Name == "RightFoot" then side = -1
		elseif not hrp and math.abs(d.Size.X - 0.95) < 0.01 then leg += 1; side = leg == 1 and 1 or -1 end
		if side then
			local hip = hips[side == 1 and "Left" or "Right"] or (d.Position + d.CFrame.UpVector * d.Size.Y / 2)
			local H = F0.Rotation + hip
			c.bits[#c.bits + 1] = {d, H:ToObjectSpace(d.CFrame), F0:ToObjectSpace(H), side}
		else
			c.bits[#c.bits + 1] = {d, F0:ToObjectSpace(d.CFrame)}
		end
	end
	return c
end
local function march(t, phase)
	local K = story.crowd
	local heave, droop, crouch0 = at(K, t, "heave"), at(K, t, "droop"), at(K, t, "crouch")
	local pull, nod = at(K, t, "pull"), at(K, t, "nod")
	local flyAt = story.fly
	for _, c in ipairs(crowd) do
		local s = sin(2 * pi * (phase + c.off))
		local away = false
		for _, w in ipairs(story.clear) do -- {from, to, x0, x1, z0, z1}: these people step out of one shot
			if t >= w[1] and t < w[2] and c.x >= w[3] and c.x <= w[4] and c.z >= w[5] and c.z <= w[6] then away = true end
		end
		local crouch = crouch0
		for _, w in ipairs(story.cower) do -- {from, to, x, z, radius}: ducking under the hand
			if t >= w[1] and t < w[2] and (c.x - w[3]) ^ 2 + (c.z - w[4]) ^ 2 < w[5] ^ 2 then crouch = 1.8 end
		end
		local knee = droop > 0 and c.r < 0.18 and droop or 0
		local lean = rad(-9 * s * heave - (14 + 20 * c.r) * droop - 16 * crouch - 18 * pull + 9 * nod * sin(t * 12 + c.r * 3))
		local body = (c.F + V3(0, -0.5 * droop - 1.4 * knee - 0.9 * crouch, 0.9 * s * heave + 2.2 * pull)) * CFrame.Angles(lean, 0, 0)
		local leg = rad(18) * s * heave
		local u = (t - flyAt - c.fly) / c.dur
		if u > 0 then
			u = math.min(u, 1)
			local from = c.F.Position
			local to = (F * CF(c.to)).Position
			local p = from:Lerp(to, u) + V3(0, 4 * c.up * u * (1 - u), 0)
			body = CF(p) * CFrame.fromAxisAngle(c.spin, u * 7 * (0.5 + c.r)) * c.F.Rotation
			leg = sin(t * 18 + c.r * 9) * 0.7
			away = away or u >= 1
		end
		if away then body += GONE end
		for _, b in ipairs(c.bits) do
			if b[4] then put(b[1], body * b[3] * CFrame.Angles(leg * b[4], 0, 0) * b[2])
			else put(b[1], body * b[2]) end
		end
	end
end

---------------------------------------------------------------- ropes
local ropes = {}
local ROPE, ROPE2 = C3(226, 190, 126), C3(168, 128, 76)
local SAMLANE = 5
local function setupRopes()
	for li in ipairs(C.LANES) do
		local r = {tw = {}}
		for _, n in ipairs({"a", "b", "c", "d", "e"}) do r[n] = mk("Rope", V3(1, 0.75, 0.75), ROPE, Enum.PartType.Cylinder) end
		r.knot = mk("Knot", V3(2.4, 2.4, 2.4), ROPE2, Enum.PartType.Ball)
		for i = 1, 30 do r.tw[i] = mk("Twist", V3(0.22, 0.84, 0.84), ROPE2, Enum.PartType.Cylinder) end
		ropes[li] = r
	end
end
local function none(p) park(p, CF()) end
local function line(p, a, b, d) rod(p, a, b, d or 0.75) end
local function ropeStep(t, heave)
	local mode = A3.span(story.ropes, t).mode
	local sag = at(story.ropes, t, "sag")
	local pulse = 0.9 * S * heave
	for li, x in ipairs(C.LANES) do
		local r = ropes[li]
		local low = li >= 4 and li <= 6
		local top = (F * CF(x, low and C.FLOOR + 1.5 or C.RIM + 0.6, C.D / 2 + 1.2)).Position
		local knee = C.at(x - 1.05, C.ROPE_Y - 3.2 * sag, C.START - 1)
		local far = C.at(x - 1.05, C.ROPE_Y, C.START + C.ROWS * C.STEP)
		local side = li <= 4 and "L" or "R"
		local twists, tn = false, 0
		local gone = false
		for _, w in ipairs(story.noRope) do if t >= w[1] and t < w[2] and table.find(w[3], li) then gone = true end end
		if mode == "haul" and not gone then
			local mid = (top + knee) / 2 - V3(0, 8 * sag, 0)
			line(r.a, top, sag > 0.02 and mid or knee); put(r.knot, CF(top))
			if li == SAMLANE then
				local sam = A3.rigs.Sam
				local h = A3.hand("Sam", "Right")
				local slip = t >= story.slip[1] and t < story.slip[2]
				local shoulder = sam.world and sam.world[sam.m.UpperTorso].Position + V3(-1.3, 1.15, -0.2) or h
				local seat = story.junoOn(t) and A3.rigs.Juno.world and A3.rigs.Juno.world[A3.rigs.Juno.m.LowerTorso].Position + V3(0, -0.55, 0) or nil
				if slip then
					local u = math.clamp((t - story.slip[1]) / 0.4, 0, 1)
					local loose = shoulder:Lerp(C.at(-3, 0.4, C.SAM.Z - 12), u)
					line(r.b, knee, loose); none(r.c); none(r.d); line(r.e, loose, loose + V3(-2.5, -0.3 * u, 1.2), 0.6)
				else
					if seat then line(r.b, knee, seat); line(r.c, seat, shoulder) else line(r.b, knee, shoulder); none(r.c) end
					line(r.d, shoulder, h, 0.55); line(r.e, h, h + V3(-0.15, -2, 0.35), 0.55)
					for i = 1, 10 do -- the twist on the piece in his fist
						local a, b = shoulder, h
						if i > 5 then a, b = h, h + V3(-0.15, -2, 0.35) end
						local u = ((i - 1) % 5) / 5 + 0.1
						tn += 1; local d = (b - a).Unit
						rod(r.tw[tn], a:Lerp(b, u) - d * 0.06, a:Lerp(b, u) + d * 0.06, 0.62)
					end
				end
			else
				line(r.b, knee, far); none(r.d); none(r.e)
				if sag > 0.02 then line(r.c, mid, knee) else none(r.c) end
				twists = sag < 0.02
			end
		elseif mode == "grab" and not gone then -- the baby's fists hold them all
			local hand = hands[side]
			local mine = li == SAMLANE and A3.hand("Sam", "Right") or nil
			line(r.a, hand, mine or knee); none(r.c); none(r.d); put(r.knot, CF(hand))
			if mine then none(r.b); line(r.e, mine, mine + V3(0, -2, 0.4), 0.55) else line(r.b, knee, far); none(r.e); twists = true end
		elseif mode == "baby" and not gone then -- the baby is the hauler now
			local hand = hands[side] + V3((li - (side == "L" and 2.5 or 7)) * 0.8, 0, 0)
			line(r.a, top, hand); none(r.c); none(r.d); none(r.e); put(r.knot, CF(top))
			if li % 2 == 0 then line(r.b, hand, hand + V3((li - 5) * 0.4, -7, 5)) else none(r.b) end
		else
			for _, n in ipairs({"a", "b", "c", "d", "e"}) do none(r[n]) end
			park(r.knot, CF(top))
		end
		for i = tn + 1, 30 do
			local z = C.START + (i - 1) * 1.15 + pulse
			if twists then put(r.tw[i], CF(C.at(x - 1.05, C.ROPE_Y, z)) * ang(0, 90)) else none(r.tw[i]) end
		end
	end
end

---------------------------------------------------------------- townspeople in the cradle
local piles = {}
local function setupPiles()
	local F0 = C.frame(0, 0)
	for _, name in ipairs({"PileA", "PileB"}) do
		for i, m in ipairs(act[name]:GetChildren()) do
			local ref = CF(m.HumanoidRootPart.Position)
			local r = Random.new(i * 31 + #name + (name == "PileB" and 500 or 0))
			piles[#piles + 1] = {name = name, home = F0:ToObjectSpace(ref), bits = rigid(m:GetDescendants(), ref), land = r:NextNumber(0.75, 1.5), r = r:NextNumber()}
		end
	end
end
local function pileStep(t)
	for _, p in ipairs(piles) do
		local appear = p.name == "PileA" and story.fly + p.land or story.sitFrom + 0.4
		if t >= appear - 0.25 then
			local u = math.clamp((t - appear + 0.25) / 0.25, 0, 1)
			local jolt = p.r * 1.2 * math.abs(S) * (t >= story.sitFrom and 1 or 0.25)
			local d = t - story.fling - p.r * 0.3
			local up = (d > 0 and p.r > 0.5) and math.max(0, 52 * d - 22 * d * d) * p.r or 0
			move(p.bits, F * CF(0, (1 - u) * 9 + jolt + up, 0) * p.home * CFrame.Angles(0, 0, up * 0.06))
		else
			hide(p.bits)
		end
	end
end

---------------------------------------------------------------- windows, dust, light, sign
local panes, shards, dust = {}, {}, {}
local function setupGlass()
	for _, d in ipairs(root.Town:GetDescendants()) do
		if d.Name == "Pane" then panes[#panes + 1] = d end
	end
	local r = Random.new(9)
	for _, pane in ipairs(panes) do
		local o = pane.Position - C.O
		if o.Z < 75 and math.abs(o.X) < 70 then
			for _ = 1, (o.X > 30 and o.X < 55) and 14 or 4 do
				local s = mk("Shard", V3(r:NextNumber(0.4, 1.1), r:NextNumber(0.4, 1.1), 0.12), C3(200, 232, 255))
				s.Material = Enum.Material.Neon; s.Transparency = 0.25
				local out = -pane.CFrame.LookVector
				shards[#shards + 1] = {s, pane.Position, out * r:NextNumber(6, 13) + V3(r:NextNumber(-6, 6), r:NextNumber(-2, 12), r:NextNumber(-6, 6)), r:NextNumber(4, 14)}
			end
		end
	end
	for i = 1, 22 do
		local chunk = i % 2 == 1
		local p = mk(chunk and "Chunk" or "Dust", V3(1, 1, 1), chunk and C3(150, 128, 110) or C3(228, 214, 192))
		if chunk then p.Material = Enum.Material.Cobblestone else
			p.Transparency = 0.4
			local m = Instance.new("SpecialMesh"); m.MeshType = Enum.MeshType.Sphere; m.Parent = p
		end
		local a = i * 13.9
		dust[i] = {p, chunk, V3(sin(a), 0, math.cos(a)), r:NextNumber(0.7, 1.4)}
	end
end
local function glass(t)
	local dt = t - story.glass
	for _, p in ipairs(panes) do
		local a = dt >= 0 and 1 or 0
		if p.Transparency ~= a then p.Transparency = a end
	end
	for _, s in ipairs(shards) do
		if dt >= 0 and dt < 1.4 then
			put(s[1], CF(s[2] + s[3] * dt + V3(0, -18 * dt * dt, 0)) * CFrame.Angles(dt * s[4], dt * s[4] * 0.7, 0))
		else
			park(s[1], CF(s[2]))
		end
	end
end
local function dustStep(t)
	local live
	for _, w in ipairs(story.dust) do if t >= w[1] and t < w[1] + 1.1 then live = w end end
	for _, d in ipairs(dust) do
		local p, chunk, dir, k = d[1], d[2], d[3], d[4]
		if live then
			local dt = t - live[1]
			local out = 5 + 9 * math.min(1, dt * 2.5) * k
			local up = chunk and math.max(0.3, 14 * k * dt - 22 * dt * dt) or 0.8 + 1.5 * dt
			p.Size = chunk and V3(1.4, 0.5, 1.1) * k or V3(1, 0.7, 1) * (2 + 3 * math.min(1, dt * 2)) * k
			if not chunk then p.Transparency = math.min(1, 0.35 + dt * 0.6) end
			put(p, CF(C.O + live[2] + dir * out + V3(0, up, 0)) * CFrame.Angles(chunk and dt * 8 * k or 0, 0, chunk and dt * 5 or 0))
		else
			park(p, CF(C.O))
		end
	end
end
local shownLook
local function light(t)
	local look = A3.span(story.light, t).look
	if look ~= shownLook then
		shownLook = look
		C.windows(look == "night")
		P.light(look)
		if look == "night" then Lighting.ExposureCompensation = 0.25 end -- the shared night washed this pale square out
		Lighting:SetAttribute("Fill", story.fill[look])
	end
end

---------------------------------------------------------------- run
local function step()
	local raw = A3.now()
	workspace:SetAttribute("ClockT", raw) -- DirectorCam cuts on this same value
	local t = math.max(0, raw)
	B.t = t; A3.t = t
	local phase = phaseAt(t)
	S = sin(2 * pi * phase)
	local K = story.cradle
	F = C.frame(at(K, t, "tilt") + at(K, t, "amp") * S, at(K, t, "lift"))
	A3.begin()
	moveBaby(t)
	for i, r in ipairs(A3.rigs.list) do
		local name = r.m.Name
		A3.drive(r, story.actors[name], t, i * 2.1)
		showFace(name, r.world[r.head] * r.classic, A3.span(story.actors[name], t).mood, talk(name, t), t, i * 0.7)
	end
	local heave = at(story.crowd, t, "heave")
	march(t, phase)
	ropeStep(t, heave)
	pileStep(t)
	glass(t)
	dustStep(t)
	A3.flush()
	light(t)
	local a = 0.02
	for _, k in ipairs(story.shakes) do
		if t >= k[1] and t < k[1] + k[3] then a += k[2] * (1 - (t - k[1]) / k[3]) end
	end
	B.shake = V3(math.noise(t * 11, 1.5), math.noise(t * 11, 7.5), math.noise(t * 11, 3.5)) * a
end
function B.head(name) return A3.head(name) end
function B.hand(name, side) return A3.hand(name, side) end

-- the sign's font must be on screen before frame 1 (Keep Climbing's first two frames used the fallback font)
local function warmFont()
	local g = Instance.new("ScreenGui"); g.Name = "FontWarm"; g.ResetOnSpawn = false
	local t = Instance.new("TextLabel"); t.Font = Enum.Font.LuckiestGuy; t.Text = "KEEP ROCKING"; t.Size = UDim2.fromOffset(200, 40)
	t.Position = UDim2.fromOffset(0, 0); t.BackgroundTransparency = 1; t.TextTransparency = 0.999; t.Parent = g
	g.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
	pcall(function() game:GetService("ContentProvider"):PreloadAsync({t, act.Sign}) end)
end

function B.start(s)
	story = s
	root = workspace:WaitForChild("Set"):WaitForChild("B3R", 30)
	assert(root, "B3RM: workspace.Set.B3R is missing (build it in Edit and call play())")
	act = root:WaitForChild("Act", 30)
	assert(act:FindFirstChild("LieBody"), "B3RM: the set is not in its play state (call B3R.play() in Edit)")
	task.wait(1)
	warmFont()
	pcall(C.preloadFaces)
	A3.setStory(s)
	A3.stepOf = function(t, phase) return sin(t * 7 + phase) end
	-- feet at (x, y, z): from the square's centre, or inside the cradle frame (on = 1); haul/ride follow the swing
	A3.place = function(f, step, key)
		local x, y, z = f("x"), f("y"), f("z")
		local walk, haul, ride = f("walk") or 0, f("haul") or 0, f("ride") or 0
		local feet, rot
		if key.on == 1 then
			local c = F * CF(x, y, z)
			feet, rot = c.Position, F.Rotation
		else
			feet = C.O + V3(x, y + math.abs(step) * 0.14 * walk + 1.1 * ride * math.max(0, S), z + 0.7 * haul * S + 0.6 * ride * S)
			rot = CF()
		end
		return CF(feet) * rot * ang(0, 180) * ang(0, f("yaw") or 0) * CFrame.Angles(rad(90) * (f("lie") or 0) - rad(6) * haul * S, 0, 0)
	end
	for _, k in ipairs({"cradle", "crowd", "head", "handL", "handR", "kick", "light", "ropes"}) do
		A3.prepare(s[k]); A3.snap(s[k], T.beats)
	end
	for _, keys in pairs(s.actors) do A3.prepare(keys); A3.snap(keys, T.beats) end
	for name, keys in pairs(s.actors) do
		local m = root.Heroes[name]
		local old = m.ClassicHead:FindFirstChild("BoldPlate"); if old then old:Destroy() end -- else the rig would keep moving a dead plate
		local r = A3.add(m)
		local classic = m.ClassicHead
		for _, x in ipairs(r.extras) do
			if x[1] == classic then r.classic = x[3] end
		end
		assert(r.classic, "B3RM: no classic head on " .. name)
		local moods = {}
		for _, k in ipairs(keys) do moods[k.mood] = true end
		addFaces(name, classic, moods)
	end
	local n = 0
	for _, m in ipairs(root.Crowd:GetChildren()) do n += 1; crowd[#crowd + 1] = member(m, n) end
	setupBaby(); setupRopes(); setupPiles(); setupGlass()
	local moods = {}
	for _, k in ipairs(s.head) do moods[k.mood] = true end
	addFaces("Baby", babyHead, moods, true)
	for _, d in ipairs(root:GetDescendants()) do if d:IsA("BasePart") then d.CanQuery = false end end -- keep the camera guard off the set
	step()
	B.ready = true
	Run:BindToRenderStep("B3RM", Enum.RenderPriority.Camera.Value, step)
	print(string.format("[B3RM] ready: %d acted, %d crowd", #A3.rigs.list, #crowd))
end
return B
