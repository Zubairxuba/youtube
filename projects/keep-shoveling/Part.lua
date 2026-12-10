-- "Keep Shoveling" (16 lines, 29 beats, B4 arm B). Set SH (one snowy street, the hill, the giant); all motion and light on the client (SHM). Plan: PLAN.md.
-- Street frame (SH.lua): x right, z toward the camera, y up from the snow top. Everybody faces +z (the camera) at yaw 0.
-- Spots: PORCH (0, 0) in front of Sam's porch (rule sign over the door behind); GAP (17.5, 3) in the street where the hill road comes
-- down (the giant on the crest behind, ~8 deg right of the axis); RAMP foot (16, -2..-10.5); CHURCH (-46, 2); LEOH (-26, 0); SAGEH (36, 3).
local RS = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local T = require(RS:WaitForChild("Timeline"))
local V3, CF, rad = Vector3.new, CFrame.new, math.rad

local SPEC = {SET_KEEP = {"SH"}}
if not Run:IsClient() then
	for i = 1, 16 do SPEC[i] = {beats = {}} end
	return SPEC
end

local B = require(RS:WaitForChild("SHM"))
local SH = require(RS:WaitForChild("SH"))
local O = B.O
local TOP = SH.TOP
local function L(n, d) return T.shots[n].start + (d or 0) end
local function E(id, d) return T.ev[id] + (d or 0) end
local function BT(line, k)
	for _, b in ipairs(T.beats) do if b.line == line and b.k == k then return b.start end end
	error("no beat " .. line .. "." .. k)
end
local function A(x, y, z) return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0)) end
local function W(x, y, z) return O + V3(x, y, z) end
local function sm(u) u = math.clamp(u, 0, 1); return u * u * (3 - 2 * u) end

---------------------------------------------------------------- poses (R15 joints; +X on a shoulder or hip swings forward, + on Waist leans forward, - on Neck looks up)
local PO = {}
PO.stand = {}
PO.digA = {Waist = A(16), Neck = A(-10), LeftShoulder = A(40, 0, -6), RightShoulder = A(48, 0, 6), LeftElbow = A(30), RightElbow = A(20), LeftHip = A(-10), RightHip = A(14), LeftKnee = A(-20), RightKnee = A(-24)}
PO.fling = {Waist = A(-8, 22, 0), Neck = A(-4), LeftShoulder = A(110, 0, -30), RightShoulder = A(125, 0, 30), LeftElbow = A(20), RightElbow = A(10)}
PO.blow = {Neck = A(8), LeftShoulder = A(118, 0, 24), RightShoulder = A(118, 0, -24), LeftElbow = A(72), RightElbow = A(72)}
PO.lookUp = {Waist = A(-6), Neck = A(-26), LeftShoulder = A(12, 0, -8), RightShoulder = A(12, 0, 8)}
PO.lookDown = {Waist = A(10), Neck = A(24), LeftShoulder = A(20, 0, -10), RightShoulder = A(20, 0, 10), LeftElbow = A(20), RightElbow = A(20)}
PO.holdChunk = {Waist = A(6), Neck = A(16), LeftShoulder = A(70, 0, 10), RightShoulder = A(70, 0, -10), LeftElbow = A(60), RightElbow = A(60)}
PO.pointUp = {Neck = A(-14), LeftShoulder = A(20, 0, -12), RightShoulder = A(150, 0, -14), RightElbow = A(6)}
PO.thumb = {Neck = A(-6), LeftShoulder = A(10, 0, -10), RightShoulder = A(150, 0, 12), RightElbow = A(85)}
PO.drag = {Waist = A(20), LeftShoulder = A(60, 0, -8), RightShoulder = A(60, 0, 8), LeftElbow = A(30), RightElbow = A(30), LeftHip = A(-14), RightHip = A(12)}
PO.shock = {Waist = A(-6), Neck = A(-6), LeftShoulder = A(35, 0, -30), RightShoulder = A(35, 0, 30), LeftElbow = A(20), RightElbow = A(20)}
PO.yell = {Waist = A(8), Neck = A(-10), LeftShoulder = A(150, 0, -20), RightShoulder = A(150, 0, 20), LeftElbow = A(14), RightElbow = A(14)}
PO.throwDown = {Waist = A(24), Neck = A(6), LeftShoulder = A(30, 0, -12), RightShoulder = A(20, 0, 12), LeftElbow = A(10), RightElbow = A(10)}
PO.lean = {Waist = A(8), Neck = A(-6), LeftShoulder = A(70, 0, -6), RightShoulder = A(70, 0, 6), LeftElbow = A(50), RightElbow = A(50)}
PO.still = {LeftShoulder = A(4, 0, -4), RightShoulder = A(4, 0, 4)}
PO.sunUp = {Neck = A(-22), Waist = A(-4), LeftShoulder = A(30, 0, -34), RightShoulder = A(30, 0, 34), LeftElbow = A(10), RightElbow = A(10)}
PO.cheer = {LeftShoulder = A(170, 0, -20), RightShoulder = A(170, 0, 20)}

local PARK = {}
for i, n in ipairs({"Sam", "Dad", "Mom", "Grandpa", "Juno", "Leo"}) do PARK[n] = {x = -70 + i * 5, z = 45} end
local function key(list, t, f) f[1] = t; list[#list + 1] = f end
local function jump(list, t, f) list[#list + 1] = {t}; f[1] = t; list[#list + 1] = f end
local function park(list, name, t) jump(list, t, {x = PARK[name].x, z = PARK[name].z, h = 0, yaw = 0, pose = PO.stand, heave = 0}) end
-- the shoveling cycle: dig (0) .. fling (1); poses and the blade point both follow cycleF
local function cycleF(t, t0, P)
	local u = ((t - t0) % P) / P
	if u < 0.45 then return 0 elseif u < 0.62 then return sm((u - 0.45) / 0.17) elseif u < 0.8 then return 1 else return 1 - sm((u - 0.8) / 0.2) end
end
local function cycle(list, t0, t1, P)
	local k = 0
	while t0 + k * P < t1 do
		local s = t0 + k * P
		key(list, s, {pose = PO.digA}); key(list, s + 0.45 * P, {pose = PO.digA}); key(list, s + 0.62 * P, {pose = PO.fling}); key(list, s + 0.8 * P, {pose = PO.fling})
		k += 1
	end
end
local function stable(list)
	for i, r in ipairs(list) do r.__i = i end
	table.sort(list, function(a, b) if a[1] ~= b[1] then return a[1] < b[1] end return a.__i < b.__i end)
	for _, r in ipairs(list) do r.__i = nil end
end

---------------------------------------------------------------- spots
local PORCH, GAP, RAMPF, CHURCH, LEOH, SAGEH = {x = 0, z = 0}, {x = 17.5, z = 3}, {x = 13.5, z = 0}, {x = -46, z = 2}, {x = -26, z = 0}, {x = 36, z = 3}
local DOOR = workspace.Set.SH.FM_DOORSIGN.Mark.Position - O       -- the giant's door (local)
local AT_DOOR = {x = DOOR.X - 1, z = DOOR.Z + 16, h = TOP}         -- line 16.2: Sam on the giant's driveway, the door sign over his shoulder
local P1, P3 = 0.8, 0.6                                           -- Sam's and Dad's shoveling periods

---------------------------------------------------------------- the people
local sam = {{0, x = PORCH.x, z = PORCH.z, h = 0, yaw = 0, pose = PO.digA, mood = "determined", heave = 0}}
cycle(sam, 0.05, BT(2, 1), P1)
jump(sam, BT(2, 1), {x = PORCH.x, z = PORCH.z, pose = PO.blow, mood = "worried"})
key(sam, E("blow2", 0.6), {pose = PO.blow}); key(sam, E("crept2", -0.1), {pose = PO.lookDown, mood = "worried"})
key(sam, E("crept2", 0.25), {z = PORCH.z + 1.0, pose = PO.shock, mood = "scared"})
park(sam, "Sam", BT(3, 1))
jump(sam, BT(4, 1), {x = 0.0, z = 0.0, pose = PO.lookUp, mood = "worried", heave = 1})
park(sam, "Sam", BT(5, 1))
jump(sam, BT(6, 1), {x = GAP.x, z = GAP.z, pose = PO.stand, mood = "neutral", heave = 0})
key(sam, E("landed6", -0.15), {pose = PO.stand}); key(sam, E("landed6", 0.15), {pose = PO.lookDown, mood = "shocked"})
jump(sam, BT(6, 2), {pose = PO.holdChunk, mood = "suspicious"})
key(sam, E("warm6", 0.1), {mood = "shocked"})
jump(sam, BT(7, 1), {pose = PO.holdChunk, mood = "suspicious"}); key(sam, E("looked7", 0.3), {pose = PO.lookUp, mood = "worried"})
jump(sam, BT(7, 2), {pose = PO.shock, mood = "scared"})
jump(sam, BT(8, 1), {x = GAP.x, z = GAP.z, pose = PO.pointUp, mood = "angry"}); key(sam, E("yelled8", 0.2), {pose = PO.yell, mood = "angry"})
key(sam, BT(8, 2) - 0.25, {pose = PO.yell})
jump(sam, BT(8, 2), {x = RAMPF.x, z = RAMPF.z, pose = PO.drag, mood = "determined"})
key(sam, E("ramp8", 0.3), {pose = PO.stand, mood = "grin"})
park(sam, "Sam", BT(9, 1))
jump(sam, BT(10, 1), {x = GAP.x, z = GAP.z, pose = PO.stand, mood = "worried"}); key(sam, E("scowled10", 0.2), {pose = PO.shock, mood = "scared"})
park(sam, "Sam", BT(10, 2))
jump(sam, BT(11, 1), {x = SAGEH.x, z = SAGEH.z, pose = PO.shock, mood = "scared"}); key(sam, E("drifts11", 0.3), {pose = PO.yell, mood = "shocked"})
park(sam, "Sam", BT(11, 2))
jump(sam, BT(12, 1), {x = GAP.x, z = GAP.z, pose = PO.yell, mood = "angry"}); key(sam, E("screamed12", 0.25), {pose = PO.throwDown, mood = "angry"})
key(sam, E("screamed12", 0.55), {pose = PO.stand, mood = "determined"})
park(sam, "Sam", BT(12, 2))
jump(sam, BT(13, 1), {x = LEOH.x, z = LEOH.z, pose = PO.still, mood = "worried", heave = 1})
key(sam, E("climbed13", 0.4), {mood = "scared"})
park(sam, "Sam", BT(13, 2))
jump(sam, BT(14, 1), {x = GAP.x, z = GAP.z, pose = PO.still, mood = "worried", heave = 1}); key(sam, E("yawned14", 0.2), {mood = "suspicious"})
key(sam, BT(14, 2) + 0.1, {pose = PO.lookUp, mood = "suspicious"}); key(sam, E("inside14", 0.4), {pose = PO.stand, mood = "grin", heave = 0})
jump(sam, BT(15, 1), {pose = PO.sunUp, mood = "grin"}); key(sam, E("sun15", 0.3), {pose = PO.cheer, mood = "grin"})
jump(sam, BT(16, 1), {x = GAP.x, z = GAP.z, pose = PO.stand, mood = "grin"}); key(sam, E("door16", -0.2), {pose = PO.lookUp, mood = "suspicious"})
jump(sam, BT(16, 2), {x = AT_DOOR.x, z = AT_DOOR.z, h = AT_DOOR.h, pose = PO.lookUp, mood = "shocked"})
key(sam, E("sign16", 0.6), {mood = "stare"})

local dad = {{0, x = PARK.Dad.x, z = PARK.Dad.z, h = 0, yaw = 0, pose = PO.stand, mood = "determined", heave = 0}}
jump(dad, BT(3, 1), {x = PORCH.x, z = PORCH.z, pose = PO.digA, mood = "angry"})
cycle(dad, BT(3, 1), BT(4, 1), P3)
key(dad, E("hat3", 0.15), {mood = "shocked"})
park(dad, "Dad", BT(4, 1))
jump(dad, BT(10, 2), {x = GAP.x, z = GAP.z, pose = PO.lookUp, mood = "scared", heave = 1})
park(dad, "Dad", BT(11, 1))
jump(dad, BT(12, 2), {x = PORCH.x, z = PORCH.z, pose = PO.digA, mood = "worried", heave = 0}); key(dad, BT(12, 2) + 0.9, {pose = PO.stand, mood = "worried"})
park(dad, "Dad", BT(13, 1))

local mom = {{0, x = PARK.Mom.x, z = PARK.Mom.z, h = 0, yaw = 0, pose = PO.stand, mood = "determined", heave = 0}}
jump(mom, BT(9, 1), {x = RAMPF.x, z = RAMPF.z, pose = PO.digA, mood = "determined"})
cycle(mom, BT(9, 1), BT(9, 2), 0.7)
park(mom, "Mom", BT(9, 2))
jump(mom, BT(13, 2), {x = PORCH.x, z = PORCH.z, pose = PO.still, mood = "worried", heave = 1}); key(mom, E("nothing13", 0.2), {mood = "suspicious"})
park(mom, "Mom", BT(14, 1))

local leo = {{0, x = PARK.Leo.x, z = PARK.Leo.z, h = 0, yaw = 0, pose = PO.stand, mood = "determined", heave = 0}}
jump(leo, BT(9, 2), {x = 19.5, z = 0, pose = PO.digA, mood = "grin"})
cycle(leo, BT(9, 2), BT(10, 1), 0.6)
park(leo, "Leo", BT(10, 1))

local grandpa = {{0, x = PARK.Grandpa.x, z = PARK.Grandpa.z, h = 0, yaw = 0, pose = PO.stand, mood = "neutral", heave = 0}}
jump(grandpa, BT(5, 1), {x = GAP.x, z = GAP.z, pose = PO.stand, mood = "suspicious"}); key(grandpa, E("swears5", 0.1), {pose = PO.thumb, mood = "sly"})
park(grandpa, "Grandpa", BT(6, 1))
jump(grandpa, BT(11, 2), {x = CHURCH.x, z = CHURCH.z, pose = PO.lookUp, mood = "worried"}); key(grandpa, E("bell11", 0.3), {pose = PO.shock, mood = "shocked"})
park(grandpa, "Grandpa", BT(12, 1))

local juno = {{0, x = PARK.Juno.x, z = PARK.Juno.z, h = 0, yaw = 0, pose = PO.stand, mood = "neutral", heave = 0}}
for _, l in ipairs({sam, dad, mom, leo, grandpa}) do stable(l) end

---------------------------------------------------------------- the Drift (porch snowbank with coal eyes); s = width scale, sy = extra height
local function drift(t)
	local d = {x = 2.4, z = -3.5, s = 1.5, sy = 1.9, open = 0, blink = 0, yaw = -10, vis = 1}
	if t < 0.8 then d.blink = 1 - sm((t - 0.3) / 0.5) end                    -- the coal eyes open by 0.8 s
	if t > E("eyes1", -0.1) and t < E("eyes1", 0.8) then d.open = 0.6 * math.sin(math.pi * (t - E("eyes1", -0.1)) / 0.9) end
	if t >= BT(2, 2) and t < BT(3, 1) then                                   -- it creeps up onto the step, rising to Sam's chest
		local u = sm((t - E("crept2", -0.3)) / 0.8)
		d.x, d.z, d.sy = 2.4 - 0.4 * u, -3.5 + 1.0 * u, 1.9 + 0.4 * u
	end
	if t >= BT(3, 1) then                                                     -- Dad shovels it back: smaller and further back
		local u = sm((t - E("shoveled3", 0)) / 0.9)
		d.x, d.z, d.s, d.sy = 2.0 + 0.6 * u, -2.5 - 1.7 * u, 1.5 - 0.3 * u, 2.3 - 0.4 * u
	end
	if t >= BT(13, 2) then                                                    -- beside Mom, chest-high, it only blinks
		d.x, d.z, d.s, d.sy = 2.5, -3.8, 1.5, 2.2
		local b = E("nothing13", 0.1)
		if t > b and t < b + 0.3 then d.blink = math.sin(math.pi * (t - b) / 0.3) end
	end
	if t >= E("sun15") then d.sy = 2.2 - 1.6 * sm((t - E("sun15")) / 1.6) end   -- it melts in the sun
	return d
end

---------------------------------------------------------------- the giant (on his driveway at x 36; faces the town)
local G0 = {x = SH.GX, z = SH.GZ}
local GP1, GP2 = 1.6, 0.8                                    -- shovel period before / after the scowl
local GT0, GT2 = BT(7, 2), E("twice10", 0)
local function gcycle(t)                                     -- 0 = blade down on the drive, 1 = flung up over his shoulder toward town
	if t < GT2 then return cycleF(t, GT0, GP1) end
	return cycleF(t, GT2, GP2)
end
local function giant(t)
	local g = {x = G0.x, z = G0.z, yaw = 0, arm = 0, lean = 0, legL = 0, legR = 0, brow = 0, yawn = 0, tilt = 0, vis = 0}
	if t < GT0 then return g end
	g.vis = 1
	local c = gcycle(t)
	g.arm, g.lean = 20 + 110 * c, 14 - 18 * c
	local sc = E("scowled10", -0.1)
	if t >= sc and t < GT2 then                               -- the scowl: shovel slammed down, a stomp, a hard forward lean
		local u = (t - sc) / (GT2 - sc)
		g.arm, g.lean, g.brow = 8, 16 + 6 * math.sin(math.min(1, u * 3) * math.pi), 28
		g.legR = -18 * math.sin(math.min(1, u * 2.5) * math.pi)
	end
	if t >= sc then g.brow = 28 end
	local lean = E("leaned14", -0.1)
	if t >= lean then                                         -- leans on his shovel, yawns
		local u = sm((t - lean) / 0.5)
		g.arm, g.lean, g.brow = 30, -4 * u, 28 * (1 - u)
		local y = E("yawned14", -0.1)
		if t >= y then g.yawn = math.sin(math.pi * math.clamp((t - y) / 1.0, 0, 1)); g.tilt = 14 * g.yawn end
	end
	local go = BT(14, 2) + 0.1
	if t >= go then                                           -- turns and walks to his doorstep, then in on "inside"
		local u = math.clamp((t - go) / (E("inside14", 0.35) - go), 0, 1)
		g.yaw = 180 * sm(math.min(1, u * 3))
		g.z = G0.z - (G0.z - (DOOR.Z + 3)) * sm(u)
		g.x = G0.x + (DOOR.X - G0.x) * sm(u)
		g.legL, g.legR = 22 * math.sin(t * 7), -22 * math.sin(t * 7)
		g.arm, g.yawn, g.tilt = 10, 0, 0
		if u >= 1 then g.vis = 0 end
	end
	return g
end

---------------------------------------------------------------- props
-- a shovel: the handle runs from the blade point Bp through the right hand and 0.6 beyond it (the shovel model's grip end is +Z 2.05 from its centre)
local function rootPt(owner, x, y, z) return B.root(owner) * V3(x, y, z) end
local function hold(owner, Bp)
	local h = B.handCF(owner, "Right").Position
	return CFrame.lookAt(h + (h - Bp).Unit * 0.6, Bp) * CF(0, 0, -2.05)
end
local DIG, FLING = V3(0.3, -2.9, -2.2), V3(1.6, 0.4, -1.2)     -- blade points in the owner's frame (front -Z; +X = screen-left)
local function digging(owner, t, t0, P) return hold(owner, B.root(owner) * DIG:Lerp(FLING, cycleF(t, t0, P))) end
local function resting(owner) return hold(owner, rootPt(owner, 1.0, -2.9, -0.9)) end
local PROPS = {}
local function owned(owner, keys, fn)
	return function(t)
		local x = keys[1].x
		for _, k in ipairs(keys) do if k[1] <= t and k.x then x = k.x end end
		if x == PARK[owner].x then return nil end           -- parked: no shovel in the town
		return fn(t)
	end
end
PROPS.ShovelSam = owned("Sam", sam, function(t)
	if t < BT(2, 1) then return digging("Sam", t, 0.05, P1) end
	if t >= E("screamed12", 0.25) and t < BT(12, 2) then return CF(W(GAP.x + 1.2, 0.15, GAP.z + 1.4)) * A(0, 30, 0) end   -- thrown down
	if t >= BT(12, 1) and t < E("screamed12", 0.25) then return resting("Sam") end
	return nil
end)
PROPS.ShovelDad = owned("Dad", dad, function(t)
	if t < BT(4, 1) then return digging("Dad", t, BT(3, 1), P3) end
	if t >= BT(12, 2) and t < BT(12, 2) + 0.9 then return digging("Dad", t, BT(12, 2) - 0.2, 1.8) end
	if t >= BT(12, 2) then return CF(W(PORCH.x - 1.3, 0.15, PORCH.z + 1.0)) * A(0, -20, 0) end   -- lowered to the snow
	return nil
end)
PROPS.ShovelMom = owned("Mom", mom, function(t) if t >= BT(9, 1) and t < BT(9, 2) then return digging("Mom", t, BT(9, 1), 0.7) end end)
PROPS.ShovelLeo = owned("Leo", leo, function(t) if t >= BT(9, 2) and t < BT(10, 1) then return digging("Leo", t, BT(9, 2), 0.6) end end)
PROPS.ShovelJuno = function() return nil end
PROPS.Hat = function(t)                                      -- Dad's hat: on his head, then off and up out of the frame
	if t < BT(3, 1) or t >= BT(4, 1) then return nil end
	local h = B.head("Dad")
	local f = E("hat3", 0)
	if t < f then return CF(h + V3(0, 1.05, -0.2)) end
	local u = t - f
	return CF(h + V3(-1.6 * u, 1.0 + 9 * u - 4 * u * u, 0.6 * u)) * A(u * 400, 0, u * 200)
end
PROPS.WarmChunk = function(t)                                -- falls past Sam's face onto his boots, then he holds it up
	if t < BT(6, 1) or t >= BT(7, 2) then return nil end
	local lf = E("landed6", 0)
	local feet = W(GAP.x + 0.4, 0.4, GAP.z + 0.9)
	if t < lf then local u = math.clamp((t - (lf - 0.45)) / 0.45, 0, 1); return CF(feet + V3(0, 9 * (1 - u * u), 0)) end
	if t < BT(6, 2) then return CF(feet) end
	local h = B.handCF("Sam", "Right").Position:Lerp(B.handCF("Sam", "Left").Position, 0.5)
	return CF(h + V3(0, -0.35, 0.45))   -- at chest height, below the face
end
PROPS.Plank = function(t)                                    -- Sam drags the plank onto the ramp
	if t < BT(8, 2) or t >= E("ramp8", 0.2) then return nil end
	local h = B.handCF("Sam", "Right").Position
	return CFrame.lookAt(h + V3(0, -0.2, 0), h + V3(2.6, -1.4, -2.8)) * CF(0, 0, -3.2)
end
local RAMP = CFrame.lookAt(W(16, 0.4, -2), W(16, 4.8, -10.5)) * CF(0, 0, -4.5)   -- low end in the street, high end toward the hill
PROPS.Ramp = function(t)
	if t < E("ramp8", 0.2) then return nil end
	return RAMP
end
PROPS.SnowWall = function(t)                                 -- the drift banks along the house fronts: below the windows, then past them
	local lv = 3.4
	if t >= BT(11, 1) then lv = 3.4 + 1.4 * sm((t - E("drifts11", 0)) / 1.2) end
	if t >= BT(13, 1) then lv = 4.8 + 5.8 * sm((t - E("climbed13", -0.3)) / 1.6) end
	return CF(W(-54, lv / 2, SH.HZ + 2.5)), V3(1, lv, 1)   -- the prop is anchored at its first (west) bank
end
PROPS.SnowWall2 = function(t)                                -- whole drifts come down behind Sam on Sage's yard
	if t < BT(11, 1) then return nil end
	local u = math.clamp((t - E("drifts11", -0.25)) / 0.45, 0, 1)
	return CF(W(SAGEH.x - 2, 40 - 36 * u * u, -6)) * A(0, 0, 6)
end
PROPS.BellSnow = function(t)                                 -- the drift that swallows the church bell
	if t < BT(11, 2) then return nil end
	local u = sm((t - E("bell11", -0.2)) / 0.7)
	if u <= 0 then return nil end
	return CF(W(CHURCH.x, 15.4, -11)), V3(1, 1, 1) * math.max(0.05, u)
end
PROPS.Heap = function(t)                                     -- the town's snow on the giant's driveway: piles up (9-10), then he clears it (11-13)
	if t < E("fence9", 0) then return nil end
	local up = sm((t - E("fence9", 0)) / 2.5)
	local down = (t >= BT(12, 1)) and sm((t - BT(12, 1)) / (E("leaned14", 0) - BT(12, 1))) or 0
	local s = math.max(0.05, up * (1 - down))
	return CF(W(SH.GX - 1, TOP + 1, SH.GZ + 8)), V3(1, 1, 1) * s
end
PROPS.CloudDeck = function(t)                                -- overcast until "sun": then the deck slides off and the light sweeps in
	local u = math.clamp((t - E("sun15", -0.2)) / 0.6, 0, 1)
	if u >= 1 then return nil end
	return CF(W(2600 * u, 120, 0))
end
PROPS.GiantShovel = function(t)                              -- his own shovel leaning by the door: the scale cue in 16.2
	if t < BT(16, 2) then return nil end
	return CF(O + DOOR + V3(-6.5, -2, 1.5)) * A(-8, 0, 10)
end
PROPS.DoorSign = function(t)                                 -- the giant's copy of the town sign: only from line 16
	if t < BT(16, 2) then return nil end                       -- appears on the cut (his house is in 16.1's background)
	return CF(O + DOOR + V3(0, 0, 0.6))
end

-- snow chunks on parabolas (world points)
local flights = {}
local function fl(t0, dur, from, to, h, size, n, spread) flights[#flights + 1] = {t0, dur, from = from, to = to, h = h, size = size, n = n, spread = spread} end
local GBLADE = W(SH.GX, TOP + 30, SH.GZ + 10)
do
	-- line 5: one plume from one spot on the hill (the giant is still out of sight behind his fence)
	for k = 0, 2 do fl(E("spot5", -0.4) + k * 0.5, 1.6, W(SH.GX, TOP + 4, SH.GZ + 4), W(SH.GX - 22, TOP + 6, SH.GZ + 60), 22, 3.0, 5, 3) end
	-- lines 7-13: each fling sends snow onto the roofs; twice as many after the scowl
	local targets = {W(0, 17, -15), W(36, 17, -15), W(-26, 16, -15), W(60, 16, -15), W(-46, 16, -11)}
	local t, k = GT0, 0
	while t < E("leaned14", -0.3) do
		local P = (t < GT2) and GP1 or GP2
		local tf = t + 0.6 * P
		if tf > GT0 + 0.1 and tf < E("leaned14", -0.3) then
			fl(tf, 1.4, GBLADE, targets[k % #targets + 1], 26, 3.2, 6, 2.5)
		end
		t += P; k += 1
	end
	-- line 9: the town flings it back up the ramp and from both sides, over his fence
	for k = 0, 5 do
		local t0 = BT(9, 1) + 0.25 + k * 0.42
		fl(t0, 1.8, W(16, 5.2, -10.5), W(SH.GX - 6 + k * 2, TOP + 4, SH.CREST - 10), 16, 1.6, 4, 1.5)
		fl(t0 + 0.2, 1.9, W(-12 + k * 2, 1.5, -6), W(SH.GX - 10, TOP + 5, SH.CREST - 12), 22, 1.4, 3, 2)
		fl(t0 + 0.1, 1.9, W(42 - k * 2, 1.5, -6), W(SH.GX + 6, TOP + 5, SH.CREST - 12), 22, 1.4, 3, 2)
	end
	-- line 11: whole drifts tumble onto the church
	fl(E("bell11", -0.6), 0.8, W(-30, 34, -40), W(CHURCH.x, 17, -11), 6, 4.0, 6, 2)
end
local bursts = {}
local function burst(t, at, n, spd, up, size, dur, g) bursts[#bursts + 1] = {t, at = at, n = n, spd = spd, up = up, size = size, color = Color3.fromRGB(240, 243, 250), dur = dur, g = g} end
do
	-- Sam's and Dad's flings throw snow off to screen-left (never at the lens)
	local function flings(owner, t0, t1, P, at)
		local k = 0
		while t0 + (k + 0.62) * P < t1 do burst(t0 + (k + 0.62) * P, at, 12, 3.5, 3.5, 0.45, 0.8, 1); k += 1 end
	end
	flings("Sam", 0.05, BT(2, 1), P1, W(PORCH.x - 2.6, 4.2, PORCH.z - 0.8))
	flings("Dad", BT(3, 1), BT(4, 1), P3, W(PORCH.x - 2.6, 4.2, PORCH.z - 0.8))
	burst(E("landed6", 0), W(GAP.x + 0.4, 0.5, GAP.z + 0.9), 10, 2, 2, 0.4, 0.6, 1)
	burst(E("warm6", -0.3), W(GAP.x, 4.2, GAP.z + 0.6), 14, 0.5, 2.5, 0.28, 1.6, -0.2)    -- steam rising off the warm snow
	burst(E("drifts11", 0.2), W(SAGEH.x - 2, 2, -6), 30, 6, 5, 0.9, 1.0, 1)
	burst(E("bell11", 0.15), W(CHURCH.x, 16, -11), 20, 4, 3, 0.8, 0.9, 1)
	burst(E("screamed12", 0.3), W(GAP.x + 1.2, 0.4, GAP.z + 1.4), 8, 2, 2, 0.35, 0.5, 1)
end

---------------------------------------------------------------- light: grey snowy overcast; the sun breaks on line 15
local function lk(t, f) f[1] = t; return f end
local base = {br = 1.4, ex = -0.7, ar = 150, ag = 156, ab = 168, tr = 226, tg = 232, tb = 246, sat = -0.12, con = 0.12, cb = -0.03, ad = 0.3, dr = 186, dg = 190, db = 198, hz = 2.0, cl = 0.95}
local function mix(a, b) local r = {}; for k, v in pairs(a) do r[k] = v end; for k, v in pairs(b) do r[k] = v end; return r end
local sun = mix(base, {br = 2.4, ex = -0.35, ar = 140, ag = 126, ab = 108, tr = 255, tg = 238, tb = 206, sat = 0.08, ad = 0.12, dr = 230, dg = 210, db = 180, hz = 0.3, cl = 0.35})
local light = {lk(0, base), lk(E("sun15", -0.2), base), lk(E("sun15", 0.8), sun), lk(BT(16, 2), sun)}

local story = {
	actors = {Sam = sam, Dad = dad, Mom = mom, Grandpa = grandpa, Juno = juno, Leo = leo}, drift = drift, giant = giant, props = PROPS,
	bursts = bursts, flights = flights, light = light, fill = 0.9,
	shakes = {{E("hat3"), 0.15, 0.3}, {E("landed6"), 0.15, 0.3}, {E("giant7"), 0.2, 0.4}, {E("scowled10"), 0.35, 0.5}, {E("drifts11", 0.2), 0.6, 0.6},
		{E("bell11", 0.2), 0.3, 0.5}, {E("climbed13"), 0.2, 0.8}},
}
story.warm = function() return W(0, 5.1, 10.0), W(0, 4.2, 0), 50 end
task.spawn(B.start, story)

---------------------------------------------------------------- cameras: one lens (FOV 50), the actor centred at medium distance (d ~10, as Keep Sweeping)
local FOV = 50
local function shot(from, to, k, shake)
	k = k or 0.96
	local function a() return from() + (B.shake or V3()) * (shake or 1) end
	local function z() local l = to(); return l + (from() - l) * k + (B.shake or V3()) * (shake or 1) end
	return {{0, a, to, FOV}, {1, z, to, FOV}, hold = true}
end
local function hd(n, x, y, z) return function() return B.head(n) + V3(x or 0, y or 0, z or 0) end end
-- the camera in front of a person (toward +z), `d` away, level with the head; `la` raises the aim (0.6 = the giant shots: crest in frame)
local function med(n, d, ox, la, k) return shot(hd(n, ox or 0, 0.2, d or 10), hd(n, ox or 0, la or -0.9, 0), k, 0.5) end
local function fixed(x, y, z) local v = W(x, y, z); return function() return v end end

local UP = 0.6
local shots = {
	[1] = {med("Sam", 10, 0.6, -0.4),                                        -- 1.1 Sam shoveling, the rule sign over the door above him, the Drift's coal eyes behind his left side
		shot(fixed(3, 5.6, 27), fixed(3, 6.4, -20), 0.97, 0.3)},             -- 1.2 the one wide: the street, banks below the windows, the Drift at the porch, the hill
	[2] = {med("Sam", 10, 0.4, -0.6),                                        -- 2.1 blowing on his fingers
		med("Sam", 10.5, 0.9, -0.9)},                                        -- 2.2 the Drift creeps up the step to his chest
	[3] = {med("Dad", 10.5, 0.4, -0.2)},                                     -- 3.1 Dad shovels it back, the hat flies
	[4] = {med("Sam", 10, -0.6, -0.4)},                                      -- 4.1 Sam looks up at the grey sky, DAY 100 board beside him
	[5] = {med("Grandpa", 10, 0, UP)},                                       -- 5.1 Grandpa thumbs up the hill: the plume from one spot
	[6] = {med("Sam", 10, 0, -0.9), med("Sam", 10, 0, -0.9)},                -- 6.1 the chunk lands; 6.2 it is warm (steam)
	[7] = {med("Sam", 10, 0, UP), med("Sam", 10, 0, UP)},                    -- 7.1 looks up the hill; 7.2 the giant behind him, snow onto the roofs
	[8] = {med("Sam", 10, 0, 0.2),                                           -- 8.1 "Throw it back!"
		med("Sam", 10.5, 1.2, -0.6)},                                        -- 8.2 the plank becomes the ramp (screen-right)
	[9] = {med("Mom", 10.5, 1.0, -0.2), med("Leo", 10.5, -0.8, 0.2)},       -- 9.1 Mom flings up the ramp; 9.2 Leo flings, arcs from both sides over the fence
	[10] = {med("Sam", 10, 0, UP), med("Dad", 10, 0, UP)},                   -- 10.1 the giant scowls; 10.2 Dad looks up, twice as fast
	[11] = {med("Sam", 10, 0, 0.3),                                          -- 11.1 whole drifts crash behind Sam
		med("Grandpa", 10, 0, 0.9)},                                         -- 11.2 the church bell buried behind Grandpa
	[12] = {med("Sam", 10, 0, -0.4), med("Dad", 10, 0, -0.4)},              -- 12.1 "Put the shovels down!"; 12.2 Dad lowers his
	[13] = {med("Sam", 10, 0, 0.0), med("Mom", 10, 0.6, -0.4)},             -- 13.1 still, the snow climbs past Leo's windows; 13.2 Mom still, the Drift only blinks
	[14] = {med("Sam", 10, 0, UP), med("Sam", 10, 0, UP)},                   -- 14.1 the giant leans and yawns; 14.2 he goes inside
	[15] = {med("Sam", 10, 0, 0.2)},                                        -- 15.1 the sun breaks on Sam's face (one shot: the payoff stays on the hero)
	[16] = {med("Sam", 10, 0, UP),                                           -- 16.1 Sam's smile drops, he looks up the hill
		med("Sam", 10, 0, 1.4)},                                           -- 16.2 at the giant's door: NEVER STOP SHOVELING over his shoulder
}
for i = 1, 16 do
	local want = 0
	for _, b in ipairs(T.beats) do if b.line == i then want += 1 end end
	assert(#shots[i] == want, "line " .. i .. ": " .. #shots[i] .. " shots for " .. want .. " beats")
	SPEC[i] = {beats = shots[i], nowait = true}
end
return SPEC
