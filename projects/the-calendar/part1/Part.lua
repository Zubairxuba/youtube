-- "The Calendar" (41 lines, 81 beats, ~1:49). Set CAL on Birch Street used as the town square; Mrs. Frost + Baker from cast_calendar.
-- Coordinates are square-local (CAL.W / CAL.R). The camera side is -z, so screen-right = -x. The calendar front is at z = CAL.ZC (14).
-- Door nine stands open as a thin leaf at x = 2.7..3.2, z 8.6..14: nobody stands there while it is open.
local V3 = Vector3.new
local RS = game:GetService("ReplicatedStorage")
local CAL = require(RS:WaitForChild("CAL"))
local R, W, CW, ZC = CAL.R, CAL.W, CAL.cw, CAL.ZC

local function spot(x, z, lx, lz) return {R(x, z), R(lx or x, lz or (z - 20))} end
local FROST = spot(18.4, 6.4, 16.4, -6)     -- beside the red box
local EASEL = spot(5.4, 5.6, 7.4, -6)       -- writing at the card

local function sunOff()
	local L = game:GetService("Lighting")
	local sky = L:FindFirstChildOfClass("Sky"); if sky then sky.CelestialBodiesShown = false end
	local sr = L:FindFirstChildOfClass("SunRaysEffect"); if sr then sr.Intensity = 0 end
	local at = L:FindFirstChildOfClass("Atmosphere"); if at then at.Glare = 0 end
end
local function hideNames()
	for _, m in ipairs(workspace.Cast:GetChildren()) do local h = m:FindFirstChildOfClass("Humanoid"); if h then h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end end
end

-- o.at = actors on stage; every other key is set state (CAL.reset first, so every line is self-contained)
local function stage(K, o)
	sunOff(); hideNames(); CAL.reset(o)
	for _, c in ipairs(workspace.FX:GetChildren()) do c:Destroy() end
	local names = {}
	for n in pairs(o.at or {}) do names[#names + 1] = n end
	K.only(table.unpack(names))
	for n, p in pairs(o.at or {}) do K.place(n, p[1], p[2]); K.noFidget(n); K.anim(n, "idle", 0) end
	for n, dx in pairs(o.shift or {}) do CAL.shift(n, dx, 0) end
	if o.puddle then CAL.stomp(1.2, 4.0, 0) end
	for n, f in pairs(o.faces or {}) do K.face(n, f, 0) end
	for _, n in ipairs(o.still or {}) do K.noFidget(n) end
end
local function with(base, extra) local t = table.clone(base); for k, v in pairs(extra) do t[k] = v end return t end
-- the story times
local DEC1 = {crowd = {Back = true, Side = true, Queue = true}, mood = "smile", clock = "4:00"}
local NIGHT1 = {snow = true, crowd = {Back = true, Side = true}, mood = "worried", clock = "9:00", nostand = true}   -- the stand is gone at night: it hid door one
local TONIGHT = {open = {[9] = 96}, choc = {ChocMom = true}, snow = true, hat = true, crowd = {Back = true, Side = true}, mood = "worried", clock = "6:00"}
local FRESH = with(TONIGHT, {choc = {ChocFresh = true}})
local CARDS = with(FRESH, {open = {[9] = 96, [1] = 96, [2] = 96}, choc = {ChocFresh = true, ChocBaker = true, ChocMail = true, ChocTeacher = true}, cards = true,
	shift = {ChocFresh = 1.7, ChocBaker = 1.5, ChocMail = -1.5}})
local LATE = with(FRESH, {clock = "11:00", easel = "mom"})
local WRITE = with(LATE, {gold = true, clock = "11:45", easel = "crossed"})
local MORNING = {open = {[9] = 100}, stool = true, crowd = {Side = true}, mood = "smile", clock = "8:00"}
local EVE = {open = {[9] = 100}, crowd = {Side = true}, mood = "smile", clock = "5:00", gold = true}

local function cue(K, S_, who, t, anim, face, pose)
	S_.at(math.max(0, t), function()
		if not K.actor(who) then return end
		if anim then K.anim(who, anim, 0.15) end
		if face then K.face(who, face, 0.2) end
		if pose then K.pose(who, pose ~= "none" and pose or nil, 0.25) end
	end)
end
local function walk(K, S_, t, who, to, speed) S_.at(t, function() task.spawn(K.walk, who, to, speed or 7) end) end
-- closer than the kit's spread rule allows (Mom brushing Mrs. Frost's hair): placed by hand and anchored until the next K.place
local function near(K, name, pos, look)
	K.place(name, pos, look); K.noFidget(name)
	local m = K.actor(name); local r = m.HumanoidRootPart
	local p = V3(pos.X, r.Position.Y, pos.Z)
	r.Anchored = true
	m:PivotTo(CFrame.lookAt(p, V3(look.X, p.Y, look.Z)) * r.CFrame:ToObjectSpace(m:GetPivot()))
end
-- a two-shot pair 3/4 to the camera: `a` screen-left
local function pair(K, a, b, x, z) return K.together(a, b, R(x, z), R(x, z - 20), true) end
-- seconds into the line at which beat k starts (from Timeline.lua)
local function beat(S_, k)
	local T = require(RS.Timeline)
	for _, b in ipairs(T.beats) do if b.line == S_.line and b.k == k then return b.start - T.shots[S_.line].start end end
	return S_.dur
end

-- camera helpers
local function X(t, extra) for k, v in pairs(extra or {}) do t[k] = v end return t end
local function close(a, e) return X({frame = "close", actor = a, move_strength = 0.16}, e) end
local function med(a, e) return X({frame = "medium", actor = a, move_strength = 0.22}, e) end
local function ext(a, e) return X({frame = "extreme", actor = a, move_strength = 0.14}, e) end
local function two(a, b, e) return X({frame = "medium", actors = {a, b}, side = V3(0, 0, -1), move_strength = 0.2}, e) end
local function ins(focus, from, e) return X({frame = "insert", focus = focus, from = from, move = "push_in", move_strength = 0.22}, e) end
local function keyIn(F, x0, y0, z0, lx0, ly0, lz0, f0, x1, y1, z1, lx1, ly1, lz1, f1)
	return {{0, F(x0, y0, z0), F(lx0, ly0, lz0), f0}, {1, F(x1, y1, z1), F(lx1, ly1, lz1), f1}}
end
local function key(...) return keyIn(W, ...) end      -- y = studs above the square
local function ckey(...) return keyIn(CW, ...) end    -- inside the room behind door nine
local FRONT = V3(0.08, 0.1, -1)
local function L(t, e) for k, v in pairs(e or {}) do t[k] = v end return t end
local D1, NIGHT, INSIDE, MORN, EVENING = {look = "cal_dec1"}, {look = "cal_night"}, {look = "cal_inside"}, {look = "cal_morning"}, {look = "cal_eve"}

--<TIMING>
local CUE = {
	[1] = {["opened"] = 2.35, ["chocolate"] = 2.98, ["mom"] = 3.72},
	[3] = {["six"] = 0.80},
	[7] = {["crayon"] = 0.99, ["dropped"] = 1.79},
	[8] = {["one"] = 0.85, ["midnight"] = 1.85},
	[9] = {["five"] = 1.47},
	[10] = {["snapped"] = 2.15},
	[12] = {["pancakes"] = 2.55},
	[13] = {["ripped"] = 1.20, ["stomped"] = 2.36},
	[14] = {["slid"] = 0.77},
	[15] = {["look"] = 1.97},
	[16] = {["card"] = 1.26},
	[19] = {["perfume"] = 2.30},
	[20] = {["never"] = 2.06},
	[22] = {["pulled"] = 1.14},
	[25] = {["knelt"] = 0.43},
	[26] = {["struck"] = 0.53, ["gold"] = 1.99},
	[28] = {["crossed"] = 0.06, ["wrote"] = 0.91, ["slid"] = 2.35},
	[31] = {["stuck"] = 0.43, ["scratched"] = 1.39},
	[32] = {["wrote"] = 1.27},
	[34] = {["stuck"] = 2.36},
	[35] = {["slammed"] = 0.87},
	[36] = {["hi"] = 2.51},
	[38] = {["soup"] = 1.62, ["calls"] = 2.67},
	[39] = {["love"] = 1.86},
	[40] = {["crayon"] = 1.21},
}
local TALK = {
	[6] = {{"Frost", 0.03, 1.07, "cal6_1"}, {"Frost", 1.46, 0.85, "cal6_2"}},
	[12] = {{"Mom", 0.18, 1.01, "cal12_1"}, {"Mom", 1.67, 1.08, "cal12_2"}},
	[15] = {{"Juno", 0.06, 0.40, "cal15_1"}, {"Juno", 0.71, 1.59, "cal15_2"}},
	[24] = {{"Sam", 0.04, 0.49, "cal24_1"}, {"Sam", 1.00, 0.81, "cal24_2"}},
	[25] = {{"Mom", 1.07, 1.22, "cal25_1"}},
	[27] = {{"Juno", 0.24, 0.56, "cal27_1"}, {"Juno", 1.32, 0.77, "cal27_2"}},
	[30] = {{"Juno", 1.07, 0.52, "cal30_1"}},
	[34] = {{"Mom", 0.88, 0.87, "cal34_1"}},
}
--</TIMING>
local function at(line, name, default) return (CUE[line] and CUE[line][name]) or default end

local CAM = {   -- one entry per beat, in beats.json order
	[1] = {key(0, 9.0, -4.0, 0, 4.2, 14, 42, 0, 8.8, -3.0, -0.1, 4.2, 14, 40),
		key(0, 9.0, -3.6, -0.1, 4.3, 14, 42, 0.4, 10.6, -9.0, 0, 5.0, 14, 46),
		key(-0.2, 7.8, -3.0, -0.4, 4.4, 15.4, 28, 0.6, 6.3, -4.6, 1.1, 4.5, 7.0, 34)},
	[2] = {ins("FM_CAL_Choc9", FRONT, {dist = 1.1}), key(4.5, 5.6, -9.5, 5.0, 3.6, 15, 40, -4.5, 5.2, -8.5, -5.5, 3.6, 15, 38)},
	[3] = {ins("FM_CAL_Clock", FRONT, {dist = 1.2}), med("Sam", {angle = "eye_level", move = "track"})},
	[4] = {key(0, 5, -10, 0, 3, 14, 55, 0, 7, -10, 0, 23, 14, 55), key(15.4, 11.2, 13.0, 13.6, 2.6, -5, 46, 15.0, 9.8, 11.4, 13.5, 2.8, -4, 43)},
	[5] = {key(15.8, 5.8, -6.0, 17.3, 4.3, 6.6, 44, 16.6, 5.4, -4.2, 17.8, 4.4, 6.6, 40), med("Frost", {angle = "three_quarter", dist = 1.2})},
	[6] = {close("Frost", {angle = "eye_level", dist = 1.2}), close("Frost", {angle = "three_quarter", dist = 1.15})},
	[7] = {key(12.0, 6.4, -1.8, 11.9, 3.8, 8.2, 44, 11.8, 5.9, -0.4, 11.7, 3.8, 8.2, 40), key(11.4, 8.4, -3.0, 12.2, 5.0, 6.2, 44, 12.8, 7.8, -2.0, 13.2, 4.9, 6.4, 40)},
	[8] = {key(8.8, 5.6, -7.0, 8.8, 4.3, 12.5, 40, 8.6, 5.4, -4.8, 8.8, 4.2, 12.5, 39), key(6.8, 6.4, 2.4, 6.0, 2.6, 13.5, 44, 6.6, 5.8, 4.2, 6.1, 2.4, 13.5, 42)},
	[9] = {ins("FM_CAL_Both2", FRONT, {dist = 1.12}), ins("FM_CAL_Both5", FRONT, {dist = 1.12})},
	[10] = {key(-3.2, 5.8, -1.5, 5.6, 4.4, 6.0, 42, -3.4, 5.3, 5.0, 6.2, 4.6, 11.4, 40), key(-0.4, 5.6, 5.6, 6.2, 4.7, 12.0, 40, 0.4, 5.1, 6.6, 6.2, 4.3, 12.4, 36)},
	[11] = {key(-1.0, 5.3, 13.3, 0.9, 4.5, 4.4, 38, -0.7, 5.1, 12.8, 0.9, 4.6, 4.4, 35), ins("FM_CAL_Choc9", V3(-0.12, 0.08, -1), {dist = 0.98})},
	[12] = {close("Mom", {angle = "eye_level"}), two("Mom", "Sam", {angle = "eye_level"})},
	[13] = {key(-2.6, 5.6, -2.0, 0.5, 3.8, 9.6, 38, -1.8, 5.3, -0.4, 0.5, 3.6, 10.0, 36), key(-0.8, 5.6, -7.0, 1.2, 2.9, 5.4, 42, 0.2, 5.0, -5.6, 1.2, 2.6, 5.0, 40)},
	[14] = {ins("FM_CAL_Both9", FRONT, {dist = 1.1}), ins("FM_CAL_Choc9", V3(-0.25, 0.15, -1), {dist = 0.95})},
	[15] = {med("Juno", {angle = "eye_level"})},
	[16] = {key(0, 5.6, -9.5, 0, 3.9, 15, 42, 0, 5.0, -2.5, 0, 4.2, 15, 40), ins("FM_CAL_Card9", FRONT, {dist = 1.05})},
	[17] = {close("Sam", {angle = "eye_level", move_strength = 0.24})},
	[18] = {ins("FM_CAL_Card1", FRONT, {dist = 1.3}), ins("FM_CAL_Card1", V3(-0.2, 0.08, -1), {dist = 0.98})},
	[19] = {ins("FM_CAL_Card2", FRONT, {dist = 1.25}), ins("FM_CAL_Both2", V3(0.2, 0.1, -1), {dist = 1.05})},
	[20] = {med("Frost", {angle = "eye_level", dist = 1.2}), key(15.6, 7.0, -9.0, 18.4, 4.2, 4.5, 40, 16.8, 6.2, -7.0, 18.4, 4.4, 4.5, 36), close("Frost", {angle = "eye_level", dist = 1.5})},
	[21] = {close("Sam", {angle = "three_quarter"}), close("Mom", {angle = "eye_level"})},
	[22] = {key(1.0, 4.9, 17.6, -0.6, 4.0, 10.6, 46, 0.7, 4.5, 17.0, -0.6, 3.8, 10.5, 42)},
	[23] = {ins("FM_CAL_Easel", FRONT, {dist = 1.35}), ins("FM_CAL_Easel", FRONT, {dist = 1.0})},
	[24] = {close("Sam", {angle = "high"}), two("Mom", "Sam", {angle = "eye_level"})},
	[25] = {key(0.1, 4.9, -8.8, 0.1, 3.0, 6.3, 40, 0.2, 4.6, -7.6, 0.2, 3.0, 6.3, 38), close("Mom", {angle = "eye_level"})},
	[26] = {ins("FM_CAL_Clock", V3(-0.15, 0.05, -1), {dist = 1.2}), key(15.8, 5.6, -8.8, 15.9, 3.9, 5.4, 49, 15.7, 5.2, -7.4, 15.7, 3.9, 5.4, 48)},
	[27] = {close("Juno", {angle = "eye_level"}), ins("FM_CAL_Box", FRONT, {dist = 1.08})},
	[28] = {ins("FM_CAL_Easel", FRONT, {dist = 1.15}), ins("FM_CAL_Easel", V3(-0.2, 0.1, -1), {dist = 1.08})},
	[29] = {close("Frost", {angle = "eye_level", dist = 1.2}), close("Mom", {angle = "three_quarter"})},
	[30] = {key(7.2, 5.3, -4.6, 7.1, 3.9, 5.0, 42, 7.1, 5.0, -3.8, 7.0, 3.9, 5.0, 40),
		key(6.2, 5.2, -5.2, 6.3, 4.0, 4.6, 32, 6.1, 5.0, -4.4, 6.3, 4.0, 4.6, 31)},
	[31] = {ins("FM_CAL_Easel", FRONT, {dist = 1.22}), ins("FM_CAL_Easel", V3(0.15, 0.1, -1), {dist = 1.0, move_strength = 0.25})},
	[32] = {ins("FM_CAL_Clock", FRONT, {dist = 1.0}), ins("FM_CAL_Easel", V3(0.2, 0.1, -1), {dist = 1.1})},
	[33] = {ins("FM_CAL_Easel", FRONT, {dist = 1.05, move_strength = 0.3})},
	[34] = {key(1.4, 5.5, -7.0, -1.8, 4.6, 6.2, 40, 2.0, 5.2, -6.0, 1.4, 4.7, 5.2, 36), ext("Mom", {angle = "eye_level"}), ins("FM_CAL_Easel", FRONT, {dist = 1.0})},
	[35] = {key(0.5, 4.9, 1.6, 0, 3.9, 15.4, 40, 0.2, 4.6, 3.8, 0, 3.8, 15.4, 38), key(-4.0, 5.3, 2.0, 1.2, 4.3, 12.4, 42, -2.8, 5.0, 3.8, 1.2, 4.3, 12.6, 38)},
	[36] = {ckey(-0.6, 4.9, -7.0, -2.0, 4.0, 3.0, 34, -1.2, 4.6, -5.8, -2.0, 4.0, 3.0, 31), ins("FM_CAL_Cocoa", V3(-0.25, 0.3, -1), {dist = 1.25}),
		ckey(0.4, 5.3, -7.6, 2.8, 4.5, 5.0, 40, 0.8, 5.0, -6.4, 2.1, 4.4, 2.8, 36)},
	[37] = {key(0, 4.8, 17.9, 0, 4.5, 5.0, 33, 0, 4.8, 17.5, 0, 4.6, 5.6, 30)},
	[38] = {key(2.5, 5.4, -6.0, 2.5, 3.8, 6.8, 44, 1.8, 5.2, -4.8, 1.8, 3.7, 7.0, 43),
		key(0.8, 5.2, -3.6, 1.4, 3.9, 8.0, 38, 1.0, 5.0, -2.6, 1.4, 3.9, 8.0, 36),
		key(1.0, 4.8, -3.8, 1.1, 3.6, 7.4, 38, 1.1, 4.6, -2.6, 1.1, 3.6, 7.4, 36)},
	[39] = {close("Mom", {angle = "eye_level"}), close("Mom", {angle = "three_quarter", move_strength = 0.24})},
	[40] = {key(-16.4, 5.7, -16.0, -17.2, 4.6, -4.0, 34, -17.0, 5.4, -13.8, -17.4, 4.8, -4.2, 30)},
	[41] = {key(0, 4.7, 17.9, 0.4, 4.2, 3.0, 42, 0, 4.7, 17.6, 0.1, 4.5, 6.0, 38), key(0, 4.7, 17.6, 0, 4.6, 8.2, 38, 0, 4.9, 17.2, 0, 4.9, 8.2, 32)},
}

local SPEC = {
	SET_KEEP = {"Street", "CAL"},
	CLIENT = function() CAL.client() end,   -- the crowd breathes

	---------------------------------------------------------------- HOOK: door nine swings open on a chocolate Mom
	[1] = L({beat = "hook",
		setup = function(K) stage(K, with(TONIGHT, {open = {}, high = true, hat = false, clock = "5:59", crowd = {Hook = true, Side = true}, mood = "shocked",
			at = {Mom = spot(1.4, 7.0, 1.0, -12)}, faces = {Mom = "worried"}, still = {"Mom"}})) end,
		run = function(K, S_)
			S_.at(0.1, function() CAL.door(9, 96, 1.15) end)
			cue(K, S_, "Mom", 0.4, nil, "shocked")
			cue(K, S_, "Mom", at(1, "chocolate", 2.8) - 0.1, nil, "scared")
			cue(K, S_, "Mom", at(1, "mom", 3.7), nil, "shocked")
		end,
		beats = CAM[1]}, NIGHT),
	[2] = L({
		setup = function(K) stage(K, with(TONIGHT, {open = {[9] = 96, [1] = 96, [2] = 96, [5] = 96}, hat = false, clock = "5:59",
			choc = {ChocMom = true, ChocBaker = true, ChocMail = true, ChocTeacher = true}})) end,
		run = function(K, S_) CAL.shift("ChocMom", 0.5, 1.4) end,
		beats = CAM[2]}, NIGHT),
	[3] = L({
		setup = function(K) stage(K, with(TONIGHT, {clock = "5:59", at = {Sam = spot(-4.6, 10.2, -4.4, -10)}, faces = {Sam = "worried"}, still = {"Sam"}})) end,
		run = function(K, S_)
			S_.at(math.max(0.1, at(3, "six", 0.8) - 0.2), function() CAL.clock("6:00", 0.35) end)
			walk(K, S_, 0.35, "Sam", R(-4.3, 5.8), 4.5)
			cue(K, S_, "Sam", beat(S_, 2), nil, "suspicious")
		end,
		beats = CAM[3]}, NIGHT),
	---------------------------------------------------------------- December first
	[4] = L({
		setup = function(K) stage(K, with(DEC1, {crowd = {Side = true, Queue = true, Line = true}})) end,   -- the queue, filmed from behind the box
		run = function(K, S_)
			S_.at(0, function() K.cross({{"Kid1", R(-12, -3), R(8, -3)}, {"Kid2", R(8, 1.4), R(-12, 1.4)}, {"Kid3", R(-10, -7.4), R(8, -7.4)}}, 6.5) end)
		end,
		beats = CAM[4]}, D1),
	[5] = L({
		setup = function(K) stage(K, with(DEC1, {at = {Frost = FROST}, faces = {Frost = "smile"}, still = {"Frost"}})); CAL.carry("Frost", "Card"); K.pose("Frost", "carry", 0) end,
		run = function(K, S_)
			walk(K, S_, 0.1, "Frost", R(18.0, 4.8), 2.5)
			cue(K, S_, "Frost", beat(S_, 2), nil, "glee")
		end,
		beats = CAM[5]}, D1),
	[6] = L({
		setup = function(K) stage(K, with(DEC1, {at = {Frost = FROST}, faces = {Frost = "smile"}, still = {"Frost"}})); CAL.carry("Frost", "Card"); K.pose("Frost", "carry", 0) end,
		run = function(K, S_) cue(K, S_, "Frost", beat(S_, 2), nil, "smirk") end,
		beats = CAM[6]}, D1),
	[7] = L({
		setup = function(K) stage(K, with(DEC1, {noeasel = true, at = {Sam = spot(9.0, 9.2, 12, 9.0), Frost = FROST}, faces = {Sam = "glee", Frost = "smile"}})) end,
		run = function(K, S_)
			walk(K, S_, 0, "Sam", R(10.9, 8.9), 7)
			S_.at(0.4, function()
				K.turn("Sam", R(11.4, -8)); K.pose("Sam", "carry", 0.15)
				CAL.carry("Sam", "Crayon", CFrame.new(0.85, 0.8, -1.35) * CFrame.Angles(0, 0, math.pi - 0.5), nil, true)   -- tip down on the card, scribbling
			end)
			S_.at(math.max(beat(S_, 2), at(7, "dropped", 1.8) - 0.4), function() K.turn("Sam", R(15, 5)); K.drop("Sam"); K.pose("Sam", "reach", 0.2); CAL.dropCard(0.85) end)
		end,
		beats = CAM[7]}, D1),
	---------------------------------------------------------------- that night: the first three
	[8] = L({
		setup = function(K) stage(K, with(NIGHT1, {choc = {ChocBaker = true}, at = {Baker = spot(11.6, 10.0, 8.6, -8)}, faces = {Baker = "glee"}, still = {"Baker"}})) end,
		run = function(K, S_)
			local t = math.max(0.1, at(8, "one", 0.9) - 0.4)
			S_.at(t, function() CAL.door(1, 96, 0.7) end)
			cue(K, S_, "Baker", t + 0.5, nil, "shocked", "flinch")
			S_.at(math.max(beat(S_, 2) - 0.05, at(8, "midnight", 1.8) - 0.15), function() K.offstage("Baker"); CAL.hat(true); CAL.clock("12:00", 0.5) end)
		end,
		beats = CAM[8]}, NIGHT),
	[9] = L({
		setup = function(K) stage(K, with(NIGHT1, {open = {[1] = 96}, hat = true, clock = "12:00", choc = {ChocBaker = true, ChocMail = true, ChocTeacher = true}})) end,
		run = function(K, S_)
			S_.at(0.05, function() CAL.door(2, 96, 0.55) end)
			S_.at(math.max(0.2, at(9, "five", 1.35) - 0.35), function() CAL.door(5, 96, 0.55) end)
		end,
		beats = CAM[9]}, NIGHT),
	[10] = L({
		setup = function(K) stage(K, with(NIGHT1, {hat = true, mood = "shocked", at = {Axer1 = spot(6.0, 3.2, 6.0, 20), Axer2 = spot(-12.0, 9.4, -12.0, 20)},
			faces = {Axer1 = "angry", Axer2 = "angry"}, still = {"Axer1", "Axer2"}})) end,
		run = function(K, S_)
			local hit = math.max(1.5, at(10, "snapped", 2.2))
			CAL.axe("Axer1", hit); CAL.axe("Axer2", hit - 0.75)
			walk(K, S_, 0, "Axer1", R(6.0, 9.5), 7.5)
			cue(K, S_, "Axer2", 0.1, nil, nil, "grab"); cue(K, S_, "Axer2", hit - 0.95, nil, "shocked", "bitedown")
			cue(K, S_, "Axer1", 0.95, nil, nil, "grab"); cue(K, S_, "Axer1", hit - 0.22, nil, nil, "bitedown")
			cue(K, S_, "Axer1", hit + 0.3, nil, "shocked", "flinch")
		end,
		beats = CAM[10]}, NIGHT),
	---------------------------------------------------------------- tonight, at door nine
	[11] = L({
		setup = function(K) stage(K, with(TONIGHT, {at = {Mom = spot(1.9, 2.8, -0.2, 14)}, faces = {Mom = "stare"}, still = {"Mom"}})) end,
		run = function(K, S_) walk(K, S_, 0.05, "Mom", R(0.9, 4.2), 2.2); cue(K, S_, "Mom", beat(S_, 2), nil, "shocked") end,
		beats = CAM[11]}, NIGHT),
	[12] = L({
		setup = function(K) stage(K, with(TONIGHT, {at = {Mom = spot(1.4, 7.4, -0.6, -8), Sam = spot(-3.0, 7.4, -1.0, -8)}, faces = {Mom = "worried", Sam = "scared"}, still = {"Mom"}})) end,
		run = function(K, S_)
			cue(K, S_, "Mom", beat(S_, 2), nil, "smile"); walk(K, S_, beat(S_, 2) + 0.1, "Mom", R(1.7, 5.4), 2.5)
			cue(K, S_, "Sam", at(12, "pancakes", 2.2) - 0.2, nil, "uhoh")
		end,
		beats = CAM[12]}, NIGHT),
	[13] = L({
		setup = function(K) stage(K, with(TONIGHT, {at = {Leo = spot(2.6, 3.0, 0.2, 10.4)}, faces = {Leo = "angry"}, still = {"Leo"}})) end,
		run = function(K, S_)
			walk(K, S_, 0, "Leo", R(0.6, 10.2), 12)
			S_.at(math.max(0.7, at(13, "ripped", 1.1)), function() K.turn("Leo", R(-1.4, -4)); K.pose("Leo", "reach", 0.15); CAL.grab("ChocMom", "Leo", CFrame.new(0.8, -1.9, -2.2)) end)
			local t2 = beat(S_, 2)
			local stomp = math.max(t2 + 0.35, at(13, "stomped", 2.3))
			S_.at(t2, function() K.place("Leo", R(1.2, 6.4), R(0.4, -10)); K.noFidget("Leo"); K.face("Leo", "angry", 0); CAL.throw("ChocMom", W(2.4, 4.0, 4.6), W(1.2, 0.2, 4.0), stomp - t2) end)
			for i = 0, 2 do
				cue(K, S_, "Leo", stomp - 0.25 + i * 0.4, nil, nil, "stompA")
				cue(K, S_, "Leo", stomp - 0.05 + i * 0.4, nil, i == 0 and "grimace" or nil, "stompB")
			end
			S_.at(stomp, function() CAL.choc("ChocMom", false); CAL.stomp(1.2, 4.0, 0.3) end)
		end,
		beats = CAM[13]}, NIGHT),
	[14] = L({
		setup = function(K) stage(K, with(FRESH, {choc = {}, puddle = true})) end,
		run = function(K, S_) S_.at(math.max(0.1, at(14, "slid", 1.0) - 0.4), function() CAL.slideIn("ChocFresh", 0.8) end) end,
		beats = CAM[14]}, NIGHT),
	[15] = L({
		setup = function(K) stage(K, with(FRESH, {puddle = true, at = {Juno = spot(-4.4, 8.8, -4.4, -8)}, faces = {Juno = "worried"}, still = {"Juno"}})) end,
		run = function(K, S_)
			walk(K, S_, 0.05, "Juno", R(-4.4, 6.8), 2.5)   -- toward the camera: she ends facing it
			cue(K, S_, "Juno", 0.9, nil, "suspicious")
			cue(K, S_, "Juno", at(15, "look", 1.7) - 0.1, "point2", "scared")
		end,
		beats = CAM[15]}, NIGHT),
	[16] = L({
		setup = function(K) stage(K, with(CARDS, {open = {[9] = 96}, shift = {}})) end,
		run = function(K, S_)
			S_.at(0.05, function() CAL.door(1, 96, 0.55); CAL.door(2, 96, 0.65) end)
			S_.at(math.max(0.45, at(16, "card", 1.2) - 0.55), function() CAL.shift("ChocFresh", 1.7, 0.5); CAL.shift("ChocBaker", 1.5, 0.5); CAL.shift("ChocMail", -1.5, 0.5) end)
		end,
		beats = CAM[16]}, NIGHT),
	[17] = L({
		setup = function(K) stage(K, with(CARDS, {at = {Sam = spot(-4.4, 5.8, -3.4, -10)}, faces = {Sam = "stare"}, still = {"Sam"}})) end,
		run = function(K, S_) walk(K, S_, 0, "Sam", R(-4.3, 5.0), 1.2); cue(K, S_, "Sam", 0.9, nil, "shocked") end,
		beats = CAM[17]}, NIGHT),
	[18] = L({
		setup = function(K) stage(K, with(CARDS, {shift = {ChocBaker = 0.6}})) end,
		run = function(K, S_) CAL.shift("ChocBaker", 1.5, 1.2) end,
		beats = CAM[18]}, NIGHT),
	[19] = L({
		setup = function(K) stage(K, with(CARDS, {shift = {ChocMail = -1.5}})) end,
		run = function(K, S_) CAL.perfume(); S_.at(at(19, "perfume", 2.0) - 0.2, function() CAL.perfume() end) end,
		beats = CAM[19]}, NIGHT),
	[20] = L({
		setup = function(K) stage(K, with(FRESH, {mood = "scared", at = {Frost = spot(18.4, 5.4, 16.8, -8)}, faces = {Frost = "smile"}, still = {"Frost"}})) end,
		run = function(K, S_)
			walk(K, S_, beat(S_, 2), "Frost", R(18.2, 4.0), 1.6)
			cue(K, S_, "Frost", at(20, "never", 1.8), nil, "smirk")
		end,
		beats = CAM[20]}, NIGHT),
	[21] = L({
		setup = function(K) stage(K, with(FRESH, {at = {Sam = spot(-4.2, 7.8, -2.6, -8), Mom = spot(4.6, 6.8, 2.8, -8)}, faces = {Sam = "worried", Mom = "shocked"}, still = {"Sam", "Mom"}})) end,
		run = function(K, S_)
			walk(K, S_, 0, "Sam", R(-3.9, 6.8), 1.2); cue(K, S_, "Sam", 0.8, nil, "suspicious")
			walk(K, S_, beat(S_, 2), "Mom", R(4.3, 6.0), 1.2); cue(K, S_, "Mom", beat(S_, 2) + 0.6, nil, "sad")
		end,
		beats = CAM[21]}, NIGHT),
	---------------------------------------------------------------- the card
	[22] = L({
		setup = function(K) stage(K, with(CARDS, {open = {[9] = 96}, choc = {ChocFresh = true}, shift = {ChocFresh = 2.0}, at = {Sam = spot(-0.8, 8.4, -0.4, 18)}, faces = {Sam = "stare"}, still = {"Sam"}})) end,
		run = function(K, S_)
			walk(K, S_, 0, "Sam", R(-0.6, 10.6), 3.5)
			cue(K, S_, "Sam", 0.45, nil, "worried")
			S_.at(0.15, function()
				CAL.pullCard(); K.pose("Sam", "carry", 0.2)
				CAL.carry("Sam", "MomCard", CFrame.new(0.1, -0.2, -1.9), CFrame.new(W(-0.2, 4.6, 15.0)) * CFrame.Angles(0, math.pi, 0))
			end)
			cue(K, S_, "Sam", at(22, "pulled", 1.2), nil, "shocked")
		end,
		beats = CAM[22]}, NIGHT),
	[23] = L({
		setup = function(K) stage(K, with(LATE, {clock = "10:50"})) end,
		run = function(K, S_)
			-- spoken M, O, M measured on the audio (whisper bunched the three letters at the line end); same times as events m23/o23/mm23
			S_.at(beat(S_, 2), function() CAL.card("easel", "blank") end)
			S_.at(1.66, function() CAL.card("easel", "m") end)
			S_.at(1.9, function() CAL.spell("easel", 2) end)
			S_.at(2.14, function() CAL.spell("easel", 3) end)
		end,
		beats = CAM[23]}, NIGHT),
	[24] = L({
		setup = function(K) local t = pair(K, "Mom", "Sam", 0.2, 6.4); stage(K, with(LATE, {clock = "10:52", at = {Mom = t.a, Sam = t.b}, faces = {Mom = "shocked", Sam = "cry"}, still = {"Mom", "Sam"}})) end,
		run = function(K, S_) cue(K, S_, "Sam", 0.3, nil, "worried"); cue(K, S_, "Mom", beat(S_, 2), nil, "sad"); cue(K, S_, "Sam", beat(S_, 2) + 0.2, nil, "cry") end,
		beats = CAM[24]}, NIGHT),
	[25] = L({
		setup = function(K) stage(K, with(LATE, {clock = "10:55", at = {Mom = spot(2.0, 6.4, -1.8, 5.0), Sam = spot(-1.8, 6.2, 2.0, 4.6)}, faces = {Mom = "sad", Sam = "cry"}})) end,
		run = function(K, S_)
			cue(K, S_, "Mom", math.max(0, at(25, "knelt", 0.3) - 0.15), nil, nil, "kneel")
			S_.at(beat(S_, 2), function() K.turn("Mom", R(0.4, -8)); K.face("Mom", "smile", 0.2) end)   -- turns to the camera for her line
			cue(K, S_, "Sam", beat(S_, 2) + 0.5, nil, "sad")
		end,
		beats = CAM[25]}, NIGHT),
	[26] = L({
		setup = function(K) stage(K, with(LATE, {clock = "10:59", at = {Juno = spot(19.4, 1.2, 17.2, 4.6)}, faces = {Juno = "worried"}, still = {"Juno"}})) end,
		run = function(K, S_)
			S_.at(math.max(0.1, at(26, "struck", 0.6) - 0.1), function() CAL.clock("11:00", 0.4) end)
			local t2 = beat(S_, 2)
			walk(K, S_, t2, "Juno", R(17.2, 4.6), 8)
			S_.at(t2 + 0.7, function() K.turn("Juno", R(15.0, -8)); K.pose("Juno", "reachL", 0.2); K.face("Juno", "shocked", 0.2) end)   -- face to camera, hand to the box
			S_.at(math.max(t2 + 0.5, at(26, "gold", 2.2) - 0.25), function() CAL.gold(0.7) end)
		end,
		beats = CAM[26]}, NIGHT),
	[27] = L({
		setup = function(K) stage(K, with(LATE, {gold = true, clock = "11:01", at = {Juno = spot(17.2, 4.6, 15.4, -8)}, faces = {Juno = "stare"}, still = {"Juno"}})) end,
		run = function(K, S_) cue(K, S_, "Juno", beat(S_, 2) + 0.3, nil, "smirk") end,
		beats = CAM[27]}, NIGHT),
	---------------------------------------------------------------- the swaps
	[28] = L({
		setup = function(K) stage(K, with(WRITE, {easel = "mom", clock = "11:20", at = {Sam = EASEL}, faces = {Sam = "suspicious"}, still = {"Sam"}})) end,
		run = function(K, S_)
			S_.at(0.1, function() CAL.card("easel", "crossed") end)
			S_.at(0.3, function() CAL.write("easel", "MRS. FROST", 0.45) end)
			S_.at(math.max(2.1, at(28, "slid", 2.4) - 0.05), function() CAL.slip("easel", 0.9, 0.8) end)   -- whole name readable 0.75 -> slide
		end,
		beats = CAM[28]}, NIGHT),
	[29] = L({
		setup = function(K) stage(K, with(WRITE, {at = {Frost = FROST, Mom = spot(1.0, 7.4, 1.4, -10)}, faces = {Frost = "smile", Mom = "worried"}, still = {"Frost", "Mom"}})) end,
		run = function(K, S_) cue(K, S_, "Frost", 0.4, nil, "smirk"); walk(K, S_, beat(S_, 2), "Mom", R(1.1, 6.4), 1.4); cue(K, S_, "Mom", beat(S_, 2) + 0.35, nil, "sad") end,
		beats = CAM[29]}, NIGHT),
	[30] = L({
		setup = function(K) stage(K, with(WRITE, {clock = "11:50", at = {Juno = spot(5.2, 4.4, 9, 4.4), Sam = spot(0.4, 8.8, 4, -8)}, faces = {Juno = "stare", Sam = "worried"}})) end,
		run = function(K, S_)
			walk(K, S_, 0, "Juno", R(7.1, 4.4), 7)
			S_.at(0.45, function() K.turn("Juno", R(7.2, -8)); K.pose("Juno", "holdcard", 0.2) end)
			cue(K, S_, "Juno", beat(S_, 2), nil, "suspicious")
		end,
		beats = CAM[30]}, NIGHT),
	[31] = L({
		setup = function(K) stage(K, with(WRITE, {clock = "11:55", at = {Juno = spot(1.6, 6.6, 6, -8), Sam = EASEL}, faces = {Juno = "scared", Sam = "scared"}, still = {"Sam"}})) end,
		run = function(K, S_)
			local st = math.max(0.45, at(31, "stuck", 0.7))
			S_.at(0.05, function() CAL.write("easel", "JUNO", 0.35) end)
			S_.at(st, function() CAL.stick("easel", 0.15) end)
			S_.at(math.max(st + 0.4, at(31, "scratched", 1.6)), function() CAL.scratch("easel", 0.65) end)
		end,
		beats = CAM[31]}, NIGHT),
	[32] = L({
		setup = function(K) stage(K, with(WRITE, {clock = "11:58", at = {Sam = EASEL}, faces = {Sam = "suspicious"}, still = {"Sam"}})); CAL.write("easel", "JUNO", 0); CAL.scratch("easel", 0) end,
		run = function(K, S_)
			S_.at(0.15, function() CAL.clock("11:59", 0.45) end)
			S_.at(math.max(beat(S_, 2) + 0.05, at(32, "wrote", 1.3) - 0.1), function() CAL.write("easel", "SAM", 0.55) end)
		end,
		beats = CAM[32]}, NIGHT),
	[33] = L({
		setup = function(K) stage(K, with(WRITE, {clock = "11:59", at = {Sam = EASEL}, faces = {Sam = "sad"}, still = {"Sam"}})); CAL.write("easel", "SAM", 0) end,
		run = function(K, S_) S_.at(0.15, function() CAL.slip("easel", 0.26, 1.1) end) end,
		beats = CAM[33]}, NIGHT),
	[34] = L({
		setup = function(K)
			stage(K, with(WRITE, {clock = "11:59", at = {Mom = spot(-4.0, 6.6, 1.4, 5.2), Sam = spot(6.0, 6.0, 3.4, -8)}, faces = {Mom = "shocked", Sam = "sad"}, still = {"Mom", "Sam"}}))
			CAL.write("easel", "SAM", 0); CAL.slip("easel", 0.26, 0.01)
		end,
		run = function(K, S_)
			walk(K, S_, 0, "Mom", R(1.4, 5.2), 13)
			S_.at(beat(S_, 2) - 0.05, function() K.turn("Mom", R(1.8, -10)); K.face("Mom", "scared", 0.1) end)
			S_.at(math.max(beat(S_, 3), at(34, "stuck", 2.2) - 0.1), function() CAL.stick("easel", 0.2) end)
		end,
		beats = CAM[34]}, NIGHT),
	[35] = L({beat = "twist",
		setup = function(K) stage(K, with(WRITE, {choc = {ChocSam = true}, clock = "11:59", at = {Mom = spot(6.4, 6.4, 1, 12)}, faces = {Mom = "scared"}, still = {"Mom"}})) end,
		run = function(K, S_)
			local slam = math.max(0.85, at(35, "slammed", 1.0))
			S_.at(0.05, function() CAL.clock("12:00", 0.35) end)
			CAL.melt("ChocSam", slam - 0.45)   -- his chocolate melts away and Sam is standing there instead
			S_.at(slam - 0.45, function() CAL.choc("ChocSam", false); K.place("Sam", R(0, 15.4), R(0, -6)); K.noFidget("Sam"); K.face("Sam", "scared", 0) end)
			S_.at(slam, function() CAL.slam(9, 0.4) end)
			walk(K, S_, slam + 0.1, "Mom", R(2.2, 11.4), 12)
			S_.at(beat(S_, 2) + 0.45, function() K.turn("Mom", R(0.6, 14)); K.pose("Mom", "shove", 0.15); K.face("Mom", "cry", 0.2) end)
		end,
		beats = CAM[35]}, NIGHT),
	---------------------------------------------------------------- inside door nine
	[36] = L({
		setup = function(K) stage(K, {crowd = {}, at = {Sam = {CAL.cell(-2.0, 3.0), CAL.cell(-1.4, -8)}, Baker = {CAL.cell(3.8, 6.0), CAL.cell(1.2, -8)}},
			faces = {Sam = "scared", Baker = "glee"}, still = {"Sam", "Baker"}}) end,
		run = function(K, S_)
			cue(K, S_, "Sam", 0.1, "confused")
			cue(K, S_, "Sam", beat(S_, 2), nil, "worried")
			walk(K, S_, beat(S_, 3) - 0.5, "Baker", CAL.cell(2.3, 2.8), 7)
			S_.at(math.max(beat(S_, 3) + 0.25, at(36, "hi", 2.4) - 0.25), function() K.turn("Baker", CAL.cell(0.8, -8)); K.anim("Baker", "highwave", 0.15) end)
		end,
		beats = CAM[36]}, INSIDE),
	---------------------------------------------------------------- two weeks later
	[37] = L({
		setup = function(K) stage(K, with(MORNING, {crack = true, stool = false, at = {Mom = spot(0.3, 3.8, 0, 18)}, faces = {Mom = "worried"}})) end,
		run = function(K, S_) walk(K, S_, 0.1, "Mom", R(0, 6.0), 1.3); cue(K, S_, "Mom", 1.0, nil, "stare") end,
		beats = CAM[37]}, MORN),
	[38] = L({
		setup = function(K)
			stage(K, with(MORNING, {at = {Frost = spot(0.3, 7.6, 0.3, -6), Mom = spot(5.0, 5.2, 3.2, 6.8)}, faces = {Frost = "smile", Mom = "smile"}}))
			K.sit("Frost", W(0.3, 1.7, 7.6), R(0.3, -6)); CAL.carry("Mom", "Soup", CFrame.new(0, 0.2, -1.55)); K.pose("Mom", "carry", 0)
		end,
		run = function(K, S_)
			walk(K, S_, 0, "Mom", R(3.2, 6.8), 5)
			S_.at(0.55, function() K.turn("Mom", R(0.8, 1.0)) end)
			S_.at(0.7, function()   -- the bowl passes from Mom's hands to Mrs. Frost's
				local held = K.actor("Mom").HumanoidRootPart.CFrame * CFrame.new(0, 0.2, -1.55)
				K.drop("Mom"); CAL.carry("Frost", "Soup", CFrame.new(0.8, 0.3, -1.5), held); K.pose("Mom", "reachL", 0.2); K.face("Frost", "uhoh", 0.2)
			end)
			local t2, t3 = beat(S_, 2), beat(S_, 3)
			S_.at(t2, function()   -- behind her, brushing
				K.drop("Frost"); near(K, "Mom", R(2.7, 8.8), R(1.4, -4)); K.pose("Mom", "reachL", 0); K.face("Mom", "smile", 0); K.face("Frost", "smile", 0)
				CAL.brush("Mom", "Frost")
			end)
			S_.at(t3, function()   -- down beside her, an arm round her: "sister"
				K.drop("Mom"); near(K, "Mom", R(2.0, 7.2), R(1.3, -6)); K.pose("Mom", "sidehug", 0.1); K.face("Mom", "glee", 0)
			end)
			S_.at(math.max(t3 + 0.2, at(38, "calls", 2.9) - 0.1), function() K.talk("Mom", 0.8) end)
		end,
		beats = CAM[38]}, MORN),
	[39] = L({
		setup = function(K) stage(K, with(MORNING, {at = {Frost = spot(0.3, 7.6, 0.3, -6), Mom = spot(-3.6, 5.2, -3.4, -12)}, faces = {Frost = "smile", Mom = "sad"}}))
			K.sit("Frost", W(0.3, 1.7, 7.6), R(0.3, -6)) end,
		run = function(K, S_)
			walk(K, S_, 0, "Mom", R(-3.5, 4.2), 1.1)
			cue(K, S_, "Mom", 0.35, nil, "angry", "shakeL"); cue(K, S_, "Mom", 0.65, nil, nil, "shakeR"); cue(K, S_, "Mom", 0.95, nil, nil, "none")
			cue(K, S_, "Mom", beat(S_, 2), nil, "worried")
			cue(K, S_, "Mom", at(39, "love", 1.8) - 0.15, nil, "glee")
		end,
		beats = CAM[39]}, EVENING),
	---------------------------------------------------------------- tonight
	[40] = L({
		setup = function(K)
			stage(K, with(EVE, {at = {Mom = spot(-17.5, -3.4, -17.2, -20)}, faces = {Mom = "smile"}, still = {"Mom"}}))
			CAL.carry("Mom", "Crayon", CFrame.new(1.15, 0.9, -1.35) * CFrame.Angles(0, 0, -0.45)); K.pose("Mom", "holdup", 0)
		end,
		run = function(K, S_) walk(K, S_, 0, "Mom", R(-17.5, -4.6), 1.2); cue(K, S_, "Mom", at(40, "crayon", 1.2) - 0.15, nil, "glee") end,
		beats = CAM[40]}, EVENING),
	[41] = L({beat = "ending",
		setup = function(K)
			stage(K, with(EVE, {crack = true, at = {Mom = spot(1.4, -0.6, 0, 17)}, faces = {Mom = "stare"}, still = {"Mom"}}))
			CAL.carry("Mom", "Crayon", CFrame.new(1.1, 0.4, -1.3) * CFrame.Angles(0, 0, -0.45)); K.pose("Mom", "holdup", 0)
		end,
		run = function(K, S_)
			walk(K, S_, 0, "Mom", R(0, 8.2), 5.5)
			cue(K, S_, "Mom", beat(S_, 2) + 0.1, nil, "smile")
			cue(K, S_, "Mom", beat(S_, 2) + 1.1, nil, "glee")
		end,
		beats = CAM[41]}, EVENING),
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
