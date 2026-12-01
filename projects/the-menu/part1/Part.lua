-- "The Menu" (41 lines, ~2:30). Birch Street set (MN.lua) + CLASSIC avatars (blocky Roblox, bold drawn faces).
-- Cast: Sam (narrator hero: yellow smiley shirt, orange aviator beanie), Juno (braids, navy denim), Leo (stripes, coupon), Mom (lavender cardigan),
-- Whip = Mr. Whip the ice cream man (white shirt, black vest, paper hat, a smile that never melts), Kid1-6 = the line of kids.
-- MOOD TRACK: bright calm (1-15) -> uneasy (16-23) -> scare (24-32) -> golden aftermath (33-35) -> calm Saturday (36) -> uneasy ending (37-41).
-- Street-local coordinates S(x, z): truck at (-2, -9) facing +z (window x -1, board x -8), kids queue at z 3..8, Sam's porch x 22 z 28..34.
local V3 = Vector3.new
local RS = game:GetService("ReplicatedStorage")
local MN = require(RS:WaitForChild("MN"))

local function S(x, z) return MN.R(x, z) end
local TRUCKC = S(-2, -9)
local WIN = S(-1, -6.6)          -- Mr. Whip stands inside the truck behind the serving window (K.place finds the truck floor)
local WINLOOK = S(-1, 30)
local PORCH = S(22, 30.4)
local GROUND = 1.4               -- height of a thing lying on the pavement (world y = pavement 0.9 + 0.5)

local function sunOff()
	local L = game:GetService("Lighting")
	local sky = L:FindFirstChildOfClass("Sky"); if sky then sky.CelestialBodiesShown = false end
	local sr = L:FindFirstChildOfClass("SunRaysEffect"); if sr then sr.Intensity = 0 end
	local at = L:FindFirstChildOfClass("Atmosphere"); if at then at.Glare = 0 end
end
local function hideNames()
	for _, m in ipairs(workspace.Cast:GetChildren()) do local h = m:FindFirstChildOfClass("Humanoid"); if h then h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end end
end

-- the queue of kids in front of the truck (Kid1..Kid6)
local Q = {{5, 5}, {9, 7}, {13, 5}, {16, 8}, {6, 10}, {11, 11}}   -- right of the truck window: the board (x -11..-4) and Whip (x -1) stay clear
local function kids(o, n, dz)
	for i = 1, n do local q = Q[i]; o.at["Kid" .. i] = {S(q[1], q[2] + (dz or 0)), TRUCKC} end
end

-- stage: o.at = {Name = {pos, look}}; o.t1 = false hides truck 1; o.t2 = true shows truck 2; o.board = {juno = "on"|"wet"|"off", whip = bool};
-- o.hold = {Name = "PropName"}
local function stageM(K, o)
	sunOff(); hideNames()
	for _, c in ipairs(workspace.FX:GetChildren()) do c:Destroy() end
	local names = {}
	for n in pairs(o.at) do names[#names + 1] = n end
	K.only(table.unpack(names))
	MN.reset()
	if o.t1 == false then MN.truck(1, false) end
	if o.t2 then MN.truck(2, true) end
	MN.board(o.board or {juno = "off", whip = false})
	for n, p in pairs(o.at) do
		if p.sit then K.sit(n, p[1], p[2]) else K.place(n, p[1], p[2]) end
	end
	for n, pn in pairs(o.hold or {}) do K.hold(n, pn) end
end

local function cue(K, S_, who, t, anim, face, pose)
	S_.at(math.max(0, t), function()
		if not K.actor(who) then return end
		if anim then K.anim(who, anim, 0.15) end
		if face then K.face(who, face, 0.25) end
		if pose then K.pose(who, pose ~= "none" and pose or nil, 0.3) end
	end)
end
local function walk(K, S_, t, who, to, speed) S_.at(t, function() task.spawn(K.walk, who, to, speed or 4) end) end
-- the kids in line sway gently side to side (the song has them)
local function sway(K, S_, t0, n, dur)
	for i = 1, n do
		local q = Q[i]
		for k = 0, math.floor(dur / 1.1) do
			S_.at(t0 + k * 1.1, function() if K.actor("Kid" .. i) then task.spawn(K.walk, "Kid" .. i, S(q[1] + (k % 2 == 0 and 1.1 or -1.1), q[2]), 1.4) end end)
		end
		cue(K, S_, "Kid" .. i, t0, nil, "sleepy", "stiff")
	end
end

-- camera helpers (beats are plain tables: they also run on the camera client)
local function X(t, extra) for k, v in pairs(extra or {}) do t[k] = v end return t end
local function close(a, e) return X({frame = "close", actor = a}, e) end
local function med(a, e) return X({frame = "medium", actor = a}, e) end
local function full(a, e) return X({frame = "full", actor = a}, e) end
local function wide(a, e) return X({frame = "wide", actor = a}, e) end
local function ext(a, e) return X({frame = "extreme", actor = a}, e) end
local function ins(focus, from, e) return X({frame = "insert", focus = focus, from = from, move = "push_in"}, e) end
local function insAt(pos, from, e) return X({frame = "insert", at = pos, from = from, move = "push_in"}, e) end
local function L(t, e) for k, v in pairs(e or {}) do t[k] = v end return t end
local CALM, UNEASY, SCARE, AFTER = {look = "calm"}, {look = "uneasy"}, {look = "scare"}, {look = "aftermath"}

local DOLLARS_FLOOR = S(-1.5, -1.5) + V3(0, GROUND, 0)

-- quoted speech: {who, seconds after the shot starts, duration, lip-sync clip} (studio/lips.py, made by projects/the-menu/quotes.py)
local TALK = {
	[9] = {{"Sam", 0.15, 1.88, "mn9_1"}},
	[13] = {{"Sam", 0.14, 2.61, "mn13_1"}},
	[14] = {{"Leo", 0.86, 1.84, "mn14_1"}},
	[18] = {{"Sam", 0.12, 1.28, "mn18_1"}},
	[19] = {{"Whip", 1.36, 0.84, "mn19_1"}},
	[21] = {{"Sam", 0.12, 0.36, "mn21_1"}},
	[22] = {{"Leo", 1.14, 0.51, "mn22_1"}, {"Whip", 2.94, 1.11, "mn22_2"}},
	[25] = {{"Whip", 1.36, 1.12, "mn25_1"}},
	[26] = {{"Sam", 1.49, 0.25, "mn26_1"}},
	[27] = {{"Juno", 0.61, 1.12, "mn27_1"}},
	[28] = {{"Whip", 0.08, 1.24, "mn28_1"}, {"Whip", 2.45, 1.51, "mn28_2"}},
	[29] = {{"Sam", 1.28, 0.45, "mn29_1"}},
	[33] = {{"Juno", 0.64, 0.60, "mn33_1"}, {"Sam", 1.24, 0.88, "mn33_2"}},
	[34] = {{"Leo", 0.62, 1.09, "mn34_1"}},
	[38] = {{"Mom", 0.08, 1.78, "mn38_1"}},
}

-- NOTE: `dist` is a MULTIPLIER of the framing distance (1 = the object fills ~55% of the frame), not studs. FM_* are hidden focus marks built in MN.lua.
local CAM = {
	[1] = {ins("FM_Board", V3(0.15, 0.1, 1), {dist = 1.15}), ins("FM_Cone", V3(0.2, -0.5, 1), {dist = 1.7}), med("Sam", {angle = "low"})},
	[2] = {wide("Sam", {angle = "high"}), full("Juno", {angle = "three_quarter", move = "track"}), med("Leo", {angle = "low"})},
	[3] = {ins("FM_Names", V3(0.1, 0.1, 1), {dist = 1.4}), med("Sam", {angle = "three_quarter"}), close("Sam", {angle = "eye_level"})},
	[4] = {med("Mom", {angle = "low"}), close("Mom", {angle = "eye_level"}), close("Mom", {angle = "three_quarter"})},
	[5] = {ins("FM_Board", V3(0.2, 0.15, 1), {dist = 1.25, move = "pull_out"}), close("Sam", {angle = "low"}), ins("FM_Names", V3(-0.15, 0, 1), {dist = 1.3})},
	[6] = {close("Whip", {angle = "eye_level"}), ext("Whip", {angle = "eye_level"}), ins("FM_Window", V3(0.1, 0.1, 1), {dist = 1.4})},
	[7] = {close("Juno", {angle = "three_quarter"}), med("Sam", {angle = "high"}), med("Juno", {angle = "low"})},
	[8] = {med("Sam", {angle = "high"}), close("Sam", {angle = "three_quarter"}), close("Sam", {angle = "low"})},
	[9] = {med("Sam", {angle = "three_quarter"}), close("Juno", {angle = "eye_level"}), med("Juno", {angle = "low"})},
	[10] = {close("Leo", {angle = "low"}), med("Leo", {angle = "three_quarter"}), full("Sam", {angle = "three_quarter"})},
	[11] = {full("Sam", {angle = "three_quarter", move = "track"}), wide("Leo", {angle = "high"}), ins("FM_Cone", V3(0.2, -0.4, 1), {dist = 1.9})},
	[12] = {ins("FM_Board", V3(0.15, 0.05, 1), {dist = 1.15, move = "tilt_up"}), ins("FM_Names", V3(0, 0, 1), {dist = 1.3}), med("Sam", {angle = "low"})},
	[13] = {ins("FM_Names", V3(-0.1, 0.1, 1), {dist = 1.1}), med("Sam", {angle = "three_quarter"}), ins("FM_Names", V3(0.2, 0, 1), {dist = 1.6})},
	[14] = {close("Leo", {angle = "three_quarter"}), med("Juno", {angle = "low"})},
	[15] = {close("Sam", {angle = "eye_level"}), ins("FM_Names", V3(0.1, 0.15, 1), {dist = 1.4}), med("Sam", {angle = "low"})},
	[16] = {ins("FM_JunoRow", V3(0.2, 0, 1), {dist = 1.2}), close("Sam", {angle = "low"})},
	[17] = {ins("FM_JunoRow", V3(0.1, 0, 1), {dist = 1.0}), close("Sam", {angle = "three_quarter"}), close("Juno", {angle = "eye_level"})},
	[18] = {close("Juno", {angle = "eye_level"}), med("Sam", {angle = "three_quarter"}), close("Juno", {angle = "low"})},
	[19] = {close("Whip", {angle = "eye_level"}), ins("FM_Window", V3(0.1, 0.1, 1), {dist = 1.2}), med("Juno", {angle = "high"})},
	[20] = {full("Juno", {angle = "three_quarter", move = "track"}), med("Juno", {angle = "low", move = "track"}), close("Juno", {angle = "eye_level"})},
	[21] = {med("Sam", {angle = "three_quarter", move = "track"}), wide("Sam", {angle = "high"}), close("Sam", {angle = "eye_level"})},
	[22] = {close("Leo", {angle = "eye_level"}), ins("FM_Window", V3(-0.1, 0.1, 1), {dist = 1.1}), close("Juno", {angle = "eye_level"})},
	[23] = {ins("FM_Board", V3(0.1, 0.1, 1), {dist = 1.2}), close("Sam", {angle = "low"}), ins("FM_Names", V3(-0.1, 0, 1), {dist = 1.3})},
	[24] = {wide("Sam", {angle = "high"}), ins("FM_JunoRow", V3(0.3, 0, 1), {dist = 1.4, move = "pull_out"})},
	[25] = {close("Whip", {angle = "eye_level"}), ins("FM_Window", V3(0.1, 0.1, 1), {dist = 1.2}), close("Whip", {angle = "eye_level"})},
	[26] = {close("Sam", {angle = "three_quarter"}), close("Juno", {angle = "eye_level"}), insAt(DOLLARS_FLOOR, V3(0, 0.9, 1), {dist = 1.4})},
	[27] = {close("Juno", {angle = "eye_level"}), med("Sam", {angle = "low"})},
	[28] = {close("Whip", {angle = "eye_level"}), ins("FM_Board", V3(-0.2, 0.1, 1), {dist = 1.4}), ins("FM_Window", V3(0.15, 0.1, 1), {dist = 1.0})},
	[29] = {med("Leo", {angle = "three_quarter"}), ins("FM_WhipRow", V3(0.2, 0.1, 1), {dist = 1.3}), close("Sam", {angle = "eye_level"})},
	[30] = {ins("FM_WhipRow", V3(0, 0.1, 1), {dist = 1.1, move = "push_in"}), close("Sam", {angle = "low"}), med("Sam", {angle = "three_quarter"})},
	[31] = {close("Whip", {angle = "eye_level"}), ins("FM_WhipRow", V3(-0.1, 0, 1), {dist = 1.3}), ins("FM_WhipFace", V3(0, 0.02, 1), {dist = 1.0})},
	[32] = {ins("FM_Window", V3(0, 0.1, 1), {dist = 1.1}), wide("Sam", {angle = "high"}), full("Sam", {angle = "three_quarter"})},
	[33] = {close("Juno", {angle = "eye_level"}), close("Sam", {angle = "three_quarter"}), med("Sam", {angle = "low"})},
	[34] = {close("Leo", {angle = "low"}), full("Sam", {angle = "three_quarter", move = "track"}), med("Juno", {angle = "high"})},
	[35] = {med("Mom", {angle = "low"}), close("Mom", {angle = "three_quarter"}), close("Mom", {angle = "eye_level"})},
	[36] = {wide("Sam", {angle = "high"}), med("Sam", {angle = "three_quarter"}), close("Sam", {angle = "low"})},
	[37] = {med("Mom", {angle = "low"}), close("Sam", {angle = "three_quarter"}), close("Mom", {angle = "eye_level"})},
	[38] = {close("Mom", {angle = "low"}), med("Mom", {angle = "eye_level"}), close("Sam", {angle = "three_quarter"})},
	[39] = {close("Sam", {angle = "eye_level"}), ext("Sam", {angle = "low"}), med("Sam", {angle = "high"})},
	[40] = {close("Mom", {angle = "three_quarter"}), ins("FM_Window", V3(0, 0.1, 1), {dist = 1.3}), ext("Mom", {angle = "low"})},
	[41] = {close("Sam", {angle = "eye_level"}), ext("Sam", {angle = "eye_level"})},
}

local SPEC = {
	SET_KEEP = {"Street"},

	---------------------------------------------------------------- 1 HOOK: the menu board, the cone, Sam's worried face
	[1] = L({beat = "hook",
		setup = function(K, S_) stageM(K, {at = {Sam = {S(5, 13), TRUCKC}, Whip = {WIN, WINLOOK}}}); K.face("Sam", "worried", 0); K.face("Whip", "smile", 0) end,
		run = function(K, S_) cue(K, S_, "Sam", 1.4, nil, "scared", "flinch") end,
		beats = CAM[1]}, CALM),

	---------------------------------------------------------------- 2-10 THE RULE, THE PRICE, MOM'S CHECK, WHIP, JUNO, THE GIFT, LEO
	[2] = L({
		setup = function(K, S_)
			stageM(K, {at = {Sam = {S(9, 11), S(-30, 11)}, Juno = {S(3, 11), S(-30, 11)}, Leo = {S(-4, 11), S(-30, 11)}}, t1 = false})
			K.face("Sam", "smile", 0); K.face("Juno", "laugh", 0); K.face("Leo", "grin", 0)
		end,
		run = function(K, S_) S_.at(0.1, function() MN.truck(1, true); MN.arrive(3.2) end); cue(K, S_, "Juno", 1.0, "haha"); cue(K, S_, "Leo", 2.0, "hello") end,
		beats = CAM[2]}, CALM),
	[3] = L({
		setup = function(K, S_)
			stageM(K, {at = {Sam = {S(6, 11), TRUCKC}, Juno = {S(1, 11), TRUCKC}, Whip = {WIN, WINLOOK}}})
			K.face("Sam", "neutral", 0); K.face("Juno", "smile", 0); K.face("Whip", "smile", 0)
		end,
		run = function(K, S_) cue(K, S_, "Sam", 1.6, nil, "awkward", "pockets") end,
		beats = CAM[3]}, CALM),
	[4] = L({
		setup = function(K, S_)
			stageM(K, {at = {Mom = {PORCH, S(22, 10)}, Sam = {S(22, 23.5), PORCH}}, t1 = false})
			K.face("Mom", "smile", 0); K.face("Sam", "neutral", 0)
		end,
		run = function(K, S_) cue(K, S_, "Mom", 0.4, nil, nil, "reach"); cue(K, S_, "Sam", 1.2, nil, "awkward", "pockets"); cue(K, S_, "Mom", 2.4, nil, "smile", "none") end,
		beats = CAM[4]}, CALM),
	[5] = L({
		setup = function(K, S_)
			local o = {at = {Sam = {S(4, 11), TRUCKC}, Juno = {S(8, 11), TRUCKC}, Whip = {WIN, WINLOOK}}, board = {juno = "off", whip = false}}; kids(o, 3, 2); stageM(K, o)
			K.face("Sam", "neutral", 0); K.face("Juno", "worried", 0); K.face("Whip", "smile", 0)
		end,
		run = function(K, S_) cue(K, S_, "Juno", 1.0, nil, "worried") end,
		beats = CAM[5]}, CALM),
	[6] = L({
		setup = function(K, S_)
			stageM(K, {at = {Whip = {WIN, WINLOOK}, Sam = {S(3, 12), TRUCKC}}})
			K.face("Whip", "smile", 0); K.face("Sam", "worried", 0); K.pose("Whip", "stiff", 0.1)
		end,
		run = function(K, S_) cue(K, S_, "Whip", 2.6, nil, "glee", "none") end,
		beats = CAM[6]}, CALM),
	[7] = L({
		setup = function(K, S_)
			stageM(K, {at = {Juno = {S(9, 11), S(2, 11)}, Sam = {S(2, 11), S(9, 11)}}, t1 = false})
			K.face("Juno", "laugh", 0); K.face("Sam", "smile", 0)
		end,
		run = function(K, S_) cue(K, S_, "Juno", 0.5, "haha", "laugh"); cue(K, S_, "Sam", 2.2, nil, "smile") end,
		beats = CAM[7]}, CALM),
	[8] = L({
		setup = function(K, S_)
			stageM(K, {at = {Sam = {S(4, 12), S(10, 12)}}, t1 = false})
			K.face("Sam", "smirk", 0); K.pose("Sam", "tie", 0.1)
			K.prop("Dollars", CFrame.new(S(6.6, 13) + V3(0, 1.5, 0)))
		end,
		run = function(K, S_) cue(K, S_, "Sam", 2.4, nil, "worried", "none") end,
		beats = CAM[8]}, CALM),
	[9] = L({
		setup = function(K, S_)
			stageM(K, {at = {Sam = {S(2, 11), S(8, 11)}, Juno = {S(8, 11), S(2, 11)}}, t1 = false})
			K.face("Sam", "smile", 0); K.face("Juno", "glee", 0)
		end,
		run = function(K, S_)
			cue(K, S_, "Sam", 0.2, nil, nil, "reach"); S_.at(1.0, function() K.hold("Juno", "Dollars") end)
			cue(K, S_, "Sam", 1.8, nil, nil, "none"); cue(K, S_, "Juno", 2.6, "haha", "laugh"); S_.at(3.4, function() K.drop("Juno") end)
		end,
		beats = CAM[9]}, CALM),
	[10] = L({
		setup = function(K, S_)
			stageM(K, {at = {Leo = {S(-4, 11), S(2, 11)}, Sam = {S(2, 11), S(-4, 11)}, Juno = {S(8, 11), S(2, 11)}}, hold = {Leo = "Coupon"}, t1 = false})
			K.face("Leo", "grin", 0); K.face("Sam", "smile", 0); K.face("Juno", "smile", 0)
		end,
		run = function(K, S_) cue(K, S_, "Leo", 0.5, "hello", "laugh"); cue(K, S_, "Leo", 2.2, "haha") end,
		beats = CAM[10]}, CALM),

	---------------------------------------------------------------- 11-15 THE TRUCK, THE BOARD, THE NAMES, THE GIFTS
	[11] = L({
		setup = function(K, S_)
			local o = {at = {Sam = {S(0, 28), TRUCKC}, Juno = {S(-5, 27), TRUCKC}, Leo = {S(5, 28), TRUCKC}}}; kids(o, 3, 22); stageM(K, o)
			K.face("Sam", "smile", 0); K.face("Juno", "laugh", 0); K.face("Leo", "grin", 0)
		end,
		run = function(K, S_)
			walk(K, S_, 0.2, "Sam", S(0, 9), 13); walk(K, S_, 0.25, "Juno", S(-5, 8), 13); walk(K, S_, 0.2, "Leo", S(5, 9), 13)
			for i = 1, 3 do local q = Q[i]; walk(K, S_, 0.3, "Kid" .. i, S(q[1], q[2] + 2), 12) end
		end,
		beats = CAM[11]}, CALM),
	[12] = L({
		setup = function(K, S_)
			local o = {at = {Sam = {S(2, 9), TRUCKC}, Juno = {S(8, 9), TRUCKC}, Leo = {S(13, 9), TRUCKC}}}; kids(o, 3, 4); stageM(K, o)
			K.face("Sam", "neutral", 0); K.face("Juno", "smile", 0); K.face("Leo", "smile", 0)
		end,
		run = function(K, S_) cue(K, S_, "Sam", 2.0, nil, "worried") end,
		beats = CAM[12]}, CALM),
	[13] = L({
		setup = function(K, S_)
			local o = {at = {Sam = {S(2, 9), TRUCKC}, Juno = {S(8, 9), TRUCKC}, Leo = {S(13, 9), TRUCKC}}}; kids(o, 3, 4); stageM(K, o)
			K.face("Sam", "worried", 0); K.face("Juno", "smile", 0); K.face("Leo", "smile", 0)
		end,
		run = function(K, S_) cue(K, S_, "Sam", 1.0, nil, "worried") end,
		beats = CAM[13]}, CALM),
	[14] = L({
		setup = function(K, S_)
			stageM(K, {at = {Leo = {S(3, 9), S(8, 9)}, Juno = {S(8, 9), S(3, 9)}, Sam = {S(13, 9), TRUCKC}}})
			K.face("Leo", "laugh", 0); K.face("Juno", "neutral", 0); K.face("Sam", "worried", 0)
		end,
		run = function(K, S_) cue(K, S_, "Leo", 0.2, "haha", "laugh"); cue(K, S_, "Juno", 1.6, nil, "worried") end,
		beats = CAM[14]}, CALM),
	[15] = L({
		setup = function(K, S_)
			stageM(K, {at = {Sam = {S(2, 9), TRUCKC}, Juno = {S(8, 9), TRUCKC}, Leo = {S(13, 9), TRUCKC}}})
			K.face("Sam", "worried", 0); K.face("Juno", "neutral", 0); K.face("Leo", "smile", 0)
		end,
		run = function(K, S_) cue(K, S_, "Sam", 0.4, nil, "grimace"); cue(K, S_, "Sam", 2.6, nil, "scared") end,
		beats = CAM[15]}, CALM),

	---------------------------------------------------------------- 16-23 THE WET STICKER, JUNO'S NAME, THE SONG PULLS HER IN
	[16] = L({
		setup = function(K, S_)
			stageM(K, {at = {Sam = {S(3, 7), TRUCKC}, Juno = {S(8, 7), TRUCKC}}, board = {juno = "off", whip = false}})
			K.face("Sam", "worried", 0); K.face("Juno", "smile", 0)
		end,
		run = function(K, S_) S_.at(S_.ev("wet"), function() MN.board({juno = "wet", whip = false}) end); cue(K, S_, "Sam", 1.2, nil, "shocked", "flinch") end,
		beats = CAM[16]}, UNEASY),
	[17] = L({
		setup = function(K, S_)
			stageM(K, {at = {Sam = {S(3, 7), TRUCKC}, Juno = {S(8, 7), TRUCKC}}, board = {juno = "wet", whip = false}})
			K.face("Sam", "scared", 0); K.face("Juno", "smile", 0)
		end,
		run = function(K, S_) cue(K, S_, "Juno", 1.8, nil, "uhoh") end,
		beats = CAM[17]}, UNEASY),
	[18] = L({
		setup = function(K, S_)
			stageM(K, {at = {Sam = {S(3, 7), S(8, 7)}, Juno = {S(8, 7), TRUCKC}}, board = {juno = "wet", whip = false}})
			K.face("Sam", "scared", 0); K.face("Juno", "laugh", 0)
		end,
		run = function(K, S_) cue(K, S_, "Sam", 0.3, "point2"); cue(K, S_, "Juno", 2.2, nil, "shocked", "flinch") end,
		beats = CAM[18]}, UNEASY),
	[19] = L({
		setup = function(K, S_)
			stageM(K, {at = {Whip = {S(-1, -6.0), WINLOOK}, Juno = {S(-1, 3.5), S(-1, -9)}}, board = {juno = "wet", whip = false}})
			K.face("Whip", "smile", 0); K.face("Juno", "shocked", 0); K.pose("Whip", "reach", 0.4)
		end,
		run = function(K, S_) cue(K, S_, "Whip", 0.2, nil, "glee") end,
		beats = CAM[19]}, UNEASY),
	[20] = L({
		setup = function(K, S_)
			stageM(K, {at = {Juno = {S(-1, 10), TRUCKC}, Sam = {S(4, 12), TRUCKC}, Whip = {S(-1, -6.0), WINLOOK}}, hold = {Juno = "Dollars"}, board = {juno = "wet", whip = false}})
			K.face("Juno", "sleepy", 0); K.face("Sam", "worried", 0); K.face("Whip", "smile", 0); K.pose("Whip", "reach", 0.1)
		end,
		run = function(K, S_) walk(K, S_, 0.4, "Juno", S(-1, 1.5), 3.2) end,
		beats = CAM[20]}, UNEASY),
	[21] = L({
		setup = function(K, S_)
			local o = {at = {Juno = {S(-1, 2), TRUCKC}, Sam = {S(3, 7), S(-1, 2)}, Whip = {S(-1, -6.0), WINLOOK}}, hold = {Juno = "Dollars"}, board = {juno = "wet", whip = false}}
			kids(o, 4, 3); stageM(K, o)
			K.face("Juno", "sleepy", 0); K.face("Sam", "scared", 0); K.face("Whip", "smile", 0)
		end,
		run = function(K, S_)
			walk(K, S_, 0.2, "Sam", S(-0.5, 1.5), 9); cue(K, S_, "Sam", 1.3, nil, nil, "pull"); sway(K, S_, 0.4, 4, 5)
		end,
		beats = CAM[21]}, UNEASY),
	[22] = L({
		setup = function(K, S_)
			stageM(K, {at = {Leo = {S(-5, 0), S(-1, -6)}, Whip = {S(-1, -6.0), WINLOOK}, Juno = {S(-1, -0.5), TRUCKC}, Sam = {S(1.5, 1.5), TRUCKC}}, hold = {Leo = "Coupon"}, board = {juno = "wet", whip = false}})
			K.face("Leo", "smile", 0); K.face("Whip", "smile", 0); K.face("Juno", "sleepy", 0); K.face("Sam", "scared", 0); K.pose("Whip", "reach", 0.1)
		end,
		run = function(K, S_) cue(K, S_, "Leo", 0.3, "point2"); S_.at(S_.ev("twitch"), function() K.face("Whip", "glee", 0.1) end); cue(K, S_, "Whip", S_.ev("twitch") + 0.6, nil, "smile") end,
		beats = CAM[22]}, UNEASY),
	[23] = L({
		setup = function(K, S_)
			stageM(K, {at = {Sam = {S(-2, 1.5), TRUCKC}, Leo = {S(6, 3), S(-1, -6)}}, board = {juno = "wet", whip = false}})
			K.face("Sam", "stare", 0); K.face("Leo", "worried", 0)
		end,
		run = function(K, S_) cue(K, S_, "Sam", 1.4, nil, "suspicious"); cue(K, S_, "Sam", 2.6, nil, "glee") end,
		beats = CAM[23]}, UNEASY),

	---------------------------------------------------------------- 24-32 THE STICKERS COME OFF, THE TRADE, THE TRUCK DRIVES AWAY
	[24] = L({
		setup = function(K, S_)
			stageM(K, {at = {Sam = {S(2, 6), TRUCKC}, Juno = {S(-1, -0.5), TRUCKC}, Whip = {S(-1, -6.0), WINLOOK}}, hold = {Juno = "Dollars"}, board = {juno = "wet", whip = false}})
			K.face("Sam", "angry", 0); K.face("Juno", "sleepy", 0); K.face("Whip", "smile", 0)
		end,
		run = function(K, S_)
			walk(K, S_, 0.1, "Sam", S(-8, -2.4), 13)
			S_.at(S_.ev("rip"), function() MN.board({juno = "off", whip = false}) end)
		end,
		beats = CAM[24]}, SCARE),
	[25] = L({
		setup = function(K, S_)
			stageM(K, {at = {Whip = {S(-1, -6.0), WINLOOK}, Sam = {S(-8, -2.4), S(-8, -4.4)}}, board = {juno = "off", whip = false}})
			K.face("Whip", "smile", 0); K.face("Sam", "scared", 0); K.pose("Whip", "reach", 0.1)
		end,
		run = function(K, S_) cue(K, S_, "Whip", 0.2, nil, "stare"); cue(K, S_, "Whip", 1.2, nil, "angry") end,
		beats = CAM[25]}, SCARE),
	[26] = L({
		setup = function(K, S_)
			stageM(K, {at = {Juno = {S(-1.5, -1.0), TRUCKC}, Sam = {S(3, 1), S(-1.5, -1)}}, hold = {Juno = "Dollars"}, board = {juno = "off", whip = false}})
			K.face("Juno", "sleepy", 0); K.face("Sam", "scared", 0)
		end,
		run = function(K, S_)
			cue(K, S_, "Sam", 0.2, "louder", "shocked")
			S_.at(S_.ev("drop"), function() K.drop("Juno"); K.prop("Dollars", CFrame.new(DOLLARS_FLOOR)) end)
			cue(K, S_, "Juno", S_.ev("drop") + 0.3, nil, "uhoh")
		end,
		beats = CAM[26]}, SCARE),
	[27] = L({
		setup = function(K, S_)
			stageM(K, {at = {Juno = {S(-1.5, -1.0), TRUCKC}, Sam = {S(3, 1), S(-1.5, -1)}}, board = {juno = "off", whip = false}})
			K.face("Juno", "uhoh", 0); K.face("Sam", "worried", 0)
			K.prop("Dollars", CFrame.new(DOLLARS_FLOOR))
		end,
		run = function(K, S_) cue(K, S_, "Juno", 0.1, "confused", "worried"); cue(K, S_, "Sam", 1.4, nil, "uhoh") end,
		beats = CAM[27]}, SCARE),
	[28] = L({
		setup = function(K, S_)
			stageM(K, {at = {Whip = {S(-1, -6.0), WINLOOK}}, board = {juno = "off", whip = false}})
			K.face("Whip", "stare", 0); K.pose("Whip", "reach", 0.1)
		end,
		run = function(K, S_) cue(K, S_, "Whip", 1.6, nil, "creepy") end,
		beats = CAM[28]}, SCARE),
	[29] = L({
		setup = function(K, S_)
			stageM(K, {at = {Leo = {S(2, 3), S(-8, -2)}, Sam = {S(-8, -2.4), S(-8, -4.4)}}, hold = {Leo = "Pen"}, board = {juno = "off", whip = false}})
			K.face("Leo", "worried", 0); K.face("Sam", "scared", 0)
		end,
		run = function(K, S_)
			cue(K, S_, "Sam", 0.1, "beckon", "shocked")
			S_.at(S_.ev("throw"), function() K.drop("Leo"); K.hold("Sam", "Pen") end)
		end,
		beats = CAM[29]}, SCARE),
	[30] = L({
		setup = function(K, S_)
			stageM(K, {at = {Sam = {S(-8, -2.4), S(-8, -4.4)}}, hold = {Sam = "Pen"}, board = {juno = "off", whip = false}})
			K.face("Sam", "angry", 0)
		end,
		run = function(K, S_) cue(K, S_, "Sam", 0.4, nil, "stare", "reach"); S_.at(S_.ev("slap"), function() MN.board({juno = "off", whip = true}) end) end,
		beats = CAM[30]}, SCARE),
	[31] = L({
		setup = function(K, S_)
			stageM(K, {at = {Whip = {S(-1, -6.0), WINLOOK}, Sam = {S(-8, -2.4), S(-1, -6)}}, board = {juno = "off", whip = true}})
			K.face("Whip", "smile", 0); K.face("Sam", "scared", 0); K.pose("Whip", "reach", 0.1)
		end,
		run = function(K, S_) cue(K, S_, "Whip", 0.2, nil, "stare"); S_.at(S_.ev("melt"), function() K.face("Whip", "creepy", 0.6) end) end,
		beats = CAM[31]}, SCARE),
	[32] = L({
		setup = function(K, S_)
			stageM(K, {at = {Whip = {S(-1, -6.0), WINLOOK}, Sam = {S(2, 5), TRUCKC}, Juno = {S(-3, 5), TRUCKC}}, board = {juno = "off", whip = true}})
			K.face("Whip", "creepy", 0); K.face("Sam", "scared", 0); K.face("Juno", "worried", 0); K.pose("Whip", "reach", 0.1)
		end,
		run = function(K, S_)
			S_.at(S_.ev("slam"), function() K.offstage("Whip"); MN.rock(1.6, 0.5) end)
			S_.at(S_.ev("drive"), function() MN.drive(3.4, 120) end)
			cue(K, S_, "Sam", 1.0, nil, "shocked", "flinch")
		end,
		beats = CAM[32]}, SCARE),

	---------------------------------------------------------------- 33-35 RELIEF: THE HUG, THE VANILLA, MONDAY (SAFE)
	[33] = L({
		setup = function(K, S_)
			stageM(K, {at = {Juno = {S(-1.5, 6), S(2.5, 6)}, Sam = {S(2.5, 6), S(-1.5, 6)}}, t1 = false})
			K.face("Juno", "glee", 0); K.face("Sam", "worried", 0)
		end,
		run = function(K, S_) cue(K, S_, "Juno", 0.2, nil, nil, "reach"); cue(K, S_, "Sam", 1.0, nil, nil, "reach"); cue(K, S_, "Sam", 2.6, nil, "sad", "none") end,
		beats = CAM[33]}, AFTER),
	[34] = L({
		setup = function(K, S_)
			stageM(K, {at = {Leo = {S(-6, 8), S(4, 8)}, Juno = {S(-1, 8), S(4, 8)}, Sam = {S(4, 8), S(-6, 8)}}, hold = {Leo = "Vanilla", Juno = "Vanilla", Sam = "Vanilla"}, t1 = false})
			K.face("Leo", "smile", 0); K.face("Juno", "smile", 0); K.face("Sam", "smile", 0)
		end,
		run = function(K, S_) cue(K, S_, "Leo", 0.3, "shrug", "worried"); walk(K, S_, 1.8, "Leo", S(18, 8), 3.5); walk(K, S_, 1.9, "Juno", S(13, 8.5), 3.5); walk(K, S_, 2.0, "Sam", S(9, 8), 3.5) end,
		beats = CAM[34]}, AFTER),
	[35] = L({
		setup = function(K, S_)
			stageM(K, {at = {Mom = {PORCH, S(22, 10)}, Sam = {S(22, 23.5), PORCH}}, t1 = false})
			K.face("Mom", "smile", 0); K.face("Sam", "neutral", 0)
		end,
		run = function(K, S_) cue(K, S_, "Mom", 0.3, nil, nil, "reach"); cue(K, S_, "Sam", 0.8, nil, "awkward", "pockets"); cue(K, S_, "Mom", 2.0, nil, "smile", "none"); cue(K, S_, "Sam", 2.4, nil, "smile", "none") end,
		beats = CAM[35]}, CALM),

	---------------------------------------------------------------- 36-41 THE NEW TRUCK, MOM'S TWO DOLLARS, THE SMILE, THE QUESTION
	[36] = L({
		setup = function(K, S_)
			stageM(K, {at = {Sam = {S(14, 16), TRUCKC}, Mom = {PORCH, S(14, 16)}}, t1 = false, t2 = true})
			MN.truck(2, false)
			K.face("Sam", "smile", 0); K.face("Mom", "smile", 0)
		end,
		run = function(K, S_)
			S_.at(0.3, function() MN.truck(2, true); MN.arrive(3.0, 2) end)
			S_.at(3.0, function() K.place("Whip", WIN, WINLOOK); K.face("Whip", "smile", 0) end)
			cue(K, S_, "Sam", 3.3, nil, "worried")
		end,
		beats = CAM[36]}, CALM),
	[37] = L({
		setup = function(K, S_)
			stageM(K, {at = {Sam = {S(14, 16), TRUCKC}, Mom = {S(14, 21), S(14, 16)}, Whip = {WIN, WINLOOK}}, t1 = false, t2 = true})
			K.face("Sam", "worried", 0); K.face("Mom", "smile", 0); K.face("Whip", "smile", 0)
		end,
		run = function(K, S_) cue(K, S_, "Mom", 0.4, nil, nil, "reach"); cue(K, S_, "Sam", 1.2, nil, "uhoh", "pockets"); cue(K, S_, "Mom", 3.0, nil, "smile", "none") end,
		beats = CAM[37]}, UNEASY),
	[38] = L({
		setup = function(K, S_)
			stageM(K, {at = {Mom = {S(14, 21), S(14, 16)}, Sam = {S(14, 16), TRUCKC}}, t1 = false, t2 = true})
			K.face("Mom", "smile", 0); K.face("Sam", "worried", 0)
		end,
		run = function(K, S_) cue(K, S_, "Mom", 0.2, "beckon", "smile"); cue(K, S_, "Sam", 1.0, nil, "scared") end,
		beats = CAM[38]}, UNEASY),
	[39] = L({
		setup = function(K, S_)
			stageM(K, {at = {Sam = {S(14, 16), S(14, 21)}, Mom = {S(14, 21), S(14, 16)}}, t1 = false, t2 = true})
			K.face("Sam", "scared", 0); K.face("Mom", "smile", 0)
		end,
		run = function(K, S_) cue(K, S_, "Sam", 0.3, nil, "shocked", "stiff") end,
		beats = CAM[39]}, UNEASY),
	[40] = L({beat = "twist",
		setup = function(K, S_)
			stageM(K, {at = {Mom = {S(14, 21), S(14, 16)}, Sam = {S(14, 16), S(14, 21)}, Whip = {WIN, WINLOOK}}, t1 = false, t2 = true})
			K.face("Mom", "smile", 0); K.face("Sam", "scared", 0); K.face("Whip", "smile", 0)
		end,
		run = function(K, S_) cue(K, S_, "Mom", 1.2, nil, "glee", "stiff"); cue(K, S_, "Sam", 0.8, nil, "shocked", "flinch") end,
		beats = CAM[40]}, UNEASY),
	[41] = L({
		setup = function(K, S_)
			stageM(K, {at = {Sam = {S(14, 16), S(14, 5)}}, t1 = false, t2 = true})
			K.face("Sam", "scared", 0); K.pose("Sam", "pockets", 0.2)
		end,
		run = function(K, S_) cue(K, S_, "Sam", 1.4, nil, "uhoh") end,
		beats = CAM[41]}, UNEASY),
}

-- every quoted line: the speaker's mouth follows the voice (lip-sync clip made from the narration)
for line, quotes in pairs(TALK) do
	local spec = SPEC[line]
	local run0 = spec.run
	spec.run = function(K, S_)
		for _, q in ipairs(quotes) do
			S_.at(q[2], function() if K.actor(q[1]) then K.talk(q[1], q[3], q[4]) end end)
		end
		if run0 then run0(K, S_) end
	end
end
return SPEC
