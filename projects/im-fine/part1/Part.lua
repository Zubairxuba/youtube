-- "I'm Fine" (44 lines). Sets: IF bedroom + Mom's doorway, RC kitchen, MN Birch Street (night, flood, crowd). See roblox/src/IF.lua.
-- Camera side is -z in every set, so screen-right = -x. Beat lists cycle if a line has more beats than cameras.
local V3 = Vector3.new
local RS = game:GetService("ReplicatedStorage")
local IF = require(RS:WaitForChild("IF"))
local RC = require(RS:WaitForChild("RC"))
local Bd, Hl, Kt, St = IF.Bd, IF.Hl, IF.Kt, IF.St

local function sunOff()
	local L = game:GetService("Lighting")
	local sky = L:FindFirstChildOfClass("Sky"); if sky then sky.CelestialBodiesShown = false end
	local sr = L:FindFirstChildOfClass("SunRaysEffect"); if sr then sr.Intensity = 0 end
	local at = L:FindFirstChildOfClass("Atmosphere"); if at then at.Glare = 0 end
end
local function hideNames()
	for _, m in ipairs(workspace.Cast:GetChildren()) do local h = m:FindFirstChildOfClass("Humanoid"); if h then h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end end
end
-- o.at = actors on stage {pos, look}; every other key is set state (IF.reset first, so every line is self-contained)
local function stage(K, o)
	sunOff(); hideNames(); RC.bowl(false)
	for _, c in ipairs(workspace.FX:GetChildren()) do c:Destroy() end
	IF.dress(); IF.reset(o)
	local names = {}
	for n in pairs(o.at or {}) do names[#names + 1] = n end
	K.only(table.unpack(names))
	for n, p in pairs(o.at or {}) do K.place(n, p[1], p[2]); K.noFidget(n); K.anim(n, "idle", 0) end
	for n, f in pairs(o.faces or {}) do K.face(n, f, 0) end
	for n, p in pairs(o.poses or {}) do K.pose(n, p, 0) end
end
local function cue(K, S_, who, t, anim, face, pose)
	S_.at(math.max(0, t), function()
		if not K.actor(who) then return end
		if anim then K.anim(who, anim, 0.15) end
		if face then K.face(who, face, 0.2) end
		if pose then K.pose(who, pose ~= "none" and pose or nil, 0.25) end
	end)
end
local function walk(K, S_, t, who, to, speed) S_.at(t, function() task.spawn(K.walk, who, to, speed or 7) end) end
local function fx(S_, t, f) S_.at(math.max(0, t), f) end

-- camera helpers
local function X(t, extra) for k, v in pairs(extra or {}) do t[k] = v end return t end
local function close(a, e) return X({frame = "close", actor = a, move_strength = 0.18}, e) end
local function med(a, e) return X({frame = "medium", actor = a, move_strength = 0.24}, e) end
local function full(a, e) return X({frame = "full", actor = a}, e) end
local function ext(a, e) return X({frame = "extreme", actor = a, move_strength = 0.14}, e) end
local function two(a, b, e) return X({frame = "medium", actors = {a, b}, side = V3(0, 0, -1), move_strength = 0.2}, e) end
local FRONT = V3(0.08, 0.1, -1)
local function ins(focus, e) return X({frame = "insert", focus = focus, from = FRONT, move = "push_in", move_strength = 0.24, dist = 1.15}, e) end
-- hand keyframes in a set's own coordinates: {pos, look, fov} -> {pos, look, fov}
local function key(F, a, b)
	return {{0, F(a[1], a[2], a[3]), F(a[4], a[5], a[6]), a[7]}, {1, F(b[1], b[2], b[3]), F(b[4], b[5], b[6]), b[7]}}
end
local function L(t, e) for k, v in pairs(e or {}) do t[k] = v end return t end
local DINNER, DARK, MORN, DAY, BED, DOOR, NIGHT, RAIN = {look = "if_dinner"}, {look = "if_midnight"}, {look = "if_morning"}, {look = "if_day"}, {look = "if_bed"}, {look = "if_door"}, {look = "if_street"}, {look = "if_rain"}

--<TIMING>
local CUE = {
	[1] = {["doubles"] = 1.59, ["midnight"] = 2.01},
	[2] = {["fine"] = 1.92},
	[3] = {["two"] = 1.40, ["toothache"] = 1.94, ["twice"] = 2.76},
	[4] = {["give"] = 2.09, ["equal"] = 3.15},
	[5] = {["hiding"] = 1.96},
	[6] = {["gumball"] = 1.80},
	[7] = {["two"] = 0.71, ["four"] = 1.24, ["monday"] = 1.49, ["five"] = 2.14},
	[8] = {["fell"] = 0.70, ["snapped"] = 1.53},
	[9] = {["hurts"] = 1.62, ["give"] = 2.84},
	[10] = {["half"] = 0.32, ["quarter"] = 0.83, ["nothing"] = 1.69},
	[11] = {["best"] = 1.27},
	[12] = {["long"] = 1.65},
	[14] = {["wednesday"] = 1.15, ["friday"] = 1.88, ["plate"] = 3.12},
	[15] = {["peeked"] = 0.77, ["arm"] = 2.11},
	[16] = {["black"] = 0.03, ["shoulder"] = 1.48},
	[17] = {["dropped"] = 0.54, ["math"] = 1.67},
	[18] = {["took"] = 0.42, ["hid"] = 1.90},
	[19] = {["sixty-four"] = 1.01, ["kill"] = 3.00},
	[20] = {["eleven"] = 0.37, ["give"] = 1.80},
	[21] = {["yanked"] = 0.19, ["kill"] = 1.77},
	[22] = {["equal"] = 2.33},
	[23] = {["split"] = 0.15, ["bruise"] = 2.40},
	[24] = {["thirty-two"] = 0.79},
	[25] = {["opened"] = 0.19, ["pour"] = 1.45},
	[26] = {["rolled"] = 0.76, ["porch"] = 1.94, ["snapped"] = 2.44},
	[28] = {["stumbled"] = 0.24, ["fine"] = 2.77},
	[29] = {["eleven"] = 0.36, ["pain"] = 1.88},
	[31] = {["fine"] = 1.39, ["scared"] = 2.12},
	[32] = {["froze"] = 0.36},
	[33] = {["doubles"] = 1.01, ["forever"] = 2.93},
	[34] = {["chin"] = 0.26, ["one"] = 1.28},
	[35] = {["hurts"] = 0.26},
	[36] = {["give"] = 0.12, ["leo"] = 1.16, ["juno"] = 1.59, ["street"] = 2.50},
	[37] = {["black"] = 0.97, ["purple"] = 1.38, ["pink"] = 1.98},
	[38] = {["ow"] = 1.31},
	[39] = {["lied"] = 0.14, ["midnight"] = 1.55, ["scared"] = 2.41},
	[40] = {["pulled"] = 0.11, ["give"] = 1.02},
	[41] = {["rains"] = 0.69, ["arm"] = 2.21},
	[42] = {["asked"] = 0.65, ["thought"] = 2.34},
	[43] = {["not"] = 0.28, ["smiled"] = 1.04, ["give"] = 1.40},
	[44] = {["hiding"] = 1.32},
}
local TALK = {
	[2] = {{"Mom", 1.74, 0.46, "fn2_1"}},
	[4] = {{"Juno", 2.09, 0.70, "fn4_1"}},
	[5] = {{"Mom", 1.53, 0.64, "fn5_1"}},
	[6] = {{"Sam", 0.24, 0.48, "fn6_1"}},
	[9] = {{"Sam", 1.37, 0.62, "fn9_1"}, {"Mom", 2.84, 0.34, "fn9_2"}},
	[13] = {{"Sam", 0.09, 0.51, "fn13_1"}, {"Mom", 1.19, 0.69, "fn13_2"}},
	[20] = {{"Sam", 0.95, 0.34, "fn20_1"}, {"Sam", 1.80, 0.27, "fn20_2"}},
	[21] = {{"Mom", 1.06, 2.18, "fn21_1"}},
	[28] = {{"Mom", 1.08, 0.85, "fn28_1"}, {"Mom", 2.44, 0.46, "fn28_2"}},
	[31] = {{"Sam", 0.12, 0.43, "fn31_1"}, {"Sam", 0.65, 1.97, "fn31_2"}},
	[35] = {{"Mom", 0.12, 0.53, "fn35_1"}, {"Mom", 1.24, 1.30, "fn35_2"}},
	[36] = {{"Sam", 0.12, 0.57, "fn36_1"}},
	[38] = {{"Otto", 1.31, 0.40, "fn38_1"}},
	[39] = {{"Sam", 0.04, 0.46, "fn39_1"}, {"Sam", 2.04, 0.94, "fn39_2"}},
	[40] = {{"Mom", 1.02, 0.34, "fn40_1"}},
	[41] = {{"Leo", 2.02, 0.92, "fn41_1"}},
	[43] = {{"Mom", 0.28, 0.28, "fn43_1"}, {"Sam", 1.40, 0.60, "fn43_2"}},
}
--</TIMING>
local function at(line, name, default) return (CUE[line] and CUE[line][name]) or default end
local function talk(K, S_)
	for _, q in ipairs(TALK[S_.line] or {}) do S_.at(q[2], function() K.talk(q[1], q[3], q[4]) end) end
end

-- standing spots
local function spot(F, x, z, lx, lz, y) return {F(x, y or 0, z), F(lx or x, y or 0, lz or (z - 20))} end
local MOM_KIT = spot(Kt, -4.4, 0.6, 0.5, -6)
local SAM_SEAT = {Kt(0, 1.9, 3.7), Kt(0, 1.9, -8)}
local function sit(K, name, seat) K.sit(name, seat[1], seat[2]) end
local function near(K, name, pos, look)
	K.place(name, pos, look); K.noFidget(name)
	local m = K.actor(name); local r = m.HumanoidRootPart
	local p = V3(pos.X, r.Position.Y, pos.Z)
	r.Anchored = true
	m:PivotTo(CFrame.lookAt(p, V3(look.X, p.Y, look.Z)) * r.CFrame:ToObjectSpace(m:GetPivot()))
end
local PORCH_MOM = spot(St, 22.6, 26.4, 21.5, 12)
local PORCH_SAM = spot(St, 18.4, 24.4, 21, 14)
local STREET = {porch = true, crowd = "own", flood = "settled", clock = "11:58", arm = 1, armCount = 1}   -- her black hand shows until the fade
local function with(base, extra) local t = table.clone(base); for k, v in pairs(extra) do t[k] = v end return t end

local CAM = {
	[1] = {key(Kt, {-0.7, 4.2, -10.0, -0.9, 6.0, 2, 52}, {-0.7, 4.3, -8.8, -0.8, 5.9, 2, 49}), key(Kt, {0.5, 4.6, -8.4, 0.0, 4.9, -0.6, 41}, {0.4, 4.6, -7.8, 0.0, 4.9, -0.6, 39}), key(Kt, {-3.0, 4.4, -8.6, -0.5, 4.4, -0.6, 38}, {-2.6, 4.4, -7.6, -0.5, 4.5, -0.6, 34})},
	[2] = {close("Mom", {angle = "eye_level", move = "push_in", move_strength = 0.26}), close("Mom", {angle = "three_quarter", dist = 1.15})},
	[3] = {ins("FM_Bills", {from = V3(0, 0.9, -1), dist = 1.15}), ins("FM_Bills", {from = V3(0.3, 1.1, -1), dist = 1.0}), close("Sam", {angle = "eye_level"}), ext("Sam", {angle = "three_quarter"})},
	[4] = {full("Sam", {actors = {"Juno", "Sam", "Leo"}, angle = "eye_level"}), close("Juno", {angle = "three_quarter"}), two("Sam", "Leo")},
	[5] = {two("Mom", "Sam", {angle = "eye_level"}), close("Mom", {angle = "low", move = "push_in", move_strength = 0.26})},
	[6] = {close("Sam", {angle = "eye_level"}), key(Kt, {8.4, 5.0, -0.4, 1.4, 3.9, 3.0, 43}, {7.8, 4.8, 0.0, 1.4, 3.9, 3.0, 39})},
	[7] = {ins("FM_Under", {from = V3(0, 0.45, -1), dist = 1.0}), close("Sam", {angle = "eye_level"}), ins("FM_Tag", {dist = 1.5})},
	[8] = {full("Sam", {angle = "low", dist = 1.15}), key(St, {20, 5.5, 8, 30, 4.5, 29, 46}, {22, 4.5, 11, 29, 1.8, 28, 40}), close("Sam", {angle = "eye_level"})},
	[9] = {close("Sam", {angle = "eye_level"}), close("Mom", {angle = "three_quarter"}), two("Sam", "Mom")},
	[10] = {ins("FM_Tag", {dist = 1.4}), close("Sam", {angle = "eye_level"})},
	[11] = {full("Sam", {angle = "eye_level", move = "track"}), med("Sam", {angle = "low"})},
	[12] = {med("Mom", {angle = "eye_level"}), close("Mom", {angle = "three_quarter"})},
	[13] = {close("Sam", {angle = "three_quarter"}), close("Mom", {angle = "eye_level"})},
	[14] = {close("Mom", {angle = "eye_level"}), ins("FM_Day", {dist = 1.35}), med("Mom", {angle = "three_quarter"}), ins("FM_Shards", {from = V3(0, 1.1, -1), dist = 1.3})},
	[15] = {key(Hl, {3.8, 6.2, -11, -0.2, 4.2, 4, 46}, {3.0, 5.8, -9.4, -0.4, 4.2, 4, 42}), key(Hl, {-2.8, 5.2, -5.0, 0.2, 4.0, 6, 34}, {-2.2, 5.0, -3.6, 0.2, 4.0, 6, 29})},
	[16] = {key(Hl, {-1.4, 4.4, -2.2, -0.3, 3.8, 6.4, 28}, {-1.0, 4.9, -1.2, -0.2, 4.4, 6.4, 25}), close("Mom", {angle = "three_quarter"})},
	[17] = {close("Sam", {angle = "eye_level", move_strength = 0.28}), ins("FM_Note", {dist = 1.2})},
	[18] = {two("Sam", "Mom"), med("Mom", {angle = "low", dist = 1.15})},
	[19] = {ins("FM_Note", {dist = 1.1}), ins("FM_Note", {dist = 0.92, move_strength = 0.28}), close("Sam", {angle = "three_quarter", move = "push_in", move_strength = 0.26})},
	[20] = {ins("FM_BedClock", {dist = 1.25}), key(Hl, {4.8, 5.0, 6.8, -1.2, 4.2, 3.0, 36}, {4.0, 4.8, 6.6, -1.0, 4.2, 3.1, 32})},
	[21] = {med("Mom", {angle = "eye_level"}), close("Mom", {angle = "three_quarter", move = "push_in", move_strength = 0.26}), two("Mom", "Sam")},
	[22] = {close("Sam", {angle = "eye_level"}), ins("FM_Note", {dist = 1.15})},
	[23] = {ins("FM_Note", {dist = 1.2}), med("Sam", {angle = "low"})},
	[24] = {key(Bd, {-3, 8.5, -13, 4, 3.2, 8, 55}, {1, 6.2, -8, 5, 3.0, 8, 50}), ins("FM_Tag", {dist = 1.4})},
	[25] = {key(Bd, {2.0, 6.4, -1.5, 8.2, 5.2, 13, 46}, {4.2, 6.0, 1.5, 8.4, 5.8, 13, 40}), key(St, {38, 5.0, 6, 24, 6.4, 33, 50}, {34, 3.8, 9, 24, 5.4, 32, 46})},
	[26] = {key(St, {48, 2.2, 12, 26, 2.6, 16, 55}, {40, 2.0, 8, 22, 2.4, 18, 55}), key(St, {8, 6.0, 0, 22, 5.0, 33, 52}, {11, 5.6, 5, 23, 5.0, 33, 46})},
	[27] = {key(St, {22, 7.6, 26.6, 14, 2.5, 8, 60}, {21, 6.4, 25, 13, 3.0, 8, 55}), close("Otto", {angle = "eye_level"}), med("Leo", {angle = "three_quarter", move = "track"})},
	[28] = {full("Mom", {angle = "eye_level"}), close("Mom", {angle = "low"}), close("Mom", {angle = "eye_level"})},
	[29] = {ins("FM_PostClock", {dist = 1.2, move_strength = 0.3}), close("Sam", {angle = "eye_level"})},
	[30] = {close("Sam", {angle = "eye_level", move_strength = 0.3})},
	[31] = {close("Sam", {angle = "eye_level"}), two("Sam", "Mom", {angle = "eye_level"}), close("Sam", {angle = "three_quarter"})},
	[32] = {close("Mom", {angle = "eye_level", move = "push_in", move_strength = 0.26}), ext("Mom", {angle = "three_quarter", move = "push_in", move_strength = 0.26})},
	[33] = {med("Sam", {angle = "low", dist = 1.25, move = "push_in", move_strength = 0.26}), full("Sam", {angle = "eye_level", dist = 1.15, move = "push_in", move_strength = 0.26})},
	[34] = {close("Mom", {angle = "eye_level", move_strength = 0.3}), ins("FM_PostClock", {dist = 1.05})},
	[35] = {close("Mom", {angle = "three_quarter"}), key(St, {20.6, 4.4, 17.6, 22.2, 3.4, 26.4, 31}, {21.0, 4.2, 19.4, 22.2, 3.5, 26.4, 28})},
	[36] = {close("Sam", {angle = "eye_level"}), key(St, {22.0, 4.8, 15.2, 15.8, 3.9, 21.4, 39}, {21.2, 4.7, 15.8, 15.8, 3.9, 21.4, 36}), key(St, {22.4, 4.8, 12.6, 24.7, 3.8, 20.4, 40}, {22.8, 4.7, 14.0, 24.8, 3.9, 20.4, 37}),
		key(St, {22, 7.4, 26.6, 12, 2.5, 8, 55}, {20.5, 6.2, 24.5, 11, 2.8, 9, 50})},
	[37] = {key(St, {20.2, 4.8, 17.0, 21.7, 4.0, 26.4, 36}, {20.6, 4.6, 18.8, 21.5, 3.9, 26.4, 32}), close("Mom", {angle = "eye_level"})},
	[38] = {key(St, {22, 7.6, 26.6, 31, 2.0, 6, 60}, {23, 6.6, 25, 31, 2.4, 6, 55}), close("Otto", {angle = "low"}), med("Leo", {angle = "eye_level"})},
	[39] = {close("Sam", {angle = "eye_level"}), ins("FM_PostClock", {dist = 1.2}), close("Sam", {angle = "eye_level"})},
	[40] = {key(St, {21.2, 4.6, 14.5, 21.1, 3.6, 25.8, 34}, {21.1, 4.4, 17.0, 21.0, 3.6, 25.8, 29})},
	[41] = {key(St, {6, 9, 4, 20, 3, 18, 58}, {10, 6.5, 8, 20, 3, 19, 52}), two("Leo", "Juno", {angle = "eye_level"}), close("Otto", {angle = "three_quarter"})},
	[42] = {two("Mom", "Sam", {angle = "eye_level", move = "push_in", move_strength = 0.1}), close("Mom", {angle = "eye_level", move = "push_in", move_strength = 0.26})},
	[43] = {close("Mom", {angle = "three_quarter", move = "push_in", move_strength = 0.26}), close("Sam", {angle = "eye_level", move = "push_in", move_strength = 0.26}), two("Sam", "Mom")},
	[44] = {close("Sam", {angle = "eye_level", move_strength = 0.28}), key(Kt, {8.4, 5.0, -0.4, 1.4, 3.9, 3.0, 45}, {7.8, 4.8, 0.0, 1.4, 3.8, 3.0, 40})},
}

local SPEC = {
	SET_KEEP = {"Street", "IF", "KitchenRC"},
	CLIENT = function() IF.client() end,

	---------------------------------------------------------------- HOOK: midnight, and the dark spreads up Mom's arm
	[1] = L({beat = "hook",
		setup = function(K) stage(K, {clock = "11:59", at = {Mom = spot(Kt, -0.2, -0.6, 0.8, -8)}, faces = {Mom = "worried"}, poses = {Mom = "showL"}, arm = 1, armCount = 2}) end,
		run = function(K, S_)
			fx(S_, 0.3, function() IF.clock("12:00") end)
			fx(S_, 2.15, function() IF.arm("Mom", 1, 3, 0.3) end)
			cue(K, S_, "Mom", 1.2, nil, "scared"); cue(K, S_, "Mom", 2.2, nil, "shocked")
		end, beats = CAM[1]}, DARK),
	[2] = L({
		setup = function(K) stage(K, {clock = "12:00", at = {Mom = spot(Kt, -1.6, -0.4, 0.4, -8)}, faces = {Mom = "worried"}, arm = 1, armCount = 1}) end,
		run = function(K, S_)
			cue(K, S_, "Mom", at(2, "fine", 1.6) - 0.5, nil, "glee", "sleeves")
		end, beats = CAM[2]}, DARK),
	---------------------------------------------------------------- the rule
	[3] = L({
		setup = function(K) stage(K, {bills = 1, clock = "7:00", at = {Sam = spot(Bd, 0.6, 2.4, -1.5, -8)}, faces = {Sam = "suspicious"}}) end,
		run = function(K, S_)
			fx(S_, at(3, "two", 1.4) - 0.1, function() IF.bills(2) end)
			local th = at(3, "toothache", 2.4)
			fx(S_, math.max(0.4, th - 0.5), function() IF.cheek(0.55) end); cue(K, S_, "Sam", th - 0.2, nil, "grimace", "reach")
			local tw = at(3, "twice", 3.6)
			fx(S_, tw - 0.1, function() IF.cheek(0.95) end); cue(K, S_, "Sam", tw, nil, "shocked", "flinch")
		end, beats = CAM[3]}, MORN),
	[4] = L({
		setup = function(K) stage(K, {clock = "7:00", cheek = 0.95, at = {Sam = spot(Bd, 0, 2.2, 0, -8), Juno = spot(Bd, 4.4, 2.6, 0, -3), Leo = spot(Bd, -4.4, 2.6, 0, -3)},
			faces = {Sam = "grimace", Juno = "worried", Leo = "worried"}}) end,
		run = function(K, S_)
			cue(K, S_, "Sam", 0.3, "point2", "worried")
			local g = at(4, "give", 2.4)
			cue(K, S_, "Juno", g - 0.2, "agree", "glee"); cue(K, S_, "Leo", g + 0.15, nil, "glee", "carry")
			local e = at(4, "equal", 3.8)
			fx(S_, e - 0.25, function() IF.cheek(0.45); IF.cheek(0.45, "Juno"); IF.cheek(0.45, "Leo") end)
			cue(K, S_, "Sam", e, nil, "glee", "none"); cue(K, S_, "Juno", e + 0.1, nil, "grimace"); cue(K, S_, "Leo", e + 0.1, nil, "grimace")
		end, beats = CAM[4]}, MORN),
	---------------------------------------------------------------- dinner, and the gumballs
	[5] = L({
		setup = function(K) stage(K, {clock = "6:00", at = {Mom = MOM_KIT, Sam = {SAM_SEAT[1], SAM_SEAT[2]}}, faces = {Mom = "suspicious", Sam = "neutral"}}); sit(K, "Sam", SAM_SEAT) end,
		run = function(K, S_) cue(K, S_, "Mom", 0.2, nil, nil, "reach"); cue(K, S_, "Mom", at(5, "hiding", 2.4), nil, "smirk") end, beats = CAM[5]}, DINNER),
	[6] = L({
		setup = function(K) stage(K, {clock = "6:00", at = {Mom = MOM_KIT, Sam = {SAM_SEAT[1], SAM_SEAT[2]}}, faces = {Mom = "suspicious", Sam = "awkward"}}); sit(K, "Sam", SAM_SEAT) end,
		run = function(K, S_) cue(K, S_, "Sam", 0.1, nil, "glee", "shakeL"); cue(K, S_, "Sam", 0.45, nil, nil, "shakeR"); cue(K, S_, "Sam", at(6, "gumball", 2.4) - 0.2, nil, "smirk", "none") end, beats = CAM[6]}, DINNER),
	[7] = L({
		setup = function(K) stage(K, {gums = 1, tag = "1", at = {Sam = spot(Bd, 2.2, 5.0, -4, 5.5)}, faces = {Sam = "glee"}, poses = {Sam = "kneel"}}) end,
		run = function(K, S_)
			fx(S_, at(7, "two", 0.7), function() IF.gums(2, "2") end)
			fx(S_, at(7, "four", 1.4), function() IF.gums(4, "4") end)
			local m = at(7, "monday", 2.0)
			fx(S_, m, function() IF.gums(64, "64") end)
			local f = at(7, "five", 2.8)
			fx(S_, f - 0.25, function() IF.gums(150, "256") end); fx(S_, f + 0.15, function() IF.gums(260, "512") end)
			cue(K, S_, "Sam", f, nil, "laugh")
		end, beats = CAM[7]}, BED),
	---------------------------------------------------------------- the broken arm
	[8] = L({
		setup = function(K)
			stage(K, {at = {Sam = {St(29.4, 0, 29.0), St(22, 0, 10)}}, faces = {Sam = "laugh"}})
			K.sit("Sam", St(29.4, 7.4, 29.0), St(24, 7.4, 12))
		end,
		run = function(K, S_)
			local f = at(8, "fell", 1.0)
			cue(K, S_, "Sam", f - 0.15, nil, "shocked", "flinch")
			fx(S_, f, function() IF.fall("Sam", St(29.4, 9.0, 29.0), St(28.6, 2.9, 27.2), 0.55) end)
			local sn = at(8, "snapped", 2.0)
			fx(S_, f + 0.58, function() K.place("Sam", St(28.6, 0, 27.2), St(24, 0, 12)); K.noFidget("Sam"); K.pose("Sam", "kneel", 0.1); K.face("Sam", "cry", 0) end)
			fx(S_, sn, function() IF.sling(true) end)
		end, beats = CAM[8]}, DAY),
	[9] = L({
		setup = function(K) stage(K, {sling = true, clock = "8:30", at = {Sam = spot(Bd, -6.6, 5.0, -3, -6), Mom = spot(Bd, -1.6, 3.6, -4.4, -2)},
			faces = {Sam = "cry", Mom = "worried"}, poses = {Sam = "sling"}}); K.sit("Sam", Bd(-6.6, 1.9, 6.2), Bd(-3.6, 1.9, -6)); K.pose("Sam", "sling", 0) end,
		run = function(K, S_)
			local g = at(9, "give", 2.4)
			cue(K, S_, "Mom", g - 0.4, nil, "glee", "reach")
		end, beats = CAM[9]}, BED),
	[10] = L({
		setup = function(K) stage(K, {sling = true, tag = "1/2", clock = "9:00", at = {Sam = spot(Bd, -6.6, 5.0, -3, -6), Mom = spot(Bd, 1.6, 3.6, -6, 2)},
			faces = {Sam = "sad", Mom = "worried"}}); K.sit("Sam", Bd(-6.6, 1.9, 6.2), Bd(-3.6, 1.9, -6)); K.pose("Sam", "sling", 0); K.pose("Mom", "reach", 0) end,
		run = function(K, S_)
			fx(S_, at(10, "quarter", 1.2) - 0.1, function() IF.gums(0, "1/4"); IF.clock("11:00") end); cue(K, S_, "Sam", at(10, "quarter", 1.2), nil, "neutral")
			fx(S_, at(10, "nothing", 2.4) - 0.1, function() IF.gums(0, "1/64"); IF.clock("2:00") end); cue(K, S_, "Sam", at(10, "nothing", 2.4), nil, "glee", "headdown")
		end, beats = CAM[10]}, BED),
	[11] = L({
		setup = function(K) stage(K, {clock = "7:00", at = {Sam = spot(Bd, -4, 3.0, 1, -8)}, faces = {Sam = "shocked"}}) end,
		run = function(K, S_)
			walk(K, S_, 0.05, "Sam", Bd(0.6, 0, 1.0), 9)
			cue(K, S_, "Sam", 0.75, "jumpcheer", "laugh"); cue(K, S_, "Sam", at(11, "best", 1.4), "celebrate", "glee")
		end, beats = CAM[11]}, MORN),
	---------------------------------------------------------------- long sleeves
	[12] = L({
		setup = function(K) stage(K, {clock = "7:30", at = {Mom = spot(Kt, -4.6, 0.4, 0, -8)}, faces = {Mom = "neutral"}}) end,
		run = function(K, S_)
			walk(K, S_, 0.05, "Mom", Kt(-1.8, 0, -0.8), 5)
			cue(K, S_, "Mom", at(12, "long", 1.6) - 0.5, nil, "worried", "sleeves")
		end, beats = CAM[12]}, MORN),
	[13] = L({
		setup = function(K) stage(K, {clock = "7:30", at = {Sam = spot(Kt, 4.6, -1.8, -2.4, -5), Mom = spot(Kt, -4.2, -1.4, 2, -5)}, faces = {Sam = "worried", Mom = "neutral"}, poses = {Mom = "sleeves"}}) end,
		run = function(K, S_)
			local t = TALK[13] and TALK[13][2] and TALK[13][2][2] or 1.2
			cue(K, S_, "Mom", t - 0.2, nil, "glee", "none"); cue(K, S_, "Sam", t + 0.4, nil, "suspicious")
		end, beats = CAM[13]}, MORN),
	[14] = L({
		setup = function(K) stage(K, {day = "TUE", clock = "6:00", at = {Mom = spot(Kt, -3.8, -0.6, -0.6, -8)}, faces = {Mom = "glee"}, poses = {Mom = "carry"}}) end,
		run = function(K, S_)
			local w, f, p = at(14, "wednesday", 1.2), at(14, "friday", 2.4), at(14, "plate", 3.8)
			fx(S_, w - 0.1, function() IF.day("WED"); K.face("Mom", "awkward") end)
			fx(S_, f - 0.1, function() IF.day("FRI"); K.face("Mom", "sad"); K.pose("Mom", "carry", 0.1) end)
			fx(S_, p - 0.55, function() IF.plate(Kt(-3.2, 0.2, -2.2), Kt(-3.4, 3.2, -1.8)) end)
			cue(K, S_, "Mom", p - 0.35, nil, "cry", "clutch")
		end, beats = CAM[14]}, DINNER),
	---------------------------------------------------------------- the doorway
	[15] = L({
		setup = function(K) stage(K, {at = {Sam = spot(Hl, 3.4, -4.2, 0, 3), Mom = spot(Hl, 1.2, 6.4, -1.6, -4)}, faces = {Sam = "worried", Mom = "sad"}}) end,
		run = function(K, S_)
			walk(K, S_, 0.1, "Sam", Hl(2.3, 0, -2.2), 3.5)
			fx(S_, at(15, "arm", 2.4) - 0.5, function() IF.arm("Mom", 1, 1, 0.3) end)
			cue(K, S_, "Mom", 0.4, nil, nil, "clutch")
		end, beats = CAM[15]}, DOOR),
	[16] = L({
		setup = function(K) stage(K, {arm = 1, armCount = 1, at = {Sam = spot(Hl, 4.6, -2.8, 1, 5), Mom = spot(Hl, 1.2, 6.4, -1.6, -4)}, faces = {Sam = "scared", Mom = "sad"}}) end,
		run = function(K, S_)
			local b, sh = at(16, "black", 0.3), at(16, "shoulder", 2.0)
			fx(S_, b + 0.2, function() IF.arm("Mom", 1, 2, 0.35) end); fx(S_, sh - 0.35, function() IF.arm("Mom", 1, 3, 0.35) end)
			cue(K, S_, "Mom", sh, nil, "cry", "headdown")
		end, beats = CAM[16]}, DOOR),
	[17] = L({
		setup = function(K) stage(K, {note = "x2 every\nmidnight", at = {Sam = spot(Hl, -2.6, -0.8, -0.6, -8)}, faces = {Sam = "scared"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", 0.45, nil, "shocked", "flinch"); fx(S_, at(17, "math", 1.8), function() IF.note("Mon  1\nTue  2\nWed  4\n...") end) end, beats = CAM[17]}, DOOR),
	[18] = L({
		setup = function(K) stage(K, {clock = "9:00", at = {Sam = spot(Bd, -6.6, 5.0, -3, -6), Mom = spot(Bd, -1.6, 3.6, -4.4, -2)}, faces = {Mom = "worried"}})
			K.sit("Sam", Bd(-6.6, 1.9, 6.2), Bd(-3.6, 1.9, -6)); K.face("Sam", "neutral", 0); K.pose("Mom", "reach", 0) end,
		run = function(K, S_)
			local h = at(18, "hid", 1.6)
			fx(S_, math.max(0.1, at(18, "took", 0.4) - 0.15), function() IF.arm("Mom", 1, 3, 0.3) end)
			fx(S_, h - 0.25, function() IF.arm("Mom", 1, 1, 0.3) end); cue(K, S_, "Mom", h - 0.25, nil, "neutral", "sleeves")
		end, beats = CAM[18]}, BED),
	[19] = L({
		setup = function(K) stage(K, {clock = "10:45", note = "1  2  4  8\n16  32", at = {Sam = spot(Bd, -7.4, 1.4, -10, -6)}, faces = {Sam = "worried"}}) end,
		run = function(K, S_)
			fx(S_, math.max(0.1, at(19, "sixty-four", 1.4) - 0.4), function() IF.note("1 2 4 8\n16 32\n(( 64 ))") end)
			cue(K, S_, "Sam", at(19, "kill", 3.4) - 0.2, nil, "shocked", "flinch")
		end, beats = CAM[19]}, BED),
	[20] = L({
		setup = function(K) stage(K, {clock = "11:00", arm = 1, at = {Sam = spot(Hl, -2.4, -1.6, 0.6, 5), Mom = spot(Hl, 1.6, 7.0, -0.4, -2)}, faces = {Sam = "worried", Mom = "sad"}, poses = {Mom = "clutch"}}) end,
		run = function(K, S_)
			walk(K, S_, 0.8, "Sam", Hl(-0.8, 0, 3.4), 6)
			cue(K, S_, "Mom", 1.2, nil, "shocked")
			cue(K, S_, "Sam", at(20, "give", 2.6) - 0.2, nil, "suspicious", "reach")
		end, beats = CAM[20]}, DOOR),
	[21] = L({
		setup = function(K) stage(K, {arm = 1, at = {Sam = spot(Hl, -3.0, 4.6, 2.4, 6.4), Mom = spot(Hl, 2.4, 6.6, 0, -2)}, faces = {Sam = "worried", Mom = "shocked"}, poses = {Sam = "reach"}}) end,
		run = function(K, S_)
			local y = at(21, "yanked", 0.3)
			cue(K, S_, "Mom", y, nil, "angry", "sleeves"); fx(S_, y + 0.15, function() IF.arm("Mom", 1, 1, 0.35) end)
			cue(K, S_, "Mom", at(21, "kill", 2.0), nil, "cry"); cue(K, S_, "Sam", y + 0.3, nil, "shocked", "none")
		end, beats = CAM[21]}, DOOR),
	---------------------------------------------------------------- the loophole
	[22] = L({
		setup = function(K) stage(K, {clock = "11:15", note = "HALF = too big", at = {Sam = spot(Bd, -7.4, 1.4, -7, -6)}, faces = {Sam = "sad"}}) end,
		run = function(K, S_)
			local e = at(22, "equal", 2.4)
			cue(K, S_, "Sam", e - 0.5, nil, "suspicious", "lookup"); fx(S_, e - 0.1, function() IF.note("NOT half.\nEQUAL piece!") end); cue(K, S_, "Sam", e + 0.2, nil, "smirk", "none")
		end, beats = CAM[22]}, BED),
	[23] = L({
		setup = function(K) stage(K, {clock = "11:20", note = "64 ÷ 300 = ?", at = {Sam = spot(Bd, -7.4, 1.4, -7, -6)}, faces = {Sam = "smirk"}}) end,
		run = function(K, S_)
			fx(S_, at(23, "bruise", 2.4) - 0.15, function() IF.note("64 ÷ 300 =\na BRUISE") end)
			cue(K, S_, "Sam", at(23, "bruise", 2.4), "point2", "glee")
		end, beats = CAM[23]}, BED),
	[24] = L({
		setup = function(K) stage(K, {gums = 260, tag = "32,768", mountain = true, clock = "11:25", at = {Sam = spot(Bd, 2.8, 2.4, -1, -8)}, faces = {Sam = "glee"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", 0.2, "celebrate", "laugh") end, beats = CAM[24]}, BED),
	[25] = L({
		setup = function(K) stage(K, {gums = 40, tag = "32,768", porch = false, clock = "11:30", at = {Sam = spot(Bd, 6.6, 11.6, 9, 20)}, faces = {Sam = "glee"}}) end,
		run = function(K, S_)
			local o, p = at(25, "opened", 0.3), at(25, "pour", 1.8)
			cue(K, S_, "Sam", o, nil, nil, "grab"); fx(S_, o + 0.15, function() IF.windowOpen(0.5) end)
			fx(S_, math.max(o + 0.7, p - 0.5), function() IF.flood("pour") end)
		end, beats = CAM[25]}, NIGHT),
	[26] = L({
		setup = function(K) stage(K, {clock = "11:35", flood = "keep"}) end,
		run = function(K, S_) fx(S_, at(26, "porch", 2.0) - 0.15, function() IF.porch(true) end) end, beats = CAM[26]}, NIGHT),
	[27] = L({
		setup = function(K) stage(K, with(STREET, {clock = "11:45", at = {Leo = spot(St, 6, 22.6, 22, 24), Juno = spot(St, 9.4, 19.8, 22, 24)}, faces = {Leo = "shocked", Juno = "worried"}})) end,
		run = function(K, S_)
			walk(K, S_, 0.1, "Leo", St(15.6, 0, 22.6), 6); walk(K, S_, 0.3, "Juno", St(15.2, 0, 19.2), 5)
			K.place("Otto", St(24.4, 0, 20.4), St(23, 0, 32)); K.noFidget("Otto"); K.face("Otto", "shocked", 0); K.pose("Otto", "lookup", 0)
		end, beats = CAM[27]}, NIGHT),
	[28] = L({
		setup = function(K) stage(K, with(STREET, {armCount = 3, at = {Mom = spot(St, 22.2, 31.0, 21, 12), Sam = PORCH_SAM}, faces = {Mom = "sad", Sam = "worried"}, poses = {Mom = "clutch"}})) end,
		run = function(K, S_)
			walk(K, S_, 0.1, "Mom", PORCH_MOM[1], 4.5)
			local f = at(28, "fine", 3.6)
			cue(K, S_, "Mom", at(28, "stumbled", 0.4) + 0.9, nil, "glee", "sleeves"); fx(S_, 1.5, function() IF.arm("Mom", 1, 1, 0.3) end)
			cue(K, S_, "Mom", f + 0.4, nil, "awkward", "none")
		end, beats = CAM[28]}, NIGHT),
	[29] = L({
		setup = function(K) stage(K, with(STREET, {clock = "11:58", at = {Mom = PORCH_MOM, Sam = PORCH_SAM}, faces = {Mom = "awkward", Sam = "worried"}})) end,
		run = function(K, S_) cue(K, S_, "Sam", at(29, "pain", 2.4), nil, "sad", "lookback") end, beats = CAM[29]}, NIGHT),
	[30] = L({
		setup = function(K) stage(K, with(STREET, {at = {Mom = PORCH_MOM, Sam = PORCH_SAM}, faces = {Mom = "awkward", Sam = "sad"}})); K.turn("Sam", St(20, 0, 12)) end,
		run = function(K, S_) cue(K, S_, "Sam", 0.35, nil, "angry") end, beats = CAM[30]}, NIGHT),
	[31] = L({
		setup = function(K) stage(K, with(STREET, {at = {Mom = PORCH_MOM, Sam = spot(St, 18.6, 25.2, 19, 12)}, faces = {Mom = "awkward", Sam = "glee"}})) end,
		run = function(K, S_)
			cue(K, S_, "Sam", at(31, "fine", 1.0), "shrug", "glee")
			cue(K, S_, "Mom", at(31, "scared", 2.8), nil, "worried")
			cue(K, S_, "Sam", at(31, "scared", 2.8) + 0.35, nil, "awkward", "sling")
		end, beats = CAM[31]}, NIGHT),
	[32] = L({
		setup = function(K) stage(K, with(STREET, {at = {Mom = PORCH_MOM, Sam = PORCH_SAM}, faces = {Mom = "worried", Sam = "awkward"}})) end,
		run = function(K, S_) cue(K, S_, "Mom", at(32, "froze", 0.3), nil, "shocked", "stiff"); cue(K, S_, "Mom", 1.8, nil, "scared") end, beats = CAM[32]}, NIGHT),
	[33] = L({
		setup = function(K) stage(K, with(STREET, {at = {Sam = spot(St, 18.4, 24.4, 19, 12)}, faces = {Sam = "awkward"}})) end,
		run = function(K, S_)
			local back = St(18.2, 6.2, 28.6)
			fx(S_, 0.05, function() IF.fear(back, 2.0) end)
			fx(S_, at(33, "doubles", 0.8), function() IF.fear(back, 3.6) end)
			fx(S_, at(33, "forever", 2.8) - 0.2, function() IF.fear(back + V3(0, 1.6, 0.8), 5.6) end)
			cue(K, S_, "Sam", at(33, "doubles", 0.8), nil, "scared"); cue(K, S_, "Sam", 2.0, nil, nil, "lookback")
		end, beats = CAM[33]}, NIGHT),
	[34] = L({
		setup = function(K) stage(K, with(STREET, {clock = "11:58", at = {Mom = PORCH_MOM, Sam = PORCH_SAM}, faces = {Mom = "worried", Sam = "scared"}})) end,
		run = function(K, S_) cue(K, S_, "Mom", 0.6, nil, "sad"); cue(K, S_, "Mom", 1.2, nil, "cry"); fx(S_, at(34, "one", 1.6) - 0.1, function() IF.clock("11:59") end) end, beats = CAM[34]}, NIGHT),
	[35] = L({
		setup = function(K) stage(K, with(STREET, {clock = "11:59", armCount = 3, at = {Mom = PORCH_MOM, Sam = PORCH_SAM}, faces = {Mom = "cry", Sam = "scared"}, poses = {Mom = "clutch"}})) end,
		run = function(K, S_) cue(K, S_, "Mom", (TALK[35] and TALK[35][2] and TALK[35][2][2] or 1.4), nil, nil, "sidehug") end, beats = CAM[35]}, NIGHT),
	[36] = L({
		setup = function(K) stage(K, with(STREET, {clock = "11:59", armCount = 3, at = {Mom = PORCH_MOM, Sam = PORCH_SAM, Leo = spot(St, 15.6, 21.4, 22, 27), Juno = spot(St, 24.8, 20.4, 22, 27)},
			faces = {Mom = "cry", Sam = "worried", Leo = "worried", Juno = "worried"}})) end,
		run = function(K, S_)
			K.turn("Leo", St(18, 0, 8)); K.turn("Juno", St(25, 0, 8))
			cue(K, S_, "Sam", at(36, "give", 0.1), nil, "angry", "reach")
			local l, j = 1.1, 1.62
			cue(K, S_, "Leo", l - 0.1, nil, "glee", "reachL"); fx(S_, l, function() K.talk("Leo", 0.7) end)
			cue(K, S_, "Juno", j - 0.1, nil, "glee", "reach"); fx(S_, j, function() K.talk("Juno", 0.7) end)
			fx(S_, 2.2, function() IF.crowd(true, "shocked"); IF.crowdHop() end)
		end, beats = CAM[36]}, NIGHT),
	[37] = L({
		setup = function(K) stage(K, with(STREET, {clock = "11:59", armCount = 3, at = {Mom = PORCH_MOM}, faces = {Mom = "cry"}})) end,
		run = function(K, S_)
			fx(S_, 0.8, function() IF.arm("Mom", 2, 3, 0.3) end)
			fx(S_, 1.35, function() IF.arm("Mom", 3, 3, 0.3) end)
			cue(K, S_, "Mom", 1.35, nil, "shocked"); cue(K, S_, "Mom", 1.9, nil, "glee")
		end, beats = CAM[37]}, NIGHT),
	[38] = L({
		setup = function(K) stage(K, with(STREET, {clock = "11:59", arm = 0, at = {Otto = spot(St, 15.4, 20.0, 18, 30), Leo = spot(St, 28.6, 20.4, 24, 30)}, faces = {Otto = "neutral", Leo = "neutral"}})) end,
		run = function(K, S_)
			local o = at(38, "ow", 1.8)
			fx(S_, o - 0.1, function() IF.crowd(true, "uhoh"); IF.crowdHop() end)
			cue(K, S_, "Otto", o - 0.1, nil, "shocked", "clutch"); cue(K, S_, "Leo", o - 0.1, "cower", "grimace")
			K.turn("Otto", St(21, 0, 34)); K.turn("Leo", St(22, 0, 34))
		end, beats = CAM[38]}, NIGHT),
	[39] = L({
		setup = function(K) stage(K, with(STREET, {clock = "11:59", arm = 0, at = {Mom = PORCH_MOM, Sam = PORCH_SAM}, faces = {Mom = "neutral", Sam = "sad"}})) end,
		run = function(K, S_) cue(K, S_, "Sam", 1.3, nil, "scared", "clutch"); cue(K, S_, "Mom", 1.0, nil, "worried", "reachL") end, beats = CAM[39]}, NIGHT),
	[40] = L({
		setup = function(K) stage(K, with(STREET, {clock = "11:59", arm = 0, at = {Mom = spot(St, 22.6, 26.0, 19, 20), Sam = spot(St, 18.4, 25.4, 22, 19)}, faces = {Mom = "sad", Sam = "cry"}}))
			near(K, "Mom", St(22.1, 0, 26.0), St(20.4, 0, 18)); near(K, "Sam", St(20.0, 0, 25.5), St(22.2, 0, 18)) end,
		run = function(K, S_)
			cue(K, S_, "Mom", at(40, "pulled", 0.3), nil, "glee", "sidehug"); cue(K, S_, "Sam", 0.45, nil, "glee")
			fx(S_, at(40, "give", 1.4) + 0.4, function() IF.clock("12:00") end); cue(K, S_, "Sam", at(40, "give", 1.4), nil, "glee")
		end, beats = CAM[40]}, NIGHT),
	---------------------------------------------------------------- rain, and the last dinner
	[41] = L({
		setup = function(K) stage(K, {rain = true, clock = "4:00", at = {Leo = spot(St, 17.2, 18.0, 15, 6), Juno = spot(St, 22.0, 18.0, 17, 6), Otto = spot(St, 27.4, 17.0, 24, 6),
			Kid1 = spot(St, 11.4, 20.6, 15, 8), Rosie = spot(St, 31.6, 21.0, 26, 8)}, faces = {Leo = "grimace", Juno = "sad", Otto = "grimace", Kid1 = "sad", Rosie = "grimace"},
			poses = {Leo = "armrub", Juno = "armrub", Otto = "armrub", Kid1 = "armrub", Rosie = "armrub"}}) end,
		run = function(K, S_)
			local a = at(41, "arm", 2.6)
			for i, n in ipairs({"Juno", "Otto", "Kid1", "Rosie"}) do fx(S_, a - 0.1 + i * 0.06, function() K.talk(n, 0.9) end) end
			cue(K, S_, "Leo", 0.8, nil, "sad", "none"); cue(K, S_, "Leo", 1.2, nil, nil, "armrub")
		end, beats = CAM[41]}, RAIN),
	[42] = L({
		setup = function(K) stage(K, {clock = "6:00", day = "SUN", at = {Mom = MOM_KIT, Sam = {SAM_SEAT[1], SAM_SEAT[2]}}, faces = {Mom = "neutral", Sam = "glee"}}); sit(K, "Sam", SAM_SEAT) end,
		run = function(K, S_) local t = at(42, "thought", 2.4); cue(K, S_, "Mom", t - 0.5, nil, "suspicious", "lookup"); cue(K, S_, "Mom", t + 0.6, nil, "sad", "headdown") end, beats = CAM[42]}, DINNER),
	[43] = L({
		setup = function(K) stage(K, {clock = "6:00", day = "SUN", at = {Mom = MOM_KIT, Sam = {SAM_SEAT[1], SAM_SEAT[2]}}, faces = {Mom = "sad", Sam = "neutral"}}); sit(K, "Sam", SAM_SEAT) end,
		run = function(K, S_)
			cue(K, S_, "Sam", at(43, "smiled", 1.2), nil, "glee"); cue(K, S_, "Sam", at(43, "give", 2.0) - 0.15, nil, "glee", "reach"); cue(K, S_, "Mom", at(43, "give", 2.0) + 0.3, nil, "glee", "reach")
		end, beats = CAM[43]}, DINNER),
	[44] = L({beat = "twist",
		setup = function(K) stage(K, {clock = "6:00", day = "SUN", secret = 1, at = {Mom = MOM_KIT, Sam = {SAM_SEAT[1], SAM_SEAT[2]}}, faces = {Mom = "neutral", Sam = "glee"}}); sit(K, "Sam", SAM_SEAT) end,
		run = function(K, S_)
			cue(K, S_, "Sam", at(44, "hiding", 1.8) - 0.3, nil, "smirk", "lookback"); cue(K, S_, "Sam", at(44, "hiding", 1.8) + 0.2, nil, nil, "none")
			fx(S_, 2.35, function() IF.secret(2) end)
		end, beats = CAM[44]}, DINNER),
}
for line, s in pairs(SPEC) do
	if type(line) == "number" then
		local run = s.run
		s.run = function(K, S_) talk(K, S_); if run then run(K, S_) end end
	end
end
return SPEC
