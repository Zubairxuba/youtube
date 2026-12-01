-- "The Lemonade Stand" (42 lines, ~2:30). Birch Street (MN.lua) + the lemonade stand and its clothesline of memory photos (LM.lua). CLASSIC avatars.
-- Cast: Sam (narrator, yellow smiley shirt + orange aviator beanie), Juno (braids, navy denim), Leo (stripes), Zest = Ms. Zest (yellow apron, straw hat),
-- Kid1-3 = queue. Ms. Zest stands OUTSIDE at the right end of the table (open air: an actor inside a frame fails the camera) and is filmed ALONE in her
-- close-ups (a second actor in the frame can flip the 180-degree side and put the camera inside the set).
-- MOOD TRACK: bright calm (1-6) -> uneasy (7-34) -> golden aftermath (35-39) -> uneasy ending (40-42).
-- Street-local coordinates S(x, z): table x 6..18 z -7, Ms. Zest at (19.6, -5.2), clothesline z -11 (two wires x 4.6..21.4), customers at z -1..6.
local V3 = Vector3.new
local RS = game:GetService("ReplicatedStorage")
local MN = require(RS:WaitForChild("MN"))
local LM = require(RS:WaitForChild("LM"))

local function S(x, z) return MN.R(x, z) end
local STAND = S(12, -7)
local ZPOS, ZLOOK = S(19.6, -5.2), S(19.6, 30)

local function sunOff()
	local L = game:GetService("Lighting")
	local sky = L:FindFirstChildOfClass("Sky"); if sky then sky.CelestialBodiesShown = false end
	local sr = L:FindFirstChildOfClass("SunRaysEffect"); if sr then sr.Intensity = 0 end
	local at = L:FindFirstChildOfClass("Atmosphere"); if at then at.Glare = 0 end
end
local function hideNames()
	for _, m in ipairs(workspace.Cast:GetChildren()) do local h = m:FindFirstChildOfClass("Humanoid"); if h then h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end end
end

-- o.at = {Name = {pos, look}}; o.photos = number of photos hanging (default 33); o.newest = show the boy-with-the-red-shovel photo; o.hold = {Name = "Prop"}
local function stageL(K, o)
	sunOff(); hideNames()
	for _, c in ipairs(workspace.FX:GetChildren()) do c:Destroy() end
	local names = {}
	for n in pairs(o.at) do names[#names + 1] = n end
	K.only(table.unpack(names))
	LM.reset(); LM.photos(o.photos or 33, o.newest)
	for n, p in pairs(o.at) do K.place(n, p[1], p[2]) end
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
local function pin(S_, t, i) S_.at(t, function() LM.pin(i) end) end

-- camera helpers
local function X(t, extra) for k, v in pairs(extra or {}) do t[k] = v end return t end
local function close(a, e) return X({frame = "close", actor = a}, e) end
local function med(a, e) return X({frame = "medium", actor = a}, e) end
local function full(a, e) return X({frame = "full", actor = a}, e) end
local function wide(a, e) return X({frame = "wide", actor = a}, e) end
local function ext(a, e) return X({frame = "extreme", actor = a}, e) end
local function ins(focus, from, e) return X({frame = "insert", focus = focus, from = from, move = "push_in"}, e) end
local function L(t, e) for k, v in pairs(e or {}) do t[k] = v end return t end
local CALM, UNEASY, AFTER = {look = "calm"}, {look = "uneasy"}, {look = "aftermath"}

local function pinned(prop)   -- a static prop must be anchored or it falls through the world (parts have no collision)
	if prop then for _, d in ipairs(prop:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true end end end
	return prop
end
local BRACELET = S(0, 4) + V3(0, 6.2, 0)     -- (the lettered bracelet shown big for the close-up insert)     -- the lettered bracelet shown big for the close-up insert

local TALK = {
	[10] = {{"Juno", 0.07, 1.38, "lz10_1"}},
	[11] = {{"Sam", 0.06, 1.89, "lz11_1"}},
	[13] = {{"Zest", 0.10, 0.56, "lz13_1"}, {"Zest", 1.19, 1.53, "lz13_2"}},
	[15] = {{"Juno", 0.92, 0.32, "lz15_1"}, {"Juno", 1.72, 0.52, "lz15_2"}},
	[19] = {{"Juno", 2.20, 0.93, "lz19_1"}},
	[21] = {{"Juno", 0.10, 0.66, "lz21_1"}},
	[23] = {{"Sam", 1.24, 0.64, "lz23_1"}},
	[24] = {{"Zest", 1.16, 0.95, "lz24_1"}},
	[26] = {{"Zest", 0.08, 2.29, "lz26_1"}},
	[28] = {{"Sam", 0.05, 0.48, "lz28_1"}},
	[30] = {{"Zest", 1.15, 1.07, "lz30_1"}},
	[33] = {{"Juno", 1.14, 0.42, "lz33_1"}},
	[34] = {{"Juno", 0.05, 2.34, "lz34_1"}},
	[35] = {{"Sam", 2.23, 0.25, "lz35_1"}, {"Sam", 2.70, 0.37, "lz35_2"}, {"Juno", 3.07, 0.33, "lz35_3"}, {"Juno", 3.85, 2.28, "lz35_4"}},
}

-- NOTE: `dist` is a MULTIPLIER of the framing distance (1 = the object fills ~55% of the frame), not studs. FM_* are hidden focus marks (MN.lua, LM.lua).
local CAM = {
	[1] = {ins("FM_Sign", V3(0.1, 0.35, 1), {dist = 1.15}), ins("FM_Line", V3(0.15, 0.05, 1), {dist = 1.1, move = "pull_out"}), med("Sam", {angle = "low"})},
	[2] = {wide("Sam", {angle = "high"}), ins("FM_Sign", V3(-0.1, 0.4, 1), {dist = 1.3}), close("Sam", {angle = "eye_level"})},
	[3] = {ins("FM_Cups", V3(0.1, 0.2, 1), {dist = 1.2}), close("Leo", {angle = "three_quarter"}), med("Sam", {angle = "eye_level"})},
	[4] = {close("Leo", {angle = "low"}), med("Leo", {angle = "three_quarter"}), close("Sam", {angle = "eye_level"})},
	[5] = {close("Zest", {angle = "eye_level"}), ins("FM_Sign", V3(0.1, 0.35, 1), {dist = 1.4}), close("Zest", {angle = "three_quarter"})},
	[6] = {ins("FM_Line", V3(0.1, 0, 1), {dist = 1.2}), ins("FM_Line", V3(-0.15, 0.05, 1), {dist = 1.6, move = "pull_out"}), ins("FM_Cups", V3(0.1, 0.25, 1), {dist = 1.3})},
	[7] = {close("Juno", {angle = "three_quarter"}), med("Sam", {angle = "high"}), med("Juno", {angle = "low"})},
	[8] = {close("Juno", {angle = "eye_level"}), med("Juno", {angle = "low"}), close("Juno", {angle = "three_quarter"})},
	[9] = {med("Juno", {angle = "low"}), wide("Juno", {angle = "high"}), close("Juno", {angle = "eye_level"})},
	[10] = {close("Juno", {angle = "eye_level"}), med("Juno", {angle = "three_quarter"})},
	[11] = {close("Sam", {angle = "eye_level"}), med("Sam", {angle = "low"}), close("Sam", {angle = "three_quarter"})},
	[12] = {med("Juno", {angle = "three_quarter"}), close("Zest", {angle = "eye_level"}), ins("FM_Cups", V3(0.15, 0.2, 1), {dist = 1.3})},
	[13] = {close("Zest", {angle = "eye_level"}), ins("FM_Cups", V3(-0.1, 0.25, 1), {dist = 1.1}), close("Juno", {angle = "eye_level"})},
	[14] = {close("Juno", {angle = "eye_level"}), ins("FM_Pin", V3(0.1, 0, 1), {dist = 1.3}), med("Juno", {angle = "low"})},
	[15] = {ext("Juno", {angle = "eye_level"}), med("Juno", {angle = "three_quarter"})},
	[16] = {ins("FM_Pin", V3(0.1, 0, 1), {dist = 1.4}), close("Juno", {angle = "three_quarter"}), ins("FM_Line", V3(0.15, 0, 1), {dist = 1.5})},
	[17] = {ins("FM_Line", V3(-0.1, 0, 1), {dist = 1.2}), close("Juno", {angle = "eye_level"}), med("Juno", {angle = "low"})},
	[18] = {close("Juno", {angle = "eye_level"}), close("Sam", {angle = "three_quarter"}), med("Juno", {angle = "high"})},
	[19] = {close("Juno", {angle = "three_quarter"}), close("Sam", {angle = "eye_level"}), close("Juno", {angle = "eye_level"})},
	[20] = {close("Sam", {angle = "eye_level"}), ins("Bracelet", V3(0, 0.05, 1), {dist = 1.6}), close("Juno", {angle = "eye_level"})},
	[21] = {close("Juno", {angle = "eye_level"}), med("Sam", {angle = "three_quarter"})},
	[22] = {close("Sam", {angle = "eye_level"}), ext("Sam", {angle = "low"}), med("Sam", {angle = "high"})},
	[23] = {full("Sam", {angle = "three_quarter", move = "track"}), close("Sam", {angle = "eye_level"})},
	[24] = {close("Zest", {angle = "eye_level"}), ins("FM_Cups", V3(0.1, 0.25, 1), {dist = 1.2}), close("Zest", {angle = "three_quarter"})},
	[25] = {ins("FM_Sandbox", V3(0.1, 0, 1), {dist = 1.3}), close("Zest", {angle = "eye_level"}), ins("FM_Line", V3(0.1, 0, 1), {dist = 1.3})},
	[26] = {close("Zest", {angle = "eye_level"}), close("Sam", {angle = "eye_level"}), ins("FM_Cups", V3(0.1, 0.25, 1), {dist = 1.3})},
	[27] = {close("Sam", {angle = "eye_level"}), ins("Bracelet", V3(0, 0.05, 1), {dist = 1.6}), close("Sam", {angle = "low"})},
	[28] = {close("Sam", {angle = "eye_level"}), close("Zest", {angle = "eye_level"}), ins("FM_Line", V3(0.1, 0, 1), {dist = 1.4})},
	[29] = {ins("FM_Pin", V3(0.1, 0, 1), {dist = 1.3}), close("Sam", {angle = "eye_level"}), ins("FM_Line", V3(0.1, 0, 1), {dist = 1.3})},
	[30] = {close("Zest", {angle = "eye_level"}), ins("FM_Cups", V3(0.1, 0.2, 1), {dist = 1.1}), close("Sam", {angle = "eye_level"})},
	[31] = {full("Sam", {angle = "three_quarter", move = "track"}), close("Sam", {angle = "low"}), med("Sam", {angle = "eye_level"})},
	[32] = {close("Juno", {angle = "eye_level"}), med("Juno", {angle = "three_quarter"}), close("Sam", {angle = "eye_level"})},
	[33] = {close("Juno", {angle = "eye_level"}), ext("Juno", {angle = "eye_level"}), med("Juno", {angle = "low"})},
	[34] = {close("Juno", {angle = "eye_level"}), close("Sam", {angle = "three_quarter"}), close("Juno", {angle = "low"})},
	[35] = {close("Juno", {angle = "eye_level"}), close("Sam", {angle = "three_quarter"}), med("Juno", {angle = "high"})},
	[36] = {close("Sam", {angle = "eye_level"}), ext("Sam", {angle = "low"}), med("Sam", {angle = "three_quarter"})},
	[37] = {close("Juno", {angle = "three_quarter"}), med("Juno", {angle = "low"})},
	[38] = {ins("FM_Cups", V3(0.1, 0.2, 1), {dist = 1.3}), close("Zest", {angle = "eye_level"}), ins("FM_Line", V3(0.1, 0, 1), {dist = 1.4})},
	[39] = {close("Zest", {angle = "eye_level"}), ins("FM_Cups", V3(-0.1, 0.2, 1), {dist = 1.2}), ins("FM_Line", V3(0.1, 0, 1), {dist = 1.4})},
	[40] = {ins("FM_Line", V3(0.1, 0, 1), {dist = 1.2}), ins("FM_Newest", V3(0.05, 0, 1), {dist = 1.4}), close("Sam", {angle = "eye_level"})},
	[41] = {close("Sam", {angle = "low"}), ins("FM_Newest", V3(-0.05, 0, 1), {dist = 1.0}), ext("Sam", {angle = "eye_level"})},
	[42] = {close("Sam", {angle = "eye_level"}), ext("Sam", {angle = "eye_level"})},
}

local SPEC = {
	SET_KEEP = {"Street"},

	---------------------------------------------------------------- 1-6 THE RULE, THE STAND, THE LEMONADE, LEO, MS. ZEST, THE CLOTHESLINE
	[1] = L({beat = "hook",
		setup = function(K, S_) stageL(K, {at = {Sam = {S(8, 3), STAND}, Zest = {ZPOS, ZLOOK}}}); K.face("Sam", "worried", 0); K.face("Zest", "smile", 0) end,
		run = function(K, S_) cue(K, S_, "Sam", 1.4, nil, "scared", "flinch") end,
		beats = CAM[1]}, CALM),
	[2] = L({
		setup = function(K, S_) stageL(K, {at = {Sam = {S(9, 3), STAND}, Zest = {ZPOS, ZLOOK}}}); K.face("Sam", "neutral", 0); K.face("Zest", "smile", 0) end,
		run = function(K, S_) cue(K, S_, "Sam", 1.2, nil, "worried"); cue(K, S_, "Zest", 0.5, "hello") end,
		beats = CAM[2]}, CALM),
	[3] = L({
		setup = function(K, S_)
			stageL(K, {at = {Sam = {S(8, 3), S(12, 3)}, Leo = {S(12, 2.5), STAND}}, hold = {Leo = "Cup"}}); K.face("Sam", "worried", 0); K.face("Leo", "glee", 0)
		end,
		run = function(K, S_) cue(K, S_, "Leo", 0.4, "happy", "glee"); cue(K, S_, "Sam", 2.4, nil, "suspicious") end,
		beats = CAM[3]}, CALM),
	[4] = L({
		setup = function(K, S_)
			stageL(K, {at = {Leo = {S(12, 2.5), STAND}, Sam = {S(7, 3), S(12, 2.5)}}, hold = {Leo = "Cup"}}); K.face("Leo", "smile", 0); K.face("Sam", "worried", 0)
		end,
		run = function(K, S_) cue(K, S_, "Leo", 0.3, "confused", "awkward"); cue(K, S_, "Leo", 2.0, "shrug", "uhoh") end,
		beats = CAM[4]}, CALM),
	[5] = L({
		setup = function(K, S_) stageL(K, {at = {Zest = {ZPOS, ZLOOK}}}); K.face("Zest", "smile", 0) end,
		run = function(K, S_) cue(K, S_, "Zest", 0.3, "curtsy", "smile") end,
		beats = CAM[5]}, CALM),
	[6] = L({
		setup = function(K, S_) stageL(K, {at = {Zest = {ZPOS, ZLOOK}}}); K.face("Zest", "smile", 0) end,
		run = function(K, S_) cue(K, S_, "Zest", 1.5, "beckon", "smile") end,
		beats = CAM[6]}, CALM),

	---------------------------------------------------------------- 7-11 JUNO AND BISCUIT, THE FENCE, "I JUST WANT IT TO STOP HURTING"
	[7] = L({
		setup = function(K, S_)
			stageL(K, {at = {Juno = {S(7, 4), S(1, 4)}, Sam = {S(1, 4), S(7, 4)}}}); K.face("Juno", "laugh", 0); K.face("Sam", "smile", 0)
		end,
		run = function(K, S_) cue(K, S_, "Juno", 0.3, "happy", "glee"); cue(K, S_, "Sam", 1.5, nil, "smile") end,
		beats = CAM[7]}, CALM),
	[8] = L({
		setup = function(K, S_) stageL(K, {at = {Juno = {S(6, 4), S(0, 20)}}}); K.face("Juno", "sad", 0) end,
		run = function(K, S_) cue(K, S_, "Juno", 0.3, "sad", "cry") end,
		beats = CAM[8]}, CALM),
	[9] = L({
		setup = function(K, S_) stageL(K, {at = {Juno = {S(3, -16), STAND}}}); K.face("Juno", "sad", 0) end,
		run = function(K, S_) cue(K, S_, "Juno", 0.3, "sad", "sad"); cue(K, S_, "Juno", 2.6, nil, "stare") end,
		beats = CAM[9]}, CALM),
	[10] = L({
		setup = function(K, S_)
			stageL(K, {at = {Juno = {S(6, 4), S(0, 4)}, Sam = {S(0, 4), S(6, 4)}}}); K.face("Juno", "sad", 0); K.face("Sam", "worried", 0)
		end,
		run = function(K, S_) cue(K, S_, "Juno", 0.2, "sad", "cry") end,
		beats = CAM[10]}, CALM),
	[11] = L({
		setup = function(K, S_)
			stageL(K, {at = {Juno = {S(6, 4), S(0, 4)}, Sam = {S(0, 4), S(6, 4)}}}); K.face("Juno", "sad", 0); K.face("Sam", "worried", 0)
		end,
		run = function(K, S_) cue(K, S_, "Sam", 0.1, "point2", "worried"); cue(K, S_, "Sam", 1.8, nil, "scared", "pockets") end,
		beats = CAM[11]}, CALM),

	---------------------------------------------------------------- 12-18 THE FIRST CUP, THE PHOTOS GO UP, JUNO FORGETS
	[12] = L({
		setup = function(K, S_)
			stageL(K, {at = {Juno = {S(15, -1.5), S(19.6, -5.2)}, Zest = {ZPOS, S(15, -1.5)}}}); K.face("Juno", "sad", 0); K.face("Zest", "smile", 0)
		end,
		run = function(K, S_) cue(K, S_, "Juno", 0.4, "sad", "worried"); cue(K, S_, "Zest", 1.0, "beckon", "smile") end,
		beats = CAM[12]}, CALM),
	[13] = L({
		setup = function(K, S_)
			stageL(K, {at = {Zest = {ZPOS, S(15, -1.5)}, Juno = {S(15, -1.5), ZPOS}}, hold = {Zest = "Cup"}}); K.face("Zest", "smile", 0); K.face("Juno", "sad", 0)
		end,
		run = function(K, S_) cue(K, S_, "Zest", 0.3, nil, nil, "reach") end,
		beats = CAM[13]}, CALM),
	[14] = L({
		setup = function(K, S_)
			stageL(K, {at = {Juno = {S(15, -1.5), ZPOS}}, hold = {Juno = "Cup"}}); K.face("Juno", "sad", 0)
		end,
		run = function(K, S_)
			cue(K, S_, "Juno", 0.3, nil, nil, "holdup"); cue(K, S_, "Juno", 1.1, nil, "neutral", "none"); pin(S_, S_.ev("photo_a"), 34)
		end,
		beats = CAM[14]}, CALM),
	[15] = L({
		setup = function(K, S_) stageL(K, {at = {Juno = {S(15, -1.5), ZPOS}}, photos = 34}); K.face("Juno", "neutral", 0) end,
		run = function(K, S_) cue(K, S_, "Juno", 0.4, nil, "smile"); cue(K, S_, "Juno", 2.0, "happy", "glee") end,
		beats = CAM[15]}, CALM),
	[16] = L({
		setup = function(K, S_) stageL(K, {at = {Juno = {S(15, -1.5), ZPOS}}, photos = 34}); K.face("Juno", "smile", 0) end,
		run = function(K, S_) pin(S_, S_.ev("two"), 35); pin(S_, S_.ev("three"), 36); pin(S_, S_.ev("four"), 37); cue(K, S_, "Juno", 1.0, "hello", "laugh") end,
		beats = CAM[16]}, CALM),
	[17] = L({
		setup = function(K, S_) stageL(K, {at = {Juno = {S(15, -1.5), ZPOS}}, photos = 37}); K.face("Juno", "smile", 0) end,
		run = function(K, S_) pin(S_, 0.4, 38); pin(S_, 1.0, 39); pin(S_, 1.6, 40); pin(S_, 2.2, 41); cue(K, S_, "Juno", 1.5, nil, "neutral") end,
		beats = CAM[17]}, CALM),
	[18] = L({
		setup = function(K, S_)
			stageL(K, {at = {Juno = {S(5, 4), S(-1, 4)}, Sam = {S(-1, 4), S(5, 4)}}, photos = 41}); K.face("Juno", "neutral", 0); K.face("Sam", "worried", 0)
		end,
		run = function(K, S_) cue(K, S_, "Juno", 0.5, "confused", "uhoh"); cue(K, S_, "Sam", 2.4, nil, "sad") end,
		beats = CAM[18]}, CALM),

	---------------------------------------------------------------- 19-22 "ARE YOU NEW?", THE BRACELET, THE STRANGER
	[19] = L({
		setup = function(K, S_)
			stageL(K, {at = {Juno = {S(7, 9), S(0, 4)}, Sam = {S(0, 4), S(7, 9)}}, photos = 41}); K.face("Juno", "smile", 0); K.face("Sam", "worried", 0)
		end,
		run = function(K, S_) walk(K, S_, 0.5, "Juno", S(3, 4.5), 3.5); cue(K, S_, "Sam", 2.6, nil, "shocked") end,
		beats = CAM[19]}, CALM),
	[20] = L({
		setup = function(K, S_)
			stageL(K, {at = {Juno = {S(4, 4), S(0, 4)}, Sam = {S(0, 4), S(4, 4)}}, photos = 41}); K.face("Juno", "smile", 0); K.face("Sam", "sad", 0)
			pinned(K.prop("Bracelet", CFrame.new(BRACELET) * CFrame.Angles(0, math.pi, 0)))
		end,
		run = function(K, S_) cue(K, S_, "Sam", 0.4, nil, nil, "holdup"); cue(K, S_, "Sam", 3.2, nil, "sad", "none") end,
		beats = CAM[20]}, CALM),
	[21] = L({
		setup = function(K, S_)
			stageL(K, {at = {Juno = {S(4, 4), S(0, 4)}, Sam = {S(0, 4), S(4, 4)}}, photos = 41}); K.face("Juno", "smile", 0); K.face("Sam", "sad", 0)
		end,
		run = function(K, S_) cue(K, S_, "Juno", 0.2, "curtsy", "smile"); cue(K, S_, "Sam", 1.6, nil, "worried") end,
		beats = CAM[21]}, CALM),
	[22] = L({
		setup = function(K, S_) stageL(K, {at = {Sam = {S(0, 4), S(12, -6)}}, photos = 41}); K.face("Sam", "sad", 0) end,
		run = function(K, S_) cue(K, S_, "Sam", 0.4, nil, "worried"); cue(K, S_, "Sam", 2.6, nil, "shocked", "flinch") end,
		beats = CAM[22]}, CALM),

	---------------------------------------------------------------- 23-30 THE TRADE
	[23] = L({
		setup = function(K, S_) stageL(K, {at = {Sam = {S(-3, 5), STAND}, Zest = {ZPOS, S(0, 5)}}, photos = 41}); K.face("Sam", "angry", 0); K.face("Zest", "smile", 0) end,
		run = function(K, S_) walk(K, S_, 0.2, "Sam", S(12, -1.5), 13) end,
		beats = CAM[23]}, UNEASY),
	[24] = L({
		setup = function(K, S_)
			stageL(K, {at = {Zest = {ZPOS, S(12, -1.5)}, Sam = {S(12, -1.5), ZPOS}}, hold = {Zest = "Cup"}, photos = 41}); K.face("Zest", "smile", 0); K.face("Sam", "angry", 0)
		end,
		run = function(K, S_) cue(K, S_, "Zest", 0.3, "tilt", "smile") end,
		beats = CAM[24]}, UNEASY),
	[25] = L({
		setup = function(K, S_)
			stageL(K, {at = {Zest = {ZPOS, S(12, -1.5)}, Sam = {S(12, -1.5), ZPOS}}, photos = 41}); K.face("Zest", "smile", 0); K.face("Sam", "worried", 0)
		end,
		run = function(K, S_) cue(K, S_, "Zest", 0.4, "point2", "smile") end,
		beats = CAM[25]}, UNEASY),
	[26] = L({
		setup = function(K, S_)
			stageL(K, {at = {Zest = {ZPOS, S(12, -1.5)}, Sam = {S(12, -1.5), ZPOS}}, photos = 41}); K.face("Zest", "smile", 0); K.face("Sam", "worried", 0)
		end,
		run = function(K, S_) cue(K, S_, "Zest", 0.6, "beckon", "smile"); cue(K, S_, "Sam", 2.4, nil, "scared") end,
		beats = CAM[26]}, UNEASY),
	[27] = L({
		setup = function(K, S_)
			stageL(K, {at = {Sam = {S(0, 4), S(4, 4)}}, photos = 41}); K.face("Sam", "sad", 0)
			pinned(K.prop("Bracelet", CFrame.new(BRACELET) * CFrame.Angles(0, math.pi, 0)))
		end,
		run = function(K, S_) cue(K, S_, "Sam", 0.4, nil, "sad", "holdup"); cue(K, S_, "Sam", 3.0, nil, "worried", "none") end,
		beats = CAM[27]}, UNEASY),
	[28] = L({
		setup = function(K, S_)
			stageL(K, {at = {Sam = {S(12, -1.5), ZPOS}, Zest = {ZPOS, S(12, -1.5)}}, photos = 41}); K.face("Sam", "sad", 0); K.face("Zest", "smile", 0)
		end,
		run = function(K, S_) cue(K, S_, "Sam", 0.3, "agree", "sad"); cue(K, S_, "Zest", 1.4, "agree", "smile") end,
		beats = CAM[28]}, UNEASY),
	[29] = L({
		setup = function(K, S_)
			stageL(K, {at = {Sam = {S(12, -1.5), S(12, -6)}}, photos = 41}); K.face("Sam", "sad", 0)
		end,
		run = function(K, S_) pin(S_, S_.ev("photo_b"), 42); cue(K, S_, "Sam", 2.0, nil, "shocked", "flinch") end,
		beats = CAM[29]}, UNEASY),
	[30] = L({
		setup = function(K, S_)
			stageL(K, {at = {Zest = {ZPOS, S(12, -1.5)}, Sam = {S(12, -1.5), ZPOS}}, hold = {Zest = "Cup"}, photos = 42}); K.face("Zest", "smile", 0); K.face("Sam", "sad", 0)
		end,
		run = function(K, S_) cue(K, S_, "Zest", 0.3, nil, nil, "reach") end,
		beats = CAM[30]}, UNEASY),

	---------------------------------------------------------------- 31-37 THE CUP CROSSES THE STREET, JUNO REMEMBERS, THE HUG
	[31] = L({
		setup = function(K, S_)
			stageL(K, {at = {Sam = {S(11, -1), S(1, 5)}}, hold = {Sam = "Cup"}, photos = 42}); K.face("Sam", "worried", 0)
		end,
		run = function(K, S_) walk(K, S_, 0.4, "Sam", S(1, 5), 3.2) end,
		beats = CAM[31]}, UNEASY),
	[32] = L({
		setup = function(K, S_)
			stageL(K, {at = {Sam = {S(1, 5), S(-4, 5)}, Juno = {S(-4, 5), S(1, 5)}}, hold = {Sam = "Cup"}, photos = 42}); K.face("Sam", "worried", 0); K.face("Juno", "neutral", 0)
		end,
		run = function(K, S_) S_.at(1.8, function() K.drop("Sam"); K.hold("Juno", "Cup") end); cue(K, S_, "Juno", 2.2, nil, nil, "holdup") end,
		beats = CAM[32]}, UNEASY),
	[33] = L({
		setup = function(K, S_)
			stageL(K, {at = {Juno = {S(-4, 5), S(1, 5)}, Sam = {S(1, 5), S(-4, 5)}}, hold = {Juno = "Cup"}, photos = 42}); K.face("Juno", "neutral", 0); K.face("Sam", "worried", 0)
		end,
		run = function(K, S_) cue(K, S_, "Juno", 0.5, nil, "shocked", "none"); S_.at(S_.ev("cupdrop"), function() K.drop("Juno") end) end,
		beats = CAM[33]}, UNEASY),
	[34] = L({
		setup = function(K, S_)
			stageL(K, {at = {Juno = {S(-4, 5), S(1, 5)}, Sam = {S(1, 5), S(-4, 5)}}, photos = 42}); K.face("Juno", "cry", 0); K.face("Sam", "worried", 0)
		end,
		run = function(K, S_) cue(K, S_, "Juno", 0.2, "sad", "cry") end,
		beats = CAM[34]}, UNEASY),
	[35] = L({
		setup = function(K, S_)
			stageL(K, {at = {Juno = {S(-4, 5), S(1, 5)}, Sam = {S(1, 5), S(-4, 5)}}, photos = 42}); K.face("Juno", "glee", 0); K.face("Sam", "smile", 0)
		end,
		run = function(K, S_) cue(K, S_, "Juno", 0.1, nil, nil, "reach"); cue(K, S_, "Sam", 0.8, nil, nil, "reach"); cue(K, S_, "Sam", 2.0, nil, "smile", "none"); cue(K, S_, "Juno", 2.0, "happy", "laugh", "none") end,
		beats = CAM[35]}, AFTER),
	[36] = L({
		setup = function(K, S_) stageL(K, {at = {Sam = {S(1, 5), S(-4, 5)}}, photos = 42}); K.face("Sam", "sad", 0) end,
		run = function(K, S_) cue(K, S_, "Sam", 0.3, nil, "awkward"); cue(K, S_, "Sam", 2.0, "shrug", "sad") end,
		beats = CAM[36]}, AFTER),
	[37] = L({
		setup = function(K, S_) stageL(K, {at = {Juno = {S(-4, 5), S(1, 5)}}, photos = 42}); K.face("Juno", "smile", 0) end,
		run = function(K, S_) cue(K, S_, "Juno", 0.4, "shrug", "smile"); cue(K, S_, "Juno", 2.2, nil, "sad") end,
		beats = CAM[37]}, AFTER),

	---------------------------------------------------------------- 38-42 WHY IT'S SWEET, MS. ZEST NEVER DRINKS, THE NEWEST PHOTO, THE QUESTION
	[38] = L({
		setup = function(K, S_) stageL(K, {at = {Zest = {ZPOS, ZLOOK}}, photos = 42}); K.face("Zest", "smile", 0) end,
		run = function(K, S_) cue(K, S_, "Zest", 0.5, "hello", "smile") end,
		beats = CAM[38]}, AFTER),
	[39] = L({
		setup = function(K, S_) stageL(K, {at = {Zest = {ZPOS, ZLOOK}}, photos = 42}); K.face("Zest", "smile", 0) end,
		run = function(K, S_) cue(K, S_, "Zest", 0.4, nil, "glee", "stiff") end,
		beats = CAM[39]}, UNEASY),
	[40] = L({beat = "twist",
		setup = function(K, S_) stageL(K, {at = {Sam = {S(15, 3), S(12, -11)}}, photos = 41, newest = true}); K.face("Sam", "neutral", 0) end,
		run = function(K, S_) cue(K, S_, "Sam", 1.0, "point2", "neutral"); cue(K, S_, "Sam", 3.4, nil, "shocked", "flinch") end,
		beats = CAM[40]}, UNEASY),
	[41] = L({
		setup = function(K, S_) stageL(K, {at = {Sam = {S(15, 3), S(12, -11)}}, photos = 41, newest = true}); K.face("Sam", "sad", 0) end,
		run = function(K, S_) cue(K, S_, "Sam", 0.4, nil, "worried"); cue(K, S_, "Sam", 1.8, nil, "sad") end,
		beats = CAM[41]}, UNEASY),
	[42] = L({
		setup = function(K, S_) stageL(K, {at = {Sam = {S(15, 3), S(15, 12)}}, photos = 41, newest = true}); K.face("Sam", "uhoh", 0) end,
		run = function(K, S_) cue(K, S_, "Sam", 1.2, nil, "scared") end,
		beats = CAM[42]}, UNEASY),
}


-- EMOTE CHAINS (motion gate: a talking scene must never be a frozen picture). {who, {emotes...}, first, gap} per line; K.anim plays one-shot official emotes.
local EMO = {
	[1] = {{"Sam", {"shrug", "tilt"}, 0.5, 1.3}}, [2] = {{"Sam", {"hello", "agree"}, 0.4, 1.3}, {"Zest", {"hello", "curtsy", "tilt"}, 0.6, 1.2}},
	[3] = {{"Leo", {"happy", "haha", "cheer"}, 0.4, 1.0}, {"Sam", {"tilt", "shrug"}, 1.0, 1.4}}, [4] = {{"Leo", {"confused", "shrug", "haha", "tilt"}, 0.3, 1.0}, {"Sam", {"tilt"}, 1.2, 1.5}},
	[5] = {{"Zest", {"curtsy", "hello", "beckon", "tilt", "agree", "hello", "tilt", "beckon"}, 0.3, 0.95}}, [6] = {{"Zest", {"beckon", "tilt", "hello", "agree", "curtsy"}, 0.4, 1.0}},
	[7] = {{"Juno", {"happy", "haha", "tilt"}, 0.3, 1.0}, {"Sam", {"agree", "tilt"}, 0.8, 1.3}}, [8] = {{"Juno", {"sad", "tilt", "sad"}, 0.3, 1.2}},
	[9] = {{"Juno", {"sad", "tilt", "shrug"}, 0.3, 1.1}}, [10] = {{"Juno", {"sad", "shrug"}, 0.3, 1.0}, {"Sam", {"tilt"}, 1.0, 1.2}},
	[11] = {{"Sam", {"point2", "disagree", "louder"}, 0.2, 0.9}}, [12] = {{"Juno", {"sad", "tilt"}, 0.4, 1.1}, {"Zest", {"beckon", "hello", "tilt"}, 0.9, 1.0}},
	[13] = {{"Zest", {"beckon", "tilt", "hello"}, 0.4, 1.0}, {"Juno", {"shy", "tilt"}, 0.8, 1.3}}, [14] = {{"Juno", {"shy", "tilt", "agree"}, 0.4, 1.0}},
	[15] = {{"Juno", {"happy", "hello", "haha"}, 0.5, 0.9}}, [16] = {{"Juno", {"hello", "haha", "happy"}, 0.3, 0.9}},
	[17] = {{"Juno", {"tilt", "confused", "shrug"}, 0.3, 0.9}}, [18] = {{"Juno", {"confused", "tilt"}, 0.4, 1.0}, {"Sam", {"sad", "tilt"}, 0.9, 1.1}},
	[19] = {{"Sam", {"shrug", "tilt"}, 0.4, 1.1}}, [20] = {{"Juno", {"curtsy", "tilt", "hello"}, 0.4, 1.0}}, [21] = {{"Juno", {"curtsy", "tilt", "hello"}, 0.3, 0.9}, {"Sam", {"sad", "tilt"}, 0.8, 1.2}},
	[22] = {{"Sam", {"shrug", "tilt", "confused", "disagree"}, 0.2, 1.0}}, [24] = {{"Zest", {"tilt", "agree", "beckon"}, 0.3, 0.9}, {"Sam", {"point2", "louder"}, 0.6, 1.2}},
	[25] = {{"Zest", {"point2", "tilt", "beckon"}, 0.3, 1.0}, {"Sam", {"confused"}, 0.9, 1.4}}, [26] = {{"Zest", {"beckon", "agree", "hello", "tilt"}, 0.3, 1.0}, {"Sam", {"shrug", "sad"}, 0.9, 1.2}},
	[27] = {{"Sam", {"sad", "tilt", "agree"}, 0.3, 1.0}}, [28] = {{"Sam", {"agree", "sad", "tilt"}, 0.3, 1.0}, {"Zest", {"agree", "tilt", "hello"}, 0.7, 1.0}},
	[29] = {{"Sam", {"confused", "tilt", "shrug"}, 0.3, 1.0}}, [30] = {{"Zest", {"beckon", "tilt", "agree"}, 0.3, 1.0}, {"Sam", {"sad", "tilt"}, 0.8, 1.2}},
	[32] = {{"Juno", {"tilt", "confused"}, 0.3, 1.0}, {"Sam", {"agree", "tilt"}, 0.7, 1.1}}, [33] = {{"Juno", {"confused", "tilt", "shrug"}, 0.2, 0.9}},
	[34] = {{"Juno", {"sad", "tilt", "shrug", "agree"}, 0.2, 0.9}, {"Sam", {"agree"}, 1.0, 1.4}}, [36] = {{"Sam", {"shrug", "tilt", "sad"}, 0.3, 1.0}},
	[37] = {{"Juno", {"shrug", "tilt", "hello", "agree"}, 0.3, 1.0}}, [38] = {{"Zest", {"hello", "beckon", "tilt", "curtsy"}, 0.3, 1.0}},
	[39] = {{"Zest", {"agree", "tilt", "hello"}, 0.3, 1.0}}, [40] = {{"Sam", {"point2", "tilt", "confused"}, 0.3, 1.1}},
	[41] = {{"Sam", {"sad", "tilt", "shrug"}, 0.3, 1.0}}, [42] = {{"Sam", {"tilt", "agree", "tilt"}, 0.3, 1.2}},
}
for line, chains in pairs(EMO) do
	local spec = SPEC[line]
	local run0 = spec.run
	spec.run = function(K, S_)
		for _, c in ipairs(chains) do
			local who, list, t0, gap = c[1], c[2], c[3], c[4]
			local k = 0
			while t0 + k * gap < S_.dur - 0.5 do
				local name = list[k % #list + 1]
				S_.at(t0 + k * gap, function() if K.actor(who) and not K.actor(who):GetAttribute("Sitting") then K.anim(who, name, 0.15) end end)
				k += 1
			end
		end
		if run0 then run0(K, S_) end
	end
end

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
