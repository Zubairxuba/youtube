-- "Keep Dancing" (18 lines, B3). One set (B3D), all motion and light on the client (B3DM). Plan: PLAN.md.
-- Places are plaza coordinates from the box's foot (P.at): +z toward the crowd and the first camera, ballerina on the box, hatch at (22, 37, 14).
local RS = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local T = require(RS:WaitForChild("Timeline"))
local V3, CF, rad = Vector3.new, CFrame.new, math.rad

local SPEC = {SET_KEEP = {"B3D"}}
if not Run:IsClient() then
	for i = 1, 18 do SPEC[i] = {beats = {}} end
	return SPEC
end

local B = require(RS:WaitForChild("B3DM"))
local P = require(RS:WaitForChild("B3D"))
local function L(n, d) return T.shots[n].start + (d or 0) end
local function E(id, d) return T.ev[id] + (d or 0) end
local function BT(line, k)
	for _, b in ipairs(T.beats) do if b.line == line and b.k == k then return b.start end end
	error("no beat " .. line .. "." .. k)
end
local END = T.END + 9
local function A(x, y, z) return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0)) end
local function wd(x, y, z) return P.at(x, y, z) end
local HATCH = wd(22, 37, 14)

---------------------------------------------------------------- music: beats per second (dancers bob with it), and the ballerina's spin
local tempo = {
	{0, hz = 1.7}, {E("twice10", -0.45), hz = 1.7}, {E("twice10", 0.35), hz = 3.4}, {E("slow16", -0.4), hz = 3.4},
	{E("slow16", 1.1), hz = 0.0}, {E("out17", -0.5), hz = 0.0}, {E("out17", 0.4), hz = 1.7},
}
-- a twirl is rows {t0, w, set} then {t1, w = 0}; set puts her yaw at endYaw minus the turns, so she lands exactly on endYaw
local spin = {{0, w = 0, set = 0}}
local function twirl(t0, t1, turns, endYaw)
	spin[#spin + 1] = {t0, w = turns * 360 / (t1 - t0), set = endYaw - turns * 360}
	spin[#spin + 1] = {t1, w = 0}
end
twirl(BT(1, 2) + 0.05, BT(1, 3) - 0.05, 1, 0)
twirl(E("twirl3", -0.05), E("point3", -0.1), 1, 0)
twirl(E("click5", -1.7), E("click5", -0.3), 1, 0)
twirl(E("twice10", -0.3), E("twice10", 1.0), 3, 0)
twirl(BT(14, 3) - 0.2, BT(15, 2) - 0.3, 2, 0)
twirl(BT(15, 2) - 0.3, BT(15, 2) + 0.5, 0.5, 180)
spin[#spin + 1] = {BT(16, 1), w = 0, set = 180}
twirl(BT(16, 2) - 0.05, BT(16, 3) - 0.05, 0.5, 0)
for i = 2, #spin do assert(spin[i][1] >= spin[i - 1][1] - 1e-6, "spin row " .. i .. " is out of order") end

---------------------------------------------------------------- the ballerina
local function row(t, d) d[1] = t; return d end
local BASE = {sway = 28, crouch = 0, leg = 0.8, bend = 0, key = 0, glow = 0, face = "neutral",
	Lm = "up", Lw = V3(), Llen = 70, Lbow = 5, Lroll = 0, Lcurl = 0.35, Rm = "up", Rw = V3(), Rlen = 70, Rbow = 5, Rroll = 0, Rcurl = 0.35}
local bal = {}
local function addb(r) bal[#bal + 1] = r end
local first = {0}; for k, v in pairs(BASE) do first[k] = v end
addb(first)
local SAMP = wd(9, 5, 99)
-- slow idle key turn, and a click step on "clicked"
addb({L(2), key = 70}); addb({L(3), key = 140}); addb({L(4), key = 200}); addb({E("click5", -0.4), key = 230})
addb({E("click5", -0.05), key = 230}); addb({E("click5", 0.12), key = 275}); addb({L(6), key = 300})
-- stopper: the hand scoops the dancer and carries it to the hatch (line 1.4-1.5)
local function stopperPt(t) return B.stopperAt(t) end
addb({BT(1, 4) - 0.15, Lm = "up", sway = 28}); addb({BT(1, 4) + 0.1, Lm = "world", Lw = stopperPt, Lbow = 6})
addb({BT(1, 5) + 0.5, Lm = "world", Lw = stopperPt}); addb({BT(1, 5) + 0.9, Lm = "up"})
-- the point at Sam, after the twirl
addb({E("twirl3", -0.15), sway = 0}); addb({BT(3, 4), Rm = "point", Rw = SAMP, Rlen = 75, Rbow = 3, Rcurl = 0.1})
addb({BT(4, 3), Rm = "up", sway = 28}); addb({L(5), sway = 20})
-- bends over Mom (line 7), open hand
local MOM = wd(-9, 5, 97)
addb({E("bent7", -0.2), bend = 0, Lm = "up"})
addb({E("bent7", 0.5), bend = 35, sway = 4})
addb({E("hand7", 0.0), bend = 62, crouch = 12, Lm = "world", Lw = wd(-9, 40, 92), Lcurl = 0.15, Lroll = 90})
addb({L(8), Lw = wd(-9, 14, 94)})
-- stamp: she nearly tips, then steadies
addb({BT(9, 2), bend = 62, crouch = 12, sway = 4}); addb({BT(9, 2) + 0.3, bend = 80, sway = 12}); addb({BT(9, 2) + 0.7, bend = 56}); addb({BT(9, 3), bend = 62})
-- she thinks it is applause: straightens, curtsies
addb({L(10), bend = 20, crouch = 4, Lm = "up", sway = 8}); addb({E("curtsy10", -0.2), bend = 0, crouch = 0}); addb({E("curtsy10", 0.2), bend = 30, crouch = 14}); addb({E("twice10", 0.3), bend = 4, crouch = 2})
-- twice as fast: the key a blur
for i = 0, 8 do addb({BT(10, 3) + i * 0.12, key = 300 + 360 * (i + 1)}) end
addb({L(11), bend = 0, crouch = 0, key = 300 + 360 * 9, sway = 10})
-- the fingers close around Mom, then drop her in the hatch
addb({L(12), Lm = "world", Lw = wd(-9, 40, 92), Lcurl = 0.15, bend = 30, crouch = 8})
addb({E("closed12", -0.15), Lw = wd(-9, 12, 94), Lcurl = 0.15}); addb({E("closed12", 0.3), Lw = wd(-9, 12, 94), Lcurl = 1.0}); addb({BT(12, 2), Lw = wd(-9, 30, 90), Lcurl = 1.0})
addb({BT(12, 2) + 0.35, Lw = wd(14, 62, 28), Lcurl = 1.0, bend = 6, crouch = 0}); addb({L(13) - 0.1, Lw = wd(22, 56, 14), Lcurl = 0.2})
addb({L(13) + 0.2, Lm = "up", Lcurl = 0.35, sway = 12, bend = 20, crouch = 6})
-- the other hand scoops Sam
addb({L(13), Rm = "world", Rw = wd(-3, 40, 90), Rcurl = 0.15, Rroll = 90, Rbow = 6})
addb({BT(13, 1) + 0.9, Rw = wd(-4, 3, 87)}); addb({BT(13, 2), Rw = wd(-4, 3, 87)}); addb({BT(13, 2) + 0.6, Rw = wd(-2, 60, 52), Rcurl = 0.1, bend = 18, crouch = 4})
addb({BT(13, 3), Rw = wd(0, 90, 36), Rcurl = 0.1, bend = 10, crouch = 0})
-- her face lights up
addb({E("lit14", -0.15), face = "neutral"}); addb({E("lit14", 0.0), face = "joy", glow = 1, sway = 14}); addb({BT(14, 3), Rw = wd(0, 86, 40)})
-- round we went: she carries Sam round (hand in her own frame), then up to the key at her back
addb({BT(15, 1), Rm = "local", Rw = V3(-18, 34, 14), Rbow = 4}); addb({BT(15, 1) + 0.9, Rw = V3(-18, 34, 14)}); addb({BT(15, 2) + 0.1, Rm = "local", Rw = V3(0, 9, -13), sway = 0, Rbow = 5})
addb({E("yank15", -0.1), key = 300 + 360 * 9}); addb({E("yank15", 0.5), key = 300 + 360 * 9 - 220}); addb({BT(16, 1) + 1.0, key = 300 + 360 * 9 - 940})
addb({BT(16, 1), Rm = "up", sway = 4}); addb({BT(16, 2) + 0.2, key = 300 + 360 * 9 - 1500, sway = 14}); addb({E("sprang16"), sway = 6})
addb({E("sprang16", 0.4), face = "joy", glow = 1}); addb({E("out17"), glow = 0, sway = 22})

---------------------------------------------------------------- props
local props = {
	{0, flap = 0, lid = 0, glowOn = 0, spark = 0},
	{E("click5") - 1, flap = 0}, {L(2) - 0.05, glowOn = 0}, {L(2) + 0.05, glowOn = 1}, {L(2) + 1.0, glowOn = 1}, {L(2) + 1.1, glowOn = 0},
	{E("lit14", 0.2), spark = 1}, {BT(14, 3) + 0.3, spark = 1}, {BT(15, 1), spark = 0},
	{E("rattle16"), lid = 0}, {E("sprang16", -0.15), lid = 0}, {E("sprang16", 0.1), lid = 6}, {E("sprang16", 0.5), lid = 0}, {E("out17", 1.5), lid = 0},
	{E("sprang16", -0.1), glowOn = 0}, {E("sprang16", 0.3), glowOn = 1}, {BT(17, 4) + 0.6, glowOn = 1}, {L(18), glowOn = 0},
}
-- open from just before the first arrival to just after the last (arrival = Exit + 1.3 s: stopper 4.6, group A 20.25-21.4, group B 32.2-33.9)
local flaps = {
	{L(2) + 0.05, L(2) + 0.95, 0.5},
	{4.1, 4.85, 0.9},
	{19.95, 21.6, 0.9},
	{32.0, 34.1, 0.9},
	{L(13) - 0.25, L(13) + 0.6, 0.9},
	{E("sprang16"), L(17) + 3.9, 1.0},
}
local crowdK = {
	{0, stamp = 0, amp = 1}, {E("stamp8", -0.1), stamp = 0}, {E("stamp8", 0.1), stamp = 1}, {E("boomed9", 0.8), stamp = 1}, {BT(10, 1), stamp = 0},
	{E("twice10", 0.3), amp = 1.5}, {E("slow16", 1.1), amp = 0.2},
	{E("out17", 0.4), amp = 1, stamp = 0},
}
local light = {{0, look = "morning"}, {L(6), look = "noon"}, {L(13), look = "dusk"}}

---------------------------------------------------------------- Sam, Mom, Dad
local PO = {}
PO.dance = {RightShoulder = A(150, 0, -20), LeftShoulder = A(60, 0, 25), RightElbow = A(30), LeftElbow = A(20)}
PO.dance2 = {RightShoulder = A(70, 0, -30), LeftShoulder = A(150, 0, 20), RightElbow = A(20), LeftElbow = A(35)}
PO.hold = {RightShoulder = A(90, 0, -10), LeftShoulder = A(90, 0, 10), RightElbow = A(20), LeftElbow = A(20)}
PO.stand = {}
PO.shock = {RightShoulder = A(30, 0, -20), LeftShoulder = A(30, 0, 20), Waist = A(-4)}
PO.stamp = {RightShoulder = A(10, 0, -25), LeftShoulder = A(10, 0, 25), RightKnee = A(-10), LeftKnee = A(-20), RightHip = A(14), LeftHip = A(24)}
PO.stampUp = {RightShoulder = A(140, 0, -30), LeftShoulder = A(140, 0, 30)}
PO.wobble = {RightHip = A(-12), LeftHip = A(18), LeftKnee = A(-30), Waist = A(6, 0, 10), RightShoulder = A(40, 0, -30), LeftShoulder = A(40, 0, 30)}
PO.leap = {RightShoulder = A(160, 0, -20), LeftShoulder = A(160, 0, 20), RightHip = A(-30), LeftHip = A(40), LeftKnee = A(-60)}
PO.bow = {Waist = A(40), Neck = A(-10), RightShoulder = A(60, 0, -10), LeftShoulder = A(110, 0, 10), LeftElbow = A(30)}
PO.reach = {RightShoulder = A(150, 0, -10), LeftShoulder = A(150, 0, 10), Waist = A(14)}
PO.tug = {RightShoulder = A(80, 0, -30), LeftShoulder = A(80, 0, 20), Waist = A(14), RightHip = A(-20), LeftHip = A(30), LeftKnee = A(-30)}
PO.pull = {RightShoulder = A(90, 0, -20), RightElbow = A(40), Waist = A(-10)}

local function hero(mood, rows)
	local f = {0, x = 0, z = 0, h = 0, yaw = 0, pose = PO.stand, dance = 1, mood = mood, arc = 0, gone = 0, ride = "none", rideh = 0, pitch = 0, roll = 0}
	table.insert(rows, 1, f)
	return rows
end
local SAM0, MOM0 = {0.8, 106}, {-6.5, 106}
local SAM1, MOM1 = {-2, 97}, {-9, 97}
local sam = hero("scared", {
	{0, x = SAM0[1], z = SAM0[2], pose = PO.dance, dance = 1},
	{L(2), mood = "determined", pose = PO.hold, x = SAM0[1] - 0.5}, {L(3), mood = "scared", pose = PO.dance2, x = SAM0[1]},
	{E("twirl3", -1.4), x = SAM0[1], z = SAM0[2], arc = 0, dance = 1, pose = PO.dance2},
	{E("twirl3", -1.0), x = SAM0[1], z = SAM0[2], pose = PO.leap, dance = 0, mood = "shocked"},
	{E("twirl3", -0.2), x = 9, z = 99, arc = 1.4, pose = PO.shock, dance = 0, mood = "shocked"},
	{BT(3, 4), x = 9, z = 99, arc = 0, pose = PO.shock, dance = 0, mood = "scared"},
	{BT(4, 3), x = 9, z = 99, yaw = 0, pose = PO.shock, dance = 0},
	{BT(4, 3) + 0.6, x = SAM1[1], z = SAM1[2], yaw = 720, pose = PO.dance, dance = 1, mood = "worried"},
	{L(5), yaw = 720, mood = "determined"},
	{L(7), pose = PO.dance2}, {E("bent7", 0.2), mood = "scared"}, {E("stamp8", -0.3), pose = PO.stamp, mood = "determined", dance = 0},
	{E("stamp8", -0.1), pose = PO.stamp}, {E("stamp8", 0.15), pose = PO.stampUp}, {E("stamp8", 0.5), pose = PO.stamp}, {E("breaks8"), pose = PO.stampUp},
	{L(9), pose = PO.stamp, mood = "angry"}, {L(10), mood = "worried", pose = PO.dance, dance = 1},
	{L(11), mood = "scared", pose = PO.reach, dance = 0}, {E("closed12", -0.4), mood = "shocked", pose = PO.shock},
	{L(13), mood = "determined", pose = PO.leap, x = SAM1[1], z = SAM1[2], arc = 0},
	{BT(13, 1) + 0.9, x = -4, z = 87, arc = 12, pose = PO.leap},
	{BT(13, 2), x = -4, z = 87, ride = "none", arc = 0, pose = PO.dance2},
	{BT(13, 2) + 0.01, ride = "R", rideh = 0, pose = PO.dance2, dance = 0, mood = "determined"},
	{E("dance13", -0.3), pose = PO.bow, mood = "grin"}, {E("lit14"), pose = PO.reach, mood = "grin"},
	{BT(15, 1), pose = PO.dance, dance = 0.4}, {BT(15, 2), ride = "key", rideh = -2.5, pose = PO.pull, dance = 0, mood = "determined", yaw = 180},
	{E("yank15", -0.1), pose = PO.pull}, {E("yank15", 0.4), pose = PO.pull, mood = "angry"},
	{BT(16, 3), ride = "key", mood = "shocked"}, {BT(16, 4), ride = "none", x = 14, z = 70, h = 0, yaw = 0, arc = 0, pose = PO.leap, mood = "grin"},
	{E("sprang16", 0.0), x = 14, z = 70, mood = "grin", pose = PO.dance, dance = 1},
	{L(17), x = SAM1[1], z = SAM1[2], mood = "grin", pose = PO.dance, dance = 1}, {L(18), gone = 1},
})
local mom = hero("determined", {
	{0, x = MOM0[1], z = MOM0[2], pose = PO.dance2, dance = 1, mood = "determined"},
	{L(2), pose = PO.hold, mood = "worried", x = MOM0[1] + 0.5}, {L(3), pose = PO.dance, x = MOM0[1]},
	{BT(4, 1), pose = PO.dance, x = MOM0[1], z = MOM0[2], mood = "angry", dance = 1}, {BT(4, 3) - 0.3, x = 9 - 3.2, z = 100, mood = "angry", pose = PO.reach, dance = 0},
	{BT(4, 3) + 0.6, x = MOM1[1], z = MOM1[2], pose = PO.dance2, dance = 1, mood = "determined"},
	{L(7), mood = "worried", pose = PO.wobble, dance = 0.4}, {E("wobble7"), mood = "scared", pose = PO.wobble, dance = 0},
	{L(8), mood = "worried", pose = PO.wobble}, {L(10), mood = "scared"}, {L(11), mood = "sad", pose = PO.wobble}, {E("stopped11"), pose = PO.stand, mood = "sad", dance = 0},
	{BT(12, 2) - 0.01, gone = 0}, {BT(12, 2), ride = "L", rideh = -11, pose = PO.shock, mood = "scared", dance = 0}, {L(13) - 0.12, rideh = -11}, {L(13) - 0.02, rideh = -22}, {L(13) - 0.01, gone = 1}, {E("out17", -0.05), gone = 1},
	{E("out17", 0.0), x = 22, z = 14, h = 38, gone = 0, pose = PO.dance, dance = 1, mood = "grin", ride = "none", rideh = 0, arc = 0},
	{E("out17", 1.1), x = MOM1[1], z = MOM1[2], h = 0, arc = 46, gone = 0}, {L(18), gone = 1},
})
local dad = hero("grin", {
	{0, gone = 1, x = 22, z = 14, h = 30, pose = PO.dance, dance = 1, mood = "grin"},
	{L(2) + 0.14, gone = 1}, {L(2) + 0.15, gone = 0, h = 34.6, pose = PO.dance}, {L(2) + 0.84, gone = 0}, {L(2) + 0.85, gone = 1},
	{E("dad17", -0.05), gone = 1, x = 22, z = 14, h = 35.4},
	{E("dad17", 0.0), gone = 0, x = 22, z = 14, h = 35.4, pose = PO.dance2, dance = 1, mood = "grin", yaw = -25},
	{BT(17, 4) + 0.7, gone = 0}, {L(18), gone = 1},
})
-- line 18: Dad dances on a ring-house doorstep, Sam and Mom hold on
local DOOR = {-142, 88}
local dad18 = {
	{L(18), gone = 0, x = DOOR[1], z = DOOR[2], h = 0, pose = PO.dance, dance = 1, mood = "grin", yaw = 90},
}
local sam18 = {{L(18), gone = 0, x = DOOR[1] + 4, z = DOOR[2] - 5, h = 0, pose = PO.tug, dance = 0.3, mood = "worried", yaw = 120}}
local mom18 = {{L(18), gone = 0, x = DOOR[1] + 4, z = DOOR[2] + 5, h = 0, pose = PO.pull, dance = 0.3, mood = "worried", yaw = 60}}
for _, r in ipairs(dad18) do dad[#dad + 1] = r end
for _, r in ipairs(sam18) do sam[#sam + 1] = r end
for _, r in ipairs(mom18) do mom[#mom + 1] = r end
local function stable(list)
	for i, r in ipairs(list) do r.__i = i end
	table.sort(list, function(a, b) if a[1] ~= b[1] then return a[1] < b[1] end return a.__i < b.__i end)
	for _, r in ipairs(list) do r.__i = nil end
end
for _, list in ipairs({sam, mom, dad, bal, props, crowdK, light}) do stable(list) end
for name, list in pairs({sam = sam, mom = mom, dad = dad, bal = bal, props = props, crowd = crowdK, light = light}) do
	for i = 2, #list do assert(list[i][1] >= list[i - 1][1] - 1e-6, name .. " key " .. i .. " is out of order") end
end

local story = {
	bal = bal, props = props, flaps = flaps, crowd = crowdK, light = light, spin = spin, tempo = tempo,
	balFaces = {neutral = true, joy = true},
	actors = {Sam = sam, Mom = mom, Dad = dad},
	fill = {morning = 0.55, noon = 0.55, dusk = 0.75},
	shoe = {t0 = E("twirl3", -1.45), dt = 0.9, from = wd(0.8, 1, 106), to = wd(14, 0.4, 94), h = 12},
	stamp = {t0 = E("stamp8", 0.12), dt = 1.1, x = -2, z = 97},
	shakes = {{0, 0.06, 0.6}, {E("point3"), 0.3, 0.4}, {E("stamp8", 0.1), 0.35, 0.4}, {E("stamped9"), 0.45, 0.5}, {E("boomed9"), 0.6, 0.7},
		{E("closed12"), 0.4, 0.5}, {E("yank15"), 0.4, 0.6}, {E("rattle16"), 0.3, 1.2}, {E("sprang16"), 0.5, 0.7}},
}
task.spawn(B.start, story)

---------------------------------------------------------------- cameras
local function who(n, x, h, z) return function() return B.head(n) + V3(x or 0, h or 0, z or 0) end end
local function bl(x, y, z) return function() return B.balAt(x, y, z).Position end end
local function face(x, y, z) return function() return B.balFace() + V3(x or 0, y or 0, z or 0) end end
local function key(x, y, z) return function() return B.balKey() + V3(x or 0, y or 0, z or 0) end end
local function palm(i, x, y, z) return function() return B.palm(i) + V3(x or 0, y or 0, z or 0) end end
local function hatch(x, y, z) return function() return HATCH + V3(x or 0, y or 0, z or 0) end end
local function fixed(x, y, z) local v = wd(x, y, z); return function() return v end end
-- look at `to`, from `from`, creeping to `k` of the distance by the cut
local function shot(from, to, fov, k, shake)
	k = k or 0.93
	local function a() return from() + (B.shake or V3()) * (shake or 1) end
	local function z() local l = to(); return l + (from() - l) * k + (B.shake or V3()) * (shake or 1) end
	return {{0, a, to, fov}, {1, z, to, fov}, hold = true}
end
-- in front of a hero's face: `dist` studs out, `side` studs to the right, `up` above; aims at the face
local function front(n, dist, side, up, fov, k)
	return shot(function() return B.head(n) + V3(side or 0, up or 0, dist) end, function() return B.head(n) - V3(0, 0.2, 0) end, fov, k, 0.5)
end
local function wf(x, y, z) return fixed(x, y, z) end

local OPENCAM, OPENLOOK = wf(0.8, 9, 124), wf(0, 28, 40)
story.warm = function() return OPENCAM(), OPENLOOK(), 84 end
local PLAQUE = fixed(25, 7.5, 30.6)
local shots = {
	[1] = {
		shot(OPENCAM, OPENLOOK, 84, 0.94),
		shot(wf(-60, 62, 140), bl(0, 48, 0), 62, 0.94),
		shot(wf(90, 110, 190), wf(0, 20, 10), 64, 0.95),
		shot(wf(-70, 26, 105), function() return B.stopperAt(E("starts1", 2.3)) end, 54, 0.93),
		shot(wf(-34, 34, 74), hatch(-6, 6, 4), 58, 0.94),
	},
	[2] = {
		shot(wf(48, 46, 38), wf(18, 40, 10), 40, 0.95),
		front("Sam", 15, 6, 1.2, 50, 0.93),
		shot(wf(-40, 16, 150), wf(-3, 5, 106), 54, 0.94),
	},
	[3] = {
		shot(wf(-12, 6, 124), wf(6, 4, 104), 52, 0.93),
		shot(wf(80, 60, 160), bl(0, 50, 0), 62, 0.94),
		shot(wf(110, 70, 60), bl(0, 60, 10), 60, 0.94),
		shot(wf(-60, 50, 150), wf(5, 45, 60), 58, 0.94),
	},
	[4] = {
		front("Mom", 12, 0, 0.8, 44, 0.93),
		shot(wf(16, 8, 118), who("Mom", 3, -1, 0), 48, 0.93),
		shot(wf(-20, 22, 134), wf(2, 3, 98), 56, 0.94),
	},
	[5] = {
		shot(wf(-100, 55, 70), bl(0, 50, 0), 60, 0.94),
		shot(wf(120, 90, 10), key(), 56, 0.95),
		shot(wf(105, 98, 30), key(0, 10, 0), 56, 0.97),
	},
	[6] = {
		shot(wf(110, 90, 170), wf(0, 10, 20), 66, 0.95),
		shot(wf(30, 11, 62), PLAQUE, 50, 0.93),
		shot(wf(10, 12, 70), PLAQUE, 50, 0.93),
	},
	[7] = {
		front("Mom", 13, 4, 1.0, 46, 0.93),
		shot(wf(20, 10, 114), wf(-9, 3, 97), 52, 0.93),
		shot(wf(10, 55, 150), face(0, -12, 0), 60, 0.94),
		shot(wf(60, 50, 100), wf(-9, 20, 97), 55, 0.94),
	},
	[8] = {
		front("Sam", 12, 0, 0.5, 46, 0.93),
		shot(wf(0, 5, 118), wf(-2, 0.5, 97), 56, 0.93),
		shot(wf(-90, 100, 160), wf(0, 0, 40), 66, 0.95),
	},
	[9] = {
		shot(wf(25, 5, 122), wf(-2, 2, 97), 52, 0.94),
		shot(wf(-85, 40, 120), bl(0, 50, 0), 62, 0.94),
		shot(wf(0, 140, 200), wf(0, 10, 30), 70, 0.95),
	},
	[10] = {
		shot(function() return B.balFace() - B.balAt(0, 0, 0).LookVector * 40 + V3(0, -6, 0) end, face(0, 0, 0), 46, 0.93),
		shot(wf(60, 50, 150), bl(0, 40, 0), 58, 0.94),
		shot(wf(120, 90, 10), key(), 54, 0.95),
		shot(wf(55, 16, 100), wf(20, 24, 30), 60, 0.94),
	},
	[11] = {
		front("Mom", 12, 0, 0.6, 44, 0.93),
		shot(wf(-30, 14, 128), wf(-9, 3, 97), 54, 0.94),
	},
	[12] = {
		shot(wf(30, 30, 125), wf(-9, 14, 97), 52, 0.94),
		shot(wf(55, 50, 52), hatch(-6, 8, 0), 58, 0.95),
	},
	[13] = {
		shot(wf(34, 12, 150), wf(-3, 8, 92), 52, 0.95),
		shot(function() return B.palm(2) + V3(62, 14, 20) end, palm(2, 0, 2, 0), 50, 0.97),
		shot(function() return B.palm(2) + V3(58, -6, 6) end, palm(2, 0, 3, 0), 46, 0.97),
	},
	[14] = {
		shot(function() return B.balAt(0, 55, 42).Position end, face(0, 0, 0), 40, 0.93),
		shot(function() return B.balAt(60, 30, 90).Position end, bl(0, 45, 0), 60, 0.94),
		shot(wf(-90, 60, 140), bl(0, 50, 0), 62, 0.94),
	},
	[15] = {
		shot(wf(100, 70, 140), bl(0, 60, 10), 62, 0.94),
		shot(wf(25, 128, 78), key(0, 10, 0), 50, 0.97),
		shot(wf(-25, 128, 78), key(0, 10, 0), 50, 0.97),
	},
	[16] = {
		shot(wf(12, 122, 76), key(0, 10, 0), 50, 0.97),
		shot(wf(-95, 55, 100), bl(0, 50, 0), 62, 0.94),
		shot(wf(70, 60, 100), bl(0, 40, 0), 62, 0.94),
		shot(wf(70, 45, 70), wf(10, 48, 8), 52, 0.95),
	},
	[17] = {
		shot(wf(65, 50, 80), hatch(-8, 14, 6), 58, 0.94),
		shot(wf(-30, 60, 100), wf(10, 25, 40), 62, 0.94),
		shot(wf(36, 12, 66), PLAQUE, 50, 0.93),
		shot(wf(62, 46, 60), wf(14, 45, 10), 46, 0.95),
	},
	[18] = {
		shot(wf(-118, 6, 70), wf(-139, 5, 88), 44, 0.93),
		shot(wf(-118, 6, 76), who("Sam", 0, 0, 0), 46, 0.93),
		shot(wf(-124, 7, 100), who("Dad", 0, -0.5, 0), 44, 0.93),
		shot(wf(-60, 60, 160), wf(0, 50, 0), 60, 0.95),
	},
}
for i = 1, 18 do
	local want = 0
	for _, b in ipairs(T.beats) do if b.line == i then want += 1 end end
	assert(#shots[i] == want, "line " .. i .. ": " .. #shots[i] .. " shots for " .. want .. " beats")
	SPEC[i] = {beats = shots[i], nowait = true}
end
return SPEC
