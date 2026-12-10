-- B3A: motion for the Keep Pushing set (B3P). CLIENT ONLY. Everything is a function of story time, so stills (Hold) and retakes match.
-- The story is data (see projects/keep-pushing/part1/Part.lua): key lists {t, field = value, ...}; a field not named keeps its last value;
-- two keys at the same t are a jump.
local RS = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local P = require(RS:WaitForChild("B3P")) -- the stone road; other sets use the shared parts below
local T = require(RS:WaitForChild("Timeline"))
local BF = require(RS:WaitForChild("BoldFace"))
local V3, CF, C3, rad, sin = Vector3.new, CFrame.new, Color3.fromRGB, math.rad, math.sin
local function ang(x, y, z) return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0)) end
local SA, CA = math.sin(P.A), math.cos(P.A)
local B = {t = 0}

---------------------------------------------------------------- key lists
local function prepare(keys)
	local last = {}
	for _, k in ipairs(keys) do
		for f, v in pairs(last) do if k[f] == nil then k[f] = v end end
		last = k
	end
	-- fields first named later also count backwards, so a lookup never finds nil
	local seen = {}
	for _, k in ipairs(keys) do for f, v in pairs(k) do if seen[f] == nil then seen[f] = v end end end
	for _, k in ipairs(keys) do for f, v in pairs(seen) do if k[f] == nil then k[f] = v end end end
	return keys
end
-- a jump (two keys at one time) typed a moment before a camera cut would show for a frame in the old shot: move it onto the cut
local function snap(keys, beats)
	for i = 1, #keys - 1 do
		local a, b = keys[i], keys[i + 1]
		if a[1] == b[1] then
			for _, c in ipairs(beats) do
				local gap = c.start - a[1]
				if gap > 0 and gap < 0.1 then a[1], b[1] = c.start, c.start; break end
			end
		end
	end
end
local function lerp(a, b, u)
	if type(a) == "number" then return a + (b - a) * u end
	return a
end
-- state at time t -> (key before, key after, u)
local function span(keys, t)
	local a = keys[1]
	for i = 2, #keys do
		local b = keys[i]
		if t < b[1] then return a, b, math.clamp((t - a[1]) / math.max(b[1] - a[1], 1e-3), 0, 1) end
		a = b
	end
	return a, a, 0
end
local function val(keys, t, f)
	local a, b, u = span(keys, t)
	return lerp(a[f], b[f], u)
end
B.val, B.prepare = val, prepare

---------------------------------------------------------------- world helpers
function B.vec(x, h, s) return V3(x, s * SA + h * CA, s * CA - h * SA) end -- a road-frame offset (across, up, uphill)
function B.road(ds, x, h) return P.at(B.s + ds, x, h) end                    -- ds from the stone's centre

local root, base, story
local parts, cfs, n = {}, {}, 0
local function put(p, cf) n += 1; parts[n] = p; cfs[n] = cf end

---------------------------------------------------------------- acted figures (Sam, Dad, Juno, front pushers)
local CHAIN = { -- joint, parent, child
	{"Root", "HumanoidRootPart", "LowerTorso"}, {"Waist", "LowerTorso", "UpperTorso"}, {"Neck", "UpperTorso", "Head"},
	{"LeftShoulder", "UpperTorso", "LeftUpperArm"}, {"LeftElbow", "LeftUpperArm", "LeftLowerArm"}, {"LeftWrist", "LeftLowerArm", "LeftHand"},
	{"RightShoulder", "UpperTorso", "RightUpperArm"}, {"RightElbow", "RightUpperArm", "RightLowerArm"}, {"RightWrist", "RightLowerArm", "RightHand"},
	{"LeftHip", "LowerTorso", "LeftUpperLeg"}, {"LeftKnee", "LeftUpperLeg", "LeftLowerLeg"}, {"LeftAnkle", "LeftLowerLeg", "LeftFoot"},
	{"RightHip", "LowerTorso", "RightUpperLeg"}, {"RightKnee", "RightUpperLeg", "RightLowerLeg"}, {"RightAnkle", "RightLowerLeg", "RightFoot"},
}
local rigs = {}
local function rig(m)
	local hrp, head = m:FindFirstChild("HumanoidRootPart"), m:FindFirstChild("Head")
	assert(hrp and head, "B3A: not a rig " .. m.Name)
	local r = {m = m, joints = {}, extras = {}, head = head}
	local skeleton = {[hrp] = true}
	for _, c in ipairs(CHAIN) do
		local p0, p1 = m:FindFirstChild(c[2]), m:FindFirstChild(c[3])
		local a0, a1 = p0 and p0:FindFirstChild(c[1] .. "RigAttachment"), p1 and p1:FindFirstChild(c[1] .. "RigAttachment")
		assert(a0 and a1, "B3A: joint " .. c[1] .. " missing on " .. m.Name)
		table.insert(r.joints, {c[1], p0, p1, a0.CFrame, a1.CFrame:Inverse()})
		skeleton[p1] = true
	end
	local ch = m:FindFirstChild("ClassicHead")
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") and not skeleton[d] then
			local best, bd
			if d.Name == "BoldPlate" or (ch and (d == ch or d:IsDescendantOf(ch))) or d:FindFirstAncestorOfClass("Accessory") then best = head end
			if not best then
				for p in pairs(skeleton) do local k = (p.Position - d.Position).Magnitude; if not bd or k < bd then best, bd = p, k end end
			end
			table.insert(r.extras, {d, best, best.CFrame:ToObjectSpace(d.CFrame)})
		end
		if d:IsA("BasePart") then d.Anchored = true end
	end
	-- height of the root above the soles when standing straight
	local at = {[hrp] = CF()}
	for _, j in ipairs(r.joints) do at[j[3]] = at[j[2]] * j[4] * j[5] end
	local foot = m.LeftFoot
	r.height = -(at[foot].Position.Y - foot.Size.Y / 2) - 0.1
	return r
end
function B.stepOf(t, phase) return sin(t * 6.2 + phase) end
-- the CFrame at a figure's feet, facing and tipped (the stone road; the stair set replaces it)
function B.place(f, step)
	local yaw, lie, walk = f("yaw") or 0, f("lie") or 0, f("walk") or 0
	local s = f("s") and f("s") or (B.s + f("ds"))
	local feet = P.at(s, f("x"), 0) + V3(0, (f("h") or 0) + math.abs(step) * 0.14 * walk + 0.7 * lie, 0)
	local tip = (rad(90) + P.A * math.cos(rad(yaw))) * lie
	return CFrame.lookAt(feet, feet + V3(0, 0, 1)) * ang(0, yaw) * CFrame.Angles(tip, 0, 0)
end
local function drive(r, keys, t, phase)
	local a, b, u = span(keys, t)
	local function f(name) return lerp(a[name], b[name], u) end
	local e = u * u * (3 - 2 * u)
	local lie = f("lie") or 0
	local walk, heave, shiver = f("walk") or 0, f("heave") or 0, f("shiver") or 0
	local pa, pb = a.pose or {}, b.pose or {}
	local function joint(name)
		local x, y = pa[name] or CF(), pb[name] or CF()
		return x:Lerp(y, e)
	end
	local step = B.stepOf(t * (f("cad") or 1), phase)   -- cad: step rate (Mom runs at 1.8); change it only with a jump (a cut), or the legs skip
	local rootCF = B.place(f, step, a) * CF(0, r.height, 0)
	local extra = {
		LeftHip = ang(26 * step * walk), RightHip = ang(-26 * step * walk),
		LeftKnee = ang(-18 * math.max(0, -step) * walk), RightKnee = ang(-18 * math.max(0, step) * walk),
		Waist = ang(4 * sin(t * 3.4 + phase) * heave, 0, 0),
		Neck = ang(2.5 * sin(t * 2.3 + phase) * (1 - lie)),
		LeftShoulder = ang(3 * sin(t * 3.4 + phase) * heave + 5 * math.noise(t * 13, phase) * shiver),
		RightShoulder = ang(-3 * sin(t * 3.4 + phase) * heave + 5 * math.noise(t * 13, phase + 4) * shiver),
		LeftElbow = ang(14 * math.noise(t * 11, phase + 8) * shiver), RightElbow = ang(14 * math.noise(t * 11, phase + 9) * shiver),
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
	-- face
	local preset = (u < 1 and a.face) or b.face
	local ch = r.m:FindFirstChild("ClassicHead")
	if ch and preset then
		if r.preset ~= preset then r.preset = preset; BF.apply(ch, preset, 0) end
		local open = 0
		for _, w in ipairs(story.talk[r.m.Name] or {}) do
			if t >= w[1] and t < w[2] then open = 0.25 + 0.75 * math.abs(sin((t - w[1]) * 13)) end
		end
		BF.setOpen(ch, open)
		BF.setBlink(ch, (a.eyesShut == 1 and u < 1) or b.eyesShut == 1 and u >= 1 or (t > 1.2 and ((t + phase * 0.7) % 3.1) < 0.12)) -- never blink on frame 1
	end
end
-- the live head position (camera keys aim at it)
function B.head(name)
	local r = rigs[name]
	return r.world and r.world[r.head].Position or r.head.Position
end
function B.hand(name, side)
	local r = rigs[name]
	local h = r.m[(side or "Right") .. "Hand"]
	return r.world and r.world[h].Position or h.Position
end

---------------------------------------------------------------- the crowd (every other figure)
local crowd = {}
local function member(m, i)
	local min, max = V3(1e9, 1e9, 1e9), V3(-1e9, -1e9, -1e9)
	local list = {}
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then
			list[#list + 1] = d
			local p, h = d.Position, d.Size / 2
			min = V3(math.min(min.X, p.X), math.min(min.Y, p.Y - h.Y), math.min(min.Z, p.Z))
			max = V3(math.max(max.X, p.X), math.max(max.Y, p.Y + h.Y), math.max(max.Z, p.Z))
		end
	end
	local feet = V3((min.X + max.X) / 2, min.Y, (min.Z + max.Z) / 2)
	local hrp = m:FindFirstChild("HumanoidRootPart")
	if hrp then feet = V3(hrp.Position.X, min.Y, hrp.Position.Z) end
	local F = CFrame.lookAt(feet, feet + V3(0, 0, 1))
	local c = {F = F, bits = {}, phase = i * 1.73, delay = (i * 0.37) % 0.9}
	local near = feet.Z > P.at(base - 40, 0, 0).Z -- only the rows near the stone step; the rest sway whole
	local hips = {}
	for _, side in ipairs({"Left", "Right"}) do
		local up = m:FindFirstChild(side .. "UpperLeg")
		if up then hips[side] = up.Position + V3(0, up.Size.Y / 2, 0) end
	end
	local leg = 0
	for _, d in ipairs(list) do
		local side
		if not near then
		elseif d.Name:match("^Left.*Leg$") or d.Name == "LeftFoot" then side = 1
		elseif d.Name:match("^Right.*Leg$") or d.Name == "RightFoot" then side = -1
		elseif not hrp and math.abs(d.Size.X - 0.95) < 0.01 then leg += 1; side = leg == 1 and 1 or -1 end
		if side then
			local hip = hips[side == 1 and "Left" or "Right"] or (d.Position + d.CFrame.UpVector * d.Size.Y / 2)
			local H = F.Rotation + hip
			c.bits[#c.bits + 1] = {d, H:ToObjectSpace(d.CFrame), F:ToObjectSpace(H), side}
		else
			c.bits[#c.bits + 1] = {d, F:ToObjectSpace(d.CFrame)}
		end
	end
	return c
end
local function march(t)
	local K = story.crowd
	local walk, heave, back = val(K, t, "walk"), val(K, t, "heave"), val(K, t, "back")
	local lieAt = story.lieAt
	local delta = P.at(B.s, 0, 0) - P.at(base, 0, 0)
	for _, c in ipairs(crowd) do
		local ph = c.phase
		local step = sin(t * 6.2 + ph)
		local lie = math.clamp((t - lieAt - c.delay) / 0.65, 0, 1)
		lie = lie * lie
		local lean = rad(-5) * (0.5 + 0.5 * sin(t * 3.4 + ph)) * heave * (1 - lie) + rad(9) * back * (1 - lie) + (rad(90) + P.A) * lie
		local F = c.F + delta + V3(0, math.abs(step) * 0.16 * walk + 0.7 * lie, 0)
		local body = F * CFrame.Angles(lean, 0, 0)
		local leg = rad(24) * step * walk * (1 - lie)
		for _, b in ipairs(c.bits) do
			if b[4] then put(b[1], body * b[3] * CFrame.Angles(leg * b[4], 0, 0) * b[2])
			else put(b[1], body * b[2]) end
		end
	end
end

---------------------------------------------------------------- the stone: travel, teeter, spin, eyes, mouth
local stone = {}
local function setupStone()
	local g = root.Stone
	local centre = P.at(base, 0, P.R - 0.5)
	stone.centre = centre
	stone.bits, stone.eyes, stone.mouth, stone.lids = {}, {}, {}, {}
	for _, d in ipairs(g:GetDescendants()) do
		if d:IsA("BasePart") then
			local bit = {p = d, cf = d.CFrame - centre, size = d.Size}
			stone.bits[#stone.bits + 1] = bit
			if d.Name == "Eye" or d.Name == "Pupil" then stone.eyes[#stone.eyes + 1] = bit end
			if d.Name == "Brow" then bit.brow = true end
			if d.Name == "Mouth" then stone.mouth[#stone.mouth + 1] = bit end
			if d.Name == "Fang" then bit.fang = true end
		end
	end
	for _, bit in ipairs(stone.eyes) do
		if bit.p.Name == "Eye" then
			local lid = Instance.new("Part"); lid.Name = "Lid"; lid.Anchored = true; lid.CanCollide = false; lid.CanQuery = false
			lid.Color = C3(112, 98, 90); lid.Material = Enum.Material.Slate; lid.Size = V3(3.2, 2.2, 1.3)
			local m = Instance.new("SpecialMesh"); m.MeshType = Enum.MeshType.Sphere; m.Parent = lid
			lid.Parent = workspace
			stone.lids[#stone.lids + 1] = {p = lid, eye = bit}
		end
	end
	table.sort(stone.mouth, function(x, y) return x.cf.X < y.cf.X end)
end
local function moveStone(t)
	local K = story.stone
	local open, frown, smile, glow = val(K, t, "eyes"), val(K, t, "frown"), val(K, t, "smile"), val(K, t, "glow")
	local teeter, gaze = val(K, t, "teeter"), val(K, t, "gaze")
	local mouth = 0
	for _, w in ipairs(story.talk.Stone or {}) do
		if t >= w[1] and t < w[2] then mouth = 0.25 + 0.75 * math.abs(sin((t - w[1]) * 11) * math.cos((t - w[1]) * 4)) end
	end
	local centre = P.at(B.s, 0, P.R - 0.5)
	local pivot = P.at(B.s, 0, 0)
	local tip = CF(pivot) * CFrame.Angles(rad(teeter), 0, 0) * CF(-pivot)
	local eyeAt = {}
	for _, bit in ipairs(stone.bits) do
		local cf = bit.cf + centre
		local p = bit.p
		if bit.brow then cf = cf + V3(0, -0.45 * frown + 0.5 * math.max(0, open - 1), 0)
		elseif p.Name == "Eye" or p.Name == "Pupil" then
			p.Size = V3(bit.size.X, math.max(0.05, bit.size.Y * open), bit.size.Z)
			if p.Name == "Pupil" then cf = cf + V3(0.7 * gaze, 0.45 * gaze, 0) end -- eyes slide up and aside, to the drop behind it
			local l = p:FindFirstChildOfClass("PointLight"); if l then l.Brightness = 1.4 * glow * math.min(open, 1) end
		end
		local i = table.find(stone.mouth, bit)
		if i then
			local k = (i - (#stone.mouth + 1) / 2) / ((#stone.mouth - 1) / 2) -- -1..1 across the mouth
			local w = 1 - k * k * 0.8
			p.Size = V3(bit.size.X, bit.size.Y * (1 + 2.4 * mouth * w), bit.size.Z)
			cf = cf * CF(0, -0.55 * mouth * w + 1.1 * smile * k * k, 0)
		elseif bit.fang then
			local k = (cf.Position.X - centre.X) / 4
			cf = cf + V3(0, 1.1 * smile * k * k + 0.15 * mouth, 0)
		end
		cf = tip * cf
		if p.Name == "Eye" then eyeAt[bit] = cf end
		put(p, cf)
	end
	for _, l in ipairs(stone.lids) do
		local shut = math.clamp(1 - open, 0, 1)
		l.p.Transparency = shut < 0.03 and 1 or 0
		local h = 0.2 + 2.1 * shut
		l.p.Size = V3(3.2, h, 1.35)
		put(l.p, eyeAt[l.eye] * CF(0, 1.1 - h / 2, -0.3))
	end
	B.eyes = P.at(B.s - 17, 0, 11)
end

---------------------------------------------------------------- logs, the baby block, dust
local logs, dust = {}, {}
local function part(name, size, color, mat, shape)
	local p = Instance.new("Part"); p.Name = name; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Size = size; p.Color = color; p.Material = mat; if shape then p.Shape = shape end
	p.Parent = workspace
	return p
end
local function setupProps()
	for i = 1, 8 do
		logs[i] = part("Log", V3(23, 1.7, 1.7), C3(146 + i * 5 % 20, 98, 56), Enum.Material.Wood, Enum.PartType.Cylinder)
	end
	logs.carry = part("CarryLog", V3(5.5, 1.1, 1.1), C3(160, 108, 62), Enum.Material.Wood, Enum.PartType.Cylinder)
	for i, v in ipairs({{-7, -11}, {0, -12}, {7, -11}, {-5, -26}, {4, -24}, {0, -9}}) do
		local a = part("DustSource", V3(5, 0.4, 3), C3(0, 0, 0), Enum.Material.SmoothPlastic)
		a.Transparency = 1
		local e = Instance.new("ParticleEmitter")
		e.Texture = "rbxasset://textures/particles/smoke_main.dds"; e.Color = ColorSequence.new(C3(214, 186, 146))
		e.LightInfluence = 1; e.Lifetime = NumberRange.new(0.6, 1.3); e.Speed = NumberRange.new(1.5, 4); e.SpreadAngle = Vector2.new(50, 50)
		e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 2.4)})
		e.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(1, 1)})
		e.RotSpeed = NumberRange.new(-40, 40); e.Rate = 0; e.Parent = a
		dust[i] = {a = a, e = e, x = v[1], ds = v[2]}
	end
end
local function props(t)
	local K = story.props
	local rate = val(K, t, "dust")
	for _, d in ipairs(dust) do
		d.e.Rate = 7 * rate
		put(d.a, CF(B.road(d.ds, d.x, 0.3)))
	end
	-- road logs: from story.logAt they drop in one after another ahead of and under the stone, then turn as it travels
	local s0 = story.logS
	for i = 1, 8 do
		local born = story.logAt + (i - 1) * 0.14
		local fall = math.clamp((t - born) / 0.35, 0, 1)
		local s = s0 - 15 + (i - 1) * 7
		local spin = (B.s - s0) / 0.85 * (t >= story.rollAt and 1 or 0)
		local cf = CF(P.at(s, 0, 0.85 + (1 - fall * fall) * 9)) * CFrame.Angles(spin, 0, 0)
		if t < born or t >= story.logGone then cf = CF(P.at(s, 0, -30)) end
		put(logs[i], cf)
	end
	local c = story.carry
	if t >= c[1] and t < c[2] and rigs.Sam.world then
		local a, b = B.hand("Sam", "Left"), B.hand("Sam", "Right")
		put(logs.carry, CFrame.lookAt((a + b) / 2, b) * ang(0, 90))
	else
		put(logs.carry, CF(P.at(s0, 0, -40)))
	end
end
-- the baby: held in Juno's arms, lifted to her lips, then slid along the road until it wedges under the stone
local baby, babyBits, wedge = nil, {}, nil
local function setupBaby()
	baby = root.Crew:FindFirstChild("Baby")
	assert(baby, "B3A: build the set again (no Baby model)")
	for _, d in ipairs(baby:GetDescendants()) do
		if d:IsA("BasePart") then d.Anchored = true; babyBits[#babyBits + 1] = {d, baby.PrimaryPart.CFrame:ToObjectSpace(d.CFrame)} end
	end
end
local function moveBaby(t)
	local K = story.block
	local lift, slide = val(K, t, "kiss"), val(K, t, "slide")
	local w = rigs.Juno.world
	local torso, head = w[rigs.Juno.m.UpperTorso], w[rigs.Juno.head]
	local held = torso * CF(0, -0.15, -1.25)
	local kiss = head * CF(0, -1.25, -1.05) * ang(15)
	local cf = held:Lerp(kiss, lift)
	if slide > 0 then
		local ws, wx = story.wedge[1], story.wedge[2]
		local function at(x) return CFrame.lookAt(P.at(ws, x, 0.8), P.at(ws, x - 10, 0.8)) end -- face out, toward the side camera
		local goal, mid = at(wx), at(wx - 3.2)
		cf = slide < 0.4 and cf:Lerp(mid, slide / 0.4) or mid:Lerp(goal, (slide - 0.4) / 0.6)
	end
	B.block = cf.Position
	for _, x in ipairs(babyBits) do put(x[1], cf * x[2]) end
end

---------------------------------------------------------------- shared with other B3 sets
B.span, B.snap, B.drive = span, snap, drive
function B.setStory(s) story = s end
function B.add(m)
	local r = rig(m)
	rigs.list = rigs.list or {}
	rigs[m.Name] = r; table.insert(rigs.list, r)
	return r
end
B.rigs, B.put = rigs, put
function B.begin() n = 0 end
function B.mark() return n end
function B.shift(from, to, offset) for i = from + 1, to do cfs[i] += offset end end
function B.flush()
	for i = n + 1, #parts do parts[i], cfs[i] = nil, nil end
	workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
end

---------------------------------------------------------------- run
local function now()
	local go = workspace:GetAttribute("Go")
	local from = workspace:GetAttribute("From") or 0
	local t = go and (workspace:GetServerTimeNow() - go + from) or from
	local hold = workspace:GetAttribute("Hold")
	if hold then t = math.min(t, hold) end
	return t
end
B.now = now
local look
local nearTop = {}
local sign   -- kept: once unparented it can no longer be found by name
local function step()
	local raw = now()
	workspace:SetAttribute("ClockT", raw) -- DirectorCam cuts on this same value: two clock reads could disagree by a frame
	local t = math.max(0, raw)
	B.t = t
	B.s = val(story.stone, t, "s")
	local name = span(story.light, t).look
	if name ~= look then
		look = name
		P.light(name)
		Lighting:SetAttribute("Fill", story.fill[name])
	end
	n = 0
	for i, r in ipairs(rigs.list) do drive(r, story.actors[r.m.Name], t, i * 2.1) end
	march(t)
	moveStone(t)
	props(t)
	moveBaby(t)
	B.flush()
	-- one side shot needs the near pillar, flag and lamp out of the way
	local h = story.hideNear
	for _, d in ipairs(nearTop) do d.LocalTransparencyModifier = (t >= h[1] and t < h[2]) and 1 or 0 end
	-- the rule sign belongs to the opening only
	if sign then sign.Parent = t < story.signUntil and root.Crew or nil end
	-- camera shake: story.shakes = {{t, strength, length}}
	local a = 0.02
	for _, k in ipairs(story.shakes) do
		if t >= k[1] and t < k[1] + k[3] then a += k[2] * (1 - (t - k[1]) / k[3]) end
	end
	B.shake = V3(math.noise(t * 11, 1.5), math.noise(t * 11, 7.5), math.noise(t * 11, 3.5)) * a
end
-- face plates float in front of the head: hide one seen from the side (DirectorCam does this for the cast only)
local function edges()
	local C = workspace.CurrentCamera.CFrame.Position
	for _, r in ipairs(rigs.list) do
		local pl = r.head:FindFirstChild("BoldPlate"); local g = pl and pl:FindFirstChild("Bold")
		if g then
			local d = r.head.CFrame.LookVector:Dot((C - r.head.Position).Unit)
			g.Enabled = d > (g.Enabled and 0.72 or 0.78)
		end
	end
end

B.edges = edges

function B.start(s)
	story = s
	root = workspace:WaitForChild("Set"):WaitForChild("B3P", 30)
	assert(root, "B3A: workspace.Set.B3P is missing (build it in Edit)")
	base = root:GetAttribute("S")
	B.s = base
	task.wait(1) -- StreamingEnabled is off; give the last parts a moment
	for _, k in pairs(story.actors) do prepare(k) end
	for _, k in ipairs({"stone", "crowd", "props", "block", "light"}) do prepare(story[k]) end
	for _, k in pairs(story.actors) do snap(k, T.beats) end
	for _, k in ipairs({"stone", "crowd", "props", "block"}) do snap(story[k], T.beats) end
	rigs.list = {}
	for i, m in ipairs(root.Crew:GetChildren()) do
		if story.actors[m.Name] then
			local ch = m:FindFirstChild("ClassicHead")
			if ch and story.actors[m.Name][1].face then BF.apply(ch, story.actors[m.Name][1].face, 0) end
			local r = rig(m)
			rigs[m.Name] = r; rigs.list[#rigs.list + 1] = r
		elseif m:IsA("Model") and m.Name ~= "Sign" and m.Name ~= "Baby" and m.Name ~= "LogPile" then
			crowd[#crowd + 1] = member(m, i)
		end
	end
	for name in pairs(story.actors) do assert(rigs[name], "B3A: no figure " .. name) end
	for _, d in ipairs(root:GetDescendants()) do if d:IsA("BasePart") then d.CanQuery = false end end -- keep the camera guard off the set
	local pile = root.Crew:FindFirstChild("LogPile") -- stays put on the road where Sam raids it
	if pile then pile:PivotTo(pile:GetPivot() + (P.at(story.pile[1], story.pile[2]) - P.at(base - 24, -15))) end
	for _, c in ipairs(root.Land:GetChildren()) do
		if c.Name == "Pillar" or c.Name == "Pole" or c.Name == "Flag" or c.Name == "TopLamp" then
			local p = c:IsA("BasePart") and c.Position or c:GetPivot().Position
			if p.X < 0 then
				for _, d in ipairs({c, table.unpack(c:GetDescendants())}) do if d:IsA("BasePart") then nearTop[#nearTop + 1] = d end end
			end
		end
	end
	sign = root.Crew:FindFirstChild("Sign")
	setupStone(); setupProps(); setupBaby()
	step()
	B.ready = true
	Run:BindToRenderStep("B3A", Enum.RenderPriority.Camera.Value, step)
	Run:BindToRenderStep("B3AFaces", Enum.RenderPriority.Camera.Value + 3, edges)
	print(string.format("[B3A] ready: %d acted, %d crowd, %d parts moved", #rigs.list, #crowd, n))
end
return B
