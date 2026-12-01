-- "The Gingerbread House" (39 lines, 80 beats, ~1:54). Set GB on the textured street. Camera side is -z (screen-right = -x).
local V3 = Vector3.new
local RS = game:GetService("ReplicatedStorage")
local GB = require(RS:WaitForChild("GB"))
local R, W = GB.R, GB.W

local function look(x, z) return R(x, z) end
local function spot(x, z, lx, lz) return {R(x, z), look(lx or x, lz or (z - 20))} end
-- home spots: Sam screen-left of the table, Leo screen-right, Juno further left, Mom inside her bay window
local SAM = spot(28.9, 30.6, 27.2, 20)
local LEO = spot(19.9, 31.8, 21.3, 20)
local JUNO = spot(33.0, 31.6, 30.0, 20)
local MOM = spot(16.8, 38.8)
local BEHIND = spot(24.4, 34.6)          -- behind the table
local BRO = spot(44.36, 38.8)
local LEOHOLD = spot(27.7, 32.6, 25.5, 20)   -- beside the copy, holding the jacket over it            -- Leo's bay window

local function sunOff()
	local L = game:GetService("Lighting")
	local sky = L:FindFirstChildOfClass("Sky"); if sky then sky.CelestialBodiesShown = false end
	local sr = L:FindFirstChildOfClass("SunRaysEffect"); if sr then sr.Intensity = 0 end
	local at = L:FindFirstChildOfClass("Atmosphere"); if at then at.Glare = 0 end
end
local function hideNames()
	for _, m in ipairs(workspace.Cast:GetChildren()) do local h = m:FindFirstChildOfClass("Humanoid"); if h then h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end end
end

-- o.at = actors on stage; state flags rebuild the set for this line (GB.reset first, so every line is self-contained)
local function stage(K, o)
	sunOff(); hideNames(); GB.reset(); GB.dress()
	for _, c in ipairs(workspace.FX:GetChildren()) do c:Destroy() end
	local names = {}
	for n in pairs(o.at or {}) do names[#names + 1] = n end
	K.only(table.unpack(names))
	for n, p in pairs(o.at or {}) do K.place(n, p[1], p[2]) end
	if o.door then GB.door(o.door) end
	if o.mini then GB.miniDoor(o.mini) end
	if o.nomail then GB.mailbox(false); GB.miniMailbox(false) end
	if o.snow then GB.snow(true, 0) end   -- reset() parks the snow (and its flakes) out of sight otherwise
	if o.sag then GB.sag(1, 0) end
	if o.jacket then GB.jacket(true, o.jacket == "wet") end
	if o.bite then GB.bite(true) end
	if o.rubble then GB.collapse(0); GB.table_(false) end
	if o.marks then GB.marks(true) end
	if o.clouds then GB.clouds(true) end
	GB.hoodie(o.hoodie == true); GB.frosting(o.frost == true)
	for n, f in pairs(o.faces or {}) do K.face(n, f, 0) end
end
local function cue(K, S_, who, t, anim, face, pose)
	S_.at(math.max(0, t), function()
		if not K.actor(who) then return end
		if anim then K.anim(who, anim, 0.15) end
		if face then K.face(who, face, 0.2) end
		if pose then K.pose(who, pose ~= "none" and pose or nil, 0.25) end
	end)
end
-- the spread rule keeps actors 3.8 apart, so a hug is posed by hand: Mom slides in beside Sam and wraps her arms round him
local function hug(K)
	local m = K.actor("Mom"); local root = m.HumanoidRootPart
	local p = Vector3.new(R(22.75, 29.0).X, root.Position.Y, R(22.75, 29.0).Z)
	for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = false end end
	root.Anchored = true
	m:PivotTo(CFrame.lookAt(p, Vector3.new(R(25.4, 26.8).X, p.Y, R(25.4, 26.8).Z)) * root.CFrame:ToObjectSpace(m:GetPivot()))
	K.pose("Mom", "shove", 0)
end
local function walk(K, S_, t, who, to, speed) S_.at(t, function() task.spawn(K.walk, who, to, speed or 6) end) end
-- pounding on the glass
local function knock(K, S_, who, t0, t1)
	local i = 0
	local t = t0
	while t < t1 do
		local p = (i % 2 == 0) and "knockA" or "knockB"
		S_.at(t, function() K.pose(who, p, 0.1) end)
		i += 1; t += 0.2
	end
end

-- camera helpers
local function X(t, extra) for k, v in pairs(extra or {}) do t[k] = v end return t end
local function close(a, e) return X({frame = "close", actor = a, move_strength = 0.18}, e) end
local function med(a, e) return X({frame = "medium", actor = a, move_strength = 0.24}, e) end
local function ext(a, e) return X({frame = "extreme", actor = a, move_strength = 0.16}, e) end
local function two(a, b, e) return X({frame = "medium", actors = {a, b}, move_strength = 0.22}, e) end
local function ins(focus, from, e) return X({frame = "insert", focus = focus, from = from, move = "push_in", move_strength = 0.3}, e) end
local function key(x0, y0, z0, lx0, ly0, lz0, f0, x1, y1, z1, lx1, ly1, lz1, f1)
	return {{0, W(x0, y0, z0), W(lx0, ly0, lz0), f0}, {1, W(x1, y1, z1), W(lx1, ly1, lz1), f1}}
end
local FRONT = V3(0.08, 0.1, -1)
local function L(t, e) for k, v in pairs(e or {}) do t[k] = v end return t end
local GOLD, SNOWY, SKY = {look = "gb_gold"}, {look = "gb_snow"}, {look = "gb_sky"}

--<TIMING>
local CUE = {
	[1] = {["door"] = 1.51, ["trapped"] = 2.51},
	[4] = {["gone"] = 1.53},
	[7] = {["flicked"] = 0.68, ["popped"] = 2.87},
	[8] = {["big"] = 2.36},
	[9] = {["slapped"] = 1.19},
	[10] = {["slammed"] = 1.14},
	[11] = {["cold"] = 0.92, ["snow"] = 2.13},
	[12] = {["keep"] = 1.83},
	[13] = {["soft"] = 1.14, ["sagged"] = 2.45},
	[16] = {["lifted"] = 0.21, ["tilted"] = 1.88, ["sliding"] = 2.84},
	[18] = {["ripped"] = 0.22, ["held"] = 1.41},
	[19] = {["bending"] = 2.83},
	[23] = {["bit"] = 0.41, ["bite"] = 1.06},
	[24] = {["crunch"] = 0.87},
	[25] = {["crawled"] = 0.33},
	[26] = {["folded"] = 1.33, ["down"] = 2.24},
	[29] = {["ginger"] = 1.03},
	[33] = {["lick"] = 2.49},
	[34] = {["creaked"] = 0.72, ["leaning"] = 1.59},
	[35] = {["thumb"] = 0.20},
	[37] = {["snap"] = 1.95},
	[38] = {["pounding"] = 1.67},
	[39] = {["candy"] = 2.98},
}
local TALK = {
	[5] = {{"Mom", 0.18, 0.25, "gb5_1"}, {"Mom", 1.67, 1.31, "gb5_2"}},
	[6] = {{"Leo", 1.24, 0.44, "gb6_1"}},
	[8] = {{"Juno", 0.16, 1.18, "gb8_1"}, {"Juno", 1.91, 0.65, "gb8_2"}},
	[9] = {{"Leo", 0.25, 0.79, "gb9_1"}},
	[14] = {{"Mom", 0.31, 0.25, "gb14_1"}, {"Mom", 1.00, 1.45, "gb14_2"}},
	[15] = {{"Juno", 0.08, 1.10, "gb15_1"}},
	[21] = {{"Juno", 0.08, 0.38, "gb21_1"}},
	[22] = {{"Leo", 0.08, 0.30, "gb22_1"}, {"Leo", 0.90, 2.25, "gb22_2"}},
	[28] = {{"Mom", 1.24, 0.25, "gb28_1"}, {"Mom", 1.76, 1.03, "gb28_2"}},
}
--</TIMING>
local function at(line, name, default) return (CUE[line] and CUE[line][name]) or default end

local CAM = {   -- one entry per beat, in beats.json order
	[1] = {key(19.4, 6.0, 22.8, 19.5, 5.2, 36, 50, 19.5, 5.9, 24.4, 19.6, 5.2, 36, 44),
		key(16.8, 6.4, 27.6, 16.8, 6.0, 38.8, 50, 16.8, 6.3, 30.2, 16.8, 6.1, 38.8, 46)},
	[2] = {ins("FM_GB_Mini", V3(0.3, 0.32, -1), {dist = 1.45}), ins("FM_GB_Mini", V3(-0.25, 0.12, -1), {dist = 1.05}), ins("FM_GB_MiniDoor", V3(0.2, 0.18, -1), {dist = 1.9})},
	[3] = {med("Sam", {angle = "three_quarter"}), key(26.6, 5.6, 25.6, 23.4, 4.8, 33, 44, 25.2, 5.4, 26.6, 22.6, 5.4, 38, 40)},
	[4] = {key(25.0, 8.0, 13.0, 22.4, 5.4, 38, 50, 23.4, 6.8, 19.0, 22.0, 5.0, 40, 44), key(23.6, 10.0, 28.6, 21.4, 3.8, 40, 56, 22.8, 9.0, 30.8, 21.6, 3.8, 40, 52)},
	[5] = {key(15.2, 6.3, 28.4, 16.8, 5.9, 38.8, 48, 15.9, 6.3, 30.2, 16.8, 6.0, 38.8, 44), ins("FM_GB_MomFace", V3(-0.18, 0.04, -1), {dist = 1.35})},
	[6] = {close("Leo", {angle = "eye_level"}), ext("Leo", {angle = "eye_level"})},
	[7] = {key(27.9, 5.3, 25.8, 25.6, 3.9, 29.5, 36, 27.1, 4.9, 26.8, 25.6, 3.9, 29.5, 32), ins("FM_GB_Mailbox", V3(-0.35, 0.15, -1), {dist = 1.7})},
	[8] = {med("Juno", {angle = "low"}), close("Juno", {angle = "low"})},
	[9] = {med("Leo", {angle = "low"}), ins("FM_GB_MiniDoor", V3(-0.2, 0.2, -1), {dist = 2.2})},
	[10] = {key(31.5, 9.0, 21.0, 22.0, 5.2, 40, 48, 29.6, 8.2, 24.0, 22.0, 4.8, 40, 42), key(19.4, 9.8, 28.8, 22.2, 4.0, 40, 56, 20.4, 8.8, 30.8, 22.2, 4.0, 40, 52), close("Sam", {angle = "high"})},
	[11] = {close("Sam", {angle = "high"}), key(27.0, 5.5, 21.0, 22.5, 12.0, 40, 55, 27.0, 5.0, 20.0, 22.0, 20.0, 40, 58)},
	[12] = {ins("FM_GB_Box", FRONT, {dist = 1.7}), ins("FM_GB_Box", V3(0.02, 0.02, -1), {dist = 1.1})},
	[13] = {ins("FM_GB_Mini", V3(0.2, 0.22, -1), {dist = 1.2}), key(25.0, 6.0, 19.0, 22.0, 10.5, 40, 48, 22.8, 6.8, 24.0, 22.0, 10.0, 40, 42)},
	[14] = {close("Mom", {angle = "eye_level"}), ins("FM_GB_MomFace", V3(0.12, -0.06, -1), {dist = 1.05})},
	[15] = {close("Juno", {angle = "eye_level"}), key(28.0, 6.6, 21.8, 27.6, 4.4, 31, 44, 27.6, 5.9, 23.8, 27.4, 4.3, 31, 40)},
	[16] = {ins("FM_GB_Mini", V3(0.1, 0.18, -1), {dist = 1.35}), key(22.0, 6.5, 16.0, 22.0, 7.4, 40, 50, 22.0, 6.2, 19.0, 22.0, 7.4, 40, 46),
		key(18.0, 6.6, 29.6, 16.0, 5.8, 38.8, 44, 17.2, 6.3, 31.8, 16.0, 5.8, 38.8, 40)},
	[17] = {close("Sam", {angle = "eye_level"}), med("Leo", {angle = "high"})},
	[18] = {close("Leo", {angle = "low"}), key(24.8, 6.6, 20.8, 25.8, 5.4, 32, 50, 25.6, 6.3, 23.2, 25.9, 5.5, 32, 46)},
	[19] = {ins("FM_GB_Jacket", V3(-0.45, 0.1, -1), {dist = 1.35}), key(27.0, 6.6, 22.0, 26.0, 5.6, 32, 46, 27.0, 6.2, 24.0, 26.2, 5.6, 32, 40), ins("FM_GB_Mini", V3(-0.1, 0.1, -1), {dist = 1.15})},
	[20] = {ext("Sam", {angle = "eye_level"})},
	[21] = {close("Juno", {angle = "high"}), ext("Sam", {angle = "low"})},
	[22] = {close("Leo", {angle = "eye_level"}), med("Leo", {angle = "eye_level"})},
	[23] = {ext("Sam", {angle = "eye_level"}), ins("FM_GB_MiniBite", V3(0.35, 0.28, 1), {dist = 1.9})},
	[24] = {key(31.0, 7.5, 66.0, 24.4, 4.4, 54, 50, 28.6, 6.0, 65.0, 24.8, 3.8, 54, 44), close("Sam", {angle = "eye_level"})},
	[25] = {key(29.8, 4.8, 66.0, 25.2, 3.8, 55, 46, 27.8, 4.6, 65.0, 25.2, 4.0, 57, 42)},
	[26] = {key(22.0, 7.5, 9.0, 22.0, 7.0, 40, 55, 22.0, 7.2, 11.0, 22.0, 6.8, 40, 54), key(30.0, 8.0, 15.0, 22.0, 7.0, 40, 52, 28.5, 7.6, 16.5, 22.0, 6.0, 40, 50),
		key(28.0, 9.0, 18.0, 22.0, 4.4, 40, 50, 25.0, 6.4, 23.0, 22.0, 2.8, 40, 46)},
	[27] = {key(31.0, 8.5, 24.5, 25.6, 1.6, 35.5, 48, 28.0, 6.6, 27.5, 25.0, 1.4, 35.0, 44), ins("FM_GB_Marks", FRONT, {dist = 1.35}), ins("FM_GB_Marks", V3(-0.25, 0.42, -1), {dist = 0.95})},
	[28] = {key(26.4, 6.6, 20.2, 23.9, 4.8, 28.8, 44, 25.6, 6.2, 22.4, 23.9, 4.9, 28.8, 40), close("Mom", {angle = "eye_level"})},
	[29] = {ext("Sam", {angle = "eye_level"}), ext("Mom", {angle = "low"})},
	[30] = {ext("Sam", {angle = "eye_level"}), close("Sam", {angle = "high"})},
	[31] = {ins("FM_GB_Roof", V3(0.25, 0.14, -1), {dist = 1.35}), key(34.0, 5.0, 12.0, 22.0, 9.0, 40, 50, 31.0, 6.0, 15.0, 22.0, 12.5, 42, 44)},
	[32] = {ins("FM_GB_Chimney", V3(-0.5, 0.02, -1), {dist = 1.3}), key(33.0, 5.0, 16.0, 27.0, 14.0, 48, 50, 31.5, 7.0, 25.0, 27.4, 18.0, 50, 40)},
	[33] = {two("Mom", "Sam", {angle = "eye_level"}), key(29.8, 5.2, 29.6, 28.0, 5.5, 36.0, 36, 29.2, 5.3, 31.0, 28.0, 5.6, 36.0, 32)},
	[34] = {close("Sam", {angle = "high"}), key(22.0, 4.2, 2.0, 22.0, 12.0, 40, 58, 22.0, 4.4, -2.0, 22.0, 52.0, 130, 58)},
	[35] = {key(30.0, 3.4, -8.0, 40.0, 38.0, 44, 62, 33.0, 3.6, -5.0, 43.0, 20.0, 40, 58)},
	[36] = {key(30.0, 40.0, -75.0, 22.0, 6.0, 25, 55, 45.0, 235.0, -300.0, 10.0, 0.0, 5, 55)},
	[37] = {key(46.0, 4.5, 8.0, 49.0, 17.0, 40, 58, 47.5, 4.5, 14.0, 49.0, 12.0, 40, 54), key(51.5, 5.0, 17.0, 49.0, 7.0, 40, 50, 50.5, 4.4, 19.0, 49.0, 12.0, 40, 52)},
	[38] = {close("Leo", {angle = "eye_level"}), key(43.4, 4.9, 29.4, 44.36, 4.2, 38.8, 48, 44.0, 4.8, 31.2, 44.36, 4.3, 38.8, 44)},
	[39] = {close("Sam", {angle = "eye_level"}), ext("Sam", {angle = "eye_level", move_strength = 0.28})},
}

local function pair(K, a, b, x, z) return K.together(a, b, R(x, z), R(x, z - 20), true) end
local CROWD = {"Kid1", "Kid2", "Kid4", "Kid5", "Kid6", "Whip", "Pell", "Zest"}
local function crowd(extra, cx)
	local spots = {{-13, 19}, {-9, 14}, {-5, 18}, {-1, 12}, {4, 17}, {8, 13}, {12, 19}, {-17, 14}}
	for i, n in ipairs(CROWD) do extra[n] = spot(cx + spots[i][1], spots[i][2], cx, 60) end
	return extra
end
local function lookUp(K, names) for _, n in ipairs(names) do K.noFidget(n); K.pose(n, "lookup", 0.4) end end

local SPEC = {
	SET_KEEP = {"Street", "GB"},

	---------------------------------------------------------------- HOOK: one candy door, and the real one is gone
	[1] = L({beat = "hook",
		setup = function(K) stage(K, {at = {Leo = spot(19.9, 28.6, 19.4, 20), Mom = MOM}, door = "flat", frost = true, faces = {Leo = "glee", Mom = "scared"}}); K.noFidget("Leo"); GB.mouth("Leo", "door") end,
		run = function(K, S_) knock(K, S_, "Mom", 0, S_.dur); cue(K, S_, "Leo", at(1, "door", 1.4), "agree", "laugh") end,
		beats = CAM[1]}, GOLD),
	[2] = L({
		setup = function(K) stage(K, {at = {Sam = SAM}, faces = {Sam = "glee"}}) end,
		beats = CAM[2]}, GOLD),
	[3] = L({
		setup = function(K) stage(K, {at = {Sam = SAM}, faces = {Sam = "smirk"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", 0.1, "point2", "glee"); cue(K, S_, "Sam", 1.35, "confused", "worried") end,
		beats = CAM[3]}, GOLD),
	[4] = L({
		setup = function(K) stage(K, {at = {Sam = spot(27.4, 28.0, 22, 40), Leo = spot(18.6, 30.0, 22, 40)}, door = "flat", frost = true, faces = {Sam = "shocked", Leo = "shocked"}}) end,
		run = function(K, S_) walk(K, S_, 0.05, "Sam", R(25.6, 29.2), 4) end,
		beats = CAM[4]}, GOLD),
	[5] = L({
		setup = function(K) stage(K, {at = {Mom = MOM}, door = "flat", faces = {Mom = "worried"}}) end,
		run = function(K, S_) knock(K, S_, "Mom", 0.4, S_.dur); cue(K, S_, "Mom", 1.5, nil, "scared") end,
		beats = CAM[5]}, GOLD),
	[6] = L({
		setup = function(K) stage(K, {at = {Leo = LEO}, door = "flat", frost = true, faces = {Leo = "shocked"}}); K.noFidget("Leo") end,
		run = function(K, S_) cue(K, S_, "Leo", 1.2, "disagree", "uhoh") end,
		beats = CAM[6]}, GOLD),
	[7] = L({
		setup = function(K) stage(K, {at = {Sam = SAM}, door = "flat", faces = {Sam = "suspicious"}}); K.pose("Sam", "reach", 0.3) end,
		run = function(K, S_)
			S_.at(at(7, "flicked", 0.5) + 0.5, function() GB.miniMailbox(false, true) end)
			S_.at(at(7, "popped", 2.9) - 0.15, function() GB.mailbox(false) end)
		end,
		beats = CAM[7]}, GOLD),
	[8] = L({
		setup = function(K) stage(K, {at = {Juno = spot(33.2, 36.0, 32.8, 20), Sam = spot(27.8, 33.8, 31, 20)}, door = "flat", nomail = true, faces = {Juno = "worried", Sam = "scared"}}) end,
		run = function(K, S_) walk(K, S_, 0, "Juno", JUNO[1], 4); cue(K, S_, "Juno", 0.9, nil, "suspicious"); cue(K, S_, "Juno", at(8, "big", 2.2), "point2", "scared") end,
		beats = CAM[8]}, GOLD),
	[9] = L({
		setup = function(K) stage(K, {at = {Leo = LEO}, door = "flat", nomail = true, frost = true, faces = {Leo = "glee"}}); K.noFidget("Leo"); K.hold("Leo", "ChocBar"); K.pose("Leo", "holdup", 0.15) end,
		run = function(K, S_)
			local t = at(9, "slapped", 1.5)
			S_.at(t, function() K.drop("Leo"); K.pose("Leo", "shove", 0.1); GB.miniDoor("choc") end)
			cue(K, S_, "Leo", t + 0.1, nil, "laugh")
		end,
		beats = CAM[9]}, GOLD),
	[10] = L({
		setup = function(K) stage(K, {at = {Sam = spot(29.6, 28.6, 26, 18)}, door = "flat", mini = "choc", nomail = true, faces = {Sam = "shocked"}}) end,
		run = function(K, S_)
			S_.at(math.max(0.1, at(10, "slammed", 0.9) - 0.2), function() GB.slam(0.3) end)
			cue(K, S_, "Sam", 2.7, "disagree", "scared")
		end,
		beats = CAM[10]}, GOLD),
	---------------------------------------------------------------- snow
	[11] = L({look = "gb_snow", blend = 2.5,
		setup = function(K) stage(K, {at = {Sam = SAM}, door = "choc", nomail = true, faces = {Sam = "worried"}}); K.noFidget("Sam") end,
		run = function(K, S_) GB.snow(true, 3, 250); K.pose("Sam", "lookup", 0.5); cue(K, S_, "Sam", at(11, "snow", 1.9) - 0.2, nil, "uhoh") end,
		beats = CAM[11]}),
	[12] = L({
		setup = function(K) stage(K, {door = "choc", nomail = true, snow = true}) end,
		beats = CAM[12]}, SNOWY),
	[13] = L({
		setup = function(K) stage(K, {door = "choc", nomail = true, snow = true}) end,
		run = function(K, S_)
			S_.at(math.max(0, at(13, "soft", 0.9) - 0.3), function() GB.sag(1, 1.0, "mini") end)
			S_.at(math.max(0, at(13, "sagged", 2.4) - 0.7), function() GB.sag(1, 1.3, "real") end)
		end,
		beats = CAM[13]}, SNOWY),
	[14] = L({
		setup = function(K) stage(K, {at = {Mom = MOM}, door = "choc", snow = true, sag = true, faces = {Mom = "scared"}}) end,
		run = function(K, S_) knock(K, S_, "Mom", 0.1, S_.dur) end,
		beats = CAM[14]}, SNOWY),
	[15] = L({
		setup = function(K) stage(K, {at = {Juno = spot(28.8, 31.2, 27.4, 20), Sam = spot(20.4, 29.6, 26, 22)}, door = "choc", nomail = true, snow = true, sag = true, faces = {Juno = "shocked", Sam = "scared"}}); K.noFidget("Juno") end,
		run = function(K, S_)
			S_.at(1.15, function() K.pose("Juno", "carry", 0.3); K.face("Juno", "grimace", 0.2) end)
		end,
		beats = CAM[15]}, SNOWY),
	[16] = L({
		setup = function(K) stage(K, {at = {Mom = MOM}, door = "choc", nomail = true, snow = true, sag = true, faces = {Mom = "scared"}}) end,
		run = function(K, S_)
			S_.at(math.max(0, at(16, "lifted", 0.3) - 0.1), function() GB.tilt(11, 1.5, "mini") end)
			local t = math.max(0.5, at(16, "tilted", 1.5) - 0.45)
			S_.at(t, function() GB.tilt(12, 1.9, "real", true) end)
			knock(K, S_, "Mom", 0, t)
		end,
		beats = CAM[16]}, SNOWY),
	[17] = L({
		setup = function(K) stage(K, {at = {Sam = SAM, Leo = LEO}, door = "choc", nomail = true, snow = true, sag = true, faces = {Sam = "sad", Leo = "worried"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", 0.5, nil, "cry"); cue(K, S_, "Leo", 0.75, "agree", "suspicious") end,
		beats = CAM[17]}, SNOWY),
	[18] = L({
		setup = function(K) stage(K, {at = {Leo = spot(20.2, 29.4, 20.2, 14)}, door = "choc", nomail = true, snow = true, sag = true, faces = {Leo = "angry"}}); K.noFidget("Leo") end,
		run = function(K, S_)
			S_.at(math.max(0.4, at(18, "ripped", 0.5)), function() GB.hoodie(true); K.pose("Leo", "lookback", 0.15) end)
			S_.at(1.45, function() GB.jacket(true, false); K.place("Leo", LEOHOLD[1], LEOHOLD[2]); K.pose("Leo", "grab", 0); K.face("Leo", "grimace", 0) end)
		end,
		beats = CAM[18]}, SNOWY),
	[19] = L({
		setup = function(K) stage(K, {at = {Leo = LEOHOLD}, door = "choc", nomail = true, snow = true, sag = true, jacket = "wet", hoodie = true, faces = {Leo = "sad"}}); K.noFidget("Leo"); K.pose("Leo", "grab", 0) end,
		run = function(K, S_) cue(K, S_, "Leo", 1.2, nil, "grimace"); S_.at(math.max(0, at(19, "bending", 2.7) - 0.5), function() GB.bend(1.0) end) end,
		beats = CAM[19]}, SNOWY),
	[20] = L({
		setup = function(K) stage(K, {at = {Sam = SAM}, door = "choc", nomail = true, snow = true, sag = true, jacket = "wet", faces = {Sam = "worried"}}); K.noFidget("Sam") end,
		run = function(K, S_) cue(K, S_, "Sam", 0.7, nil, "angry") end,
		beats = CAM[20]}, SNOWY),
	[21] = L({
		setup = function(K) stage(K, {at = {Juno = JUNO, Sam = spot(24.4, 38.2, 24.4, 20)}, door = "choc", nomail = true, snow = true, sag = true, jacket = "wet", faces = {Juno = "worried", Sam = "stare"}}); K.noFidget("Sam") end,
		run = function(K, S_)
			S_.at(0.74, function() K.place("Sam", R(27.6, 28.4), R(27.0, 14)); K.noFidget("Sam"); K.face("Sam", "worried", 0) end)
			S_.at(1.75, function() K.face("Sam", "shocked", 0.1); K.pose("Sam", "bitedown", 0.5) end)
		end,
		beats = CAM[21]}, SNOWY),
	[22] = L({
		setup = function(K) stage(K, {at = {Leo = LEO}, door = "choc", nomail = true, snow = true, sag = true, jacket = "wet", hoodie = true, faces = {Leo = "shocked"}}) end,
		run = function(K, S_) cue(K, S_, "Leo", 0.9, "point2", "scared") end,
		beats = CAM[22]}, SNOWY),
	[23] = L({
		setup = function(K) stage(K, {at = {Sam = spot(27.6, 28.4, 27.0, 14)}, door = "choc", nomail = true, snow = true, sag = true, jacket = "wet", faces = {Sam = "shocked"}}); K.noFidget("Sam") end,
		run = function(K, S_)
			local t = math.max(0.35, at(23, "bit", 0.3))
			S_.at(t, function() K.face("Sam", "grimace", 0.05); GB.mouth("Sam", "wall"); GB.bite(false, true); K.pose("Sam", "bitedown", 0.12) end)
			S_.at(t + 0.35, function() K.pose("Sam", nil, 0.15) end)
			S_.at(t + 0.6, function() K.pose("Sam", "bitedown", 0.12) end)
			S_.at(1.27, function() GB.mouth("Sam"); K.pose("Sam", nil, 0); K.place("Sam", R(31.5, 29.0), R(26, 20)) end)
		end,
		beats = CAM[23]}, SNOWY),
	[24] = L({
		setup = function(K) stage(K, {at = {Sam = SAM}, door = "choc", nomail = true, snow = true, sag = true, faces = {Sam = "grimace"}}); GB.bite(false, true) end,
		run = function(K, S_) S_.at(math.max(0.2, at(24, "crunch", 0.9) - 0.1), function() GB.bite(true) end); cue(K, S_, "Sam", 1.55, "agree", "grimace") end,
		beats = CAM[24]}, SNOWY),
	[25] = L({
		setup = function(K) stage(K, {at = {Mom = spot(25.0, 54.9, 25.0, 80)}, door = "choc", snow = true, sag = true, bite = true, faces = {Mom = "worried"}}); K.noFidget("Mom"); K.pose("Mom", "bitedown", 0) end,
		run = function(K, S_)
			walk(K, S_, 0.25, "Mom", R(25.3, 59.4), 3)
			S_.at(1.1, function() K.pose("Mom", nil, 0.5); K.face("Mom", "glee", 0.3) end)
		end,
		beats = CAM[25]}, SNOWY),
	[26] = L({
		setup = function(K) stage(K, {door = "choc", nomail = true, snow = true, sag = true, bite = true}) end,
		run = function(K, S_) S_.at(0.55, function() GB.sag(1.9, 0.6, "real") end); S_.at(1.2, function() GB.collapse(1.5) end) end,
		beats = CAM[26]}, SNOWY),
	[27] = L({
		setup = function(K) stage(K, {nomail = true, snow = true, rubble = true, marks = true}) end,
		beats = CAM[27]}, SNOWY),
	[28] = L({
		setup = function(K) stage(K, {at = {Sam = spot(24.5, 28.4, 24.8, 14), Mom = spot(18.0, 28.8, 20, 14)}, nomail = true, snow = true, rubble = true, faces = {Mom = "glee", Sam = "shocked"}}); K.noFidget("Mom"); K.noFidget("Sam"); hug(K) end,
		run = function(K, S_) cue(K, S_, "Sam", 1.0, nil, "uhoh"); cue(K, S_, "Mom", 1.6, "agree", "glee") end,
		beats = CAM[28]}, SNOWY),
	[29] = L({
		setup = function(K) local t = pair(K, "Mom", "Sam", 24.4, 28.6); stage(K, {at = {Mom = t.a, Sam = t.b}, nomail = true, snow = true, rubble = true, faces = {Mom = "stare", Sam = "worried"}}); K.noFidget("Mom") end,
		run = function(K, S_) cue(K, S_, "Sam", at(29, "ginger", 0.8), nil, "shocked") end,
		beats = CAM[29]}, SNOWY),
	[30] = L({
		setup = function(K) stage(K, {at = {Sam = spot(24.4, 28.6)}, nomail = true, snow = true, rubble = true, faces = {Sam = "stare"}}); K.noFidget("Sam") end,
		run = function(K, S_) cue(K, S_, "Sam", 1.55, "tilt", "worried") end,
		beats = CAM[30]}, SNOWY),
	---------------------------------------------------------------- three memories
	[31] = L({
		setup = function(K) stage(K, {}); GB.table_(false) end,
		beats = CAM[31]}, {look = "gb_summer"}),
	[32] = L({
		setup = function(K) stage(K, {}); GB.table_(false) end,
		run = function(K, S_) GB.breathe(true) end,
		beats = CAM[32]}, {look = "gb_night"}),
	[33] = L({
		setup = function(K) local t = pair(K, "Mom", "Sam", 26.0, 36.0); stage(K, {at = {Mom = t.a, Sam = t.b}, faces = {Mom = "stare", Sam = "glee"}}); GB.table_(false); K.noFidget("Mom") end,
		run = function(K, S_) cue(K, S_, "Mom", 0.9, "point2"); cue(K, S_, "Mom", at(33, "lick", 2.4) - 0.3, "disagree", "angry"); cue(K, S_, "Sam", at(33, "lick", 2.4), nil, "awkward") end,
		beats = CAM[33]}, GOLD),
	---------------------------------------------------------------- the sky
	[34] = L({beat = "twist",
		setup = function(K) stage(K, {at = crowd({Sam = spot(22, 24.0)}, 24), snow = true, clouds = true, nomail = true, rubble = true, faces = {Sam = "shocked"}}); K.noFidget("Sam") end,
		run = function(K, S_)
			lookUp(K, {"Sam"}); lookUp(K, CROWD)
			S_.at(math.max(0.2, at(34, "leaning", 1.2) - 0.2), function() GB.eyes(true) end)
		end,
		beats = CAM[34]}, SKY),
	[35] = L({
		setup = function(K) stage(K, {at = crowd({}, 34), clouds = true, nomail = true, rubble = true, snow = true}); GB.eyes(true) end,
		run = function(K, S_) lookUp(K, CROWD); GB.thumb(46, 80, 17, 38, S_.dur * 0.8); S_.at(1.2, function() K.anim("Kid2", "cower", 0.2); K.anim("Whip", "point2", 0.2) end) end,
		beats = CAM[35]}, SKY),
	[36] = L({
		setup = function(K) stage(K, {rubble = true, nomail = true}); GB.plate(true) end,
		run = function(K, S_) GB.thumb(49, 62, 40, 36, S_.dur) end,
		beats = CAM[36]}, {look = "gb_plate"}),
	[37] = L({
		setup = function(K) stage(K, {at = crowd({}, 22), snow = true, clouds = true, rubble = true, nomail = true}); GB.eyes(true) end,
		run = function(K, S_)
			lookUp(K, CROWD)
			local t = math.max(1.6, at(37, "snap", 2.0))
			GB.thumb(49, 42, 8.5, 37.2, t)
			S_.at(t, function() GB.snapDoor(1.3, 20); GB.thumb(49, 8.5, 28, 37.2, 1.3) end)
		end,
		beats = CAM[37]}, SKY),
	[38] = L({
		setup = function(K) stage(K, {at = {Leo = spot(41.0, 27.0, 40, 12), LilBro = BRO}, snow = true, clouds = true, rubble = true, nomail = true, hoodie = true, faces = {Leo = "shocked", LilBro = "scared"}}); K.noFidget("Leo") end,
		run = function(K, S_) cue(K, S_, "Leo", 0.5, nil, "scared"); knock(K, S_, "LilBro", 0, S_.dur) end,
		beats = CAM[38]}, SKY),
	[39] = L({beat = "ending",
		setup = function(K) stage(K, {at = {Sam = spot(24.4, 27.0)}, snow = true, rubble = true, nomail = true, faces = {Sam = "stare"}}); K.noFidget("Sam") end,
		run = function(K, S_) cue(K, S_, "Sam", 1.2, nil, "suspicious"); cue(K, S_, "Sam", at(39, "candy", 3.8), nil, "glee") end,
		beats = CAM[39]}, SKY),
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
