-- "Keep Whistling" (16 lines, B4 arm B). Set SH built with {whistle = true, sign = "KEEP\nWHISTLING"}; motion on the client (SHM).
-- CAMERA/ACTING v6 (as Keep Knitting): people travel, every shot has one move (lead, truck, dolly, pan, tilt). Plan: PLAN.md.
-- Street frame (SH.lua): x right, z toward the street, y up from the snow top; yaw 0 faces +z, yaw 90 faces +x.
-- Our house = Rose's (x 52-68), the baby at its lit window (S.GWIN). Lamps: S.LAMPS (chain "Lamps"), 14 = the one that never lies down.
local RS = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local T = require(RS:WaitForChild("Timeline"))
local V3, CF, rad = Vector3.new, CFrame.new, math.rad

local SPEC = {SET_KEEP = {"SH"}}
if not Run:IsClient() then
	for i = 1, 16 do SPEC[i] = {beats = {}} end
	return SPEC
end

local BF = require(RS:WaitForChild("BoldFace"))
BF.PRESETS.whistle = {eye = {w = 62, h = 68, pupil = 36, lid = 0.1}, brow = {ang = -8, y = 28, len = 74}, mouth = {"O", 0.42}}   -- puckered lips
BF.PRESETS.yawn = {eye = {w = 60, h = 40, pupil = 30, lid = 0.85}, brow = {ang = -12, y = 30, len = 74}, mouth = {"O", 1.2}}
local B = require(RS:WaitForChild("SHM"))
local A3 = require(RS:WaitForChild("B3A"))
local SH = require(RS:WaitForChild("SH"))
local O = B.O
local function E(id, d) return T.ev[id] + (d or 0) end
local function BT(line, k)
	for _, b in ipairs(T.beats) do if b.line == line and b.k == k then return b.start end end
	error("no beat " .. line .. "." .. k)
end
local function BE(line, k)
	for _, b in ipairs(T.beats) do if b.line == line and b.k == k then return b.stop end end
	error("no beat " .. line .. "." .. k)
end
local function A(x, y, z) return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0)) end
local function W(x, y, z) return O + V3(x, y, z) end
local function sm(u) u = math.clamp(u, 0, 1); return u * u * (3 - 2 * u) end
local function lerp(a, b, u) return a + (b - a) * u end
local function yawTo(dx, dz) return math.deg(math.atan2(dx, dz)) end

---------------------------------------------------------------- poses (+X on a shoulder or hip swings forward, + on Waist leans forward, - on Neck looks up)
local PO = {}
PO.stand = {}
PO.walk = {Neck = A(-4)}
PO.sneeze0 = {Waist = A(-10), Neck = A(-16), LeftShoulder = A(20, 0, -10), RightShoulder = A(20, 0, 10), LeftElbow = A(30), RightElbow = A(30)}   -- the in-breath
PO.sneeze = {Waist = A(28), Neck = A(20), LeftShoulder = A(-14, 0, -16), RightShoulder = A(-14, 0, 16), LeftElbow = A(20), RightElbow = A(20)}   -- ACHOO, arms flung back: face clear
PO.freeze = {Waist = A(-4), Neck = A(-10), LeftShoulder = A(14, 0, -18), RightShoulder = A(14, 0, 18), LeftElbow = A(10), RightElbow = A(10)}
PO.run = {Waist = A(14), LeftShoulder = A(40, 0, -10), RightShoulder = A(-20, 0, 10), LeftElbow = A(60), RightElbow = A(60)}
PO.whistleUp = {Waist = A(-10), Neck = A(-30), LeftShoulder = A(10, 0, -12), RightShoulder = A(10, 0, 12), LeftElbow = A(20), RightElbow = A(20)}
PO.wagA = {Neck = A(4), LeftShoulder = A(10, 0, -8), LeftElbow = A(14), RightShoulder = A(128, 0, 18), RightElbow = A(40)}
PO.wagB = {Neck = A(4), LeftShoulder = A(10, 0, -8), LeftElbow = A(14), RightShoulder = A(128, 0, 30), RightElbow = A(62)}
PO.scratch = {Neck = A(8), RightShoulder = A(150, 0, 30), RightElbow = A(120), LeftShoulder = A(8, 0, -8), LeftElbow = A(10)}
PO.yell = {Waist = A(-6), Neck = A(-8), LeftShoulder = A(20, 0, -12), LeftElbow = A(30), RightShoulder = A(150, 0, 20), RightElbow = A(30)}
PO.yellB = {Waist = A(-6), Neck = A(-8), LeftShoulder = A(20, 0, -12), LeftElbow = A(30), RightShoulder = A(150, 0, 40), RightElbow = A(55)}
PO.whistleA = {Neck = A(-12), LeftShoulder = A(12, 0, -10), RightShoulder = A(12, 0, 10), LeftElbow = A(18), RightElbow = A(18)}
PO.whistleB = {Neck = A(-16), Waist = A(-3), LeftShoulder = A(16, 0, -12), RightShoulder = A(16, 0, 12), LeftElbow = A(24), RightElbow = A(24)}
PO.back = {Waist = A(-10), Neck = A(-6), LeftShoulder = A(34, 0, -8), RightShoulder = A(34, 0, 8), LeftElbow = A(44), RightElbow = A(44)}
PO.conductA = {Neck = A(-6), LeftShoulder = A(70, 0, -30), RightShoulder = A(70, 0, 30), LeftElbow = A(30), RightElbow = A(30)}   -- hands out, palms down, slow
PO.conductB = {Neck = A(-6), LeftShoulder = A(55, 0, -34), RightShoulder = A(55, 0, 34), LeftElbow = A(20), RightElbow = A(20)}
PO.pat = {Waist = A(34), Neck = A(10), RightShoulder = A(60, 0, 6), RightElbow = A(10), LeftShoulder = A(10, 0, -10), LeftElbow = A(10)}
PO.patB = {Waist = A(36), Neck = A(12), RightShoulder = A(52, 0, 6), RightElbow = A(10), LeftShoulder = A(10, 0, -10), LeftElbow = A(10)}
PO.lookUp = {Neck = A(-26), Waist = A(-6)}
PO.sill = {Waist = A(8), Neck = A(-6), LeftShoulder = A(50, 0, 14), RightShoulder = A(50, 0, -14), LeftElbow = A(60), RightElbow = A(60)}
PO.clap = {Waist = A(6), Neck = A(-10), LeftShoulder = A(60, 0, 26), RightShoulder = A(60, 0, -26), LeftElbow = A(80), RightElbow = A(80)}
PO.sit = {LeftHip = A(88), RightHip = A(88), LeftShoulder = A(10, 0, -16), RightShoulder = A(10, 0, 16), Waist = A(-6)}    -- sitting in the snow, legs out
PO.sitStretch = {LeftHip = A(88), RightHip = A(88), Waist = A(-14), Neck = A(-10), LeftShoulder = A(170, 0, -14), RightShoulder = A(170, 0, 14), LeftElbow = A(10), RightElbow = A(10)}
PO.stretch = {Waist = A(-10), Neck = A(-12), LeftShoulder = A(170, 0, -14), RightShoulder = A(170, 0, 14), LeftElbow = A(10), RightElbow = A(10)}
PO.rub = {Neck = A(6), LeftShoulder = A(140, 0, 26), LeftElbow = A(140), RightShoulder = A(8, 0, 8), RightElbow = A(10)}
PO.hug = {Neck = A(-10), LeftShoulder = A(-5), RightShoulder = A(-5), LeftElbow = A(89), RightElbow = A(89)}   -- upper arms hang, forearms forward across the short boy's shoulders (clear of his head)
PO.hugB = {Neck = A(-16), LeftShoulder = A(104), RightShoulder = A(104), LeftElbow = A(12), RightElbow = A(12)}   -- arms round his big brother's waist

local function key(list, t, f) f[1] = t; list[#list + 1] = f end
local function jump(list, t, f) list[#list + 1] = {t, _cut = true}; f[1] = t; list[#list + 1] = f end
local function park(list, t) jump(list, t, {x = 0, z = 60, h = -40, yaw = 0, pose = PO.stand, walk = 0, cad = 1, heave = 0}) end
local function toggle(list, t0, t1, a, b, dt, extra)
	local k = 0
	while t0 + k * dt < t1 do
		local f = {pose = (k % 2 == 0) and a or b}
		for n, v in pairs(extra or {}) do f[n] = v end
		key(list, t0 + k * dt, f); k += 1
	end
end
local function smoothFill(list)   -- pose-only keys take x, z, h, yaw by time between the keys that set them (a jump stays a jump)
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

---------------------------------------------------------------- places
local WALKZ, SPEED = 3.6, 2.6
local GW = SH.GWIN or V3(64.6, 7.2, -8)
local LAMPS = SH.LAMPS
local SNIF = 6                                    -- lamp 6 (46, 1.5) sniffs Sam on line 2
local TAKER = 4                                   -- lamp 4 (14, 1.5) takes Bro in the flashback
local ODD = 14                                    -- the one that never lies down (in our yard)
local PURR = 6                                    -- lies along the sidewalk toward our door, purrs under Sam's hand
local LINEZ = 8                                   -- the whistling line stands in the road, 5 apart
local LINE = {Sam = 61, Mom = 56, Dad = 51, Grandpa = 46, Leo = 41, Juno = 36}
-- the marchers gather in two staggered rows in the road (lying down later toward +z, 5 apart in x: no lamp touches another)
local GATHER = {[3] = {44, 12.5}, [4] = {54, 12.5}, [5] = {64, 12.5}, [8] = {74, 12.5}, [9] = {49, 14.5}, [10] = {59, 14.5}, [11] = {69, 14.5}, [12] = {79, 14.5}}

---------------------------------------------------------------- Sam
local X0 = 33
local T_SNZ = E("sneeze2", -0.1)                  -- stops to sneeze
local XS = X0 + SPEED * T_SNZ                     -- ~47.1: just past lamp 6
local sam = {{0, x = X0, z = WALKZ, h = 0, yaw = 90, pose = PO.walk, mood = "whistle", walk = 0.75, heave = 0}}
key(sam, T_SNZ, {x = XS, z = WALKZ, yaw = 90, walk = 0.75})
key(sam, T_SNZ + 0.1, {walk = 0, pose = PO.sneeze0, mood = "shocked", yaw = 70})
key(sam, E("sneeze2", 0.25), {pose = PO.sneeze, mood = "blank"})
key(sam, E("sneeze2", 0.6), {pose = PO.stand, mood = "worried"})
key(sam, E("creaked2", 0.1), {pose = PO.freeze, mood = "scared", yaw = 70})
key(sam, E("sniffed2", 0.0), {pose = PO.freeze, mood = "scared"})
-- 3: Mom whistles the lamp up; 3.2 she walks him on toward home, wagging a finger
key(sam, E("snapped3", 0.15), {pose = PO.stand, mood = "worried", yaw = 90})
key(sam, BT(3, 2) + 0.1, {x = XS, z = WALKZ, yaw = 90, walk = 0.75, mood = "grin", pose = PO.walk})
key(sam, BE(3, 2), {x = XS + SPEED * (BE(3, 2) - BT(3, 2) - 0.1), z = WALKZ, yaw = 90, walk = 0.75})
park(sam, BT(4, 1))
-- 5-6: on the sidewalk under our window; looks back at the lamps, then up at the baby
jump(sam, BT(5, 1), {x = 60, z = WALKZ + 0.6, h = 0, yaw = -90, pose = PO.stand, mood = "worried", walk = 0, cad = 1, heave = 0})
key(sam, BT(6, 1), {x = 60, z = WALKZ + 0.6, yaw = -90, mood = "scared"})
key(sam, BT(6, 1) + 0.4, {yaw = 160, pose = PO.lookUp, mood = "worried"})
-- 7: into the line; 8-9 whistling
jump(sam, BT(7, 1), {x = 62.5, z = WALKZ + 0.6, h = 0, yaw = 160, pose = PO.lookUp, mood = "worried", walk = 0, cad = 1, heave = 0})
key(sam, BT(7, 2), {x = 62.5, z = WALKZ + 0.6, yaw = 160})
key(sam, BT(7, 2) + 0.2, {yaw = 10, walk = 0.9, cad = 1.3, pose = PO.walk, mood = "whistle"})
key(sam, BT(7, 2) + 1.2, {x = LINE.Sam, z = LINEZ, walk = 0.9})
key(sam, BT(7, 2) + 1.35, {walk = 0, yaw = 0})
toggle(sam, BT(7, 2) + 1.4, BT(9, 2), PO.whistleA, PO.whistleB, 0.3, {mood = "whistle"})
-- 9.2 the lamps hop at us: he backs toward the house, still whistling
key(sam, BT(9, 2), {x = LINE.Sam, z = LINEZ, yaw = 0, walk = 0, pose = PO.back, mood = "scared"})
key(sam, BT(9, 2) + 0.15, {walk = 0.6, cad = 1})
key(sam, BE(9, 2) - 0.1, {x = LINE.Sam, z = LINEZ - 2.2, walk = 0.6, mood = "whistle"})
key(sam, BE(9, 2), {walk = 0})
-- 10: he sees the heads bob; 11: turns to the line, then walks out to the lamps whistling slow, conducting
key(sam, BT(10, 1) + 0.6, {pose = PO.stand, mood = "shocked"})
key(sam, BT(10, 2) + 0.3, {mood = "grin"})
key(sam, BT(11, 1), {x = LINE.Sam, z = LINEZ - 2.2, yaw = 0, walk = 0, pose = PO.stand, mood = "determined"})
key(sam, BT(11, 1) + 0.3, {yaw = -100, pose = PO.yell})
toggle(sam, BT(11, 1) + 0.3, BE(11, 1) - 0.1, PO.yell, PO.yellB, 0.25, {mood = "determined"})
key(sam, BT(11, 2), {x = LINE.Sam, z = LINEZ - 2.2, yaw = 0, walk = 0.5, cad = 0.7, pose = PO.conductA, mood = "whistle"})
key(sam, BE(12, 2) - 0.2, {x = LINE.Sam, z = LINEZ + 1.0, walk = 0.5})
toggle(sam, BT(11, 2), BE(12, 2) - 0.2, PO.conductA, PO.conductB, 0.55, {mood = "whistle"})
key(sam, BE(12, 2) - 0.1, {walk = 0, pose = PO.stand, mood = "grin"})
-- 13.2 he walks to the purring lamp by our door and pats its head
local PURRHEAD = V3(55.6, 0, 1.5)
jump(sam, BT(13, 2), {x = PURRHEAD.X + 0.4, z = PURRHEAD.Z + 3.6, h = 0, yaw = 180, pose = PO.walk, mood = "grin", walk = 0.6, cad = 1, heave = 0})
key(sam, BT(13, 2) + 0.4, {x = PURRHEAD.X + 0.4, z = PURRHEAD.Z + 2.6, walk = 0.6})
key(sam, BT(13, 2) + 0.5, {walk = 0, pose = PO.pat})
toggle(sam, BT(13, 2) + 0.5, BE(13, 2), PO.pat, PO.patB, 0.3, {mood = "grin"})
park(sam, BT(14, 1))
-- 15: morning, he watches the hug from the sidewalk; 16: night, under the window, looking up
jump(sam, BT(16, 2), {x = 63.5, z = WALKZ + 1.2, h = 0, yaw = 170, pose = PO.lookUp, mood = "worried", walk = 0, cad = 1, heave = 0})
key(sam, BT(16, 3) + 0.4, {mood = "scared"})
stable(sam)

---------------------------------------------------------------- Mom
local MOMAT = V3(XS + 3.8, 0, WALKZ + 1.4)
local mom = {}
park(mom, 0)
jump(mom, BT(3, 1), {x = 57, z = -1.5, h = 0, yaw = -120, pose = PO.run, mood = "whistle", walk = 1.2, cad = 1.8, heave = 0})
key(mom, BT(3, 1) + 1.1, {x = MOMAT.X, z = MOMAT.Z, yaw = -110, walk = 1.2})
key(mom, BT(3, 1) + 1.25, {walk = 0, pose = PO.whistleUp, yaw = -100})
key(mom, E("snapped3", 0.2), {pose = PO.stand, mood = "grin"})
key(mom, BT(3, 2), {x = MOMAT.X, z = MOMAT.Z, yaw = -90, mood = "suspicious"})
key(mom, BT(3, 2) + 0.1, {yaw = 90, walk = 0.75, cad = 1, pose = PO.wagA})
toggle(mom, BT(3, 2) + 0.1, BE(3, 2), PO.wagA, PO.wagB, 0.22, {mood = "suspicious"})
key(mom, BE(3, 2), {x = MOMAT.X + SPEED * (BE(3, 2) - BT(3, 2) - 0.1), z = MOMAT.Z, walk = 0.75})
park(mom, BT(4, 1))
-- 7: out of the door to the road, yelling; then her place in the line
jump(mom, BT(7, 1), {x = 58.5, z = -1.0, h = 0, yaw = 20, pose = PO.run, mood = "shocked", walk = 1.1, cad = 1.6, heave = 0})
key(mom, BT(7, 1) + 1.0, {x = LINE.Mom, z = LINEZ, walk = 1.1})
key(mom, BT(7, 1) + 1.1, {walk = 0, pose = PO.yell, yaw = -30})
toggle(mom, BT(7, 1) + 1.1, BE(7, 1), PO.yell, PO.yellB, 0.22, {mood = "determined"})
key(mom, BT(7, 2), {x = LINE.Mom, z = LINEZ, yaw = 0, pose = PO.whistleA, mood = "whistle", walk = 0})
toggle(mom, BT(7, 2), BT(9, 2), PO.whistleA, PO.whistleB, 0.33, {mood = "whistle"})
key(mom, BT(9, 2), {x = LINE.Mom, z = LINEZ, pose = PO.back, mood = "scared", walk = 0.6, cad = 1})
key(mom, BE(9, 2) - 0.1, {x = LINE.Mom, z = LINEZ - 2.2, walk = 0.6})
key(mom, BE(9, 2), {walk = 0, pose = PO.whistleA, mood = "whistle"})
toggle(mom, BE(9, 2), BT(12, 2), PO.whistleA, PO.whistleB, 0.5, {mood = "whistle"})
key(mom, BT(12, 2) + 1.0, {pose = PO.stand, mood = "grin"})
park(mom, BT(13, 1))
stable(mom)

---------------------------------------------------------------- the line: Dad, Grandpa, Leo, Juno run out (7.2) and whistle (8-12)
local crowd = {}
local RUNFROM = {Dad = {36, 4}, Grandpa = {26, 6.5}, Leo = {18, 9}, Juno = {12, 11}}
for _, n in ipairs({"Dad", "Grandpa", "Leo", "Juno"}) do
	local l = {}
	park(l, 0)
	local f = RUNFROM[n]
	jump(l, BT(7, 2), {x = f[1], z = f[2], h = 0, yaw = 70, pose = PO.run, mood = "whistle", walk = 1.1, cad = 1.6, heave = 0})
	key(l, BT(7, 2) + 1.3, {x = LINE[n], z = LINEZ, walk = 1.1})
	key(l, BT(7, 2) + 1.45, {walk = 0, yaw = 0, pose = PO.whistleA})
	toggle(l, BT(7, 2) + 1.45, BT(9, 2), PO.whistleA, PO.whistleB, 0.3 + 0.02 * #n, {mood = "whistle"})
	key(l, BT(9, 2), {x = LINE[n], z = LINEZ, yaw = 0, pose = PO.back, mood = "scared", walk = 0.6, cad = 1})
	key(l, BE(9, 2) - 0.1, {x = LINE[n], z = LINEZ - 2.2, walk = 0.6})
	key(l, BE(9, 2), {walk = 0, pose = PO.whistleA, mood = "whistle"})
	toggle(l, BE(9, 2), BT(12, 2), PO.whistleA, PO.whistleB, 0.5 + 0.02 * #n, {mood = "whistle"})
	key(l, BT(12, 2) + 1.0, {pose = PO.stand, mood = "grin"})
	park(l, BT(13, 1))
	crowd[n] = l
end
-- 15: Grandpa hurries up the sidewalk to his little brother and hugs him
local HUG = V3(50, 0, 9.5)                        -- Bro stands here (he woke at row A x 49)
local gp = crowd.Grandpa
jump(gp, BT(15, 1), {x = HUG.X - 9, z = WALKZ + 1.5, h = 0, yaw = 80, pose = PO.run, mood = "shocked", walk = 1.0, cad = 1.4, heave = 0})
key(gp, BT(15, 1) + 1.3, {x = HUG.X - 1.9, z = HUG.Z - 0.6, yaw = 70, walk = 1.0})
key(gp, BT(15, 1) + 1.45, {walk = 0, pose = PO.stand, mood = "cry"})
key(gp, BT(15, 2) + 0.1, {x = HUG.X - 1.6, z = HUG.Z - 0.47, yaw = 74, pose = PO.hug, mood = "cry"})
park(gp, BT(16, 1))
for _, l in pairs(crowd) do stable(l) end

---------------------------------------------------------------- Bro: the flashback (4) and the morning (14-15)
local bro = {}
park(bro, 0)
local BX0 = 9.6
local BSTOP = BT(4, 1) + 1.15
local BX1 = BX0 + SPEED * 1.15
jump(bro, BT(4, 1), {x = BX0, z = WALKZ, h = 0, yaw = 90, pose = PO.walk, mood = "whistle", walk = 0.75, cad = 1, heave = 0})
key(bro, BSTOP, {x = BX1, z = WALKZ, walk = 0.75})
key(bro, BSTOP + 0.1, {walk = 0, pose = PO.stand, mood = "worried"})
key(bro, BSTOP + 0.35, {pose = PO.scratch, mood = "worried"})
key(bro, BT(4, 2) + 0.4, {pose = PO.lookUp, mood = "scared", yaw = 60})
park(bro, E("took4", 0.0))
-- 14: sits in the snow where his lamp lay, rubs his eyes; 15 stands for the hug
jump(bro, BT(14, 2), {x = 49, z = 11.5, h = -1.15, yaw = -20, pose = PO.sit, mood = "yawn", walk = 0, cad = 1, heave = 0})
key(bro, BT(14, 2) + 0.6, {pose = PO.sitStretch, mood = "yawn"})
key(bro, BT(14, 2) + 1.4, {pose = PO.sit, mood = "blank"})
jump(bro, BT(15, 1), {x = HUG.X, z = HUG.Z, h = 0, yaw = -110, pose = PO.rub, mood = "blank", walk = 0, cad = 1, heave = 0})
key(bro, BT(15, 1) + 1.0, {pose = PO.stand, mood = "shocked"})
key(bro, BT(15, 2) + 0.1, {pose = PO.hugB, mood = "grin"})
park(bro, BT(16, 1))
stable(bro)

---------------------------------------------------------------- the lamp people waking up (14)
local wakers = {}
local WAKE = {Otto = {54, 12, -30, 0.3}, Whip = {64, 12.2, 15, 0.0}, Grey = {59, 15.5, -10, 0.55}}
for n, w in pairs(WAKE) do
	local l = {}
	park(l, 0)
	jump(l, BT(14, 1), {x = w[1], z = w[2], h = -1.15, yaw = w[3], pose = PO.sit, mood = "blank", walk = 0, cad = 1, heave = 0})
	key(l, BT(14, 1) + 0.5 + w[4], {pose = PO.sitStretch, mood = "yawn"})
	key(l, BT(14, 2) + 0.8 + w[4], {pose = PO.sit, mood = "blank"})
	key(l, BT(14, 2) + 1.4 + w[4], {h = 0, pose = PO.stretch, mood = "yawn"})
	park(l, BT(15, 1))
	stable(l)
	wakers[n] = l
end

---------------------------------------------------------------- the baby at the window (h: he stands on a step inside the lit room)
local baby = {}
park(baby, 0)
local function babyAt(t0, mood, pose)
	jump(baby, t0, {x = GW.X, z = GW.Z - 1.0, h = 3.3, yaw = 0, pose = pose or PO.sill, mood = mood, walk = 0, cad = 1, heave = 0})
end
babyAt(BT(5, 1), "grin")
key(baby, E("baby6", 0), {mood = "grin"})
key(baby, E("cant6", -0.2), {mood = "whistle"})                 -- he tries: just a round little mouth
key(baby, E("cant6", 0.25), {mood = "sad"})
key(baby, E("cant6", 0.6), {mood = "grin", pose = PO.clap})
park(baby, BT(7, 1))
babyAt(BT(13, 1), "grin", PO.clap)
key(baby, E("giggled13", 0), {pose = PO.sill, mood = "grin"})
toggle(baby, E("giggled13", 0), BE(13, 1), PO.clap, PO.sill, 0.2, {mood = "grin"})
park(baby, BT(14, 1))
babyAt(BT(16, 1), "grin")
key(baby, BT(16, 3), {mood = "grin", pose = PO.lookUp})
key(baby, BT(16, 3) + 1.2, {pose = PO.clap})
stable(baby)

---------------------------------------------------------------- the lamps: one chain, every part placed from a per-lamp pose
-- pose = {x, z, lift, yaw (front faces), tilt (whole lamp leans to its front), bend (pole arc, deg), hp (head nods down), hy (head turn), glow, head (shown)}
local SEG, PB, HH = SH.LAMPSEG or 1.1, SH.LAMPBASE or 2.0, SH.HEADH or 2.95
local HOME = {}
for L, at in ipairs(LAMPS) do HOME[L] = {x = at[1], z = at[2], yaw = (at[2] > 10) and 180 or 0} end
local function osc(t, f, a) return a * math.sin(t * f) end
local function hopTo(p, t, t0, t1, x1, z1, hops)   -- hop from (p.x, p.z) to (x1, z1) between t0 and t1
	if t <= t0 then return end
	local u = math.clamp((t - t0) / (t1 - t0), 0, 1)
	local x0, z0 = p.x, p.z
	p.x, p.z = lerp(x0, x1, u), lerp(z0, z1, u)
	if u < 1 then
		local ph = u * hops
		p.lift = (p.lift or 0) + 1.1 * math.abs(math.sin(ph * math.pi))
		p.tilt = (p.tilt or 0) + 9 * math.cos(ph * math.pi * 2)
		p.bend = (p.bend or 0) + 10 * math.sin(ph * math.pi * 2)
		p.yaw = yawTo(x1 - x0, z1 - z0)
	end
end
local T_PULL = E("pulled8", 0.0)
local T_MARCH0, T_MARCH1 = BT(9, 1) - 0.2, BE(9, 2) - 0.1
local T_LAY = BT(12, 2)
local function lampPose(L, t)
	local h = HOME[L]
	local p = {x = h.x, z = h.z, lift = 0, yaw = h.yaw, tilt = 0, bend = 0, hp = 0, hy = 0, glow = 1, head = true}
	if t >= BT(14, 1) and t < BT(16, 1) then                       -- morning: every pole stands empty at home (14 keeps its head)
		p.glow = 0; p.head = (L == ODD)
		if L == ODD then p.yaw = yawTo(GW.X - h.x, GW.Z - h.z) end
		return p
	end
	if t >= BT(16, 1) then                                         -- night again: empty poles; 14 leans over the baby's window
		p.head = (L == ODD); p.glow = (L == ODD) and 1.3 or 0
		if L == ODD then
			p.yaw = yawTo(GW.X - h.x, GW.Z - h.z)
			local u = sm((t - BT(16, 2) - 0.1) / 1.4)
			p.bend = 64 * u; p.hp = 30 * u + osc(t, 1.6, 3) * u; p.hy = osc(t, 0.9, 6)
		end
		return p
	end
	-- 1: lamp 5 turns its head after Sam, then bends low over the sidewalk behind him
	if L == 5 then
		p.hy = 70 * sm((t - BT(1, 2) - 0.1) / 0.8) - 70 * sm((t - BT(1, 3)) / 0.6)
		p.yaw = h.yaw + 50 * sm((t - BT(1, 3)) / 0.6)
		p.bend = 70 * sm((t - BT(1, 3) - 0.1) / 0.9) * (1 - sm((t - BT(2, 1) - 0.4) / 1.0))
		p.hp = 34 * sm((t - BT(1, 3) - 0.3) / 0.8) * (1 - sm((t - BT(2, 1) - 0.4) / 1.0)) + osc(t, 20, 4) * sm((t - BT(1, 3) - 0.9) / 0.2) * (1 - sm((t - BT(2, 1)) / 0.3))
	end
	-- 2-3: lamp 6 creaks down over Sam, sniffs his hair, snaps back up when Mom whistles into its bulb
	if L == SNIF then
		p.yaw = yawTo(XS - h.x, WALKZ - h.z)
		local down = sm((t - E("creaked2", -0.15)) / 0.75)
		local up = sm((t - E("snapped3", -0.05)) / 0.18)
		local k = down * (1 - up)
		local wob = (t > E("snapped3")) and (8 * math.exp(-(t - E("snapped3")) * 5) * math.sin((t - E("snapped3")) * 30)) or 0
		p.bend = 34 * k + wob; p.hp = 44 * k + osc(t, 22, 4) * k * sm((t - E("sniffed2", -0.1)) / 0.2)
		if t >= BT(4, 1) then p.bend, p.hp, p.yaw = 0, 0, h.yaw end
	end
	-- 4 (flashback): lamp 4 bends down over Bro; he is gone
	if L == TAKER and t >= BT(4, 1) and t < BT(5, 1) then
		p.yaw = yawTo(BX1 - h.x, WALKZ - h.z)
		local d = sm((t - BT(4, 2) - 0.1) / (E("took4") - BT(4, 2) - 0.1))
		p.bend = 58 * d; p.hp = 50 * d
		p.bend = p.bend + 14 * sm((t - E("took4")) / 0.3); p.hp = p.hp + 10 * sm((t - E("took4")) / 0.3)
	end
	if t < BT(5, 1) then return p end
	-- 5: every head turns to face our house, one after another (nearest last)
	local face = yawTo(GW.X - p.x, GW.Z - p.z)
	local d = math.abs(h.x - GW.X)
	local tt = E("turned5", -0.2) + 0.6 * (1 - math.clamp(d / 120, 0, 1))
	p.yaw = lerp(h.yaw, face, sm((t - tt) / 0.5))
	-- 8: they glow brighter with the whistling, shake, and pull their poles out of the snow
	p.glow = 1 + 1.6 * sm((t - E("brighter8", -0.1)) / 1.0)
	local g = GATHER[L]
	if t >= BT(8, 1) and t < T_PULL + 0.3 then p.tilt = osc(t, 26, 2.5) * sm((t - BT(8, 2)) / 0.5) end
	if g then
		if t >= T_PULL then p.lift = 1.3 * sm((t - T_PULL) / 0.25) * (1 - sm((t - T_PULL - 0.45) / 0.3)) end
		if h.z < 10 then                                               -- house side: out into the road first, round the end of the line
			local tm = lerp(T_MARCH0, T_MARCH1, 0.4)
			hopTo(p, t, T_MARCH0 + 0.04 * L, tm, h.x, 18, 2)
			if t > tm then p.x, p.z = h.x, 18; hopTo(p, t, tm, T_MARCH1, g[1], g[2], 3) end
		else
			hopTo(p, t, T_MARCH0 + 0.04 * L, T_MARCH1, g[1], g[2], 5)
		end
		if t >= T_MARCH1 then p.x, p.z, p.yaw = g[1], g[2], 180 end
	end
	-- 10: heads bob to the tune; the dance: sway and little hops in sync
	if t >= BT(10, 1) and t < T_LAY then
		local beat = (t - BT(10, 1)) * ((t < BT(11, 2)) and 4.2 or lerp(4.2, 1.4, sm((t - BT(11, 2)) / 2.0)))
		local amp = (t < BT(11, 2)) and 1 or lerp(1, 0.4, sm((t - BT(11, 2)) / 2.0))
		p.hp = 16 * math.sin(beat * 2) * amp
		if t >= BT(10, 2) then
			p.bend = 22 * math.sin(beat) * amp
			p.hy = 10 * math.sin(beat * 0.5) * amp
			if t < BT(11, 1) then p.lift = 0.6 * math.abs(math.sin(beat)) end
		end
	end
	-- 12.2: they lie down in the snow one after another (away from the people), like sleepy dogs; 14 stays standing
	if L ~= ODD then
		local order = g and ((g[1] - 44) / 5) or (L == PURR and 3 or L)
		local u = sm((t - T_LAY - 0.12 * order) / 0.7)
		if u > 0 then
			p.glow = lerp(p.glow, 0.5, u)
			local dir = 0                                              -- lie toward +z (into the road / the far side)
			if L == PURR then dir = 90 elseif L == 7 then dir = 90 end -- along the sidewalk toward our door
			p.yaw = lerp(p.yaw, dir, u); p.tilt = 84 * u; p.lift = 0.5 * u; p.bend = lerp(p.bend, -14, u); p.hp = lerp(p.hp, 20, u); p.hy = lerp(p.hy, 0, u)
		end
		if L == PURR and t >= BT(13, 2) then                           -- dims and purrs under Sam's hand
			p.glow = 0.5 - 0.3 * sm((t - E("purred13", -0.2)) / 0.4); p.hp = 20 + osc(t, 30, 2.5)
		end
	elseif t >= T_LAY then
		p.yaw = yawTo(GW.X - h.x, GW.Z - h.z); p.glow = 1.2; p.hp = 10
	end
	return p
end
local cache, cacheT = {}, -1
local function lampParts(L, t)
	if t ~= cacheT then cache, cacheT = {}, t end
	if cache[L] then return cache[L] end
	local p = lampPose(L, t)
	local root = CF(W(p.x, p.lift, p.z)) * A(0, p.yaw + 180, 0) * A(-p.tilt, 0, 0)   -- local -Z = the lamp's front
	local out = {B = root * CF(0, 1.0, 0)}
	local cur = root * CF(0, PB, 0)
	for k = 1, 5 do
		cur = cur * A(-p.bend / 5, 0, 0)
		out["S" .. k] = cur * CF(0, SEG / 2, 0)
		cur = cur * CF(0, SEG, 0)
	end
	out.H = p.head and (cur * A(-p.hp, p.hy, 0) * CF(0, HH * 0.5 - 0.2, 0)) or nil
	if out.H then
		for k = 1, 4 do out["P" .. k] = out.H * A(0, 90 * (k - 1), 0) * CF(0, -0.23, -0.69) * A(-7, 0, 0) end
	end
	out.glow = p.glow
	cache[L] = out
	return out
end
local INFO, GLOW, PANE = {}, {}, {}
for _, p in ipairs(workspace:WaitForChild("Set"):WaitForChild("SH"):WaitForChild("Chain_Lamps"):GetChildren()) do
	INFO[p:GetAttribute("i")] = {L = p:GetAttribute("L"), k = p:GetAttribute("k")}
	if p:GetAttribute("k") == "H" then GLOW[p:GetAttribute("L")] = p:FindFirstChild("Glow") end
	if tostring(p:GetAttribute("k")):sub(1, 1) == "P" then PANE[p:GetAttribute("i")] = p end
end
local function lampChain(t, i)
	local inf = INFO[i]
	local q = lampParts(inf.L, t)
	if inf.k == "H" and GLOW[inf.L] then GLOW[inf.L].Brightness = 0.55 * q.glow; GLOW[inf.L].Range = 10 + 3 * q.glow end
	if PANE[i] then PANE[i].Transparency = math.clamp(1.05 - 0.45 * q.glow, 0, 1) end   -- glow 2 = blazing, 0 = dark (empty glass)
	return q[inf.k]
end

---------------------------------------------------------------- props: Bro's cap, snow bursts as the poles come out
local PROPS = {}
PROPS.Cap = function(t)
	if t < BT(4, 1) or (t >= BT(5, 1) and t < BT(14, 2)) or t >= BT(16, 1) then return nil end
	local r = A3.rigs.Bro
	if t < E("took4") or t >= BT(14, 2) then
		if not (r and r.world) then return nil end
		return r.world[r.head] * CF(0, 0.62, -0.05)                 -- on his head
	end
	local u = sm((t - E("took4")) / 0.45)                              -- falls to the snow where he stood
	return CF(W(BX1, lerp(5.6, 0.25, u), WALKZ)) * A(18 * u, 30, 10 * u)
end
local flights = {}
for L, g in pairs(GATHER) do
	local h = HOME[L]
	local from = W(h.x, 0.6, h.z)
	flights[#flights + 1] = {T_PULL, 0.7, from = from, to = from + V3(2.5, 0, 2.5), h = 2.2, size = 1.1, n = 6, spread = 1.2}
end

---------------------------------------------------------------- light: night, sepia flashback (4), night, morning (14-15), night (16)
local function lk(t, f) f[1] = t; return f end
local NIGHT = {ck = 20.6, br = 1.35, ex = -0.35, ar = 98, ag = 108, ab = 146, tr = 214, tg = 222, tb = 255, sat = -0.05, con = 0.14, cb = -0.02, ad = 0.25, dr = 60, dg = 70, db = 100, hz = 0.6}
local SEPIA = {ck = 20.6, br = 1.35, ex = -0.25, ar = 130, ag = 114, ab = 94, tr = 255, tg = 222, tb = 176, sat = -0.85, con = 0.22, cb = -0.02, ad = 0.25, dr = 110, dg = 96, db = 80, hz = 0.6}
local MORN = {ck = 8.2, br = 2.0, ex = -0.5, ar = 150, ag = 142, ab = 136, tr = 255, tg = 238, tb = 220, sat = 0.0, con = 0.1, cb = -0.03, ad = 0.3, dr = 220, dg = 196, db = 170, hz = 1.2}
local function copy(t) local c = {}; for k, v in pairs(t) do c[k] = v end; return c end
local light = {lk(0, copy(NIGHT))}
local function cut(t, look) light[#light + 1] = lk(t - 0.001, copy(light[#light])); light[#light + 1] = lk(t, copy(look)) end
local BLAZE = copy(NIGHT); BLAZE.ex = -1.05; BLAZE.br = 1.1   -- once the lamps blaze (8.3 on) the snow under them glares: measured luma 65-117, night wants 35-60
cut(BT(4, 1), SEPIA); cut(BT(5, 1), NIGHT); cut(BT(8, 3), BLAZE); cut(BT(14, 1), MORN); cut(BT(16, 1), BLAZE)

local story = {
	actors = {Sam = sam, Mom = mom, Dad = crowd.Dad, Grandpa = crowd.Grandpa, Leo = crowd.Leo, Juno = crowd.Juno, Baby = baby, Bro = bro,
		Otto = wakers.Otto, Whip = wakers.Whip, Grey = wakers.Grey},
	drift = function() return nil end, giant = function() return nil end, props = PROPS, chains = {Lamps = lampChain},
	bursts = {}, flights = flights, light = light, fill = 0.7, shakes = {},
}
story.contactOK = function(a, b, t)
	if a:sub(1, 4) == "Cap." and b:sub(1, 4) == "Bro." and b:find("Head") then return true end   -- on his head
	if a == "Lamps.seg" and b:sub(1, 4) == "Sam." and b:find("Hand") and t >= BT(13, 2) and t < BT(14, 1) then return true end   -- the pat
	if t >= BT(15, 2) - 0.5 and t < BT(16, 1) then                     -- the hug (arms blend in from just before the cut): only arms on torsos/arms, never heads, hair or the cap
		local function arm(n) return n:find("Arm") or n:find("Hand") end
		local function body(n) return n:find("Torso") or arm(n) end
		for _, q in ipairs({{a, b}, {b, a}}) do
			local x, y = q[1], q[2]
			if x:sub(1, 4) == "Bro." and y:sub(1, 8) == "Grandpa." and arm(x) and body(y) then return true end
			if x:sub(1, 8) == "Grandpa." and y:sub(1, 4) == "Bro." and (x:find("LowerArm") or x:find("Hand")) and body(y) then return true end
		end
	end
	return false
end
story.setCheck = {"Cap"}
story.setCheckChains = {"Lamps"}
story.setOK = function(name, hit, t)
	if name == "Lamps.LampB" then return true end                     -- the base stands in the snow / sidewalk
	return false
end
story.warm = function() return W(X0 + 7, 4.8, WALKZ + 7.5), W(X0, 4.4, WALKZ), 50 end
task.spawn(B.start, story)

---------------------------------------------------------------- cameras v6: one lens (FOV 50), eye level, one motivated move per shot
local FOV, EYE, HEAD = 50, 4.8, 4.4
local function rt(n, ox, y, oz) return function() local p = B.root(n).Position; return V3(p.X + ox, O.Y + y, p.Z + oz) end end
local function mid(a, b, y, oz) return function() local p = (B.root(a).Position + B.root(b).Position) / 2; return V3(p.X, O.Y + y, p.Z + (oz or 0)) end end
local function at(v) return function() return v end end
local function lampHead(L, oy) return function() local q = lampParts(L, B.t); local c = q.H or q.S5; return c.Position + V3(0, oy or 0, 0) end end
local function cam(keys, ease) local out = {hold = true, ease = ease}; for _, k in ipairs(keys) do out[#out + 1] = {k[1], k[2], k[3], FOV} end; return out end

local L5, L6, L4, L14 = HOME[5], HOME[SNIF], HOME[TAKER], HOME[ODD]
local shots = {
	[1] = {
		-- 1.1 LEAD: ahead of Sam on the street side; he walks at us whistling, the lamps glowing overhead, our house and the sign beyond
		cam({{0, rt("Sam", 8.0, EYE, 4.2), rt("Sam", 0, HEAD - 0.4, 0)}, {1, rt("Sam", 7.0, EYE, 3.8), rt("Sam", 0, HEAD - 0.4, 0)}}),
		-- 1.2 TILT UP: from Sam walking away to lamp 5's head turning after him
		cam({{0, at(W(L5.x - 3, 3.0, 10)), rt("Sam", 0, HEAD - 0.6, 0)}, {1, at(W(L5.x - 3, 3.0, 10)), lampHead(5, -0.5)}}, true),
		-- 1.3 PAN: the camera holds; it follows the head bending down low over the empty sidewalk
		cam({{0, at(W(L5.x + 7, EYE, 11)), lampHead(5, -0.5)}, {1, at(W(L5.x + 7, EYE, 11)), at(W(L5.x + 1, 2.4, WALKZ))}}, true),
	},
	[2] = {
		-- 2.1 TRUCK: alongside Sam walking under lamp 6; he stops and sneezes
		cam({{0, rt("Sam", 1.5, EYE, 9.0), rt("Sam", 0, HEAD - 0.6, 0)}, {1, at(W(XS - 0.2, EYE, WALKZ + 9.0)), at(W(XS, HEAD - 0.6, WALKZ))}}),
		-- 2.2 TILT UP / DOLLY IN: from Sam frozen to the lamp creaking down and sniffing his hair
		cam({{0, at(W(XS + 5.5, 3.6, WALKZ + 7.5)), at(W(XS, HEAD, WALKZ))}, {0.45, at(W(XS + 5.2, 3.8, WALKZ + 7.0)), at(W(XS - 0.4, 6.4, WALKZ - 0.5))}, {1, at(W(XS + 4.4, 4.0, WALKZ + 6.0)), at(W(XS - 0.3, 6.0, WALKZ - 0.4))}}, true),
	},
	[3] = {
		-- 3.1 TRUCK: with Mom running in whistling; the lamp snaps back up
		cam({{0, rt("Mom", 1.0, EYE, 10), rt("Mom", 0, HEAD - 0.4, 0)}, {0.5, mid("Sam", "Mom", EYE, 11), mid("Sam", "Mom", 5.0)}, {1, mid("Sam", "Mom", EYE, 11.5), mid("Sam", "Mom", 5.4)}}, true),
		-- 3.2 DOLLY OUT (lead): Mom walks him home, wagging a finger
		cam({{0, rt("Mom", 6.0, EYE, 4.0), mid("Sam", "Mom", HEAD - 0.4)}, {1, rt("Mom", 7.4, EYE, 4.6), mid("Sam", "Mom", HEAD - 0.4)}}),
	},
	[4] = {
		-- 4.1 TRUCK (sepia): alongside Bro whistling down the street fifty years ago; he stops and scratches his head
		cam({{0, rt("Bro", 1.2, EYE - 0.4, 8.5), rt("Bro", 0, HEAD - 0.8, 0)}, {1, at(W(BX1 - 0.4, EYE - 0.4, WALKZ + 8.5)), at(W(BX1, HEAD - 0.8, WALKZ))}}),
		-- 4.2 TILT DOWN: from the lamp's head bending over him down to his cap in the snow
		cam({{0, at(W(BX1 + 5.5, 4.2, WALKZ + 8)), lampHead(TAKER)}, {0.6, at(W(BX1 + 5.5, 4.2, WALKZ + 8)), at(W(BX1, 4.0, WALKZ))}, {1, at(W(BX1 + 5.5, 4.2, WALKZ + 8)), at(W(BX1, 1.0, WALKZ))}}, true),
	},
	[5] = {
		-- 5.1 PAN: along the far-side lamps as their heads turn to our house, ending on Sam under our window
		cam({{0, at(W(44, EYE, 18)), at(W(32, 7.5, 0.6))}, {1, at(W(46, EYE, 18)), at(W(60, 5.0, WALKZ))}}, true),
	},
	[6] = {
		-- 6.1 TILT UP: from Sam on the sidewalk up to the baby brother at the lit window
		cam({{0, at(W(GW.X - 1.5, 3.6, 13.5)), rt("Sam", 0, HEAD, 0)}, {0.55, at(W(GW.X - 1.2, 4.2, 12.5)), at(W(GW.X, 7.6, GW.Z))}, {1, at(W(GW.X - 1.0, 4.6, 11.0)), at(W(GW.X, 7.8, GW.Z))}}, true),
	},
	[7] = {
		-- 7.1 TRUCK: with Mom running out into the road, yelling
		cam({{0, rt("Mom", -2.0, EYE, 9.5), rt("Mom", 0, HEAD - 0.4, 0)}, {1, rt("Mom", -0.6, EYE, 9.0), rt("Mom", 0, HEAD - 0.4, 0)}}),
		-- 7.2 TRUCK: down the road as the neighbours run into the line, whistling
		cam({{0, at(W(30, EYE, 17)), at(W(36, HEAD - 0.6, LINEZ))}, {1, at(W(52, EYE, 17)), at(W(56, HEAD - 0.6, LINEZ))}}, true),
	},
	[8] = {
		-- 8.1 TILT UP: from the whistling line up to the lamps blazing brighter
		cam({{0, at(W(55, 3.6, 17)), at(W(55, HEAD - 0.2, LINEZ))}, {1, at(W(55, 3.6, 17)), at(W(48, 8.5, 0.6))}}, true),
		-- 8.2 PAN: along the far-side lamps, shaking and blazing
		cam({{0, at(W(40, EYE, 17)), at(W(28, 7.5, 0.6))}, {1, at(W(40, EYE, 17)), at(W(46, 7.5, 0.6))}}, true),
		-- 8.3 DOLLY OUT: the lamps pull their poles out of the snow
		cam({{0, at(W(33, 4.0, 9)), at(W(30, 3.5, 0.6))}, {1, at(W(36, 4.6, 14)), at(W(30, 4.0, 0.6))}}, true),
	},
	[9] = {
		-- 9.1 DOLLY BACK: low in the road ahead of them as they hop down the street at us
		cam({{0, at(W(30, 3.6, 13.5)), at(W(18, 5.5, 14))}, {1, at(W(40, 3.6, 13.5)), at(W(28, 5.5, 14))}}, true),
		-- 9.2 TRUCK: Sam backs toward the house, the lamps hopping in behind the line
		cam({{0, rt("Sam", 4.5, EYE, 7.5), rt("Sam", -1.5, HEAD - 0.4, 0)}, {1, rt("Sam", 3.5, EYE, 7.0), rt("Sam", -1.5, HEAD - 0.4, 0)}}),
	},
	[10] = {
		-- 10.1 DOLLY IN: Sam sees their heads bob to the tune
		cam({{0, rt("Sam", 2.0, EYE, 10.5), rt("Sam", 0, HEAD - 0.2, 0)}, {1, rt("Sam", 1.6, EYE, 8.4), rt("Sam", 0, HEAD - 0.2, 0)}}),
		-- 10.2 TRUCK: along the dancing lamps
		cam({{0, at(W(37, 5.4, 10)), at(W(60, 6.5, 13.5))}, {1, at(W(43, 5.4, 10)), at(W(66, 6.5, 13.5))}}, true),   -- along the rows: many lamps stack in the tall frame
	},
	[11] = {
		-- 11.1 TRUCK: Sam turns to the line and shouts
		cam({{0, at(W(52.4, EYE + 0.5, 0.5)), at(W(LINE.Sam, HEAD - 0.6, LINEZ - 2.0))}, {1, at(W(53.6, EYE + 0.5, 1.3)), at(W(LINE.Sam, HEAD - 0.6, LINEZ - 2.0))}}, true),   -- he steps out and yells down the line (yaw -100): from the house side, his face, the lamp rows glowing behind
		-- 11.2 DOLLY with him: behind his shoulder as he walks out to the lamps whistling slow
		cam({{0, rt("Sam", 3.6, EYE + 0.8, -8.5), rt("Sam", -1.0, HEAD + 0.4, 5)}, {1, rt("Sam", 3.6, EYE + 0.8, -8.5), rt("Sam", -1.0, HEAD + 0.4, 5)}}),
	},
	[12] = {
		-- 12.1 PAN: the lamps sway slower
		cam({{0, at(W(83, 5.2, 9.5)), at(W(62, 6.5, 13.5))}, {1, at(W(83, 5.2, 9.5)), at(W(52, 6.0, 14))}}, true),
		-- 12.2 TILT DOWN: they lie down in the snow one after another; lamp 14 still stands by our house
		cam({{0, at(W(71, 5.4, 9.5)), at(W(62, 7, 15))}, {1, at(W(71, 5.4, 9.5)), at(W(58, 1.6, 18))}}, true),
	},
	[13] = {
		-- 13.1 DOLLY IN: the baby giggles at the window
		cam({{0, at(W(GW.X - 1.0, 6.4, 6.5)), at(W(GW.X, 7.6, GW.Z - 0.5))}, {1, at(W(GW.X - 0.8, 6.8, 2.5)), at(W(GW.X, 7.6, GW.Z - 0.5))}}, true),
		-- 13.2 TRUCK: Sam walks to the lamp lying by our door and pats it; it dims and purrs
		cam({{0, at(W(PURRHEAD.X + 4.0, 4.2, PURRHEAD.Z - 6.0)), at(W(PURRHEAD.X + 0.3, 2.8, PURRHEAD.Z + 1.6))}, {1, at(W(PURRHEAD.X + 3.0, 4.0, PURRHEAD.Z - 5.3)), at(W(PURRHEAD.X + 0.3, 2.8, PURRHEAD.Z + 1.6))}}, true),   -- from our front yard: Sam's face over the lamp's head
	},
	[14] = {
		-- 14.1 TILT DOWN: morning; from an empty lamp pole down to people sitting up in the snow
		cam({{0, at(W(51, 6.0, 25.5)), at(W(46, 9, 0.6))}, {1, at(W(51, 6.0, 25.5)), at(W(57, 2.4, 13))}}, true),
		-- 14.2 TRUCK: along the waking people (Bro in his cap among them); lamp 14 still has its head
		cam({{0, at(W(45, 5.6, 25.5)), at(W(51, 2.6, 12.5))}, {1, at(W(53, 5.6, 25.5)), at(W(59, 2.6, 13))}}, true),
	},
	[15] = {
		-- 15.1 TRUCK: alongside Grandpa hurrying up the street to his little brother
		cam({{0, at(W(HUG.X + 4, EYE, 17)), at(W(HUG.X - 8.5, HEAD - 0.4, WALKZ + 1.5))}, {1, at(W(HUG.X + 4, EYE, 17)), mid("Grandpa", "Bro", HEAD - 0.6)}}, true),   -- PAN: he runs at us, then to Bro
		-- 15.2 DOLLY IN: the hug
		cam({{0, at(W(HUG.X + 5.0, EYE + 0.4, HUG.Z + 8)), at(W(HUG.X - 0.8, HEAD, HUG.Z - 0.3))}, {1, at(W(HUG.X + 3.6, EYE + 0.3, HUG.Z + 6)), at(W(HUG.X - 0.8, HEAD, HUG.Z - 0.3))}}, true),   -- over Bro's shoulder onto Grandpa's face
	},
	[16] = {
		-- 16.1 DOLLY IN: night; one lamp still standing in our yard, its head turned to the window
		cam({{0, at(W(L14.x + 4, EYE, 16)), at(W(L14.x - 1, 7, L14.z))}, {1, at(W(L14.x + 3, EYE, 11)), at(W(L14.x - 1.5, 7.5, L14.z - 1))}}, true),
		-- 16.2 TILT UP: from Sam on the sidewalk up as it leans over the baby's window
		cam({{0, at(W(GW.X + 3.5, 3.8, 12)), rt("Sam", 0, HEAD, 0)}, {1, at(W(GW.X + 3.5, 3.8, 12)), at(W(GW.X + 1.5, 8.0, GW.Z + 1))}}, true),
		-- 16.3 DOLLY IN: the baby looks up into the light, giggling
		cam({{0, at(W(GW.X + 1.5, 6.6, 6.5)), at(W(GW.X + 0.4, 8.0, GW.Z - 0.2))}, {1, at(W(GW.X + 0.9, 7.0, 2.5)), at(W(GW.X + 0.3, 8.1, GW.Z - 0.2))}}, true),
	},
}
for i = 1, 16 do
	local want = 0
	for _, b in ipairs(T.beats) do if b.line == i then want += 1 end end
	assert(#shots[i] == want, "line " .. i .. ": " .. #shots[i] .. " shots for " .. want .. " beats")
	SPEC[i] = {beats = shots[i], nowait = true}
end
return SPEC
