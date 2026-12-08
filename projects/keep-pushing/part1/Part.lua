-- "Keep Pushing" (17 lines, B3). One set (B3P), all motion and light on the client (B3A). Plan: PLAN.md.
local RS = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local T = require(RS:WaitForChild("Timeline"))
local V3, CF, rad = Vector3.new, CFrame.new, math.rad
local function A(x, y, z) return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0)) end

local SPEC = {SET_KEEP = {"B3P"}}
if not Run:IsClient() then
	for i = 1, 17 do SPEC[i] = {beats = {}} end
	return SPEC
end

local B = require(RS:WaitForChild("B3A"))
local P = require(RS:WaitForChild("B3P"))
local function L(n, d) return T.shots[n].start + (d or 0) end -- line start
local function E(id, d) return T.ev[id] + (d or 0) end         -- synced word
local TOP = P.TOP

---------------------------------------------------------------- poses
local PUSH = {Waist = A(-14), Neck = A(10), LeftShoulder = A(112, 0, -8), RightShoulder = A(112, 0, 8), LeftElbow = A(18), RightElbow = A(18), LeftHip = A(28), LeftKnee = A(-30), RightHip = A(-16)}
local function with(base, t) local o = table.clone(base); for k, v in pairs(t) do o[k] = v end; return o end
local BACK = {Waist = A(4), Neck = A(-16), LeftShoulder = A(34, 0, -42), RightShoulder = A(34, 0, 42), LeftElbow = A(50), RightElbow = A(50)}
local LOOKUP = with(BACK, {Neck = A(18, 28)})
local SLIP = {Waist = A(12), Neck = A(-10), LeftShoulder = A(140, 0, -30), RightShoulder = A(140, 0, 30), LeftElbow = A(20), RightElbow = A(20)}
local FLAT = {Neck = A(-14), LeftShoulder = A(30, 0, -55), RightShoulder = A(30, 0, 55), LeftElbow = A(35), RightElbow = A(35), LeftHip = A(18), LeftKnee = A(-34)}
local REST = {Neck = A(-6), LeftShoulder = A(8, 0, -28), RightShoulder = A(8, 0, 28), LeftHip = A(4), RightHip = A(-3)}
local ROAR = with(PUSH, {Waist = A(-8, 52), Neck = A(6, 72), LeftShoulder = A(70, 0, -8), RightShoulder = A(46, 0, 14)})
local HOLD = {Neck = A(-4), LeftShoulder = A(62, 0, 14), RightShoulder = A(62, 0, -14), LeftElbow = A(40), RightElbow = A(40)}
local PAT = with(HOLD, {Neck = A(-28), RightShoulder = A(74, 0, -22)})
local KISS = with(HOLD, {Neck = A(-24), Waist = A(-6), LeftShoulder = A(52, 0, 14), RightShoulder = A(52, 0, -14), LeftElbow = A(72), RightElbow = A(72)})
local CROUCH = {Root = CF(0, -1.25, 0), Waist = A(-32), Neck = A(20), LeftHip = A(88), LeftKnee = A(-118), RightHip = A(14), RightKnee = A(-104),
	LeftShoulder = A(76, 0, 8), RightShoulder = A(76, 0, -8), LeftElbow = A(8), RightElbow = A(8)}
local KNEEL = with(CROUCH, {Waist = A(-6), Neck = A(14), LeftShoulder = A(28, 0, -6), RightShoulder = A(52, 0, -4)})
local TURNJ = with(PUSH, {Waist = A(-6, 62), Neck = A(-4, 88), LeftShoulder = A(70, 0, -8)})
local TURNBACK = with(PUSH, {Waist = A(-8, 38), Neck = A(14, 78)})
local UP = with(PUSH, {Neck = A(30), Waist = A(-6)})
local CARRY = {Waist = A(-8), Neck = A(4), LeftShoulder = A(78, 0, 6), RightShoulder = A(78, 0, -6), LeftElbow = A(34), RightElbow = A(34)}
local SHOUT = {Waist = A(-4), Neck = A(8), LeftShoulder = A(34, 0, -24), RightShoulder = A(158, 0, 18), RightElbow = A(14)}
local STAND = {LeftShoulder = A(6, 0, -8), RightShoulder = A(6, 0, 8), Neck = A(-10)}
local PULL = {Waist = A(26), Neck = A(8), LeftShoulder = A(96, 0, -6), RightShoulder = A(96, 0, 6), LeftElbow = A(4), RightElbow = A(4), LeftHip = A(38), LeftKnee = A(-22), RightHip = A(-6)}
local LIEHEAD = with(REST, {Neck = A(-4, 34)})   -- Sam turns left, to Juno
local LIEJUNO = with(REST, {Neck = A(-4, -30)})

---------------------------------------------------------------- the story, as key lists {t, field = value}
local story = {signUntil = 1.15, hideNear = {L(13), L(14)}, lieAt = E("go16", -0.15), logS = 437, logAt = E("logs9", -0.5), rollAt = L(10), logGone = L(12),
	carry = {L(9), L(9, 1.4)}, pile = {405, -14}, wedge = {514, -2.6}, fill = {morning = 0.55, dusk = 0.55, night = 0.8}}

story.talk = {Dad = {{8.91, 9.55}}, Sam = {{16.27, 17.17}, {29.71, 30.62}}, Stone = {{25.38, 25.94}, {27.13, 27.77}, {39.2, 39.73}, {40.41, 41.86}}}
story.light = {{0, look = "morning"}, {L(6), look = "dusk"}, {L(11), look = "night"}}

story.stone = {
	{0, s = 220, eyes = 1, frown = 0.2, smile = 0, glow = 1, teeter = 0, gaze = 0},
	{1.7, frown = 0.9}, {3.75, s = 223.2},
	{4.25, s = 220.6, frown = 1, glow = 1.8}, -- "it rolls back over us": the lurch
	{L(2), s = 221.5, glow = 1},
	{L(2), eyes = 0, frown = 0}, {E("eyes2", -0.08), eyes = 0}, {E("eyes2", 0.1), eyes = 1.15, glow = 2, frown = 0.8},
	{L(3), s = 225, eyes = 1.1, glow = 1.3},
	{E("shut3", -0.9), eyes = 1}, {E("shut3", 0.05), eyes = 0, glow = 0.3, frown = 0},
	{L(5), s = 231}, {L(6), s = 232},
	{L(6), s = 428}, {L(8), s = 436, eyes = 0},
	{L(8, 0.35), eyes = 0.55, glow = 1.6, frown = 0.7}, {E("fast8", -0.05), eyes = 0.6}, {E("fast8", 0.12), eyes = 1.05, glow = 2.2, frown = 1},
	{L(9), s = 437, eyes = 0.9, glow = 1.2}, {L(10), s = 438},
	{L(10, 1.0), s = 447}, {E("fly10"), s = 468}, {L(11), s = 486, eyes = 1},
	{L(11, 1.1), s = 503, frown = 0}, {E("edge11", 0.4), s = 506},
	{L(12), s = 506, eyes = 1, glow = 1.2, teeter = 0}, {L(12, 0.5), eyes = 0.72, smile = 1, glow = 1.8},
	{L(12, 1.3), gaze = 0}, {L(12, 1.9), gaze = 1, glow = 2.4},
	{L(13), teeter = 0, eyes = 0.8}, {E("teeter13", 0.1), teeter = 6}, {E("teeter13", 0.7), teeter = 2}, {E("teeter13", 1.4), teeter = 8},
	{L(14, 0.6), teeter = 4}, {E("slide14", 0.2), teeter = 5}, {E("creak15", -0.35), teeter = 10, gaze = 1, smile = 1},
	{E("creak15", -0.05), teeter = 6.2}, {E("creak15", 0.4), eyes = 1.35, smile = 0, frown = 0, gaze = 0, glow = 2},
	{E("creak15", 0.9), teeter = 7.4}, {E("creak15", 1.2), teeter = 6.2}, {E("creak15", 1.6), teeter = 6.9}, {E("stop15"), teeter = 6.2},
	{L(16), eyes = 1.1, glow = 1}, {L(17), eyes = 0.7, glow = 0.7}, {L(17, 3.6), eyes = 0.02, glow = 0.2}, {T.END, eyes = 0, glow = 0},
}
story.crowd = {
	{0, walk = 0.7, heave = 1, back = 0}, {3.75, walk = 0.7}, {4.0, walk = 0}, {4.7, walk = 0.7},
	{L(10), walk = 0.7}, {L(10, 0.5), walk = 1.5}, {L(11, 1.4), walk = 1.2}, {E("edge11", 0.4), walk = 0},
	{L(13), back = 0}, {E("teeter13", 0.2), back = 1}, {E("go16"), back = 1, heave = 1}, {E("go16", 0.3), back = 0, heave = 0},
}
story.props = {{0, dust = 1}, {3.75, dust = 3}, {4.8, dust = 1}, {L(8), dust = 0.3}, {L(10), dust = 3}, {E("edge11", 0.5), dust = 0.3}, {L(13), dust = 1.2}, {E("go16", 0.5), dust = 0}}
story.block = {{0, kiss = 0, slide = 0}, {L(14, 0.1), kiss = 0}, {E("kiss14", -0.15), kiss = 1}, {E("kiss14", 0.45), kiss = 1}, {E("slide14", -0.1), kiss = 0, slide = 0}, {E("slide14", 0.85), slide = 1}}

local sam = {
	{0, ds = -23, x = 0, h = 0, yaw = 180, lie = 0, walk = 0.55, heave = 0.7, shiver = 0, pose = BACK, face = "scared", eyesShut = 0},
	{2.7, pose = BACK}, {3.2, pose = LOOKUP, face = "shocked"}, {3.75, walk = 0.55}, {4.0, walk = 0, shiver = 1}, {L(2), shiver = 0},
	-- line 2: hands on the rock, they slip, he lands on his back
	{L(2), ds = -13.9, yaw = 0, pose = PUSH, face = "worried", walk = 0.3, heave = 1},
	{E("slip2", -0.1), pose = PUSH, face = "worried"}, {E("slip2", 0.15), pose = SLIP, face = "shocked", walk = 0, heave = 0},
	{E("slip2", 0.2), ds = -13.9, lie = 0}, {E("slip2", 0.8), ds = -17.6, lie = 1, pose = FLAT}, {E("eyes2", 0.1), face = "scared"},
	-- line 3: he scrambles up and shoves
	{L(3, 0.7), lie = 1, ds = -17.6, pose = FLAT, face = "scared"}, {L(3, 1.4), lie = 0, ds = -14.2, pose = PUSH, face = "determined", heave = 1},
	{L(4), walk = 0.8}, {L(5), pose = PUSH},
	{L(5), pose = TURNJ, face = "angry", walk = 0}, {L(6), pose = TURNJ},
	{L(6), pose = PUSH, face = "determined", walk = 0.7}, {L(7), pose = PUSH},
	{L(7), pose = UP, face = "worried"}, {L(7, 0.9), pose = UP},
	{L(7, 0.9), pose = TURNBACK, face = "grin"}, {L(7, 2.0), pose = TURNBACK},
	{L(7, 2.0), pose = UP}, {L(9), pose = UP, face = "worried"},
	-- line 9: runs in with a log, then yells
	{L(9), ds = -17, x = -15.5, yaw = 0, walk = 1.6, heave = 0, pose = CARRY, face = "determined"},
	{L(9, 1.4), ds = -9, x = -15.5}, {L(9, 1.4), yaw = 180, walk = 0, pose = SHOUT}, {L(10), pose = SHOUT},
	{L(10), ds = -14.2, x = 0, yaw = 0, pose = PUSH, walk = 1.4, heave = 1}, {L(11, 1.9), ds = -14.2, pose = PUSH},
	-- line 11: walks round the stone to the lip
	{L(11, 1.9), ds = 2, x = -14.5, yaw = 8, pose = STAND, walk = 1.2, heave = 0, face = "shocked"},
	{L(11, 3.0), ds = 11.5, x = -13, walk = 1}, {L(11, 3.2), walk = 0, yaw = 18}, {L(12), yaw = 18},
	-- 12-13: back below the stone
	{L(12), ds = -22, x = 0.6, yaw = 0, pose = UP, face = "worried", heave = 0.2},
	{L(13), pose = UP}, {L(13), ds = -17, pose = PULL, face = "angry", heave = 0.5, shiver = 1},
	{L(14), shiver = 1}, {L(14), ds = -20, shiver = 0}, {L(16), ds = -16, pose = PUSH, face = "angry"}, {L(16, 0.25), pose = PUSH}, {L(16, 0.7), pose = STAND, face = "shocked"}, {E("go16", -0.1), pose = STAND},
	-- 16: lets go and lies down
	{E("go16", 0.25), pose = SLIP, face = "shocked", lie = 0}, {E("go16", 1.1), pose = REST, lie = 1, face = "grin", heave = 0},
	{L(16, 2.5), eyesShut = 0}, {L(16, 2.7), eyesShut = 1}, {L(17), eyesShut = 1},
	{L(17), ds = 13, x = -13.5, yaw = 90, lie = 1, pose = REST, eyesShut = 0, face = "neutral"}, {L(17, 0.4), pose = REST}, {L(17, 0.9), pose = LIEHEAD, face = "grin"},
}
local dad = {
	{0, ds = -15, x = -3.4, h = 0, yaw = 0, lie = 0, walk = 0.7, heave = 1, shiver = 0, pose = PUSH, face = "angry"},
	{L(3), ds = -15, pose = PUSH}, {L(3), pose = ROAR}, {L(3, 1.5), pose = ROAR}, {L(3, 1.9), pose = PUSH},
	{L(6), pose = PUSH, face = "angry"}, {L(6, 2.1), shiver = 0, face = "worried"}, {L(6, 2.3), shiver = 1, walk = 0.2}, {L(7), shiver = 0.6, pose = PUSH},
	{L(7), pose = TURNBACK, face = "grin"}, {L(7, 0.95), pose = TURNBACK}, {L(7, 0.95), pose = PUSH, face = "worried"}, {L(8), shiver = 0.6},
	{L(10), shiver = 0, walk = 1.4, face = "angry"}, {L(11, 1.9), walk = 1.2}, {E("edge11", 0.4), walk = 0},
	{L(13), pose = PUSH}, {L(13), ds = -17, pose = PULL, shiver = 1, face = "angry"},
	{L(16), ds = -15, pose = PUSH, shiver = 0}, {L(16, 0.25), pose = PUSH}, {L(16, 0.7), pose = STAND}, {E("go16", -0.1), pose = STAND}, {E("go16", 0.25), pose = SLIP, x = -3.4}, {E("go16", 1.2), pose = REST, lie = 1, x = -2.7, face = "grin", heave = 0},
}
local juno = {
	{0, ds = -22, x = 8.5, h = 0, yaw = 180, lie = 0, walk = 0.5, heave = 0, pose = HOLD, face = "neutral", eyesShut = 0},
	{L(2), ds = -22}, {L(2), ds = -28, x = 7, yaw = 52, walk = 0.8}, {L(3)}, {L(3), ds = -19.5, x = 3.4},
	{L(4, 2.9), pose = HOLD}, {L(4, 3.1), pose = PAT, face = "grin"}, {L(5), pose = PAT},
	{L(5), pose = HOLD, walk = 0, ds = -17.2, x = 1.9, yaw = -145, face = "neutral"}, {L(5, 0.75), face = "neutral"}, {L(5, 0.9), face = "sad", pose = PAT},
	{L(6)}, {L(6), pose = HOLD, ds = -19.5, x = 3.4, yaw = 30, walk = 0.7, face = "neutral"},
	{L(7, 2.0), pose = HOLD}, {L(7, 2.0), pose = with(HOLD, {Neck = A(26)})}, {L(8), pose = with(HOLD, {Neck = A(26)})},
	{L(8), pose = HOLD, face = "worried"},
	{L(13), walk = 0.7}, {L(14), walk = 0.7},
	-- 14: at the side of the stone, by the lip
	{L(14), ds = 8, x = -10, yaw = 55, walk = 0, pose = HOLD, face = "sad"}, {E("kiss14", -0.15), pose = KISS}, {E("kiss14", 0.4), pose = KISS, eyesShut = 1},
	{E("slide14", -0.1), pose = CROUCH, yaw = 55, eyesShut = 0, face = "determined", x = -9}, {E("slide14", 0.85), pose = CROUCH, x = -7},
	{L(15, 1.9), pose = CROUCH, x = -7}, {L(15, 1.9), pose = KNEEL, yaw = 55, x = -10, face = "neutral"},
	{L(17), ds = 8}, {L(17), ds = 10, x = -13.5, yaw = 90, lie = 1, pose = LIEJUNO, face = "grin", eyesShut = 0}, {L(17, 3.4)}, {L(17, 4.2), eyesShut = 1},
}
story.actors = {Sam = sam, Dad = dad, Juno = juno}
-- five pushers fitted to the curve of the rock (line 1 keeps the approved still)
for i, x in ipairs({-10.5, -7, 3.6, 7.2, 10.8}) do
	local fit = -math.sqrt(math.max(324 - 188 - x * x, 1)) - 2.4
	story.actors["Pusher" .. i] = {
		{0, ds = -15.2, x = x, h = 0, yaw = 0, lie = 0, walk = 0.7, heave = 1, shiver = 0, pose = PUSH},
		{L(2), ds = -15.2}, {L(2), ds = fit}, {L(10, 0.4), walk = 0.7}, {L(10, 0.6), walk = 1.5}, {E("edge11", 0.4), walk = 0},
		{L(13), pose = PUSH}, {L(13), ds = fit - 2.5, pose = PULL, shiver = 0.7},
		{L(16), pose = PUSH, shiver = 0}, {L(16, 0.25 + i * 0.05), pose = PUSH}, {L(16, 0.7 + i * 0.05), pose = STAND}, {E("go16", 0.1 + i * 0.1), pose = STAND, lie = 0}, {E("go16", 1.1 + i * 0.1), pose = REST, lie = 1, shiver = 0, heave = 0},
	}
end
story.shakes = {{0, 0.1, 0.7}, {3.75, 0.45, 0.8}, {E("eyes2"), 0.4, 0.5}, {E("roar3"), 0.2, 0.4}, {E("fast8"), 0.3, 0.4}, {L(10, 0.4), 0.28, 2.6},
	{E("edge11"), 0.35, 0.5}, {E("teeter13"), 0.14, 1.9}, {E("creak15"), 0.3, 0.4}, {E("stop15"), 0.25, 0.3}, {E("go16", 1.1), 0.12, 0.5}}

task.spawn(B.start, story)

---------------------------------------------------------------- camera: every key follows the live set
local function V(x, h, s) return B.vec(x, h, s) end
local function road(ds, x, h) return function() return B.road(ds, x, h) end end
local function world(s, x, h) return function() return P.at(s, x, h) end end
local function head(name, x, h, s) return function() return B.head(name) + V(x or 0, h or 0, s or 0) end end
-- look at `to`, from `from`, creeping to `k` of the distance by the cut
local function shot(from, to, fov, k, shake)
	k = k or 0.92
	local function target() return to() end
	local function a() return from() + (B.shake or V3()) * (shake or 1) end
	local function z() local l = to(); return l + (from() - l) * k + (B.shake or V3()) * (shake or 1) end
	return {{0, a, target, fov}, {1, z, target, fov}, hold = true}
end
-- in front of a face: `side` degrees round it, `up` studs above; aims `drop` studs below the head
local function front(name, dist, side, up, fov, drop, k)
	local function look() return B.head(name) - V3(0, drop or 0.15, 0) end
	local function from()
		local m = workspace.Set.B3P.Crew[name].Head
		local d = CFrame.Angles(0, rad(side or 0), 0) * m.CFrame.LookVector
		local u = m.CFrame.UpVector
		if u.Y < 0.45 and d.Y > 0.6 then d = (V3(0, 1, 0) - V3(u.X, 0, u.Z).Unit * 0.24).Unit end -- lying: from above, feet side
		return B.head(name) + d * dist + V3(0, up or 0, 0)
	end
	return shot(from, look, fov, k, 0.5)
end
local function between(a, b, u) return function() return a():Lerp(b(), u or 0.5) end end
local EYES = road(-17, 0, 10)
local TOWN = function() return V3(0, P.O.Y + 40, P.at(TOP, 0, 0).Z + 190) end
local function blk(x, h, s) return function() return B.block + V(x or 0, h or 0, s or 0) end end

local shots = {
	[1] = {
		shot(road(-28.4, 0, 4.7), road(-23, 0, 5.4), 56, 0.9), -- the approved opening still
		shot(road(-128, 6, 46), road(-10, -1, 9), 52, 0.9),
		shot(road(-22, -20, 7), road(-11, -3, 7), 50, 0.9),
		front("Sam", 6.8, -14, -0.3, 40, 0.1, 0.88),
		shot(road(-28.5, -3, 0.9), road(-15, 0.4, 8), 62, 0.88),
	},
	[2] = {
		shot(road(-9.8, 0.9, 2.0), head("Sam", 0, 0, 0), 58, 0.92),
		shot(road(-24, 7.5, 6.5), road(-18, -1.0, 2.0), 50, 0.94),
		shot(road(-40, 0, 10), EYES, 38, 0.8),
		front("Sam", 5.6, 0, 0, 36, 0, 0.88),
	},
	[3] = {
		front("Dad", 5.2, 10, -0.8, 40, 0.1, 0.9),
		shot(road(-26, -1.8, 8), road(-14, -0.8, 3.8), 40, 0.9),
		shot(road(-34, 4, 9.5), EYES, 38, 0.9),
		shot(road(-30, -12, 12), road(-15, -1, 7), 48, 0.92),
	},
	[4] = {
		shot(head("Juno", 8.6, 0.6, 1.4), head("Juno", 0, -0.8, 0), 42, 0.92),
		shot(road(-17, 19, 4.2), road(-16.5, 3.4, 3.4), 40, 0.92),
		front("Juno", 7.4, 14, 0.4, 36, 1.0, 0.9),
		front("Juno", 7.4, -16, 1.4, 36, 0.8, 0.9),
	},
	[5] = {
		shot(road(-23.5, -0.4, 5.8), road(-15.8, 1.1, 4.3), 46, 0.92),
	},
	[6] = {
		shot(road(-92, 3, 42), world(498, 0, 12), 44, 0.9),
		shot(road(-62, 22, 36), world(480, 0, 14), 52, 0.92),
		shot(head("Dad", -1.7, -1.6, 3.8), head("Dad", 0, -0.2, 0), 42, 0.9),
		shot(head("Dad", -9, 1.6, -4), head("Dad", 0, -0.6, 0.8), 46, 0.9),
	},
	[7] = {
		front("Dad", 4.4, 30, 0.6, 42, 0.3, 0.9),
		front("Sam", 4.6, 8, 0.1, 38, 0.2, 0.9),
		front("Juno", 6.0, 10, 0.4, 38, 0.6, 0.9),
	},
	[8] = {
		shot(road(-39, 0, 7.5), road(-17, 0, 8.8), 40, 0.9),
		shot(road(-35, -3, 6), road(-17, 0, 8.6), 36, 0.76),
	},
	[9] = {
		front("Sam", 8.5, 18, 1.0, 44, 1.2, 0.92),
		front("Sam", 5.2, -14, 0.1, 40, 0.3, 0.88),
	},
	[10] = {
		shot(road(-78, -17, 23), road(-24, 0, 6), 48, 0.9),
		shot(road(9, -27, 5), road(-3, -7, 1.8), 48, 0.92),
		shot(road(82, 18, 62), road(-18, 0, 8), 52, 0.9),
	},
	[11] = {
		shot(world(396, 4, 58), world(505, 0, 18), 44, 0.9),
		shot(world(552, -24, 26), world(519, -4, -2), 56, 0.92),
		shot(head("Sam", -1.8, 0.4, 5), head("Sam", 0, -0.2, 0), 38, 0.9),
		shot(head("Sam", -3.6, 4.8, -7.5), TOWN, 54, 0.97),
		shot(world(TOP + 3, -4, 13), TOWN, 48, 0.86),
	},
	[12] = {
		shot(road(-33, -3.2, 3.4), road(-17, 0, 8.4), 50, 0.9),
		shot(road(-36, -2, 8), road(-17, 0, 9), 36, 0.84),
	},
	[13] = {
		shot(world(484, -34, 26), world(522, -9, 6), 54, 0.92),
		front("Dad", 5.4, 18, -0.5, 40, 0.3, 0.9),
	},
	[14] = {
		front("Juno", 5.4, -30, 0.5, 36, 0.8, 0.9),
		shot(world(527, -6.4, 3.2), world(514, -7.0, 1.8), 48, 0.92),
		shot(world(522, -7, 2.2), blk(0, 0.3, 0), 36, 0.84),
	},
	[15] = {
		shot(blk(4.4, 0.3, 5.4), blk(0, 0.9, 0), 38, 0.85),
		shot(road(-34, 3, 8), EYES, 38, 0.9),
		front("Juno", 4.8, -8, -0.4, 36, 0.2, 0.9),
	},
	[16] = {
		shot(road(-22.5, -9.5, 6.4), road(-14.2, -1.8, 4.8), 40, 0.92),
		shot(road(-82, 14, 42), road(-36, 0, 2), 50, 0.92),
		front("Sam", 6.0, 0, 0, 36, 0, 0.88),
	},
	[17] = {
		shot(function() return between(head("Sam"), head("Juno"))() + V(3.0, 9.5, 0) end, between(head("Sam"), head("Juno")), 44, 0.9),
		shot(world(529, 0, 2.2), blk(0, 2.2, 0), 46, 0.92), -- the tiny block under the whole stone
		shot(world(TOP - 80, 8, 75), function() return P.at(TOP - 80, 8, 75) + V3(0, -61, 200) end, 62, 1.0, 0),
	},
}
for i = 1, 17 do SPEC[i] = {beats = shots[i], nowait = true} end
-- the last shot rises instead of creeping in (it ends on the approved night still)
local last = shots[17][3]
local top = last[2][2]
last[1][2] = function() return top() + V(0, -16, 14) end
return SPEC
