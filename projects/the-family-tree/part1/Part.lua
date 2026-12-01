-- "The Family Tree" (37 lines, ~1:50). Birch Street (MN) + FT set pieces + the CLASSIC regulars, unchanged: Sam, Juno, Leo, Mom.
-- MOOD: uneasy (1) -> calm (2-13) -> uneasy (14-18) -> scare (19-24) -> aftermath (25-34) -> uneasy ending (35-37).
-- Street-local S(x, z): Sam's porch x 22 (top y 1.8, seats at z 28.5), the family tree (36.5, 28.6), Juno's stoop x -26, the Parkers x -50..-58,
-- Rosie's Diner x -14 on the far side (facade z -34, faces +z).
local V3 = Vector3.new
local RS = game:GetService("ReplicatedStorage")
local MN = require(RS:WaitForChild("MN"))
local FT = require(RS:WaitForChild("FT"))

local function S(x, z) return MN.R(x, z) end
local W = FT.W
local STREET = -1   -- stage look direction: actors on the house side face the street (-z)
local PORCH_MOM, PORCH_SAM, PORCH_JUNO = W(22, 1.8, 28.4), W(25.9, 1.8, 28.4), W(18.1, 1.8, 28.4)   -- FT.reset removes the porch roof + posts
local SAMLAWN, UNDERTREE = S(26.8, 23.2), S(33.4, 22.6)
local JSTOOP = S(-26, 31.2)
local function toStreet(p) return V3(p.X, p.Y, p.Z - 20) end

local function sunOff()
	local L = game:GetService("Lighting")
	local sky = L:FindFirstChildOfClass("Sky"); if sky then sky.CelestialBodiesShown = false end
	local sr = L:FindFirstChildOfClass("SunRaysEffect"); if sr then sr.Intensity = 0 end
	local at = L:FindFirstChildOfClass("Atmosphere"); if at then at.Glare = 0 end
end
local function hideNames()
	for _, m in ipairs(workspace.Cast:GetChildren()) do local h = m:FindFirstChildOfClass("Humanoid"); if h then h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end end
end

-- o.at = {Name = {pos, look}}; o.sit = {Name = {seat, look}}; o.canopy = 0..1; o.board = {text, note}; o.plate = "step"|"juno"|"tacos"; o.hold = {Name = prop}
local function stage(K, o)
	sunOff(); hideNames()
	for _, c in ipairs(workspace.FX:GetChildren()) do if not (o.keep and o.keep[c.Name]) then c:Destroy() end end
	local names = {}
	for n in pairs(o.at or {}) do names[#names + 1] = n end
	for n in pairs(o.sit or {}) do names[#names + 1] = n end
	K.only(table.unpack(names))
	MN.reset(); MN.truck(1, false); MN.truck(2, false)
	FT.reset()
	if o.canopy then FT.canopy(o.canopy) end
	if o.board then FT.board(o.board[1], o.board[2]) end
	for n, p in pairs(o.at or {}) do K.place(n, p[1], p[2]) end
	for n, p in pairs(o.sit or {}) do K.place(n, p[1] + V3(0, 0, -1), p[2]); K.sit(n, p[1], p[2]) end
	if o.plate then FT.plate(o.plate) end
	for n, pn in pairs(o.hold or {}) do K.hold(n, pn) end
end
local function cue(K, S_, who, t, anim, face, pose)
	S_.at(math.max(0, t), function()
		if not K.actor(who) then return end
		if anim then K.anim(who, anim, 0.15) end
		if face then K.face(who, face, 0.2) end
		if pose then K.pose(who, pose ~= "none" and pose or nil, 0.3) end
	end)
end
local function walk(K, S_, t, who, to, speed) S_.at(t, function() task.spawn(K.walk, who, to, speed or 5) end) end
local function faces(K, o) for n, f in pairs(o) do K.face(n, f, 0) end end
local function clock(K, text, pos)
	local m = Instance.new("Model"); m.Name = "Clock"
	local p = K.sign(text, CFrame.new(pos), V3(3.8, 1.9, 0.3), {bg = Color3.fromRGB(30, 30, 40), fg = Color3.fromRGB(255, 90, 90), parent = m})
	m.PrimaryPart = p; m.Parent = workspace.FX
	return m
end

-- camera helpers
local function X(t, extra) for k, v in pairs(extra or {}) do t[k] = v end return t end
local function close(a, e) return X({frame = "close", actor = a, move_strength = 0.15}, e) end
local function med(a, e) return X({frame = "medium", actor = a, move_strength = 0.18}, e) end
local function full(a, e) return X({frame = "full", actor = a, move_strength = 0.18}, e) end
local function wide(a, e) return X({frame = "wide", actor = a}, e) end
local function ext(a, e) return X({frame = "extreme", actor = a}, e) end
local function two(a, b, e) return X({frame = "medium", actors = {a, b}, move_strength = 0.18}, e) end
local function ins(focus, from, e) return X({frame = "insert", focus = focus, from = from, move = "push_in", move_strength = 0.3}, e) end
local function L(t, e) for k, v in pairs(e or {}) do t[k] = v end return t end
local CALM, UNEASY, SCARE, AFTER = {look = "calm"}, {look = "uneasy"}, {look = "scare"}, {look = "aftermath"}
local FRONT = V3(0.12, 0.08, -1)     -- things facing the street (-z)
local LEFT = V3(-0.45, 0.2, -1)
local RIGHT = V3(0.45, 0.2, -1)
local TOP = V3(0.1, 0.9, -1)         -- looking down on a table, a step, the ground
local DINER = V3(0.15, 0.05, 1)      -- the diner faces +z
-- keyframe camera: {{u, position, look, fov}, ...} in street-local x, height y, z
local function key(x0, y0, z0, lx0, ly0, lz0, f0, x1, y1, z1, lx1, ly1, lz1, f1)
	return {{0, W(x0, y0, z0), W(lx0, ly0, lz0), f0}, {1, W(x1, y1, z1), W(lx1, ly1, lz1), f1}}
end

-- CUE / TALK: seconds after each line starts, measured from the voice (quotes.py rewrites the block between the markers)
--<TIMING>
local CUE = {
	[1] = {vanish = 4.61},
	[2] = {doubles = 3.67},
	[3] = {who = 1.52},
	[4] = {two = 1.47, four = 2.17, eight = 2.21, sixteen = 2.57, tonight = 3.06},
	[9] = {she = 1.68},
	[10] = {tacos = 3.75},
	[11] = {go = 1.79},
	[12] = {promised = 1.35},
	[14] = {just = 2.84},
	[15] = {changing = 1.77, never = 2.33},
	[16] = {five = 2.73, came = 3.23},
	[18] = {first = 0.80},
	[19] = {promised = 1.40},
	[20] = {ran = 1.85},
	[21] = {twelve = 2.03, five = 2.43},
	[23] = {see = 0.40},
	[25] = {sat = 0.86, ate = 1.97},
	[26] = {floated = 2.81},
	[30] = {still = 2.25},
	[31] = {almost = 1.85},
	[32] = {holding = 1.47},
	[33] = {tree = 1.23},
	[36] = {we = 1.03},
	[37] = {tonight = 2.38},
}
local TALK = {
	[11] = {{"Mom", 1.79, 1.65, "ft11_1"}},
	[17] = {{"Leo", 0.34, 1.49, "ft17_1"}},
	[19] = {{"Juno", 1.24, 0.70, "ft19_1"}},
	[20] = {{"Sam", 0.08, 1.45, "ft20_1"}},
	[27] = {{"Mom", 1.32, 0.99, "ft27_1"}},
	[28] = {{"Sam", 0.09, 1.14, "ft28_1"}},
	[31] = {{"Mom", 0.08, 0.96, "ft31_1"}, {"Sam", 1.80, 0.95, "ft31_2"}},
}
--</TIMING>
local function at(line, name, default) return (CUE[line] and CUE[line][name]) or default end

local CAM = {   -- one entry per beat, in beats.json order
	[1] = {key(31.5, 2.0, 11, 35, 7.2, 27, 56, 32.5, 2.4, 14.5, 35.2, 8.2, 27, 50), med("Sam", {angle = "low"}), ins("FM_Bare", FRONT, {dist = 1.05, move = "tilt_up"}), close("Sam", {angle = "low"})},
	[2] = {med("Sam", {angle = "three_quarter"}), ins("FM_Plate", TOP, {dist = 1.25}), ins("FM_Count", FRONT, {dist = 1.1})},
	[3] = {close("Sam", {angle = "high"})},
	[4] = {ins("FM_Count", FRONT, {dist = 1.2}), med("Sam", {angle = "low"}), ins("FM_Ground", TOP, {dist = 1.2}), ins("FM_Count", LEFT, {dist = 0.95})},
	[5] = {close("Sam", {angle = "eye_level"})},
	[6] = {med("Sam", {angle = "low"}), ins("FM_Bare", FRONT, {dist = 1.15, move = "tilt_up"})},
	[7] = {ins("FM_Chairs", V3(0.1, 0.65, -1), {dist = 1.15}), close("Sam", {angle = "eye_level"})},
	[8] = {two("Sam", "Mom", {angle = "eye_level"}), close("Mom", {angle = "three_quarter"})},
	[9] = {ins("FM_Diner", DINER, {dist = 1.15}), close("Mom", {angle = "low"})},
	[10] = {ins("Clock", FRONT, {at = W(-33, 5.2, 22), span = 6.5}), two("Juno", "Sam", {angle = "eye_level"}), close("Juno", {angle = "three_quarter"}), ins("TacoPlate", TOP, {dist = 1.5})},
	[11] = {med("Mom", {angle = "low"}), med("Mom", {angle = "high"})},
	[12] = {med("Juno", {angle = "low"}), ins("Carry_Juno", V3(0.15, 0.55, -1), {dist = 1.25})},
	[13] = {full("Sam", {angle = "high", move = "track"})},
	[14] = {close("Sam", {angle = "high"}), ins("FM_Plate", V3(-0.2, 0.75, -1), {dist = 1.15})},
	[15] = {med("Sam", {angle = "three_quarter"}), ins("FM_Count", FRONT, {dist = 1.1}), close("Sam", {angle = "high"})},
	[16] = {{{0, {actor = "Leo", off = V3(4, 1.4, 12)}, {actor = "Leo", off = V3(0, 0.4, 0)}, 48}, {1, {actor = "Leo", off = V3(3, 1.0, 10.5)}, {actor = "Leo", off = V3(0, 0.4, 0)}, 46}}, ins("FM_Diner", DINER, {dist = 1.2}),
		{{0, {actor = "Leo", off = V3(-2, 0.6, 10)}, {actor = "Leo", off = V3(0, 0.6, 0)}, 46}, {1, {actor = "Leo", off = V3(-1, 0.8, 8)}, {actor = "Leo", off = V3(0, 0.8, 0)}, 44}}},
	[17] = {close("Leo", {angle = "eye_level"})},
	[18] = {ins("FM_Closed", V3(-0.2, 0.05, 1), {dist = 1.0})},
	[19] = {med("Juno", {angle = "low"}), close("Juno", {angle = "eye_level"})},
	[20] = {close("Sam", {angle = "eye_level"}), full("Sam", {angle = "low", move = "track"})},
	[21] = {key(28, 1.8, 12, 36, 8.0, 27, 58, 31, 2.2, 15, 36, 8.6, 27, 50), ins("FM_Count", FRONT, {dist = 1.1})},
	[22] = {med("Mom", {angle = "low"}), ins("KneePlate", V3(0.15, 0.75, -1), {dist = 1.6})},
	[23] = {med("Mom", {angle = "eye_level"}), key(23.2, 4.6, 19.0, 22, 3.8, 28.4, 40, 22.8, 4.4, 20.2, 22, 3.9, 28.4, 36)},
	[24] = {key(33.5, 6.2, 10.5, 34.4, 8.0, 26, 50, 33.8, 6.4, 13.5, 34.8, 8.2, 26, 46)},
	[25] = {close("Sam", {angle = "eye_level"}), two("Mom", "Sam", {angle = "low"}), close("Sam", {angle = "three_quarter"})},
	[26] = {key(33.2, 6.4, 19.4, 33.2, 7.0, 25.4, 44, 33.2, 5.6, 20.4, 33.2, 5.4, 25.4, 40), key(31.8, 4.3, 19.6, 33.2, 4.9, 25.4, 42, 32.4, 4.7, 19.4, 33.2, 5.6, 25.4, 44), close("Sam", {angle = "eye_level"})},
	[27] = {two("Mom", "Sam", {angle = "eye_level"}), close("Mom", {angle = "low"})},
	[28] = {close("Sam", {angle = "high"})},
	[29] = {close("Sam", {angle = "three_quarter"}), ins("FM_Count", FRONT, {dist = 1.05})},
	[30] = {close("Mom", {angle = "three_quarter"}), two("Mom", "Sam", {angle = "low"})},
	[31] = {close("Mom", {angle = "eye_level"}), two("Mom", "Sam", {angle = "eye_level"}), close("Sam", {angle = "three_quarter"})},
	[32] = {close("Sam", {angle = "eye_level"}), med("Juno", {angle = "low", move = "track"})},
	[33] = {key(22, 6.4, 9.0, 22, 3.6, 28.2, 52, 22, 6.0, 11.0, 22, 3.7, 28.2, 50), ins("FM_Tree", FRONT, {dist = 0.95})},
	[34] = {close("Juno", {angle = "low"})},
	[35] = {ins("FM_JunoTree", FRONT, {dist = 1.1}), key(-37.2, 7.4, 18.6, -38, 8.0, 23.5, 44, -37.4, 6.0, 19.0, -38, 5.6, 23.5, 40), ins("FM_JunoPlate", TOP, {dist = 1.2}), ins("FM_JunoPlate", V3(-0.5, 0.35, -1), {dist = 1.7})},
	[36] = {close("Juno", {angle = "eye_level"}), full("Juno", {angle = "three_quarter", move = "track"})},
	[37] = {close("Sam", {angle = "eye_level"}), key(3.5, 5.0, 13.5, 3.5, 4.4, 20, 46, 3.5, 9.0, 3, 3.5, 5.6, 24, 56)},
}

local function porchPair(K, o)   -- Mom and Sam sitting side by side on the porch
	o.sit = {Mom = {PORCH_MOM, toStreet(PORCH_MOM)}, Sam = {PORCH_SAM, toStreet(PORCH_SAM)}}
	return o
end

local SPEC = {
	SET_KEEP = {"Street", "FT"},

	---------------------------------------------------------------- HOOK: leaves pouring off our tree
	[1] = L({beat = "hook",
		setup = function(K) stage(K, {at = {Sam = {UNDERTREE, S(33.4, 0)}}, canopy = 0.85, board = {"LEAVES\n30"}}); K.face("Sam", "scared", 0); FT.scatter(34, 33.5, 23.6, 3.2) end,
		run = function(K, S_) S_.at(0, function() FT.rain(S_.dur - 3.0, 24, 33.8, 26.5, 5, 6, 12, 1.35); FT.shed(0.85, 0.55, S_.dur) end); cue(K, S_, "Sam", at(1, "vanish", 4.6), "cower", "shocked") end,
		beats = CAM[1]}, UNEASY),
	[2] = L({
		setup = function(K) stage(K, {at = {Sam = {SAMLAWN, S(26.8, 0)}}, plate = "step", board = {"MON  1\nTUE  2"}}); K.face("Sam", "worried", 0) end,
		run = function(K, S_) S_.at(0, function() FT.rain(S_.dur, 3, 36, 26, 4, 8, 12, 1.3) end); S_.at(at(2, "doubles", 4.6), function() FT.board("MON  1\nTUE  2\nWED  4") end); cue(K, S_, "Sam", 2.0, nil, "suspicious", "reach") end,
		beats = CAM[2]}, CALM),
	[3] = L({
		setup = function(K) stage(K, {at = {Sam = {S(30, 20), S(30, 0)}}}); K.face("Sam", "smile", 0) end,
		run = function(K, S_) cue(K, S_, "Sam", 0.2, "disagree", "smile"); cue(K, S_, "Sam", at(3, "who", 2.1), "confused", "worried") end,
		beats = CAM[3]}, CALM),
	[4] = L({
		setup = function(K) stage(K, {at = {Sam = {S(30, 22), S(30, 0)}}, board = {"MON\n1"}}); K.face("Sam", "worried", 0); FT.scatter(1, 33.5, 23.6, 0.4) end,
		run = function(K, S_)
			local steps = {{"two", 1.4, "TUE\n2", 2}, {"four", 2.2, "WED\n4", 4}, {"eight", 2.9, "THU\n8", 8}, {"sixteen", 3.6, "FRI\n16", 16}}
			for _, s in ipairs(steps) do S_.at(at(4, s[1], s[2]), function() FT.board(s[3]); FT.scatter(s[4], 33.5 + s[4] * 0.02, 23.6, 0.5 + s[4] * 0.14) end) end
			S_.at(at(4, "tonight", 4.6), function() FT.board("TONIGHT\n32"); FT.scatter(32, 33.5, 23.6, 3.4) end)
		end,
		beats = CAM[4]}, CALM),
	[5] = L({
		setup = function(K) stage(K, {at = {Sam = {UNDERTREE, S(33.4, 0)}}, canopy = 0.5}); K.face("Sam", "worried", 0) end,
		run = function(K, S_) S_.at(0, function() FT.rain(S_.dur, 5, 36, 26, 4, 8, 12, 1.3) end); cue(K, S_, "Sam", 0.8, nil, "scared", "flinch") end,
		beats = CAM[5]}, CALM),
	[6] = L({
		setup = function(K) stage(K, {at = {Sam = {S(-49, 21), S(-49, 0)}}}); K.face("Sam", "worried", 0) end,
		run = function(K, S_) cue(K, S_, "Sam", 1.2, nil, "uhoh", "reach"); cue(K, S_, "Sam", 3.0, "sad", "sad", "none") end,
		beats = CAM[6]}, CALM),
	[7] = L({
		setup = function(K) stage(K, {at = {Sam = {S(-43.5, 22), S(-45, 6)}}}); K.face("Sam", "worried", 0); FT.scatter(3, -50, 27.4, 0.5, 3.45) end,
		run = function(K, S_) cue(K, S_, "Sam", 3.2, "shrug", "uhoh") end,
		beats = CAM[7]}, CALM),
	[8] = L({
		setup = function(K)
			local t = K.together("Mom", "Sam", S(22, 21), S(22, 0), true)
			stage(K, {at = {Mom = t.a, Sam = t.b}}); faces(K, {Mom = "smile", Sam = "smile"})
		end,
		run = function(K, S_) cue(K, S_, "Mom", 0.6, nil, "smile", "reach"); cue(K, S_, "Sam", 1.6, "happy", "glee") end,
		beats = CAM[8]}, CALM),
	[9] = L({
		setup = function(K) stage(K, {at = {Mom = {S(21, 21), S(21, 0)}}}); K.face("Mom", "smile", 0) end,
		run = function(K, S_) cue(K, S_, "Mom", at(9, "she", 2.6), "agree", "smile") end,
		beats = CAM[9]}, CALM),
	[10] = L({
		setup = function(K)
			local t = K.together("Juno", "Sam", S(-27, 22), S(-27, 0), true)
			stage(K, {at = {Juno = t.a, Sam = t.b}, plate = "tacos"}); faces(K, {Juno = "glee", Sam = "smile"}); clock(K, "6:00", W(-33, 5.2, 22))
		end,
		run = function(K, S_) cue(K, S_, "Juno", 1.2, "haha", "laugh"); cue(K, S_, "Sam", 2.2, "happy", "glee"); cue(K, S_, "Juno", at(10, "tacos", 4.2), "celebrate", "glee") end,
		beats = CAM[10]}, CALM),
	[11] = L({
		setup = function(K) stage(K, {at = {Mom = {S(22, 30.4), S(22, 8)}, Sam = {S(18, 20), S(-20, 20)}}}); faces(K, {Mom = "smile", Sam = "glee"}) end,
		run = function(K, S_) cue(K, S_, "Mom", 0.1, "highwave", "smile"); walk(K, S_, 0.2, "Sam", S(-2, 20), 6); cue(K, S_, "Mom", at(11, "go", 1.6), "hello", "glee") end,
		beats = CAM[11]}, CALM),
	[12] = L({
		setup = function(K) stage(K, {at = {Juno = {S(-27, 22), S(-27, 0)}, Sam = {S(-20.5, 21), S(-24, 4)}}}); faces(K, {Juno = "glee", Sam = "smile"}); K.pose("Juno", "carry", 0); FT.carry("Cake", "Juno") end,
		run = function(K, S_) cue(K, S_, "Juno", 1.4, nil, "laugh"); cue(K, S_, "Sam", at(12, "promised", 2.0), "agree", "glee") end,
		beats = CAM[12]}, CALM),
	[13] = L({
		setup = function(K) stage(K, {at = {Sam = {S(2, 14), S(20, 22)}}}); K.face("Sam", "suspicious", 0) end,
		run = function(K, S_) walk(K, S_, 0.1, "Sam", S(12, 19), 5); cue(K, S_, "Sam", 1.2, nil, "suspicious", "lookback") end,
		beats = CAM[13]}, CALM),
	[14] = L({
		setup = function(K) stage(K, {at = {Sam = {S(16.2, 22.4), S(17, 4)}}, plate = "step"}); K.face("Sam", "suspicious", 0) end,
		run = function(K, S_) cue(K, S_, "Sam", at(14, "just", 3.4), "tilt", "worried") end,
		beats = CAM[14]}, UNEASY),
	[15] = L({
		setup = function(K) stage(K, {at = {Sam = {S(9.5, 22.4), S(10, 4)}}, board = {"LEAVES\n46"}}); K.face("Sam", "suspicious", 0) end,
		run = function(K, S_) S_.at(at(15, "changing", 1.8), function() FT.board("LEAVES\n30") end); cue(K, S_, "Sam", at(15, "never", 3.0), "shrug", "uhoh") end,
		beats = CAM[15]}, UNEASY),
	[16] = L({
		setup = function(K) stage(K, {at = {Leo = {S(-17, -30), S(-17, 0)}}}); K.face("Leo", "neutral", 0) end,   -- walks out of the diner side toward the lens
		run = function(K, S_)
			walk(K, S_, 0.0, "Leo", S(-17, -9), 5); cue(K, S_, "Leo", at(16, "five", 2.8), nil, "shocked")
			S_.at(at(16, "came", 3.2), function() task.spawn(K.walk, "Leo", S(-17, -6), 11) end)
		end,
		beats = CAM[16]}, UNEASY),
	[17] = L({
		setup = function(K) stage(K, {at = {Leo = {S(-16, -9), S(-16, 8)}}}); K.face("Leo", "shocked", 0) end,
		run = function(K, S_) cue(K, S_, "Leo", 0.2, nil, "worried", "reach") end,
		beats = CAM[17]}, UNEASY),
	[18] = L({
		setup = function(K) stage(K, {at = {Sam = {S(-8, 15), S(-8, 0)}}, canopy = 0.55}); K.face("Sam", "shocked", 0); FT.scatter(1, 33.5, 23.6, 0.3) end,
		run = function(K, S_) cue(K, S_, "Sam", at(18, "first", 1.0), nil, "scared", "flinch") end,
		beats = CAM[18]}, UNEASY),
	[19] = L({
		setup = function(K) stage(K, {at = {Juno = {S(-27, 22), S(-27, 0)}, Sam = {S(-20.5, 21), S(-24, 4)}}}); faces(K, {Juno = "worried", Sam = "scared"}); K.pose("Juno", "carry", 0); FT.carry("Cake", "Juno") end,
		run = function(K, S_) cue(K, S_, "Juno", at(19, "promised", 1.8), nil, "sad") end,
		beats = CAM[19]}, SCARE),
	[20] = L({
		setup = function(K) stage(K, {at = {Sam = {S(-20, 20), S(-24, 4)}}}); K.face("Sam", "sad", 0) end,
		run = function(K, S_) S_.at(at(20, "ran", 2.0), function() K.face("Sam", "scared", 0.1); K.turn("Sam", S(20, 20)); task.spawn(K.walk, "Sam", S(4, 20), 15) end) end,
		beats = CAM[20]}, SCARE),
	[21] = L({
		setup = function(K) stage(K, {at = {Sam = {S(2, 20), S(30, 22)}}, canopy = 0.5, board = {"LEAVES\n20"}}); K.face("Sam", "scared", 0); FT.scatter(40, 33.5, 23.6, 3.6) end,
		run = function(K, S_)
			walk(K, S_, 0.05, "Sam", S(24, 20), 12)
			S_.at(0, function() FT.rain(S_.dur, 30, 35.5, 25, 6, 8, 13, 1.5); FT.shed(0.5, 0.06, S_.dur) end)
			S_.at(at(21, "twelve", 3.2), function() FT.board("LEAVES\n12") end); S_.at(at(21, "five", 4.0), function() FT.board("LEAVES\n5") end)
		end,
		beats = CAM[21]}, SCARE),
	[22] = L({
		setup = function(K) stage(K, {sit = {Mom = {PORCH_MOM, toStreet(PORCH_MOM)}}, canopy = 0.05}); K.face("Mom", "sad", 0); FT.plate("knees", "Mom") end,
		run = function(K, S_) S_.at(0, function() FT.rain(S_.dur, 3, 35.5, 25, 5, 8, 12, 1.4) end); cue(K, S_, "Mom", 1.6, nil, "stare") end,
		beats = CAM[22]}, SCARE),
	[23] = L({
		setup = function(K) stage(K, {sit = {Mom = {PORCH_MOM, toStreet(PORCH_MOM)}}, canopy = 0.04}); K.face("Mom", "stare", 0); FT.plate("knees", "Mom") end,
		run = function(K, S_)
			local t0 = at(23, "see", 0.4)
			for i = 1, 8 do S_.at(t0 + i * 0.12, function() FT.ghost("Mom", i * 0.08) end) end
		end,
		beats = CAM[23]}, SCARE),
	[24] = L({
		setup = function(K) stage(K, {sit = {Mom = {PORCH_MOM, toStreet(PORCH_MOM)}}, canopy = 0}); K.face("Mom", "stare", 0); FT.ghost("Mom", 0.7); FT.clinging(2); clock(K, "6:00", W(33.6, 4.2, 21.5)) end,
		run = function(K, S_) S_.at(0, function() FT.rain(1.2, 6, 35.5, 25, 4, 8, 11, 1.4) end) end,
		beats = CAM[24]}, SCARE),
	[25] = L({
		setup = function(K) stage(K, {sit = {Mom = {PORCH_MOM, toStreet(PORCH_MOM)}}, at = {Sam = {S(26.2, 24.6), S(26.2, 0)}}, hold = {Sam = "Fork"}, canopy = 0}); faces(K, {Mom = "stare", Sam = "worried"}); FT.ghost("Mom", 0.7); FT.clinging(1); FT.plate("knees", "Mom") end,
		run = function(K, S_)
			S_.at(0.68, function() K.sit("Sam", PORCH_SAM, toStreet(PORCH_SAM)) end)
			cue(K, S_, "Sam", at(25, "ate", 2.8), nil, "suspicious", "reach")
		end,
		beats = CAM[25]}, AFTER),
	[26] = L({
		setup = function(K) stage(K, porchPair(K, {canopy = 0})); faces(K, {Mom = "stare", Sam = "worried"}); FT.ghost("Mom", 0.55); FT.lastLeaf(1.5, at(26, "floated", 3.4) - 1.5, 1.4) end,
		run = function(K, S_) cue(K, S_, "Sam", at(26, "floated", 3.4), nil, "shocked") end,
		beats = CAM[26]}, AFTER),
	[27] = L({
		setup = function(K) stage(K, porchPair(K, {canopy = 0})); faces(K, {Mom = "stare", Sam = "worried"}); FT.ghost("Mom", 0.55); FT.clinging(1) end,
		run = function(K, S_)
			for i = 1, 7 do S_.at(0.1 + i * 0.12, function() FT.ghost("Mom", 0.55 - i * 0.08) end) end
			cue(K, S_, "Mom", 1.0, nil, "shocked"); cue(K, S_, "Sam", 1.2, nil, "smile")
		end,
		beats = CAM[27]}, AFTER),
	[28] = L({
		setup = function(K) stage(K, porchPair(K, {canopy = 0})); faces(K, {Mom = "worried", Sam = "sad"}); FT.clinging(1) end,
		run = function(K, S_) cue(K, S_, "Sam", 0.8, nil, "smile") end,
		beats = CAM[28]}, AFTER),
	[29] = L({
		setup = function(K) stage(K, porchPair(K, {canopy = 0, board = {"1  2  4\n8  16", "he laughs over there ♡"}})); faces(K, {Mom = "sad", Sam = "suspicious"}); FT.clinging(1) end,
		run = function(K, S_) cue(K, S_, "Sam", 0.3, nil, "shocked", "lookback") end,
		beats = CAM[29]}, AFTER),
	[30] = L({
		setup = function(K) stage(K, porchPair(K, {canopy = 0, board = {"1  2  4\n8  16", "he laughs over there ♡"}})); faces(K, {Mom = "smile", Sam = "sad"}); FT.clinging(1) end,
		run = function(K, S_) cue(K, S_, "Mom", 1.0, nil, "sad"); cue(K, S_, "Mom", at(30, "still", 2.6), nil, "cry") end,
		beats = CAM[30]}, AFTER),
	[31] = L({
		setup = function(K) stage(K, porchPair(K, {canopy = 0})); faces(K, {Mom = "cry", Sam = "sad"}); FT.clinging(1) end,
		run = function(K, S_)
			cue(K, S_, "Sam", at(31, "almost", 2.6), nil, "smile", "reach"); cue(K, S_, "Mom", at(31, "almost", 2.6) + 0.5, nil, "smile", "reach")
		end,
		beats = CAM[31]}, AFTER),
	[32] = L({
		setup = function(K) stage(K, porchPair(K, {at = {Juno = {S(6, 19), S(20, 22)}}, canopy = 0})); faces(K, {Mom = "smile", Sam = "shocked", Juno = "smile"}); FT.clinging(1); K.pose("Juno", "carry", 0); FT.carry("Cake", "Juno") end,
		run = function(K, S_) walk(K, S_, 0.4, "Juno", S(16.6, 22.4), 6); cue(K, S_, "Sam", 1.0, nil, "glee"); S_.at(at(32, "holding", 2.4), function() K.turn("Juno", S(17.5, 4)) end) end,
		beats = CAM[32]}, AFTER),
	[33] = L({
		setup = function(K) local o = porchPair(K, {canopy = 0}); o.sit.Juno = {PORCH_JUNO, toStreet(PORCH_JUNO)}; stage(K, o); faces(K, {Mom = "laugh", Sam = "glee", Juno = "laugh"}); FT.plate("step") end,
		run = function(K, S_) cue(K, S_, "Sam", 0.5, nil, "laugh", "reach"); S_.at(0.7, function() FT.sprout(3, 0.5) end); S_.at(at(33, "tree", 1.4), function() FT.board("LEAVES\n4") end) end,
		beats = CAM[33]}, AFTER),
	[34] = L({
		setup = function(K) local o = porchPair(K, {canopy = 0}); o.sit.Juno = {PORCH_JUNO, toStreet(PORCH_JUNO)}; stage(K, o); faces(K, {Mom = "smile", Sam = "glee", Juno = "laugh"}); FT.clinging(3); FT.frosting("Juno") end,
		run = function(K, S_) cue(K, S_, "Juno", 0.8, nil, "glee"); cue(K, S_, "Sam", 0.6, nil, "laugh") end,
		beats = CAM[34]}, AFTER),
	[35] = L({
		setup = function(K) stage(K, {plate = "juno"}) end,
		run = function(K, S_)
			S_.at(0.5, function()   -- one big leaf lets go of Juno's tree
				local m = FT.lastLeaf(3.2, 0.2, 0.1, -38, 23.5); m.Name = "FallingJuno"
			end)
		end,
		beats = CAM[35]}, UNEASY),
	[36] = L({
		setup = function(K) stage(K, {at = {Juno = {S(16, 20), S(14, 2)}, Sam = {S(21, 21), S(18, 3)}}}); faces(K, {Juno = "shocked", Sam = "worried"}); K.pose("Juno", "carry", 0); FT.carry("Cake", "Juno"); FT.frosting("Juno") end,
		run = function(K, S_)
			S_.at(at(36, "we", 1.4), function() K.turn("Juno", S(-20, 20)); K.turn("Sam", S(-20, 21)); task.spawn(K.walk, "Juno", S(-6, 20), 12); task.spawn(K.walk, "Sam", S(-1, 21), 12) end)
		end,
		beats = CAM[36]}, UNEASY),
	[37] = L({beat = "ending",
		setup = function(K) stage(K, {at = {Sam = {S(3.5, 20), S(3.5, 0)}}}); K.face("Sam", "worried", 0) end,
		run = function(K, S_) cue(K, S_, "Sam", 1.2, nil, "suspicious", "reach"); cue(K, S_, "Sam", at(37, "tonight", 3.0), "tilt", "stare") end,
		beats = CAM[37]}, UNEASY),
}

-- the porch board follows the story (lines that write their own text are not listed)
for line, text in pairs({[22] = "5", [23] = "5", [24] = "2", [25] = "1", [26] = "1", [27] = "1", [28] = "1", [31] = "1", [32] = "1", [33] = "1", [34] = "4", [35] = "4", [36] = "4", [37] = "4"}) do
	local spec = SPEC[line]
	local setup0 = spec.setup
	spec.setup = function(K, S_) setup0(K, S_); FT.board("LEAVES\n" .. text) end
end

-- every quoted line: the speaker's mouth follows the voice (lip-sync clips from quotes.py)
for line, quotes in pairs(TALK) do
	local spec = SPEC[line]
	local run0 = spec.run
	spec.run = function(K, S_)
		for _, q in ipairs(quotes) do S_.at(q[2], function() if K.actor(q[1]) then K.talk(q[1], q[3], q[4]) end end) end
		if run0 then run0(K, S_) end
	end
end
return SPEC
