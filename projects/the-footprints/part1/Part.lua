-- "The Footprints" (29 lines). Set: FP (roblox/src/FP.lua). Plan: projects/the-footprints/PLAN.md.
-- Camera side is -z (screen-right = -x). Looks: fp_morning (1-6, 15), fp_inside (7-8), fp_noon (9-14, 16-26), fp_dawn (27-29).
-- Walk geography on x: porch 53 -> pond edge 31 -> Sam's prints px(1)..px(30) toward -x -> Pip.
local V3 = Vector3.new
local RS = game:GetService("ReplicatedStorage")
local FP = require(RS:WaitForChild("FP"))
local W, px = FP.W, FP.px
local PIPX, SE = FP.PIPX, FP.SLEDEND
local P30 = px(30)
local SX = P30 - 6.4            -- sled centre when it waits just ahead of Sam on print 30

local function sunOff()
	local L = game:GetService("Lighting")
	local sky = L:FindFirstChildOfClass("Sky"); if sky then sky.CelestialBodiesShown = false end
	local sr = L:FindFirstChildOfClass("SunRaysEffect"); if sr then sr.Intensity = 0 end
	local at = L:FindFirstChildOfClass("Atmosphere"); if at then at.Glare = 0 end
end
local function hideNames()
	for _, m in ipairs(workspace.Cast:GetChildren()) do local h = m:FindFirstChildOfClass("Humanoid"); if h then h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end end
end

-- a spot: {position, look-at}. (x, z) local, facing (dx, dz); default faces the camera (-z)
local function at(x, z, dx, dz) return {W(x, 0, z), W(x + (dx or 0) * 20, 0, z + (dz or (dx and 0 or -1)) * 20)} end

-- Sam lies face down on the sled, head toward -x (the nose). `dx` = root offset from the sled centre.
local function prone(K, sledX, sledZ, dx, pose)
	K.place("Sam", W(sledX + dx, 0, sledZ), W(sledX - 30, 0, sledZ)); K.noFidget("Sam"); K.anim("Sam", "idle", 0)
	local at = W(sledX + dx, FP.DECK + 0.68, sledZ)
	K.prone("Sam", at, at + V3(-30, 0, 0), pose)
end
-- sit on the sled deck (or anywhere at deck height)
local function seat(K, who, x, z, dx, dz)
	K.place(who, W(x, 0, z), W(x + (dx or 0) * 20, 0, z + (dz or 0) * 20)); K.noFidget(who)
	K.sit(who, W(x, FP.DECK, z), W(x + (dx or 0) * 20, FP.DECK, z + (dz or 0) * 20))
end

-- o.at = actors on stage; o.keep = actors already staged that must stay as they are; the rest is set state (FP.reset)
local function stage(K, o)
	sunOff(); hideNames()
	local names = {}
	for n in pairs(o.at or {}) do names[#names + 1] = n end
	for _, n in ipairs(o.keep or {}) do names[#names + 1] = n end
	K.only(table.unpack(names))
	for _, m in ipairs(workspace.Cast:GetChildren()) do
		local f = m:FindFirstChild("Boots"); if f then f:Destroy() end
	end
	FP.reset(o)
	K.drop("Mom")
	for n, p in pairs(o.at or {}) do
		K.place(n, p[1], p[2]); K.noFidget(n); K.anim(n, "idle", 0)
	end
	for n, f in pairs(o.faces or {}) do K.face(n, f, 0) end
	for n, p in pairs(o.poses or {}) do K.pose(n, p, 0) end
	if o.mug then K.hold("Mom", "Mug", "RightHand", CFrame.new(0, -0.1, -0.35)) end
	local b = o.boots or {true, true}
	if K.actor("Sam") then FP.boots("Sam", b[1], b[2]) end
end
local function cue(K, S_, who, t, anim, face, pose)
	S_.at(math.max(0, t), function()
		if anim then K.anim(who, anim, 0.15) end
		if face then K.face(who, face, 0.2) end
		if pose then K.pose(who, pose ~= "none" and pose or nil, 0.25) end
	end)
end
local function clip(K, S_, who, t, which, o) S_.at(math.max(0, t), function() K.clip(who, which, o) end) end
local function walk(K, S_, t, who, x, z, speed) S_.at(math.max(0, t), function() task.spawn(K.walk, who, W(x, 0, z), speed or 7) end) end
local function fx(S_, t, f) S_.at(math.max(0, t), f) end

local function X(t, extra) for k, v in pairs(extra or {}) do t[k] = v end return t end
-- single shots: yaw = degrees off the actor's front (negative = toward the camera side for actors facing -x)
local function med(a, yaw, e) return X({frame = "medium", actor = a, angle = yaw or 0}, e) end
local function full(a, yaw, e) return X({frame = "full", actor = a, angle = yaw or 0}, e) end
local function close(a, yaw, e) return X({frame = "close", actor = a, angle = yaw or 0}, e) end
local function react(a, yaw, e) return X({frame = "close", actor = a, angle = yaw or 0, react = true}, e) end
local function two(a, b, e) return X({frame = "medium", actors = {a, b}, side = V3(0, 0, -1)}, e) end
local function ins(focus, fx_, fy, fz, e) return X({frame = "insert", focus = "FM_FP_" .. focus, from = V3(fx_, fy, fz), dist = 1.35}, e) end
local function mv(t, m, s) t.move = m; t.move_strength = s; return t end
-- hand-placed camera: from (x, y, z) looking at (x, y, z), local coords
local function keys(a, la, fov, b, lb) return {{0, W(table.unpack(a)), W(table.unpack(la)), fov}, {1, W(table.unpack(b or a)), W(table.unpack(lb or la)), fov}} end
local function L(t, e) for k, v in pairs(e or {}) do t[k] = v end return t end
local MORN, IN, NOON, DAWN = {look = "fp_morning"}, {look = "fp_inside"}, {look = "fp_noon"}, {look = "fp_dawn"}
local LOW, HIGH = {height = "low"}, {height = "high"}

--<TIMING>
local CUE = {
}
local TALK = {
	[5] = {{"Leo", -0.12, 2.05, "fp5_1"}, {"Leo", 2.62, 1.38, "fp5_2"}},
	[6] = {{"Juno", 0.10, 0.80, "fp6_1"}, {"Juno", 1.54, 1.90, "fp6_2"}},
	[13] = {{"Mom", 0.05, 0.68, "fp13_1"}, {"Mom", 1.73, 1.08, "fp13_2"}},
	[16] = {{"Sam", 0.07, 1.97, "fp16_1"}},
	[21] = {{"Sam", 1.04, 0.35, "fp21_1"}},
}
--</TIMING>

local HAULM, HAULL = at(FP.HAULM[1], FP.HAULM[2], -1, -0.25), at(FP.HAULL[1], FP.HAULL[2], -1, -0.25)
local function ropeSled(K, sx) FP.rope({"sled", W(sx + 9, FP.ICEY + 0.15, 4.6), W(23, FP.ICEY + 0.15, 8.4), "Leo"}) end
local EDGE = 32.4

local T = require(RS:WaitForChild("Timeline"))
local function beat(l, k) for _, b in ipairs(T.beats) do if b.line == l and b.k == k then return b end end end
local RIDE23 = beat(23, 1).stop - beat(23, 1).start - 0.1          -- the sled reaches the shore as the first beat ends
local WALK29 = beat(29, 2).start - T.shots[29].start + 0.05        -- they set off on the cut to the walking shot
local FOLLOW23 = {}                                                -- profile follow: the sled's ease-out path, 16 studs to the side
for i = 0, 6 do
	local u = i / 6
	local x = -8 + 31 * (1 - (1 - u) ^ 2)
	FOLLOW23[#FOLLOW23 + 1] = {u, W(x, 5.0, -10.5), W(x - 0.5, 2.4, 7), 58}
end
local G = {   -- hand-placed inserts
	sign   = keys({43, 6.2, -6}, {43, 2.7, 7}, 52, {43, 5.7, -4.6}, {43, 2.8, 7}),
	board  = keys({36, 4.6, -3.5}, {36, 4.1, 11}, 54),
	dog    = keys({43.6, 5.4, -43}, {43.6, 1.5, -29}, 46),
	bikesled = keys({52.7, 6.8, -43.5}, {52.7, 1.5, -29.4}, 46),
	stop   = keys({-21.5, 7.4, -2.8}, {-34.4, 0.8, 0.6}, 40, {-24.4, 6.2, -2.2}, {-34.8, 0.8, 0.6}),
	tiny   = keys({-57.1, 10.5, -11}, {-57.1, 1.2, 0}, 50),
	topip  = keys({-12, 9, -3}, {-45, 1, 0}, 38),
	toes   = keys({35.0, 6.4, -17.5}, {34.7, 0.9, -27.2}, 44),
	p20    = keys({px(20) + 0.8, 3.8, -9.6}, {px(20) + 0.7, 1.4, 0}, 46),
	p25    = keys({px(25), 7.8, -9}, {px(25), 0.8, 0}, 44),
	p30    = keys({P30 + 0.8, 3.8, -9.6}, {P30 + 0.7, 1.4, 0}, 46),
	boot   = keys({-53.8, 5.6, -13}, {-53.8, 1.1, -2.6}, 36),
	lines  = keys({15, 9.5, 7}, {-12, 0.4, 7}, 40),
	both   = keys({47.6, 15, -15}, {47.6, 0.8, -9.6}, 44),
	school = keys({46.2, 6.8, -17}, {46.2, 2.0, -0.5}, 48),
	grab   = keys({34.5, 3.8, -14.5}, {34.5, 3.0, 0}, 54),
	look2  = keys({34.5, 7, -17}, {34.5, 2.2, -1.5}, 48),
	haul   = keys({23.5, 4.8, 3.0}, {36.7, 3.1, 10.7}, 61),
}

local CAM = {
	[1] = {G.sign, med("Sam", -30), full("Sam", -45, {height = "low", pad = 0.6})},
	[2] = {mv(full("Sam", -72, {pad = 0.8}), "track", 0), keys({47, 10.5, -4.5}, {24, 1.0, 0.4}, 52)},
	[3] = {G.stop, med("Sam", -35, LOW)},
	[4] = {med("Mom", -30), full("Mom", -35, {height = "low", pad = 0.9})},
	[5] = {mv(full("Leo", -65, {pad = 0.8}), "track", 0), G.board, med("Leo", 18)},
	[6] = {med("Juno", -22, LOW), G.dog, G.bikesled},
	[7] = {keys({150, 6.4, -9.5}, {152, 5.7, 10}, 47), full("Sam", 55, {height = "low", pad = 1.3})},
	[8] = {ins("Clock", 0, 0.05, -1, {dist = 1.5}), med("Sam", -35, {height = "high", pad = 1.0})},
	[9] = {keys({-33, 11, -27}, {-54, 1.5, 0}, 40), full("Pip", 20, {height = "high", pad = 1.4})},
	[10] = {G.tiny, med("Pip", -35, {pad = 0.6})},
	[11] = {keys({6, 10, -3}, {38, 3.0, 5}, 58), mv(full("Sam", -75, {pad = 0.8}), "track", 0), G.toes},
	[12] = {G.topip, med("Sam", -35)},
	[13] = {G.grab, med("Mom", -45)},
	[14] = {med("Juno", -12), G.look2},
	[15] = {G.dog, G.bikesled},
	[16] = {keys({29.6, 4.2, -13.5}, {34.8, 3.6, -0.1}, 56)},
	[17] = {mv(full("Sam", -80, {pad = 2.6}), "track", 0), G.p20},
	[18] = {G.p25, react("Sam", -38)},
	[19] = {G.p30, med("Sam", -30, {pad = 0.5})},
	[20] = {keys({-35, 4.4, -19}, {-37.5, 2.4, 0}, 42, {-45.5, 4.4, -19}, {-47, 2.2, 0})},
	[21] = {keys({-48.4, 3.8, -18}, {-48.4, 2.4, 0}, 53), keys({-57.5, 4.4, -7.5}, {-49.8, 2.5, 0}, 30)},
	[22] = {G.haul, react("Mom", -8), keys({-1, 13, 1.6}, {-40, 0.4, 1.8}, 42)},
	[23] = {FOLLOW23, G.lines},
	[24] = {G.boot, keys({22.8, 4.6, -11.5}, {22.8, 2.6, 6.6}, 45)},
	[25] = {keys({-24, 9, -8}, {-36, 0.8, 0}, 40, {-26.5, 7.4, -6.4}, {-36.4, 0.8, 0}), react("Sam", -35)},
	[26] = {keys({37, 4.4, -15}, {37, 3.0, 0.6}, 48), keys({37, 6.4, -11}, {37, 2.9, 0.6}, 54)},
	[27] = {keys({36, 7.5, -21}, {51, 4.5, 8}, 50)},
	[28] = {full("Sam", -22, {pad = 0.7}), G.school},
	[29] = {G.both, keys({47.9, 5, -17}, {49.6, 2.8, 1}, 42, {45.6, 5, -29}, {47.3, 2.8, -11})},
}

local SPEC = {
	SET_KEEP = {"FP"},
	CLIENT = FP.client,

	---------------------------------------------------------------- the rule (morning)
	[1] = L({beat = "hook",
		setup = function(K) stage(K, {sign = true, yard = 3, at = {Sam = at(55.2, 9.2, -1, -0.5)}, faces = {Sam = "neutral"}}) end,
		run = function(K, S_)
			for n = 4, 10 do fx(S_, 0.35 + (n - 4) * 0.3, function() FP.yard(n) end) end
			walk(K, S_, 0.1, "Sam", 53.2, 8.4, 4)
			cue(K, S_, "Sam", S_.ev("prints1") + 0.3, nil, "shocked")
			cue(K, S_, "Sam", S_.ev("go1") - 0.3, nil, "worried", "reach")
		end, beats = CAM[1]}, MORN),
	[2] = L({
		setup = function(K) stage(K, {yard = 99, s30 = true, at = {Sam = at(49.0, 5.9, -1, -0.33)}, faces = {Sam = "worried"}}) end,
		run = function(K, S_)
			walk(K, S_, 0.05, "Sam", 33.6, 0.8, 8)
			cue(K, S_, "Sam", S_.ev("walk2") + 0.9, nil, "uhoh", "reach")
		end, beats = CAM[2]}, MORN),
	[3] = L({
		setup = function(K) stage(K, {yard = 99, s30 = true, at = {Sam = at(33.2, 0.6, -1)}, faces = {Sam = "uhoh"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("nothing3") - 0.2, nil, "scared", "headdown") end, beats = CAM[3]}, MORN),
	[4] = L({
		setup = function(K) stage(K, {yard = 99, mug = true, at = {Mom = at(54.6, 8.8, -1, -0.45)}, faces = {Mom = "neutral"}, poses = {Mom = "holdup"}}) end,
		run = function(K, S_)
			cue(K, S_, "Mom", S_.ev("saw4"), nil, "shocked")
			fx(S_, S_.ev("drop4") - 0.1, function() K.pose("Mom", nil, 0.1); FP.mugDrop("Mom"); K.clip("Mom", "fp_startle", {hold = true}) end)
		end, beats = CAM[4]}, MORN),
	[5] = L({
		setup = function(K) stage(K, {yard = 99, board = true, at = {Leo = at(47.5, 2.4, -0.83, 0.55)}, faces = {Leo = "stare"}}) end,
		run = function(K, S_)
			walk(K, S_, 0.05, "Leo", 42.6, 6.4, 6.5)
			fx(S_, S_.ev("anyway5") - 1.6, function() K.turn("Leo", W(38, 0, -8)) end)
			cue(K, S_, "Leo", S_.ev("anyway5") - 0.4, "disagree", "worried")
		end, beats = CAM[5]}, MORN),
	[6] = L({
		setup = function(K) stage(K, {vig = true, at = {Juno = at(49.6, -36.4, -0.5, -0.86)}, faces = {Juno = "smirk"}}) end,
		run = function(K, S_)
			cue(K, S_, "Juno", S_.ev("feet6") - 0.2, "point2", "smirk")
			fx(S_, S_.ev("paws6") - 0.3, function() K.offstage("Juno") end)
		end, beats = CAM[6]}, MORN),
	---------------------------------------------------------------- Tuesday (the entry room)
	[7] = L({
		setup = function(K) stage(K, {door = true, clock = "9:00", at = {Sam = at(153.4, 8.2, 0.9, 0.2)}, faces = {Sam = "suspicious"}}) end,
		run = function(K, S_)
			fx(S_, 0.2, function() FP.door(false, 0.55) end)
			cue(K, S_, "Sam", 0.1, nil, nil, "reach")
			cue(K, S_, "Sam", S_.ev("locked7") + 0.35, nil, nil, "none")
			fx(S_, S_.ev("off7") - 0.45, function() FP.kickoff("Sam", 0.45); K.pose("Sam", "stompA", 0.15) end)
			cue(K, S_, "Sam", S_.ev("off7") + 0.15, nil, nil, "none")
		end, beats = CAM[7]}, IN),
	[8] = L({
		setup = function(K) stage(K, {matboots = true, boots = {false, false}, at = {Sam = at(143.6, 7.6, -0.8, -0.6)}, faces = {Sam = "neutral"}}) end,
		run = function(K, S_)
			clip(K, S_, "Sam", S_.ev("crack8") - 0.35, "fp_startle", {hold = true})
			cue(K, S_, "Sam", S_.ev("crack8") - 0.15, nil, "scared")
			cue(K, S_, "Sam", S_.ev("help8"), nil, "shocked")
		end, beats = CAM[8]}, IN),
	---------------------------------------------------------------- Pip (noon)
	[9] = L({
		setup = function(K) stage(K, {pip = true, crackpip = 0.5, at = {Pip = at(PIPX, 0, 0.85, -0.52)}, faces = {Pip = "cry"}}) end,
		run = function(K, S_)
			K.clip("Pip", "fp_help", {loop = true})
			fx(S_, S_.ev("middle9") - 0.2, function() FP.crack(1, 0.7, "CrackPip") end)
		end, beats = CAM[9]}, NOON),
	[10] = L({
		setup = function(K) stage(K, {pip = true, crackpip = 1, at = {Pip = at(PIPX, 0, 0.7, -0.71)}, faces = {Pip = "scared"}}) end,
		run = function(K, S_)
			fx(S_, S_.ev("nobody10") - 0.1, function() K.turn("Pip", W(PIPX - 20, 0, -6)) end)
			clip(K, S_, "Pip", S_.ev("nobody10") + 0.7, "fp_help", {loop = true})
		end, beats = CAM[10]}, NOON),
	[11] = L({
		setup = function(K) stage(K, {crowd = true, s30 = true, pip = true, crackpip = 1, at = {Sam = at(49, -1.4, -1, 0.08)}, faces = {Sam = "shocked"}}) end,
		run = function(K, S_)
			walk(K, S_, 0.05, "Sam", EDGE, 0.2, 9.5)
		end, beats = CAM[11]}, NOON),
	[12] = L({
		setup = function(K) stage(K, {crowd = true, s30 = true, pip = true, crackpip = 1, at = {Sam = at(EDGE, 0.2, -1), Pip = at(PIPX, 0, 1, -0.4)}, faces = {Sam = "worried", Pip = "scared"}}) end,
		run = function(K, S_)
			cue(K, S_, "Sam", S_.ev("him12") - 0.5, nil, "stare", "lookup")
			clip(K, S_, "Pip", 0.1, "fp_help", {loop = true})
		end, beats = CAM[12]}, NOON),
	[13] = L({
		setup = function(K) stage(K, {crowd = true, s30 = true, at = {Sam = at(EDGE, 0.2, -1), Mom = at(40.4, 1.6, -1, -0.15)}, faces = {Sam = "worried", Mom = "scared"}}) end,
		run = function(K, S_)
			walk(K, S_, 0.02, "Mom", EDGE + 3.2, 0.4, 11)
			cue(K, S_, "Mom", 0.5, nil, nil, "reach")
			fx(S_, S_.ev("grab13") - 0.1, function() K.turn("Sam", W(40, 0, -2.5)); K.face("Sam", "shocked", 0.2) end)
			cue(K, S_, "Mom", S_.ev("yours13"), nil, "scared", "reach")
		end, beats = CAM[13]}, NOON),
	[14] = L({
		setup = function(K) stage(K, {crowd = true, s30 = true, at = {Sam = at(EDGE, 0.2, -1), Juno = at(36.9, 0.5, -0.55, -0.84)}, faces = {Sam = "stare", Juno = "worried"}}) end,
		run = function(K, S_)
			fx(S_, S_.ev("looked14") + 0.5, function() K.turn("Sam", W(37.5, 0, -0.6)) end)
			cue(K, S_, "Juno", S_.ev("juno14") - 0.1, nil, nil, "headdown")
			cue(K, S_, "Sam", S_.ev("juno14") + 0.35, nil, nil, "headdown")
		end, beats = CAM[14]}, NOON),
	[15] = L({   -- memory replay of line 6
		setup = function(K) stage(K, {vig = true}) end, beats = CAM[15]}, MORN),
	[16] = L({
		setup = function(K)
			stage(K, {crowd = true, s30 = true, at = {Sam = at(EDGE, 0.2, 1, -0.2), Leo = at(45.5, -0.8, -1)}, faces = {Sam = "angry", Leo = "shocked"}})
			FP.carry("Leo"); FP.rope({"sled", "Leo"})
		end,
		run = function(K, S_)
			cue(K, S_, "Sam", S_.ev("leo16") - 0.1, "point2", "angry")
			walk(K, S_, 0.1, "Leo", EDGE + 4.8, -0.2, 9)
			cue(K, S_, "Leo", S_.ev("rope16") - 0.2, nil, nil, "reach")
		end, beats = CAM[16]}, NOON),
	[17] = L({
		setup = function(K)
			stage(K, {crowd = true, s30 = true, tags = true, sled = {px(5) - 6.4, 0}, at = {Sam = at(px(5), 0, -1), Leo = HAULL, Mom = HAULM}, faces = {Sam = "grimace", Leo = "worried", Mom = "scared"}, poses = {Sam = "push"}})
			ropeSled(K, px(5) - 6.4)
		end,
		run = function(K, S_)
			walk(K, S_, 0.05, "Sam", px(11), 0, 6.5)
			fx(S_, 0.05, function() FP.push("Sam", S_.dur, 6.4) end)
			local cut = S_.ev("ten17") - 0.05
			fx(S_, cut + 0.02, function()
				K.place("Sam", W(px(20) + 2.6, 0, 0), W(px(20) - 20, 0, 0)); K.noFidget("Sam"); K.pose("Sam", "push", 0)
				FP.sled(px(20) - 3.8, 0); ropeSled(K, px(20) - 3.8)
			end)
			fx(S_, cut + 0.25, function() task.spawn(K.walk, "Sam", W(px(20) - 1.2, 0, 0), 4.5); FP.push("Sam", S_.dur, 6.4) end)
		end, beats = CAM[17]}, NOON),
	[18] = L({
		setup = function(K)
			stage(K, {crowd = true, s30 = true, tags = true, sled = {px(25) - 6.4, 0}, at = {Sam = at(px(25), 0, -1), Leo = HAULL, Mom = HAULM}, faces = {Sam = "grimace", Leo = "worried", Mom = "scared"}})
			ropeSled(K, px(25) - 6.4)
		end,
		run = function(K, S_)
			fx(S_, S_.ev("crack18"), function() FP.crack(1, 0.6) end)
			cue(K, S_, "Sam", S_.ev("crack18") + 0.2, nil, "shocked")
			clip(K, S_, "Sam", S_.ev("groan18") - 0.4, "fp_startle", {hold = true})
		end, beats = CAM[18]}, NOON),
	[19] = L({
		setup = function(K)
			stage(K, {crowd = true, s30 = true, tags = true, crack = 0.4, sled = {SX, 0}, at = {Sam = at(px(29), 0, -1), Leo = HAULL, Mom = HAULM}, faces = {Sam = "grimace", Leo = "worried", Mom = "scared"}})
			ropeSled(K, SX)
		end,
		run = function(K, S_)
			walk(K, S_, S_.ev("thirty19") - 0.55, "Sam", P30, 0, 4)
			cue(K, S_, "Sam", S_.ev("last19"), nil, "worried", "headdown")
		end, beats = CAM[19]}, NOON),
	[20] = L({
		setup = function(K)
			stage(K, {crowd = true, s30 = true, pip = true, tags = true, sled = {SX, 0}, at = {Sam = at(P30, 0, -1), Leo = HAULL, Mom = HAULM, Pip = at(PIPX, 0, 1, -0.4)}, faces = {Sam = "grimace", Leo = "worried", Mom = "scared", Pip = "scared"}})
			ropeSled(K, SX)
		end,
		run = function(K, S_)
			local go = S_.ev("flat20") - 0.3
			fx(S_, go, function()
				local m = K.actor("Sam"); local r = m.HumanoidRootPart
				r.Anchored = true; m:SetAttribute("Float", true)
				K.clip("Sam", "fp_dive", {hold = true, fade = 0.1})
				local goal = r.CFrame + V3(SX + 2 - P30, 0.4, 0)
				game:GetService("TweenService"):Create(r, TweenInfo.new(0.55, Enum.EasingStyle.Quad), {CFrame = goal}):Play()
			end)
			fx(S_, go + 0.62, function()
				K.face("Sam", "scared", 0.2)
				FP.lines("Out", 1)
				FP.ride(SE, 0, nil, math.max(0.7, S_.dur - go - 0.8), {"Sam"}, "out")
			end)
		end, beats = CAM[20]}, NOON),
	[21] = L({
		setup = function(K)
			stage(K, {crowd = true, s30 = true, linesOut = 1, sled = {SE, 0}, keep = {"Sam"}, at = {Leo = HAULL, Mom = HAULM, Pip = at(SE - 6.7, -0.4, 1, -0.45)}, faces = {Sam = "angry", Leo = "worried", Mom = "scared", Pip = "cry"}})
			prone(K, SE, 0, -0.9, "proneGrab"); FP.boots("Sam", true, true); ropeSled(K, SE)
		end,
		run = function(K, S_)
			local cut = S_.ev("by21") - 0.05
			fx(S_, cut + 0.25, function() seat(K, "Pip", SE + 3.8, 0, -1, -0.35) end)
			cue(K, S_, "Sam", cut + 0.05, nil, "angry")
		end, beats = CAM[21]}, NOON),
	[22] = L({
		setup = function(K)
			stage(K, {crowd = true, s30 = true, linesOut = 1, sled = {SE, 0}, keep = {"Sam"}, at = {Leo = HAULL, Mom = HAULM, Pip = at(SE + 3.8, 0)}, faces = {Sam = "grimace", Leo = "grimace", Mom = "scared", Pip = "scared"}})
			prone(K, SE, 0, -1.0); FP.boots("Sam", true, true); seat(K, "Pip", SE + 3.8, 0, 0, -1)
			FP.rope({"sled", "Mom", "Leo"})
		end,
		run = function(K, S_)
			K.clip("Mom", "fp_pull", {loop = true}); K.clip("Leo", "fp_pull", {loop = true, speed = 1.15})
			fx(S_, 0.1, function() FP.ride(-24, 7, nil, S_.dur - 0.15, {"Sam", "Pip"}, "in") end)
			cue(K, S_, "Mom", S_.ev("split22") - 0.9, nil, "shocked")
			fx(S_, S_.ev("split22") - 0.15, function() FP.split(true, 0.8); FP.boots("Sam", true, false) end)
			fx(S_, S_.ev("split22") + 0.2, function() FP.vis(FP.child("FloatBoot"), true) end)
		end, beats = CAM[22]}, NOON),
	[23] = L({
		setup = function(K)
			stage(K, {crowd = true, s30 = true, split = true, floatboot = true, boots = {true, false}, sled = {-8, 7}, keep = {"Sam"}, at = {Leo = HAULL, Mom = HAULM, Pip = at(-4.2, 7)}, faces = {Sam = "grimace", Leo = "grimace", Mom = "scared", Pip = "scared"}})
			prone(K, -8, 7, -1.0); FP.boots("Sam", true, false); seat(K, "Pip", -4.2, 7, 0, -1)
			FP.rope({"sled", "Mom", "Leo"}); FP.lines("Back", 0.55)
		end,
		run = function(K, S_)
			K.clip("Mom", "fp_pull", {loop = true}); K.clip("Leo", "fp_pull", {loop = true, speed = 1.15})
			fx(S_, 0.05, function() FP.ride(23, 7, nil, RIDE23, {"Sam", "Pip"}, "out") end)
			for i = 1, 6 do fx(S_, i * RIDE23 / 6, function() FP.lines("Back", 0.55 + 0.45 * i / 6) end) end
		end, beats = CAM[23]}, NOON),
	[24] = L({
		setup = function(K)
			stage(K, {crowd = true, s30 = true, linesBack = 1, split = true, floatboot = true, boots = {true, false}, sled = {23, 7}, at = {Leo = HAULL, Mom = HAULM, Sam = at(24.6, 7), Pip = at(20.8, 7)}, faces = {Sam = "smirk", Leo = "glee", Mom = "cry", Pip = "glee"}})
			FP.boots("Sam", true, false); seat(K, "Sam", 24.6, 7, 0, -1); seat(K, "Pip", 20.8, 7, 0.35, -0.94)
		end,
		run = function(K, S_) cue(K, S_, "Pip", S_.ev("nothing24") - 0.2, nil, "laugh", "reachL") end, beats = CAM[24]}, NOON),
	[25] = L({
		setup = function(K)
			stage(K, {crowd = true, s30 = true, linesOut = 1, split = true, floatboot = true, boots = {true, false}, at = {Sam = at(EDGE + 1.6, -2.6, -1, -0.3)}, faces = {Sam = "stare"}})
		end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("lay25") - 0.35, nil, "glee") end, beats = CAM[25]}, NOON),
	[26] = L({
		setup = function(K)
			stage(K, {crowd = true, split = true, boots = {true, false}, at = {Mom = at(37, 2.4), Sam = at(33.4, -0.4, 0.2, -1), Pip = at(40.6, -0.8, -0.2, -1)}, faces = {Mom = "cry", Sam = "glee", Pip = "glee"}})
		end,
		run = function(K, S_)
			clip(K, S_, "Mom", S_.ev("hug26") - 0.5, "fp_hug", {hold = true})
			fx(S_, 0.05, function()
				for n, p in pairs({Sam = {35.1, 0.4}, Pip = {38.9, 0.1}}) do   -- into her arms, faces to the camera
					local r = K.actor(n).HumanoidRootPart; r.Anchored = true; K.actor(n):SetAttribute("Float", true)
					local to = W(p[1], 0, p[2]); r.CFrame = CFrame.lookAt(V3(to.X, r.Position.Y, to.Z), V3(to.X, r.Position.Y, to.Z - 20))
				end
			end)
		end, beats = CAM[26]}, NOON),
	---------------------------------------------------------------- next morning
	[27] = L({
		setup = function(K) stage(K, {frontdoor = false, newsam = true, school = true, at = {Sam = at(58, 10.4, -0.35, -0.94)}, faces = {Sam = "worried"}}) end,
		run = function(K, S_)
			fx(S_, 0.25, function() FP.frontDoor(true) end)
			walk(K, S_, 0.45, "Sam", 54.0, 8.2, 5)
		end, beats = CAM[27]}, DAWN),
	[28] = L({
		setup = function(K) stage(K, {frontdoor = true, newsam = true, school = true, at = {Sam = at(53.0, 8.0, -0.25, -0.97)}, faces = {Sam = "worried"}}) end,
		run = function(K, S_)
			cue(K, S_, "Sam", 0.2, nil, nil, "headdown")
			cue(K, S_, "Sam", S_.ev("school28") - 0.3, nil, "glee")
		end, beats = CAM[28]}, DAWN),
	[29] = L({beat = "ending",
		setup = function(K)
			stage(K, {newsam = true, school = true, at = {Sam = at(51.6, 3.0, -0.17, -0.98), Pip = at(47.8, 3.0, -0.18, -0.98)}, faces = {Sam = "glee", Pip = "glee"}})
		end,
		run = function(K, S_)
			local grp = FP.child("Prints", "NewPip"):GetChildren()
			table.sort(grp, function(a, b) return tonumber(a.Name:sub(2)) < tonumber(b.Name:sub(2)) end)
			for i, g in ipairs(grp) do fx(S_, 0.02 + i * 0.07, function() FP.vis(g, true) end) end
			walk(K, S_, WALK29, "Sam", 49.0, -12.5, 5)
			walk(K, S_, WALK29, "Pip", 45.2, -12.5, 5)
		end, beats = CAM[29]}, DAWN),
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
