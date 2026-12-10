-- "Keep Knitting" (15 lines, B4 arm A). Set SH built with {knit = true, sign = "KEEP\nKNITTING"}; motion on the client (SHM).
-- CAMERA/ACTING v6 (user 2026-12-10): people travel, every shot has one move (lead, truck, dolly, pan, tilt). Plan: PLAN.md.
-- Lines 1-3 = the style sample the user approved (2026-12-10, v2); lines 4-15 built the same way.
-- Street frame (SH.lua): x right, z toward the street, y up from the snow top; yaw 0 faces +z, yaw 90 faces +x.
local RS = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local T = require(RS:WaitForChild("Timeline"))
local V3, CF, rad = Vector3.new, CFrame.new, math.rad

local SPEC = {SET_KEEP = {"SH"}}
if not Run:IsClient() then
	for i = 1, 15 do SPEC[i] = {beats = {}} end
	return SPEC
end

local B = require(RS:WaitForChild("SHM"))
local SH = require(RS:WaitForChild("SH"))
local O = B.O
local function E(id, d) return T.ev[id] + (d or 0) end
local function BT(line, k)
	for _, b in ipairs(T.beats) do if b.line == line and b.k == k then return b.start end end
	error("no beat " .. line .. "." .. k)
end
local function A(x, y, z) return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0)) end
local function W(x, y, z) return O + V3(x, y, z) end
local function sm(u) u = math.clamp(u, 0, 1); return u * u * (3 - 2 * u) end
local function lerp(a, b, u) return a + (b - a) * u end
local function BE(line, k)
	for _, b in ipairs(T.beats) do if b.line == line and b.k == k then return b.stop end end
	error("no beat " .. line .. "." .. k)
end

---------------------------------------------------------------- poses (+X on a shoulder or hip swings forward, + on Waist leans forward, - on Neck looks up)
local PO = {}
PO.stand = {}
PO.knitA = {Neck = A(16), LeftShoulder = A(52, 0, 14), RightShoulder = A(52, 0, -14), LeftElbow = A(64), RightElbow = A(58)}
PO.knitB = {Neck = A(16), LeftShoulder = A(46, 0, 12), RightShoulder = A(58, 0, -16), LeftElbow = A(56), RightElbow = A(66)}
PO.wave = {Neck = A(8), LeftShoulder = A(52, 0, 14), LeftElbow = A(62), RightShoulder = A(95, 0, 70), RightElbow = A(40)}     -- out to his side, clear of his face
PO.waveB = {Neck = A(8), LeftShoulder = A(52, 0, 14), LeftElbow = A(62), RightShoulder = A(95, 0, 55), RightElbow = A(70)}
PO.shockKnit = {Waist = A(-6), Neck = A(-4), LeftShoulder = A(40, 0, 22), RightShoulder = A(40, 0, -22), LeftElbow = A(48), RightElbow = A(48)}
PO.run = {Waist = A(14), LeftShoulder = A(40, 0, -10), RightShoulder = A(-20, 0, 10), LeftElbow = A(60), RightElbow = A(60)}
PO.bite = {Waist = A(30), Neck = A(10), LeftShoulder = A(-18, 0, -12), RightShoulder = A(-18, 0, 12), LeftElbow = A(20), RightElbow = A(20)}   -- hands back: her face stays clear
PO.momKnitA = {Waist = A(10), Neck = A(14), LeftShoulder = A(56, 0, 14), RightShoulder = A(56, 0, -14), LeftElbow = A(66), RightElbow = A(60)}
PO.momKnitB = {Waist = A(10), Neck = A(14), LeftShoulder = A(48, 0, 12), RightShoulder = A(62, 0, -16), LeftElbow = A(58), RightElbow = A(68)}
PO.relief = {Waist = A(-4), Neck = A(-6), LeftShoulder = A(46, 0, 12), RightShoulder = A(46, 0, -12), LeftElbow = A(50), RightElbow = A(50)}
PO.tight = {Waist = A(-14), Neck = A(6), LeftShoulder = A(78, 0, 8), RightShoulder = A(78, 0, -8), LeftElbow = A(12), RightElbow = A(12)}       -- the wool pulls his hands out straight
PO.yank = {Waist = A(-24), Neck = A(14), LeftShoulder = A(86, 0, 6), RightShoulder = A(86, 0, -6), LeftElbow = A(4), RightElbow = A(4)}
PO.yell = {Waist = A(-6), Neck = A(-8), LeftShoulder = A(46, 0, 12), LeftElbow = A(56), RightShoulder = A(150, 0, 20), RightElbow = A(30)}  -- one arm up, waving the street out
PO.yellB = {Waist = A(-6), Neck = A(-8), LeftShoulder = A(46, 0, 12), LeftElbow = A(56), RightShoulder = A(150, 0, 40), RightElbow = A(55)}
PO.brace = {Waist = A(-22), Neck = A(10), LeftShoulder = A(72, 0, 10), RightShoulder = A(72, 0, -10), LeftElbow = A(24), RightElbow = A(24), LeftHip = A(24), LeftKnee = A(-34), RightHip = A(-18)}
PO.point = {Neck = A(4), RightShoulder = A(88, 0, 4), RightElbow = A(4), LeftShoulder = A(12, 0, -8), LeftElbow = A(14)}
PO.push = {Waist = A(22), Neck = A(-6), LeftShoulder = A(98, 0, 8), RightShoulder = A(98, 0, -8), LeftElbow = A(14), RightElbow = A(14), LeftHip = A(30), LeftKnee = A(-30), RightHip = A(-16)}
PO.flinch = {Waist = A(-10), Neck = A(6), LeftShoulder = A(38, 0, -26), RightShoulder = A(38, 0, 26), LeftElbow = A(58), RightElbow = A(58)}   -- hands low and out: his face stays clear
PO.palm = {Neck = A(-14), RightShoulder = A(66, 0, 14), RightElbow = A(26), LeftShoulder = A(10, 0, -8), LeftElbow = A(12)}               -- one palm up to the falling snow
PO.cheer = {Neck = A(-6), LeftShoulder = A(150, 0, -20), RightShoulder = A(150, 0, 20), LeftElbow = A(20), RightElbow = A(20)}
PO.sill = {Waist = A(16), Neck = A(-4), LeftShoulder = A(58, 0, 16), RightShoulder = A(58, 0, -16), LeftElbow = A(64), RightElbow = A(64)}  -- Grandma leans on her sill
PO.wagA = {Waist = A(16), Neck = A(-4), LeftShoulder = A(58, 0, 16), LeftElbow = A(64), RightShoulder = A(128, 0, 18), RightElbow = A(40)}
PO.wagB = {Waist = A(16), Neck = A(-4), LeftShoulder = A(58, 0, 16), LeftElbow = A(64), RightShoulder = A(128, 0, 30), RightElbow = A(62)}
PO.whistle = {Waist = A(10), Neck = A(-6), LeftShoulder = A(58, 0, 16), LeftElbow = A(64), RightShoulder = A(140, 0, 34), RightElbow = A(138)}
PO.waveG = {Waist = A(10), Neck = A(-8), LeftShoulder = A(58, 0, 16), LeftElbow = A(64), RightShoulder = A(160, 0, 26), RightElbow = A(24)}
PO.waveGB = {Waist = A(10), Neck = A(-8), LeftShoulder = A(58, 0, 16), LeftElbow = A(64), RightShoulder = A(160, 0, 50), RightElbow = A(44)}

local function key(list, t, f) f[1] = t; list[#list + 1] = f end
local function jump(list, t, f) list[#list + 1] = {t, _cut = true}; f[1] = t; list[#list + 1] = f end
-- off stage = under the snow (v6 cameras look every way, so a parking row would show up in the background)
local function park(list, t) jump(list, t, {x = 0, z = 60, h = -40, yaw = 0, pose = PO.stand, walk = 0, cad = 1, heave = 0}) end
-- knitting hands: alternate two poses every 0.22 s from t0 to t1, keeping the other fields
local function knitting(list, t0, t1, a, b, extra, period)
	local k, dt = 0, period or 0.22
	while t0 + k * dt < t1 do
		local f = {pose = (k % 2 == 0) and (a or PO.knitA) or (b or PO.knitB)}
		for n, v in pairs(extra or {}) do f[n] = v end
		key(list, t0 + k * dt, f); k += 1
	end
end
local function toggle(list, t0, t1, a, b, dt) local k = 0; while t0 + k * dt < t1 do key(list, t0 + k * dt, {pose = (k % 2 == 0) and a or b}); k += 1 end end
-- B3A.prepare copies a missing field from the key before (a hold), so pose-only keys (knitting, waving) would pin a walker in place
-- and he would jump at the next position key. Fill x, z, h, yaw on such keys by time between the keys that set them; a jump stays a jump.
local function smoothFill(list)
	for _, f in ipairs({"x", "z", "h", "yaw"}) do
		for i, k in ipairs(list) do
			if k[f] == nil and not k._cut then
				local a, b
				for j = i - 1, 1, -1 do if list[j][f] ~= nil then a = list[j] break end end
				for j = i + 1, #list do
					if list[j]._cut then break end
					if list[j][f] ~= nil then b = list[j] break end
				end
				if a and b and b[1] > a[1] then k[f] = a[f] + (b[f] - a[f]) * (k[1] - a[1]) / (b[1] - a[1]) end
			end
		end
	end
end
local function stable(list)
	for i, r in ipairs(list) do r.__i = i end
	table.sort(list, function(p, q) if p[1] ~= q[1] then return p[1] < q[1] end return p.__i < q.__i end)
	for _, r in ipairs(list) do r.__i = nil end
	smoothFill(list)
end

---------------------------------------------------------------- the people (lines 1-3)
local WALKZ, SPEED = 3.6, 2.6                  -- Sam walks the sidewalk toward +x; stride matches walk 0.75 (no foot slide)
local SAM_STOP = E("dropped2", 0.05)           -- he stops when the stitch drops
local X0 = 4.5 - SPEED * SAM_STOP              -- ...in front of his own right window (x 5.8)
local function samX(t) return X0 + SPEED * math.min(t, SAM_STOP) end

local sam = {{0, x = X0, z = WALKZ, h = 0, yaw = 90, pose = PO.knitA, mood = "determined", walk = 0.75, heave = 0}}
key(sam, SAM_STOP, {x = samX(SAM_STOP), z = WALKZ, yaw = 90, walk = 0.75})
knitting(sam, 0, E("dropped2", -0.05))
key(sam, E("dropped2", 0.15), {x = samX(SAM_STOP), yaw = 90, walk = 0, pose = PO.shockKnit, mood = "shocked"})
key(sam, E("wave2", -0.25), {yaw = 45, pose = PO.shockKnit, mood = "grin"})     -- turns to the dog running up beside him
key(sam, E("wave2", 0), {pose = PO.wave}); key(sam, E("wave2", 0.25), {pose = PO.waveB}); key(sam, E("wave2", 0.5), {pose = PO.wave})
key(sam, E("dog2", 0.05), {pose = PO.waveB, mood = "grin"})
jump(sam, BT(2, 2), {x = samX(SAM_STOP), z = WALKZ, yaw = 25, walk = 0, pose = PO.knitA, mood = "grin"})
key(sam, E("frost2", 0.1), {yaw = 25, pose = PO.knitA, mood = "worried"})
key(sam, E("frost2", 0.5), {yaw = 20, pose = PO.shockKnit, mood = "scared"})       -- the frost behind him: he freezes, eyes wide
jump(sam, BT(3, 1), {x = samX(SAM_STOP), z = WALKZ, yaw = 25, walk = 0, pose = PO.shockKnit, mood = "scared"})
key(sam, E("teeth3", 0.1), {pose = PO.shockKnit, mood = "shocked"})
key(sam, E("shut3", 0.1), {pose = PO.relief, mood = "grin"})
-- 4: a hundred years of winter: he walks past the DAY 100 board, knitting
local S4 = -9
jump(sam, BT(4, 1), {x = S4, z = WALKZ, h = 0, yaw = 90, pose = PO.knitA, mood = "determined", walk = 0.75, cad = 1, heave = 0})
key(sam, BT(5, 1) - 0.02, {x = S4 + SPEED * (BT(5, 1) - 0.02 - BT(4, 1)), z = WALKZ, yaw = 90, walk = 0.75})
knitting(sam, BT(4, 1), BT(5, 1) - 0.03, nil, nil, {mood = "determined"})
-- 5: he walks under Grandma's open window
local S5 = 47
jump(sam, BT(5, 1), {x = S5, z = WALKZ, yaw = 90, pose = PO.knitA, mood = "grin", walk = 0.75})
key(sam, BT(6, 1) - 0.02, {x = S5 + SPEED * (BT(6, 1) - 0.02 - BT(5, 1)), z = WALKZ, yaw = 90, walk = 0.75})
knitting(sam, BT(5, 1), BT(6, 1) - 0.03)
-- 6.1 the wool goes tight; 6.2 something yanks him back two steps
local S6 = 4
local XT = S6 + SPEED * (E("tight6") - BT(6, 1))
jump(sam, BT(6, 1), {x = S6, z = WALKZ, yaw = 90, pose = PO.knitA, mood = "grin", walk = 0.75})
knitting(sam, BT(6, 1), E("tight6", -0.05))
key(sam, E("tight6"), {x = XT, yaw = 90, walk = 0.75})
key(sam, E("tight6", 0.15), {walk = 0, pose = PO.tight, mood = "shocked"})
key(sam, E("tugged6"), {x = XT, pose = PO.tight, walk = 0})
key(sam, E("tugged6", 0.1), {pose = PO.yank, mood = "scared", walk = 0.6})
key(sam, E("tugged6", 0.55), {x = XT - 2.5, walk = 0.6})
key(sam, E("tugged6", 0.7), {walk = 0, pose = PO.shockKnit})
local SY = XT - 2.5
-- 7: he turns and looks down the street (through facing us)
key(sam, BT(7, 1) + 0.1, {x = SY, yaw = 90, mood = "worried"})
key(sam, BT(7, 1) + 0.95, {yaw = -90})
key(sam, E("cat7", -0.1), {mood = "shocked"})
-- 8: he yells the street out, stepping toward the houses' side of the sidewalk
key(sam, BT(8, 1), {x = SY, yaw = -90, pose = PO.shockKnit, walk = 0})
key(sam, BT(8, 1) + 0.3, {x = SY, yaw = 20, pose = PO.yell, mood = "determined", walk = 0.75})
key(sam, BT(8, 1) + 0.9, {x = SY + 1.5, walk = 0.75})
key(sam, BT(8, 1) + 1.0, {walk = 0})
toggle(sam, BT(8, 1) + 0.3, BE(8, 1) - 0.05, PO.yell, PO.yellB, 0.25)
-- 9: the line knits faster (everyone at 5-stud spacing on the sidewalk)
local LINE = {Sam = 5.2, Mom = -0.5, Dad = -5.5, Leo = -10.5, Juno = -15.5, Grandpa = -20.5}   -- 5 apart: knitting elbows clear (contact check)
local LZ, DRAG = 3.9, 4
jump(sam, BT(9, 1), {x = LINE.Sam, z = WALKZ, yaw = 15, pose = PO.knitA, mood = "determined", walk = 0})
knitting(sam, BT(9, 1), BT(10, 1) - 0.03, nil, nil, nil, 0.11)
-- 10: the whole street slides toward the paws: heels dug in, dragged (no steps)
local D0, D1 = BT(10, 1) + 0.03, BT(10, 1) + 1.63
local function drag(list, x0, yaw)
	jump(list, BT(10, 1), {x = x0, z = (list == sam) and WALKZ or LZ, yaw = yaw or -90, pose = PO.brace, mood = "scared", walk = 0})
	key(list, D0, {x = x0}); key(list, D1, {x = x0 - DRAG})
end
drag(sam, LINE.Sam)
-- 11: he screams the idea at Mom, drops the needles and steps out pointing at the ball
key(sam, BT(11, 1) + 0.1, {pose = PO.yell, mood = "shocked"})
toggle(sam, BT(11, 1) + 0.1, BE(11, 1) - 0.1, PO.yell, PO.yellB, 0.3)
local T_DROP = BT(11, 2) + 0.05
local SAMB = V3(1.5, 0, 7.0)                    -- where he stands to point at the ball
key(sam, T_DROP, {x = LINE.Sam - DRAG, z = WALKZ, yaw = 0, pose = PO.stand, walk = 0.9, mood = "determined"})
key(sam, T_DROP + 0.8, {x = SAMB.X, z = SAMB.Z, yaw = 10, walk = 0.9})
key(sam, T_DROP + 0.9, {walk = 0, yaw = 20, pose = PO.point})
key(sam, E("threw12", 0.35), {pose = PO.cheer, mood = "grin"})
key(sam, BE(12, 2) - 0.2, {pose = PO.stand, mood = "grin", yaw = -40})
-- 13.2 the Cold comes down the street at him
key(sam, BT(13, 2), {yaw = -60, pose = PO.flinch, mood = "scared"})
-- 14: it's only snow: he relaxes, palm up, and steps out into it
key(sam, BT(14, 1) + 0.35, {pose = PO.palm, mood = "grin", yaw = -10, walk = 0.75, x = SAMB.X, z = SAMB.Z})
key(sam, BT(14, 1) + 1.4, {x = SAMB.X - 0.3, z = SAMB.Z + 1.6, walk = 0.75})
key(sam, BT(14, 1) + 1.5, {walk = 0})
-- 15.3: he walks along to Grandma's as the cat settles
park(sam, BT(15, 1))
local S15 = 60                                   -- ends under Grandma's window
jump(sam, BT(15, 3), {x = S15, z = WALKZ, h = 0, yaw = 90, pose = PO.stand, mood = "grin", walk = 0.75})
key(sam, BE(15, 3) - 0.5, {x = S15 + SPEED * (BE(15, 3) - 0.5 - BT(15, 3)), yaw = 90, walk = 0.75})
key(sam, BE(15, 3) - 0.3, {walk = 0, yaw = 60})
stable(sam)

local MOMZ, MOM_AT = 4.6, 9.0                  -- 4.6 from Sam: her knitting hands stay clear of his arms (contact check)
local mom = {}
park(mom, 0)
jump(mom, BT(3, 1), {x = 12.5, z = MOMZ, h = 0, yaw = -90, pose = PO.run, mood = "determined", walk = 1.2, cad = 1.8, heave = 0})
key(mom, E("caught3", -0.05), {x = MOM_AT, z = MOMZ, yaw = -90, walk = 1.2, pose = PO.run})
key(mom, E("caught3", 0.15), {x = MOM_AT, yaw = -60, walk = 0, pose = PO.bite, mood = "determined"})
key(mom, E("teeth3", 0.15), {pose = PO.bite})
knitting(mom, E("shut3", -0.6), E("shut3", 0.2), PO.momKnitA, PO.momKnitB, {yaw = -25, mood = "grin"})   -- knits toward the street, not into Sam
park(mom, BT(4, 1))
-- 4.2 Mom and Dad walk behind Sam, knitting, no coats
local function samX4(t) return S4 + SPEED * (t - BT(4, 1)) end
jump(mom, BT(4, 2), {x = samX4(BT(4, 2)) - 4.8, z = 5.1, h = 0, yaw = 90, pose = PO.momKnitA, mood = "grin", walk = 0.75, cad = 1, heave = 0})
key(mom, BT(5, 1) - 0.02, {x = samX4(BT(5, 1) - 0.02) - 4.8, walk = 0.75})
knitting(mom, BT(4, 2), BT(5, 1) - 0.03, PO.momKnitA, PO.momKnitB)
park(mom, BT(5, 1))
-- 8: runs out of the house to the line
jump(mom, BT(8, 1), {x = 1.4, z = -1.4, h = 0, yaw = 0, pose = PO.run, mood = "determined", walk = 0.9, cad = 1.4, heave = 0})
key(mom, BT(8, 1) + 1.2, {x = LINE.Mom, z = LZ, walk = 0.9})
key(mom, BT(8, 1) + 1.35, {walk = 0, pose = PO.momKnitA, yaw = 5})
jump(mom, BT(9, 1), {x = LINE.Mom, z = LZ, yaw = 5, pose = PO.momKnitA, mood = "determined", walk = 0, cad = 1})
knitting(mom, BT(9, 1), BT(10, 1) - 0.03, PO.momKnitA, PO.momKnitB, nil, 0.11)
drag(mom, LINE.Mom)
-- 11: turns to Sam; runs (house side of the sidewalk, behind Sam) round to the ball and shoves it
key(mom, BT(11, 1) + 0.15, {yaw = 90, pose = PO.stand, mood = "scared"})
local BALL0, BALLR = V3(6, 0, 14), 4.4
local MOMP = V3(BALL0.X + 4.2, 0, BALL0.Z - 4.2)                -- pushing from the near corner: the ball rolls off diagonally into the street
local MR1 = V3(MOMP.X, 0, 1.6)                  -- house side of the sidewalk, clear of Sam
local MT0 = BT(11, 2) + 0.5                    -- after Sam has stepped out of her way
key(mom, MT0, {x = LINE.Mom - DRAG, z = LZ, yaw = 90, pose = PO.run, mood = "determined", walk = 1.2, cad = 1.9})
key(mom, MT0 + 1.45, {x = MR1.X, z = MR1.Z, yaw = 90, walk = 1.2})
key(mom, MT0 + 1.6, {yaw = 0})
key(mom, BT(12, 2) - 0.1, {x = MOMP.X, z = MOMP.Z, yaw = -45, walk = 1.2, pose = PO.run})
key(mom, BT(12, 2) + 0.05, {walk = 0, pose = PO.push, mood = "determined"})
key(mom, E("threw12", 0.05), {x = MOMP.X, z = MOMP.Z})
key(mom, E("threw12", 0.35), {x = MOMP.X - 0.7, z = MOMP.Z + 0.7, walk = 0.6})
key(mom, E("threw12", 0.5), {walk = 0, pose = PO.cheer, mood = "grin"})
key(mom, BE(12, 2) - 0.2, {pose = PO.stand})
key(mom, BT(13, 2), {pose = PO.flinch, mood = "scared"})
key(mom, BT(14, 1) + 0.4, {pose = PO.relief, mood = "grin"})
park(mom, BT(15, 1))
stable(mom)

local dad, grandpa, juno, leo = {}, {}, {}, {}
park(dad, 0); park(grandpa, 0); park(juno, 0); park(leo, 0)
-- Dad walks behind Mom on 4.2
jump(dad, BT(4, 2), {x = samX4(BT(4, 2)) - 9.6, z = 3.9, h = 0, yaw = 90, pose = PO.momKnitA, mood = "grin", walk = 0.75, cad = 1, heave = 0})
key(dad, BT(5, 1) - 0.02, {x = samX4(BT(5, 1) - 0.02) - 9.6, walk = 0.75})
knitting(dad, BT(4, 2), BT(5, 1) - 0.03, PO.momKnitA, PO.momKnitB)
park(dad, BT(5, 1))
-- 8: Dad out of the house, Leo and Juno along the sidewalk from Leo's; 9: Grandpa joins the line
local function runIn(list, x0, z0, yaw, x1, t1)
	jump(list, BT(8, 1), {x = x0, z = z0, h = 0, yaw = yaw, pose = PO.run, mood = "determined", walk = 0.9, cad = 1.4, heave = 0})
	key(list, BT(8, 1) + t1, {x = x1, z = LZ, walk = 0.9})
	key(list, BT(8, 1) + t1 + 0.15, {walk = 0, pose = PO.momKnitA, yaw = 0})
end
runIn(dad, -3.4, -1.4, -20, LINE.Dad, 1.2)
runIn(leo, -17, LZ, 90, LINE.Leo, 1.4)
runIn(juno, -23, LZ, 90, LINE.Juno, 1.4)
local YAW9 = {Dad = -10, Leo = 10, Juno = -5, Grandpa = 0}
for n, list in pairs({Dad = dad, Leo = leo, Juno = juno, Grandpa = grandpa}) do
	jump(list, BT(9, 1), {x = LINE[n], z = LZ, h = 0, yaw = YAW9[n], pose = PO.momKnitA, mood = "determined", walk = 0, cad = 1, heave = 0})
	knitting(list, BT(9, 1) + 0.05 * #n, BT(10, 1) - 0.03, PO.momKnitA, PO.momKnitB, nil, 0.11)
	drag(list, LINE[n])
	key(list, BT(11, 2) + 0.2, {pose = PO.stand, mood = "worried", yaw = 0})
	key(list, BT(13, 2) + 0.1, {pose = PO.flinch, mood = "scared", yaw = -40})
	key(list, BT(14, 1) + 0.5, {pose = PO.relief, mood = "grin", yaw = 0})
	park(list, BT(15, 1))
	stable(list)
end

-- Grandma: at her open window from line 5 to the end (h 3: she stands on a step inside the lit room)
local GW = SH.GWIN or V3(64.6, 7.2, -8)
local grandma = {}
park(grandma, 0)
jump(grandma, BT(5, 1), {x = GW.X, z = GW.Z - 1.6, h = 3.0, yaw = 0, pose = PO.sill, mood = "suspicious", walk = 0, cad = 1, heave = 0})
key(grandma, BT(5, 1) + 0.45, {z = GW.Z - 0.95})                                  -- leans out over the sill
toggle(grandma, E("swears5", -0.1), BE(5, 1) - 0.1, PO.wagA, PO.wagB, 0.2)
key(grandma, BT(5, 2) + 0.1, {pose = PO.sill, mood = "sly"})
key(grandma, E("whistled15", -0.3), {pose = PO.whistle, mood = "grin"})
key(grandma, BT(15, 3) + 0.3, {pose = PO.waveG, mood = "grin"})
toggle(grandma, BT(15, 3) + 0.3, BE(15, 3), PO.waveG, PO.waveGB, 0.3)
stable(grandma)

---------------------------------------------------------------- the dog: runs up beside Sam on line 2, sits by him, trots aside for Mom
local DOGZ = 7.2                               -- runs up the street side, clear of Sam's arms
local function dog(t)
	if t < BT(2, 1) or t >= BT(4, 1) then return nil end
	local SX0 = samX(SAM_STOP)
	local stopX, stopZ = SX0 + 3.6, 4.8
	local face = math.deg(math.atan2(SX0 - stopX, WALKZ - stopZ))                -- looking up at Sam (yaw 0 = +z, 90 = +x)
	if t < BT(3, 1) then
		local t0, t1 = BT(2, 1), E("wave2", 0.1)
		local u = (t - t0) / (t1 - t0)
		if u < 1 then return {x = lerp(stopX - 11, stopX, u), z = lerp(DOGZ, stopZ, sm((u - 0.82) / 0.18)), yaw = lerp(90, face, sm((u - 0.85) / 0.15)), run = 1} end
		return {x = stopX, z = stopZ, yaw = face, run = 0, wag = 1}                -- ahead of Sam on his path, turned up to him
	end
	return {x = SX0 - 3.4, z = 6.4, yaw = 90, run = 0, wag = 1}                   -- on Sam's other side, watching Mom come in
end
local DOG_BODY_Y = 1.25                         -- the store Beagle is 2.5 tall; its nose is local -Z, so yaw + 180 matches the actors' yaw
local function dogBody(t)
	local d = dog(t); if not d then return nil end
	local run = d.run or 0
	local bob = run * 0.15 * math.abs(math.sin(t * 12))                            -- bounce-trot (a rigid mesh must not glide)
	local rock = run * 5 * math.sin(t * 12) + (d.wag or 0) * 2 * math.sin(t * 9)    -- pitch rock on the run, a small happy sway when it stands
	return CF(W(d.x, DOG_BODY_Y + bob, d.z)) * A(0, d.yaw + 180, 0) * A(rock, 0, 0)
end

---------------------------------------------------------------- the scarf: lies on the snow, then a short run up to Sam's needles
local SC = SH.SCARF
local function needlesAt(n)
	n = n or "Sam"
	local l, r = B.handCF(n, "Left").Position, B.handCF(n, "Right").Position
	if (l - r).Magnitude > 1.6 then return l end                                  -- waving: the needles stay in the left hand
	return (l + r) / 2
end
local function needleCF(n) return CF(needlesAt(n)) * B.root(n or "Sam").Rotation * A(-25, 0, 0) * CF(0, 0, -1.0) end   -- held at the back end: the sticks and rows sit out in front of the jacket
-- the scarf slides toward the cat (lines 6-10): every segment moves -x by slide(t)
local function slide(t)
	return 2.5 * sm((t - E("tugged6")) / 0.5) + 3 * sm((t - BT(7, 3) - 0.05) / 1.3) + 3 * sm((t - BT(9, 2) - 0.1) / 2.0) + DRAG * sm((t - D0) / (D1 - D0))
end
local CAT = {x = -60, z = 4, s = 2.9}                                               -- where the cat sits at the far end (its paws on the scarf)
local PAWX = CAT.x + 9                                                              -- segments past here are under its paws
local function scarfEndX(t)                                                         -- world x of the knitted end (at Sam's needles)
	if t < T_DROP then return B.root("Sam").Position.X - 2.0 end
	return O.X + LINE.Sam - DRAG - 2.0                                              -- where he let go
end
local function strandPts(t)
	local root = B.root("Sam")
	local n = (needleCF() * CF(0, -0.45, -0.3)).Position                          -- under the knitted rows on the needles
	local fwd = (root.LookVector * V3(1, 0, 1)).Unit
	local base = V3(root.Position.X, O.Y + 0.15, root.Position.Z)
	local drop = base + fwd * 2.0                                                  -- down to the snow in front of him, past his stride (feet are 1 stud)
	local gx = (t and t >= BT(4, 1)) and scarfEndX(t) or (math.min(root.Position.X, O.X + samX(SAM_STOP)) - 2.0)   -- (lines 1-3: frozen once he stops)
	local G = V3(gx, O.Y + 0.15, O.Z + SC.z)                                       -- where the yarn meets the laid scarf
	local right = (root.RightVector * V3(1, 0, 1)).Unit
	local side = ((G - base):Dot(right) >= 0) and right or -right
	local P = base + side * 2.2 + fwd * 1.2                                        -- around him on the scarf's side, never under his feet
	return n, drop, G, P
end
local function scarf(t, i, base)
	if t < BT(4, 1) then
		local _, _, G = strandPts(t)
		if base.Position.X <= G.X then return base end                             -- laid scarf: world-fixed stripes, grows as he walks
		return nil                                                                 -- not knitted yet
	end
	local d = slide(t)
	local x = base.Position.X - d
	if x > scarfEndX(t) then return nil end
	if t >= BT(7, 2) and x < O.X + PAWX then return nil end                       -- gathered under the cat's paws
	return base - V3(d, 0, 0)
end
local function yarn(a, b)                                                          -- a 0.14 strand from a to b
	local len = math.max((b - a).Magnitude, 0.05)
	return CFrame.lookAt((a + b) / 2, b), V3(1, 1, len)
end

---------------------------------------------------------------- props
local PROPS = {}
PROPS.Needles = function(t)
	if t >= BT(11, 2) - 0.1 then return nil end                                  -- dropped with the strands
	return needleCF("Sam")
end
local HOLD = {Mom = {{E("shut3", -0.6), BT(4, 1)}, {BT(4, 2), BT(5, 1)}, {BT(8, 1) + 1.3, D0}},             -- when each knitter has needles in hand
	Dad = {{BT(4, 2), BT(5, 1)}, {BT(8, 1) + 1.3, D0}}}                                                        -- (dropped when they brace: two hands on the wool)
for _, n in ipairs({"Leo", "Juno", "Grandpa"}) do HOLD[n] = {{BT(9, 1), D0}} end
for n, spans in pairs(HOLD) do
	PROPS["Needles" .. n] = function(t)
		for _, sp in ipairs(spans) do if t >= sp[1] and t < sp[2] then return needleCF(n) end end
		return nil
	end
end
local WIN = V3(5.8, 7.8, -7.62)                                                    -- Sam's right front window
local function frostK(t)
	if t < E("frost2", -0.05) then return 0 end
	local k = sm((t - E("frost2", -0.05)) / 1.3)
	if t > E("shut3", -0.1) then k = k * (1 - sm((t - E("shut3", -0.1)) / 0.6)) end
	return k
end
PROPS.StrandA = function(t) if t >= BT(11, 2) - 0.1 then return nil end local n, _, _, P = strandPts(t); return yarn(n, P) end   -- one clean line from the needles down beside him
PROPS.StrandC = function(t) if t >= BT(11, 2) - 0.1 then return nil end local _, _, G, P = strandPts(t); return yarn(P, G) end
PROPS.Frost = function(t)
	local k = frostK(t)
	if k < 0.02 or t >= BT(4, 1) then return nil end
	return CF(W(WIN.X - 1.9 + 1.9 * k, WIN.Y - 2.0 + 2.0 * k, WIN.Z)), V3(k, k, 1)  -- grows from the lower-left corner
end
PROPS.Loop = function(t)
	if t < E("dropped2", -0.05) or t >= E("shut3", 0.05) or t >= BT(4, 1) then return nil end
	local tip = (needleCF() * CF(0.12, 0, -0.9)).Position                         -- the right needle's tip
	if t < E("caught3", 0.1) then return CF(tip) end
	local mouth = (B.root("Mom") * CF(0, 1.2, -1.2)).Position                     -- into Mom's teeth, then she knits it shut
	return CF(tip:Lerp(mouth, sm((t - E("caught3", 0.1)) / 0.45)))
end
local FOGFX
local function fogFX()
	if not FOGFX then
		FOGFX = {}
		local f = workspace.Set.SH:FindFirstChild("Fog", true)
		for _, e in ipairs(f and f:GetDescendants() or {}) do if e:IsA("ParticleEmitter") then table.insert(FOGFX, e) end end
	end
	return FOGFX
end
PROPS.Fog = function(t)                                                            -- the Cold at the end of the street; edges in on "walks in"
	local x = -112 + 8 * sm((t - E("cold1", 0.0)) / 0.9) - 6 * sm((t - E("shut3", 0)) / 1.0)
	if t >= BT(13, 2) then                                                         -- 13.2 it creeps through the gap, over everyone, and is gone: just snow
		x = x + 140 * sm((t - BT(13, 2)) / 2.0)                                  -- ends at x 30
		if x > 12 then                                                             -- past the line: gone, smoke cleared
			for _, e in ipairs(fogFX()) do if e.Enabled then e.Enabled = false; e:Clear() end end
			return nil
		end
	end
	for _, e in ipairs(fogFX()) do e.Enabled = true end
	return CF(W(x, 17, 10))
end
---------------------------------------------------------------- the cat (a generated ginger mesh, church-sized; nose = local -Z)
local CATH = 6.9 * CAT.s / 2                                                       -- half its height
local function catState(t)
	if t < BT(7, 2) then return nil end
	if t < E("chased13", -0.05) then                                               -- sits at the far end, paws on the scarf
		local roll, pitch = 0, 0
		if t >= BT(7, 3) and t < BT(8, 1) then roll = 7 * math.sin((t - BT(7, 3)) * 9) end               -- batting the scarf with one paw
		if t >= BT(9, 2) and t < BT(11, 1) then pitch = -7 * sm((t - BT(9, 2)) / 0.5) + 3 * math.sin(t * 7); roll = 5 * math.sin(t * 5) end   -- leans back and plays
		return {x = CAT.x, z = CAT.z, yaw = 90, pitch = pitch, roll = roll, bob = 0.15 * math.sin(t * 2.2)}
	end
	if t < BT(15, 2) then                                                          -- turns and pounces down the road after the ball
		local u = (t - E("chased13", -0.05)) / 1.0
		if u > 1 then return nil end
		local yaw = lerp(90, -90, sm(u / 0.3))
		return {x = CAT.x - 60 * sm((u - 0.15) / 0.85), z = lerp(CAT.z, 20, sm(u)), yaw = yaw, pitch = 10 * math.sin(u * 12), roll = 0, bob = 3 * math.abs(math.sin(u * 9))}
	end
	if t < BT(15, 3) then                                                          -- trots home along the far side of the street
		local u = (t - BT(15, 2)) / (BE(15, 2) - BT(15, 2))
		return {x = lerp(18, 50, u), z = 24, yaw = 90, pitch = 4 * math.sin(t * 9), roll = 0, bob = 1.0 * math.abs(math.sin(t * 9))}
	end
	local u = math.clamp((t - BT(15, 3)) / 1.6, 0, 1)                              -- up to Grandma's and sits, looking at her window
	local k = 1 - u
	return {x = lerp(50, 80, sm(u / 0.55)), z = (u < 0.5) and lerp(24, 18, sm(u / 0.3)) or lerp(18, 2, sm((u - 0.5) / 0.5)),   -- along the far side first, then forward to sit: never across Sam's walk
		 yaw = lerp(90, -90, sm((u - 0.5) / 0.5)), pitch = 4 * k * math.sin(t * 9), roll = 0, bob = k * 1.0 * math.abs(math.sin(t * 9))}   -- beside Grandma's house (ends x 69); turns through the lens to sit in profile, looking at her window
end
PROPS.Cat = function(t)
	local c = catState(t); if not c then return nil end
	return CF(W(c.x, CATH + c.bob, c.z)) * A(0, c.yaw + 180, 0) * A(c.pitch, 0, c.roll)
end
---------------------------------------------------------------- the biggest ball of yarn on earth: Mom shoves it, it rolls off diagonally, then down the road
local BALLY = 3.4 * 2.5 / 2
local LEG1 = V3(-1, 0, 1).Unit
local CORNER = BALL0 + LEG1 * ((24 - BALL0.Z) / LEG1.Z)
local function ballDist(t)
	local t0 = E("threw12", 0.0)
	if t < t0 then return 0 end
	local u = (t - t0) / (E("chased13") - t0)
	local full = (CORNER - BALL0).Magnitude + (CORNER.X - (CAT.x))                 -- reaches the cat's x when the cat pounces
	if u <= 1 then return full * u ^ 1.3 end
	return full + full * 1.3 / (E("chased13") - t0) * (t - E("chased13"))
end
local function ballPos(t)
	local d = ballDist(t)
	local l1 = (CORNER - BALL0).Magnitude
	if d <= l1 then return BALL0 + LEG1 * d end
	return CORNER + V3(-(d - l1), 0, 0)
end
PROPS.YarnBall = function(t)
	if t < BT(11, 1) or t >= BT(14, 1) then return nil end
	local p = ballPos(t)
	if p.X < -100 then return nil end
	return CF(W(p.X, BALLY, p.Z)) * CFrame.fromAxisAngle(V3(0, 0, 1), ballDist(t) / BALLR) * CFrame.fromAxisAngle(V3(1, 0, 0), -ballDist(t) / BALLR * 0.3)
end
---------------------------------------------------------------- knitted chimney cosies: shake on "every chimney", pop off one by one
local COSY = {}
do
	local houses = workspace:WaitForChild("Set"):WaitForChild("SH"):WaitForChild("Houses")
	for k, h in ipairs({"Sam", "Leo", "Sage"}) do
		for _, d in ipairs(houses:WaitForChild(h):GetDescendants()) do
			if d.Name == "HChimney" then COSY[h] = {p = d.Position + V3(0, d.Size.Y / 2 + 0.35, 0), k = k} end   -- the beanie pulled down over the chimney top, pompom up
		end
	end
end
for h, c in pairs(COSY) do
	PROPS["Cosy" .. h] = function(t)
		local tp = E("chimney10", 0.5) + 0.18 * (c.k - 1)
		if t < BT(10, 2) then return CF(c.p) end
		if t < tp then local a = 7 * sm((t - BT(10, 2)) / 0.4); return CF(c.p) * A(a * math.sin(t * 38), 0, a * math.sin(t * 31 + 1)) end
		local u = (t - tp) / 1.3
		if u > 1 then return nil end
		return CF(c.p + V3(-34 * u, 14 * u - 12 * u * u, 2 * u)) * A(280 * u, 0, 160 * u)   -- flies off toward the cat
	end
end
PROPS.CloudDeck = function() return CF(W(0, 120, 0)) end                          -- overcast grey sky (as Keep Shoveling)
PROPS.DogBody = dogBody

---------------------------------------------------------------- light: grey snowy overcast (Keep Shoveling's measured look)
local function lk(t, f) f[1] = t; return f end
local base = {br = 1.4, ex = -0.7, ar = 150, ag = 156, ab = 168, tr = 226, tg = 232, tb = 246, sat = -0.12, con = 0.12, cb = -0.03, ad = 0.3, dr = 186, dg = 190, db = 198, hz = 2.0, cl = 0.95}
local light = {lk(0, base)}

local story = {
	actors = {Sam = sam, Dad = dad, Mom = mom, Grandpa = grandpa, Juno = juno, Leo = leo, Grandma = grandma},
	drift = function() return nil end, giant = function() return nil end, props = PROPS, chains = {Scarf = scarf},
	bursts = {}, flights = {}, light = light, fill = 0.9, shakes = {},
}
-- the only contacts allowed by SHM's contact check: Sam's hands on his needles, the loop in Mom's teeth
story.contactOK = function(a, b, t)
	local who = b:match("^(%w+)%.")
	if a:sub(1, 7) == "Needles" then
		local owner = a:match("^Needles(%w*)%.")
		if owner == "" then owner = "Sam" end
		if who == owner and (b:find("Hand$")) then return true end
	end
	if a:sub(1, 4) == "Fog." then return true end                                 -- the mist passes over everyone
	if a == "Scarf.seg" and (b:find("Foot$") or b:find("LowerLeg$")) then return true end   -- stepping over the scarf on the snow
	if a:sub(1, 9) == "YarnBall." and who == "Mom" and b:find("Hand$") and t > BT(12, 2) - 0.2 and t < E("threw12", 0.4) then return true end
	if a:sub(1, 5) == "Loop." and b:sub(1, 4) == "Mom." and b:find("Head") and t > E("caught3", 0.3) then return true end
	return false
end
story.setCheck = {"Cat", "YarnBall", "DogBody", "CosySam", "CosyLeo", "CosySage"}
story.setOK = function(name, hit, t)                                              -- each cosy sits on its own chimney until it pops
	if name:sub(1, 4) == "Cosy" and hit.Name:find("^HChimney") and hit:IsDescendantOf(workspace.Set.SH.Houses[name:sub(5)]) and t < E("chimney10", 0.5) + 0.6 then return true end
	return false
end
story.warm = function() return W(X0 + 7.5, 4.8, WALKZ - 2.5), W(X0, 4.4, WALKZ), 50 end
task.spawn(B.start, story)

---------------------------------------------------------------- cameras v6: one lens (FOV 50), eye level, one motivated move per shot.
-- Walk shots follow the ROOT at a fixed height (no step bob in the frame); aims sit at head height.
local FOV, EYE, HEAD = 50, 4.8, 4.4
local function rt(n, ox, y, oz) return function() local p = B.root(n).Position; return V3(p.X + ox, O.Y + y, p.Z + oz) end end
local function mid(a, b, y, oz) return function() local p = (B.root(a).Position + B.root(b).Position) / 2; return V3(p.X, O.Y + y, p.Z + (oz or 0)) end end
local function at(v) return function() return v end end
local function cam(keys, ease) local out = {hold = true, ease = ease}; for _, k in ipairs(keys) do out[#out + 1] = {k[1], k[2], k[3], FOV} end; return out end

local SX = samX(SAM_STOP)
local shots = {
	[1] = {
		-- 1.1 LEAD: ahead of Sam on the house side, 20 deg off his path; he knits toward us, the scarf and the street run back to the Cold
		cam({{0, rt("Sam", 9.6, EYE, -3.2), rt("Sam", 0, HEAD - 0.6, 0)}, {1, rt("Sam", 8.6, EYE, -2.9), rt("Sam", 0, HEAD - 0.6, 0)}}),
		-- 1.2 PAN: the camera holds; it turns from Sam down the scarf to the white wall of the Cold at the end of the street
		cam({{0, at(W(5, EYE, 8.5)), rt("Sam", 0, HEAD, 0)}, {0.25, at(W(5, EYE, 8.5)), rt("Sam", 0, HEAD, 0)}, {1, at(W(5, EYE, 8.5)), at(W(-104, 11, 6))}}, true),
	},
	[2] = {
		-- 2.1 DOLLY IN: 3/4 front from the street side; he walks, drops the stitch, the dog runs up beside him, he waves
		cam({{0, rt("Sam", 6.4, EYE, 8.6), rt("Sam", 0.6, HEAD - 1.9, 0.8)}, {1, rt("Sam", 5.4, EYE, 7.3), rt("Sam", 1.0, HEAD - 1.7, 0.6)}}),   -- aim at his waist: feet and the dog in frame
		-- 2.2 TILT UP: low in the street, from the dangling loop up past his face to the frost crawling over the window behind him
		cam({{0, at(W(SX + 4.0, 2.6, WALKZ + 8.0)), at(W(SX + 0.6, 1.4, WALKZ + 0.6))}, {1, at(W(SX + 4.0, 2.6, WALKZ + 8.0)), at(W(SX + 0.6, 5.4, -0.5))}}, true),
	},
	[3] = {
		-- 3.1 TRUCK: the camera runs in with Mom from screen-right and settles on the two-shot as she bites the loop and knits it shut
		cam({{0, rt("Mom", 0, EYE, 11), rt("Mom", 0, HEAD - 0.6, 0)}, {0.4, mid("Sam", "Mom", EYE, 14.5), mid("Sam", "Mom", 3.6)}, {1, mid("Sam", "Mom", EYE, 13.5), mid("Sam", "Mom", 3.6)}}, true),
	},
}
local function catAim(y) return function() local c = catState(B.t) or {x = -120, z = 20}; return W(c.x, y, c.z) end end
local function catCam(ox, y, oz) return function() local c = catState(B.t) or {x = 50, z = 24}; return W(c.x + ox, y, c.z + oz) end end
local function ballAim(y) return function() local p = ballPos(B.t); return W(math.max(p.X, -100), y, p.Z) end end
local CS = COSY.Sam and COSY.Sam.p or W(6, 16, -18)
shots[4] = {
	-- 4.1 TRUCK: alongside Sam as he knits past his porch; the DAY 100 board slides by behind him
	cam({{0, rt("Sam", 1.6, EYE, 9.5), rt("Sam", 0, HEAD - 0.6, 0)}, {1, rt("Sam", -0.6, EYE, 9.5), rt("Sam", 0, HEAD - 0.6, 0)}}),
	-- 4.2 DOLLY OUT (leading): Sam walks at us, Mom and Dad knitting behind him, nobody in a coat
	cam({{0, rt("Sam", 6.5, EYE, 3.0), rt("Sam", -3.5, HEAD - 0.8, 0.2)}, {1, rt("Sam", 8.0, EYE, 3.4), rt("Sam", -3.5, HEAD - 0.8, 0.2)}}),   -- in line with the walk: Mom and Dad stack behind him
}
shots[5] = {
	-- 5.1 DOLLY IN: up the street to Grandma leaning out of her open window, wagging a finger
	cam({{0, at(W(GW.X - 2.5, 6.8, 13)), at(W(GW.X, 7.4, GW.Z - 0.5))}, {1, at(W(GW.X - 1.5, 7.2, 6.5)), at(W(GW.X, 7.6, GW.Z - 0.5))}}, true),
	-- 5.2 TILT UP: from Sam knitting past below, up to her open window
	cam({{0, at(W(59, 2.4, 13.5)), rt("Sam", 0, 3.6, 0)}, {1, at(W(59, 2.4, 13.5)), at(W(GW.X, 7.6, GW.Z - 0.5))}}, true),
}
shots[6] = {
	-- 6.1 DOLLY IN: 3/4 front; he walks, the wool snaps tight in his hands
	cam({{0, rt("Sam", 6.0, EYE, 7.8), rt("Sam", 0, HEAD - 0.9, 0)}, {1, rt("Sam", 4.4, EYE, 6.4), rt("Sam", 0, HEAD - 0.9, 0)}}),
	-- 6.2 TRUCK: the camera is dragged back with him as the scarf yanks him two steps
	cam({{0, rt("Sam", 1.0, EYE, 9.0), rt("Sam", 0, HEAD - 0.9, 0)}, {1, rt("Sam", -1.0, EYE, 9.0), rt("Sam", 0, HEAD - 0.9, 0)}}),
}
shots[7] = {
	-- 7.1 DOLLY IN: he turns (through us) to look down the street
	cam({{0, at(W(SY - 5, EYE, WALKZ + 8.5)), at(W(SY, HEAD - 0.4, WALKZ))}, {1, at(W(SY - 3.8, EYE, WALKZ + 6.4)), at(W(SY, HEAD - 0.3, WALKZ))}}, true),
	-- 7.2 TILT UP: from his head down the street and up to the cat, as tall as the church beside it
	cam({{0, at(W(SY + 4.5, 3.0, WALKZ + 5.5)), at(W(SY, HEAD, WALKZ))}, {1, at(W(SY + 4.5, 3.0, WALKZ + 5.5)), at(W(CAT.x + 4, 14, CAT.z - 4))}}, true),
	-- 7.3 PAN: along the sliding scarf into the paws that are unraveling it
	cam({{0, at(W(-34, 3.2, 15)), at(W(-38, 0.8, 2))}, {1, at(W(-34, 3.2, 15)), at(W(CAT.x + 7, 6, CAT.z))}}, true),
}
shots[8] = {
	-- 8.1 DOLLY IN: Sam yells the street out; Mom and Dad run out of the house behind him
	cam({{0, rt("Sam", 3.2, EYE, 9.5), rt("Sam", -0.5, HEAD - 0.8, -1.5)}, {1, rt("Sam", 2.4, EYE, 7.6), rt("Sam", -0.5, HEAD - 0.8, -1.2)}}),
}
shots[9] = {
	-- 9.1 TRUCK: down the line of knitters going twice as fast
	cam({{0, at(W(6, EYE, 12.5)), at(W(4, HEAD - 0.8, LZ))}, {1, at(W(-6, EYE, 12.5)), at(W(-8, HEAD - 0.8, LZ))}}, true),
	-- 9.2 DOLLY IN: the cat leans back and plays, pulling harder
	cam({{0, at(W(-28, 6, 26)), at(W(CAT.x, 13, CAT.z))}, {1, at(W(-33, 6.5, 21)), at(W(CAT.x, 13.5, CAT.z))}}, true),
}
shots[10] = {
	-- 10.1 TRUCK: with the whole line, heels dug in, sliding toward the paws
	cam({{0, rt("Sam", 6.5, EYE, 6.5), rt("Sam", -3, HEAD - 1.0, 0.3)}, {1, rt("Sam", 6.5, EYE, 6.5), rt("Sam", -3, HEAD - 1.0, 0.3)}}),   -- down the line from the front: the street recedes behind them
	-- 10.2 TILT UP: from the braced line to the knitted chimney cosies shaking loose
	cam({{0, at(W(1, 3.2, 21)), at(W(-5, 3.4, LZ))}, {1, at(W(1, 3.2, 21)), at(CS + V3(-4, 1, 0))}}, true),
}
shots[11] = {
	-- 11.1 DOLLY IN: Sam screams at Mom; the ball waits at the edge of frame
	cam({{0, rt("Sam", 5.5, EYE, 9.0), mid("Sam", "Mom", 3.8)}, {1, rt("Sam", 4.5, EYE, 7.6), mid("Sam", "Mom", 3.8)}}),   -- diagonal: both fit the tall frame
	-- 11.2 PAN: from Sam stepping out and pointing, to the giant ball of yarn
	cam({{0, at(W(15, EYE, 6.5)), rt("Sam", 0, HEAD - 0.6, 0)}, {1, at(W(15, EYE, 6.5)), at(W(BALL0.X, 4, BALL0.Z))}}, true),
}
shots[12] = {
	-- 12.1 TRUCK: alongside Mom running round to the ball
	cam({{0, rt("Mom", 8.5, EYE, 3.5), rt("Mom", 0, HEAD - 0.8, 0)}, {1, rt("Mom", 7.5, EYE, 4.0), rt("Mom", 0, HEAD - 0.8, 0)}}),   -- from up the sidewalk, clear of the ball
	-- 12.2 PAN: Mom shoves; the camera follows the ball rolling off down the road toward the cat
	cam({{0, at(W(14, 5.5, 34)), ballAim(4)}, {1, at(W(14, 5.5, 34)), ballAim(5)}}),
}
shots[13] = {
	-- 13.1 PAN: the cat turns and pounces after the ball, into the white
	cam({{0, at(W(-30, 6, 38)), catAim(10)}, {1, at(W(-30, 6, 38)), catAim(10)}}),
	-- 13.2 DOLLY IN: from the street, Sam flinches as the Cold rolls down the street over the line
	cam({{0, at(W(SAMB.X, EYE, SAMB.Z + 8.5)), at(W(SAMB.X - 1, HEAD - 0.6, SAMB.Z))}, {1, at(W(SAMB.X, EYE, SAMB.Z + 7.2)), at(W(SAMB.X - 1, HEAD - 0.6, SAMB.Z))}}, true),
}
shots[14] = {
	-- 14.1 TRUCK (slow arc): it is only snow; he steps out into it, palm up
	cam({{0, rt("Sam", 3.2, EYE, 8.2), rt("Sam", 0, HEAD - 0.8, 0)}, {1, rt("Sam", -1.8, EYE, 8.6), rt("Sam", 0, HEAD - 0.8, 0)}}, true),
}
shots[15] = {
	-- 15.1 DOLLY IN: Grandma whistles from her window
	cam({{0, at(W(GW.X - 1.5, 7.2, 9)), at(W(GW.X, 7.8, GW.Z - 0.8))}, {1, at(W(GW.X - 1.0, 7.4, 4.5)), at(W(GW.X, 7.9, GW.Z - 0.8))}}, true),
	-- 15.2 TRUCK: alongside the giant cat trotting home
	cam({{0, catCam(13, 9, 25), catAim(10)}, {1, catCam(11, 9, 25), catAim(10)}}),   -- leading it: its face, not its back
	-- 15.3 DOLLY OUT: the cat sits down by Grandma's window, she waves, Sam walks up under it
	cam({{0, at(W(68, 8.5, 32)), at(W(70, 9, -2))}, {1, at(W(68, 10, 44)), at(W(72, 9.5, -2))}}, true),   -- window and Sam centred, the cat's face in profile at the right
}
for i = 1, 15 do
	local want = 0
	for _, b in ipairs(T.beats) do if b.line == i then want += 1 end end
	assert(#shots[i] == want, "line " .. i .. ": " .. #shots[i] .. " shots for " .. want .. " beats")
	SPEC[i] = {beats = shots[i], nowait = true}
end
return SPEC
