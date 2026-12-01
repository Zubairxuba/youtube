-- "The Slide" (38 lines, 84 beats, ~1:51). Set SL (own lot). Ages are separate actors swapped here (roblox/src/cast_slide.lua).
-- Slide runs along x: ladder +x, chute down to -x, sandbox at the foot, bench further -x. The camera side is -z (screen-right = -x).
local V3 = Vector3.new
local RS = game:GetService("ReplicatedStorage")
local SL = require(RS:WaitForChild("SL"))
local R, W = SL.R, SL.W

local function front(p) return V3(p.X, p.Y, p.Z - 20) end   -- face the camera side
local function spot(x, z) return {R(x, z), front(R(x, z))} end
local BENCH = {R(-23, 4.6), W(-23, 2.8, 5.8), front(R(-23, 4.6))}
local SANDSIT = {R(-12, 1.8), W(-12, 1.75, 2.9), front(R(-12, 1.8))}
local BOTTOM = {W(-6.4, 0.9, 6), front(R(-6.4, 6))}
local PLATFORM = {W(6.6, 7.9, 10), front(R(6.6, 10))}
local HOOK = {W(-6.7, 0.9, 5.8), front(R(-6.7, 5.8))}

local function sunOff()
	local L = game:GetService("Lighting")
	local sky = L:FindFirstChildOfClass("Sky"); if sky then sky.CelestialBodiesShown = false end
	local sr = L:FindFirstChildOfClass("SunRaysEffect"); if sr then sr.Intensity = 0 end
	local at = L:FindFirstChildOfClass("Atmosphere"); if at then at.Glare = 0 end
end
local function hideNames()
	for _, m in ipairs(workspace.Cast:GetChildren()) do local h = m:FindFirstChildOfClass("Humanoid"); if h then h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end end
end

-- o.at / o.sit / o.chute / o.stand = actors on stage; board, clock, cake, photo, truck = set state; faces = {Name = preset}
local function stage(K, o)
	sunOff(); hideNames(); SL.reset()
	for _, c in ipairs(workspace.FX:GetChildren()) do c:Destroy() end
	local names = {}
	for _, key in ipairs({"at", "sit", "chute", "stand", "pair"}) do
		for n, v in pairs(o[key] or {}) do names[#names + 1] = (key == "pair") and v or n end
	end
	K.only(table.unpack(names))
	for n, sc in pairs({Sam = 1, Leo19 = 1.22}) do if math.abs(K.actor(n):GetScale() - sc) > 0.001 then K.actor(n):ScaleTo(sc) end end
	for n, p in pairs(o.at or {}) do K.place(n, p[1], p[2]) end
	for n, p in pairs(o.sit or {}) do K.place(n, p[1], p[3]); K.sit(n, p[2], p[3]) end
	for n, p in pairs(o.chute or {}) do SL.sitOn(n, p[1], p[2]) end
	for n, p in pairs(o.stand or {}) do SL.stand(n, p[1], p[2]) end
	if o.pair then SL.pushPair(o.pair[1], o.pair[2], o.t) end
	if o.board then SL.board(o.board) end
	if o.clock then SL.clock(o.clock) end
	if o.cake then SL.cake(o.cake) end
	if o.photo then SL.photo(true) end
	if o.truck then SL.truck(true) end
	for n, f in pairs(o.faces or {}) do K.face(n, f, 0) end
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

-- camera helpers
local function X(t, extra) for k, v in pairs(extra or {}) do t[k] = v end return t end
local function close(a, e) return X({frame = "close", actor = a, move_strength = 0.16}, e) end
local function med(a, e) return X({frame = "medium", actor = a, move_strength = 0.2}, e) end
local function full(a, e) return X({frame = "full", actor = a, move_strength = 0.2}, e) end
local function ext(a, e) return X({frame = "extreme", actor = a, move_strength = 0.14}, e) end
local function two(a, b, e) return X({frame = "medium", actors = {a, b}, move_strength = 0.2}, e) end
local function ins(focus, from, e) return X({frame = "insert", focus = focus, from = from, move = "push_in", move_strength = 0.3}, e) end
-- keyframe camera in set-local coordinates
local function key(x0, y0, z0, lx0, ly0, lz0, f0, x1, y1, z1, lx1, ly1, lz1, f1)
	return {{0, W(x0, y0, z0), W(lx0, ly0, lz0), f0}, {1, W(x1, y1, z1), W(lx1, ly1, lz1), f1}}
end
local FRONT = V3(0.12, 0.08, -1)
local LEFTISH = V3(-0.4, 0.2, -1)
local HIGH = V3(0.1, 0.6, -1)
local function L(t, e) for k, v in pairs(e or {}) do t[k] = v end return t end
local CALM, UNEASY, SCARE, AFTER = {look = "calm"}, {look = "uneasy"}, {look = "scare"}, {look = "aftermath"}

-- CUE / TALK: seconds after each line starts, measured from the voice (quotes.py rewrites the block between the markers)
--<TIMING>
local CUE = {
	[1] = {["slide"] = 1.30, ["nineteen"] = 2.90},
	[2] = {["ten"] = 0.79, ["candles"] = 2.08, ["gone"] = 3.14},
	[3] = {["back"] = 1.59, ["ladder"] = 2.81},
	[4] = {["nine"] = 0.67, ["same"] = 1.32, ["inch"] = 2.14},
	[5] = {["three"] = 0.60, ["april"] = 1.45, ["dottie"] = 2.20},
	[6] = {["slide"] = 1.34, ["o'clock"] = 2.78},
	[7] = {["stop"] = 2.42},
	[8] = {["twenty-nine"] = 0.50, ["sneakers"] = 1.33, ["split"] = 1.81},
	[9] = {["thirty-nine"] = 0.50, ["knees"] = 1.16, ["grey"] = 2.47},
	[10] = {["sand"] = 0.73, ["hands"] = 1.76, ["sam"] = 2.49, ["mom"] = 3.32},
	[11] = {["stood"] = 1.25},
	[12] = {["one"] = 0.21, ["stick"] = 3.43},
	[13] = {["but"] = 1.44},
	[14] = {["pink"] = 0.77},
	[15] = {["heads"] = 1.59},
	[16] = {["sammy"] = 1.01, ["only"] = 1.32},
	[18] = {["push"] = 1.55, ["pays"] = 2.73},
	[19] = {["birthday"] = 0.60},
	[20] = {["no"] = 1.41},
	[21] = {["twelve"] = 0.08, ["pushed"] = 2.16, ["slide"] = 2.87},
	[22] = {["thirty-eight"] = 0.44, ["ten"] = 1.28, ["tight"] = 1.99},
	[23] = {["thirty-five"] = 0.08, ["thirteen"] = 0.83, ["cracked"] = 1.73},
	[24] = {["thirty"] = 0.08, ["eighteen"] = 0.69, ["popped"] = 1.80},
	[27] = {["twenty-seven"] = 0.08, ["twenty-one"] = 0.64, ["push"] = 1.45, ["twenty-four"] = 1.63},
	[28] = {["go"] = 0.35, ["matched"] = 0.62, ["inch"] = 2.24},
	[29] = {["ten"] = 0.92, ["sleepovers"] = 1.70, ["last"] = 2.41},
	[30] = {["cried"] = 0.23, ["bench"] = 2.16},
	[31] = {["photo"] = 1.55, ["three"] = 1.87, ["leo"] = 3.15, ["her"] = 3.66},
	[33] = {["dottie"] = 0.38, ["waiting"] = 1.27},
	[35] = {["asked"] = 1.38, ["busy"] = 2.77},
	[36] = {["truck"] = 0.27, ["twelve"] = 1.31},
	[37] = {["sixty"] = 0.66, ["leo"] = 1.34, ["sleeves"] = 2.56},
	[38] = {["slide"] = 1.09, ["birthdays"] = 1.64, ["give"] = 2.43},
}
local TALK = {
	[7] = {{"Leo19", 0.34, 1.00, "sl7_1"}, {"Sam", 2.34, 0.39, "sl7_2"}},
	[10] = {{"Leo39", 2.49, 0.25, "sl10_1"}, {"Leo39", 2.87, 0.65, "sl10_2"}},
	[12] = {{"Dottie", 0.08, 1.10, "sl12_1"}, {"Dottie", 1.83, 1.82, "sl12_2"}},
	[17] = {{"Sam", 0.08, 0.80, "sl17_1"}},
	[18] = {{"Dottie", 0.08, 2.89, "sl18_1"}},
	[19] = {{"Sam", 0.08, 0.38, "sl19_1"}, {"Dottie", 0.46, 1.51, "sl19_2"}},
	[20] = {{"Leo39", 1.41, 1.47, "sl20_1"}},
	[25] = {{"Leo29", 0.08, 0.25, "sl25_1"}, {"Leo29", 0.73, 2.02, "sl25_2"}},
	[26] = {{"Sam19", 0.08, 1.38, "sl26_1"}, {"Sam19", 1.71, 1.19, "sl26_2"}},
	[32] = {{"Dottie", 0.08, 1.30, "sl32_1"}, {"Dottie", 1.92, 0.61, "sl32_2"}},
	[34] = {{"Sam24", 0.08, 1.26, "sl34_1"}},
	[35] = {{"Dottie", 1.33, 0.75, "sl35_1"}, {"Dottie", 2.42, 0.55, "sl35_2"}},
}
--</TIMING>
local function at(line, name, default) return (CUE[line] and CUE[line][name]) or default end

local CAM = {   -- one entry per beat, in beats.json order
	[1] = {key(-13.5, 3.4, 1.0, -0.5, 5.6, 10, 56, -12.0, 3.2, 3.0, -4.5, 3.8, 10, 52),
		key(-5.0, 4.4, -10.0, -5.3, 4.0, 5.6, 46, -5.2, 4.8, -8.0, -5.4, 4.6, 5.6, 45)},
	[2] = {ins("FM_SCake", V3(0.1, 0.35, -1), {dist = 1.5}), ins("FM_SCake", V3(-0.55, 0.45, -1), {dist = 1.3}), ins("FM_SCake", V3(0.1, 0.2, -1), {dist = 1.9, move = "pull_out"})},
	[3] = {close("Sam", {angle = "high"}), key(4.0, 4.0, -3.5, 11.0, 5.0, 10, 50, 5.5, 8.0, -2.5, 9.6, 9.0, 10, 46)},
	[4] = {close("Sam", {angle = "eye_level"}), close("Leo", {angle = "eye_level"}), ins("FM_SChart", FRONT, {dist = 1.35}), close("Leo", {angle = "low"})},
	[5] = {ins("FM_SSwings", FRONT, {dist = 1.65}), full("Sam", {angle = "low", move = "track"}), ins("FM_SSwingD", V3(0.25, 0.12, -1), {dist = 1.45})},
	[6] = {key(25, 3.0, -11, 12.5, 5.0, 9, 52, 21, 3.6, -6, 13.5, 5.0, 8, 46), ins("FM_SSign", FRONT, {dist = 1.35})},
	[7] = {key(-1.0, 3.0, -6.5, 6.4, 10.6, 10, 50, 1.0, 3.4, -3.5, 6.5, 10.8, 10, 46), close("Sam", {angle = "high"})},
	[8] = {key(-1.0, 6.5, -7.5, 2.0, 7.0, 10, 56, -4.5, 5.0, -5.0, -6.2, 4.4, 7, 50), key(-5.9, 6.4, -8.0, -6.4, 1.8, 4.8, 40, -6.1, 5.6, -6.2, -6.4, 1.7, 4.8, 37)},
	[9] = {key(2.0, 7.0, -5.5, 1.0, 6.5, 10, 54, -4.0, 5.4, -4.0, -6.3, 5.0, 6.5, 48), med("Leo39", {angle = "low"}), ext("Leo39", {angle = "eye_level"})},
	[10] = {full("Leo39", {angle = "eye_level"}), med("Leo39", {angle = "eye_level"}), close("Leo39", {angle = "three_quarter"})},
	[11] = {key(-17.5, 2.0, -4.5, -23, 3.0, 5, 50, -19.5, 3.4, -5.0, -23, 6.2, 3, 46)},
	[12] = {ins("FM_SSign", LEFTISH, {dist = 1.3}), close("Dottie", {angle = "low"}), close("Leo39", {angle = "high"})},
	[13] = {med("Sam", {angle = "three_quarter"}), med("Dottie", {angle = "low"})},
	[14] = {ins("FM_SFeet", V3(0.3, 0.3, -1), {dist = 1.7})},
	[15] = {ins("FM_SCrackers", V3(0.05, 0.8, -1), {dist = 1.35}), close("Dottie", {angle = "eye_level"})},
	[16] = {close("Dottie", {angle = "eye_level"}), close("Sam", {angle = "eye_level"})},
	[17] = {two("Sam", "Dottie", {angle = "eye_level"})},
	[18] = {close("Dottie", {angle = "low"}), key(-11.5, 3.2, 3.0, -1.0, 4.6, 10, 52, -8.0, 5.2, 4.0, 5.0, 8.6, 10, 46), med("Dottie", {angle = "eye_level"})},
	[19] = {two("Sam", "Dottie", {angle = "three_quarter"})},
	[20] = {med("Leo39", {angle = "three_quarter"}), med("Leo39", {angle = "eye_level"})},
	[21] = {ins("FM_SClock", FRONT, {dist = 1.35}), key(-12.0, 6.0, -5.0, -6.0, 4.4, 10, 48, -10.0, 5.6, -2.0, -6.0, 4.4, 10, 46),
		key(-2.0, 9.0, -4.0, -5.0, 4.8, 10, 46, -3.0, 8.0, -1.5, -4.4, 5.2, 10, 42)},
	[22] = {ins("FM_SBoard", FRONT, {dist = 1.55}), key(-3.2, 8.2, -1.0, -5.2, 5.9, 10, 38, -3.8, 8.0, 0.8, -5.4, 6.2, 10, 34)},
	[23] = {ins("FM_SBoard", LEFTISH, {dist = 1.5}), key(-0.4, 7.6, 1.5, -3.6, 6.6, 10, 38, -1.2, 7.8, 2.8, -3.4, 7.0, 10, 34)},
	[24] = {key(-6.0, 7.5, -7.0, -1.0, 6.6, 10, 50, -4.0, 7.0, -4.5, -1.0, 6.4, 10, 46), key(-8.0, 3.8, -4.0, -2.8, 3.4, 9, 46, -6.8, 3.0, -1.5, -2.8, 3.2, 9, 42)},
	[25] = {key(-7.0, 9.6, 0.0, 0.0, 7.8, 10, 34, -6.0, 9.4, 1.6, 0.1, 7.9, 10, 31), key(-5.6, 9.2, 1.0, 0.1, 8.0, 10, 28, -4.8, 9.2, 2.0, 0.1, 8.1, 10, 26)},
	[26] = {key(2.6, 9.0, 0.5, -2.6, 8.0, 10, 34, 1.6, 9.0, 2.0, -2.6, 8.2, 10, 30), key(1.0, 8.4, 1.8, -2.6, 8.4, 10, 28, 0.4, 8.6, 2.8, -2.6, 8.5, 10, 26)},
	[27] = {ins("FM_SBoard", FRONT, {dist = 1.45}), key(-8.0, 6.0, -7.0, 0.0, 7.4, 10, 50, -4.0, 8.0, -5.0, 1.0, 8.4, 10, 44), ins("FM_SBoard", V3(0.05, -0.05, -1), {dist = 1.2})},
	[28] = {two("Sam24", "Leo24", {angle = "low"}), key(-3.0, 6.4, -14.0, -3.0, 5.8, 1.5, 40, -3.0, 6.8, -11.5, -3.0, 6.2, 1.5, 37)},
	[29] = {ins("FM_SCake", V3(-0.3, 0.3, -1), {dist = 1.45}), ins("FM_SBag", V3(-0.15, 0.55, -1), {dist = 1.15}), ins("FM_SLastDay", FRONT, {dist = 1.7})},
	[30] = {close("Leo24", {angle = "three_quarter"}), key(-12.6, 8.4, -6.5, -19.0, 5.8, 4, 46, -16.0, 7.4, -3.5, -23.0, 5.6, 5.5, 36)},
	[31] = {med("Dottie", {angle = "eye_level"}), ins("FM_SPhoto", FRONT, {dist = 1.2}), key(-23.4, 3.9, -1.6, -23.6, 3.75, 2.85, 34, -23.75, 3.65, 0.1, -23.78, 3.62, 2.85, 30)},
	[32] = {close("Dottie", {angle = "eye_level"}), ins("FM_SBoard", FRONT, {dist = 1.5})},
	[33] = {ext("Sam24", {angle = "eye_level"}), key(-29.5, 6.8, -7.0, -21.6, 4.8, 6, 48, -27.5, 6.4, -4.5, -22.2, 5.0, 6, 44)},
	[34] = {close("Sam24", {angle = "three_quarter"})},
	[35] = {close("Dottie", {angle = "eye_level"}), med("Sam24", {angle = "eye_level"}), close("Dottie", {angle = "eye_level", move = "pull_out"})},
	[36] = {key(10.0, 5.0, -16.0, 31.0, 4.6, 3, 54, 15.0, 4.0, -11.0, 28.5, 4.4, 3, 50), ins("FM_SClock", LEFTISH, {dist = 1.25})},
	[37] = {ins("FM_SBoard", FRONT, {dist = 1.55}), med("Leo24", {angle = "low"})},
	[38] = {close("Sam24", {angle = "eye_level"}), key(-5.2, 6.4, -13.0, -5.1, 5.2, 7, 52, -5.2, 10.5, -20.0, -5.0, 5.0, 8, 54)},
}

local function pairFaces(a, fa, b, fb) return {[a] = fa, [b] = fb} end

local SPEC = {
	SET_KEEP = {"SL"},

	---------------------------------------------------------------- HOOK: a nine-year-old goes down, a nineteen-year-old gets up
	[1] = L({beat = "hook",
		setup = function(K) stage(K, {chute = {Leo = {0.96, "down"}}, faces = {Leo = "glee"}}) end,
		run = function(K, S_)
			S_.at(0.15, function() SL.ride("Leo", 1.45, 0.96) end)
			S_.at(1.65, function()   -- Leo gets up at nine-year-old size, next to Sam: the size reference
				K.offstage("Leo"); SL.grow("Leo19", HOOK[1], HOOK[2], 1.0, 1.0, 0.05); K.face("Leo19", "glee", 0)
				K.place("Sam", R(-3.9, 4.4), R(-5.6, -14)); K.face("Sam", "stare", 0); K.noFidget("Sam")
			end)
			S_.at(at(1, "nineteen", 2.9) - 0.45, function() SL.grow("Leo19", HOOK[1], HOOK[2], 1.0, 1.46, 0.65); K.face("Leo19", "shocked", 0); K.face("Sam", "shocked", 0) end)
		end,
		beats = CAM[1]}, CALM),
	[2] = L({
		setup = function(K) stage(K, {cake = 10}) end,
		run = function(K, S_)
			local t0 = at(2, "candles", 2.1) - 0.5
			for i = 1, 10 do S_.at(t0 + i * 0.07, function() SL.cake(10 - i) end) end
			S_.at(at(2, "gone", 2.9), function() SL.cake(-1) end)
		end,
		beats = CAM[2]}, CALM),
	[3] = L({
		setup = function(K) stage(K, {at = {Sam = spot(1.5, 2)}, stand = {Leo19 = {R(13.4, 10), R(0, 10)}}, faces = {Sam = "worried", Leo19 = "glee"}}); SL.landmark("Clock", false) end,
		run = function(K, S_) S_.at(1.35, function() SL.climb("Leo19", S_.dur - 1.35, 0, 0.98) end) end,
		beats = CAM[3]}, CALM),
	[4] = L({
		setup = function(K) stage(K, {at = {Sam = spot(-36.6, 8.6), Leo = spot(-29.3, 8.6)}, faces = {Sam = "glee", Leo = "glee"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", 0.2, nil, "glee"); cue(K, S_, "Leo", at(4, "inch", 2.4), "disagree", "suspicious"); cue(K, S_, "Leo", 3.0, "tantrum", "angry") end,
		beats = CAM[4]}, CALM),
	[5] = L({
		setup = function(K) stage(K, {at = {Sam = {R(44, 9), R(10, 6)}, Leo = {R(49, 7), R(10, 4)}}, faces = {Sam = "glee", Leo = "laugh"}}) end,
		run = function(K, S_)
			SL.sway(S_.dur)
			walk(K, S_, 0.35, "Sam", R(22, 3), 15); walk(K, S_, 0.45, "Leo", R(27, 1), 15)
		end,
		beats = CAM[5]}, CALM),
	[6] = L({
		setup = function(K) stage(K, {clock = "12:19"}) end,
		beats = CAM[6]}, CALM),
	[7] = L({
		setup = function(K) stage(K, {stand = {Leo19 = PLATFORM}, at = {Sam = {R(-1, 2.5), R(3, -14)}}, faces = {Leo19 = "glee", Sam = "shocked"}, board = "RIDES 1\nAGE 19"}) end,
		run = function(K, S_) cue(K, S_, "Leo19", 0.1, "celebrate", "laugh"); cue(K, S_, "Sam", at(7, "stop", 1.9), "disagree", "scared") end,
		beats = CAM[7]}, UNEASY),
	[8] = L({
		setup = function(K) stage(K, {chute = {Leo19 = {1, "down"}}, faces = {Leo19 = "laugh", Leo29 = "shocked"}, board = "RIDES 1\nAGE 19"}) end,
		run = function(K, S_)
			S_.at(0.05, function() SL.ride("Leo19", 0.7, 1) end)
			S_.at(0.72, function() K.offstage("Leo19"); SL.stand("Leo29", BOTTOM[1], BOTTOM[2]); K.face("Leo29", "shocked", 0); SL.board("RIDES 2\nAGE 29"); SL.splitShoes(W(-6.4, 0.9, 4.6)) end)
			cue(K, S_, "Leo29", at(8, "split", 1.8), nil, "uhoh", "flinch")
		end,
		beats = CAM[8]}, UNEASY),
	[9] = L({
		setup = function(K) stage(K, {chute = {Leo29 = {1, "down"}}, faces = {Leo29 = "worried", Leo39 = "scared"}, board = "RIDES 2\nAGE 29"}) end,
		run = function(K, S_)
			S_.at(0.03, function() SL.ride("Leo29", 0.65, 1) end)
			S_.at(0.66, function() K.offstage("Leo29"); SL.stand("Leo39", BOTTOM[1], BOTTOM[2]); K.face("Leo39", "scared", 0); SL.board("RIDES 3\nAGE 39") end)
			cue(K, S_, "Leo39", at(9, "knees", 1.2) - 0.25, nil, "uhoh", "flinch")
			cue(K, S_, "Leo39", at(9, "grey", 2.4) - 0.8, nil, "scared", "none")
		end,
		beats = CAM[9]}, UNEASY),
	[10] = L({
		setup = function(K) stage(K, {sit = {Leo39 = SANDSIT}, faces = {Leo39 = "stare"}, board = "RIDES 3\nAGE 39"}) end,
		run = function(K, S_)
			cue(K, S_, "Leo39", at(10, "hands", 1.5) - 0.4, nil, "shocked", "holdup")
			cue(K, S_, "Leo39", at(10, "sam", 2.6) - 0.2, nil, "sad", "none")
			cue(K, S_, "Leo39", at(10, "mom", 3.2) - 0.2, nil, "cry")
		end,
		beats = CAM[10]}, UNEASY),
	[11] = L({
		setup = function(K) stage(K, {sit = {Dottie = BENCH, Leo39 = SANDSIT}, faces = {Dottie = "worried", Leo39 = "cry"}}) end,
		run = function(K, S_) S_.at(math.max(0.3, at(11, "stood", 1.3) - 0.8), function() K.place("Dottie", R(-23, 2.8), front(R(-23, 2.8))); K.face("Dottie", "shocked", 0) end) end,
		beats = CAM[11]}, UNEASY),
	[12] = L({
		setup = function(K) stage(K, {at = {Dottie = {R(-21, 1.6), R(-17, -18)}}, sit = {Leo39 = SANDSIT}, faces = {Dottie = "angry", Leo39 = "worried"}, clock = "12:19"}) end,
		run = function(K, S_) cue(K, S_, "Dottie", 0.3, "louder", "angry"); cue(K, S_, "Leo39", at(12, "stick", 2.8) - 0.3, nil, "scared", "flinch") end,
		beats = CAM[12]}, UNEASY),
	[13] = L({
		setup = function(K) stage(K, {at = {Sam = {R(-16.2, 0.5), R(-19.5, -16)}}, sit = {Dottie = BENCH, Leo39 = SANDSIT}, faces = {Sam = "suspicious", Dottie = "stare", Leo39 = "sad"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", 0.4, "shrug", "uhoh"); cue(K, S_, "Sam", at(13, "but", 1.5), "tilt", "suspicious") end,
		beats = CAM[13]}, CALM),
	[14] = L({
		setup = function(K) stage(K, {sit = {Dottie = BENCH}, faces = {Dottie = "stare"}}) end,
		beats = CAM[14]}, CALM),
	[15] = L({
		setup = function(K) stage(K, {sit = {Dottie = BENCH}, faces = {Dottie = "smirk"}}) end,
		run = function(K, S_) S_.at(0.95, function() SL.bite() end); cue(K, S_, "Dottie", at(15, "heads", 1.6), nil, "glee") end,
		beats = CAM[15]}, CALM),
	[16] = L({
		setup = function(K) stage(K, {sit = {Dottie = BENCH}, at = {Sam = {R(-17, 0.5), R(-19, -16)}}, faces = {Dottie = "glee", Sam = "suspicious"}}) end,
		run = function(K, S_) cue(K, S_, "Dottie", at(16, "sammy", 1.0), nil, "glee"); cue(K, S_, "Sam", at(16, "only", 1.5), nil, "shocked") end,
		beats = CAM[16]}, UNEASY),
	[17] = L({
		setup = function(K)
			local t = K.together("Sam", "Dottie", R(-19, 0.5), R(-19, -20), true)
			stage(K, {at = {Sam = t.a, Dottie = t.b}, sit = {Leo39 = SANDSIT}, faces = {Sam = "worried", Dottie = "stare", Leo39 = "sad"}})
		end,
		run = function(K, S_) cue(K, S_, "Sam", 0.4, "confused", "worried") end,
		beats = CAM[17]}, UNEASY),
	[18] = L({
		setup = function(K) stage(K, {at = {Dottie = {R(-19.5, 1), R(-17, -18)}}, sit = {Leo39 = SANDSIT}, faces = {Dottie = "stare", Leo39 = "worried"}}) end,
		run = function(K, S_) cue(K, S_, "Dottie", at(18, "push", 1.3) - 0.2, nil, "suspicious"); cue(K, S_, "Dottie", at(18, "pays", 2.5), nil, "angry") end,
		beats = CAM[18]}, UNEASY),
	[19] = L({
		setup = function(K)
			local t = K.together("Sam", "Dottie", R(-19, 0.5), R(-19, -20), true)
			stage(K, {at = {Sam = t.a, Dottie = t.b}, sit = {Leo39 = SANDSIT}, faces = {Sam = "uhoh", Dottie = "stare", Leo39 = "worried"}})
		end,
		run = function(K, S_) cue(K, S_, "Dottie", 0.8, nil, "worried"); cue(K, S_, "Sam", at(19, "birthday", 1.0), nil, "shocked") end,
		beats = CAM[19]}, UNEASY),
	[20] = L({
		setup = function(K) stage(K, {sit = {Leo39 = SANDSIT}, at = {Sam = {R(-17.6, -0.5), R(-14, -14)}}, faces = {Leo39 = "worried", Sam = "worried"}}) end,
		run = function(K, S_)
			cue(K, S_, "Leo39", 0.15, nil, "sad"); cue(K, S_, "Leo39", at(20, "no", 1.5), nil, "angry"); cue(K, S_, "Leo39", at(20, "no", 1.5) + 0.9, nil, "cry")
			for i = 0, 5 do cue(K, S_, "Leo39", 0.15 + i * 0.22, nil, nil, i % 2 == 0 and "shakeL" or "shakeR") end   -- "shook his grey head"
			cue(K, S_, "Leo39", 1.5, nil, nil, "none")
		end,
		beats = CAM[20]}, UNEASY),
	---------------------------------------------------------------- THE PUSH: up the slide, one birthday at a time
	[21] = L({
		setup = function(K) stage(K, {pair = {"Leo39", "Sam"}, t = 0.06, faces = {Leo39 = "worried", Sam = "angry"}, clock = "12:54", board = "LEO 39\nSAM 9"}); K.pose("Sam", "shove", 0) end,
		run = function(K, S_) S_.at(at(21, "pushed", 2.1), function() SL.pushPair("Leo39", "Sam", 0.06, 0.2, 1.4); K.face("Leo39", "shocked", 0) end) end,
		beats = CAM[21]}, UNEASY),
	[22] = L({
		setup = function(K) stage(K, {pair = {"Leo39", "Sam"}, t = 0.2, faces = {Leo39 = "shocked", Sam = "grimace"}, board = "LEO 38\nSAM 10", clock = "12:55"}); K.pose("Sam", "shove", 0) end,
		run = function(K, S_)
			SL.pushPair("Leo39", "Sam", 0.2, 0.32, S_.dur)
			local t0 = at(22, "tight", 2.0) - 0.5
			for i = 1, 6 do S_.at(t0 + i * 0.08, function() K.actor("Sam"):ScaleTo(1 + i * 0.014) end) end
		end,
		beats = CAM[22]}, UNEASY),
	[23] = L({
		setup = function(K) stage(K, {pair = {"Leo39", "Sam13"}, t = 0.32, faces = {Leo39 = "worried", Sam13 = "awkward"}, board = "LEO 35\nSAM 13", clock = "12:56"}); K.pose("Sam13", "shove", 0) end,
		run = function(K, S_) SL.pushPair("Leo39", "Sam13", 0.32, 0.45, S_.dur); cue(K, S_, "Sam13", at(23, "cracked", 1.6), nil, "shocked") end,
		beats = CAM[23]}, UNEASY),
	[24] = L({
		setup = function(K) stage(K, {pair = {"Leo29", "Sam19"}, t = 0.45, faces = {Leo29 = "worried", Sam19 = "grimace"}, board = "LEO 30\nSAM 18", clock = "12:57"}); K.pose("Sam19", "shove", 0) end,
		run = function(K, S_)
			SL.pushPair("Leo29", "Sam19", 0.45, 0.55, 1.1)
			S_.at(at(24, "popped", 2.0) - 0.1, function() SL.popShoes("Sam19"); K.face("Sam19", "shocked", 0) end)
		end,
		beats = CAM[24]}, UNEASY),
	[25] = L({
		setup = function(K) stage(K, {chute = {Leo29 = {0.55, "down"}}, stand = {Sam19 = {SL.chute(0.2), SL.chute(0.2) + V3(1, 0, -0.45)}}, faces = {Leo29 = "cry", Sam19 = "grimace"}, board = "LEO 30\nSAM 18"}) end,
		run = function(K, S_) cue(K, S_, "Leo29", 1.4, "disagree", "sad") end,
		beats = CAM[25]}, UNEASY),
	[26] = L({
		setup = function(K) stage(K, {pair = {"Leo29", "Sam19"}, t = 0.55, faces = {Leo29 = "cry", Sam19 = "smirk"}, board = "LEO 30\nSAM 18"}); K.pose("Sam19", "shove", 0) end,
		run = function(K, S_) cue(K, S_, "Sam19", 1.5, nil, "glee") end,
		beats = CAM[26]}, CALM),
	[27] = L({
		setup = function(K) stage(K, {pair = {"Leo29", "Sam19"}, t = 0.55, faces = {Leo29 = "worried", Sam19 = "grimace", Leo24 = "shocked", Sam24 = "grimace"}, board = "LEO 27\nSAM 21", clock = "12:57"}); K.pose("Sam19", "shove", 0) end,
		run = function(K, S_)
			SL.pushPair("Leo29", "Sam19", 0.55, 0.66, 1.3)
			local t24 = math.max(1.4, at(27, "twenty-four", 2.2) - 0.1)
			S_.at(t24, function()
				SL.pushPair("Leo24", "Sam24", 0.66, 0.76, 0.9); K.offstage("Leo29", "Sam19"); K.pose("Sam24", "shove", 0)
				K.face("Leo24", "shocked", 0); K.face("Sam24", "glee", 0); SL.board("LEO 24\nSAM 24")
			end)
		end,
		beats = CAM[27]}, CALM),
	[28] = L({
		setup = function(K)
			local t = K.together("Sam24", "Leo24", R(-3, 1.5), R(-3, -20), true)
			stage(K, {at = {Sam24 = t.a, Leo24 = t.b}, faces = pairFaces("Sam24", "smirk", "Leo24", "stare"), board = "LEO 24\nSAM 24", clock = "12:57"})
		end,
		run = function(K, S_) cue(K, S_, "Sam24", at(28, "matched", 0.7), "agree", "glee"); cue(K, S_, "Leo24", at(28, "inch", 2.4) - 0.3, "disagree", "suspicious") end,
		beats = CAM[28]}, AFTER),
	[29] = L({
		setup = function(K) stage(K, {cake = 10}); SL.landmark("Calendar", false) end,
		run = function(K, S_) for i = 1, 10 do S_.at(0.35 + i * 0.09, function() SL.cake(10 - i) end) end; S_.at(at(29, "last", 2.4) - 0.3, function() SL.banner(true) end) end,
		beats = CAM[29]}, AFTER),
	[30] = L({
		setup = function(K) stage(K, {at = {Sam24 = {R(-15.8, -0.4), R(-23, 5.5)}, Leo24 = {R(-10.5, 0.2), R(-8, -18)}}, sit = {Dottie = BENCH}, faces = {Leo24 = "cry", Sam24 = "stare", Dottie = "sad"}}) end,
		run = function(K, S_) cue(K, S_, "Leo24", 0.2, "sad", "cry") end,
		beats = CAM[30]}, AFTER),
	[31] = L({
		setup = function(K) stage(K, {sit = {Dottie = BENCH}, photo = true, faces = {Dottie = "sad"}}) end,
		run = function(K, S_) cue(K, S_, "Dottie", at(31, "her", 3.0), nil, "worried") end,
		beats = CAM[31]}, UNEASY),
	[32] = L({
		setup = function(K) stage(K, {sit = {Dottie = BENCH}, faces = {Dottie = "sad"}, board = "6 RIDES\n9 → 69"}) end,
		run = function(K, S_) cue(K, S_, "Dottie", 1.4, nil, "cry") end,
		beats = CAM[32]}, UNEASY),
	[33] = L({beat = "twist",
		setup = function(K) stage(K, {at = {Sam24 = {R(-16.2, -0.4), R(-19, -16)}}, sit = {Dottie = BENCH}, faces = {Sam24 = "shocked", Dottie = "sad"}, board = "6 RIDES\n9 → 69"}) end,
		run = function(K, S_) cue(K, S_, "Sam24", at(33, "waiting", 1.6), nil, "sad"); cue(K, S_, "Dottie", at(33, "waiting", 1.6) + 0.3, nil, "worried") end,
		beats = CAM[33]}, SCARE),
	[34] = L({
		setup = function(K) stage(K, {at = {Sam24 = {R(-16.6, 0), R(-20, -15)}}, faces = {Sam24 = "worried"}}) end,
		run = function(K, S_) cue(K, S_, "Sam24", 0.6, "confused", "sad") end,
		beats = CAM[34]}, AFTER),
	[35] = L({
		setup = function(K)
			local t = K.together("Sam24", "Dottie", R(-19, 0.5), R(-19, -20), true)
			stage(K, {at = {Sam24 = t.a, Dottie = t.b}, faces = {Sam24 = "worried", Dottie = "stare"}})
		end,
		run = function(K, S_) cue(K, S_, "Dottie", at(35, "asked", 1.4), nil, "sad"); cue(K, S_, "Dottie", at(35, "busy", 3.0), nil, "cry"); cue(K, S_, "Sam24", at(35, "busy", 3.0) - 0.7, "sad", "shocked") end,
		beats = CAM[35]}, AFTER),
	---------------------------------------------------------------- the truck, and the question
	[36] = L({
		setup = function(K) stage(K, {clock = "12:58"}) end,
		run = function(K, S_) SL.truck(true, 0.9) end,
		beats = CAM[36]}, UNEASY),
	[37] = L({
		setup = function(K) stage(K, {at = {Leo24 = {R(-4.5, 2), R(-6, -18)}}, sit = {Dottie = BENCH}, faces = {Leo24 = "angry", Dottie = "worried"}, board = "DOTTIE 69\nNEEDS 60", truck = true, clock = "12:58"}) end,
		run = function(K, S_) cue(K, S_, "Leo24", at(37, "leo", 1.3), nil, "smirk", "sleeves"); cue(K, S_, "Leo24", at(37, "sleeves", 2.4), "agree", "glee") end,
		beats = CAM[37]}, UNEASY),
	[38] = L({beat = "ending",
		setup = function(K) stage(K, {at = {Sam24 = {R(-7.8, 1.8), R(-7.4, -20)}, Leo24 = {R(-2.5, 3.2), R(-4, -16)}}, chute = {Dottie = {0.07, "up"}}, faces = {Sam24 = "worried", Leo24 = "smirk", Dottie = "worried"}, truck = true, clock = "12:59", board = "DOTTIE 69\nNEEDS 60"}) end,
		run = function(K, S_) cue(K, S_, "Sam24", at(38, "birthdays", 2.6) - 0.3, nil, "stare"); cue(K, S_, "Leo24", at(38, "give", 3.4), nil, "glee") end,
		beats = CAM[38]}, UNEASY),
}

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
