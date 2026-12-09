-- "Keep Rocking" (15 lines, B3). One set (B3R), all motion and light on the client (B3RM). Plan: PLAN.md.
-- Places are studs from the square's centre (+z = haulers and camera side); "cradle" places ride the rocking cradle.
local RS = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local T = require(RS:WaitForChild("Timeline"))
local V3, CF, rad = Vector3.new, CFrame.new, math.rad
local function A(x, y, z) return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0)) end

local SPEC = {SET_KEEP = {"B3R"}}
if not Run:IsClient() then
	for i = 1, 15 do SPEC[i] = {beats = {}} end
	return SPEC
end

local B = require(RS:WaitForChild("B3RM"))
local C = require(RS:WaitForChild("B3R"))
local function L(n, d) return T.shots[n].start + (d or 0) end -- line start
local function E(id, d) return T.ev[id] + (d or 0) end         -- synced word
local function BT(line, k) -- start of a beat
	for _, b in ipairs(T.beats) do if b.line == line and b.k == k then return b.start end end
	error("no beat " .. line .. "." .. k)
end
local END = T.END + 9
local function with(base, t) local o = table.clone(base); for k, v in pairs(t) do o[k] = v end; return o end
-- a key list from rows; a row marked jump = true cuts (old values are held up to that moment)
local function keys(list)
	for n = #list, 2, -1 do
		if list[n].jump then list[n].jump = nil; table.insert(list, n, {list[n][1]}) end
	end
	return list
end

---------------------------------------------------------------- poses
local PULL = {Waist = A(-18), Neck = A(14), RightShoulder = A(78, 0, -8), RightElbow = A(112), LeftShoulder = A(72, 0, 34), LeftElbow = A(62),
	LeftHip = A(36), LeftKnee = A(-34), RightHip = A(-24), RightKnee = A(-8)}
local OPEN = with(PULL, {RightShoulder = A(86, 0, -12), RightElbow = A(106), LeftShoulder = A(44, 0, 34), LeftElbow = A(60)})
local STUMBLE = {Waist = A(-34), Neck = A(20), LeftShoulder = A(118, 0, -34), RightShoulder = A(106, 0, 24), LeftHip = A(46), LeftKnee = A(-54), RightHip = A(-30)}
local LOOKUP = {Waist = A(6), Neck = A(14), LeftShoulder = A(60, 0, -42), RightShoulder = A(74, 0, 40), LeftHip = A(24), LeftKnee = A(-36), RightHip = A(-8)}
local FLUNG = {Waist = A(16), LeftShoulder = A(70, 0, -30), RightShoulder = A(120, 0, 20), LeftHip = A(34), LeftKnee = A(-50), RightHip = A(-6)}
local YANK = {Waist = A(-14), LeftShoulder = A(80), RightShoulder = A(84), LeftElbow = A(14), RightElbow = A(14), LeftHip = A(-20), RightHip = A(26), RightKnee = A(-30)}
local HUSH = {Neck = A(-4), RightShoulder = A(30, -10, -60), RightElbow = A(70, 0, -40), -- solved from her joints: fingertips under the lips
	 LeftShoulder = A(14, 0, -10)}
local STAND = {LeftShoulder = A(8, 0, -8), RightShoulder = A(8, 0, 8)}
local TIRED = with(PULL, {Waist = A(-24), Neck = A(2), LeftHip = A(50), LeftKnee = A(-70)})
local LOW2 = {Waist = A(-30), Neck = A(18), LeftShoulder = A(34, 0, 6), RightShoulder = A(34, 0, -6), LeftElbow = A(20), RightElbow = A(20), LeftKnee = A(-40), LeftHip = A(34), RightHip = A(10), RightKnee = A(-40)}
local HIGH2 = {Waist = A(16), Neck = A(14), LeftShoulder = A(168, 0, -20), RightShoulder = A(168, 0, 20), LeftElbow = A(8), RightElbow = A(8)}
local SIT = {Root = CF(0, -1.2, 0), LeftHip = A(86, 0, 8), RightHip = A(86, 0, -8), LeftKnee = A(-70), RightKnee = A(-70),
	LeftShoulder = A(50, 0, 10), RightShoulder = A(50, 0, -10), LeftElbow = A(40), RightElbow = A(40)}
local CHEER = with(SIT, {LeftShoulder = A(160, 0, -26), RightShoulder = A(160, 0, 26), LeftElbow = A(6), RightElbow = A(6), Neck = A(12)})
local CLING = {Waist = A(10), Neck = A(30), RightShoulder = A(96, 0, -6), LeftShoulder = A(96, 0, 6), RightElbow = A(22), LeftElbow = A(22), LeftHip = A(30), LeftKnee = A(-30), RightHip = A(-12)}
local FALL = {Waist = A(8), Neck = A(6), LeftShoulder = A(130, 0, -50), RightShoulder = A(140, 0, 50), LeftHip = A(60, 0, -10), RightHip = A(20, 0, 10), LeftKnee = A(-70), RightKnee = A(-40)}
local HOLD = {Neck = A(0), LeftShoulder = A(70, 0, -4), RightShoulder = A(70, 0, 4), LeftElbow = A(60), RightElbow = A(60)}
local ARMSUP = {Neck = A(8), LeftShoulder = A(150, 0, -34), RightShoulder = A(150, 0, 34), LeftElbow = A(14), RightElbow = A(14)}

---------------------------------------------------------------- the cast
local slip, slam = E("slip2"), E("slam3")
local fly = E("yank12", 0.05)
local sitFrom = L(14, 0.45) -- the lying body is swapped for the sitting one while he climbs

local sam = {
	{0, x = 0, y = 0, z = 68, on = 0, yaw = 0, lie = 0, walk = 0, haul = 0.8, ride = 0, heave = 0.3, shiver = 0, pose = OPEN, mood = "scared"},
	{jump = true, L(1, 0.96), pose = PULL, mood = "determined"},
	{BT(1, 4) - 0.1, haul = 0.8}, {BT(1, 4) + 0.1, haul = 0}, {BT(1, 6) + 0.8, haul = 0}, {BT(1, 6) + 1.1, haul = 0.9},
	-- 2: the rope rips away
	{slip - 0.05, pose = PULL, mood = "determined", z = 68}, {slip + 0.18, pose = STUMBLE, mood = "shocked", z = 70.5, haul = 0, shiver = 0.5},
	{L(3), pose = STUMBLE},
	-- 3: under the hand, yanked clear
	{jump = true, L(3), x = 0, z = 68, pose = LOOKUP, mood = "scared"},
	{BT(3, 2), x = -1, z = 69, pose = LOOKUP}, {BT(3, 2) + 0.2, x = -7, z = 78, yaw = 20, pose = FLUNG, mood = "shocked"},
	{BT(3, 3), pose = FLUNG}, {BT(3, 3), pose = with(LOOKUP, {Neck = A(8, -30)}), mood = "scared"},
	-- 4-5: back on the rope
	{jump = true, L(4), x = 0, z = 68, yaw = 0, pose = PULL, mood = "determined", haul = 0.9, shiver = 0},
	{jump = true, L(5), mood = "grin"},
	-- 6: giving out
	{jump = true, L(6), pose = TIRED, mood = "worried", haul = 0.35, shiver = 1},
	-- 7: the plan, acted out with both arms
	{jump = true, L(7), pose = LOW2, mood = "determined", haul = 0, shiver = 0},
	{L(7, 0.15), pose = LOW2}, {L(7, 0.45), pose = HIGH2}, {BT(7, 2) - 0.1, pose = HIGH2}, {BT(7, 2) + 0.2, pose = LOW2}, {BT(7, 2) + 0.6, pose = HIGH2, mood = "grin"},
	{jump = true, L(8), pose = PULL, mood = "determined", haul = 1.2},
	{jump = true, L(9), mood = "shocked"},
	-- 11: clinging to his own rope end, looking up at the fists
	{jump = true, L(11), yaw = 180, pose = CLING, mood = "scared", haul = 0},
	-- 12: pulled off his feet, into the cradle
	{fly, x = 0, y = 0, z = 68, pose = CLING}, {fly + 0.3, x = -6, y = 22, z = 50, pose = FALL, mood = "shocked", lie = 0.2},
	{BT(12, 3) - 0.05, x = -18, y = 36, z = 22},
	{jump = true, BT(12, 3), on = 1, x = -2.6, y = 32, z = 14, yaw = 12, lie = 0, pose = FALL},
	{BT(12, 3) + 0.4, y = 19.6, pose = HOLD, mood = "scared"},
	-- 15: queasy at the rim
	{jump = true, L(15), x = -2, y = 19.8, z = 14, yaw = 0, pose = HOLD, mood = "worried", shiver = 0.6},
}
local mom = {
	{0, x = -7.5, y = 0, z = 70, on = 0, yaw = 0, lie = 0, walk = 0, haul = 0.9, ride = 0, heave = 0.3, shiver = 0, pose = PULL, mood = "determined"},
	{BT(1, 4) - 0.1, haul = 0.9}, {BT(1, 4) + 0.1, haul = 0}, {BT(1, 6) + 0.8, haul = 0}, {BT(1, 6) + 1.1, haul = 0.9},
	{jump = true, L(3), x = -11, z = 80, yaw = 55, pose = YANK, mood = "angry", haul = 0},
	{BT(3, 2), x = -4, z = 70}, {BT(3, 2) + 0.2, x = -10.2, z = 79},
	{jump = true, BT(3, 4), yaw = 20, pose = HUSH, mood = "worried"},
	{jump = true, L(4), x = -7.5, z = 70, yaw = 0, pose = PULL, mood = "determined", haul = 0.9},
	{jump = true, L(6), pose = TIRED, mood = "worried", haul = 0.3, shiver = 0.8},
	{jump = true, L(7, 0.4), yaw = 40, pose = STAND, haul = 0, shiver = 0},
	{jump = true, BT(7, 2), mood = "determined"}, {BT(7, 2) + 0.22, pose = with(STAND, {Neck = A(-22)})}, {BT(7, 2) + 0.44, pose = STAND},
	{BT(7, 2) + 0.66, pose = with(STAND, {Neck = A(-22)})}, {BT(7, 2) + 0.88, pose = STAND},
	{jump = true, L(8), yaw = 0, pose = PULL, mood = "determined", haul = 1.2},
	{fly + 0.1, x = -7.5, y = 0, z = 70}, {fly + 0.45, x = -12, y = 26, z = 52, pose = FALL, mood = "shocked", lie = -0.2, haul = 0},
	{BT(12, 3) - 0.05, x = -22, y = 38, z = 24},
	{jump = true, BT(12, 3), on = 1, x = 2.6, y = 35, z = 14, yaw = -12, lie = 0, pose = FALL},
	{BT(12, 3) + 0.55, y = 19.6, pose = HOLD, mood = "scared"},
	{jump = true, L(15), x = 2, y = 19.8, z = 14, yaw = 0, pose = HOLD, mood = "worried", shiver = 0.4},
	{jump = true, BT(15, 2), yaw = 0, pose = HUSH, shiver = 0},
}
-- Juno waits out of sight until she rides the rope in line 5
local juno = {
	{0, x = 5, y = -200, z = 66, on = 0, yaw = 0, lie = 0, walk = 0, haul = 0, ride = 0, heave = 0.2, shiver = 0, pose = SIT, mood = "joy"},
	{jump = true, L(5), x = -1.3, y = 4.4, z = 62, ride = 1},
	{jump = true, BT(5, 3), pose = CHEER, ride = 2.2, mood = "joy"},
	{jump = true, L(6), y = -200, ride = 0},
	-- 13: onto the tummy
	{jump = true, L(13), on = 1, x = 10, y = 37, z = 8, yaw = 15, pose = FALL, mood = "joy"},
	{E("land13"), y = 27, pose = SIT}, {E("land13", 0.22), y = 31.5, pose = CHEER}, {E("land13", 0.5), y = 27, pose = SIT},
	{jump = true, BT(13, 2), yaw = 0, pose = CHEER},
	{jump = true, L(14), y = -200},
}
local grandpa = {
	{0, x = 39.5, y = 0, z = 31.5, on = 0, yaw = -20, lie = 0, walk = 0, haul = 0, ride = 0, heave = 0.2, shiver = 0, pose = STAND, mood = "neutral"},
	{jump = true, BT(4, 2), yaw = -50},
	{BT(4, 3) - 0.05, pose = STAND}, {BT(4, 3) + 0.3, pose = with(LOOKUP, {Neck = A(20)}), mood = "shocked", x = 40.4, z = 30.2},
	{L(5), x = 40.8, z = 29.8},
}
local actors = {Sam = keys(sam), Mom = keys(mom), Juno = keys(juno), Grandpa = keys(grandpa)}

---------------------------------------------------------------- the baby
local FWD = V3(0, -0.28, 1)
local HOME = V3(0, 37, 11)
local stir = E("wakes1", -0.25)
local wake = E("wakes1")
local head = {
	{0, w = 0, p = HOME, look = FWD, roll = -7, laugh = 0, haul = 0, open = 0, mood = "sleep"},
	{jump = true, stir, roll = -3}, {wake, roll = 4}, {jump = true, wake, mood = "shocked", open = 0.2},
	{jump = true, BT(1, 6), mood = "neutral", p = V3(5, 35, 13), look = V3(0.25, -0.5, 1)},
	{BT(1, 6) + 0.9, p = V3(5, 35, 13)}, {jump = true, L(2) - 0.35, mood = "sleep", open = 0}, {L(2) - 0.15, p = HOME, look = FWD, roll = -7},
	-- 2-3: the rope goes, he stirs and grabs
	{jump = true, E("flop2"), mood = "sad"},
	{L(3), p = V3(-7, 34, 12), look = V3(0.25, -0.35, 1), roll = -12},
	{jump = true, L(4), p = HOME, look = FWD, roll = -7, mood = "sleep"},
	{L(5), roll = 6},
	-- 6: whimpers
	{jump = true, L(6), mood = "sad", roll = 5},
	{jump = true, E("cry6", -0.2), mood = "cry", open = 0.6}, {BT(6, 4), roll = -8, open = 1}, {L(7), roll = 6, open = 0.7},
	{L(8), roll = -6, open = 0.9},
	-- 8: it seems to work
	{jump = true, BT(8, 2), mood = "sleep", open = 0, roll = 8}, {L(9), roll = 9},
	-- 9: wide awake
	{jump = true, E("eyes9"), mood = "shocked", roll = 0},
	{jump = true, BT(9, 2), mood = "grin"}, {jump = true, E("joy9", -0.25), mood = "joy", open = 1, roll = 7},
	{jump = true, L(10), laugh = 1}, {jump = true, BT(10, 2), p = V3(14, 37, 11), roll = -9}, {L(11), p = V3(14, 37, 11), roll = 6},
	{jump = true, L(11), p = HOME, laugh = 0, mood = "grin", open = 0, look = V3(0, -0.5, 1), roll = -4},
	{jump = true, L(12), mood = "joy", open = 0.6},
	{E("yank12"), p = HOME}, {E("yank12", 0.3), p = V3(0, 44, 3), open = 1}, {jump = true, BT(12, 3), p = V3(0, 46, -4), look = V3(0, -0.4, 1), roll = 5},
	-- 13: head aside, so Juno shows on the tummy
	{jump = true, L(13), p = V3(8, 45, -10), look = V3(0.1, -0.25, 1), roll = 5, mood = "grin", open = 0},
	{jump = true, BT(13, 2), mood = "joy", open = 0.5},
	-- 14: climbs out and sits where Sam stood (world places from here)
	{jump = true, L(14), w = 1, p = V3(0, 40, 12), look = V3(0, -0.2, 1), mood = "determined", open = 0, roll = 0},
	{L(14, 0.55), p = V3(0, 62, 30)}, {BT(14, 2), p = V3(0, 29, 62), look = V3(0, -0.08, 1), roll = -6},
	{jump = true, BT(14, 2), mood = "grin"},
	{jump = true, BT(14, 3), haul = 1, mood = "joy", open = 0.5},
	{L(15), haul = 1.2, open = 0.8}, {END, haul = 1.4},
}

-- hands: shut or open fists; w = 1 is a place on the ground, sleeve = 1 covers the arm to the wrist
local LH, RH = V3(-18, 22, 18), V3(11.5, 24.5, 20.5)
local base = {w = 0, sleeve = 0, shut = 1, pitch = -35, yaw = 0, roll = 0, clap = 0, haul = 0, bend = 1.5}
local flop = V3(27, 11.5, 33)
local handL = keys({
	with(base, {0, p = LH}),
	{jump = true, L(2), p = LH},
	{jump = true, L(8), p = LH, pitch = -30},
	{jump = true, BT(8, 3), p = V3(-24, 42, 16), pitch = 55, yaw = 15, shut = 0},
	{jump = true, L(9), p = V3(-18, 24, 20), pitch = -25, yaw = 0},
	{jump = true, BT(9, 2), p = V3(-7.5, 25, 31), pitch = 80, roll = 90, clap = 1, bend = -4},
	{jump = true, BT(9, 3), p = V3(-24, 44, 18), pitch = 55, roll = 0, yaw = 15, clap = 0, bend = 1.5},
	{L(11) - 0.1, p = V3(-24, 44, 18)},
	{jump = true, L(11), w = 1, sleeve = 1, p = V3(-20, 30, 34), pitch = -40, yaw = 0, shut = 0, bend = 10},
	{BT(11, 2), p = V3(-13, 10, 40), pitch = -20}, {jump = true, BT(11, 2), shut = 1},
	{E("yank12"), p = V3(-13, 10, 40)}, {E("yank12", 0.3), p = V3(-18, 40, 24), pitch = 40},
	{jump = true, BT(12, 3), w = 0, sleeve = 0, p = V3(-4, 10, -4)},
	{jump = true, L(13), w = 0, sleeve = 0, p = V3(-26, 24, 20), pitch = -35, bend = 1.5},
	{jump = true, L(14), w = 1, sleeve = 1, p = V3(-14, 24, 22), pitch = -30, bend = 12},
	{BT(14, 2), p = V3(7, 19, 72), pitch = 0, yaw = 200, bend = 1},
	{jump = true, BT(14, 3), haul = 1},
	{END, haul = 1.4},
})
local handR = keys({
	with(base, {0, p = RH, pitch = -45}),
	-- 1.6: reaches down for the nearest hauler, then sags back
	{jump = true, BT(1, 6), w = 1, sleeve = 1, p = V3(24, 30, 36), pitch = -50, yaw = 180, shut = 0, bend = 8},
	{BT(1, 6) + 0.7, p = V3(24, 11, 45), pitch = -35}, {BT(1, 6) + 1.0, p = V3(24, 11, 45)},
	{L(2) - 0.1, p = V3(18, 28, 26)},
	{jump = true, L(2), w = 0, sleeve = 0, p = RH, pitch = -45, yaw = 0, shut = 1, bend = 1.5},
	-- 2: flops over the side, big as the house beside it
	{jump = true, slip + 0.1, w = 1, sleeve = 1, p = V3(13, 27, 24), pitch = -40, yaw = 180, shut = 0, bend = 12},
	{BT(2, 3), p = V3(18, 30, 28)}, {BT(2, 3) + 0.55, p = flop, pitch = -88},
	{L(3) - 0.05, p = flop},
	-- 3: falls and slams shut where Sam stood
	{jump = true, L(3), p = V3(3, 30, 62), pitch = -22, yaw = 168, shut = 0},
	{BT(3, 2), p = V3(3, 21, 66)}, {slam, p = V3(3, 5.6, 66)}, {jump = true, slam, shut = 1},
	{L(4) - 0.05, p = V3(3, 5.6, 66)},
	-- 4: hanging by the door
	{jump = true, L(4), w = 0, sleeve = 0, p = RH, pitch = -45, yaw = 0, bend = 1.5},
	{jump = true, BT(4, 2), w = 1, sleeve = 1, p = V3(29.5, 12.5, 35), pitch = -88, yaw = 180, shut = 0, bend = 12},
	{L(5) - 0.05, p = V3(29.5, 11, 35)},
	{jump = true, L(5), w = 0, sleeve = 0, p = RH, pitch = -45, yaw = 0, shut = 1, bend = 1.5},
	{jump = true, L(8), p = RH, pitch = -30},
	{jump = true, BT(8, 3), p = V3(24, 40, 16), pitch = 55, yaw = -15, shut = 0},
	{jump = true, L(9), p = V3(18, 24, 20), pitch = -25, yaw = 0},
	{jump = true, BT(9, 2), p = V3(7.5, 25, 31), pitch = 80, roll = -90, clap = 1, bend = -4},
	{jump = true, BT(9, 3), p = V3(24, 44, 18), pitch = 55, roll = 0, yaw = -15, clap = 0, bend = 1.5},
	{L(11) - 0.1, p = V3(24, 44, 18)},
	{jump = true, L(11), w = 1, sleeve = 1, p = V3(20, 30, 34), pitch = -40, yaw = 0, shut = 0, bend = 10},
	{BT(11, 2), p = V3(13, 10, 40), pitch = -20}, {jump = true, BT(11, 2), shut = 1},
	{E("yank12"), p = V3(13, 10, 40)}, {E("yank12", 0.3), p = V3(18, 40, 24), pitch = 40},
	{jump = true, BT(12, 3), w = 0, sleeve = 0, p = V3(14, 10, -4)},
	{jump = true, L(13), w = 0, sleeve = 0, p = V3(28, 24, 18), pitch = -35, bend = 1.5},
	{jump = true, L(14), w = 1, sleeve = 1, p = V3(14, 24, 22), pitch = -30, bend = 12},
	{BT(14, 2), p = V3(-12.5, 22, 70), pitch = 10, yaw = 160, bend = 1},
	{jump = true, BT(14, 3), haul = 1},
	{END, haul = 1.4},
})

---------------------------------------------------------------- cradle, crowd, ropes, light
local cradle = keys({
	{0, tilt = 9, amp = 5, lift = 0},
	{BT(1, 4) - 0.1, amp = 5}, {BT(1, 4) + 0.55, amp = 0, tilt = 3},
	{BT(1, 6) + 0.8, amp = 0}, {L(2), amp = 5, tilt = 9},
	{slip, tilt = 9, amp = 5}, {slip + 0.35, tilt = 16, amp = 1},
	{L(3), tilt = 15}, {L(4) - 0.05, tilt = 15},
	{jump = true, L(4), tilt = 8, amp = 5},
	{jump = true, L(5), amp = 7},
	{jump = true, L(6), tilt = 6, amp = 3.5}, {BT(6, 3), amp = 0.6},
	{BT(6, 4), tilt = 6}, {BT(6, 4) + 0.15, tilt = 12, amp = 2}, {L(7), tilt = 6, amp = 0.8},
	{jump = true, L(8), tilt = 2, amp = 6}, {BT(8, 2) - 0.1, tilt = 14, lift = 0, amp = 1},
	{BT(8, 3), tilt = -4, lift = 24}, {E("fly8", 0.7), tilt = -13, lift = 52, amp = 0},
	{L(9), tilt = -13, lift = 52}, {L(10), tilt = -8, lift = 40, amp = 4}, {BT(10, 2), lift = 14, amp = 5}, {L(11) - 0.1, lift = 6},
	{jump = true, L(11), tilt = 4, lift = 0, amp = 2},
	{jump = true, L(13), tilt = 2, amp = 1.5},
	{jump = true, L(14), amp = 1}, {BT(14, 3), tilt = 0, lift = 0, amp = 3}, {L(15) - 0.05, tilt = -4, lift = 44, amp = 7},
	{jump = true, L(15), tilt = -4, lift = 48, amp = 6},
	{BT(15, 3), amp = 7}, {BT(15, 3) + 0.4, amp = 20},
	{END, lift = 52},
})
local crowd = keys({
	{0, heave = 1, droop = 0, crouch = 0, pull = 0, nod = 0},
	{BT(1, 4) - 0.1, heave = 1}, {BT(1, 4) + 0.05, heave = 0}, {BT(1, 6) + 0.8, heave = 0}, {BT(1, 6) + 1.1, heave = 1},
	{jump = true, L(6), heave = 0.35, droop = 1},
	{jump = true, L(7), heave = 0, droop = 0.35},
	{jump = true, BT(7, 2), nod = 1, droop = 0},
	{jump = true, BT(7, 3), nod = 0, crouch = 1.2},
	{jump = true, L(8), crouch = 0, heave = 1.3, pull = 0.3},
	{BT(8, 2) - 0.1, pull = 0.3}, {BT(8, 2) + 0.25, pull = 1.3, heave = 0},
	{jump = true, L(9), pull = 0.5, heave = 0.3},
	{jump = true, L(11), pull = 0, heave = 0},
	{E("yank12") - 0.05, pull = 0}, {E("yank12", 0.15), pull = 1.4},
})
local ropes = keys({
	{0, mode = "haul", sag = 0},
	{BT(1, 4) - 0.05, sag = 0}, {BT(1, 4) + 0.25, sag = 1}, {BT(1, 6) + 0.75, sag = 1}, {BT(1, 6) + 1.0, sag = 0},
	{jump = true, L(6), sag = 0.15}, {BT(6, 3), sag = 0.55},
	{jump = true, L(7), sag = 0.4},
	{jump = true, L(8), sag = 0},
	{jump = true, BT(11, 2), mode = "grab"},
	{jump = true, BT(12, 3), mode = "none"},
	{jump = true, L(14), mode = "none"}, {jump = true, BT(14, 2), mode = "baby"},
})
local story = {
	rate = {{0, 0.55}, {L(5), 0.55}, {L(5, 0.1), 0.7}, {L(6), 0.7}, {L(6, 0.1), 0.4}, {L(8), 0.4}, {L(8, 0.1), 0.75}, {L(14), 0.5}, {L(15), 0.6}, {BT(15, 3), 0.75}},
	actors = actors, head = keys(head), handL = handL, handR = handR, cradle = cradle, crowd = crowd, ropes = ropes,
	kick = keys({{0, k = 0}, {BT(6, 4) - 0.1, k = 0}, {BT(6, 4) + 0.2, k = 1}, {L(8), k = 1}, {L(8, 0.4), k = 0.2},
		{L(9), k = 0.2}, {E("joy9"), k = 1}, {L(11) - 0.2, k = 1}, {L(11), k = 0}}),
	light = {{0, look = "morning"}, {L(6), look = "morning"}, {L(6), look = "night"}},
	fill = {morning = 0.55, night = 0.45},
	talk = {Mom = {{13.23, 13.6}, {BT(15, 2) + 0.3, BT(15, 2) + 0.7}}, Sam = {{25.55, 26.75}, {27.35, 28.7}}, Juno = {{BT(5, 3), L(6)}, {46.15, 46.6}},
		Baby = {{BT(6, 3), L(7)}}},
	paci = {{0, wake + 0.1}, {L(2) - 0.35, E("flop2")}, {L(4), L(6)}},
	sitFrom = sitFrom, fly = fly, fling = BT(15, 3), glass = E("break10"),
	slip = {slip, L(4)},
	junoOn = function(t) return t >= L(5) and t < L(6) end,
	noRope = {{BT(2, 3), L(3), {8, 9}}, {L(3), L(4), {4, 5, 6, 7}}, {BT(4, 2), L(5), {8, 9}}, {BT(10, 2), L(11), {8, 9}}},
	-- {from, to, x0, x1, z0, z1}: haulers who step out of a shot
	clear = {
		{0, END, -9.5, -5.5, 66, 74},
		{L(2, 0.96), BT(2, 3), -14, -3, 70, 96},
		{BT(2, 3), L(3), 10, 70, 28, 112},
		{L(3), L(4), -20, 17, 51, 200},
		{BT(4, 2), L(5), 8, 70, 28, 112},
		{L(5), L(6), -4, 4, 54, 68},
		{BT(5, 3), BT(5, 4), -13, -3, 68, 92},
		{BT(7, 3), L(8), -1, 25, 56, 82},
		{BT(10, 2), L(11), 20, 70, 36, 120},
		{L(12), BT(12, 2), -9, 1, 78, 92},
	},
	cower = {{BT(1, 6), BT(1, 6) + 1.1, 23, 45, 9}},
	dust = {{slam, V3(3, 0, 66)}, {BT(14, 2), V3(0, 0, 60)}},
	shakes = {{0, 0.08, 0.6}, {wake, 0.2, 0.4}, {slip, 0.2, 0.4}, {slam, 0.7, 0.6}, {E("kick6"), 0.3, 0.6}, {E("fly8"), 0.35, 0.8}, {E("joy9"), 0.8, 0.6},
		{L(10), 0.9, 2.4}, {E("break10"), 1.2, 0.5}, {E("yank12"), 0.6, 0.6}, {E("land13"), 0.25, 0.4}, {BT(14, 2), 0.5, 0.5}, {L(15), 0.25, 4.6}},
}
task.spawn(B.start, story)

---------------------------------------------------------------- camera: every key follows the live set
local function world(x, y, z) return function() return C.at(x, y, z) end end
local function cr(x, y, z) return function() return (B.frame() * CF(x, y, z)).Position end end -- on the cradle
local function who(name, x, h, z) return function() return B.head(name) + V3(x or 0, h or 0, z or 0) end end
local function baby(x, h, z) return function() return B.babyHead() + V3(x or 0, h or 0, z or 0) end end
-- look at `to`, from `from`, creeping to `k` of the distance by the cut
local function shot(from, to, fov, k, shake)
	k = k or 0.93
	local function look() return to() end
	local function a() return from() + (B.shake or V3()) * (shake or 1) end
	local function z() local l = to(); return l + (from() - l) * k + (B.shake or V3()) * (shake or 1) end
	return {{0, a, look, fov}, {1, z, look, fov}, hold = true}
end
-- in front of a face: `side` degrees round it, `up` studs above; aims `drop` studs below the head
local function front(name, dist, side, up, fov, drop, k)
	local function look() return B.head(name) - V3(0, drop or 0.15, 0) end
	local function from()
		local m = workspace.Set.B3R.Heroes[name].Head
		local d = CFrame.Angles(0, rad(side or 0), 0) * m.CFrame.LookVector
		d = V3(d.X, math.max(d.Y, -0.15), d.Z).Unit
		return B.head(name) + d * dist + V3(0, up or 0, 0)
	end
	return shot(from, look, fov, k, 0.5)
end
-- the baby's face: camera offset from the middle of the head
local function face(x, h, z, fov, k, drop) return shot(baby(x, h, z), baby(0, -(drop or 1), 0), fov, k, 1.5) end

local OPENCAM, OPENLOOK = world(0.3, 5.5, 73.8), world(0, 6.2, 68)
local shots = {
	[1] = {
		shot(OPENCAM, OPENLOOK, 64, 0.9),
		shot(world(24, 62, 176), world(-3, 16, 22), 54, 0.9),
		shot(world(-40, 3, 70), world(-29.5, 4, 42), 55, 0.92),
		shot(world(-48, 16, 74), world(-10, 11, 34), 55, 0.92),
		face(5, -2, 62, 42, 0.9),
		shot(world(-14, 12, 92), world(13, 18.3, 39), 60, 0.93),
	},
	[2] = {
		shot(world(1.8, 5.8, 75.5), world(-0.3, 5.2, 68), 46, 0.92),
		shot(world(-3.4, 8, 85), world(0.4, 11, 52), 60, 0.94),
		shot(world(40, 10, 94), world(20, 17, 28), 56, 0.95),
		shot(world(34, 12, 94), world(33, 10, 30), 50, 0.93),
	},
	[3] = {
		shot(world(-4, 4, 81), world(1, 11, 65), 68, 0.93),
		shot(world(-9, 8, 106), world(-0.5, 12.5, 62), 60, 0.93),
		shot(world(-11, 6, 87), world(-4.4, 5.8, 74), 46, 0.92),
		front("Mom", 5, 28, 0.2, 40, 0.2, 0.9),
	},
	[4] = {
		face(6, -3, 64, 42, 0.92),
		shot(world(38, 7, 92), world(34.5, 9.5, 32), 46, 0.94),
		front("Grandpa", 8, 18, -0.6, 48, -0.5, 0.92),
	},
	[5] = {
		shot(world(3.6, 7.2, 77), world(-0.8, 6.2, 65), 46, 0.93),
		front("Juno", 6, 14, 0.2, 40, 0.3, 0.9),
		shot(world(-9, 9, 84), world(0, 10, 50), 56, 0.94),
		front("Juno", 5, -20, -0.3, 40, 0.2, 0.88),
	},
	[6] = {
		shot(world(-52, 22, 78), world(-6, 15, 30), 55, 0.94),
		front("Sam", 5.2, -16, 0.6, 38, 0.1, 0.9),
		face(-5, -3, 60, 42, 0.9),
		shot(world(52, 30, 106), world(14, 26, 4), 52, 0.94),
	},
	[7] = {
		front("Sam", 8.6, 8, -0.4, 50, -0.4, 0.92),
		front("Mom", 5.4, -8, 0.2, 40, 0.3, 0.9),
		shot(world(10.4, 4.2, 68), world(2, 15, 30), 62, 0.94),
	},
	[8] = {
		shot(world(30, 52, 162), world(-4, 14, 32), 52, 0.93),
		shot(world(-52, 12, 84), world(0, 26, 12), 62, 0.95),
		shot(world(12, 21, 182), world(-7, 47, 0), 48, 0.93),
	},
	[9] = {
		shot(world(15, 52, 120), world(-7, 69.4, 24), 38, 0.99),
		shot(cr(8, 31, 104), cr(0, 30, 24), 40, 0.94, 1.5),
		face(0, -4, 58, 42, 0.82, 3),
	},
	[10] = {
		face(-34, -16, 70, 42, 0.92, 2),
		shot(world(50, 4, 62), world(34, 16.4, 27.5), 62, 0.96, 1.5),
	},
	[11] = {
		shot(world(0, 30, 112), world(0, 17, 34), 58, 0.94),
		shot(world(3.4, 4, 78), world(0, 12, 48), 60, 0.94),
	},
	[12] = {
		shot(world(-4, 6.5, 86), world(0, 19, 32), 64, 0.94),
		shot(world(46, 42, 142), world(0, 28, 26), 55, 0.94),
		shot(cr(0, 25, 31), cr(0, 30.5, 10), 55, 0.94),
	},
	[13] = {
		shot(cr(10, 27, 38), cr(9, 35, 4), 52, 0.94),
		shot(cr(10.6, 28, 22), cr(9.6, 33, 6), 52, 0.94, 0.5),
	},
	[14] = {
		shot(world(-50, 32, 112), world(3, 32, 48), 55, 0.94),
		face(7, -3, 66, 44, 0.9, 3),
		shot(world(-50, 28, 118), world(4, 30, 50), 58, 0.94),
	},
	[15] = {
		shot(world(6, 22, 152), world(0, 34, 62), 46, 0.95),
		shot(cr(0, 28, 24), cr(0, 25.1, 14), 52, 0.93, 0.5),
		shot(world(-46, 30, 152), world(0, 44, 34), 62, 0.94),
	},
}
for i = 1, 15 do
	local want = 0
	for _, b in ipairs(T.beats) do if b.line == i then want += 1 end end
	assert(#shots[i] == want, "line " .. i .. ": " .. #shots[i] .. " shots for " .. want .. " beats")
	SPEC[i] = {beats = shots[i], nowait = true}
end
return SPEC
