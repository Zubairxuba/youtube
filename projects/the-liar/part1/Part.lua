-- "The Liar" (44 lines). Sets: YD school yard + LI additions, MN Birch Street (morning / night), RC kitchen. See roblox/src/LI.lua.
-- Camera side: yard = +z, street and kitchen = -z. Shots hold still (WORKFLOW §5): no helper adds a move. Beat lists cycle.
-- Balloon counts: Leo 12 on the first day, 14 after sunrise (lunch lie + window lie), 13 after the top window, 0 at the end.
local V3 = Vector3.new
local RS = game:GetService("ReplicatedStorage")
local LI = require(RS:WaitForChild("LI"))
local RC = require(RS:WaitForChild("RC"))
local Y, St, Kt = LI.Y, LI.St, LI.Kt
local TOP = 6.2   -- studs above the head that a balloon bunch needs in frame

local function sunOff()
	local L = game:GetService("Lighting")
	local sky = L:FindFirstChildOfClass("Sky"); if sky then sky.CelestialBodiesShown = false end
	local sr = L:FindFirstChildOfClass("SunRaysEffect"); if sr then sr.Intensity = 0 end
	local at = L:FindFirstChildOfClass("Atmosphere"); if at then at.Glare = 0 end
end
local function hideNames()
	for _, m in ipairs(workspace.Cast:GetChildren()) do local h = m:FindFirstChildOfClass("Humanoid"); if h then h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end end
end
-- o.at = actors on stage {pos, look}; every other key is set state (LI.reset first, so every line is self-contained)
local function stage(K, o)
	sunOff(); hideNames(); RC.bowl(false)
	local yard = workspace.Set:FindFirstChild("Yard")
	if yard then   -- Play-only tidy-up of The Fourth Bell's yard
		for _, n in ipairs({"Kids", "Oak", "Table1", "Table2", "Table3"}) do local d = yard:FindFirstChild(n); if d then d.Parent = nil end end   -- window mannequins; the oak covered the balloons
		local h = yard:FindFirstChild("HedgeFarBack"); if h then h.Transparency = 1 end   -- it showed as a blue slab behind the street
		local nb = yard:FindFirstChild("NameBoard"); if nb then nb.SurfaceGui.Face = Enum.NormalId.Back end   -- the name faces the yard
		yard.Ground.Color = Color3.fromRGB(142, 138, 128)
	end
	local street = workspace.Set:FindFirstChild("Street")
	if street then for _, d in ipairs(street:GetChildren()) do if d.Name:match("^Truck") or d.Name == "Stand" or d.Name == "LaneDash" then d.Parent = nil end end end
	-- Birch Street's far background trees stand inside the school yard: show them only on street lines
	local onStreet = false
	for _, p in pairs(o.at or {}) do if p[1].Z < -200 then onStreet = true end end
	local SS = game:GetService("ServerStorage")
	local far = (street and street:FindFirstChild("Far")) or SS:FindFirstChild("LI_Far")
	if far and street then far.Name = onStreet and "Far" or "LI_Far"; far.Parent = onStreet and street or SS end
	local names = {}
	for n in pairs(o.at or {}) do names[#names + 1] = n end
	for _, n in ipairs(names) do LI.unfloat(n) end
	K.only(table.unpack(names))
	LI.reset(o)
	for n, p in pairs(o.at or {}) do K.place(n, p[1], p[2]); K.noFidget(n); K.anim(n, "idle", 0) end
	for n, f in pairs(o.faces or {}) do K.face(n, f, 0) end
	for n, p in pairs(o.poses or {}) do K.pose(n, p, 0) end
end
local function cue(K, S_, who, t, anim, face, pose)
	S_.at(math.max(0, t), function()
		if anim then K.anim(who, anim, 0.15) end
		if face then K.face(who, face, 0.2) end
		if pose then K.pose(who, pose ~= "none" and pose or nil, 0.25) end
	end)
end
local function walk(K, S_, t, who, to, speed) S_.at(t, function() task.spawn(K.walk, who, to, speed or 7) end) end
local function fx(S_, t, f) S_.at(math.max(0, t), f) end
-- hang an actor in the air (feet at a), drifting to b
local function hang(K, name, a, b, look, dur, kick)
	LI.float(K, name, a, b, look, dur, kick)
	K.pose(name, "holdup", 0)
end

-- camera helpers: still, eye level
local function X(t, extra) for k, v in pairs(extra or {}) do t[k] = v end return t end
local function close(a, e) return X({frame = "close", actor = a}, e) end
local function med(a, e) return X({frame = "medium", actor = a}, e) end
local function full(a, e) return X({frame = "full", actor = a}, e) end
local function two(a, b, side, e) return X({frame = "medium", actors = {a, b}, side = V3(0, 0, side)}, e) end
local function ins(focus, side, e) return X({frame = "insert", focus = focus, from = V3(0, 0.12, side), dist = 1.15}, e) end
-- a fixed hand camera in a set's own coordinates {x, y, z, lookx, looky, lookz, fov}
local function key(F, a)
	local k = {a[1], a[2], a[3]}
	return {{0, F(k[1], k[2], k[3]), F(a[4], a[5], a[6]), a[7]}, {1, F(k[1], k[2], k[3]), F(a[4], a[5], a[6]), a[7]}}
end
local function L(t, e) for k, v in pairs(e or {}) do t[k] = v end return t end
local MORN, DAY, NIGHT, SUN, KIT = {look = "if_morning"}, {look = "if_day"}, {look = "if_street"}, {look = "golden"}, {look = "if_day"}

--<TIMING>
local CUE = {
}
local TALK = {
	[8] = {{"Juno", 0.01, 0.57, "li8_1"}, {"Juno", 1.36, 1.13, "li8_2"}},
	[11] = {{"Leo", 0.24, 0.49, "li11_1"}, {"Leo", 1.24, 0.42, "li11_2"}},
	[15] = {{"Grey", 0.20, 0.50, "li15_1"}},
	[17] = {{"Leo", 0.08, 1.04, "li17_1"}},
	[23] = {{"Sam", 0.19, 0.42, "li23_1"}, {"Sam", 1.08, 1.05, "li23_2"}},
	[24] = {{"Leo", 0.08, 0.48, "li24_1"}, {"Leo", 1.10, 1.84, "li24_2"}},
	[27] = {{"Sam", 0.55, 0.25, "li27_1"}},
	[28] = {{"Sam", 1.58, 0.92, "li28_1"}},
	[34] = {{"Sam", 1.57, 0.75, "li34_1"}},
	[37] = {{"Sam", 0.34, 1.00, "li37_1"}, {"Sam", 1.89, 0.96, "li37_2"}},
	[38] = {{"Leo", 0.61, 1.37, "li38_1"}},
	[40] = {{"Leo", 2.00, 0.62, "li40_1"}},
}
--</TIMING>

-- standing spots {feet, look}
local function yd(x, z, lx, lz) return {Y(x, 0, z), Y(lx or x, 0, lz or (z + 20))} end
local function str(x, z, lx, lz) return {St(x, 0, z), St(lx or x, 0, lz or (z - 20))} end
local function kit(x, z, lx, lz) return {Kt(x, 0, z), Kt(lx or x, 0, lz or (z - 20))} end
local MOM_KIT = kit(-5.4, 2.2, -3.5, -8)
local AIR = Y(8.2, 10.6, -29.6)          -- Leo's feet beside the top window
local LAND = Y(9, 0, -22)                -- where he lands
local LOOKOUT = Y(9, 0, 20)              -- a point toward the yard camera

local CAM = {
	[1] = {key(St, {-15, 17.6, -1, -15, 17.6, 22, 55}), med("Kid2", {top = TOP}), med("Leo", {top = TOP})},
	[2] = {close("Kid3"), full("Kid3", {top = TOP})},
	[3] = {two("Kid1", "Kid2", -1, {top = TOP}), full("Otto", {top = TOP}), {frame = "insert", at = {actor = "Otto", off = V3(0, -2.6, 0)}, span = 4.2, from = V3(0, 0.25, -1)}},
	[4] = {med("Juno", {top = TOP})},
	[5] = {two("Juno", "Kid4", 1, {top = TOP}), med("Kid5", {top = TOP})},
	[6] = {full("Leo", {top = TOP}), med("Leo", {top = TOP})},
	[7] = {med("Leo", {top = TOP}), ins("FM_Scale", 1), close("Leo")},
	[8] = {close("Juno"), full("Leo", {top = TOP})},
	[9] = {full("Leo", {top = TOP}), close("Sam")},
	[10] = {key(Y, {10.2, 3.8, 7.5, 10.2, 3.4, -3.2, 55}), ins("FM_Lunch", 1, {from = V3(0, 0.9, 1)})},
	[11] = {med("Leo", {pad = 0.5})},
	[12] = {med("Leo", {pad = 0.6})},
	[13] = {med("Sam"), key(Y, {-8.5, 5.0, -11, -15.5, 4.2, -28, 55})},
	[14] = {key(Y, {-19.2, 4.5, -23.5, -19, 4.6, -32.6, 55}), close("Sam")},
	[15] = {med("Grey", {pad = 0.6}), close("Grey")},
	[16] = {close("Sam")},
	[17] = {med("Leo", {top = TOP})},
	[18] = {med("Grey", {pad = 0.7}), close("Sam")},
	[19] = {full("Sam"), med("Sam"), close("Sam")},
	[20] = {full("Sam"), ins("FM_OpenWin", -1)},
	[21] = {key(St, {-21, 7.4, 5.8, -21, 7.4, 25, 55})},
	[22] = {key(St, {-15, 19, -3, -15, 19, 23, 55}), full("Sam")},
	[23] = {close("Sam"), med("Sam")},
	[24] = {med("Leo", {top = TOP}), ins("FM_Clock", 1)},
	[25] = {ins("FM_Clock", 1), key(Y, {9, 5, -4, 8.4, 19.5, -29, 52})},
	[26] = {close("Sam")},
	[27] = {close("Sam"), ins("FM_TopWin", 1)},
	[28] = {key(Y, {-5, 6.5, -1, 3.8, 8.6, -21, 62}), close("Sam")},
	[29] = {med("Leo"), key(Y, {9.8, 14.4, -14.6, 9.8, 14.4, -31, 60})},
	[30] = {key(Y, {10.1, 14.4, -14.6, 10.1, 14.4, -31, 60}), med("Leo", {top = TOP})},
	[31] = {med("Leo", {top = TOP}), ins("FM_Math", 1)},
	[32] = {full("Leo", {top = TOP}), full("Leo", {top = TOP})},
	[33] = {close("Sam"), full("Sam", {pad = 0.5})},
	[34] = {med("Leo", {top = TOP}), close("Sam", {pad = 0.5})},
	[35] = {close("Leo"), ins("FM_Lunch", 1, {from = V3(0, 0.9, 1)})},
	[36] = {med("Leo", {top = TOP}), ins("FM_Cal", -1)},
	[37] = {close("Sam"), med("Leo")},
	[38] = {med("Leo"), close("Leo")},
	[39] = {close("Sam"), close("Mom"), ins("FM_Loaf", -1, {from = V3(0, 0.75, -1)})},
	[40] = {ins("FM_Stack", 1, {from = V3(0, 0.7, 1)}), full("Leo", {top = TOP}), med("Leo", {top = TOP})},
	[41] = {med("Leo", {top = TOP}), med("Leo", {top = TOP}), full("Leo", {top = TOP})},
	[42] = {close("Leo"), close("Sam")},
	[43] = {med("Mom", {pad = 0.6}), key(Kt, {0, 9.2, -7.4, 0, 3.5, -0.5, 62})},
	[44] = {med("Sam", {pad = 0.5}), med("Leo", {pad = 0.8}), two("Leo", "Sam", 1)},
}

-- night one: the porch. sunrise: Leo's house. then the yard.
local WIN_SAM = yd(-12.5, -22, -12.5, 0)
local function lunch(o)   -- the blanket scene; extra keys overwrite
	local t = {blanket = true, balloons = {Leo = 12}, at = {Sam = yd(11, -3.2, 13.6, 8), Leo = yd(16.4, -3.2, 14.4, 8)}}
	for k, v in pairs(o or {}) do t[k] = v end
	return t
end
local FULL = {Sam = yd(10.2, -3.2, 14, 8), Leo = yd(16.6, -3.2, 14.6, 8)}   -- apart, so a single never catches the other one's arm
local function grass(o)
	local t = {greyHole = true, topHole = true, balloons = {Leo = 13}, at = {Leo = yd(11.8, -22, 9.4, -8), Sam = yd(4.8, -22, 8, -8)}}
	for k, v in pairs(o or {}) do t[k] = v end
	return t
end

local SPEC = {
	SET_KEEP = {"Street", "Yard", "KitchenRC", "LI"},
	CLIENT = function() LI.client() end,

	---------------------------------------------------------------- the rule
	[1] = L({beat = "hook",
		setup = function(K)
			stage(K, {balloons = {Leo = 14, Kid1 = 2, Kid2 = 3}, at = {Kid1 = str(2, 14), Kid2 = str(12.6, 14), Leo = str(-15, 22)}, faces = {Kid1 = "glee", Kid2 = "awkward", Leo = "scared"}})
			hang(K, "Leo", St(-15, 13.2, 22), St(-15, 14.6, 22), St(-15, 14, 0), 3.8)
		end,
		beats = CAM[1]}, MORN),
	[2] = L({
		setup = function(K) stage(K, {at = {Kid3 = str(10, 16)}, faces = {Kid3 = "neutral"}}) end,
		run = function(K, S_)
			fx(S_, S_.ev("tie2"), function() LI.balloons("Kid3", 1) end); cue(K, S_, "Kid3", S_.ev("tie2"), nil, "uhoh")
			fx(S_, S_.ev("lift2"), function() hang(K, "Kid3", St(10, 0, 16), St(10, 1.3, 16), St(10, 0, -4), 0.8, false); K.pose("Kid3", "handup", 0.2) end)
			cue(K, S_, "Kid3", S_.ev("lift2") + 0.2, nil, "shocked")
		end, beats = CAM[2]}, MORN),
	[3] = L({
		setup = function(K)
			stage(K, {balloons = {Kid1 = 2, Kid2 = 3, Otto = 9}, at = {Kid1 = str(4.6, 14), Kid2 = str(8.6, 14), Otto = str(22, 16)}, faces = {Kid1 = "glee", Kid2 = "smirk", Otto = "awkward"}})
			LI.boots("Otto")
		end,
		run = function(K, S_) cue(K, S_, "Otto", S_.ev("boots3"), nil, "grimace") end, beats = CAM[3]}, MORN),
	[4] = L({
		setup = function(K) stage(K, {balloons = {Juno = 1, Kid4 = 0, Kid5 = 1}, at = {Juno = yd(-2, -12)}, faces = {Juno = "worried"}}) end,
		run = function(K, S_) cue(K, S_, "Juno", 0.5, nil, "awkward", "holdup") end, beats = CAM[4]}, DAY),
	[5] = L({
		setup = function(K) stage(K, {balloons = {Juno = 1, Kid5 = 1}, at = {Juno = yd(-3.4, -12, 2, -5), Kid4 = yd(0.6, -12, -6, -5), Kid5 = yd(14, -12)},
			faces = {Juno = "worried", Kid4 = "neutral", Kid5 = "awkward"}}) end,
		run = function(K, S_)
			fx(S_, S_.ev("truth5"), function() LI.pop("Juno", 0) end)
			cue(K, S_, "Juno", S_.ev("truth5"), "agree", "glee"); cue(K, S_, "Kid4", S_.ev("truth5") + 0.1, nil, "shocked")
			fx(S_, S_.ev("true5"), function() LI.pop("Kid5", 0) end); cue(K, S_, "Kid5", S_.ev("true5"), "cheer", "laugh")
		end, beats = CAM[5]}, DAY),
	---------------------------------------------------------------- Leo
	[6] = L({
		setup = function(K) stage(K, {balloons = {Leo = 12, Kid1 = 1}, at = {Leo = yd(4, -19), Kid1 = yd(-8, -18, 2, -6)}, faces = {Leo = "awkward", Kid1 = "suspicious"}}) end,
		run = function(K, S_) walk(K, S_, 0.05, "Leo", Y(4, 0, -12), 6); cue(K, S_, "Leo", S_.ev("leo6"), nil, "awkward") end, beats = CAM[6]}, DAY),
	[7] = L({
		setup = function(K) stage(K, {scale = true, balloons = {Leo = 12}, at = {Leo = yd(5, -12)}, faces = {Leo = "worried"}}) end,
		run = function(K, S_) cue(K, S_, "Leo", S_.ev("sixty7"), nil, "sad", "headdown") end, beats = CAM[7]}, DAY),
	[8] = L({
		setup = function(K) stage(K, {balloons = {Leo = 12}, at = {Juno = yd(-4.6, -9), Sam = yd(-10, -9, -2, 6), Leo = yd(7, -14)}, faces = {Juno = "worried", Sam = "worried", Leo = "neutral"}, poses = {Juno = "sleeves"}}) end,
		run = function(K, S_) cue(K, S_, "Juno", S_.ev("down8"), nil, "scared") end, beats = CAM[8]}, DAY),
	[9] = L({
		setup = function(K) stage(K, {balloons = {Leo = 12}, at = {Leo = yd(5, -12), Kid1 = yd(0, -14), Kid2 = yd(10, -14), Sam = yd(-8, -9)}, faces = {Leo = "sad", Kid1 = "suspicious", Kid2 = "suspicious", Sam = "worried"}, poses = {Leo = "headdown"}}) end,
		run = function(K, S_) walk(K, S_, 0.05, "Kid1", Y(-6, 0, -18), 6); walk(K, S_, 0.15, "Kid2", Y(16, 0, -18), 6); cue(K, S_, "Sam", S_.ev("asked9"), nil, "sad", "headdown") end, beats = CAM[9]}, DAY),
	---------------------------------------------------------------- lunch
	[10] = L({
		setup = function(K) stage(K, lunch({at = {Sam = yd(7, -3.2, 22, -3.2), Leo = yd(16.4, -3.2, 14.4, 8)}, faces = {Sam = "neutral", Leo = "glee"}})); LI.lunch(Y(11, 0.65, 0.8), Y(11, 0.65, 10)) end,
		run = function(K, S_)
			walk(K, S_, 0.0, "Sam", Y(11, 0, -3.2), 7)
			fx(S_, 1.15, function() K.turn("Sam", Y(14, 3, 8)) end); cue(K, S_, "Sam", S_.ev("lunch10"), nil, "sad", "headdown")
		end, beats = CAM[10]}, DAY),
	[11] = L({
		setup = function(K) stage(K, lunch({faces = {Sam = "neutral", Leo = "glee"}, poses = {Leo = "reach"}})); LI.hold("Leo", "sandwich") end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("hungry11"), nil, "glee") end, beats = CAM[11]}, DAY),
	[12] = L({
		setup = function(K) stage(K, lunch({faces = {Sam = "glee", Leo = "awkward"}, poses = {Sam = "carry", Leo = "clutch"}})); LI.hold("Sam", "sandwich") end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("lucky12"), nil, "laugh") end, beats = CAM[12]}, DAY),
	---------------------------------------------------------------- the window
	[13] = L({
		setup = function(K) stage(K, {balloons = {Leo = 12}, at = {Sam = yd(-12.5, -22, -17, -14), Leo = yd(-2, -16)}, faces = {Sam = "laugh"}}); LI.hold("Sam", "ball") end,
		run = function(K, S_)
			local t = S_.ev("throw13")
			cue(K, S_, "Sam", t - 0.3, nil, "glee", "handup")
			fx(S_, t, function() LI.drop("Sam", "ball"); LI.ball(Y(-13.8, 5.6, -22.4), Y(-19, 4.6, -32), math.max(0.5, S_.dur - t + 0.25), 3.2) end)
			cue(K, S_, "Sam", t + 0.25, nil, "uhoh", "reach")
		end, beats = CAM[13]}, DAY),
	[14] = L({
		setup = function(K) stage(K, {balloons = {Leo = 12}, at = {Sam = WIN_SAM, Leo = yd(-3, -16)}, faces = {Sam = "shocked"}}) end,
		run = function(K, S_)
			fx(S_, S_.ev("crash14"), function() LI.smash("HoleGrey") end)
			cue(K, S_, "Sam", S_.ev("crash14") + 0.1, nil, "shocked", "flinch")
		end, beats = CAM[14]}, DAY),
	[15] = L({
		setup = function(K) stage(K, {greyHole = true, balloons = {Leo = 12}, at = {Grey = yd(-4.5, -29.5, -5, -10), Sam = WIN_SAM}, faces = {Grey = "angry", Sam = "scared"}}); LI.shards(Y(-19, 0, -30.5)) end,
		run = function(K, S_) walk(K, S_, 0.0, "Grey", Y(-5, 0, -24.5), 8); cue(K, S_, "Grey", S_.ev("who15") + 0.75, nil, "angry", "reach") end, beats = CAM[15]}, DAY),
	[16] = L({
		setup = function(K) stage(K, {greyHole = true, balloons = {Leo = 12}, at = {Sam = WIN_SAM, Grey = yd(-5, -24.5)}, faces = {Sam = "scared", Grey = "angry"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("open16"), nil, "shocked"); cue(K, S_, "Sam", S_.ev("open16") + 0.7, nil, "scared", "headdown") end, beats = CAM[16]}, DAY),
	[17] = L({
		setup = function(K) stage(K, {greyHole = true, balloons = {Leo = 12}, at = {Leo = yd(-19.5, -21, -17, -6), Sam = WIN_SAM, Grey = yd(-5, -24.5)}, faces = {Leo = "worried", Sam = "scared", Grey = "angry"}}) end,
		run = function(K, S_) walk(K, S_, 0.0, "Leo", Y(-19.2, 0, -18.4), 5); cue(K, S_, "Leo", S_.ev("broke17"), nil, "worried") end, beats = CAM[17]}, DAY),
	[18] = L({
		setup = function(K) stage(K, {greyHole = true, balloons = {Leo = 12}, at = {Grey = yd(-5, -24.5, -14, -12), Sam = WIN_SAM, Leo = yd(-19.2, -18.4)}, faces = {Grey = "angry", Sam = "worried", Leo = "sad"}, poses = {Grey = "reach"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("let18") - 0.2, nil, "sad", "headdown") end, beats = CAM[18]}, DAY),
	---------------------------------------------------------------- that night / sunrise
	[19] = L({
		setup = function(K) stage(K, {at = {Sam = str(22, 24)}, faces = {Sam = "worried"}, poses = {Sam = "pockets"}}) end,
		run = function(K, S_)
			cue(K, S_, "Sam", S_.ev("two19"), nil, "awkward", "none"); cue(K, S_, "Sam", S_.ev("one19"), nil, "glee")
		end, beats = CAM[19]}, NIGHT),
	[20] = L({
		setup = function(K) stage(K, {at = {Sam = str(-12.5, 22.5, -21, 22.5)}, faces = {Sam = "worried"}}) end,
		run = function(K, S_) walk(K, S_, 0.0, "Sam", St(-19.5, 0, 22.5), 6) end, beats = CAM[20]}, MORN),
	[21] = L({
		setup = function(K)
			stage(K, {balloons = {Leo = 14}, at = {Sam = str(-21, 25), Leo = str(-21, 25.6)}, faces = {Sam = "neutral", Leo = "scared"}})
			hang(K, "Leo", St(-21, 6.75, 25.1), St(-21, 6.45, 25.1), St(-21, 7, 0), 0.9, false); LI.lace("Leo")
		end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("lace21") + 0.25, nil, "shocked", "lookup") end, beats = CAM[21]}, MORN),
	[22] = L({
		setup = function(K)
			stage(K, {balloons = {Leo = 14}, at = {Sam = str(-24, 14), Leo = str(-19, 23)}, faces = {Sam = "shocked", Leo = "scared"}, poses = {Sam = "lookup"}})
			hang(K, "Leo", St(-19, 13.4, 23), St(-11.5, 15.8, 23), St(-15, 14, 0), 2.6); LI.lace("Leo")
		end, beats = CAM[22]}, MORN),
	[23] = L({
		setup = function(K)
			stage(K, {time = "8:12", greyHole = true, balloons = {Leo = 14}, at = {Sam = yd(1, -17), Leo = yd(6, -28)}, faces = {Sam = "scared", Leo = "scared"}, poses = {Sam = "lookup"}})
			hang(K, "Leo", Y(5.5, 8.4, -28.6), Y(6.6, 9.2, -29), LOOKOUT, 2.4)
		end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("back23") + 0.8, nil, "shocked", "reach") end, beats = CAM[23]}, SUN),
	[24] = L({
		setup = function(K)
			stage(K, {time = "8:12", greyHole = true, balloons = {Leo = 14}, at = {Sam = yd(1, -17), Leo = yd(6.6, -29)}, faces = {Leo = "worried", Sam = "scared"}})
			hang(K, "Leo", Y(6.6, 9.2, -29), Y(7.4, 10.0, -29.3), LOOKOUT, 3.2)
		end,
		run = function(K, S_) cue(K, S_, "Leo", S_.ev("nine24"), nil, "scared") end, beats = CAM[24]}, SUN),
	[25] = L({
		setup = function(K)
			stage(K, {time = "8:12", greyHole = true, balloons = {Leo = 14}, at = {Sam = yd(1, -17), Leo = yd(8, -29.4)}, faces = {Leo = "scared"}})
			hang(K, "Leo", Y(8, 12.4, -29.4), Y(8.6, 15.0, -29.6), LOOKOUT, 2.3)
		end, beats = CAM[25]}, SUN),
	[26] = L({
		setup = function(K) stage(K, {time = "8:13", greyHole = true, at = {Sam = yd(1, -17)}, faces = {Sam = "worried"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("words26"), nil, "suspicious") end, beats = CAM[26]}, SUN),
	[27] = L({
		setup = function(K) stage(K, {time = "8:13", greyHole = true, at = {Sam = yd(1, -17)}, faces = {Sam = "suspicious"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("which27"), nil, "smirk") end, beats = CAM[27]}, SUN),
	[28] = L({
		setup = function(K)
			stage(K, {time = "8:13", greyHole = true, balloons = {Leo = 14}, at = {Sam = yd(1, -17, 8, -11), Leo = yd(8.2, -29.6)}, faces = {Sam = "angry", Leo = "worried"}})
			hang(K, "Leo", AIR, AIR, LOOKOUT, 1); LI.hold("Sam", "ball")
		end,
		run = function(K, S_)
			local t = S_.ev("throw28")
			cue(K, S_, "Sam", t - 0.35, nil, nil, "handup")
			fx(S_, t, function() LI.drop("Sam", "ball"); LI.ball(Y(0, 5.6, -17.4), AIR + V3(-1.5, 3.4, 0.6), math.max(0.6, S_.dur - t), 4.5) end)
			cue(K, S_, "Sam", S_.ev("break28"), nil, "shocked", "reach")
		end, beats = CAM[28]}, SUN),
	[29] = L({
		setup = function(K)
			stage(K, {time = "8:14", greyHole = true, balloons = {Leo = 14}, at = {Leo = yd(8.2, -29.6)}, faces = {Leo = "shocked"}})
			hang(K, "Leo", AIR, AIR, LOOKOUT, 1)
		end,
		run = function(K, S_)
			fx(S_, S_.ev("catch29"), function() LI.hold("Leo", "ball"); K.pose("Leo", "handup", 0.15) end)
			cue(K, S_, "Leo", S_.ev("catch29") + 0.3, nil, "smirk")
		end, beats = CAM[29]}, SUN),
	[30] = L({
		setup = function(K)
			stage(K, {time = "8:14", greyHole = true, balloons = {Leo = 14}, at = {Leo = yd(8.2, -29.6)}, faces = {Leo = "angry"}})
			hang(K, "Leo", AIR, AIR, LOOKOUT, 1); K.pose("Leo", "handup", 0)
		end,
		run = function(K, S_)
			local t = S_.ev("smash30")
			fx(S_, t - 0.18, function() LI.ball(AIR + V3(1.8, 4.4, 0.4), Y(12, 13.4, -32.4), 0.18, 0.2) end)
			fx(S_, t, function() LI.ballHide(); LI.smash("HoleTop") end)
			fx(S_, S_.ev("pop30"), function() LI.pop("Leo", 13) end); cue(K, S_, "Leo", S_.ev("pop30"), nil, "shocked", "holdup")
		end, beats = CAM[30]}, SUN),
	[31] = L({
		setup = function(K)
			stage(K, {time = "8:14", greyHole = true, topHole = true, math = true, balloons = {Leo = 13}, at = {Leo = yd(8.2, -29)}, faces = {Leo = "uhoh"}})
			hang(K, "Leo", Y(8.4, 10.4, -28.6), Y(8.6, 9.6, -27.6), LOOKOUT, 3.3)
		end,
		run = function(K, S_) cue(K, S_, "Leo", S_.ev("lbs31"), nil, "glee") end, beats = CAM[31]}, SUN),
	[32] = L({
		setup = function(K)
			stage(K, {time = "8:15", greyHole = true, topHole = true, balloons = {Leo = 13}, at = {Leo = yd(9, -22)}, faces = {Leo = "glee"}})
			hang(K, "Leo", Y(8.8, 8.0, -25.5), LAND, LOOKOUT, 2.2, false)
		end,
		run = function(K, S_)
			fx(S_, math.max(2.25, S_.ev("land32")), function() LI.unfloat("Leo"); K.place("Leo", LAND, LOOKOUT); K.pose("Leo", "holdup", 0.2) end)
			cue(K, S_, "Leo", S_.ev("land32") + 0.2, nil, "laugh")
		end, beats = CAM[32]}, SUN),
	---------------------------------------------------------------- the price
	[33] = L({
		setup = function(K) stage(K, {time = "3:30", greyHole = true, topHole = true, at = {Sam = yd(-16.6, -23, -12, -8), Grey = yd(-10.8, -23, -15, -8)}, faces = {Sam = "sad", Grey = "angry"}, poses = {Sam = "headdown"}}); LI.shards(Y(-19, 0, -28), 22) end,
		run = function(K, S_)
			fx(S_, S_.ev("sweep33") - 0.55, function() LI.hold("Sam", "broom"); K.pose("Sam", "carry", 0.15); K.face("Sam", "awkward", 0.2) end)
			cue(K, S_, "Sam", S_.ev("sweep33") + 0.1, nil, nil, "reach"); cue(K, S_, "Sam", S_.ev("sweep33") + 0.55, nil, nil, "carry")
		end, beats = CAM[33]}, SUN),
	[34] = L({
		setup = function(K) stage(K, grass({time = "8:16", faces = {Sam = "worried", Leo = "neutral"}})) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("point34"), nil, "suspicious", "reach") end, beats = CAM[34]}, DAY),
	[35] = L({
		setup = function(K) stage(K, grass({time = "8:16", faces = {Sam = "worried", Leo = "awkward"}})); LI.lunch(Y(6.2, 0.65, -18.4), Y(6.2, 0.65, -8)) end,
		run = function(K, S_) cue(K, S_, "Leo", 0.25, nil, "sad", "headdown") end, beats = CAM[35]}, DAY),
	[36] = L({
		setup = function(K) stage(K, grass({time = "8:16", faces = {Sam = "shocked", Leo = "sad"}, poses = {Leo = "headdown"}})) end,
		beats = CAM[36]}, DAY),
	[37] = L({
		setup = function(K) stage(K, grass({time = "8:17", faces = {Sam = "shocked", Leo = "sad"}})) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("under37"), nil, "sad") end, beats = CAM[37]}, DAY),
	[38] = L({
		setup = function(K) stage(K, grass({time = "8:17", faces = {Sam = "sad", Leo = "awkward"}})) end,
		run = function(K, S_) cue(K, S_, "Leo", S_.ev("shrug38"), "shrug", "awkward"); cue(K, S_, "Leo", S_.ev("lunch38"), nil, "glee") end, beats = CAM[38]}, DAY),
	[39] = L({
		setup = function(K) stage(K, {loaf = 0, at = {Mom = MOM_KIT, Sam = kit(5.4, 2.2, 3.5, -8)}, faces = {Sam = "sad", Mom = "worried"}}) end,
		run = function(K, S_)
			cue(K, S_, "Mom", S_.ev("mom39") + 0.7, nil, "sad", "clutch")
			local t = S_.ev("loaf39") - 0.45
			for i = 1, 8 do fx(S_, t + i * 0.12, function() LI.stack("FM_Loaf", i) end) end
		end, beats = CAM[39]}, KIT),
	---------------------------------------------------------------- full
	[40] = L({
		setup = function(K) stage(K, lunch({at = FULL, stack = 4, balloons = {Leo = 13}, faces = {Sam = "glee", Leo = "grimace"}})) end,
		run = function(K, S_)
			for i = 1, 4 do fx(S_, 0.1 + i * 0.17, function() LI.stack("FM_Stack", 4 - i) end) end
			cue(K, S_, "Leo", S_.ev("flop40"), nil, "grimace", "flop")
		end, beats = CAM[40]}, DAY),
	[41] = L({
		setup = function(K) stage(K, lunch({at = FULL, balloons = {Leo = 13}, faces = {Sam = "shocked", Leo = "uhoh"}, poses = {Leo = "flop"}})) end,
		run = function(K, S_)
			fx(S_, S_.ev("popa41"), function() LI.pop("Leo", 9) end)
			fx(S_, S_.ev("popb41"), function() LI.pop("Leo", 5) end)
			fx(S_, S_.ev("popc41"), function() LI.pop("Leo", 0) end)
			cue(K, S_, "Leo", S_.ev("popa41"), nil, "shocked"); cue(K, S_, "Leo", S_.ev("gone41"), nil, "laugh", "none"); cue(K, S_, "Sam", S_.ev("popc41"), "cheer", "laugh")
		end, beats = CAM[41]}, DAY),
	[42] = L({
		setup = function(K) stage(K, lunch({at = FULL, balloons = {}, faces = {Sam = "glee", Leo = "glee"}})) end,
		run = function(K, S_) cue(K, S_, "Leo", S_.ev("true42"), nil, "laugh") end, beats = CAM[42]}, DAY),
	[43] = L({
		setup = function(K) stage(K, {two = true, at = {Mom = MOM_KIT}, faces = {Mom = "glee"}, poses = {Mom = "carry"}}) end,
		run = function(K, S_) cue(K, S_, "Mom", S_.ev("job43"), nil, "laugh") end, beats = CAM[43]}, KIT),
	[44] = L({
		setup = function(K) stage(K, lunch({balloons = {}, faces = {Sam = "glee", Leo = "glee"}, poses = {Sam = "carry", Leo = "carry"}})); LI.hold("Sam", "sandwich"); LI.hold("Leo", "sandwich") end,
		run = function(K, S_)
			cue(K, S_, "Sam", S_.ev("hands44") - 0.9, nil, "suspicious", "none")
			fx(S_, S_.ev("hands44") - 0.5, function() LI.drop("Leo", "sandwich"); K.face("Leo", "laugh", 0.2) end)
			cue(K, S_, "Sam", S_.ev("hands44"), nil, "smirk")
		end, beats = CAM[44]}, SUN),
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
