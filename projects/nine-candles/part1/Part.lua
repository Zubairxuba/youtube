-- "Nine Candles" (43 lines). Overcast, no extra lights (WORKFLOW 4.4). Sets: RC kitchen (camera side -z, family stands behind the table facing -z)
-- and the Birch Street square (CAL ground only; camera side +z, everybody faces +z, the Back crowd stands behind them). Props: roblox/src/NC.lua.
-- Shots hold still (WORKFLOW 5): beats cycle when a line has fewer than its beat count.
local V3 = Vector3.new
local RS = game:GetService("ReplicatedStorage")
local RC, CAL, NC = require(RS:WaitForChild("RC")), require(RS:WaitForChild("CAL")), require(RS:WaitForChild("NC"))
local Kt = RC.Kt
local function SqW(x, z) return CAL.R(x, z) end

local function sunOff()
	local L = game:GetService("Lighting")
	local sky = L:FindFirstChildOfClass("Sky"); if sky then sky.CelestialBodiesShown = false end
	local sr = L:FindFirstChildOfClass("SunRaysEffect"); if sr then sr.Intensity = 0 end
	local at = L:FindFirstChildOfClass("Atmosphere"); if at then at.Glare = 0 end
end
local function hideNames()
	for _, m in ipairs(workspace.Cast:GetChildren()) do local h = m:FindFirstChildOfClass("Humanoid"); if h then h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end end
end
-- Play-only tidy of the Christmas square: only the paving, the street houses and the Back crowd stay
local tidied = false
local function tidy()
	local cal = workspace.Set:FindFirstChild("CAL"); if not cal then return end
	if not tidied then
		tidied = true
		for _, n in ipairs({"Calendar", "Doors", "Cards", "Figures", "Stand", "Crack", "Cell", "Clock"}) do local d = cal:FindFirstChild(n); if d then d.Parent = nil end end
		for _, d in ipairs(cal:GetChildren()) do if d.Name:match("^FM_CAL") then d.Parent = nil end end
		for _, d in ipairs(cal.Square:GetChildren()) do if d.Name ~= "Ground" then d.Parent = nil end end
		cal.Square.Ground.Color = Color3.fromRGB(150, 148, 142)
		local street = workspace.Set:FindFirstChild("Street")
		if street then for _, d in ipairs(street:GetChildren()) do if d.Name:match("^Truck") or d.Name == "Stand" or d.Name == "LaneDash" then d.Parent = nil end end end
		local sky = game:GetService("Lighting"):FindFirstChildOfClass("Sky")
		local kit = workspace.Set:FindFirstChild("KitchenRC"); if kit and kit:FindFirstChild("Bowl") then kit.Bowl.Parent = nil end
		if kit and kit:FindFirstChild("KChair") then kit.KChair.Parent = nil end
	end
end

-- o.at = {name = {pos, look}}; o.faces, o.poses, o.tags = {name = text}; o.cake = {pos, lit, noTable}; o.kitchen = true; o.crowd = true; o.photo; o.clock; o.chair; o.tub
local function stage(K, o)
	sunOff(); hideNames(); tidy(); NC.reset()
	CAL.crowd(o.crowd and {Back = true} or {}, o.mood)
	local names = {}
	for n in pairs(o.at or {}) do names[#names + 1] = n end
	K.only(table.unpack(names))
	for n, p in pairs(o.at or {}) do K.place(n, p[1], p[2]); K.noFidget(n); K.anim(n, "idle", 0) end   -- no idle emote fidgets (shrug / head shake every 1-2 s read as overacting)
	for n, f in pairs(o.faces or {}) do K.face(n, f, 0) end
	for n, p in pairs(o.poses or {}) do K.pose(n, p, 0) end
	if o.kitchen then
		NC.window(Kt(-6.2, 8.8) + V3(0, 6.4, 0), Kt(-6.2, -20)); NC.window(Kt(0.8, 8.8) + V3(0, 6.4, 0), Kt(0.8, -20))
		NC.fridge(Kt(7.9, 7.4) + V3(0, 0.4, 0), Kt(7.9, -20))
		if o.cake then NC.cake(Kt(o.cake.x or -0.8, 0) + V3(0, 3.6, 0), o.cake.lit, {noTable = true}) end
		if o.photo then NC.photo(Kt(1.6, 0) + V3(0, 3.62, 0), Kt(1.6, -20), o.photo) end
	else
		if o.cake then NC.cake(SqW(0, -5.6) + V3(0, -0.4, 0), o.cake.lit) end
		if o.clock then NC.clock(SqW(-12.5, -6.0) + V3(0, -0.4, 0), o.clock) end
		if o.chair then NC.chair(SqW(8, -3.5) + V3(0, -0.4, 0), SqW(8, 30), Color3.fromRGB(150, 112, 78)) end
	end
	if o.tub then NC.tub(o.tub) end
	for n, t in pairs(o.tags or {}) do NC.tag(n, t) end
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

-- camera helpers: still, eye level
local function X(t, extra) for k, v in pairs(extra or {}) do t[k] = v end return t end
local function close(a, e) return X({frame = "close", actor = a}, e) end
local function med(a, e) return X({frame = "medium", actor = a}, e) end
local function full(a, e) return X({frame = "full", actor = a}, e) end
local function two(a, b, side, e) return X({frame = "medium", actors = {a, b}, side = V3(0, 0, side or 1)}, e) end
local function ins(focus, side, e) return X({frame = "insert", focus = focus, from = V3(0, 0.12, side or 1), dist = 1.15}, e) end
local function L(t, e) for k, v in pairs(e or {}) do t[k] = v end return t end
local KIT, SQ = {look = "nc_kitchen"}, {look = "nc_grey"}

--<TIMING>
local CUE = {
}
local TALK = {
	[6] = {{"Grandpa", 1.84, 0.73, "nc6_1"}},
	[11] = {{"Sam", -0.07, 0.57, "nc11_1"}, {"Sam", 1.26, 0.99, "nc11_2"}},
	[12] = {{"Grandpa", 0.09, 0.36, "nc12_1"}, {"Grandpa", 1.01, 1.62, "nc12_2"}},
	[13] = {{"Sam", 0.14, 2.03, "nc13_1"}},
	[15] = {{"Sam", 0.12, 0.83, "nc15_1"}},
	[16] = {{"Mom", 0.13, 3.82, "nc16_1"}},
	[18] = {{"Sam", 1.41, 1.70, "nc18_1"}},
	[20] = {{"Sam", 0.15, 0.96, "nc20_1"}},
	[21] = {{"Juno", 0.13, 0.66, "nc21_1"}},
	[24] = {{"Sam", 1.26, 2.22, "nc24_1"}},
	[25] = {{"Grey", 1.13, 0.83, "nc25_1"}, {"Sam", 1.95, 0.25, "nc25_2"}},
	[27] = {{"Grandpa", 1.21, 0.93, "nc27_1"}},
	[28] = {{"Sam", 0.15, 0.73, "nc28_1"}, {"Sam", 1.35, 0.74, "nc28_2"}},
	[31] = {{"Grey", 0.14, 0.25, "nc31_1"}},
	[37] = {{"Grandpa", 0.18, 0.88, "nc37_1"}, {"Grandpa", 1.86, 2.18, "nc37_2"}},
	[38] = {{"Sam", 0.10, 1.69, "nc38_1"}, {"Sam", 1.86, 1.28, "nc38_2"}},
	[39] = {{"Grey", 1.05, 2.21, "nc39_1"}},
	[42] = {{"Grandpa", 1.45, 0.84, "nc42_1"}},
}
--</TIMING>

-- standing spots {feet, look}
local function kit(x, z, lx, lz) return {Kt(x, z), Kt(lx or x, lz or (z - 20))} end     -- kitchen: faces -z (the camera)
local function sq(x, z, lx, lz) return {SqW(x, z), SqW(lx or x, lz or (z + 20))} end    -- square: faces +z (the camera)
local SAM_K, GR_K, MOM_K = kit(-0.4, 4.4), kit(3.6, 4.4), kit(-4.4, 4.4)
local SAM_F = kit(6.4, 4.2)   -- Sam at the fridge
local SAM_S, GR_S, MOM_S, JUNO_S = sq(0, -8.1), sq(-3.9, -8.1), sq(3.9, -8.1), sq(-7.6, -7.0)
local TAGS_K = {Sam = "78", Mom = "41", Grandpa = "7"}
local FACES_K = {Sam = "neutral", Mom = "neutral", Grandpa = "glee"}
local function kitchen(o)
	local t = {kitchen = true, at = {Sam = SAM_K, Grandpa = GR_K, Mom = MOM_K}, faces = FACES_K}
	for k, v in pairs(o or {}) do t[k] = v end
	return t
end
local function party(o)
	local t = {crowd = true, cake = {lit = 9}, at = {Sam = SAM_S, Mom = MOM_S, Juno = JUNO_S}, faces = {Sam = "worried", Mom = "worried", Juno = "worried"}, chair = true, tags = {Sam = "78", Mom = "41"}}
	for k, v in pairs(o or {}) do t[k] = v end
	return t
end
local function empty(o)
	local t = {at = {Sam = sq(-2.4, -3.0), Juno = sq(2.4, -3.0)}, faces = {Sam = "neutral", Juno = "neutral"}}
	for k, v in pairs(o or {}) do t[k] = v end
	return t
end

local CAM = {
	[1] = {ins("FM_NC_Candles", -1, {dist = 1.6}), med("Sam")},
	[2] = {med("Sam")},
	[3] = {med("Mom"), med("Sam")},
	[4] = {med("Grandpa")},
	[5] = {med("Sam"), ins("FM_NC_Candles", -1, {dist = 1.6})},
	[6] = {med("Grandpa"), ins("FM_NC_Candles", -1, {dist = 1.6})},
	[7] = {med("Mom"), close("Grandpa")},
	[8] = {med("Sam")},
	[9] = {med("Sam"), ins("FM_NC_Photo", -1, {at = Kt(1.6, 0) + V3(0, 4.7, 0)})},
	[10] = {ins("FM_NC_Photo", -1, {at = Kt(1.6, 0) + V3(0, 4.7, 0)}), ins("FM_NC_Candles", -1, {dist = 1.6}), close("Sam")},
	[11] = {close("Sam"), med("Grandpa")},
	[12] = {close("Grandpa"), med("Grandpa")},
	[13] = {close("Sam"), med("Grandpa")},
	[14] = {close("Grandpa"), med("Sam")},
	[15] = {med("Sam"), med("Mom")},
	[16] = {close("Mom"), ins("FM_NC_Candles", -1, {dist = 1.6})},
	[17] = {ins("FM_NC_Candles", -1, {dist = 1.6}), med("Grandpa"), close("Sam")},
	[18] = {med("Sam"), ins("FM_NC_Poster", -1)},
	[19] = {ins("FM_NC_Poster", -1)},
	[20] = {two("Sam", "Juno", 1)},
	[21] = {close("Juno")},
	[22] = {full("Sam", {dist = 1.5}), two("Sam", "Juno", 1)},
	[23] = {close("Sam"), med("Juno"), close("Sam")},
	[24] = {full("Sam"), full("Juno"), full("Sam"), full("Juno")},
	[25] = {close("Grey"), med("Sam"), full("Grey")},
	[26] = {full("Sam", {dist = 1.3}), ins("FM_NC_Cake", 1)},
	[27] = {med("Grandpa"), two("Grandpa", "Sam", 1)},
	[28] = {close("Sam"), med("Sam")},
	[29] = {ins("FM_NC_Candles", 1, {dist = 1.6}), ins("FM_NC_Clock", 1)},
	[30] = {close("Sam")},
	[31] = {full("Sam", {dist = 1.3}), med("Mom")},
	[32] = {ins("FM_NC_Candles", 1, {dist = 1.6}), full("Sam", {dist = 1.3})},
	[33] = {ins("FM_NC_Candles", 1, {dist = 1.6}), close("Grandpa")},
	[34] = {ins("FM_NC_Candles", 1, {dist = 1.6}), med("Sam")},
	[35] = {med("Sam")},
	[36] = {med("Grandpa")},
	[37] = {close("Grandpa"), med("Grandpa"), close("Sam")},
	[38] = {close("Sam"), close("Sam")},
	[39] = {close("Grey"), med("Grey"), full("Sam", {dist = 1.3})},
	[40] = {close("Grandpa"), med("Grandpa")},
	[41] = {med("Sam"), full("Sam", {dist = 1.3})},
	[42] = {med("Grandpa"), full("Grandpa", {dist = 1.2})},
	[43] = {full("Sam", {dist = 1.6})},
}

local SPEC = {
	SET_KEEP = {"Street", "CAL", "KitchenRC"},
	CLIENT = function() CAL.client() end,
	---------------------------------------------------------------- the rule (kitchen)
	[1] = L({
		setup = function(K) stage(K, kitchen({cake = {lit = 9}})) end,
		run = function(K, S_) fx(S_, S_.ev("year1"), function() NC.snuff(1) end) end, beats = CAM[1]}, KIT),
	[2] = L({setup = function(K) stage(K, kitchen({cake = {lit = 8}})) end, beats = CAM[2]}, KIT),
	[3] = L({
		setup = function(K) stage(K, kitchen({cake = {lit = 8}, tags = {Sam = "78", Mom = "41"}, faces = {Sam = "neutral", Mom = "neutral", Grandpa = "glee"}})) end,
		run = function(K, S_) cue(K, S_, "Mom", S_.ev("forty3") - 0.4, nil, nil, "showL"); cue(K, S_, "Sam", S_.ev("seventy3") - 0.4, nil, nil, "showL") end, beats = CAM[3]}, KIT),
	[4] = L({setup = function(K) stage(K, kitchen({cake = {lit = 8}, tags = TAGS_K})) end, beats = CAM[4]}, KIT),
	[5] = L({setup = function(K) stage(K, kitchen({cake = {lit = 9}, tags = TAGS_K, faces = {Sam = "glee", Mom = "neutral", Grandpa = "glee"}})) end, beats = CAM[5]}, KIT),
	[6] = L({
		setup = function(K) stage(K, kitchen({cake = {lit = 0}, tags = TAGS_K, poses = {Grandpa = "reach"}})) end,
		run = function(K, S_)
			for i = 1, 9 do fx(S_, 0.15 + i * 0.1, function() local m = workspace.FX.NC:FindFirstChild("NC_Cake"); local f = m and m:FindFirstChild("Flame" .. i); if f then f.Transparency = 0 end end) end
			cue(K, S_, "Grandpa", 1.6, nil, nil, "none")
		end, beats = CAM[6]}, KIT),
	[7] = L({
		setup = function(K) stage(K, kitchen({cake = {lit = 9}, tags = TAGS_K, faces = {Sam = "glee", Mom = "glee", Grandpa = "glee"}})) end,
		run = function(K, S_)
			cue(K, S_, "Mom", 0.3, "agree"); cue(K, S_, "Sam", 0.5, "agree")
			for i = 1, 9 do fx(S_, S_.ev("out7") + i * 0.07, function() NC.snuff(i) end) end
		end, beats = CAM[7]}, KIT),
	[8] = L({setup = function(K) stage(K, kitchen({cake = {lit = 0}, tags = TAGS_K, faces = {Sam = "worried", Mom = "neutral", Grandpa = "glee"}})) end, beats = CAM[8]}, KIT),
	[9] = L({setup = function(K) stage(K, kitchen({cake = {lit = 0}, tags = TAGS_K, photo = "15", faces = {Sam = "uhoh", Mom = "neutral", Grandpa = "glee"}})) end, beats = CAM[9]}, KIT),
	[10] = L({setup = function(K) stage(K, kitchen({cake = {lit = 8}, tags = TAGS_K, photo = "15", faces = {Sam = "shocked", Mom = "neutral", Grandpa = "glee"}})) end, beats = CAM[10]}, KIT),
	[11] = L({setup = function(K) stage(K, kitchen({cake = {lit = 0}, tags = TAGS_K, faces = {Sam = "worried", Mom = "neutral", Grandpa = "glee"}})) end, beats = CAM[11]}, KIT),
	[12] = L({setup = function(K) stage(K, kitchen({cake = {lit = 0}, tags = TAGS_K, faces = {Sam = "worried", Mom = "neutral", Grandpa = "glee"}})) end, beats = CAM[12]}, KIT),
	[13] = L({setup = function(K) stage(K, kitchen({cake = {lit = 9}, tags = TAGS_K, faces = {Sam = "angry", Mom = "worried", Grandpa = "glee"}})) end, beats = CAM[13]}, KIT),
	[14] = L({setup = function(K) stage(K, kitchen({cake = {lit = 9}, tags = TAGS_K, faces = {Sam = "sad", Mom = "worried", Grandpa = "glee"}})) end, beats = CAM[14]}, KIT),
	[15] = L({
		setup = function(K) stage(K, kitchen({cake = {lit = 9}, tags = TAGS_K, faces = {Sam = "grimace", Mom = "worried", Grandpa = "glee"}})) end,
		run = function(K, S_) cue(K, S_, "Mom", 1.3, "disagree") end, beats = CAM[15]}, KIT),
	[16] = L({setup = function(K) stage(K, kitchen({cake = {lit = 9}, tags = TAGS_K, faces = {Sam = "worried", Mom = "worried", Grandpa = "glee"}})) end, beats = CAM[16]}, KIT),
	[17] = L({setup = function(K) stage(K, kitchen({cake = {lit = 9}, tags = TAGS_K, faces = {Sam = "scared", Mom = "worried", Grandpa = "worried"}})) end, beats = CAM[17]}, KIT),
	[18] = L({setup = function(K) stage(K, kitchen({cake = {lit = 9}, tags = {Sam = "78"}, at = {Sam = SAM_F}, faces = {Sam = "suspicious"}})) end, beats = CAM[18]}, KIT),
	[19] = L({setup = function(K) stage(K, kitchen({cake = {lit = 9}, tags = {Sam = "78"}, at = {Sam = SAM_F}, faces = {Sam = "stare"}})) end, beats = CAM[19]}, KIT),
	---------------------------------------------------------------- the plan (empty square)
	[20] = L({setup = function(K) stage(K, empty({faces = {Sam = "worried", Juno = "neutral"}})) end, beats = CAM[20]}, SQ),
	[21] = L({setup = function(K) stage(K, empty({faces = {Sam = "worried", Juno = "smirk"}})) end, beats = CAM[21]}, SQ),
	[22] = L({setup = function(K) stage(K, empty({faces = {Sam = "stare", Juno = "neutral"}})) end, beats = CAM[22]}, SQ),
	[23] = L({setup = function(K) stage(K, empty({faces = {Sam = "glee", Juno = "worried"}})) end, beats = CAM[23]}, SQ),
	[24] = L({
		setup = function(K) stage(K, empty({at = {Sam = sq(-14, -3, 14, -3), Juno = sq(-17, -3, 14, -3)}, faces = {Sam = "glee", Juno = "glee"}})) end,
		run = function(K, S_) walk(K, S_, 0.2, "Sam", SqW(14, -3), 11); walk(K, S_, 0.35, "Juno", SqW(11, -3), 11) end, beats = CAM[24]}, SQ),
	[25] = L({
		setup = function(K) stage(K, empty({chair = true, at = {Sam = sq(-2.6, -4.0), Grey = sq(2.6, -4.0)}, faces = {Sam = "worried", Grey = "suspicious"}})) end,
		run = function(K, S_) walk(K, S_, 2.0, "Grey", SqW(8, -2.6), 7); cue(K, S_, "Grey", 2.0, nil, "grimace") end, beats = CAM[25]}, SQ),
	---------------------------------------------------------------- the party (square, crowd, cake)
	[26] = L({setup = function(K) stage(K, party({clock = "11:50", at = {Sam = SAM_S, Mom = MOM_S, Juno = JUNO_S}})) end, beats = CAM[26]}, SQ),
	[27] = L({
		setup = function(K) stage(K, party({clock = "11:55", at = {Sam = SAM_S, Mom = MOM_S, Grandpa = sq(-11, -3.0)}, faces = {Sam = "worried", Mom = "worried", Grandpa = "worried"}, tags = {Sam = "78", Mom = "41", Grandpa = "7"}})) end,
		run = function(K, S_) walk(K, S_, 0.1, "Grandpa", SqW(-5.0, -3.0), 8); walk(K, S_, 1.5, "Grandpa", SqW(-3.9, -8.1), 7) end, beats = CAM[27]}, SQ),
	[28] = L({setup = function(K) stage(K, party({clock = "11:55", at = {Sam = SAM_S, Mom = MOM_S, Grandpa = GR_S}, faces = {Sam = "smirk", Mom = "worried", Grandpa = "worried"}, tags = {Sam = "78", Mom = "41", Grandpa = "7"}})) end, beats = CAM[28]}, SQ),
	[29] = L({setup = function(K) stage(K, party({clock = "11:58", at = {Sam = SAM_S, Mom = MOM_S, Grandpa = GR_S}, faces = {Sam = "worried", Mom = "scared", Grandpa = "worried"}, tags = {Sam = "78", Mom = "41", Grandpa = "7"}})) end, beats = CAM[29]}, SQ),
	[30] = L({
		setup = function(K) stage(K, party({clock = "11:59", at = {Sam = SAM_S, Mom = MOM_S, Grandpa = GR_S}, faces = {Sam = "worried", Mom = "scared", Grandpa = "worried"}, tags = {Sam = "78", Mom = "41", Grandpa = "7"}})) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("first30") - 0.5, nil, nil, "headdown"); fx(S_, S_.ev("first30"), function() NC.snuff(1) end); cue(K, S_, "Sam", S_.ev("first30") + 0.5, nil, nil, "none") end, beats = CAM[30]}, SQ),
	[31] = L({
		setup = function(K) stage(K, party({clock = "11:59", at = {Sam = SAM_S, Mom = MOM_S, Grandpa = GR_S}, faces = {Sam = "worried", Mom = "scared", Grandpa = "worried"}, tags = {Sam = "78", Mom = "41", Grandpa = "7"}})); NC.snuff(1) end,
		run = function(K, S_) fx(S_, S_.ev("ow31"), function() CAL.crowd({Back = true}, "grimace"); K.face("Mom", "grimace", 0.1) end) end, beats = CAM[31]}, SQ),
	[32] = L({
		setup = function(K) stage(K, party({clock = "11:59", mood = "grimace", at = {Sam = SAM_S, Mom = MOM_S, Grandpa = GR_S}, faces = {Sam = "worried", Mom = "grimace", Grandpa = "worried"}, tags = {Sam = "78", Mom = "41", Grandpa = "7"}})); NC.snuff(1) end,
		run = function(K, S_)
			fx(S_, S_.ev("two32"), function() NC.snuff(2) end); fx(S_, S_.ev("three32"), function() NC.snuff(3) end); fx(S_, S_.ev("four32"), function() NC.snuff(4) end)
		end, beats = CAM[32]}, SQ),
	[33] = L({
		setup = function(K) stage(K, party({clock = "11:59", mood = "grimace", at = {Sam = SAM_S, Mom = MOM_S, Grandpa = GR_S}, faces = {Sam = "worried", Mom = "grimace", Grandpa = "sad"}, tags = {Sam = "78", Mom = "41", Grandpa = "7"}})); for i = 1, 4 do NC.snuff(i) end end,
		run = function(K, S_)
			fx(S_, 0.05, function() NC.snuff(5) end); fx(S_, 0.3, function() NC.snuff(6) end); fx(S_, 0.55, function() NC.snuff(7) end); fx(S_, S_.ev("eight33"), function() NC.snuff(8) end)
		end, beats = CAM[33]}, SQ),
	[34] = L({
		setup = function(K) stage(K, party({clock = "11:59", mood = "grimace", at = {Sam = SAM_S, Mom = MOM_S, Grandpa = GR_S}, faces = {Sam = "worried", Mom = "grimace", Grandpa = "sad"}, tags = {Sam = "78", Mom = "41", Grandpa = "7"}})); for i = 1, 8 do NC.snuff(i) end end,
		run = function(K, S_) fx(S_, S_.ev("nine34"), function() NC.snuff(9) end); fx(S_, S_.ev("bell34"), function() NC.clockText("12:00") end) end, beats = CAM[34]}, SQ),
	[35] = L({
		setup = function(K) stage(K, party({clock = "12:00", cake = {lit = 0}, mood = "uhoh", at = {Sam = SAM_S, Mom = MOM_S, Grandpa = GR_S}, faces = {Sam = "shocked", Mom = "shocked", Grandpa = "sad"}, tags = {Sam = "78", Mom = "41", Grandpa = "7"}})) end,
		run = function(K, S_)
			fx(S_, S_.ev("flicker35"), function() NC.tagText("Sam", "77.97"); NC.tagText("Mom", "40.97") end)
			fx(S_, S_.ev("flicker35") + 0.25, function() NC.tagText("Sam", "78"); NC.tagText("Mom", "41") end)
			fx(S_, S_.ev("flicker35") + 0.5, function() NC.tagText("Sam", "77.97"); NC.tagText("Mom", "40.97") end)
		end, beats = CAM[35]}, SQ),
	[36] = L({setup = function(K) stage(K, party({clock = "12:00", cake = {lit = 0}, mood = "uhoh", at = {Sam = SAM_S, Mom = MOM_S, Grandpa = GR_S}, faces = {Sam = "stare", Mom = "worried", Grandpa = "sad"}, tags = {Sam = "77.97", Mom = "40.97", Grandpa = "7"}})) end, beats = CAM[36]}, SQ),
	[37] = L({setup = function(K) stage(K, party({clock = "12:00", cake = {lit = 0}, mood = "neutral", at = {Sam = SAM_S, Mom = MOM_S, Grandpa = GR_S}, faces = {Sam = "worried", Mom = "worried", Grandpa = "sad"}, tags = {Sam = "77.97", Mom = "40.97", Grandpa = "7"}})) end, beats = CAM[37]}, SQ),
	[38] = L({setup = function(K) stage(K, party({clock = "12:00", cake = {lit = 0}, mood = "neutral", at = {Sam = SAM_S, Mom = MOM_S, Grandpa = GR_S}, faces = {Sam = "angry", Mom = "worried", Grandpa = "sad"}, tags = {Sam = "77.97", Mom = "40.97", Grandpa = "7"}})) end, beats = CAM[38]}, SQ),
	[39] = L({setup = function(K) stage(K, party({clock = "12:00", cake = {lit = 0}, at = {Sam = SAM_S, Mom = MOM_S, Grandpa = GR_S, Grey = sq(7.8, -8.1)}, faces = {Sam = "smirk", Mom = "glee", Grandpa = "worried", Grey = "smirk"}, tags = {Sam = "77.97", Mom = "40.97", Grandpa = "7"}})) end, beats = CAM[39]}, SQ),
	[40] = L({setup = function(K) stage(K, party({clock = "12:00", cake = {lit = 0}, at = {Sam = SAM_S, Mom = MOM_S, Grandpa = GR_S}, faces = {Sam = "glee", Mom = "glee", Grandpa = "laugh"}, tags = {Sam = "77.97", Mom = "40.97", Grandpa = "7"}})) end, beats = CAM[40]}, SQ),
	[41] = L({setup = function(K) stage(K, party({clock = "12:00", cake = {lit = 0}, mood = "laugh", at = {Sam = SAM_S, Mom = MOM_S, Grandpa = GR_S}, faces = {Sam = "glee", Mom = "glee", Grandpa = "glee"}, tags = {Sam = "77.97", Mom = "40.97", Grandpa = "7"}})) end, beats = CAM[41]}, SQ),
	[42] = L({
		setup = function(K) stage(K, party({clock = "12:00", cake = {lit = 0}, mood = "glee", tub = "Grandpa", poses = {Grandpa = "carry"}, at = {Sam = SAM_S, Mom = MOM_S, Grandpa = GR_S}, faces = {Sam = "glee", Mom = "glee", Grandpa = "glee"}, tags = {Sam = "77.97", Mom = "40.97", Grandpa = "7"}})) end,
		beats = CAM[42]}, SQ),
	[43] = L({setup = function(K) stage(K, party({clock = "12:00", cake = {lit = 9}, mood = "glee", at = {Sam = sq(-1.9, -8.1), Grandpa = sq(1.9, -8.1), Mom = MOM_S}, faces = {Sam = "glee", Grandpa = "glee", Mom = "glee"}, tags = {Sam = "77.97", Grandpa = "7"}})) end, beats = CAM[43]}, SQ),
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
