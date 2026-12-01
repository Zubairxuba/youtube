-- "Hundred Words" (40 lines). Sets: MN Birch Street (camera side -z, actors face -z) and the CAL square as the mill yard (camera side +z, actors face +z,
-- well at the left, rope along the ground to the right). Props: roblox/src/WD.lua (chest tags, well, rope, boards). Shots hold still (WORKFLOW 5);
-- every body action is caused by the words (actions.txt). Looks: if_day (lines 1-10), if_dinner / cal_eve (dusk), if_midnight, if_morning / cal_morning.
local V3 = Vector3.new
local RS = game:GetService("ReplicatedStorage")
local CAL, WD = require(RS:WaitForChild("CAL")), require(RS:WaitForChild("WD"))
local MNm = require(RS:WaitForChild("MN"))
local function SqW(x, z) return CAL.R(x, z) end
local function StW(x, z) return CAL.R(x, z) end   -- the square sits on Birch Street: same ground height

local function sunOff()
	local L = game:GetService("Lighting")
	local sky = L:FindFirstChildOfClass("Sky"); if sky then sky.CelestialBodiesShown = false end
	local sr = L:FindFirstChildOfClass("SunRaysEffect"); if sr then sr.Intensity = 0 end
	local at = L:FindFirstChildOfClass("Atmosphere"); if at then at.Glare = 0 end
end
local function hideNames()
	for _, m in ipairs(workspace.Cast:GetChildren()) do local h = m:FindFirstChildOfClass("Humanoid"); if h then h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end end
end
-- mill yard: only the paving and the Back crowd stay (same tidy as Nine Candles)
local tidied = false
local function tidy()
	local cal = workspace.Set:FindFirstChild("CAL"); if not cal then return end
	if not tidied then
		tidied = true
		for _, n in ipairs({"Calendar", "Doors", "Cards", "Figures", "Stand", "Crack", "Cell", "Clock"}) do local d = cal:FindFirstChild(n); if d then d.Parent = nil end end
		for _, d in ipairs(cal:GetChildren()) do if d.Name:match("^FM_CAL") then d.Parent = nil end end
		for _, d in ipairs(cal.Square:GetChildren()) do if d.Name ~= "Ground" then d.Parent = nil end end
		cal.Square.Ground.Color = Color3.fromRGB(124, 112, 92)
		local street = workspace.Set:FindFirstChild("Street")
		if street then for _, d in ipairs(street:GetChildren()) do if d.Name:match("^Truck") or d.Name == "Stand" or d.Name == "LaneDash" then d.Parent = nil end end end
	end
end

local WELL = SqW(-6, -9)
-- o.at = {name = {pos, look}}; o.faces, o.poses, o.tags = {name = text}; o.well = "broken"|"none"; o.hand; o.rope = taut | true; o.mill; o.board = text; o.clock = text;
-- o.crowd = true (CAL Back crowd); o.grey = true (rope on his shoulder); o.postRope
local function stage(K, o)
	sunOff(); hideNames(); tidy(); WD.reset()
	CAL.crowd(o.crowd and {Back = true} or {}, o.mood)
	local names = {}
	for n in pairs(o.at or {}) do names[#names + 1] = n end
	K.only(table.unpack(names))
	for n, p in pairs(o.at or {}) do K.place(n, p[1], p[2]); K.noFidget(n); K.anim(n, "idle", 0) end   -- no idle emote fidgets
	for n, f in pairs(o.faces or {}) do K.face(n, f, 0) end
	for n, p in pairs(o.poses or {}) do K.pose(n, p, 0) end
	if o.well then WD.well(WELL, {cover = o.well}) end
	if o.hand then WD.hand(WELL + V3(2.0, 3.2, 0.2), true) end
	if o.mill then WD.mill(SqW(2, -24), SqW(2, 40)) end
	if o.rope then WD.rope(WELL + V3(3.1, 6.0, 0), SqW(o.rope == true and 14 or 24, -9), o.rope == "taut") end
	if o.postRope then WD.postRope(WELL + V3(3.1, 0, 0), true) end
	if o.board then WD.board(SqW(6, -4), SqW(6, 40), o.board) end
	if o.clock then WD.board(StW(o.clockAt or 8, 14), StW(o.clockAt or 8, -40), o.clock, "Clock") end
	if o.grey then WD.shoulderRope("Grey", true) end
	for n, t in pairs(o.tags or {}) do WD.tag(n, t, (t == "0") and Color3.fromRGB(255, 110, 100) or nil) end
end
local function cue(K, S_, who, t, anim, face, pose)
	S_.at(math.max(0, t), function()
		if anim then K.anim(who, anim, 0.15) end
		if face then K.face(who, face, 0.2) end
		if pose then K.pose(who, pose ~= "none" and pose or nil, 0.25) end
	end)
end
local function walk(K, S_, t, who, to, speed) S_.at(math.max(0, t), function() task.spawn(K.walk, who, to, speed or 7) end) end
local function fx(S_, t, f) S_.at(math.max(0, t), f) end
local function turn(K, S_, t, who, to) S_.at(math.max(0, t), function() K.turn(who, to) end) end
local function tagAt(S_, t, who, text) S_.at(math.max(0, t), function() WD.tagText(who, text); if text == "0" then end end) end

-- camera helpers: still, eye level unless a beat gives an angle
local function X(t, extra) for k, v in pairs(extra or {}) do t[k] = v end return t end
local function close(a, e) return X({frame = "close", actor = a}, e) end
local function med(a, e) return X({frame = "medium", actor = a}, e) end
local function full(a, e) return X({frame = "full", actor = a}, e) end
local function wide(a, e) return X({frame = "wide", actor = a}, e) end
local function two(a, b, side, e) return X({frame = "medium", actors = {a, b}, side = V3(0, 0, side or 1)}, e) end
local function ins(focus, side, e) return X({frame = "insert", focus = focus, from = V3(0, 0.12, side or 1), dist = 1.15}, e) end
local function L(t, e) for k, v in pairs(e or {}) do t[k] = v end return t end
-- looks
local DAY, DUSK, MID, MORN = {look = "if_day"}, {look = "golden"}, {look = "if_street"}, {look = "if_morning"}
local MDUSK, MMORN = {look = "golden"}, {look = "cal_morning"}

--<TIMING>
local CUE = {
}
local TALK = {
	[2] = {{"Sam", 2.27, 0.25, "hw2_1"}},
	[4] = {{"Mom", 1.87, 0.49, "hw4_1"}, {"Grey", 3.03, 0.25, "hw4_2"}},
	[12] = {{"Mom", 1.19, 0.31, "hw12_1"}, {"Mom", 2.35, 0.25, "hw12_2"}},
	[19] = {{"Sam", -0.01, 1.75, "hw19_1"}},
	[26] = {{"Grey", 1.48, 0.73, "hw26_1"}, {"Grey", 2.48, 0.47, "hw26_2"}},
	[34] = {{"Juno", 0.78, 1.28, "hw34_1"}},
	[37] = {{"Grey", 3.12, 0.25, "hw37_1"}},
	[38] = {{"Grey", -0.06, 0.87, "hw38_1"}},
}
--</TIMING>

-- standing spots {feet, look}
local function str(x, z, lx, lz) return {StW(x, z), StW(lx or x, lz or (z - 20))} end   -- street: faces -z (the camera)
local function sq(x, z, lx, lz) return {SqW(x, z), SqW(lx or x, lz or (z + 20))} end    -- mill: faces +z (the camera)
local SAM_S, JUNO_S, MOM_S, LEO_S, GREY_S = str(2, 18), str(-3.2, 18), str(7.2, 18), str(-7.5, 24), str(6, 24)
local SAM_M, JUNO_M, GREY_M, MOM_M, LEO_M = sq(-1, -5), sq(-4.5, -3.5), sq(3, -6), sq(7, -4.5), sq(-4, -6)
local PORCH_J, PORCH_S = str(21.5, 25.4), str(15.6, 22.4, 21.5, 25.4)

local STREET = {Sam = "100", Juno = "40", Leo = "0", Mom = "11", Grey = "3"}
local function street(o) local t = {at = {Sam = SAM_S, Juno = JUNO_S, Mom = MOM_S}, faces = {Sam = "neutral", Juno = "neutral", Mom = "neutral"}, tags = {Sam = "100", Juno = "40", Mom = "11"}}; for k, v in pairs(o or {}) do t[k] = v end return t end
local function yard(o) local t = {well = "broken", mill = true, at = {Sam = SAM_M}, faces = {Sam = "worried"}, tags = {Sam = "4"}}; for k, v in pairs(o or {}) do t[k] = v end return t end

local CAM = {
	[1] = {wide("Sam"), med("Sam", {angle = "low"}), two("Sam", "Juno", 1, {angle = "three_quarter"})},
	[2] = {med("Sam", {angle = "three_quarter"}), ins("FM_WD_Sam", 1), close("Sam")},
	[3] = {med("Leo", {angle = "low"}), ins("FM_WD_Leo", 1)},
	[4] = {full("Mom"), med("Grey", {angle = "three_quarter"}), med("Mom", {angle = "high"})},
	[5] = {two("Kid1", "Kid2", 1, {angle = "three_quarter"}), close("Kid2")},
	[6] = {two("Sam", "Juno", 1, {angle = "three_quarter"}), med("Sam", {angle = "high"})},
	[7] = {ins("FM_WD_Sam", 1), med("Sam", {angle = "low"})},
	[8] = {med("Sam", {angle = "three_quarter"}), close("Juno"), two("Sam", "Juno", -1, {angle = "three_quarter"})},
	[9] = {med("Juno", {angle = "high"}), med("Sam", {angle = "low"})},
	[10] = {full("Leo", {move = "track"}), med("Juno", {angle = "three_quarter"})},
	[11] = {ins("FM_WD_Clock", 1), med("Mom", {angle = "three_quarter"}), full("Mom")},
	[12] = {close("Mom"), med("Mom", {angle = "high"}), med("Sam", {angle = "three_quarter"})},
	[13] = {full("Sam", {move = "track"}), med("Sam", {angle = "three_quarter"})},
	[14] = {med("Sam", {angle = "high"}), ins("FM_WD_Hole", 1, {from = V3(0, 2.4, 1.2), dist = 0.8}), close("Sam")},
	[15] = {ins("FM_WD_Hole", 1, {from = V3(0, 2.4, 1.2), dist = 0.8}), med("Sam", {angle = "three_quarter"}), close("Sam")},
	[16] = {med("Sam", {angle = "low"}), ins("FM_WD_Sam", 1), close("Sam")},
	[17] = {full("Sam", {move = "track"}), med("Sam", {angle = "three_quarter"})},
	[18] = {full("Juno", {angle = "high"}), med("Sam", {angle = "three_quarter"})},
	[19] = {two("Sam", "Juno", 1, {angle = "three_quarter"}), ins("FM_WD_Sam", 1), close("Juno")},
	[20] = {med("Juno", {angle = "three_quarter"}), wide("Juno"), med("Kid1", {angle = "low"})},
	[21] = {close("Sam"), ins("FM_WD_Sam", 1), med("Sam", {angle = "low"})},
	[22] = {wide("Mom"), med("Kid3", {angle = "three_quarter"}), ins("FM_WD_Mom", 1)},
	[23] = {wide("Kid5"), full("Kid6", {angle = "low"})},
	[24] = {med("Grey", {angle = "three_quarter"}), ins("FM_WD_Grey", 1), close("Grey")},
	[25] = {full("Grey", {move = "track"}), med("Grey", {angle = "low"})},
	[26] = {med("Grey", {angle = "low"}), close("Grey"), ins("FM_WD_Post", 1)},
	[27] = {med("Grey", {angle = "high"}), close("Grey")},
	[28] = {wide("Sam"), ins("FM_WD_Board", 1), wide("Sam", {angle = "high"})},
	[29] = {wide("Sam", {angle = "high"}), wide("Sam")},
	[30] = {med("Juno", {angle = "three_quarter"}), ins("FM_WD_Juno", 1), med("Kid1", {angle = "low"})},
	[31] = {wide("Grey", {angle = "three_quarter"}), full("Sam", {angle = "low"}), wide("Mom", {angle = "high"})},
	[32] = {med("Leo", {angle = "low"}), two("Sam", "Leo", 1, {angle = "three_quarter"}), med("Sam", {angle = "high"})},
	[33] = {close("Sam"), ins("FM_WD_Sam", 1), med("Sam", {angle = "high"})},
	[34] = {two("Juno", "Sam", 1, {angle = "three_quarter"}), close("Juno"), med("Sam", {angle = "low"})},
	[35] = {wide("Sam", {angle = "high"}), ins("FM_WD_Clock", 1), med("Sam", {angle = "three_quarter"})},
	[36] = {full("Sam", {move = "track"}), two("Sam", "Juno", 1, {angle = "three_quarter"})},
	[37] = {full("Grey", {move = "track"}), med("Sam", {angle = "three_quarter"})},
	[38] = {close("Grey"), med("Grey", {angle = "low"}), med("Sam", {angle = "high"})},
	[39] = {med("Sam", {angle = "low"}), ins("FM_WD_Sam", 1)},
	[40] = {wide("Sam", {angle = "high"}), med("Leo", {angle = "three_quarter"}), wide("Sam")},
}

local SPEC = {
	SET_KEEP = {"Street", "CAL"},
	---------------------------------------------------------------- the rule (day, Birch Street)
	[1] = L({
		setup = function(K)
			stage(K, {at = {Sam = SAM_S, Juno = JUNO_S, Mom = MOM_S, Leo = LEO_S, Grey = GREY_S, Kid1 = str(-7, 24), Kid2 = str(11, 24), Kid3 = str(-11, 18), Kid4 = str(15, 18)},
				faces = {Sam = "neutral", Juno = "neutral", Mom = "neutral", Leo = "neutral", Grey = "neutral", Kid1 = "neutral", Kid2 = "neutral", Kid3 = "neutral", Kid4 = "neutral"},
				tags = {Sam = "100", Juno = "100", Mom = "100", Leo = "100", Grey = "100", Kid1 = "100", Kid2 = "100", Kid3 = "100", Kid4 = "100"}})
		end, beats = CAM[1]}, DAY),
	[2] = L({
		setup = function(K) stage(K, street({poses = {}, faces = {Sam = "neutral", Juno = "neutral", Mom = "neutral"}})) end,
		run = function(K, S_)
			cue(K, S_, "Sam", S_.ev("um2") - 0.35, nil, nil, "showL")
			cue(K, S_, "Sam", S_.ev("um2"), nil, "awkward", "holdup"); tagAt(S_, S_.ev("um2"), "Sam", "99")
		end, beats = CAM[2]}, DAY),
	[3] = L({
		setup = function(K) stage(K, street({at = {Leo = str(2, 18), Sam = str(-4, 18)}, faces = {Leo = "neutral", Sam = "neutral"}, tags = {Leo = "5", Sam = "99"}})) end,
		run = function(K, S_)
			cue(K, S_, "Leo", S_.ev("zero3") - 0.9, nil, "laugh"); tagAt(S_, S_.ev("zero3") - 0.5, "Leo", "1")
			cue(K, S_, "Leo", S_.ev("zero3"), nil, "uhoh", "flinch"); tagAt(S_, S_.ev("zero3"), "Leo", "0")
		end, beats = CAM[3]}, DAY),
	[4] = L({
		setup = function(K) stage(K, {grey = true, at = {Mom = str(21.5, 25.4), Grey = str(-8, 16, 10, 16), Sam = str(-1, 14)}, faces = {Mom = "neutral", Grey = "neutral", Sam = "neutral"}}) end,
		run = function(K, S_)
			cue(K, S_, "Mom", S_.ev("dinner4") - 0.5, nil, "smile", "reach"); cue(K, S_, "Mom", S_.ev("hm4") - 1.2, nil, nil, "none")
			walk(K, S_, 0.1, "Grey", StW(8, 16), 4); cue(K, S_, "Grey", S_.ev("hm4"), nil, "stare")
		end, beats = CAM[4]}, DAY),
	[5] = L({
		setup = function(K) stage(K, {at = {Kid1 = str(-4, 16, -1, 16), Kid2 = str(1, 16, -4, 16), Sam = str(8, 16)}, faces = {Kid1 = "neutral", Kid2 = "neutral", Sam = "neutral"}}) end,
		run = function(K, S_)
			cue(K, S_, "Kid1", 0.2, nil, "smirk", "reach"); cue(K, S_, "Kid2", S_.ev("gossip5") - 0.8, nil, "scared", "flinch")
			cue(K, S_, "Kid2", S_.ev("gossip5"), nil, "grimace", "holdup"); turn(K, S_, S_.ev("gossip5") + 0.3, "Kid2", StW(-30, 16))
		end, beats = CAM[5]}, DAY),
	[6] = L({
		setup = function(K) stage(K, street({at = {Sam = str(1, 18, -3, 18), Juno = str(-3.4, 18, 1, 18)}, faces = {Sam = "glee", Juno = "neutral"}, tags = {Sam = "100", Juno = "100"}})) end,
		run = function(K, S_)
			cue(K, S_, "Sam", 0.2, nil, "laugh", "reach"); cue(K, S_, "Juno", 0.8, nil, "stare", "pockets"); cue(K, S_, "Sam", 1.7, nil, "glee", "holdup")
		end, beats = CAM[6]}, DAY),
	[7] = L({
		setup = function(K) stage(K, street({clock = "12:00", at = {Sam = str(1, 18)}, faces = {Sam = "glee"}, tags = {Sam = "100"}})) end,
		run = function(K, S_)
			tagAt(S_, S_.ev("four7") - 0.1, "Sam", "4"); cue(K, S_, "Sam", S_.ev("four7"), nil, "uhoh", "showL")
		end, beats = CAM[7]}, DAY),
	[8] = L({
		setup = function(K) stage(K, street({at = {Sam = str(1, 18, -3, 18), Juno = str(-3.4, 18, 1, 18)}, faces = {Sam = "smirk", Juno = "stare"}, tags = {Sam = "4", Juno = "40"}})) end,
		run = function(K, S_)
			cue(K, S_, "Sam", S_.ev("hat8") - 0.6, nil, "laugh", "reach"); cue(K, S_, "Juno", S_.ev("hat8"), nil, "angry", "pockets")
		end, beats = CAM[8]}, DAY),
	[9] = L({
		setup = function(K) stage(K, street({at = {Sam = str(1, 18, -3, 18), Juno = str(-3.4, 18, 1, 18)}, faces = {Sam = "smirk", Juno = "angry"}, tags = {Sam = "4", Juno = "40"}})) end,
		run = function(K, S_)
			turn(K, S_, 0.6, "Juno", StW(-3.4, 60)); cue(K, S_, "Juno", 0.6, nil, "angry", "straight"); cue(K, S_, "Sam", 1.5, nil, "worried", "headdown")
		end, beats = CAM[9]}, DAY),
	[10] = L({
		setup = function(K) stage(K, street({at = {Leo = str(-18, 16, 18, 16), Sam = str(2, 21), Juno = str(-4, 21, -4, 60)}, faces = {Leo = "glee", Sam = "worried", Juno = "angry"}, tags = {Leo = "0", Sam = "4", Juno = "40"}})) end,
		run = function(K, S_)
			walk(K, S_, S_.ev("ran10") - 0.2, "Leo", StW(24, 16), 12); cue(K, S_, "Sam", S_.ev("zero10"), nil, "worried", "none")
		end, beats = CAM[10]}, DAY),
	---------------------------------------------------------------- 5 o'clock, dusk
	[11] = L({
		setup = function(K) stage(K, {clock = "5:00", clockAt = 5, at = {Mom = str(21.5, 25.4)}, faces = {Mom = "worried"}, tags = {Mom = "11"}}) end,
		run = function(K, S_) cue(K, S_, "Mom", S_.ev("five11") + 0.3, nil, "sad", "reach") end, beats = CAM[11]}, DUSK),
	[12] = L({
		setup = function(K) stage(K, {at = {Mom = str(21.5, 25.4), Sam = str(14, 22, 21.5, 25.4)}, faces = {Mom = "worried", Sam = "worried"}, tags = {Mom = "11", Sam = "4"}}) end,
		run = function(K, S_)
			cue(K, S_, "Mom", S_.ev("mill12") - 0.3, nil, "scared", "showL"); cue(K, S_, "Mom", S_.ev("go12") - 0.3, nil, "angry", "reach")
			walk(K, S_, S_.ev("go12") + 0.3, "Sam", StW(-30, 22), 12)
		end, beats = CAM[12]}, DUSK),
	---------------------------------------------------------------- the old mill yard (CAL square), camera +z
	[13] = L({
		setup = function(K) stage(K, yard({at = {Sam = sq(-26, -4, -6, -8)}, faces = {Sam = "scared"}, poses = {}})) end,
		run = function(K, S_) walk(K, S_, 0.0, "Sam", SqW(-3, -6), 11); cue(K, S_, "Sam", S_.ev("broken13"), nil, "shocked", "reachL") end, beats = CAM[13]}, MDUSK),
	[14] = L({
		setup = function(K) stage(K, yard({hand = true, at = {Sam = sq(-2.4, -6)}, faces = {Sam = "shocked"}, poses = {Sam = "kneel"}})) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("hand14"), nil, "scared") end, beats = CAM[14]}, MDUSK),
	[15] = L({
		setup = function(K) stage(K, yard({hand = true, at = {Sam = sq(-2.4, -6)}, faces = {Sam = "scared"}, poses = {Sam = "kneel"}})) end,
		run = function(K, S_)
			for _, id in ipairs({"knock1", "knock2", "knock3"}) do fx(S_, S_.ev(id) - 0.05, function() task.spawn(WD.knock, WELL, 1) end) end
			cue(K, S_, "Sam", S_.ev("knock1") + 0.2, nil, "grimace", "holdup")
		end, beats = CAM[15]}, MDUSK),
	[16] = L({
		setup = function(K) stage(K, yard({at = {Sam = sq(-2.4, -6)}, faces = {Sam = "worried"}, tags = {Sam = "4"}})) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("four16") - 0.2, nil, "uhoh", "holdup"); cue(K, S_, "Sam", S_.ev("twenty16"), nil, "worried", "handup") end, beats = CAM[16]}, MDUSK),
	---------------------------------------------------------------- back to Birch Street
	[17] = L({
		setup = function(K) stage(K, {at = {Sam = str(-24, 21, 30, 21)}, faces = {Sam = "worried"}, tags = {Sam = "4"}}) end,
		run = function(K, S_) walk(K, S_, 0.0, "Sam", StW(14, 21), 13) end, beats = CAM[17]}, DUSK),
	[18] = L({
		setup = function(K) stage(K, {at = {Juno = str(21.5, 25.4, 21.5, 0), Sam = str(8, 21, 21.5, 25.4)}, faces = {Juno = "angry", Sam = "worried"}, tags = {Juno = "40", Sam = "4"}, poses = {Juno = "pockets"}}) end,
		run = function(K, S_) walk(K, S_, 0.0, "Sam", StW(16.5, 22.4), 8); cue(K, S_, "Juno", S_.ev("porch18"), nil, "stare") end, beats = CAM[18]}, DUSK),
	[19] = L({
		setup = function(K) stage(K, {at = {Juno = str(21.5, 25.4, 16, 22.4), Sam = str(16.2, 22.4, 21.5, 25.4)}, faces = {Juno = "stare", Sam = "uhoh"}, tags = {Juno = "40", Sam = "4"}, poses = {Juno = "pockets"}}) end,
		run = function(K, S_)
			cue(K, S_, "Sam", S_.ev("leo19") - 0.2, nil, "scared", "reach"); tagAt(S_, S_.ev("zero19"), "Sam", "0")
			cue(K, S_, "Juno", S_.ev("zero19") + 0.2, nil, "shocked", "none")
		end, beats = CAM[19]}, DUSK),
	[20] = L({
		setup = function(K) stage(K, {at = {Juno = str(21.5, 25.4, 16, 22.4), Sam = str(16.2, 22.4, 21.5, 25.4), Kid1 = str(27, 20, 21.5, 25.4), Kid2 = str(15, 14, 21.5, 25.4)}, faces = {Juno = "shocked", Sam = "worried", Kid1 = "neutral", Kid2 = "neutral"}, tags = {Juno = "40", Sam = "0", Kid1 = "70", Kid2 = "55"}}) end,
		run = function(K, S_)
			turn(K, S_, S_.ev("turn20") - 0.1, "Juno", StW(27, 20)); cue(K, S_, "Juno", S_.ev("turn20"), nil, "worried", "reach")
			cue(K, S_, "Kid1", S_.ev("turn20") + 0.5, nil, "shocked"); tagAt(S_, S_.ev("thirty20"), "Juno", "32")
			turn(K, S_, S_.ev("thirty20") + 0.3, "Juno", StW(15, 14))
		end, beats = CAM[20]}, DUSK),
	[21] = L({
		setup = function(K) stage(K, {at = {Sam = str(16.2, 22.4, 21.5, 25.4)}, faces = {Sam = "worried"}, tags = {Sam = "0"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("under21") - 0.3, nil, "glee", "holdup") end, beats = CAM[21]}, DUSK),
	[22] = L({
		setup = function(K) stage(K, {at = {Mom = str(2, 18), Kid1 = str(-6, 18), Kid2 = str(10, 18), Kid3 = str(-12, 22), Kid4 = str(-1, 22), Kid5 = str(14, 22), Kid6 = str(19, 22)}, faces = {Mom = "worried", Kid1 = "neutral", Kid2 = "neutral", Kid3 = "worried", Kid4 = "worried", Kid5 = "worried", Kid6 = "worried"}, tags = {Mom = "11"}}) end,
		run = function(K, S_)
			cue(K, S_, "Kid1", S_.ev("two22") - 0.6, nil, "worried", "reach"); turn(K, S_, S_.ev("two22") - 0.6, "Kid1", StW(-12, 22))
			cue(K, S_, "Kid2", S_.ev("two22") - 0.4, nil, "worried", "reach"); turn(K, S_, S_.ev("two22") - 0.4, "Kid2", StW(14, 22))
			cue(K, S_, "Mom", S_.ev("eight22") - 0.3, nil, "angry", "reach"); tagAt(S_, S_.ev("eight22") + 0.2, "Mom", "3")
		end, beats = CAM[22]}, DUSK),
	[23] = L({
		setup = function(K) stage(K, {at = {Kid5 = str(8, 30), Kid6 = str(22, 30), Kid7 = str(-6, 30), Kid8 = str(-16, 30)}, faces = {Kid5 = "shocked", Kid6 = "shocked", Kid7 = "shocked", Kid8 = "shocked"}}) end,
		run = function(K, S_)
			for i, n in ipairs({"Kid5", "Kid6", "Kid7", "Kid8"}) do
				walk(K, S_, S_.ev("doors23") + 0.12 * i, n, StW(({8, 22, -6, -16})[i] + ({-6, 6, -10, 10})[i], 12), 12)
			end
		end, beats = CAM[23]}, DUSK),
	[24] = L({
		setup = function(K) stage(K, {grey = true, at = {Grey = str(8, 16)}, faces = {Grey = "worried"}, tags = {Grey = "3"}}) end,
		run = function(K, S_) cue(K, S_, "Grey", S_.ev("three24") - 0.2, nil, "stare", "showL"); cue(K, S_, "Grey", S_.ev("three24") + 0.7, nil, "grimace", "holdup") end, beats = CAM[24]}, DUSK),
	[25] = L({
		setup = function(K) stage(K, {grey = true, at = {Grey = str(-4, 16, 20, 16)}, faces = {Grey = "angry"}, tags = {Grey = "3"}}) end,
		run = function(K, S_)
			fx(S_, S_.ev("grab25"), function() K.pose("Grey", "reach", 0.15) end); walk(K, S_, S_.ev("ran25") - 0.1, "Grey", StW(34, 16), 14)
			cue(K, S_, "Grey", S_.ev("ran25"), nil, nil, "none")
		end, beats = CAM[25]}, DUSK),
	---------------------------------------------------------------- the well (rescue)
	[26] = L({
		setup = function(K) stage(K, yard({rope = false, grey = true, at = {Grey = sq(-1.4, -6)}, faces = {Grey = "angry"}, tags = {Grey = "3"}})) end,
		run = function(K, S_)
			cue(K, S_, "Grey", S_.ev("never26") - 0.9, nil, "angry", "tie")
			fx(S_, S_.ev("never26"), function() WD.shoulderRope("Grey", false); WD.rope(WELL + V3(3.1, 6.0, 0), SqW(14, -9)) end)
			cue(K, S_, "Grey", S_.ev("never26") + 0.1, nil, "grimace", "none"); cue(K, S_, "Grey", S_.ev("pull26") - 0.2, nil, "angry", "pull")
		end, beats = CAM[26]}, MDUSK),
	[27] = L({
		setup = function(K) stage(K, yard({rope = true, at = {Grey = sq(-1.4, -6)}, faces = {Grey = "stare"}, poses = {Grey = "pull"}, tags = {Grey = "0"}})) end,
		run = function(K, S_) cue(K, S_, "Grey", S_.ev("rope27") + 0.2, nil, "sad", "headdown") end, beats = CAM[27]}, MDUSK),
	[28] = L({
		setup = function(K) stage(K, yard({rope = true, board = "16", crowd = true, at = {Sam = SAM_M, Grey = GREY_M, Juno = JUNO_M, Mom = MOM_M}, faces = {Sam = "shocked", Grey = "angry", Juno = "shocked", Mom = "shocked"}, tags = {}})) end,
		run = function(K, S_)
			fx(S_, S_.ev("c16"), function() WD.boardText("16") end); fx(S_, S_.ev("c32"), function() WD.boardText("32") end)
			fx(S_, S_.ev("c64"), function() WD.boardText("64") end); fx(S_, S_.ev("c128"), function() WD.boardText("128") end)
			cue(K, S_, "Sam", S_.ev("c32"), nil, "glee", "reach"); cue(K, S_, "Mom", S_.ev("c64"), nil, "glee", "holdup")
		end, beats = CAM[28]}, MDUSK),
	[29] = L({
		setup = function(K) stage(K, yard({rope = true, board = "255", crowd = true, at = {Sam = SAM_M, Grey = GREY_M, Juno = JUNO_M, Mom = MOM_M}, faces = {Sam = "glee", Grey = "angry", Juno = "glee", Mom = "glee"}, tags = {}})) end,
		run = function(K, S_) cue(K, S_, "Juno", S_.ev("crowd29"), nil, "laugh", "reach"); cue(K, S_, "Sam", S_.ev("crowd29") + 0.4, nil, "laugh", "handup") end, beats = CAM[29]}, MDUSK),
	[30] = L({
		setup = function(K) stage(K, yard({rope = true, crowd = true, at = {Juno = sq(-1, -6), Kid1 = sq(5, -6), Kid2 = sq(11, -6)}, faces = {Juno = "neutral", Kid1 = "neutral", Kid2 = "neutral"}, tags = {Juno = "24", Kid1 = "56", Kid2 = "80"}})) end,
		run = function(K, S_)
			cue(K, S_, "Juno", S_.ev("tag30") - 0.5, nil, "smile", "showL"); tagAt(S_, S_.ev("tag30"), "Juno", "20"); tagAt(S_, S_.ev("tag30"), "Kid1", "52"); tagAt(S_, S_.ev("tag30"), "Kid2", "76")
			cue(K, S_, "Kid1", S_.ev("tag30") + 0.5, nil, "laugh", "holdup")
		end, beats = CAM[30]}, MDUSK),
	[31] = L({
		setup = function(K)
			stage(K, yard({rope = "taut", crowd = true,
				at = {Grey = sq(-2.2, -6.5, -12, -6.5), Sam = sq(2.0, -6.5, -12, -6.5), Juno = sq(6.2, -6.5, -12, -6.5), Mom = sq(10.4, -6.5, -12, -6.5), Kid1 = sq(14.6, -6.5, -12, -6.5), Kid2 = sq(18.8, -6.5, -12, -6.5)},
				faces = {Grey = "angry", Sam = "grimace", Juno = "grimace", Mom = "grimace", Kid1 = "grimace", Kid2 = "grimace"}, poses = {Grey = "pull", Sam = "pull", Juno = "pull", Mom = "pull", Kid1 = "pull", Kid2 = "pull"}, tags = {}}))
		end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("hands31"), nil, "angry"); cue(K, S_, "Mom", S_.ev("hands31") + 0.3, nil, "angry") end, beats = CAM[31]}, MDUSK),
	[32] = L({
		setup = function(K) stage(K, yard({well = "none", at = {Leo = sq(-3.4, -6.2, -3.4, 20), Sam = sq(3, -5)}, faces = {Leo = "uhoh", Sam = "worried"}, poses = {Leo = "grab"}, tags = {Leo = "0", Sam = "0"}})) end,
		run = function(K, S_)
			walk(K, S_, S_.ev("over32") - 0.1, "Leo", SqW(1.4, -5), 8); cue(K, S_, "Leo", S_.ev("over32"), nil, "sad", "none")
			cue(K, S_, "Sam", S_.ev("over32") + 0.5, nil, "cry", "carry"); cue(K, S_, "Leo", S_.ev("hug32") - 0.1, nil, "glee", "carry")
		end, beats = CAM[32]}, MDUSK),
	[33] = L({
		setup = function(K) stage(K, yard({well = "none", crowd = true, at = {Sam = sq(0, -6), Juno = sq(5, -6)}, faces = {Sam = "sad", Juno = "worried"}, tags = {Sam = "0", Juno = "20"}})) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("zero33") - 0.8, nil, "uhoh", "reach"); cue(K, S_, "Sam", S_.ev("zero33"), nil, "sad", "headdown") end, beats = CAM[33]}, MDUSK),
	[34] = L({
		setup = function(K) stage(K, yard({well = "none", at = {Sam = sq(0, -6), Juno = sq(6, -6, 0, -6)}, faces = {Sam = "sad", Juno = "stare"}, poses = {Sam = "headdown"}, tags = {Sam = "0", Juno = "20"}})) end,
		run = function(K, S_)
			walk(K, S_, 0.0, "Juno", SqW(3.8, -6), 6); cue(K, S_, "Juno", S_.ev("sorry34") - 0.8, nil, "smile", "reach")
			tagAt(S_, S_.ev("five34"), "Juno", "15"); cue(K, S_, "Sam", S_.ev("sorry34"), nil, "worried", "none")
		end, beats = CAM[34]}, MDUSK),
	---------------------------------------------------------------- midnight, morning
	[35] = L({
		setup = function(K) stage(K, {clock = "12:00", clockAt = 5, at = {Sam = str(2, 18)}, faces = {Sam = "sad"}, tags = {Sam = "0"}}) end,
		run = function(K, S_) tagAt(S_, S_.ev("hund35") - 0.1, "Sam", "100"); cue(K, S_, "Sam", S_.ev("hund35"), nil, "glee", "showL") end, beats = CAM[35]}, MID),
	[36] = L({
		setup = function(K) stage(K, {at = {Sam = str(14, 20, 21.5, 25.4), Juno = str(21.5, 25.4, 16, 22.4)}, faces = {Sam = "worried", Juno = "sleepy"}, tags = {Sam = "100", Juno = "100"}}) end,
		run = function(K, S_)
			walk(K, S_, 0.0, "Sam", StW(17.4, 22.8), 7); cue(K, S_, "Sam", S_.ev("sorry36") - 0.2, nil, "smile", "reach")
			cue(K, S_, "Juno", S_.ev("sorry36") + 0.2, nil, "smile", "none"); tagAt(S_, S_.ev("ninetynine36"), "Sam", "99")
		end, beats = CAM[36]}, MID),
	[37] = L({
		setup = function(K) stage(K, {at = {Grey = str(-10, 16, 30, 16), Sam = str(4, 20)}, faces = {Grey = "neutral", Sam = "smile"}, tags = {Grey = "100", Sam = "99"}}) end,
		run = function(K, S_) walk(K, S_, 0.0, "Grey", StW(0, 16), 4.5); cue(K, S_, "Sam", S_.ev("hm37"), nil, "glee", "handup") end, beats = CAM[37]}, MORN),
	[38] = L({
		setup = function(K) stage(K, {at = {Grey = str(1, 16, 4, 20), Sam = str(5.4, 18, 1, 16)}, faces = {Grey = "smile", Sam = "glee"}, tags = {Grey = "100", Sam = "99"}}) end,
		run = function(K, S_) cue(K, S_, "Grey", S_.ev("good38") - 0.4, nil, "laugh", "handup"); tagAt(S_, S_.ev("ninety38"), "Grey", "98"); cue(K, S_, "Sam", S_.ev("good38") + 0.2, nil, "glee", "handup") end, beats = CAM[38]}, MORN),
	[39] = L({
		setup = function(K) stage(K, {at = {Sam = str(2, 18)}, faces = {Sam = "glee"}, tags = {Sam = "100"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", 0.4, nil, "smile", "showL") end, beats = CAM[39]}, MORN),
	[40] = L({
		setup = function(K) stage(K, yard({well = "none", postRope = true, crowd = false, at = {Sam = sq(-1, -6), Juno = sq(3, -4), Leo = sq(-4, -4), Grey = sq(7, -6)}, faces = {Sam = "glee", Juno = "glee", Leo = "glee", Grey = "smile"}, tags = {Sam = "100", Juno = "100", Leo = "100", Grey = "100"}})) end,
		run = function(K, S_)
			cue(K, S_, "Leo", S_.ev("well40") - 0.2, nil, "laugh", "handup"); cue(K, S_, "Sam", S_.ev("well40"), nil, "smile", "reach")
		end, beats = CAM[40]}, MMORN),
}

local function talk(K, S_)
	for _, q in ipairs(TALK[S_.line] or {}) do S_.at(q[2], function() K.talk(q[1], q[3], q[4]) end) end
end
for line, spec in pairs(SPEC) do
	if type(line) == "number" then
		local run = spec.run
		spec.run = function(K, S_) talk(K, S_); if run then run(K, S_) end end
	end
end

return SPEC
