-- "Open Doors" (42 lines). Sets: MN Birch Street (golden / night, porch + doorway), YD school yard, RC kitchen (+ bedroom doorway). See roblox/src/OD.lua.
-- Camera side: yard = +z, street and kitchen = -z. Looks: golden (1-7, 31-35), if_dinner (8-10), if_bed (11-12), dusk (13-18), if_street night (19-30, 36-42).
-- Every line has one story action (actions.txt). Inserts: the key tag (FM_Key, count changes on the snap) and the doorway.
local V3 = Vector3.new
local RS = game:GetService("ReplicatedStorage")
local OD = require(RS:WaitForChild("OD"))
local Y, St, Kt = OD.Y, OD.St, OD.Kt

local function sunOff()
	local L = game:GetService("Lighting")
	local sky = L:FindFirstChildOfClass("Sky"); if sky then sky.CelestialBodiesShown = false end
	local sr = L:FindFirstChildOfClass("SunRaysEffect"); if sr then sr.Intensity = 0 end
	local at = L:FindFirstChildOfClass("Atmosphere"); if at then at.Glare = 0 end
end
local function hideNames()
	for _, m in ipairs(workspace.Cast:GetChildren()) do local h = m:FindFirstChildOfClass("Humanoid"); if h then h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end end
end
-- o.at = actors on stage {pos, look}; o.hold = {actor = kind}; o.key = {pos, toward, text}; the rest is set state (OD.reset first)
local function stage(K, o)
	sunOff(); hideNames()
	local kt = workspace.Set:FindFirstChild("KitchenRC")
	if kt then for _, n in ipairs({"KTable", "KChair", "Bowl"}) do local d = kt:FindFirstChild(n); if d then d.Parent = nil end end end
	local yard = workspace.Set:FindFirstChild("Yard")
	if yard then
		for _, n in ipairs({"Kids", "Oak", "Table1", "Table2", "Table3"}) do local d = yard:FindFirstChild(n); if d then d.Parent = nil end end
		local h = yard:FindFirstChild("HedgeFarBack"); if h then h.Transparency = 1 end
		local nb = yard:FindFirstChild("NameBoard"); if nb then nb.SurfaceGui.Face = Enum.NormalId.Back end
		yard.Ground.Color = Color3.fromRGB(142, 138, 128)
	end
	local street = workspace.Set:FindFirstChild("Street")
	if street then for _, d in ipairs(street:GetChildren()) do if d.Name:match("^Truck") or d.Name == "Stand" or d.Name == "LaneDash" then d.Parent = nil end end end
	local onStreet = false
	for _, p in pairs(o.at or {}) do if p[1].Z < -200 then onStreet = true end end
	local SS = game:GetService("ServerStorage")
	local far = (street and street:FindFirstChild("Far")) or SS:FindFirstChild("OD_Far")
	if far and street then far.Name = onStreet and "Far" or "OD_Far"; far.Parent = onStreet and street or SS end
	local names = {}
	for n in pairs(o.at or {}) do names[#names + 1] = n end
	K.only(table.unpack(names))
	OD.reset(o)
	for n, p in pairs(o.at or {}) do K.place(n, p[1], p[2]); K.noFidget(n); K.anim(n, "idle", 0) end
	for n, f in pairs(o.faces or {}) do K.face(n, f, 0) end
	for n, p in pairs(o.poses or {}) do K.pose(n, p, 0) end
	for n, h in pairs(o.hold or {}) do OD.hold(n, h) end
	if o.key then OD.key(o.key[1], o.key[2], o.key[3]) end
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
local function snap(S_, t, who, K, tagTxt)   -- a tooth snaps: chips fly from the hand, the tag count changes
	fx(S_, t, function()
		local m = workspace.Cast[who]; OD.snap(m.RightHand.Position)
		if tagTxt then local tg = workspace.Set.OD:FindFirstChild("FM_Key"); if tg then for _, g in ipairs(tg.Plate:GetChildren()) do if g:IsA("SurfaceGui") then g.T.Text = tagTxt end end end end
	end)
end

local function X(t, extra) for k, v in pairs(extra or {}) do t[k] = v end return t end
local function close(a, e) return X({frame = "close", actor = a}, e) end
local function med(a, e) return X({frame = "medium", actor = a}, e) end
local function full(a, e) return X({frame = "full", actor = a}, e) end
local function two(a, b, side, e) return X({frame = "medium", actors = {a, b}, side = V3(0, 0, side)}, e) end
local function ins(focus, side, e) return X({frame = "insert", focus = focus, from = V3(0, 0.12, side), dist = 1.3}, e) end
local function q3(t) t.angle = "three_quarter"; return t end
local function lowa(t) t.angle = "low"; return t end
local function higha(t) t.angle = "high"; return t end
local function ots(t) t.angle = "ots"; return t end
local function mv(t, m, s) t.move = m; t.move_strength = s; return t end
local function L(t, e) for k, v in pairs(e or {}) do t[k] = v end return t end
local GOLD, DINNER, BED, DUSK, NIGHT = {look = "golden"}, {look = "if_dinner"}, {look = "od_bed"}, {look = "sunset"}, {look = "od_night"}
local TOP = 1.2

--<TIMING>
local CUE = {
}
local TALK = {
	[5] = {{"Mom", 0.85, 1.06, "od5_1"}},
	[7] = {{"Juno", 0.08, 1.01, "od7_1"}, {"Leo", 1.62, 0.65, "od7_2"}},
	[10] = {{"Sam", 0.08, 0.73, "od10_1"}, {"Mom", 1.55, 0.90, "od10_2"}},
	[12] = {{"Sam", 0.08, 0.25, "od12_1"}, {"Sam", 0.92, 0.90, "od12_2"}, {"Mom", 1.82, 1.14, "od12_3"}},
	[18] = {{"Mom", 0.08, 0.83, "od18_1"}, {"Mom", 1.28, 0.73, "od18_2"}},
	[23] = {{"Mom", 0.08, 1.23, "od23_1"}},
	[24] = {{"Sam", 0.08, 0.75, "od24_1"}},
	[26] = {{"Sam", 0.17, 1.00, "od26_1"}, {"Sam", 1.17, 0.33, "od26_2"}},
	[29] = {{"Mom", 0.08, 2.38, "od29_1"}},
	[30] = {{"Sam", 0.08, 1.03, "od30_1"}, {"Sam", 1.36, 0.46, "od30_2"}},
	[33] = {{"Sam", 0.08, 0.26, "od33_1"}, {"Sam", 0.66, 1.49, "od33_2"}},
	[38] = {{"Mom", 1.32, 0.83, "od38_1"}},
	[39] = {{"Sam", 0.95, 0.80, "od39_1"}},
	[42] = {{"Sam", 0.08, 0.97, "od42_1"}},
}
--</TIMING>

local function yd(x, z, lx, lz) return {Y(x, 0, z), Y(lx or x, 0, lz or (z + 20))} end
local function str(x, z, lx, lz) return {St(x, 0, z), St(lx or x, 0, lz or (z - 20))} end
local function kit(x, z, lx, lz) return {Kt(x, 0, z), Kt(lx or x, 0, lz or (z - 20))} end
local MOM_KIT, SAM_KIT = kit(-5.4, 5.6, -3.5, -8), kit(-0.4, 5.6, -4, -8)
local KEYK = {Kt(7, 4.2, 6), Kt(7, 4.2, -30), "3"}   -- tag in the kitchen, facing the camera (-z)
local function keyS(x, z, txt) return {St(x, 4.2, z), St(x, 4.2, z - 30), txt} end
local function keyY(x, z, txt) return {Y(x, 4.2, z), Y(x, 4.2, z + 30), txt} end
local PORCH_MOM = {St(-4.5, 1.6, 21.2), St(-4.5, 1.6, 0)}   -- the sit spot on the deck edge

local CAM = {
	[1] = {full("Sam", {top = TOP}), mv(med("Juno"), "push_in", 0.05)},
	[2] = {q3(med("Sam")), ins("FM_Key", -1)},
	[3] = {mv(q3(full("Sam")), "push_in", 0.06)},
	[4] = {ins("FM_Key", -1), med("Sam")},
	[5] = {q3(two("Mom", "Sam", -1)), ins("FM_Key", -1)},
	[6] = {full("Leo", {pad = 0.9}), ins("FM_Key", 1), mv(q3(med("Leo")), "push_in", 0.05)},
	[7] = {higha(two("Juno", "Leo", 1)), ins("FM_Key", 1)},
	[8] = {q3(med("Mom")), med("Sam")},
	[9] = {mv(higha(close("Sam")), "push_in", 0.06)},
	[10] = {q3(med("Mom")), close("Sam")},
	[11] = {q3(med("Mom")), lowa(med("Sam"))},
	[12] = {close("Sam")},
	[13] = {q3(two("Mom", "Grey", -1)), ins("FM_Key", -1)},
	[14] = {mv(ins("FM_Key", -1), "push_in", 0.06), med("Mom")},
	[15] = {higha(med("Mom"))},
	[16] = {q3(close("Mom"))},
	[17] = {lowa(med("Mom"))},
	[18] = {q3(two("Mom", "Sam", -1))},
	[19] = {higha(med("Mom")), ins("FM_Key", -1)},
	[20] = {q3(med("Sam")), higha(med("Sam"))},
	[21] = {mv(q3(full("Sam")), "push_in", 0.07)},
	[22] = {q3(full("Sam", {pad = 1.0}))},
	[23] = {q3(two("Sam", "Mom", -1))},
	[24] = {mv(q3(med("Sam")), "push_in", 0.05)},
	[25] = {mv(full("Sam", {pad = 1.6}), "track", 0), q3(med("Sam", {pad = 1.6}))},
	[26] = {q3(two("Sam", "Mom", -1)), med("Mom")},
	[27] = {mv(full("Mom"), "track", 0)},
	[28] = {mv(close("Mom"), "push_in", 0.06)},
	[29] = {higha(close("Mom"))},
	[30] = {q3(close("Sam"))},
	[31] = {q3(med("Sam", {pad = 0.8})), full("Sam", {pad = 1.2})},
	[32] = {higha(two("Juno", "Leo", -1)), med("Sam")},
	[33] = {q3(med("Sam"))},
	[34] = {q3(med("Sam")), higha(full("Sam"))},
	[35] = {q3(two("Leo", "Sam", -1)), ins("FM_Key", -1)},
	[36] = {mv(full("Sam", {top = 0.5}), "pull_out", 0.06)},
	[37] = {ins("FM_Key", -1), q3(med("Mom"))},
	[38] = {q3(med("Mom"))},
	[39] = {ots(two("Mom", "Sam", -1)), close("Sam")},
	[40] = {mv(full("Sam", {top = 0.5}), "push_in", 0.05)},
	[41] = {mv(full("Mom"), "track", 0), q3(med("Mom"))},
	[42] = {mv(two("Sam", "Mom", -1), "push_in", 0.05)},
}

local SPEC = {
	SET_KEEP = {"Street", "Yard", "KitchenRC", "OD"},

	---------------------------------------------------------------- the rule (golden hour, street)
	[1] = L({beat = "hook",
		setup = function(K) stage(K, {porch = true, door = true, at = {Sam = str(-12, 14), Juno = str(-4, 14), Leo = str(4, 14), Kid1 = str(12, 14), Kid2 = str(18, 14)}, hold = {Sam = "key", Juno = "key", Leo = "key", Kid1 = "key", Kid2 = "key"},
			faces = {Sam = "neutral", Juno = "glee", Leo = "glee", Kid1 = "neutral", Kid2 = "neutral"}, poses = {Sam = "holdup", Juno = "holdup", Leo = "holdup", Kid1 = "holdup", Kid2 = "holdup"}}) end,
		run = function(K, S_) snap(S_, S_.ev("snap1"), "Leo", K); cue(K, S_, "Leo", S_.ev("snap1"), nil, "shocked") end,
		beats = CAM[1]}, GOLD),
	[2] = L({
		setup = function(K) stage(K, {porch = true, at = {Sam = str(-3, 14)}, hold = {Sam = "key"}, key = keyS(-3, 22, "0"), faces = {Sam = "scared"}, poses = {Sam = "holdup"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("shut2") - 0.4, nil, "worried", "headdown") end, beats = CAM[2]}, GOLD),
	[3] = L({
		setup = function(K) stage(K, {porch = true, door = false, at = {Sam = str(-6, 14, -6, 0)}, faces = {Sam = "smirk"}, poses = {Sam = "reach"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("free3"), nil, "glee") end, beats = CAM[3]}, GOLD),
	[4] = L({
		setup = function(K) stage(K, {porch = true, door = false, at = {Sam = str(-6, 14)}, hold = {Sam = "key"}, key = keyS(-6, 22, "997"), faces = {Sam = "neutral"}, poses = {Sam = "holdup"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("three4"), nil, "awkward") end, beats = CAM[4]}, GOLD),
	[5] = L({
		setup = function(K) stage(K, {porch = true, door = true, at = {Mom = str(-6, 20, -6, 0), Sam = str(-1, 16)}, hold = {Mom = "key"}, key = keyS(-6, 23, "4"), faces = {Mom = "glee", Sam = "neutral"}}) end,
		run = function(K, S_)
			cue(K, S_, "Mom", S_.ev("get5") - 0.4, nil, "glee", "reach")
			fx(S_, S_.ev("get5") + 0.1, function() OD.door("Porch.Doorway", false) end); snap(S_, S_.ev("get5") + 0.1, "Mom", K, "3")
			walk(K, S_, S_.ev("get5") + 0.3, "Sam", St(-3, 0, 19), 5)
		end, beats = CAM[5]}, GOLD),
	---------------------------------------------------------------- Leo (school yard)
	[6] = L({
		setup = function(K) stage(K, {at = {Leo = yd(0, -14, 0, -33)}, hold = {Leo = "key"}, key = keyY(6, -20, "41"), faces = {Leo = "smirk"}}) end,
		run = function(K, S_)
			walk(K, S_, 0.05, "Leo", Y(0, 0, -29), 7)
			fx(S_, S_.ev("kick6") - 0.15, function() K.pose("Leo", "shove", 0.15) end)
			snap(S_, S_.ev("snap6"), "Leo", K, "40"); cue(K, S_, "Leo", S_.ev("snap6"), nil, "laugh", "none")
		end, beats = CAM[6]}, GOLD),
	[7] = L({
		setup = function(K) stage(K, {at = {Juno = yd(-5, -14, 4, -4), Leo = yd(4, -14, -3, -4)}, hold = {Leo = "key"}, key = keyY(0, -20, "40"), faces = {Juno = "suspicious", Leo = "glee"}}) end,
		run = function(K, S_)
			cue(K, S_, "Juno", 0.1, "shrug", "awkward"); fx(S_, S_.ev("fun7") + 0.1, function() K.pose("Leo", "reach", 0.2) end)
			snap(S_, S_.ev("snap7"), "Leo", K, "39"); cue(K, S_, "Leo", S_.ev("fun7"), nil, "laugh")
		end, beats = CAM[7]}, GOLD),
	---------------------------------------------------------------- Friday: Mom's key (kitchen)
	[8] = L({
		setup = function(K) stage(K, {at = {Mom = MOM_KIT, Sam = SAM_KIT}, faces = {Mom = "neutral", Sam = "neutral"}}) end,
		run = function(K, S_) cue(K, S_, "Mom", S_.ev("slid8") - 0.3, nil, "neutral", "armrub"); cue(K, S_, "Sam", S_.ev("slid8"), nil, "suspicious", "lookup") end, beats = CAM[8]}, DINNER),
	[9] = L({
		setup = function(K) stage(K, {at = {Sam = SAM_KIT}, hold = {Sam = "key"}, key = KEYK, faces = {Sam = "worried"}, poses = {Sam = "holdup"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("teeth9"), nil, "shocked") end, beats = CAM[9]}, DINNER),
	[10] = L({
		setup = function(K) stage(K, {at = {Mom = kit(-3.6, 5.6, -3, -8), Sam = SAM_KIT}, hold = {Sam = "key"}, faces = {Mom = "worried", Sam = "scared"}, poses = {Sam = "holdup"}}) end,
		run = function(K, S_)
			fx(S_, S_.ev("snatched10") - 0.2, function() OD.drop("Sam", "key"); OD.hold("Mom", "key"); K.pose("Sam", "none", 0.2); K.pose("Mom", "reach", 0.15) end)
			cue(K, S_, "Mom", S_.ev("neck10"), nil, "awkward", "none")
		end, beats = CAM[10]}, DINNER),
	---------------------------------------------------------------- that night (bedroom doorway)
	[11] = L({
		setup = function(K) stage(K, {bedroom = true, door = true, at = {Mom = kit(2.4, 5.4, 5, 8), Sam = kit(-2, 5.6, 1, 8)}, hold = {Mom = "key"}, key = {Kt(-8, 4.2, 6), Kt(-8, 4.2, -30), "2"}, faces = {Mom = "glee", Sam = "neutral"}}) end,
		run = function(K, S_)
			cue(K, S_, "Mom", S_.ev("snap11") - 0.5, nil, nil, "reach")
			fx(S_, S_.ev("snap11"), function() OD.door("BedDoor", false) end); snap(S_, S_.ev("snap11"), "Mom", K, "2")
		end, beats = CAM[11]}, BED),
	[12] = L({
		setup = function(K) stage(K, {bedroom = true, door = false, at = {Sam = SAM_KIT}, faces = {Sam = "scared"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("stop12"), nil, "sad", "reach") end, beats = CAM[12]}, BED),
	---------------------------------------------------------------- Saturday: the mailman, the porch (dusk)
	[13] = L({
		setup = function(K) stage(K, {porch = true, door = true, at = {Mom = str(-6, 20.4, -6, 0), Grey = str(-6, 14.4)}, hold = {Mom = "key", Grey = "mail"}, key = keyS(-1, 23, "2"), faces = {Mom = "neutral", Grey = "neutral"}}) end,
		run = function(K, S_)
			cue(K, S_, "Mom", S_.ev("snap13") - 0.5, nil, nil, "reach")
			fx(S_, S_.ev("snap13"), function() OD.door("Porch.Doorway", false) end); snap(S_, S_.ev("snap13"), "Mom", K, "1")
			cue(K, S_, "Grey", S_.ev("mail13"), nil, "glee", "holdup")
		end, beats = CAM[13]}, DUSK),
	[14] = L({
		setup = function(K) stage(K, {porch = true, door = false, at = {Mom = str(-6, 17, -6, 0)}, hold = {Mom = "key"}, key = keyS(-6, 21, "1"), faces = {Mom = "scared"}, poses = {Mom = "holdup"}}) end,
		run = function(K, S_) cue(K, S_, "Mom", S_.ev("bomb14"), nil, "scared", "flinch") end, beats = CAM[14]}, DUSK),
	[15] = L({
		setup = function(K) stage(K, {porch = true, door = false, at = {Mom = str(-6, 17, -6, 0)}, faces = {Mom = "worried"}}) end,
		run = function(K, S_) cue(K, S_, "Mom", S_.ev("locked15"), nil, "sad", "headdown") end, beats = CAM[15]}, DUSK),
	[16] = L({
		setup = function(K) stage(K, {porch = true, door = false, at = {Mom = str(-6, 17, -6, 0)}, faces = {Mom = "sad"}, poses = {Mom = "headdown"}}) end,
		run = function(K, S_) cue(K, S_, "Mom", S_.ev("nowhere16"), nil, "scared", "armrub") end, beats = CAM[16]}, DUSK),
	[17] = L({
		setup = function(K) stage(K, {porch = true, door = false, at = {Mom = str(-4.5, 16.4, -4.5, 0)}, faces = {Mom = "sad"}}) end,
		run = function(K, S_)
			walk(K, S_, 0.05, "Mom", St(-4.5, 0, 19.2), 5)
			fx(S_, S_.ev("porch17") + 0.2, function() K.sit("Mom", PORCH_MOM[1], PORCH_MOM[2]) end)
		end, beats = CAM[17]}, DUSK),
	[18] = L({
		setup = function(K) stage(K, {porch = true, door = false, at = {Mom = str(-4.5, 21.2, -4.5, 0), Sam = str(-4.5, 14.6)}, faces = {Mom = "awkward", Sam = "worried"}}); K.sit("Mom", PORCH_MOM[1], PORCH_MOM[2]) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("fine18") - 0.8, nil, "sad", "reach"); cue(K, S_, "Mom", S_.ev("fine18"), nil, "glee") end, beats = CAM[18]}, DUSK),
	---------------------------------------------------------------- night (porch lamp)
	[19] = L({
		setup = function(K) stage(K, {porch = true, door = false, at = {Mom = str(-4.5, 21.2, -4.5, 0)}, hold = {Mom = "key"}, key = keyS(-1.5, 21.5, "1"), faces = {Mom = "scared"}}); K.sit("Mom", PORCH_MOM[1], PORCH_MOM[2]) end,
		run = function(K, S_) cue(K, S_, "Mom", S_.ev("cold19") - 0.2, nil, "scared"); cue(K, S_, "Mom", S_.ev("cold19") + 0.3, nil, nil, "armrub") end, beats = CAM[19]}, NIGHT),
	[20] = L({
		setup = function(K) stage(K, {porch = true, door = true, at = {Sam = str(-9, 14.6, -9, 0), Mom = str(-4.5, 21.2, -4.5, 0)}, faces = {Sam = "suspicious", Mom = "sad"}}); K.sit("Mom", PORCH_MOM[1], PORCH_MOM[2]) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("rule20") - 0.2, nil, "shocked", "lookup") end, beats = CAM[20]}, NIGHT),
	[21] = L({
		setup = function(K) stage(K, {porch = true, door = true, at = {Sam = str(-9, 14.6, -9, 0)}, faces = {Sam = "glee"}}) end,
		run = function(K, S_) fx(S_, S_.ev("nothing21") - 0.4, function() OD.door("Porch.Doorway", false) end) end, beats = CAM[21]}, NIGHT),
	[22] = L({
		setup = function(K) stage(K, {porch = true, door = true, at = {Sam = str(0, 11, -6, 12)}, faces = {Sam = "smirk"}}) end,
		run = function(K, S_)
			fx(S_, S_.ev("driver22") - 0.6, function() OD.hold("Sam", "driver") end)
			walk(K, S_, 0.05, "Sam", St(-9, 0, 14.6), 7)
		end, beats = CAM[22]}, NIGHT),
	[23] = L({
		setup = function(K) stage(K, {porch = true, door = true, at = {Sam = str(-9, 14.6, -9, 0), Mom = str(-4.5, 21.2, -4.5, 0)}, hold = {Sam = "driver"}, faces = {Sam = "angry", Mom = "worried"}}); K.sit("Mom", PORCH_MOM[1], PORCH_MOM[2]) end,
		run = function(K, S_) cue(K, S_, "Mom", S_.ev("sam23"), nil, "shocked"); walk(K, S_, 0.2, "Sam", St(-7.2, 0, 19.6), 4) end, beats = CAM[23]}, NIGHT),
	[24] = L({
		setup = function(K) stage(K, {porch = true, door = true, at = {Sam = str(-7.2, 19.6, -7.2, 0)}, hold = {Sam = "driver"}, faces = {Sam = "angry"}, poses = {Sam = "reach"}}) end,
		run = function(K, S_)
			fx(S_, S_.ev("hinges24") - 0.1, function() OD.door("Porch.Doorway", false); OD.drop("Sam", "driver"); OD.hold("Sam", "door"); K.pose("Sam", "none", 0.2) end)
			cue(K, S_, "Sam", S_.ev("hinges24"), nil, "glee")
		end, beats = CAM[24]}, NIGHT),
	[25] = L({
		setup = function(K) stage(K, {porch = true, door = false, at = {Sam = str(-7.2, 18.4, -7, 0)}, hold = {Sam = "door"}, faces = {Sam = "angry"}}) end,
		run = function(K, S_) walk(K, S_, 0.05, "Sam", St(0, 0, 9), 6) end, beats = CAM[25]}, NIGHT),
	[26] = L({
		setup = function(K) stage(K, {porch = true, door = false, at = {Sam = str(-9, 15, -9, 0), Mom = str(-4.5, 21.2, -4.5, 0)}, faces = {Sam = "glee", Mom = "worried"}}); K.sit("Mom", PORCH_MOM[1], PORCH_MOM[2]) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("open26") - 0.8, nil, nil, "reach") end, beats = CAM[26]}, NIGHT),
	[27] = L({
		setup = function(K) stage(K, {porch = true, door = false, at = {Mom = str(-6, 24.4, -6, 0)}, hold = {Mom = "key"}, faces = {Mom = "worried"}}) end,
		run = function(K, S_)
			walk(K, S_, 0.2, "Mom", St(-6, 0, 20.6), 3.5)
			cue(K, S_, "Mom", S_.ev("nosnap27"), nil, "shocked", "holdup")
			cue(K, S_, "Mom", S_.ev("through27") + 0.3, nil, "glee", "none")
		end, beats = CAM[27]}, NIGHT),
	[28] = L({
		setup = function(K) stage(K, {porch = true, door = false, at = {Mom = str(-6, 20.8, -6, 0)}, faces = {Mom = "sad"}}) end,
		run = function(K, S_) cue(K, S_, "Mom", S_.ev("cry28"), nil, "cry", "armrub") end, beats = CAM[28]}, NIGHT),
	[29] = L({
		setup = function(K) stage(K, {porch = true, door = false, at = {Mom = str(-6, 20.8, -6, 0)}, faces = {Mom = "sad"}, poses = {Mom = "armrub"}}) end,
		run = function(K, S_) cue(K, S_, "Mom", S_.ev("thousand29"), nil, "cry") end, beats = CAM[29]}, NIGHT),
	[30] = L({
		setup = function(K) stage(K, {porch = true, door = false, at = {Sam = str(-9, 15, -9, 0)}, faces = {Sam = "smirk"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("hold30") - 0.4, nil, "glee", "reach") end, beats = CAM[30]}, NIGHT),
	---------------------------------------------------------------- next morning: every door off
	[31] = L({
		setup = function(K) stage(K, {bedroom = true, door = true, at = {Sam = kit(2.4, 5.6, 2.4, -8)}, hold = {Sam = "driver"}, faces = {Sam = "angry"}}) end,
		run = function(K, S_)
			cue(K, S_, "Sam", 0.1, nil, nil, "reach")
			fx(S_, S_.ev("closet31") - 0.9, function() OD.door("BedDoor", false); OD.drop("Sam", "driver"); OD.hold("Sam", "door"); K.pose("Sam", "none", 0.2) end)
		end, beats = CAM[31]}, GOLD),
	[32] = L({
		setup = function(K) stage(K, {porch = true, door = false, at = {Juno = str(-8, 14, 0, 2), Leo = str(-1, 14, 0, 2), Sam = str(7, 14)}, hold = {Sam = "door"}, faces = {Juno = "shocked", Leo = "laugh", Sam = "neutral"}}) end,
		run = function(K, S_) cue(K, S_, "Leo", S_.ev("laughed32"), nil, "laugh", "reach"); cue(K, S_, "Juno", S_.ev("laughed32") + 0.5, "shrug", "suspicious") end, beats = CAM[32]}, GOLD),
	[33] = L({
		setup = function(K) stage(K, {porch = true, door = false, at = {Sam = str(-1, 14.4)}, faces = {Sam = "smirk"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("zero33"), nil, "glee") end, beats = CAM[33]}, GOLD),
	[34] = L({
		setup = function(K) stage(K, {bedroom = true, door = false, at = {Sam = SAM_KIT}, faces = {Sam = "grimace"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("cold34"), nil, "grimace", "armrub") end, beats = CAM[34]}, GOLD),
	[35] = L({
		setup = function(K) stage(K, {porch = true, door = false, at = {Leo = str(-5, 15, 2, 2), Sam = str(1, 15, -4, 2)}, hold = {Leo = "key", Sam = "driver"}, key = keyS(-2, 22, "1"), faces = {Leo = "scared", Sam = "smirk"}}) end,
		run = function(K, S_) cue(K, S_, "Leo", S_.ev("one35") - 0.5, nil, "worried", "holdup"); cue(K, S_, "Sam", S_.ev("one35") + 0.3, nil, nil, "reach") end, beats = CAM[35]}, GOLD),
	[36] = L({
		setup = function(K) stage(K, {porch = true, door = false, at = {Sam = str(-6, 11)}, faces = {Sam = "glee"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("doors36"), nil, "glee", "reach") end, beats = CAM[36]}, NIGHT),
	[37] = L({
		setup = function(K) stage(K, {porch = true, door = false, at = {Mom = str(-6, 18, -6, 0)}, hold = {Mom = "key"}, key = keyS(-3, 21, "1"), faces = {Mom = "glee"}, poses = {Mom = "holdup"}}) end,
		run = function(K, S_) cue(K, S_, "Mom", S_.ev("tooth37"), nil, "glee") end, beats = CAM[37]}, NIGHT),
	[38] = L({
		setup = function(K) stage(K, {porch = true, door = false, at = {Mom = str(-6, 18, -6, 0)}, faces = {Mom = "smirk"}}) end,
		run = function(K, S_) cue(K, S_, "Mom", S_.ev("habit38") - 0.5, nil, "laugh", "reach") end, beats = CAM[38]}, NIGHT),
	[39] = L({
		setup = function(K) stage(K, {porch = true, door = false, at = {Mom = str(-6, 20, -6, 0), Sam = str(-9.6, 15.4, -9.6, 0)}, faces = {Mom = "neutral", Sam = "glee"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("first39") - 0.5, nil, "laugh", "reach") end, beats = CAM[39]}, NIGHT),
	[40] = L({
		setup = function(K) stage(K, {porch = true, door = false, at = {Sam = str(-9, 12.6, -9, 0)}, faces = {Sam = "glee"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("glows40"), nil, "glee", "lookup") end, beats = CAM[40]}, NIGHT),
	[41] = L({
		setup = function(K) stage(K, {porch = true, door = false, at = {Mom = str(-6, 24.4, -6, 0), Sam = str(-10.4, 17.6, -10.4, 0)}, faces = {Mom = "laugh", Sam = "glee"}}) end,
		run = function(K, S_)
			walk(K, S_, 0.05, "Mom", St(-6, 0, 20.6), 3.5)
			cue(K, S_, "Mom", S_.ev("nothing41") - 0.2, nil, "glee")
		end, beats = CAM[41]}, NIGHT),
	[42] = L({
		setup = function(K) stage(K, {porch = true, door = false, at = {Sam = str(-9, 17.6, -9, 0), Mom = str(-6, 24.6, -6, 0)}, faces = {Sam = "glee", Mom = "glee"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("open42") - 0.3, "agree", "laugh", "none") end, beats = CAM[42]}, NIGHT),
}

local function talk(K, S_)
	for _, q in ipairs(TALK[S_.line] or {}) do S_.at(math.max(0, q[2]), function() K.talk(q[1], q[3], q[4]) end) end
end
for line, spec in pairs(SPEC) do
	if type(line) == "number" then
		local run = spec.run
		spec.run = function(K, S_) talk(K, S_); if run then run(K, S_) end end
	end
end

return SPEC
