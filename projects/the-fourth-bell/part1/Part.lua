-- "The Fourth Bell" (all 40 lines, ~1:50). School yard (YD.lua, new) + Room Nine (RC.lua, reused for the last line).
-- AI cast: Sam (hero), Leo (denim, jokes), Juno (careful), Mom = Mrs. Patel (lavender cardigan), PaleMan = the bell monitor (grey suit, brass handbell).
-- Six pale mannequin kids (YD.kid*) wave in the windows / run in at the bell / pour out at the end.
-- MOOD TRACK: uneasy hook (1) -> calm recess (2-9) -> uneasy 4th bell (10-13) -> scare (14-33) -> aftermath (34-38) -> calm morning (39) -> uneasy tag (40).
-- Yard-local coordinates (Y(x, z)): the school facade is at z = -33 (door x = 0, bell + rope x = -16); the open yard is z > -30. Actors facing the school
-- get the camera between them and the facade; actors facing +z get it in the open yard.
local V3 = Vector3.new
local RS = game:GetService("ReplicatedStorage")
local YD = require(RS:WaitForChild("YD"))
local RC = require(RS:WaitForChild("RC"))

local function Y(x, z) return YD.R(x, z) end
local FACADE = V3(0, 0, -33)
local DOOR = Y(0, -31)
local BELLP = YD.bellPos()
local ROPEP = Y(-16, -31.2)
local SCHOOLLOOK = Y(0, -33)

local function sunOff()   -- no sun disc / rays: the low sun washed PaleMan out and flared on Sam (take 1)
	local L = game:GetService("Lighting")
	local sky = L:FindFirstChildOfClass("Sky"); if sky then sky.CelestialBodiesShown = false end
	local sr = L:FindFirstChildOfClass("SunRaysEffect"); if sr then sr.Intensity = 0 end
	local at = L:FindFirstChildOfClass("Atmosphere"); if at then at.Glare = 0 end
end

-- stage the yard: o.at = {Name = {pos, look}}; o.doors = open degrees; o.kids = "win" | "play" | nil (hidden); o.wave; o.pull; o.crack; o.hb = PaleMan holds the handbell
local PLAY = {{30, -4}, {36, 8}, {12, -12}, {42, 18}, {24, 26}, {14, 24}}
local function playKids(S, t0)
	for i = 1, 6 do
		local p = PLAY[i]
		for k = 0, 2 do S.at(t0 + k * 1.4, function() YD.kidMove(i, Y(p[1] + math.random(-4, 4), p[2] + math.random(-3, 3)), 1.4, true) end) end
	end
end
local function hideNames()
	for _, m in ipairs(workspace.Cast:GetChildren()) do local h = m:FindFirstChildOfClass("Humanoid"); if h then h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end end
end
local function stageY(K, o)
	sunOff(); hideNames()
	for _, c in ipairs(workspace.FX:GetChildren()) do c:Destroy() end
	local names = {}
	for n in pairs(o.at) do names[#names + 1] = n end
	K.only(table.unpack(names))
	YD.doors(o.doors or 0, 0.01); YD.pull(o.pull or false); YD.crack(o.crack or false)
	YD.kidsReset()
	if o.kids == "win" then for i = 1, 6 do YD.kidWindow(i) end; YD.wave(o.wave ~= false)
	elseif o.kids == "play" then
		for i = 1, 6 do local p = PLAY[i]; YD.kidPlace(i, Y(p[1], p[2]), Y(p[1] + 3, p[2] + 6)) end
	end
	for n, p in pairs(o.at) do
		if p.sit then K.sit(n, p[1], p[2]) else K.place(n, p[1], p[2]) end
	end
	if o.hb then K.hold("PaleMan", "HandBell"); end
end

local function cue(K, S, who, t, anim, face, pose)
	S.at(math.max(0, t), function()
		if anim then K.anim(who, anim, 0.15) end
		if face then K.face(who, face, 0.25) end
		if pose then K.pose(who, pose ~= "none" and pose or nil, 0.3) end
	end)
end
local function walk(K, S, t, who, to, speed) S.at(t, function() task.spawn(K.walk, who, to, speed or 4) end) end
local function ring(S, t, dur, amp) S.at(t, function() YD.ring(dur or 1.3, amp or 0.5) end) end
local function evring(S, id, dur, amp) S.at(S.ev(id), function() YD.ring(dur or 1.3, amp or 0.5) end) end
-- the handbell shakes in PaleMan's hand: toggle the raised pose for n pulses
local function shake(K, S, t0, n, gap)
	for i = 0, n - 1 do S.at(t0 + i * (gap or 0.18), function() K.pose("PaleMan", i % 2 == 0 and "holdup" or "reach", 0.08) end) end
	S.at(t0 + n * (gap or 0.18), function() K.pose("PaleMan", "holdup", 0.1) end)
end

-- camera helpers (beats are plain tables: they also run on the camera client)
local function X(t, extra) for k, v in pairs(extra or {}) do t[k] = v end return t end
local function close(a, e) return X({frame = "close", actor = a}, e) end
local function med(a, e) return X({frame = "medium", actor = a}, e) end
local function full(a, e) return X({frame = "full", actor = a}, e) end
local function ins(focus, from, e) return X({frame = "insert", focus = focus, from = from, move = "push_in"}, e) end
local function insAt(pos, from, e) return X({frame = "insert", at = pos, from = from, move = "push_in"}, e) end
local function L(t, e) for k, v in pairs(e or {}) do t[k] = v end return t end
local CALM, UNEASY, SCARE, AFTER = {look = "calm"}, {look = "uneasy"}, {look = "scare"}, {look = "aftermath"}

-- Room Nine (last line only): the three kids seated, the cracked handbell and its tag on Sam's desk
local DESKTOP = 3.9
local function stageRoom(K)
	hideNames()
	for _, c in ipairs(workspace.FX:GetChildren()) do c:Destroy() end
	YD.doors(0, 0.01); YD.kidsReset()
	K.only("Juno", "Leo", "Sam")
	for _, n in ipairs({"Juno", "Leo"}) do K.sit(n, RC.seat(n), RC.R(RC.DESK[n], -20)) end
	K.sit("Sam", RC.seat("Sam"), RC.R(40, 3.8))   -- Sam sits turned toward the open aisle (east): the camera lands there, not behind his head
	RC.board("ROOM NINE"); RC.page("none"); RC.bowl(false)
	for _, d in ipairs(workspace.Set.RoomNine.Clipboard:GetDescendants()) do if d:IsA("BasePart") then d.Transparency = 1 end end
	for _, n in ipairs({"Sam", "Leo", "Juno"}) do local np = workspace.Set.RoomNine:FindFirstChild("NP_" .. n); if np then for _, d in ipairs(np:GetDescendants()) do if d:IsA("BasePart") then d.Transparency = 1; d.CanQuery = false end; if d:IsA("SurfaceGui") then d.Enabled = false end end end end   -- nameplates hide the seated kids
end
local BELLDESK = RC.R(6, 0) + V3(0, DESKTOP - 0.5 + 1.95, 0.6)    -- handbell standing on the desk (mouth down), world
local TAGPOS = RC.R(6, 0) + V3(0, DESKTOP - 0.5 + 0.95, 1.55)

-- quoted speech: {who, seconds after the shot starts, duration, lip-sync clip} (studio/lips.py, made by projects/the-fourth-bell/quotes.py)
local TALK = {
	[3] = {{"Juno", 1.10, 1.65, "fb3_1"}},
	[4] = {{"Leo", 0.67, 1.46, "fb4_1"}},
	[7] = {{"Sam", 0.10, 0.85, "fb7_1"}, {"Leo", 0.95, 1.26, "fb7_2"}},
	[8] = {{"Mom", 2.05, 0.70, "fb8_1"}},
	[12] = {{"Mom", 0.08, 1.88, "fb12_1"}},
	[15] = {{"Sam", 0.04, 0.84, "fb15_1"}},
	[16] = {{"Juno", 1.44, 0.68, "fb16_1"}},
	[19] = {{"PaleMan", 0.05, 0.49, "fb19_1"}, {"PaleMan", 0.93, 0.50, "fb19_2"}},
	[23] = {{"Juno", 0.10, 1.70, "fb23_1"}},
	[24] = {{"Juno", 0.07, 2.07, "fb24_1"}},
	[25] = {{"Sam", 0.05, 0.80, "fb25_1"}, {"Juno", 0.85, 1.23, "fb25_2"}},
	[28] = {{"PaleMan", 0.10, 1.47, "fb28_1"}},
	[29] = {{"Leo", 1.37, 0.36, "fb29_1"}},
	[36] = {{"Leo", 0.08, 0.92, "fb36_1"}, {"Sam", 1.00, 0.38, "fb36_2"}, {"Sam", 1.88, 0.52, "fb36_3"}},
	[37] = {{"Juno", 0.96, 0.92, "fb37_1"}},
}


local BELLFR = V3(0.2, -0.3, 1)
-- NOTE: `dist` is a MULTIPLIER of the framing distance (1 = the object fills ~55% of the frame), not studs. FM_* are hidden focus marks built in YD.lua.
local CAM = {
	[1] = {ins("SchoolBell", BELLFR, {dist = 1.1}), ins("FM_Win3", V3(0.15, 0, 1), {dist = 1.2}), med("Sam", {angle = "low"})},
	[2] = {ins("FM_Swings", V3(0.2, 0.1, 1), {dist = 1.3}), full("Leo", {angle = "three_quarter", move = "track"})},
	[3] = {med("Juno", {angle = "three_quarter"}), close("Juno", {angle = "eye_level"}), med("Sam", {angle = "high"})},
	[4] = {close("Leo", {angle = "low"})},
	[5] = {ins("SchoolBell", BELLFR, {dist = 2.0}), med("Juno", {angle = "low"})},
	[6] = {full("Sam", {angle = "three_quarter", move = "track"}), med("Leo", {angle = "high"})},
	[7] = {med("Sam", {angle = "low"}), med("Leo", {angle = "three_quarter"})},
	[8] = {{frame = "wide", actor = "Sam", angle = "high"}, med("Mom", {angle = "low"}), close("Mom", {angle = "eye_level"})},
	[9] = {full("Sam", {angle = "three_quarter", move = "track"})},
	[10] = {ins("SchoolBell", V3(0.3, -0.3, 1), {dist = 2.0})},
	[11] = {med("Mom", {angle = "low"}), {frame = "extreme", actor = "Mom", angle = "eye_level"}},
	[12] = {close("Mom", {angle = "three_quarter"}), med("Sam", {angle = "high"})},
	[13] = {ins("FM_Win3", V3(0.1, 0, 1), {dist = 1.2}), ins("FM_Win4", V3(-0.1, 0, 1), {dist = 1.2}), ins("FM_Win56", V3(0, 0.1, 1), {dist = 1.5, move = "pull_out"})},
	[14] = {med("Leo", {angle = "three_quarter", move = "track"}), full("Leo", {angle = "low"}), ins("FM_Door", V3(0.2, 0, 1), {dist = 1.3})},
	[15] = {med("Sam", {angle = "three_quarter", move = "track"}), close("Leo", {angle = "eye_level"})},
	[16] = {med("Juno", {angle = "three_quarter"}), close("Juno", {angle = "low"})},
	[17] = {med("PaleMan", {angle = "low"}), full("PaleMan", {angle = "three_quarter"}), ins("Held_PaleMan", V3(0.2, 0, 1), {dist = 2.0})},
	[18] = {med("PaleMan", {angle = "low"}), full("Leo", {angle = "low", move = "track"})},
	[19] = {close("PaleMan", {angle = "low"})},
	[20] = {full("Sam", {angle = "three_quarter", move = "track"}), med("Sam", {angle = "high", move = "track"})},
	[21] = {full("PaleMan", {angle = "low"}), close("PaleMan", {angle = "three_quarter"}), full("Leo", {angle = "three_quarter", move = "track"})},
	[22] = {full("Sam", {angle = "high"}), med("Juno", {angle = "low"})},
	[23] = {ins("SchoolBell", BELLFR, {dist = 1.8, move = "tilt_up"}), ins("FM_Rope", V3(0.1, -0.1, 1), {dist = 1.3, move = "tilt_up"})},
	[24] = {close("Juno", {angle = "eye_level"}), close("Sam", {angle = "three_quarter"})},
	[25] = {close("Sam", {angle = "three_quarter"}), close("Juno", {angle = "eye_level"})},
	[26] = {full("Sam", {angle = "three_quarter", move = "track"}), ins("FM_Rope", V3(0.2, 0, 1), {dist = 1.8})},
	[27] = {med("PaleMan", {angle = "low"}), close("PaleMan", {angle = "eye_level"})},
	[28] = {close("PaleMan", {angle = "low"})},
	[29] = {med("Leo", {angle = "high"})},
	[30] = {ins("FM_Rope", V3(0.35, -0.05, 1), {dist = 1.5, move = "tilt_up"})},
	[31] = {close("PaleMan", {angle = "three_quarter"}), ins("SchoolBell", V3(0.25, -0.3, 1), {dist = 2.0})},
	[32] = {ins("FM_Win3", V3(0.1, 0, 1), {dist = 1.0}), ins("FM_Win4", V3(-0.1, 0, 1), {dist = 1.1})},
	[33] = {ins("FM_Rope", V3(0.35, -0.05, 1), {dist = 1.0}), ins("SchoolBell", V3(0.2, -0.4, 1), {dist = 2.0, move = "snap_zoom"})},
	[34] = {ins("Held_PaleMan", V3(0.6, 0.2, 1), {dist = 2.2}), close("PaleMan", {angle = "three_quarter"}), close("PaleMan", {angle = "low"}), {frame = "extreme", actor = "PaleMan", angle = "eye_level"}},
	[35] = {ins("FM_Door", V3(0, 0.1, 1), {dist = 1.2}), ins("FM_Out", V3(0, 0.15, 1), {dist = 1.4}), med("Sam", {angle = "eye_level"})},
	[36] = {close("Leo", {angle = "three_quarter"}), close("Sam", {angle = "low"})},
	[37] = {full("Juno", {angle = "three_quarter"}), close("Juno", {angle = "eye_level"}), med("Leo", {angle = "high"})},
	[38] = {med("Sam", {angle = "three_quarter"}), ins("FM_DirtBell", V3(0.3, 0.5, 1), {dist = 2.4})},
	[39] = {{frame = "wide", actor = "Sam", angle = "high"}, ins("SchoolBell", BELLFR, {dist = 2.0}), full("Sam", {angle = "three_quarter", move = "track"}), med("Sam", {angle = "low", move = "hold"})},
	[40] = {med("Sam", {angle = "high"}), L(ins("HandBell", V3(1, 0.5, 0.15), {dist = 2.4}), {at = V3(6.3, 6.0, 100.6)}), close("Sam", {angle = "dutch"}), L(ins("BellTag", V3(1, 0.3, 0), {dist = 2.2, move_strength = 0.3}), {at = V3(6, 5.0, 101.5)})},
}

local SPEC = {
	SET_KEEP = {"Yard", "RoomNine", "KitchenRC"},

	---------------------------------------------------------------- 1 HOOK: the bell rings, every window waves, the doors creak open
	[1] = L({beat = "hook",
		setup = function(K, S) stageY(K, {at = {Sam = {Y(0, 9), SCHOOLLOOK}}, doors = 12, kids = "win"}); K.face("Sam", "scared", 0) end,
		run = function(K, S) ring(S, 0.3, 1.4, 0.55); S.at(2.8, function() YD.doors(38, 2.2) end); cue(K, S, "Sam", 1.2, nil, "worried", "flinch") end,
		beats = CAM[1]}, UNEASY),

	---------------------------------------------------------------- 2-9 RECESS, THE RULE, THREE BELLS, THE SHOE
	[2] = L({
		setup = function(K, S)
			stageY(K, {at = {Sam = {Y(-26.2, 10) + V3(0, 2.43, 0), Y(-26.2, 30), sit = true}, Juno = {Y(-21.8, 10) + V3(0, 2.43, 0), Y(-21.8, 30), sit = true},
				Leo = {Y(8, 20), Y(15, 9)}}, kids = "play"})
			K.face("Sam", "smile", 0); K.face("Juno", "neutral", 0); K.face("Leo", "grin", 0)
			K.swing("Sam", 1.4, 2.2); K.swing("Juno", 1.4, 2.6)
		end,
		run = function(K, S) walk(K, S, 0.2, "Leo", Y(13, 10), 3.5); playKids(S, 0.2) end,
		beats = CAM[2]}, CALM),
	[3] = L({
		setup = function(K, S)
			stageY(K, {at = {Sam = {Y(-17.4, 11.5), Y(-21.8, 10)}, Juno = {Y(-21.8, 10) + V3(0, 2.43, 0), Y(-21.8, 30), sit = true}, Leo = {Y(-12, 16), Y(-18, 11)}}, kids = "play"})
			K.face("Sam", "neutral", 0); K.face("Juno", "worried", 0); K.face("Leo", "smile", 0); K.swing("Juno", 0.8, 2.6)
		end,
		run = function(K, S) cue(K, S, "Juno", 0.5, nil, "scared", "reach"); cue(K, S, "Juno", 2.2, nil, "worried", "none"); playKids(S, 0.2) end,
		beats = CAM[3]}, CALM),
	[4] = L({
		setup = function(K, S)
			stageY(K, {at = {Sam = {Y(-21, 15), Y(-14, 16)}, Juno = {Y(-26, 15.5), Y(-14, 16)}, Leo = {Y(-14, 16), Y(-21, 15)}}, kids = "play"})
			K.face("Leo", "laugh", 0); K.face("Sam", "neutral", 0); K.face("Juno", "suspicious", 0)
		end,
		run = function(K, S) cue(K, S, "Leo", 0.3, "haha", "laugh"); playKids(S, 0.2) end,
		beats = CAM[4]}, CALM),
	[5] = L({
		setup = function(K, S)
			stageY(K, {at = {Sam = {Y(-14, 8), SCHOOLLOOK}, Juno = {Y(-8, 8), SCHOOLLOOK}, Leo = {Y(-2, 8), SCHOOLLOOK}}, kids = "play"})   -- clear of the swing frame (its legs blocked the camera)
			K.face("Sam", "neutral", 0); K.face("Juno", "worried", 0); K.face("Leo", "smile", 0)
		end,
		run = function(K, S) evring(S, "dong1", 1.3, 0.5); evring(S, "dong2", 1.3, 0.55); evring(S, "dong3", 1.6, 0.6); cue(K, S, "Sam", 2.0, nil, "worried"); playKids(S, 0.2) end,
		beats = CAM[5]}, CALM),
	[6] = L({
		setup = function(K, S)
			stageY(K, {at = {Sam = {Y(-12, 4), SCHOOLLOOK}, Juno = {Y(-17, 4), SCHOOLLOOK}, Leo = {Y(-8, 12), Y(-8, 24)}}, kids = "play"})
			K.face("Sam", "worried", 0); K.face("Juno", "worried", 0); K.face("Leo", "neutral", 0)
		end,
		run = function(K, S)
			walk(K, S, 0.3, "Sam", Y(-2, -22), 12); walk(K, S, 0.4, "Juno", Y(3, -22), 12)
			cue(K, S, "Leo", 0.2, nil, nil, "tie")
			for i = 1, 6 do
				S.at(0.2, function() YD.kidMove(i, Y(-5 + i * 1.8, -30), 2.2, true) end)
				S.at(2.5, function() YD.kidHide(i) end)
			end
		end,
		beats = CAM[6]}, CALM),
	[7] = L({
		setup = function(K, S)
			stageY(K, {at = {Sam = {Y(-6, -16), Y(0, 20)}, Juno = {Y(6, -16), Y(0, 20)}, Leo = {Y(0, 8), Y(0, 24)}}})
			K.face("Sam", "worried", 0); K.face("Juno", "worried", 0); K.face("Leo", "grin", 0); K.pose("Leo", "tie", 0.1)
		end,
		run = function(K, S) cue(K, S, "Sam", 0.1, "beckon", "worried"); cue(K, S, "Leo", 1.6, nil, "smile", "none") end,
		beats = CAM[7]}, CALM),
	[8] = L({
		setup = function(K, S)
			stageY(K, {at = {Mom = {Y(0, -30.6), Y(0, 20)}, Sam = {Y(-8, -14), Y(0, -31)}, Juno = {Y(8, -14), Y(0, -31)}, Leo = {Y(0, 4), Y(0, -31)}}, doors = 85})
			K.face("Mom", "smile", 0); K.face("Sam", "worried", 0); K.face("Juno", "worried", 0); K.face("Leo", "neutral", 0)
		end,
		run = function(K, S) cue(K, S, "Mom", 1.4, "beckon", "smile"); walk(K, S, 0.6, "Leo", Y(0, -8), 7) end,
		beats = CAM[8]}, CALM),
	[9] = L({
		setup = function(K, S)
			stageY(K, {at = {Mom = {Y(0, -30.6), Y(0, 20)}, Sam = {Y(-6, -4), Y(-3, -24)}, Juno = {Y(6, -4), Y(3, -24)}, Leo = {Y(0, 0), Y(0, -24)}}, doors = 85})
			K.face("Mom", "smile", 0); K.face("Sam", "worried", 0); K.face("Juno", "worried", 0); K.face("Leo", "smile", 0)
		end,
		run = function(K, S) walk(K, S, 0.1, "Sam", Y(-3, -24), 12); walk(K, S, 0.1, "Juno", Y(3, -24), 12); walk(K, S, 0.15, "Leo", Y(0, -24), 11); cue(K, S, "Mom", 0.3, "beckon") end,
		beats = CAM[9]}, CALM),

	---------------------------------------------------------------- 10-13 THE FOURTH BELL: Mrs. Patel smiles wider, every window waves
	[10] = L({
		setup = function(K, S)
			stageY(K, {at = {Mom = {Y(0, -30.6), Y(0, 20)}, Sam = {Y(-6, -22), Y(0, -31)}, Juno = {Y(6, -22), Y(0, -31)}, Leo = {Y(-12, -18), Y(0, -31)}}, doors = 85})
			K.face("Mom", "smile", 0); K.face("Sam", "scared", 0); K.face("Juno", "scared", 0); K.face("Leo", "neutral", 0)
		end,
		run = function(K, S) evring(S, "dong4", 2.2, 0.8); cue(K, S, "Mom", 0.4, "idle", "stare", "stiff") end,
		beats = CAM[10]}, UNEASY),
	[11] = L({
		setup = function(K, S)
			stageY(K, {at = {Mom = {Y(0, -30.6), Y(0, 20)}, Sam = {Y(-6, -22), Y(0, -31)}, Juno = {Y(6, -22), Y(0, -31)}, Leo = {Y(-12, -18), Y(0, -31)}}, doors = 85})
			K.face("Mom", "stare", 0); K.pose("Mom", "stiff", 0); K.face("Sam", "scared", 0); K.face("Juno", "scared", 0)
		end,
		run = function(K, S) cue(K, S, "Mom", 0.5, nil, "grin"); cue(K, S, "Mom", 1.6, nil, "grin") end,
		beats = CAM[11]}, UNEASY),
	[12] = L({
		setup = function(K, S)
			stageY(K, {at = {Mom = {Y(0, -30.6), Y(0, 20)}, Sam = {Y(-6, -22), Y(0, -31)}, Juno = {Y(6, -22), Y(0, -31)}, Leo = {Y(-12, -18), Y(0, -31)}}, doors = 85})
			K.face("Mom", "grin", 0); K.pose("Mom", "stiff", 0); K.face("Sam", "scared", 0); K.face("Juno", "scared", 0)
		end,
		run = function(K, S) cue(K, S, "Mom", 0.3, "beckon", "grin"); cue(K, S, "Leo", 2.0, nil, "blank") end,
		beats = CAM[12]}, UNEASY),
	[13] = L({
		setup = function(K, S)
			stageY(K, {at = {Sam = {Y(-3, -20), SCHOOLLOOK}, Juno = {Y(3, -20), SCHOOLLOOK}, Leo = {Y(-8, -17), SCHOOLLOOK}}, doors = 12, kids = "win", wave = true})
			K.face("Sam", "scared", 0); K.face("Juno", "scared", 0); K.face("Leo", "blank", 0)
		end,
		run = function(K, S) cue(K, S, "Sam", 0.8, nil, "scared", "flinch") end,
		beats = CAM[13]}, SCARE),

	---------------------------------------------------------------- 14-19 LEO WALKS IN, JUNO HAULS HIM BACK, THE MAN WITH THE HANDBELL
	[14] = L({
		setup = function(K, S)
			stageY(K, {at = {Leo = {Y(0, -12), Y(0, -31)}, Sam = {Y(-5, -2), Y(0, -12)}, Juno = {Y(5, -2), Y(0, -12)}}, doors = 12, kids = "win", wave = true})
			K.face("Leo", "blank", 0); K.face("Sam", "scared", 0); K.face("Juno", "scared", 0)
		end,
		run = function(K, S) walk(K, S, 0.3, "Leo", Y(0, -25), 4.5) end,
		beats = CAM[14]}, SCARE),
	[15] = L({
		setup = function(K, S)
			stageY(K, {at = {Leo = {Y(0, -20), Y(0, -31)}, Sam = {Y(-6, -8), Y(0, -20)}, Juno = {Y(6, -10), Y(0, -20)}}, doors = 12, kids = "win", wave = true})
			K.face("Leo", "blank", 0); K.face("Sam", "scared", 0); K.face("Juno", "scared", 0)
		end,
		run = function(K, S) walk(K, S, 0.1, "Leo", Y(0, -28), 4.5); walk(K, S, 0.1, "Sam", Y(-2, -23), 12); cue(K, S, "Sam", 0.2, nil, "scared", "reach") end,
		beats = CAM[15]}, SCARE),
	[16] = L({
		setup = function(K, S)
			stageY(K, {at = {Leo = {Y(0, -25.5), Y(0, -31)}, Juno = {Y(0, -21.5), Y(0, -25.5)}, Sam = {Y(-5, -19), Y(0, -25)}}, doors = 12, kids = "win", wave = true})
			K.face("Leo", "blank", 0); K.face("Juno", "scared", 0); K.face("Sam", "scared", 0); K.pose("Juno", "pull", 0.2)
		end,
		run = function(K, S)
			S.at(0.9, function() K.pose("Juno"); task.spawn(K.walk, "Leo", Y(0, -13), 5); task.spawn(K.walk, "Juno", Y(0, -11), 5) end)
			cue(K, S, "Juno", 1.0, nil, "scared")
		end,
		beats = CAM[16]}, SCARE),
	[17] = L({
		setup = function(K, S)
			stageY(K, {at = {Mom = {Y(-2.4, -30), Y(0, 20)}, PaleMan = {Y(2.6, -30.4), Y(0, 20)}, Sam = {Y(-3, -16), Y(0, -26)}, Juno = {Y(3, -16), Y(0, -26)}, Leo = {Y(0, -12), Y(0, -26)}},
				doors = 85, hb = true})
			K.face("Mom", "grin", 0); K.pose("Mom", "stiff", 0); K.face("PaleMan", "grin", 0); K.face("Sam", "scared", 0); K.face("Juno", "scared", 0); K.face("Leo", "blank", 0)
		end,
		run = function(K, S) cue(K, S, "PaleMan", 0.3, nil, "grin", "holdup") end,
		beats = CAM[17]}, SCARE),
	[18] = L({
		setup = function(K, S)
			stageY(K, {at = {Mom = {Y(-2.4, -30), Y(0, 20)}, PaleMan = {Y(2.6, -30.4), Y(0, 20)}, Sam = {Y(-4, -16), Y(0, -26)}, Juno = {Y(4, -16), Y(0, -26)}, Leo = {Y(0, -16), Y(0, -26)}},
				doors = 85, hb = true})
			K.face("Mom", "grin", 0); K.pose("Mom", "stiff", 0); K.face("PaleMan", "grin", 0); K.pose("PaleMan", "holdup", 0); K.face("Sam", "scared", 0); K.face("Juno", "scared", 0); K.face("Leo", "blank", 0)
		end,
		run = function(K, S) shake(K, S, 0.15, 6, 0.16); walk(K, S, 0.9, "Leo", Y(0, -25), 4.5) end,
		beats = CAM[18]}, SCARE),
	[19] = L({
		setup = function(K, S)
			stageY(K, {at = {Mom = {Y(-2.4, -30), Y(0, 20)}, PaleMan = {Y(2.6, -30.4), Y(0, 20)}, Sam = {Y(-5, -15), Y(0, -26)}, Juno = {Y(5, -15), Y(0, -26)}, Leo = {Y(0, -20), Y(0, -26)}},
				doors = 85, hb = true})
			K.face("Mom", "grin", 0); K.pose("Mom", "stiff", 0); K.face("PaleMan", "grin", 0); K.pose("PaleMan", "holdup", 0); K.face("Sam", "scared", 0); K.face("Juno", "scared", 0); K.face("Leo", "blank", 0)
		end,
		run = function(K, S) walk(K, S, 0.3, "PaleMan", Y(1.5, -25.5), 3); walk(K, S, 0.2, "Sam", Y(-5, -13), 5) end,
		beats = CAM[19]}, SCARE),

	---------------------------------------------------------------- 20-25 THE CHASE: past the swings, round the oak, behind the lunch tables, the rope
	[20] = L({
		setup = function(K, S)
			stageY(K, {at = {Sam = {Y(-3, -18), Y(-22, 8)}, Juno = {Y(3, -18), Y(-22, 8)}, Leo = {Y(0, -16), Y(-22, 8)}}, doors = 85})
			K.face("Sam", "scared", 0); K.face("Juno", "scared", 0); K.face("Leo", "scared", 0)
		end,
		run = function(K, S) walk(K, S, 0.1, "Sam", Y(-22, 8), 14); walk(K, S, 0.1, "Juno", Y(-26, 5), 14); walk(K, S, 0.2, "Leo", Y(-24, 10), 12) end,
		beats = CAM[20]}, SCARE),
	[21] = L({
		setup = function(K, S)
			stageY(K, {at = {PaleMan = {Y(2, -27), Y(0, 20)}, Sam = {Y(-20, 6), Y(20, 4)}, Juno = {Y(-25, 9), Y(20, 4)}, Leo = {Y(-22, 12), Y(20, 4)}}, hb = true, doors = 85})
			K.face("Sam", "scared", 0); K.face("Juno", "scared", 0); K.face("Leo", "scared", 0); K.face("PaleMan", "grin", 0); K.pose("PaleMan", "holdup", 0)
		end,
		run = function(K, S)
			walk(K, S, 0.1, "Sam", Y(24, 1), 14); walk(K, S, 0.1, "Juno", Y(26, 8), 14); walk(K, S, 0.2, "Leo", Y(22, 10), 9)
			walk(K, S, 0.1, "PaleMan", Y(2, -22), 2); shake(K, S, 0.3, 14, 0.2)
		end,
		beats = CAM[21]}, SCARE),
	[22] = L({
		setup = function(K, S)
			stageY(K, {at = {Sam = {Y(0, 22), Y(2, -10)}, Juno = {Y(7, 23), Y(2, -10)}, Leo = {Y(-7, 23), Y(2, -10)}}})
			K.face("Sam", "scared", 0); K.face("Juno", "scared", 0); K.face("Leo", "scared", 0); K.pose("Leo", "flinch", 0)
		end,
		run = function(K, S) cue(K, S, "Sam", 0.2, "cower", "scared"); cue(K, S, "Juno", 1.6, "point2", "scared") end,
		beats = CAM[22]}, SCARE),
	[23] = L({
		setup = function(K, S)
			stageY(K, {at = {Sam = {Y(0, 22), Y(2, -10)}, Juno = {Y(7, 23), Y(-16, -31)}, Leo = {Y(-7, 23), Y(2, -10)}}})
			K.face("Sam", "scared", 0); K.face("Juno", "worried", 0); K.face("Leo", "scared", 0); K.pose("Leo", "flinch", 0)
		end,
		run = function(K, S) cue(K, S, "Juno", 0.2, "point2", "worried") end,
		beats = CAM[23]}, SCARE),
	[24] = L({
		setup = function(K, S)
			stageY(K, {at = {Sam = {Y(0, 22), Y(7, 23)}, Juno = {Y(7, 23), Y(0, 22)}, Leo = {Y(-7, 23), Y(2, -10)}}})
			K.face("Sam", "worried", 0); K.face("Juno", "scared", 0); K.face("Leo", "scared", 0); K.pose("Leo", "flinch", 0)
		end,
		run = function(K, S) cue(K, S, "Juno", 0.3, "point2") end,
		beats = CAM[24]}, SCARE),
	[25] = L({
		setup = function(K, S)
			stageY(K, {at = {Sam = {Y(0, 22), Y(7, 23)}, Juno = {Y(7, 23), Y(0, 22)}, Leo = {Y(-7, 23), Y(2, -10)}}})
			K.face("Sam", "worried", 0); K.face("Juno", "scared", 0); K.face("Leo", "scared", 0); K.pose("Leo", "flinch", 0)
		end,
		run = function(K, S) cue(K, S, "Juno", 1.4, nil, "sad", "lookback") end,
		beats = CAM[25]}, SCARE),

	---------------------------------------------------------------- 26-29 THE ROPE: the man is there first
	[26] = L({
		setup = function(K, S)
			stageY(K, {at = {Sam = {Y(0, 22), Y(-16, -24)}, Juno = {Y(7, 23), Y(-14, -22)}, Leo = {Y(-7, 23), Y(-18, -22)}}})
			K.face("Sam", "scared", 0); K.face("Juno", "scared", 0); K.face("Leo", "scared", 0)
		end,
		run = function(K, S) walk(K, S, 0.1, "Sam", Y(-16, -24), 13); walk(K, S, 0.2, "Juno", Y(-14, -22), 11); walk(K, S, 0.3, "Leo", Y(-18, -22), 10) end,
		beats = CAM[26]}, SCARE),
	[27] = L({
		setup = function(K, S)
			stageY(K, {at = {PaleMan = {Y(-16, -28), Y(-16, 20)}, Sam = {Y(-16, -19), Y(-16, -28)}, Juno = {Y(-11, -12), Y(-16, -28)}, Leo = {Y(-21, -13), Y(-16, -28)}}, hb = true})
			K.face("PaleMan", "grin", 0); K.pose("PaleMan", "holdup", 0); K.face("Sam", "scared", 0); K.face("Juno", "scared", 0); K.face("Leo", "scared", 0)
		end,
		run = function(K, S) cue(K, S, "PaleMan", 0.2, nil, "grin") end,
		beats = CAM[27]}, SCARE),
	[28] = L({
		setup = function(K, S)
			stageY(K, {at = {PaleMan = {Y(-16, -28), Y(-16, 20)}, Sam = {Y(-16, -19), Y(-16, -28)}, Juno = {Y(-11, -12), Y(-16, -28)}, Leo = {Y(-21, -13), Y(-16, -28)}}, hb = true})
			K.face("PaleMan", "grin", 0); K.pose("PaleMan", "holdup", 0); K.face("Sam", "scared", 0); K.face("Juno", "scared", 0); K.face("Leo", "scared", 0)
		end,
		run = function(K, S) cue(K, S, "PaleMan", 0.3, nil, "stare") end,
		beats = CAM[28]}, SCARE),
	[29] = L({
		setup = function(K, S)
			stageY(K, {at = {PaleMan = {Y(-16, -28), Y(-16, 20)}, Leo = {Y(-12, -27.5), Y(-16, -28)}, Sam = {Y(-16, -20), Y(-16, -28)}, Juno = {Y(-9, -17), Y(-16, -28)}}, hb = true})
			K.face("PaleMan", "grin", 0); K.pose("PaleMan", "holdup", 0); K.face("Leo", "scared", 0); K.pose("Leo", "reach", 0.3); K.face("Sam", "scared", 0); K.face("Juno", "scared", 0)
		end,
		run = function(K, S) cue(K, S, "Sam", 1.6, nil, "worried") end,
		beats = CAM[29]}, SCARE),

	---------------------------------------------------------------- 30-34 FIVE BELLS
	[30] = L({
		setup = function(K, S)
			stageY(K, {at = {Sam = {Y(-16, -29.3), Y(-16, -34)}, PaleMan = {Y(-10, -26), Y(-16, -29.3)}, Leo = {Y(-13, -27.5), Y(-10, -26)}, Juno = {Y(-9, -18), Y(-16, -29.3)}}, hb = true, kids = "win", wave = true})
			K.face("Sam", "worried", 0); K.pose("Sam", "grab", 0.1); K.face("PaleMan", "grin", 0); K.pose("PaleMan", "holdup", 0); K.face("Leo", "scared", 0); K.face("Juno", "scared", 0)
		end,
		run = function(K, S) S.at(0.5, function() YD.pull(true) end); evring(S, "pull1", 1.4, 0.55); shake(K, S, 1.0, 8, 0.18) end,
		beats = CAM[30]}, SCARE),
	[31] = L({
		setup = function(K, S)
			stageY(K, {at = {Sam = {Y(-16, -29.3), Y(-16, -34)}, PaleMan = {Y(-10, -26), Y(-16, -29.3)}, Leo = {Y(-13, -27.5), Y(-10, -26)}, Juno = {Y(-9, -18), Y(-16, -29.3)}}, hb = true, kids = "win", wave = true, pull = true})
			K.face("Sam", "worried", 0); K.pose("Sam", "grab", 0); K.face("PaleMan", "stare", 0); K.pose("PaleMan", "holdup", 0); K.face("Leo", "scared", 0); K.face("Juno", "scared", 0)
		end,
		run = function(K, S) evring(S, "pull2", 1.3, 0.6); evring(S, "pull3", 1.3, 0.65); shake(K, S, 0.1, 18, 0.1) end,
		beats = CAM[31]}, SCARE),
	[32] = L({
		setup = function(K, S)
			stageY(K, {at = {Sam = {Y(-16, -29.3), Y(-16, -34)}, PaleMan = {Y(-10, -26), Y(-16, -29.3)}, Leo = {Y(-13, -27.5), Y(-10, -26)}, Juno = {Y(-9, -18), Y(-16, -29.3)}}, hb = true, kids = "win", wave = true, pull = true})
			K.face("Sam", "scared", 0); K.pose("Sam", "grab", 0); K.face("PaleMan", "stare", 0); K.pose("PaleMan", "holdup", 0); K.face("Leo", "scared", 0); K.face("Juno", "scared", 0)
		end,
		run = function(K, S) S.at(0.3, function() YD.crack(true) end); S.at(1.0, function() YD.wave(false) end); evring(S, "pull4", 1.4, 0.7); shake(K, S, 0.1, 14, 0.1) end,
		beats = CAM[32]}, SCARE),
	[33] = L({
		setup = function(K, S)
			stageY(K, {at = {Sam = {Y(-16, -29.3), Y(-16, -34)}, PaleMan = {Y(-10, -26), Y(-16, -29.3)}, Leo = {Y(-13, -27.5), Y(-10, -26)}, Juno = {Y(-9, -18), Y(-16, -29.3)}}, hb = true, kids = "win", wave = false, pull = true, crack = true})
			K.face("Sam", "scared", 0); K.pose("Sam", "grab", 0); K.face("PaleMan", "stare", 0); K.pose("PaleMan", "holdup", 0); K.face("Leo", "scared", 0); K.face("Juno", "scared", 0)
		end,
		run = function(K, S) evring(S, "pull5", 2.4, 1.0); cue(K, S, "Sam", 0.2, nil, "scared", "pull") end,
		beats = CAM[33]}, SCARE),
	[34] = L({
		setup = function(K, S)
			stageY(K, {at = {Sam = {Y(-17, -22), Y(-10, -26)}, PaleMan = {Y(-10, -26), Y(-10, 20)}, Leo = {Y(-2, -17), Y(-10, -26)}, Juno = {Y(-5, -13), Y(-10, -26)}}, hb = true, kids = "win", wave = false, pull = true, crack = true})
			K.face("Sam", "scared", 0); K.face("PaleMan", "grin", 0); K.pose("PaleMan", "holdup", 0); K.face("Leo", "worried", 0); K.face("Juno", "scared", 0)
		end,
		run = function(K, S)
			S.at(0.3, function() local hb = workspace.FX:FindFirstChild("Held_PaleMan"); if hb then hb.Crack.Transparency = 0; hb.Dome.Color = Color3.fromRGB(150, 112, 50) end end)
			cue(K, S, "PaleMan", 1.2, nil, "blank", "none")
		end,
		beats = CAM[34]}, AFTER),

	---------------------------------------------------------------- 35-39 THE DOORS FLY OPEN, THE BELL IN THE DIRT, NEXT MORNING
	[35] = L({
		setup = function(K, S)
			stageY(K, {at = {Sam = {Y(-8, -14), Y(0, -31)}, Juno = {Y(-13, -13), Y(0, -31)}, Leo = {Y(-4, -12), Y(0, -31)}}})
			K.face("Sam", "worried", 0); K.face("Juno", "worried", 0); K.face("Leo", "worried", 0)
		end,
		run = function(K, S)
			S.at(0.2, function() YD.doors(105, 0.5) end)
			for i = 1, 6 do
				S.at(0.6, function() YD.kidPlace(i, Y(-6 + i * 2, -31), Y(0, 20)); YD.kidMove(i, Y(-10 + i * 4, -14 + (i % 3) * 3), 2.6, true) end)
			end
		end,
		beats = CAM[35]}, AFTER),
	[36] = L({
		setup = function(K, S)
			stageY(K, {at = {Sam = {Y(-7, -10), Y(0, -10)}, Juno = {Y(6, -10), Y(0, -10)}, Leo = {Y(0, -10), Y(-7, -10)}}, doors = 105, kids = "play"})
			K.face("Sam", "neutral", 0); K.face("Juno", "smile", 0); K.face("Leo", "worried", 0)
		end,
		run = function(K, S) cue(K, S, "Leo", 0.2, "shrug", "worried"); cue(K, S, "Sam", 1.4, nil, "smile"); playKids(S, 0.2) end,
		beats = CAM[36]}, AFTER),
	[37] = L({
		setup = function(K, S)
			stageY(K, {at = {Sam = {Y(-7, -9), Y(0, -10)}, Juno = {Y(-3.6, -10), Y(0.6, -10)}, Leo = {Y(0.6, -10), Y(-3.6, -10)}}, doors = 105, kids = "play"})
			K.face("Sam", "smile", 0); K.face("Juno", "laugh", 0); K.face("Leo", "smile", 0)
		end,
		run = function(K, S) cue(K, S, "Juno", 0.4, "happy", "laugh"); cue(K, S, "Leo", 1.7, nil, "grin", "tie"); cue(K, S, "Leo", 3.0, nil, nil, "none"); cue(K, S, "Leo", 3.2, nil, nil, "tie"); playKids(S, 0.2) end,
		beats = CAM[37]}, AFTER),
	[38] = L({
		setup = function(K, S)
			stageY(K, {at = {Sam = {Y(-6, -11), Y(-9, -19)}}, doors = 105})
			K.face("Sam", "worried", 0)
			local hb = K.prop("HandBell", CFrame.new(Y(-9, -19) + V3(0, 1.0, 0)) * CFrame.Angles(0, math.rad(35), math.rad(80)))
			if hb then hb.Name = "DirtBell"; hb.Crack.Transparency = 0; hb.Dome.Color = Color3.fromRGB(150, 112, 50) end
		end,
		run = function(K, S) cue(K, S, "Sam", 0.5, nil, "scared", "reach") end,
		beats = CAM[38]}, AFTER),
	[39] = L({
		setup = function(K, S)
			stageY(K, {at = {Sam = {Y(-5, 4), SCHOOLLOOK}, Leo = {Y(0, 5), SCHOOLLOOK}, Juno = {Y(5, 4), SCHOOLLOOK}}, doors = 105})
			K.face("Sam", "neutral", 0); K.face("Juno", "neutral", 0); K.face("Leo", "smile", 0)
		end,
		run = function(K, S)
			ring(S, 0.1, 1.2, 0.5)
			walk(K, S, 1.3, "Sam", Y(-3, -22), 6); walk(K, S, 1.3, "Leo", Y(0, -22), 6); walk(K, S, 1.3, "Juno", Y(3, -22), 6)
			cue(K, S, "Sam", 3.8, nil, "worried"); cue(K, S, "Juno", 3.8, nil, "worried")
		end,
		beats = CAM[39]}, CALM),

	---------------------------------------------------------------- 40 THE TAG ON SAM'S DESK
	[40] = L({beat = "twist",
		setup = function(K, S)
			stageRoom(K)
			K.face("Sam", "scared", 0); K.face("Leo", "neutral", 0); K.face("Juno", "neutral", 0)
			K.prop("HandBell", CFrame.new(BELLDESK) * CFrame.Angles(0, math.rad(20), 0)).Crack.Transparency = 0
			K.prop("BellTag", CFrame.lookAt(TAGPOS, TAGPOS + V3(3, 0.3, 0)))
		end,
		run = function(K, S) cue(K, S, "Sam", 1.2, nil, "scared", "flinch") end,
		beats = CAM[40]}, UNEASY),

}
-- every quoted line: the speaker's mouth follows the voice (lip-sync clip made from the narration)
for line, quotes in pairs(TALK) do
	local spec = SPEC[line]
	local run0 = spec.run
	spec.run = function(K, S)
		for _, q in ipairs(quotes) do
			S.at(q[2], function() if K.actor(q[1]) then K.talk(q[1], q[3], q[4]) end end)
		end
		if run0 then run0(K, S) end
	end
end
return SPEC
