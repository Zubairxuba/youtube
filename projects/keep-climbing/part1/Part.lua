-- "Keep Climbing" (16 lines, B3). One set (B3C), all motion and light on the client (B3S). Plan: PLAN.md.
local RS = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local T = require(RS:WaitForChild("Timeline"))
local V3, CF, rad = Vector3.new, CFrame.new, math.rad
local function A(x, y, z) return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0)) end

local SPEC = {SET_KEEP = {"B3C"}}
if not Run:IsClient() then
	for i = 1, 16 do SPEC[i] = {beats = {}} end
	return SPEC
end

local B = require(RS:WaitForChild("B3S"))
local C = require(RS:WaitForChild("B3C"))
local function L(n, d) return T.shots[n].start + (d or 0) end -- line start
local function E(id, d) return T.ev[id] + (d or 0) end         -- synced word
local function BT(line, k) -- start of a beat
	for _, b in ipairs(T.beats) do if b.line == line and b.k == k then return b.start end end
	error("no beat " .. line .. "." .. k)
end
local H = C.HERO

---------------------------------------------------------------- the stair's speed (steps a second)
local STOP = E("stop14", 0.1)
local sitSam = E("sit12", 0.15)
local speed = {
	{0, 1.2}, {E("sit4"), 1.2}, {E("slow4"), 0.35}, {E("yank5", 0.1), 0.35}, {E("yank5", 0.8), 1.2},
	{L(7), 1.2}, {L(8), 2.2}, {L(8, 1.4), 3.4},
	{sitSam, 3.4}, {sitSam + 0.45, 2.1}, {L(13), 2.1}, {L(13, 1.2), 1.5}, {L(13, 2.55), 0.7}, -- one sitter: a dip; the town: a stop
	{E("cough14"), 0.7}, {E("cough14", 0.15), 0.05}, {E("cough14", 0.35), 0.55}, {STOP, 0}, {T.END, 0},
}
B.setSpeed(speed)
-- the step to sit on at time `from` so as to arrive at step `q` at time `to`
local function sitAt(from, to, q) return math.floor(q + B.off(to) - B.off(from) + 0.5) end

---------------------------------------------------------------- poses
local function with(base, t) local o = table.clone(base); for k, v in pairs(t) do o[k] = v end; return o end
local CLIMB = {Waist = A(-8), Neck = A(6), LeftShoulder = A(20), RightShoulder = A(20), LeftElbow = A(40), RightElbow = A(40)}
local RUNP = {Waist = A(-18), Neck = A(14), LeftShoulder = A(48), RightShoulder = A(48), LeftElbow = A(80), RightElbow = A(80)}
local POINT = with(CLIMB, {RightShoulder = A(150, 0, 8), RightElbow = A(6), Neck = A(14)})
local SIDEEYE = with(CLIMB, {Neck = A(2, -26)})
local SIT = {Root = CF(0, -1.65, 0), LeftHip = A(86, 0, 4), RightHip = A(86, 0, -4), LeftKnee = A(-70), RightKnee = A(-70),
	LeftShoulder = A(24), RightShoulder = A(24), LeftElbow = A(40), RightElbow = A(40)}
local TIE = with(SIT, {Waist = A(-34), Neck = A(8), RightShoulder = A(66, 0, -8), LeftShoulder = A(66, 0, 8), LeftElbow = A(16), RightElbow = A(16), RightKnee = A(-96)})
local REACH = {Waist = A(-30), Neck = A(20), LeftShoulder = A(76), RightShoulder = A(82), LeftHip = A(30), LeftKnee = A(-40)}
local HAUL = {Waist = A(14), Neck = A(2), LeftShoulder = A(86), RightShoulder = A(100), LeftElbow = A(18), RightElbow = A(8), LeftHip = A(38), LeftKnee = A(-26)}
local SHOUT = {Waist = A(-4), Neck = A(8), LeftShoulder = A(34, 0, -24), RightShoulder = A(158, 0, 18), RightElbow = A(14)}
local SLIP = {Waist = A(12), Neck = A(-6), LeftShoulder = A(140, 0, -30), RightShoulder = A(140, 0, 30), LeftElbow = A(20), RightElbow = A(20)}
local HOLDER = {Waist = A(30), Neck = A(70), LeftShoulder = A(120, 0, -14), RightShoulder = A(142, 0, 4), LeftHip = A(8, 0, -6), RightHip = A(-6, 0, 6)}
local HANG = {Neck = A(64), LeftShoulder = A(146, 0, -18), RightShoulder = A(170, 0, 4), LeftHip = A(24), LeftKnee = A(-40)}
local LOOKR = with(SIT, {Neck = A(0, -58), Waist = A(0, -12)})
local STAND = {LeftShoulder = A(8, 0, -8), RightShoulder = A(8, 0, 8), Neck = A(-8)}
local STEPOUT = {LeftShoulder = A(30, 0, -34), RightShoulder = A(30, 0, 34), Neck = A(-24), RightHip = A(48), RightKnee = A(-30), LeftHip = A(-10)}

---------------------------------------------------------------- the story, as key lists {t, field = value}
local story = {signUntil = BT(1, 2), speed = speed}
story.crate = {-8.5, 1.35}
story.sparks = {{1.35, 0.3}, {E("bite6"), 0.35}, {E("cough14"), 0.15}}
story.memory = {BT(10, 4), L(11), BT(4, 3) + 0.4}
story.meadow = {{BT(4, 3), L(5)}, {BT(14, 3), T.END + 9}}
story.clearEdge = L(15)
story.wave = {BT(13, 3) - 0.35, 0.035}
story.clear = {{0, c = 0}, {BT(4, 3), c = 0}, {BT(4, 3) + 0.5, c = 0.4}, {L(5), c = 0.4}, {L(5), c = 0.15}, {E("yank5"), c = 0},
	{BT(14, 2), c = 0}, {BT(14, 3), c = 0.25}, {L(15), c = 0.9}, {L(15, 0.4), c = 1}}
-- grips: {from, to, who moves, its hand, to whose, hand}
story.grips = {{BT(10, 1), L(11), "Mom", "RightHand", "Sam", "RightHand"}}
story.talk = {Mom = {{L(5, 0.08), L(5, 0.5)}}, Sam = {{L(7, 0.1), L(7, 0.8)}, {L(7, 1.4), L(7, 2.5)}, {L(12, 0.12), L(12, 0.65)}}}

local yank = E("yank5")
local gSit = E("sit4", -0.15)
local gI = sitAt(gSit, yank, 1.0)

local sam = {
	{0, i = C.OPEN, x = 0, h = 0, yaw = 0, lie = 0, walk = 0.9, heave = 0.5, shiver = 0, min = 0.2, from = -1, pose = CLIMB, face = "scared"},
	{L(2), face = "scared"}, {L(2), face = "neutral", pose = CLIMB, walk = 0.9}, {BT(2, 3), pose = CLIMB}, {BT(2, 3) + 0.3, pose = with(CLIMB, {Neck = A(18)})},
	{L(3), pose = with(CLIMB, {Neck = A(18)})}, {L(3), pose = SIDEEYE, face = "suspicious"}, {L(4), pose = SIDEEYE},
	{L(4), i = 8, x = -5, pose = CLIMB, face = "neutral"},
	-- 7: shouts and runs
	{jump = true, L(7), i = 6, x = 0, pose = SHOUT, face = "angry", walk = 0.5}, {BT(7, 3), pose = SHOUT}, {BT(7, 3), pose = RUNP, walk = 1.7},
	{L(9), i = 6}, {L(9), i = 7, x = 1.6, pose = RUNP, face = "worried"}, {BT(9, 2), i = 7}, {BT(9, 4), i = 5.4, face = "shocked"},
	-- 10: flat on the step, head down the stair, holding on
	{jump = true, L(10), i = 4.6, x = 0.6, yaw = 180, lie = -1, walk = 0, heave = 0, from = -2, shiver = 0.6, pose = HOLDER, face = "scared"},
	{BT(10, 3), face = "scared"}, {BT(10, 3), face = "shocked"},
	-- 11: back on their feet higher up
	{jump = true, L(11), i = 11, x = 0, yaw = 0, lie = 0, walk = 1.7, from = -1, shiver = 0, pose = RUNP, face = "worried"},
	{BT(11, 2), pose = RUNP}, {BT(11, 2), pose = with(RUNP, {Neck = A(-6, 40)}), face = "shocked"},
	{L(12), pose = RUNP}, {L(12), pose = SHOUT, face = "angry", walk = 0.9}, {BT(12, 3), pose = SHOUT},
	{sitSam - 0.3, yaw = 0, pose = STAND, walk = 0.4, face = "determined"}, {sitSam, yaw = 180, pose = SIT, walk = 0},
	{sitSam, i = sitAt(sitSam, STOP, 1.4), from = sitSam}, {BT(12, 4), face = "determined"}, {BT(12, 4), face = "scared"}, {L(14), pose = SIT, face = "scared"}, {L(14), face = "worried"}, {L(14, 1.7), face = "shocked"},
	-- 15: the meadow beside the step
	{jump = true, L(15), from = -1, i = H, x = 15, yaw = -62, pose = SIT, face = "neutral"}, {L(15, 0.25), pose = SIT}, {L(15, 0.55), pose = LOOKR, face = "shocked"},
	{BT(15, 2), pose = LOOKR}, {BT(15, 2), pose = SIT, face = "grin"},
	{jump = true, L(16), i = 52, x = 0, yaw = 0, pose = SIT},
	{jump = true, BT(16, 3), x = 18.4, yaw = 90, pose = STAND, face = "grin", i = H}, {BT(16, 4), x = 22.6, pose = STEPOUT, h = 0.5},
}
local mom = {
	{0, i = 3, x = -3.9, h = 0, yaw = 0, lie = 0, walk = 0.9, heave = 0.5, shiver = 0, min = 0.2, from = -1, pose = CLIMB, face = "worried"},
	{L(2), i = 3}, {L(2), i = 4, x = -3.4, pose = POINT, face = "grin"}, {BT(2, 2), pose = POINT}, {BT(2, 3), pose = CLIMB},
	{L(3), face = "grin"}, {BT(3, 2), face = "grin"}, {BT(3, 2), face = "sad"}, {L(4), face = "sad"},
	{L(4), i = 7, x = -3.9, face = "neutral"},
	-- 5: screams, runs down to him, hauls
	{jump = true, L(5), pose = SHOUT, face = "angry", yaw = 150, walk = 0.3}, {BT(5, 2), pose = SHOUT},
	{jump = true, BT(5, 3), i = 5, x = -1, yaw = 180, pose = RUNP, walk = 1.7}, {BT(5, 4), i = 2.5, x = 3.2, pose = REACH, walk = 0, from = -2},
	{yank, pose = REACH}, {yank + 0.5, pose = HAUL, i = 3}, {L(6), pose = HAUL}, {L(6), pose = HAUL, face = "shocked", i = 3.4, x = 1.4},
	{jump = true, L(7), i = 5, x = -3.9, yaw = 0, pose = CLIMB, walk = 0.9, from = -1, face = "worried"},
	{L(8), pose = CLIMB}, {L(8), pose = RUNP, walk = 1.7},
	-- 9: loses ground, falls on her front
	{L(9), i = 6}, {L(9), i = 5.6, x = -2.4, face = "scared"}, {BT(9, 2), i = 5.6}, {BT(9, 4), i = 3.4, lie = 0, pose = RUNP},
	{BT(9, 4), pose = RUNP, face = "shocked", from = -2}, {BT(9, 4) + 0.35, pose = SLIP, lie = -0.5}, {L(10), i = 1.9, lie = -1, walk = 0, pose = HANG},
	{L(10), i = 1.4, x = 0.6, shiver = 0.7, face = "scared"},
	{jump = true, L(11), i = 11, x = -3.9, lie = 0, from = -1, walk = 1.7, shiver = 0, pose = RUNP, face = "worried"},
	-- 13: sits
	{L(13, -0.25), yaw = 0, pose = RUNP}, {L(13, -0.1), yaw = 0, pose = STAND, walk = 0.4}, {E("mom13", 0.12), yaw = 180, pose = SIT, walk = 0, face = "determined"},
	{E("mom13", 0.12), i = sitAt(E("mom13", 0.12), STOP, 2.4), from = E("mom13", 0.12)},
	{jump = true, L(15), from = -1, i = H + 1, x = 16, yaw = -76, pose = SIT, face = "grin"}, {BT(16, 2), face = "grin"}, {BT(16, 2), face = "cry"},
}
local grandpa = {
	{0, i = 3, x = 4.4, h = 0, yaw = 0, lie = 0, walk = 0.9, heave = 0.4, shiver = 0, min = 0.2, from = -1, pose = CLIMB, face = "worried"},
	-- 4: turns, sits, ties, rides toward the teeth
	{L(4), i = 3}, {L(4), i = gI, x = 3.6, yaw = 20, pose = CLIMB, face = "neutral", walk = 0.5},
	{gSit, yaw = 180, pose = SIT, walk = 0}, {gSit, i = gI, from = gSit}, {BT(4, 2), pose = SIT}, {BT(4, 2) + 0.3, pose = TIE},
	{L(5), pose = TIE}, {L(5), pose = TIE, face = "neutral"}, {BT(5, 3), pose = TIE, face = "shocked"},
	{BT(5, 4), i = 1.5, from = -2, pose = SIT}, {yank, pose = SIT, i = 1.5}, {yank + 0.6, pose = STAND, i = 2.1, yaw = 180},
	{L(6), pose = STAND, face = "shocked"}, {L(6, 1.0), pose = with(STAND, {Neck = A(-30), Waist = A(-10)})},
	{jump = true, L(7), i = 5, x = 4.4, yaw = 0, from = -1, walk = 0.9, pose = CLIMB, face = "worried"},
	{L(8), pose = CLIMB}, {L(8), pose = RUNP, walk = 1.7, face = "scared"},
	{L(11), i = 6}, {L(11), i = 11},
	{L(13), pose = RUNP}, {E("mom13", 0.3), yaw = 0, pose = STAND, walk = 0.4}, {E("mom13", 0.8), yaw = 180, pose = SIT, walk = 0},
	{E("mom13", 0.8), i = sitAt(E("mom13", 0.8), STOP, 2.4), from = E("mom13", 0.8)},
	{jump = true, L(15), from = -1, i = H - 1, x = 16.5, yaw = -46, pose = SIT, face = "grin"},
}
for n = 0, 7 do -- pumping arms, frame 1 to the first cut away from him
	local l = n % 2 == 0
	table.insert(sam, 2 + n, {0.01 + n * 0.3, walk = 1.7, pose = with(RUNP, {Neck = A(22), LeftShoulder = A(l and 100 or -15), RightShoulder = A(l and -15 or 100)})})
end
-- a `jump` key cuts: hold the old values up to that moment (two keys at one time)
for _, list in ipairs({sam, mom, grandpa}) do
	for n = #list, 2, -1 do
		if list[n].jump then list[n].jump = nil; table.insert(list, n, {list[n][1]}) end
	end
end
story.actors = {Sam = sam, Mom = mom, Grandpa = grandpa}
story.lace = {BT(4, 2), E("bite6")}
story.shakes = {{0, 0.08, 0.6}, {1.35, 0.35, 0.5}, {E("up5"), 0.15, 0.4}, {yank, 0.2, 0.4}, {E("bite6"), 0.4, 0.45}, {E("run7"), 0.15, 2.0},
	{L(8), 0.28, 4.0}, {L(9), 0.2, 3.4}, {E("fall9"), 0.3, 0.4}, {E("catch10"), 0.25, 0.4}, {E("turn11"), 0.2, 0.5}, {E("cough14"), 0.35, 0.8}, {E("stop14"), 0.25, 0.4}}

task.spawn(B.start, story)

---------------------------------------------------------------- camera: every key follows the live set
local function world(x, y, z) return function() return C.at(x, y, z) end end -- studs from the stair's foot
local function stair(q, x, h) return function() return B.at(q, x, h) end end  -- step coordinate
local function head(name, x, h, z) return function() return B.head(name) + V3(x or 0, h or 0, z or 0) end end
local function between(a, b, u) return function() return a():Lerp(b(), u or 0.5) end end
-- look at `to`, from `from`, creeping to `k` of the distance by the cut
local function shot(from, to, fov, k, shake)
	k = k or 0.92
	local function look() return to() end
	local function a() return from() + (B.shake or V3()) * (shake or 1) end
	local function z() local l = to(); return l + (from() - l) * k + (B.shake or V3()) * (shake or 1) end
	return {{0, a, look, fov}, {1, z, look, fov}, hold = true}
end
-- in front of a face: `side` degrees round it, `up` studs above; aims `drop` studs below the head
local function front(name, dist, side, up, fov, drop, k)
	local function look() return B.head(name) - V3(0, drop or 0.15, 0) end
	local function from()
		local m = workspace.Set.B3C.Crew[name].Head
		local d = CFrame.Angles(0, rad(side or 0), 0) * m.CFrame.LookVector
		d = V3(d.X, math.max(d.Y, -0.15), d.Z).Unit
		return B.head(name) + d * dist + V3(0, up or 0, 0)
	end
	return shot(from, look, fov, k, 0.5)
end
local WHEELS, ROLLER = world(0, 15, -9), world(0, 1.5, -2)
local _, openAt, openLook, openFov = C.shot(1)
-- 4.3, replayed by the memory beat: Grandpa in front, the slow wheels behind him
local function sitting() return shot(head("Grandpa", -2.6, 3.6, 9.5), between(head("Grandpa"), WHEELS, 0.28), 56, 0.93, 0.3) end

local shots = {
	[1] = {
		shot(function() return openAt end, function() return openLook end, openFov, 0.9),
		shot(world(-15, 11, 11), world(-8, 2, -1), 46, 0.88),
		shot(stair(24, 5, 15), world(0, 7, 5), 46, 0.9),
		front("Sam", 5.6, -14, -0.2, 38, 0.15, 0.9),
	},
	[2] = {
		front("Mom", 5.6, 20, -0.2, 40, 0.2, 0.9),
		shot(head("Sam", 2.5, 8, -9), stair(20, -1, 0), 52, 0.9),
		shot(function() return between(head("Sam"), head("Mom"))() + V3(1.5, 9, 13) end, between(head("Sam"), head("Mom")), 40, 0.92),
	},
	[3] = {
		front("Sam", 4.6, 24, 0, 36, 0.1, 0.9),
		front("Mom", 4.6, -8, 0, 36, 0.1, 0.88),
	},
	[4] = {
		shot(head("Grandpa", -4.5, 1.6, -9), head("Grandpa", 0, -0.9, 0), 42, 0.92),
		shot(head("Grandpa", -4.2, 2.2, -5), head("Grandpa", 0, -2.6, -2.2), 44, 0.9),
		sitting(),
		shot(head("Grandpa", 5, 7, 8), head("Grandpa", -0.5, -2, -4), 48, 0.93),
	},
	[5] = {
		front("Mom", 4.0, 8, 0, 36, 0, 0.88),
		shot(stair(4, 3, 2), world(0, 17, -9), 56, 0.88),
		shot(stair(11, 13, 11), stair(2.5, 1, 2), 44, 0.9),
		shot(stair(3, -12, 4.5), stair(2.2, 3, 2.2), 42, 0.92),
		shot(stair(3.6, -10, 5), stair(2.9, 3, 3.9), 46, 0.92),
	},
	[6] = {
		shot(head("Grandpa", 8, 6, 6), head("Grandpa", -0.5, -3.5, -4), 50, 0.93),
		front("Grandpa", 7, 28, 1.2, 46, 1.1, 0.88),
	},
	[7] = {
		front("Sam", 5, -12, -0.2, 40, 0.1, 0.9),
		shot(stair(19.5, -6, 12), stair(13, 0, 3), 40, 0.92),
		front("Sam", 8, 20, 2.8, 42, 0.6, 0.92),
	},
	[8] = {
		shot(stair(30, -5, 15), stair(8, 0, 4), 50, 0.9),
		shot(stair(11, 0, 4), WHEELS, 48, 0.78),
		front("Grandpa", 6.2, -18, 0.1, 38, 0.2, 0.9),
		shot(world(-14, 9, 8), ROLLER, 44, 0.88),
	},
	[9] = {
		shot(stair(8.5, -9, 3), stair(2, -5, 0.5), 52, 0.88),
		shot(stair(12.5, 4, 7), stair(5.6, -0.4, 2.4), 42, 0.93),
		front("Mom", 5.2, 10, 0.4, 38, 0.1, 0.9),
		shot(stair(7.5, -8, 5), stair(2.4, -1.5, 1.2), 44, 0.92),
	},
	[10] = {
		shot(stair(0.6, -8.5, 5), stair(2.8, 1.2, 1.7), 46, 0.92),
		front("Mom", 4.6, 16, 1.6, 38, 0.1, 0.9),
		shot(head("Sam", -2, 0, -4.2), head("Sam", 0, -0.1, 0), 36, 0.9, 0.5),
		sitting(),
	},
	[11] = {
		shot(stair(13.8, -2, 5.5), stair(9.8, 0.2, 1.8), 46, 0.92),
		front("Sam", 4.4, -26, 0, 36, 0.1, 0.88),
	},
	[12] = {
		front("Sam", 6.4, 22, 0.3, 42, 0.4, 0.9),
		shot(stair(23, -4, 11), stair(16, -3, 3.5), 40, 0.92),
		shot(head("Sam", -5.5, 2.6, -8.5), head("Sam", 0, -1, 0), 42, 0.92),
		shot(head("Sam", 1.8, 0.6, -7), head("Sam", 0, -0.8, 0), 42, 0.9),
	},
	[13] = {
		shot(head("Mom", -4, 1.6, -7.5), head("Mom", 0, -0.9, 0), 42, 0.92),
		shot(head("Grandpa", -1.4, 2.4, -8), head("Grandpa", 0, -0.9, 0), 42, 0.92),
		shot(world(-9, 27, 0), stair(18, 2, 0), 56, 0.92),
	},
	[14] = {
		shot(stair(7, 0, 8), WHEELS, 46, 0.86),
		shot(head("Sam", -8, 2, -8), head("Sam", 0, -2.4, -2.2), 44, 0.93),
		shot(stair(0.5, -9, 8), stair(24, 3, 12), 56, 0.9),
	},
	[15] = {
		shot(head("Sam", -3.5, 0.3, -3.2), head("Sam", 0, -0.1, 0), 38, 0.88),
		shot(world(2.5, H * C.RISE + 9, (H + 0.5) * C.RUN + 1.5), stair(H, 19, 3.2), 62, 0.93),
	},
	[16] = {
		shot(head("Sam", 0.7, -1.2, -7.5), stair(100, -1, -8), 46, 0.994), -- far aim point: a tiny share is already a push
		front("Mom", 5.2, 12, 0.2, 38, 0.1, 0.9),
		shot(stair(H, 7, 8), stair(H, 21, 2.5), 48, 0.92),
		shot(stair(34, 10, 28), stair(5, 3, 2), 56, 1.0),
	},
}
for i = 1, 16 do
	local want = 0
	for _, b in ipairs(T.beats) do if b.line == i then want += 1 end end
	assert(#shots[i] == want, "line " .. i .. ": " .. #shots[i] .. " shots for " .. want .. " beats")
	SPEC[i] = {beats = shots[i], nowait = true}
end
-- the last shot rises instead of creeping in
local last = shots[16][4]
local top = last[2][2]
last[1][2] = function() return top():Lerp(B.at(5, 3, 2), 0.45) - V3(0, 6, 0) end
return SPEC
