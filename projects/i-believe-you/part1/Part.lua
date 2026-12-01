-- "I Believe You" (42 lines). Sets: MN Birch Street (day, porch), YD school yard (+ Leo's desk), RC kitchen (+ stove, letter). See roblox/src/BY.lua.
-- Camera side: yard = +z, street and kitchen = -z. One look for the whole story: grey overcast (nc_grey). Shots hold still (WORKFLOW §5).
-- Clouds over heads: Clouds attribute 0-3, rain at 3. Counts: Leo 1 (l5), 2 (l6), 3 (l9) then gone; Mom 0 > 1 (l17) > 2 (l18) > 3 (l21) > 0 (l29/32).
local V3 = Vector3.new
local RS = game:GetService("ReplicatedStorage")
local BY = require(RS:WaitForChild("BY"))
local Y, St, Kt = BY.Y, BY.St, BY.Kt
local TOP = 4.8   -- studs above the head that a cloud needs in frame

local function sunOff()
	local L = game:GetService("Lighting")
	local sky = L:FindFirstChildOfClass("Sky"); if sky then sky.CelestialBodiesShown = false end
	local sr = L:FindFirstChildOfClass("SunRaysEffect"); if sr then sr.Intensity = 0 end
	local at = L:FindFirstChildOfClass("Atmosphere"); if at then at.Glare = 0 end
end
local function hideNames()
	for _, m in ipairs(workspace.Cast:GetChildren()) do local h = m:FindFirstChildOfClass("Humanoid"); if h then h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end end
end
-- o.at = actors on stage {pos, look}; every other key is set state (BY.reset first, so every line is self-contained)
local function stage(K, o)
	sunOff(); hideNames()
	local kt = workspace.Set:FindFirstChild("KitchenRC")
	if kt then for _, n in ipairs({"KTable", "KChair", "Bowl"}) do local d = kt:FindFirstChild(n); if d then d.Parent = nil end end end
	local yard = workspace.Set:FindFirstChild("Yard")
	if yard then   -- Play-only tidy-up of the yard (window mannequins, oak)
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
	local far = (street and street:FindFirstChild("Far")) or SS:FindFirstChild("BY_Far")
	if far and street then far.Name = onStreet and "Far" or "BY_Far"; far.Parent = onStreet and street or SS end
	local names = {}
	for n in pairs(o.at or {}) do names[#names + 1] = n end
	K.only(table.unpack(names))
	BY.reset(o)
	for n, p in pairs(o.at or {}) do K.place(n, p[1], p[2]); K.noFidget(n); K.anim(n, "idle", 0) end
	for n, f in pairs(o.faces or {}) do K.face(n, f, 0) end
	for n, p in pairs(o.poses or {}) do K.pose(n, p, 0) end
	for n, h in pairs(o.hold or {}) do BY.hold(n, h) end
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

-- camera helpers: still. yaw > 0 = one fixed side; a name = a framing; angle varies the view (never twice in a row)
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
local GREY = {look = "nc_grey"}

--<TIMING>
local CUE = {
}
local TALK = {
	[4] = {{"Leo", 1.22, 1.26, "by4_1"}},
	[5] = {{"Juno", 1.26, 0.48, "by5_1"}},
	[6] = {{"Leo", 0.06, 1.24, "by6_1"}, {"Juno", 1.30, 0.68, "by6_2"}},
	[7] = {{"Sam", 0.81, 0.70, "by7_1"}},
	[8] = {{"Leo", 2.48, 0.76, "by8_1"}},
	[9] = {{"Juno", 1.84, 0.64, "by9_1"}},
	[11] = {{"Leo", 0.07, 0.25, "by11_1"}, {"Leo", 1.09, 0.59, "by11_2"}},
	[13] = {{"Juno", -0.01, 0.99, "by13_1"}},
	[17] = {{"Mom", -0.01, 0.84, "by17_1"}, {"Sam", 1.51, 0.71, "by17_2"}},
	[18] = {{"Mom", -0.02, 1.16, "by18_1"}, {"Sam", 2.13, 0.74, "by18_2"}},
	[20] = {{"Sam", -0.03, 0.88, "by20_1"}, {"Mom", 0.85, 1.20, "by20_2"}},
	[22] = {{"Sam", 0.54, 0.75, "by22_1"}},
	[24] = {{"Sam", -0.06, 1.22, "by24_1"}},
	[25] = {{"Mom", 0.02, 1.11, "by25_1"}},
	[28] = {{"Sam", 0.02, 0.75, "by28_1"}},
	[31] = {{"Mom", 0.08, 0.85, "by31_1"}, {"Mom", 1.31, 1.42, "by31_2"}},
	[34] = {{"Sam", 0.93, 0.68, "by34_1"}},
	[38] = {{"Juno", 0.00, 0.57, "by38_1"}},
	[39] = {{"Sam", -0.05, 0.98, "by39_1"}},
	[40] = {{"Mom", 1.66, 0.48, "by40_1"}},
	[42] = {{"Sam", 0.01, 0.56, "by42_1"}},
}
--</TIMING>

local function yd(x, z, lx, lz) return {Y(x, 0, z), Y(lx or x, 0, lz or (z + 20))} end
local function str(x, z, lx, lz) return {St(x, 0, z), St(lx or x, 0, lz or (z - 20))} end
local function kit(x, z, lx, lz) return {Kt(x, 0, z), Kt(lx or x, 0, lz or (z - 20))} end
local MOM_KIT = kit(-5.4, 5.6, -3.5, -8)
local SAM_KIT = kit(-0.4, 5.6, -4, -8)

local CAM = {
	[1] = {mv(full("Sam", {top = TOP}), "pull_out", 0.06), med("Juno", {top = TOP})},
	[2] = {q3(two("Juno", "Leo", -1, {top = TOP}))},
	[3] = {q3(full("Sam"))},
	[4] = {med("Leo")},
	[5] = {two("Juno", "Leo", -1, {top = TOP}), higha(med("Leo", {top = TOP}))},
	[6] = {q3(med("Leo", {top = TOP}))},
	[7] = {mv(ots(two("Sam", "Leo", -1, {top = TOP})), "track", 0)},
	[8] = {full("Leo")},
	[9] = {q3(med("Leo", {top = TOP})), mv(close("Sam"), "push_in", 0.07)},
	[10] = {lowa(med("Leo", {top = TOP}))},
	[11] = {close("Leo")},
	[12] = {mv(two("Sam", "Leo", -1, {top = TOP}), "push_in", 0.05)},
	[13] = {q3(med("Juno"))},
	[14] = {med("Sam"), ins("FM_Chair", 1)},
	[15] = {close("Sam"), ins("FM_Chair", 1)},
	[16] = {q3(full("Mom", {top = TOP}))},
	[17] = {med("Mom", {top = TOP}), med("Sam", {top = TOP})},
	[18] = {q3(med("Mom", {top = TOP})), q3(med("Sam", {top = TOP}))},
	[19] = {close("Sam", {top = TOP})},
	[20] = {mv(full("Sam"), "track", 0), q3(full("Mom", {top = TOP}))},
	[21] = {mv(higha(close("Mom", {top = TOP})), "push_in", 0.07)},
	[22] = {med("Sam", {top = TOP})},
	[23] = {q3(med("Mom", {top = TOP})), ins("FM_Chair", 1)},
	[24] = {q3(med("Sam", {pad = 0.4}))},
	[25] = {med("Mom", {pad = 0.5})},
	[26] = {mv(lowa(med("Mom", {top = TOP})), "push_in", 0.06)},
	[27] = {close("Sam")},
	[28] = {mv(q3(close("Sam")), "push_in", 0.08)},
	[29] = {mv(med("Mom", {top = TOP}), "push_in", 0.05)},
	[30] = {ins("FM_Letter", -1), mv(med("Mom"), "push_in", 0.05)},
	[31] = {close("Mom")},
	[32] = {q3(med("Mom", {top = TOP})), close("Sam")},
	[33] = {mv(med("Mom", {pad = 1.2}), "push_in", 0.05), med("Sam", {pad = 1.2})},
	[34] = {full("Sam", {top = TOP})},
	[35] = {q3(med("Sam"))},
	[36] = {mv(ins("FM_Chair", 1), "push_in", 0.05)},
	[37] = {mv(higha(med("Sam", {pad = 0.4})), "push_in", 0.05), ins("FM_Desk", 1, {from = V3(0, 0.9, 1)})},
	[38] = {higha(two("Juno", "Sam", 1))},
	[39] = {higha(close("Sam"))},
	[40] = {q3(med("Mom", {top = 1.0}))},
	[41] = {mv(higha(med("Mom", {top = TOP})), "push_in", 0.05)},
	[42] = {mv(two("Sam", "Mom", -1, {top = TOP}), "push_in", 0.07)},
}

local MOMP = {Mom = kit(-5.4, 5.6, -3.5, -8)}
local SPEC = {
	SET_KEEP = {"Street", "Yard", "KitchenRC", "BY"},
	CLIENT = function() BY.client() end,

	---------------------------------------------------------------- the rule (street)
	[1] = L({beat = "hook",
		setup = function(K) stage(K, {clouds = {Juno = 1, Kid1 = 2, Kid2 = 1, Kid3 = 3}, rain = {Kid3 = true}, at = {Sam = str(-10, 16), Juno = str(-3, 16), Kid1 = str(4, 16), Kid2 = str(10, 16), Kid3 = str(16, 16)}, faces = {Sam = "shocked", Juno = "awkward", Kid1 = "neutral", Kid2 = "neutral", Kid3 = "scared"}, poses = {Sam = "lookup"}}) end,
		beats = CAM[1]}, GREY),
	[2] = L({
		setup = function(K) stage(K, {at = {Juno = str(-3.8, 16, 4, 6), Leo = str(2.2, 16, -4, 6)}, faces = {Juno = "glee", Leo = "glee"}, poses = {Juno = "reach"}}) end,
		run = function(K, S_) fx(S_, S_.ev("believe2"), function() BY.clouds("Juno", 1) end); cue(K, S_, "Leo", S_.ev("believe2"), nil, "laugh") end, beats = CAM[2]}, GREY),
	[3] = L({
		setup = function(K) stage(K, {clouds = {Juno = 1}, at = {Sam = str(-3, 16), Juno = str(4.4, 16)}, faces = {Sam = "awkward", Juno = "neutral"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("stops3") - 0.5, nil, "worried", "lookup") end, beats = CAM[3]}, GREY),
	---------------------------------------------------------------- Leo's lies (yard)
	[4] = L({
		setup = function(K) stage(K, {at = {Leo = yd(6, -8), Sam = yd(-4, -8, 3, -4), Juno = yd(-10, -8, 3, -4)}, faces = {Leo = "glee", Sam = "neutral", Juno = "neutral"}}) end,
		run = function(K, S_) fx(S_, S_.ev("lies4") - 0.8, function() K.pose("Leo", "handup", 0.2) end); cue(K, S_, "Leo", S_.ev("lies4") + 0.7, nil, nil, "none") end, beats = CAM[4]}, GREY),
	[5] = L({
		setup = function(K) stage(K, {at = {Juno = yd(-3, -8, 4, -4), Leo = yd(5, -8, -3, -4)}, faces = {Juno = "shocked", Leo = "smirk"}}) end,
		run = function(K, S_)
			cue(K, S_, "Juno", S_.ev("wow5"), "cheer", "glee")
			fx(S_, S_.ev("cloud5"), function() BY.clouds("Leo", 1) end); cue(K, S_, "Leo", S_.ev("cloud5"), nil, "glee")
		end, beats = CAM[5]}, GREY),
	[6] = L({
		setup = function(K) stage(K, {clouds = {Leo = 1}, at = {Leo = yd(5, -8, -3, -4), Juno = yd(-3, -8, 4, -4)}, faces = {Leo = "smirk", Juno = "glee"}}) end,
		run = function(K, S_)
			fx(S_, S_.ev("uncle6") - 0.5, function() K.pose("Leo", "handup", 0.2) end)
			cue(K, S_, "Juno", S_.ev("cloud6") - 0.7, "agree", "glee")
			fx(S_, S_.ev("cloud6"), function() BY.clouds("Leo", 2); K.pose("Leo", nil, 0.3) end)
		end, beats = CAM[6]}, GREY),
	[7] = L({
		setup = function(K) stage(K, {clouds = {Leo = 2}, at = {Sam = yd(-3, -8, 4, -4), Leo = yd(4.4, -8, -3, -4)}, faces = {Sam = "glee", Leo = "glee"}}) end,
		run = function(K, S_) walk(K, S_, 0.0, "Sam", Y(0, 0, -8), 5); cue(K, S_, "Sam", S_.ev("nice7"), "agree", "smirk", "none") end, beats = CAM[7]}, GREY),
	[8] = L({
		setup = function(K) stage(K, {clouds = {Leo = 2}, hold = {Leo = "pencil"}, at = {Leo = yd(6, -10), Juno = yd(-3, -10, 5, -6)}, faces = {Leo = "awkward", Juno = "worried"}}) end,
		run = function(K, S_)
			fx(S_, S_.ev("hid8"), function() BY.drop("Leo", "pencil"); K.pose("Leo", "pockets", 0.2) end)
			cue(K, S_, "Leo", S_.ev("never8"), nil, "smirk"); cue(K, S_, "Juno", S_.ev("never8") + 0.4, "shrug", "neutral")
		end, beats = CAM[8]}, GREY),
	[9] = L({
		setup = function(K) stage(K, {clouds = {Leo = 2}, hold = {Leo = "pocket"}, at = {Leo = yd(6, -10), Juno = yd(-3, -10, 5, -6), Sam = yd(-9, -9, 5, -6)}, faces = {Leo = "awkward", Juno = "neutral", Sam = "suspicious"}}) end,
		run = function(K, S_)
			fx(S_, S_.ev("okay9"), function() BY.clouds("Leo", 3); BY.rain("Leo", true) end)
			cue(K, S_, "Sam", S_.ev("pocket9"), nil, "shocked"); cue(K, S_, "Juno", S_.ev("okay9"), "agree", "glee")
		end, beats = CAM[9]}, GREY),
	[10] = L({
		setup = function(K) stage(K, {clouds = {Leo = 3}, rain = {Leo = true}, at = {Leo = yd(6, -10, 0, -4)}, faces = {Leo = "worried"}}) end,
		run = function(K, S_) cue(K, S_, "Leo", S_.ev("rain10"), nil, "scared", "lookup") end, beats = CAM[10]}, GREY),
	[11] = L({
		setup = function(K) stage(K, {clouds = {Leo = 3}, rain = {Leo = true}, at = {Leo = yd(6, -10, -3, -4), Sam = yd(-0.2, -10, 5, -6)}, faces = {Leo = "scared", Sam = "shocked"}, poses = {Leo = "reach"}}) end,
		run = function(K, S_) cue(K, S_, "Leo", S_.ev("cold11"), nil, "sad", "armrub") end, beats = CAM[11]}, GREY),
	[12] = L({
		setup = function(K) stage(K, {clouds = {Leo = 3}, rain = {Leo = true}, at = {Leo = yd(6, -10, -3, -4), Sam = yd(0.6, -10, 5, -6)}, faces = {Leo = "scared", Sam = "scared"}, poses = {Leo = "reach"}}) end,
		run = function(K, S_)
			fx(S_, S_.ev("grabbed12") - 0.4, function() K.pose("Sam", "reach", 0.2) end)
			fx(S_, S_.ev("air12") - 0.1, function() BY.vanish("Leo", 0.4); BY.clouds("Leo", 0); BY.rain("Leo", false) end)
			cue(K, S_, "Sam", S_.ev("air12"), nil, "shocked")
		end, beats = CAM[12]}, GREY),
	[13] = L({
		setup = function(K) stage(K, {desk = true, at = {Juno = yd(-5, -8, 4, -4), Sam = yd(5, -8, 2, -4)}, faces = {Juno = "awkward", Sam = "shocked"}}) end,
		run = function(K, S_) cue(K, S_, "Juno", S_.ev("who13"), "shrug", "suspicious") end, beats = CAM[13]}, GREY),
	[14] = L({
		setup = function(K) stage(K, {desk = true, at = {Sam = yd(0, -9, 0, 6), Juno = yd(-9, -9, 4, -4)}, faces = {Sam = "sad", Juno = "neutral"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("seat14") - 0.2, nil, "sad", "headdown") end, beats = CAM[14]}, GREY),
	[15] = L({
		setup = function(K) stage(K, {desk = true, hold = {Sam = "pocket"}, at = {Sam = yd(0, -9, 0, 6)}, faces = {Sam = "worried"}}) end,
		run = function(K, S_) BY.hold("Sam", "pencil"); cue(K, S_, "Sam", S_.ev("pencil15") - 0.3, nil, "suspicious", "holdup") end, beats = CAM[15]}, GREY),
	---------------------------------------------------------------- Mom (kitchen)
	[16] = L({
		setup = function(K) stage(K, {stove = true, clouds = {Mom = 2}, hold = {Mom = "spoon"}, at = {Mom = MOM_KIT, Sam = SAM_KIT}, faces = {Mom = "worried", Sam = "worried"}}) end,
		run = function(K, S_) cue(K, S_, "Mom", S_.ev("puff16"), nil, "neutral", "reach") end, beats = CAM[16]}, GREY),
	[17] = L({
		setup = function(K) stage(K, {stove = true, at = {Mom = MOM_KIT, Sam = SAM_KIT}, faces = {Mom = "neutral", Sam = "neutral"}}) end,
		run = function(K, S_)
			cue(K, S_, "Mom", S_.ev("march17") - 0.9, nil, "worried", "reach")
			cue(K, S_, "Sam", S_.ev("believe17"), "agree", "glee", "none"); fx(S_, S_.ev("believe17") + 0.2, function() BY.clouds("Mom", 1) end)
		end, beats = CAM[17]}, GREY),
	[18] = L({
		setup = function(K) stage(K, {stove = true, clouds = {Mom = 1}, at = {Mom = MOM_KIT, Sam = SAM_KIT}, faces = {Mom = "neutral", Sam = "neutral"}}) end,
		run = function(K, S_)
			cue(K, S_, "Mom", S_.ev("june18") - 0.9, nil, "worried", "holdup")
			cue(K, S_, "Sam", S_.ev("believe18"), "agree", "glee"); fx(S_, S_.ev("believe18") + 0.2, function() BY.clouds("Mom", 2) end)
		end, beats = CAM[18]}, GREY),
	[19] = L({
		setup = function(K) stage(K, {stove = true, clouds = {Mom = 2}, at = {Sam = SAM_KIT, Mom = MOM_KIT}, faces = {Sam = "worried", Mom = "neutral"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("letter19"), nil, "suspicious", "lookup") ; cue(K, S_, "Mom", S_.ev("apron19"), nil, "awkward", "armrub") end, beats = CAM[19]}, GREY),
	[20] = L({
		setup = function(K) stage(K, {stove = true, clouds = {Mom = 2}, hold = {Mom = "apron"}, at = {Mom = MOM_KIT, Sam = kit(4.2, 5.6, -4, -8)}, faces = {Mom = "awkward", Sam = "worried"}}) end,
		run = function(K, S_)
			walk(K, S_, 0.05, "Sam", Kt(-0.4, 0, 5.6), 4)
			cue(K, S_, "Mom", S_.ev("coupon20"), nil, "glee", "reach"); cue(K, S_, "Mom", S_.ev("smiled20") + 0.3, nil, "awkward", "none")
		end, beats = CAM[20]}, GREY),
	[21] = L({
		setup = function(K) stage(K, {stove = true, clouds = {Mom = 2}, hold = {Mom = "apron"}, at = {Mom = MOM_KIT}, faces = {Mom = "awkward"}}) end,
		run = function(K, S_) fx(S_, S_.ev("third21"), function() BY.clouds("Mom", 3) end); cue(K, S_, "Mom", S_.ev("third21"), nil, "worried") end, beats = CAM[21]}, GREY),
	[22] = L({
		setup = function(K) stage(K, {stove = true, clouds = {Mom = 3}, at = {Sam = SAM_KIT, Mom = MOM_KIT}, faces = {Sam = "shocked", Mom = "worried"}, poses = {Sam = "lookup"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("gone22") - 0.8, nil, "scared", "flinch") end, beats = CAM[22]}, GREY),
	[23] = L({
		setup = function(K) stage(K, {stove = true, clouds = {Mom = 3}, rain = {Mom = true}, at = {Mom = MOM_KIT}, faces = {Mom = "neutral"}}) end,
		run = function(K, S_) cue(K, S_, "Mom", S_.ev("dripped23") + 0.3, nil, "uhoh", "lookup") end, beats = CAM[23]}, GREY),
	[24] = L({
		setup = function(K) stage(K, {stove = true, clouds = {Mom = 3}, rain = {Mom = true}, at = {Mom = kit(-5.4, 5.6, -2, -8), Sam = kit(-2.0, 5.6, -5.4, -8)}, faces = {Mom = "worried", Sam = "worried"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("dad24") - 0.6, nil, "sad", "reach") end, beats = CAM[24]}, GREY),
	[25] = L({
		setup = function(K) stage(K, {stove = true, clouds = {Mom = 3}, rain = {Mom = true}, hold = {Mom = "spoon"}, at = {Mom = MOM_KIT}, faces = {Mom = "awkward"}}) end,
		run = function(K, S_) cue(K, S_, "Mom", S_.ev("course25") - 0.2, nil, "glee", "reach") end, beats = CAM[25]}, GREY),
	[26] = L({
		setup = function(K) stage(K, {stove = true, clouds = {Mom = 3}, rain = {Mom = true}, at = {Mom = MOM_KIT}, faces = {Mom = "worried"}}) end,
		run = function(K, S_) cue(K, S_, "Mom", S_.ev("thunder26"), nil, "scared", "flinch") end, beats = CAM[26]}, GREY),
	[27] = L({
		setup = function(K) stage(K, {stove = true, at = {Sam = SAM_KIT}, faces = {Sam = "worried"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("stops27"), nil, "suspicious", "none") end, beats = CAM[27]}, GREY),
	[28] = L({
		setup = function(K) stage(K, {stove = true, at = {Sam = SAM_KIT}, faces = {Sam = "suspicious"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("dont28") - 0.2, nil, "angry", "none") end, beats = CAM[28]}, GREY),
	[29] = L({
		setup = function(K) stage(K, {stove = true, clouds = {Mom = 3}, rain = {Mom = true}, at = {Mom = MOM_KIT}, faces = {Mom = "scared"}}) end,
		run = function(K, S_) fx(S_, S_.ev("cracked29"), function() BY.pop("Mom", 2); BY.rain("Mom", false) end); cue(K, S_, "Mom", S_.ev("cracked29"), nil, "shocked") end, beats = CAM[29]}, GREY),
	[30] = L({
		setup = function(K) stage(K, {stove = true, letter = true, clouds = {Mom = 2}, hold = {Mom = "apron"}, at = {Mom = kit(-5.4, 5.6, -3.5, -8), Sam = SAM_KIT}, faces = {Mom = "sad", Sam = "worried"}}) end,
		run = function(K, S_) BY.drop("Mom", "apron"); BY.hold("Mom", "letter"); cue(K, S_, "Mom", S_.ev("notice30") - 0.5, nil, "sad", "holdup") end, beats = CAM[30]}, GREY),
	[31] = L({
		setup = function(K) stage(K, {stove = true, clouds = {Mom = 2}, at = {Mom = MOM_KIT}, faces = {Mom = "sad"}, poses = {Mom = "headdown"}}) end,
		run = function(K, S_) cue(K, S_, "Mom", S_.ev("back31"), nil, "sad", "armrub") end, beats = CAM[31]}, GREY),
	[32] = L({
		setup = function(K) stage(K, {stove = true, clouds = {Mom = 2}, at = {Mom = kit(-4.2, 5.6, -2, -8), Sam = kit(-1.0, 5.6, -5, -8)}, faces = {Mom = "sad", Sam = "sad"}, poses = {Mom = "kneel"}}) end,
		run = function(K, S_)
			fx(S_, S_.ev("pale32"), function() BY.pop("Mom", 1) end)
			fx(S_, S_.ev("gone32"), function() BY.pop("Mom", 0) end)
			cue(K, S_, "Sam", S_.ev("pale32") - 0.4, nil, "sad", "clutch")
		end, beats = CAM[32]}, GREY),
	[33] = L({
		setup = function(K) stage(K, {stove = true, at = {Mom = kit(-3.6, 5.6, -1, -8), Sam = kit(-1.0, 5.6, -4, -8)}, faces = {Mom = "sad", Sam = "sad"}, poses = {Mom = "sidehug"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("true33") - 0.6, nil, "sad", "clutch") end, beats = CAM[33]}, GREY),
	[34] = L({
		setup = function(K) stage(K, {clouds = {Kid1 = 1, Kid2 = 2, Kid3 = 1}, at = {Sam = str(-6, 16), Kid1 = str(2, 16), Kid2 = str(8, 16), Kid3 = str(14, 16)}, faces = {Sam = "worried", Kid1 = "neutral", Kid2 = "neutral", Kid3 = "neutral"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("rain34") - 0.5, nil, "sad", "lookup") end, beats = CAM[34]}, GREY),
	[35] = L({
		setup = function(K) stage(K, {at = {Sam = str(-3, 16)}, faces = {Sam = "sad"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("cost35"), nil, "sad", "headdown") end, beats = CAM[35]}, GREY),
	[36] = L({
		setup = function(K) stage(K, {desk = true, at = {Sam = yd(-8, -8, 4, -4)}, faces = {Sam = "sad"}}) end,
		run = function(K, S_) walk(K, S_, 0.0, "Sam", Y(-3.4, 0, -6), 6) end, beats = CAM[36]}, GREY),
	[37] = L({
		setup = function(K) stage(K, {desk = true, carve = "", hold = {Sam = "pencil"}, at = {Sam = yd(0, -5.4, 0, 6)}, faces = {Sam = "sad"}, poses = {Sam = "reach"}}) end,
		run = function(K, S_)
			local t = S_.ev("wrote37")
			fx(S_, t - 0.2, function() BY.carve("L") end); fx(S_, t, function() BY.carve("LE") end); fx(S_, t + 0.25, function() BY.carve("LEO") end)
			cue(K, S_, "Sam", t - 0.6, nil, "sad", "reach")
		end, beats = CAM[37]}, GREY),
	[38] = L({
		setup = function(K) stage(K, {desk = true, carve = "LEO", at = {Sam = yd(0, -5.4, 0, 6), Juno = yd(-7, -3, 0, -5)}, faces = {Sam = "sad", Juno = "suspicious"}}) end,
		run = function(K, S_) walk(K, S_, 0.0, "Juno", Y(-4.2, 0, -3.4), 5); cue(K, S_, "Juno", S_.ev("who38"), nil, "suspicious", "reach") end, beats = CAM[38]}, GREY),
	[39] = L({
		setup = function(K) stage(K, {desk = true, carve = "LEO", at = {Sam = yd(0, -5.4, 0, 6)}, faces = {Sam = "smirk"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("lied39") - 0.5, nil, "smirk", "none") end, beats = CAM[39]}, GREY),
	---------------------------------------------------------------- the porch
	[40] = L({
		setup = function(K) stage(K, {porch = true, at = {Mom = str(-4.5, 21.2, -4.5, 0)}, faces = {Mom = "glee"}}); K.sit("Mom", St(-4.5, 1.6, 21.2), St(-4.5, 1.6, 0)) end,
		run = function(K, S_) cue(K, S_, "Mom", S_.ev("fine40") - 0.3, nil, "glee") end, beats = CAM[40]}, GREY),
	[41] = L({
		setup = function(K) stage(K, {porch = true, at = {Mom = str(-4.5, 21.2, -4.5, 0), Sam = str(-8.4, 21.2, -8.4, 0)}, faces = {Mom = "glee", Sam = "neutral"}}); K.sit("Mom", St(-4.5, 1.6, 21.2), St(-4.5, 1.6, 0)); K.sit("Sam", St(-8.4, 1.6, 21.2), St(-8.4, 1.6, 0)) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("nothing41") - 0.4, nil, "worried", "lookup") end, beats = CAM[41]}, GREY),
	[42] = L({
		setup = function(K) stage(K, {porch = true, at = {Mom = str(-4.5, 21.2, -4.5, 0), Sam = str(-8.4, 21.2, -8.4, 0)}, faces = {Mom = "glee", Sam = "glee"}}); K.sit("Mom", St(-4.5, 1.6, 21.2), St(-4.5, 1.6, 0)); K.sit("Sam", St(-8.4, 1.6, 21.2), St(-8.4, 1.6, 0)) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("did42"), "agree", "laugh", "none") end, beats = CAM[42]}, GREY),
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
