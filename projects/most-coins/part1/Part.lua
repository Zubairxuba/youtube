-- "Never Hold The Most Coins At Noon" (44 lines, 101 beats). Sets: reused CAL town square + MC (roblox/src/MC.lua). Plan: PLAN.md section 4.
-- Coordinates are square-local (CAL.R / CAL.W). The camera side is -z, so screen-right = -x.
-- Flashback lines 6, 14, 24, 28 get their desaturated grade in assembly.
local V3 = Vector3.new
local RS = game:GetService("ReplicatedStorage")
local CAL = require(RS:WaitForChild("CAL"))
local MC = require(RS:WaitForChild("MC"))
local R, W = CAL.R, CAL.W

local function sunOff()
	local L = game:GetService("Lighting")
	local sky = L:FindFirstChildOfClass("Sky"); if sky then sky.CelestialBodiesShown = false end
	local sr = L:FindFirstChildOfClass("SunRaysEffect"); if sr then sr.Intensity = 0 end
	local at = L:FindFirstChildOfClass("Atmosphere"); if at then at.Glare = 0 end
end
local function hideNames()
	for _, m in ipairs(workspace.Cast:GetChildren()) do local h = m:FindFirstChildOfClass("Humanoid"); if h then h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end end
end
local function P(x, z, lx, lz) return {R(x, z), R(lx or x, lz or (z - 20))} end   -- standing spot, facing the front by default

---------------------------------------------------------------------------------------------------------- the town: 40 people, 401 coins
-- the 37 "everyone else": 20 walkers (Otto stands in for W20), 14 background extras X1..X14, Mrs. Gray and Cole's two girls
local WALK = {"W1", "W2", "W3", "W4", "W5", "W6", "W7", "W8", "W9", "W10", "W11", "W12", "W13", "W14", "W15", "W16", "W17", "W18", "W19", "Otto"}
local OTHERS = table.clone(WALK)
for i = 1, 14 do OTHERS[#OTHERS + 1] = "X" .. i end
for _, n in ipairs({"Frost", "Juno6", "Rosie"}) do OTHERS[#OTHERS + 1] = n end
local P2 = {3,1,4,0,2,3,2,1,4,2, 3,0,2,4,1,2,3,2,1,4, 0,2,3,1,2,4,2,1,3,2, 2,1,3,2,3,1,4}   -- lines 5-21: 80 coins
local P3 = {1,1,2,0,1,1,1,0,2,1, 1,0,1,2,1,1,2,1,0,2, 0,1,2,1,1,2,1,0,1,1, 1,1,2,1,1,1,2}   -- lines 22-34: 40 coins
local P1 = table.clone(P2); P1[4] = 1                                                      -- lines 1-4: W4 still holds the coin she gives Mom (81)
local P10 = table.create(37, 10)
do local function sum(t) local s = 0; for _, v in ipairs(t) do s += v end return s end
	assert(#OTHERS == 37 and sum(P1) == 81 and sum(P2) == 80 and sum(P3) == 40, "coin table broken") end
-- counters: town(phase, {Mom = {300, "red"}, Sam = 1, Baker = 20, W1 = false})   (number = gold, 10 in P10 = green)
local function town(phase, o)
	local t = {}
	if phase then for i, n in ipairs(OTHERS) do t[n] = phase == P10 and {10, "green"} or phase[i] end end
	for n, v in pairs(o or {}) do t[n] = v end
	return t
end
local function tag(n, v) if type(v) == "table" then MC.tag(n, v[1], v[2]) else MC.tag(n, v) end end
local function tagIfOn(n, v) local m = MC.model(n); if m and m.HumanoidRootPart.Position.Y > -20 then tag(n, v) end end   -- not parked offstage

---------------------------------------------------------------------------------------------------------- staging
-- hand props: sack held between both hands in the "carry" pose
local SACK = CFrame.new(-0.8, -0.6, -0.3) * CFrame.Angles(math.rad(-90), 0, 0)
local function sack(K, who) K.drop(who); K.hold(who, "MC_Sack", "RightHand", SACK); K.pose(who, "carry", 0.1) end
-- an arm pose on a beat that is not close-framed, in a line that also has a close beat (Kit's guard would skip the whole line)
local function forcePose(who, pose)
	local m = workspace.Cast[who]
	m:SetAttribute("PoseFade", 0.25); m:SetAttribute("Pose", pose); m:SetAttribute("PoseStamp", (m:GetAttribute("PoseStamp") or 0) + 1)
end
-- closer than the kit's spread rule allows (a hug, two hands on one sack): placed by hand and anchored until the next K.place
local function near(K, name, x, z, lx, lz)
	local pos, look = R(x, z), R(lx, lz)
	K.place(name, pos, look); K.noFidget(name)
	local m = K.actor(name); local r = m.HumanoidRootPart
	local p = V3(pos.X, r.Position.Y, pos.Z)
	r.Anchored = true
	m:PivotTo(CFrame.lookAt(p, V3(look.X, p.Y, look.Z)) * r.CFrame:ToObjectSpace(m:GetPivot()))
end

-- o.at = {name = P(...)}; o.near = {name = {x, z, lookX, lookZ}}; o.faces; o.tags = town(...); o.clock; o.board; o.heap; o.sack = who;
-- o.coin = false (Sam without Dad's coin). Every line is self-contained.
local function stage(K, o)
	sunOff(); hideNames(); MC.setup(); K.clearFX()
	local names = {}
	for n in pairs(o.at or {}) do names[#names + 1] = n end
	for n in pairs(o.near or {}) do names[#names + 1] = n end
	K.only(table.unpack(names))
	for n, p in pairs(o.at or {}) do K.place(n, p[1], p[2]); K.noFidget(n); K.anim(n, "idle", 0) end
	for n, p in pairs(o.near or {}) do near(K, n, p[1], p[2], p[3], p[4]); K.anim(n, "idle", 0) end
	for _, n in ipairs(names) do K.face(n, (o.faces and o.faces[n]) or "neutral", 0) end
	CAL.clock(o.clock or "8:00")
	MC.board(o.board or "new")
	if o.heap then MC.heap(o.heap) end
	for n, v in pairs(o.tags or {}) do if n:match("^X") or table.find(names, n) then tag(n, v) end end
	if o.sack then sack(K, o.sack) end
	if table.find(names, "Sam") and o.coin ~= false then MC.chestCoin("Sam") end
end
local function fx(S_, t, f) S_.at(math.max(0, t), f) end
local function cue(K, S_, who, t, anim, face, pose)
	fx(S_, t, function()
		if anim then K.anim(who, anim, 0.15) end
		if face then K.face(who, face, 0.2) end
		if pose then K.pose(who, pose ~= "none" and pose or nil, 0.25) end
	end)
end
local function walk(K, S_, t, who, x, z, speed) fx(S_, t, function() K.walk(who, R(x, z), speed or 7) end) end
-- a coin from one hand to another; the counters change when it lands
local function pass(S_, t, from, to, after, dur)
	dur = dur or 0.42
	fx(S_, t, function() MC.toss(from, to, {dur = dur, done = function() for n, v in pairs(after or {}) do tag(n, v) end end}) end)
end
-- the walkers at fixed spots, facing `lx, lz`; a few of them stroll a short way so the square never freezes
local WIDE = {{-11, -12}, {-6.5, -13.5}, {-2, -12.5}, {3, -13}, {8, -12}, {12, -9}, {7, -7.5}, {-4.2, -8}, {-10, -7}, {11.5, -3},
	{8, 1.5}, {11.5, 6}, {9.8, 8.8}, {3.5, 11.5}, {-3.5, 12}, {-8, 4}, {-9.5, 13}, {-4.5, 16.5}, {5, 17}, {11, 15}}
local HEROW = {Frost = {4.5, -3}, Baker = {-12.5, -2}, Juno6 = {-13, 2.8}, Rosie = {-8.5, -1.5}}
local function wide(at, lx, lz, skip)
	for i, n in ipairs(WALK) do local q = WIDE[i]; if not (skip and skip(q[1], q[2])) then at[n] = at[n] or P(q[1], q[2], lx, lz) end end
	for n, q in pairs(HEROW) do at[n] = at[n] or P(q[1], q[2], lx, lz) end
	return at
end
local STROLL = {{"W2", -4, -16}, {"W5", 11, -6}, {"W8", -2, -6}, {"W11", 9, -1}, {"W14", -1.5, 10.5}, {"W17", -12, 15}, {"W19", 8, 20}, {"W7", 9.5, -9}}
local function stroll(K, S_, speed) for _, q in ipairs(STROLL) do walk(K, S_, 0.05, q[1], q[2], q[3], speed or 4) end end
-- background walkers on lanes behind the square (they keep close shots alive without ever crossing the lens)
local LANES = {{-12, 15.8, -3, 16}, {12, 18, 3, 17.8}, {-4, 20.2, -13, 20.4}, {4, 15.6, 12.5, 15.4}, {-8.5, 18.2, 1, 19}}
local function back(at, who) for i, n in ipairs(who) do local l = LANES[i]; at[n] = P(l[1], l[2], l[3], l[4]) end return at end
local function backWalk(K, S_, who, speed) for i, n in ipairs(who) do walk(K, S_, 0.05, n, LANES[i][3], LANES[i][4], speed or 3.5) end end
local B = {"W12", "W14", "W15", "W17", "W18"}

---------------------------------------------------------------------------------------------------------- camera helpers (nothing moves unless asked)
local function X(t, extra) for k, v in pairs(extra or {}) do t[k] = v end return t end
local function med(a, yaw, e) return X({frame = "medium", actor = a, angle = yaw or 0}, e) end
local function full(a, yaw, e) return X({frame = "full", actor = a, angle = yaw or 0}, e) end
local function close(a, yaw, e) return X({frame = "close", actor = a, angle = yaw or 0}, e) end
local function react(a, yaw, e) return X({frame = "close", actor = a, angle = yaw or 0, react = true}, e) end
local function two(a, b, e) return X({frame = "medium", actors = {a, b}, side = V3(0, 0, -1)}, e) end
local function grp(list, e) return X({frame = "medium", actors = list, side = V3(0, 0, -1)}, e) end
local function ins(focus, fx_, fy, fz, e) return X({frame = "insert", focus = focus, from = V3(fx_, fy, fz)}, e) end
local function keys(a, la, fov, b, lb) return {{0, W(table.unpack(a)), W(table.unpack(la)), fov}, {1, W(table.unpack(b or a)), W(table.unpack(lb or la)), fov}} end
local function lin(k) k.linear = true return k end
local function L(t, e) for k, v in pairs(e or {}) do t[k] = v end return t end
local DAY = {look = "mc_day"}
-- locked framings reused for match cuts (6: walker -> shoes, 24: sisters -> shoes, 28: Dad and Mom -> shoes)
local function lock6() return keys({8.5, 5.4, -12.6}, {8.5, 3.6, -3}, 50) end
local function lock24() return keys({8.95, 5.8, -15}, {8.95, 3.8, -2.5}, 62) end
local function lock28() return keys({4.1, 5.6, -15.8}, {4.1, 3.8, -3}, 55) end
local function wideA() return keys({0, 21, -34}, {0, 2.5, 1}, 55) end
local function wideB() return keys({13, 18, -29}, {0, 2.5, 0}, 55) end

--<TIMING>
local CUE = {
}
local TALK = {
	[3] = {{"Mom", 2.62, 0.32, "mc3_1"}, {"Mom", 3.38, 0.42, "mc3_2"}},
	[16] = {{"Sam", 1.14, 0.85, "mc16_1"}},
	[17] = {{"Frost", 1.91, 1.00, "mc17_1"}},
	[19] = {{"Baker", 1.17, 1.34, "mc19_1"}, {"Baker", 2.91, 0.61, "mc19_2"}},
	[21] = {{"Sam", 0.23, 1.00, "mc21_1"}, {"Mom", 2.15, 1.06, "mc21_2"}},
	[25] = {{"Sam", 2.02, 0.79, "mc25_1"}},
	[26] = {{"Mom", 3.04, 0.64, "mc26_1"}},
	[27] = {{"Mom", 0.17, 0.89, "mc27_1"}, {"Mom", 1.73, 1.04, "mc27_2"}},
	[30] = {{"Sam", 1.21, 1.53, "mc30_1"}},
	[31] = {{"Baker", 1.07, 1.61, "mc31_1"}},
	[32] = {{"Sam", 0.35, 1.19, "mc32_1"}, {"Sam", 2.03, 1.63, "mc32_2"}},
	[33] = {{"Baker", 0.21, 0.90, "mc33_1"}, {"Sam", 1.11, 1.95, "mc33_2"}},
	[39] = {{"Mom", 0.88, 0.54, "mc39_1"}},
	[40] = {{"Sam", 1.43, 0.25, "mc40_1"}},
	[44] = {{"Mom", 2.84, 1.14, "mc44_1"}},
}
--</TIMING>

-- one camera per beat; force.json cuts each line into exactly #CAM[line] beats (gen_force.py, which also holds the word cuts)
local CAM = {
	[1] = {lin(keys({1.5, 4.8, -17}, {0.8, 5.9, 3}, 62, {0.5, 4.8, -13.5}, {0.2, 6.1, 3.5})), keys({-2.6, 2.4, -13}, {-9.4, 6.6, -1}, 54)},
	[2] = {keys({26.5, 5.0, 24.5}, {20.6, 3.8, 28.7}, 46), ins("FM_MC_Heap", 0.1, 0.45, -1, {dist = 0.75}), keys({25.9, 2.6, 33.2}, {19.8, 3.2, 20}, 62)},
	[3] = {med("Mom", -12, {top = 4.8}), ins("FM_MC_Feet", 0.1, 0.75, -1), keys({27.5, 6.2, 22.5}, {23.4, 4.4, 31.4}, 52)},
	[4] = {keys({18.8, 6.4, 22.6}, {22.1, 5.2, 31.8}, 40), keys({26.9, 6.8, 23.4}, {22.1, 5.8, 31.8}, 48)},
	[5] = {ins("FM_CAL_Clock", -0.12, 0.05, -1), med("Sam", -35, {height = "low"})},
	[6] = {lock6(), lock6()},
	[7] = {med("Sam", 40, {top = 1}), ins("FM_MC_Board", 0.12, 0.08, -1)},
	[8] = {keys({-12.0, 8.5, -0.8}, {-12.5, 4.2, 8.4}, 60), wideA(), med("Mom", -30, {top = 3.3})},
	[9] = {ins("FM_MC_Porch", 0.2, 0.2, -1), two("W5", "W6", {top = 3, dist = 0.8})},
	[10] = {two("W2", "W3", {top = 3}), med("W5", 45, {height = "low"}), wideB()},
	[11] = {med("Otto", 45), ins("FM_MC_Basin", -0.25, 0.65, -1)},
	[12] = {med("Otto", 20, {dist = 0.85}), keys({-1.2, 8.0, -4.6}, {-0.6, 1.4, 2.6}, 42)},
	[13] = {med("Sam", 22, {top = 3}), ins("FM_MC_SamCoin", 0, 0, -1, {fov = 35}), ins("FM_MC_Shoes", 0.15, 0.85, -1)},
	[14] = {ins("FM_CAL_Clock", 0.15, 0.05, -1), keys({-4.7, 4.6, -12}, {3.9, 3.2, -3.55}, 64), med("Mom", 35)},
	[15] = {med("Mom", 20, {height = "low", top = 3.3}), keys({1, 13, -26}, {0, 2.5, -3}, 55)},
	[16] = {keys({-12, 5.4, 13}, {-12.4, 3.2, 25}, 54, {-18, 5.4, 13}, {-18.4, 3.2, 25.4}), keys({-27.4, 6.4, 30.8}, {-17.5, 4.4, 22.2}, 50)},
	[17] = {med("Frost", 0, {angle = "ots"}), close("Frost", -18), ins("FM_MC_DoorB", -0.35, 0.1, -1)},
	[18] = {keys({-38, 10, -15}, {-38, 4.5, 34}, 58), keys({48.6, 13, 10}, {48, 3, 29}, 48)},
	[19] = {med("Baker", 40, {height = "low", top = 3.3}), med("Mom", 0, {angle = "ots", top = 3.3})},
	[20] = {two("Baker", "Mom", {top = 3.3}), ins("FM_MC_Tag_Mom", 0.1, 0.05, -1)},
	[21] = {med("Sam", -45), med("Mom", 40, {top = 3.3}), grp({"Juno6", "Baker", "Rosie"})},
	[22] = {ins("FM_CAL_Clock", -0.2, 0.05, -1), med("Mom", -15, {height = "low", top = 3.3})},
	[23] = {two("Mom", "Sam", {top = 3.3}), keys({-0.3, 4.6, -14}, {-0.3, 3.2, -5.1}, 66)},
	[24] = {lock24(), lock24()},
	[25] = {ins("FM_CAL_Clock", 0.1, 0.05, -1), med("Sam", -35, {height = "low"})},
	[26] = {two("Mom", "Sam", {dist = 0.9}), keys({3.6, 5.2, -9.4}, {-1.9, 4.5, -5.05}, 36)},
	[27] = {keys({3.6, 5.6, -10.8}, {-1.9, 4.2, -5.05}, 40), keys({-3.2, 5.2, -9.8}, {1.1, 4.6, -5.3}, 50)},
	[28] = {lock28(), react("Mom", 55), lock28()},
	[29] = {med("Sam", -35, {height = "high", dist = 1.25, top = 4}), keys({0.9, 5.6, -3}, {-0.4, 1.8, 3.4}, 46)},
	[30] = {keys({2.8, 2.4, -10.2}, {0, 7.6, 3}, 60), keys({13, 17, -27}, {0, 3, 2}, 55)},
	[31] = {med("Baker", 40), grp({"W5", "W8", "W6"})},
	[32] = {med("Sam", 15, {height = "low", top = 3}), wideA()},
	[33] = {keys({-9.0, 5.0, -14.5}, {-9.0, 3.6, -3.6}, 50), keys({4.0, 9.4, 0.4}, {-8.2, 2.4, -3.2}, 46)},
	[34] = {med("Baker", 20, {dist = 0.8}), ins("FM_CAL_Clock", -0.1, 0.05, -1), ins("Held_Baker", 0.9, 0.35, -0.5, {span = 2.4, fov = 40})},
	[35] = {med("Frost", 84), keys({0, 16, -24}, {0, 2.5, 0}, 55), wideB()},
	[36] = {ins("FM_MC_Tag_Mom", 0, 0, -1), med("Mom", 15, {top = 3.3})},
	[37] = {keys({-3, 20, -32}, {-2, 2.5, 1}, 55), ins("FM_CAL_Clock", 0, 0.05, -1)},
	[38] = {med("Sam", -28, {top = 3.5}), react("Sam", -18), ins("FM_MC_SamCoin", 0, 0, -1, {fov = 35})},
	[39] = {two("Sam", "Mom", {top = 3.5}), close("Sam", -38)},
	[40] = {close("Sam", 52), keys({-0.5, 10, -5.5}, {-4.5, 3.8, 3}, 48)},
	[41] = {ins("FM_MC_Coin", 0, 1, -0.55)},
	[42] = {ins("FM_CAL_Clock", 0, 0.05, -1), keys({-9, 19, -33}, {0, 2.5, 1}, 55)},
	[43] = {med("Mom", 70, {top = 3.3}), ins("FM_MC_Coin", 0.15, 1, -0.75), keys({-15, 10, -17}, {-5.4, 3, 1.4}, 48)},
	[44] = {two("Sam", "Mom"), keys({-6.6, 4.5, -9.6}, {-6.6, 3.9, -2.8}, 36), keys({-9.4, 4.4, -12.5}, {-4.8, 7.2, 6}, 55)},
}
-- END CAM

local SPEC = {SET_KEEP = {"Street", "CAL", "MC"}, CLIENT = function() MC.client() end}
local function line(n, setup, run) SPEC[n] = L({setup = setup, run = run, beats = CAM[n]}, DAY) end

---------------------------------------------------------------------------------------------------------- 1: the rule, happening (frame 1)
-- W1 / W2 walk slowly at the pushing lens (keep them 7+ studs away: DirectorCam hides walkers inside 6, and faces must stay in 9:16); W5 / W6 throw coins; the MOST tag jumps
line(1, function(K, S_)
	local at = back({W1 = P(2.4, -4.1, 1.2, -11), W2 = P(-1.35, -4.1, -1.05, -11),
		W8 = P(7.4, 0.4, 2.3, -1), W9 = P(-12, -2.5, -7.8, -4), W11 = P(-7.6, -3, -12, -2.5), W3 = P(9.5, 7, 0, 2), W13 = P(-7.2, 8.4, 0, 2)}, B)
	-- the two throwers are hand-placed: the kit's spread rule would shove them behind the foreground walkers
	stage(K, {at = at, near = {W5 = {2.1, -1.8, -2, -3}, W6 = {-1.9, -1.8, 2.1, -3}}, clock = "11:50", board = "old", faces = {W1 = "scared", W2 = "shocked", W5 = "worried", W6 = "grimace", W9 = "angry", W11 = "scared"},
		tags = town(P1, {W1 = false, W2 = false, W5 = {8, "red"}, W6 = 7, W8 = 3, W9 = {6, "red"}, W11 = 5})})
	K.pose("W5", "reach", 0.1); K.pose("W6", "reach", 0.1)
	S_.at(-0.85, function() K.walk("W1", R(1.2, -11), 0.75); K.walk("W2", R(-1.05, -11), 0.75) end)   -- already mid-stride on frame 1
end, function(K, S_)
	backWalk(K, S_, B)
	pass(S_, 0.1, "W5", "W6", {W5 = 7, W6 = {8, "red"}}, 0.45)          -- jump 1
	pass(S_, 0.9, "W6", "W5", {W6 = 7, W5 = {8, "red"}}, 0.45)          -- jump 2
	cue(K, S_, "W5", 0.75, nil, "shocked", nil); cue(K, S_, "W6", 0.62, nil, "shocked", nil)
	local b2 = S_.beat(2)
	K.pose("W9", "reach", 0.1); K.pose("W11", "reach", 0.1)
	pass(S_, b2 + 0.1, "W9", "W11", {W9 = 5, W11 = {6, "red"}})
	pass(S_, b2 + 0.75, "W11", "W9", {W11 = 5, W9 = {6, "red"}})
	cue(K, S_, "W11", b2 + 0.55, nil, "angry", "shove")
end)

---------------------------------------------------------------------------------------------------------- 2-5: the porch
line(2, function(K)
	stage(K, {at = {W7 = P(20.2, 28.5, 22.6, 29.9), W3 = P(18.4, 24.2, 12, 8), W13 = P(14.4, 22.6, 12, 6), W15 = P(20.6, 20, 8, 8)},
		heap = "step", clock = "5:30", board = "old", sack = "W7", tags = town(P1, {})})
end, function(K, S_)
	for i = 0, 6 do pass(S_, 0.1 + i * 0.16, "W7", W(22.5, 1.2, 29.9), nil, 0.4) end
	cue(K, S_, "W7", 0.15, nil, nil, "shove")
	local b3 = S_.beat(3)
	walk(K, S_, b3 - 0.4, "W3", 12, 9, 12); walk(K, S_, b3 - 0.3, "W13", 13, 8, 12); walk(K, S_, b3 - 0.2, "W15", 9, 10, 12)
end)
local function porch(K, o)
	o.board = "old"; o.clock = o.clock or "7:00"
	stage(K, o)
end
line(3, function(K)
	porch(K, {at = {Mom = P(22, 32.4), Sam = P(25.2, 29.7, 22, 32)}, heap = "step", faces = {Mom = "neutral", Sam = "worried"}, tags = town(P1, {})})
end, function(K, S_)
	fx(S_, math.max(0, S_.ev("door3") - 0.25), function() MC.door("C", MC.OPEN, 0.4); K.face("Mom", "shocked", 0.05) end)
	fx(S_, S_.ev("pour3") - 0.3, function() MC.pour(0.9) end)
	fx(S_, S_.ev("pour3") - 0.45, function() tag("Mom", {299, "red"}) end)   -- jumps while she is still on screen
	local b3 = S_.beat(3)
	walk(K, S_, b3, "Mom", 22.7, 31.5, 5)
	cue(K, S_, "Mom", b3 + 0.2, nil, "scared", "shove")
	walk(K, S_, b3 + 0.35, "Sam", 26.1, 29.2, 5); cue(K, S_, "Sam", b3 + 0.1, nil, "scared", nil)
end)
local function gate(extra)
	local at = {Mom = P(22, 31.9), W4 = P(22.4, 27.7, 22, 32), W10 = P(18, 23.8, 22, 32), W16 = P(27, 23.4, 22, 32)}
	for n, p in pairs(extra or {}) do at[n] = p end
	return at
end
line(4, function(K)
	porch(K, {at = gate(), heap = "feet", faces = {Mom = "awkward", W4 = "glee", W10 = "smirk", W16 = "suspicious"}, tags = town(P1, {Mom = {299, "red"}})}); MC.tag("W4")
	MC.door("C", MC.OPEN, 0)
end, function(K, S_)
	cue(K, S_, "Mom", 0.35, nil, nil, "headdown"); cue(K, S_, "Mom", 0.65, nil, nil, "none")   -- a nod: she never says no
	cue(K, S_, "Mom", 0.9, nil, nil, "headdown"); cue(K, S_, "Mom", 1.15, nil, nil, "none")
	fx(S_, 0.05, function() K.anim("W10", "point", 0.15); K.anim("W16", "point", 0.15) end)
	local land = S_.ev("coin4")
	fx(S_, math.max(S_.beat(2), land - 0.9), function() forcePose("W4", "holdup"); forcePose("Mom", "reach") end)
	fx(S_, S_.beat(2) - 0.04, function() MC.tag("W4") end)   -- over her shoulder: her counter would sit on the lens
	pass(S_, math.max(S_.beat(2) + 0.1, land - 0.5), "W4", "Mom", {Mom = {300, "red"}}, 0.5)
end)
line(5, function(K)
	porch(K, {at = {Sam = P(23.6, 29.2, 8, 22)}, heap = "feet", clock = "7:00", faces = {Sam = "worried"}, tags = town(P2, {})})
	MC.door("C", MC.OPEN, 0)
end, function(K, S_)
	CAL.clock("12:00", math.max(0.6, S_.ev("clock5")))
	local b2 = S_.beat(2)
	cue(K, S_, "Sam", b2 + 0.05, nil, "scared", "lookup")
end)

---------------------------------------------------------------------------------------------------------- 6-13: the rules of the town
line(6, function(K)
	stage(K, {at = {W9 = P(8.5, -3)}, clock = "12:00", board = "old", faces = {W9 = "scared"}, tags = {W9 = {212, "red"}}})
end, function(K, S_)
	cue(K, S_, "W9", 0.35, "cower", "scared", nil)
	fx(S_, S_.beat(2) - 0.03, function() K.offstage("W9"); MC.tag("W9"); MC.shoes(1, 8.5, -3) end)
end)
line(7, function(K)
	local at = back({Sam = P(-16.2, 5.2, -4, 4.6)}, B)
	stage(K, {at = at, board = "old", faces = {Sam = "worried"}, tags = town(P2, {})})
end, function(K, S_)
	backWalk(K, S_, B)
	walk(K, S_, 0.02, "Sam", -6.6, 3.2, 5.5)
	fx(S_, S_.beat(2) + 0.15, function() MC.board("struck") end)
end)
line(8, function(K)
	local at = wide({Sam = P(-6.6, -4.4, 0, -20), Mom = P(13, -3.2, 5.6, -3.8)}, 0, -30, function(x, z) return x < -6 and z > -2 and z < 10 end)
	at.W10 = P(11.5, 3.2, 0, -30)
	stage(K, {at = at, board = "new", sack = "Mom", faces = {Mom = "worried", Sam = "worried", W3 = "worried", W6 = "suspicious", W13 = "uhoh"},
		tags = town(P2, {Mom = {300, "red"}, Sam = 1, Baker = 20})})
end, function(K, S_)
	fx(S_, S_.ev("coins8") - 0.1, function() MC.board("new") end)
	local b2, b3 = S_.beat(2), S_.beat(3)
	fx(S_, b2 - 0.1, function() for _, q in ipairs(STROLL) do K.walk(q[1], R(q[2], q[3]), 4) end end)
	walk(K, S_, b3 - 0.5, "Mom", 5.6, -3.8, 4.5)
end)
line(9, function(K)
	stage(K, {at = back({Mom = P(22, 31.9), W5 = P(-0.4, -6.5, -5, -6.5), W6 = P(-4.8, -6.5, -0.4, -6.5)}, B), heap = "feet",
		faces = {Mom = "awkward", W5 = "glee", W6 = "worried"}, tags = town(P2, {Mom = {300, "red"}})})
	MC.door("C", MC.OPEN, 0)
end, function(K, S_)
	backWalk(K, S_, B)
	local t = math.max(S_.beat(2) + 0.1, S_.ev("take9") - 0.45)
	cue(K, S_, "W5", S_.beat(2), nil, nil, "reach"); cue(K, S_, "W6", t - 0.2, nil, nil, "holdup")
	pass(S_, t, "W6", "W5", {W6 = P2[6] - 1, W5 = P2[5] + 1}, 0.45)
	cue(K, S_, "W5", t + 0.45, nil, "laugh", nil)
end)
line(10, function(K)
	local at = wide({W2 = P(11.2, -7, 0, -7), W3 = P(6.8, -7.2, -4, -7.2), W5 = P(-8.6, -2.2, -4, -2.6), W6 = P(-3.9, -2.7, -8.6, -2.2)}, 0, -2,
		function(_, z) return z < 3 end)
	at.W1 = P(14, -12.5, 4, -13); at.W4 = P(-13.5, -12.5, -4, -12.5); at.W7 = P(13.5, -2.5, 6, -1); at.W8 = P(-14, -6, -7, -9)
	stage(K, {at = at, faces = {W2 = "grimace", W3 = "scared", W5 = "cry", W6 = "angry", W9 = "worried", W11 = "angry"}, tags = town(P2, {})})
end, function(K, S_)
	walk(K, S_, 0.02, "W2", -1.4, -7, 10); walk(K, S_, 0.02, "W3", -5.4, -7.8, 10)
	fx(S_, 0, function() K.pose("W5", "kneel", 0.1) end)
	local b2, b3 = S_.beat(2), S_.beat(3)
	cue(K, S_, "W6", b2 + 0.15, "disagree", nil, nil)
	pass(S_, b2 + 0.2, "W5", "W6", nil, 0.5); pass(S_, b2 + 0.75, "W6", "W5", nil, 0.45)
	fx(S_, b3 - 0.4, function()
		K.pose("W5", nil, 0.15)
		for _, q in ipairs({{"W1", 3, -13}, {"W4", -4, -12}, {"W7", 5, -1}, {"W8", -6, -9}, {"W5", -11, -8}, {"W14", -1.5, 10.5}, {"W17", -12, 15}, {"W19", 8, 20}, {"Frost", 9.5, -8}}) do K.walk(q[1], R(q[2], q[3]), 9) end
	end)
	for i, q in ipairs({{"W12", "W13"}, {"W15", "W14"}, {"W16", "W17"}, {"W19", "Otto"}, {"W7", "W1"}, {"W4", "W8"}}) do pass(S_, b3 + (i - 1) * 0.14, q[1], q[2], nil, 0.6) end
end)
line(11, function(K)
	stage(K, {at = back({Otto = P(-5.6, 0.2, 0, 3.4)}, B), faces = {Otto = "smirk"}, tags = town(P2, {})})
	K.hold("Otto", "MC_Coin", "RightHand")
end, function(K, S_)
	backWalk(K, S_, B)
	local splash = S_.ev("splash11")
	cue(K, S_, "Otto", math.max(0, splash - 0.75), nil, nil, "holdup")
	fx(S_, math.max(0.05, splash - 0.45), function() K.drop("Otto"); K.pose("Otto", "reach", 0.1); MC.toss("Otto", W(MC.COIN.X, MC.WATER_Y, MC.COIN.Z), {dur = 0.45, arc = 1.8}) end)
	fx(S_, splash, function() MC.splash() end)
	local spit = math.max(splash + 0.3, S_.ev("spit11"))
	fx(S_, spit, function()
		MC.splash()
		MC.toss(W(MC.COIN.X, MC.WATER_Y, MC.COIN.Z), "Otto", {dur = 0.4, arc = 2.2, done = function() K.hold("Otto", "MC_Coin", "RightHand"); K.pose("Otto", "flinch", 0.08); K.face("Otto", "shocked", 0) end})
	end)
end)
line(12, function(K)
	stage(K, {at = back({Otto = P(-5.6, 0.2, -1, -6)}, B), faces = {Otto = "suspicious"}, tags = town(P2, {Otto = false})})
	K.hold("Otto", "MC_Coin", "RightHand"); K.pose("Otto", "holdup", 0)
end, function(K, S_)
	cue(K, S_, "Otto", 0.05, nil, nil, "headdown")
	cue(K, S_, "Otto", math.max(0.7, S_.beat(2) * 0.55), "shrug", "angry", "none")
	fx(S_, S_.beat(2) - 0.15, function() MC.splash() end); fx(S_, S_.beat(2) + 0.55, function() MC.splash() end)
end)
line(13, function(K)
	local at = back({Sam = P(-12.2, 2.4)}, B)
	stage(K, {at = at, faces = {Sam = "sad"}, tags = town(P2, {Sam = 1})})
	MC.shoes(1, -18.4, 7.6)
end, function(K, S_)
	backWalk(K, S_, B)
	cue(K, S_, "Sam", math.max(0.1, S_.ev("love13") - 0.5), nil, nil, "sleeves")
	cue(K, S_, "Sam", S_.ev("love13") + 0.2, nil, "awkward", nil)
end)

---------------------------------------------------------------------------------------------------------- 14: flashback, 11:59 (no counters)
line(14, function(K)
	stage(K, {at = {Mom = P(2.4, -2.0, 5.6, -5.6), Dad = P(8.4, -7.6, 2.4, -2.0)}, sack = "Mom", clock = "11:59", board = "old", faces = {Mom = "worried", Dad = "grimace"}})
end, function(K, S_)
	local grab = math.max(S_.beat(2) + 0.15, S_.ev("grab14") - 0.1)
	walk(K, S_, S_.beat(2) - 0.25, "Dad", 5.4, -5.1, 4)
	cue(K, S_, "Dad", grab - 0.45, nil, nil, "reach")
	fx(S_, grab, function() K.drop("Mom"); sack(K, "Dad"); K.pose("Dad", "pull", 0.1); K.face("Mom", "shocked", 0) end)
	cue(K, S_, "Mom", grab + 0.05, nil, nil, "none")
	local b3 = S_.beat(3)
	fx(S_, math.max(grab + 0.45, b3 - 0.25), function() K.pose("Dad", "carry", 0.1); K.walk("Dad", R(13, -4), 12) end)
	fx(S_, b3 - 0.1, function() K.walk("Mom", R(3.8, -2.4), 6) end)
	cue(K, S_, "Mom", b3 + 0.2, nil, "scared", "reach")
end)

---------------------------------------------------------------------------------------------------------- 15-18: nobody takes ten
line(15, function(K)
	local at = {Mom = P(0, -5), W5 = P(-6.4, -5, 0, -5), W6 = P(6.4, -5.2, 0, -5), W8 = P(-6.2, -0.6, 0, -5), W9 = P(6.2, -0.6, 0, -5),
		W2 = P(-9.6, -9.5, 0, -5), W3 = P(9.6, -9.5, 0, -5), Frost = P(-10.5, 3.5, 0, -5), W11 = P(10, 4, 0, -5)}
	stage(K, {at = back(at, B), sack = "Mom", clock = "9:00", faces = {Mom = "worried", W5 = "scared", W6 = "suspicious", W8 = "uhoh", W9 = "worried"},
		tags = town(P2, {Mom = {300, "red"}})})
end, function(K, S_)
	backWalk(K, S_, B)
	cue(K, S_, "Mom", 0.4, nil, "sad", nil)
	local b2 = S_.beat(2) - 0.15
	for _, q in ipairs({{"W5", -10.5, -4.4}, {"W6", 10.5, -4.4}, {"W8", -9.6, 1.8}, {"W9", 9.6, 2}, {"W2", -13.5, -12}, {"W3", 13, -12}}) do walk(K, S_, b2, q[1], q[2], q[3], 4) end
end)
line(16, function(K)
	stage(K, {at = {Sam = P(-9.5, 24.8, -24, 25.2), Mom = P(-8.2, 8.4, -30, 30), W8 = P(2.5, -3.5, -7, 8), W9 = P(2.5, 19, -20, 24)}, sack = "Mom", clock = "9:00",
		faces = {Sam = "scared", Mom = "worried"}, tags = town(P2, {Mom = {300, "red"}, Sam = 1})})
end, function(K, S_)
	walk(K, S_, 0, "Sam", -22.4, 26.4, 9)
	local b2 = S_.beat(2)
	fx(S_, b2 - 0.1, function() K.stopWalk(K.actor("Sam")); K.turn("Sam", R(-14, 18)); MC.tag("Sam") end)   -- his "1" would cover her counter
	cue(K, S_, "Sam", b2 + 0.05, "point", "cry", nil)
end)
local function grayDoor(K, o)
	o.at.Mom = P(-7, 8, -26, 30); o.sack = "Mom"; o.clock = "10:00"; o.tags = town(P2, {Mom = {300, "red"}, Sam = 1, Frost = false})
	stage(K, o)
end
line(17, function(K)
	grayDoor(K, {at = {Frost = P(-26, 32.5, -26.4, 20), Sam = P(-23.9, 27.5, -26, 32.5)}, faces = {Frost = "sad", Sam = "worried"}})
	MC.door("B", MC.OPEN, 0)
end, function(K, S_)
	cue(K, S_, "Frost", 0.25, nil, nil, "shakeR")                       -- she looks past him, at Mom
	cue(K, S_, "Frost", S_.beat(1) + 1.0, nil, nil, "none")             -- then at Sam
	local b2, b3 = S_.beat(2), S_.beat(3)
	for i = 0, 3 do cue(K, S_, "Frost", b2 + 0.1 + i * 0.28, nil, nil, i % 2 == 0 and "shakeL" or "shakeR") end
	cue(K, S_, "Sam", b2, nil, "cry", nil)
	fx(S_, b3 - 0.04, function() K.offstage("Frost") end)                -- at the cut: she has stepped inside
	fx(S_, math.max(b3 + 0.02, S_.ev("slam17") - 0.28), function() MC.door("B", MC.SHUT, 0.28) end)
end)
line(18, function(K)
	stage(K, {at = {Sam = P(48, 26)}, clock = "10:00", faces = {Sam = "sad"}, tags = town(nil, {Sam = 1})})
	MC.door("A", MC.OPEN, 0); MC.door("B", MC.OPEN, 0); MC.door("D", MC.OPEN, 0)
end, function(K, S_)
	fx(S_, 0.15, function() MC.door("B", MC.SHUT, 0.22) end)
	fx(S_, 0.6, function() MC.door("A", MC.SHUT, 0.22) end)
	local b2 = S_.beat(2)
	fx(S_, math.max(b2 + 0.1, S_.ev("lock18") - 0.22), function() MC.door("D", MC.SHUT, 0.22) end)
	cue(K, S_, "Sam", b2 + 0.35, nil, "cry", "headdown")
end)

---------------------------------------------------------------------------------------------------------- 19-23: Mr. Cole, then everyone
local function littleGirls(K) K.shrink("Juno6", 0.72, 0); K.shrink("Rosie", 0.72, 0) end
local function byClock(K, o)
	local at = {Baker = P(-9.2, -3.1, -4.6, -4), Mom = P(-4.6, -4, -9.2, -3.1)}
	for n, p in pairs(o.at or {}) do at[n] = p end
	o.at = back(at, B); o.sack = "Mom"; o.clock = o.clock or "10:00"
	stage(K, o)
	littleGirls(K)
end
line(19, function(K)
	byClock(K, {faces = {Baker = "smirk", Mom = "worried"}, tags = town(P2, {Mom = {300, "red"}, Baker = 20})})
	K.pose("Baker", "sleeves", 0)
end, function(K, S_)
	backWalk(K, S_, B)
	cue(K, S_, "Baker", S_.beat(2) - 0.3, nil, nil, "shakeL"); cue(K, S_, "Baker", S_.beat(2) + 0.5, nil, nil, "sleeves")
	cue(K, S_, "Mom", S_.beat(2) + 0.4, nil, "sad", nil)
end)
line(20, function(K)
	byClock(K, {faces = {Baker = "neutral", Mom = "awkward"}, tags = town(P2, {Mom = {300, "red"}, Baker = 20})})
end, function(K, S_)
	backWalk(K, S_, B)
	local land = S_.ev("coins19")
	local t0 = math.max(0.25, land - 1.15)
	cue(K, S_, "Baker", t0 - 0.2, nil, nil, "reach")
	for i = 0, 7 do
		pass(S_, t0 + i * 0.1, "Baker", "Mom", i == 7 and {Baker = 0} or {Baker = 18 - i * 2, Mom = {302 + i * 2, "red"}}, 0.45)
	end
	fx(S_, math.max(S_.beat(2) + 0.15, land), function() tag("Mom", {320, "red"}) end)   -- turns 320 on the insert
	cue(K, S_, "Mom", t0 + 0.5, nil, "sad", nil)
end)
line(21, function(K)
	byClock(K, {at = {Sam = P(0.8, -4.8, -4.6, -5), Baker = P(-9.2, -3.1, -4.6, -4), Mom = P(-4.6, -4, 0.8, -5.8)}, faces = {Sam = "angry", Mom = "awkward", Baker = "sad"},
		tags = town(P2, {Mom = {320, "red"}, Baker = 0, Sam = 1})})
	near(K, "Juno6", -7.8, -4.5, -9.2, -3.1); near(K, "Rosie", -10.9, -4.3, -9.2, -3.1)
	littleGirls(K); MC.tag("Juno6"); MC.tag("Rosie")
end, function(K, S_)
	backWalk(K, S_, B)
	cue(K, S_, "Sam", 0.05, "ss_talk", "angry", nil)
	local b2, b3 = S_.beat(2), S_.beat(3)
	cue(K, S_, "Mom", b2 + 0.1, "shrug", "sad", "none")
	fx(S_, b2, function() K.drop("Mom"); MC.wear("Mom", "MC_Sack", "LowerTorso", CFrame.new(0, -0.5, -1.2), "Held_Mom") end)   -- the sack hangs while she shrugs
	fx(S_, b3 - 0.3, function() K.clip("Juno6", "fp_hug", {hold = true}); K.clip("Rosie", "fp_hug", {hold = true}); K.face("Juno6", "sad", 0); K.face("Rosie", "sad", 0) end)
end)
-- keep the two girls on the extra-people list (stage only tags listed actors)
local function pair(K, o)
	local at = {Mom = P(-2.1, -5, 1.4, -5.8)}
	for n, p in pairs(o.at or {}) do at[n] = p end
	o.at = at
	o.near = {Sam = {1.5, -5.3, -2.1, -5.4}}
	stage(K, o)
end
line(22, function(K)
	local at = back({Mom = P(-2, -5), W5 = P(-8, -3.6, -2, -5), W6 = P(4.2, -3.8, -2, -5), W8 = P(-6.8, -0.2, -2, -5), W9 = P(5.2, -1, -2, -5),
		W11 = P(-9.8, -9, -2, -5), W2 = P(6.4, -9, -2, -5)}, B)
	stage(K, {at = at, sack = "Mom", clock = "10:45", faces = {Mom = "sad", W5 = "glee", W6 = "smirk", W8 = "neutral", W9 = "glee"}, tags = town(P2, {Mom = {320, "red"}})})
end, function(K, S_)
	backWalk(K, S_, B)
	CAL.clock("11:00", 0.35)
	local b2 = S_.beat(2)
	local from = {"W5", "W6", "W8", "W9", "W11", "W2", "W5", "W6"}
	local span = math.max(1.2, S_.dur - b2 - 0.55)
	for i, n in ipairs(from) do
		local t = b2 - 0.15 + (i - 1) * span / #from
		cue(K, S_, n, t - 0.15, nil, nil, "reach")
		pass(S_, t, n, "Mom", {Mom = {320 + i * 5, "red"}}, 0.5)
	end
	-- everyone else empties into her bag: 80 -> 40
	for i, n in ipairs(OTHERS) do fx(S_, b2 + (i % 8) * span / 8, function() tagIfOn(n, P3[i]) end) end
end)
line(23, function(K)
	pair(K, {sack = "Mom", clock = "11:00", faces = {Mom = "sad", Sam = "worried"}, tags = town(P3, {Mom = {360, "red"}, Sam = 1}), at = back({}, B)})
end, function(K, S_)
	backWalk(K, S_, B)
	cue(K, S_, "Sam", 0.2, nil, "grimace", "reach")
	local t = math.max(0.8, S_.ev("tie23") - 0.9)
	cue(K, S_, "Mom", t, "disagree", "scared", "pull")
end)

---------------------------------------------------------------------------------------------------------- 24: flashback, the sisters
line(24, function(K)
	stage(K, {at = {Dottie = P(11, -2.5), Ava = P(6.9, -2.5)}, clock = "11:59", board = "old", faces = {Dottie = "scared", Ava = "scared"},
		tags = {Dottie = {90, "red"}, Ava = {90, "red"}}})
end, function(K, S_)
	local b2 = S_.beat(2)
	fx(S_, 0.15, function() CAL.clock("12:00", math.max(0.4, b2 - 0.35)) end)
	cue(K, S_, "Dottie", math.max(0.4, b2 - 0.5), "cower", nil, nil); cue(K, S_, "Ava", math.max(0.5, b2 - 0.4), "cower", nil, nil)
	fx(S_, b2 - 0.03, function() K.offstage("Dottie", "Ava"); MC.tag("Dottie"); MC.tag("Ava"); MC.shoes(2, 11, -2.5); MC.shoes(3, 6.9, -2.5) end)
end)

---------------------------------------------------------------------------------------------------------- 25-29: "not you too"
line(25, function(K)
	pair(K, {sack = "Mom", clock = "11:55", faces = {Mom = "worried", Sam = "grimace"}, tags = town(P3, {Mom = {360, "red"}, Sam = 1}), at = back({}, B)})
end, function(K, S_)
	backWalk(K, S_, B)
	local t = math.max(S_.beat(2) - 0.2, S_.ev("grab25") - 0.35)
	fx(S_, t, function() K.clip("Sam", "fp_pull", {loop = true}) end)
	cue(K, S_, "Mom", t + 0.25, nil, "scared", nil)
end)
local function freeHand(K) K.drop("Mom"); K.pose("Mom", nil, 0); MC.wear("Mom", "MC_Sack", "LeftHand", CFrame.new(0, -0.95, 0), "Held_Mom") end
line(26, function(K)
	pair(K, {sack = "Mom", clock = "11:55", faces = {Mom = "grimace", Sam = "shocked"}, tags = town(P3, {Mom = {360, "red"}, Sam = 1}), at = {}})
	near(K, "Sam", 1.1, -5.3, -2.1, -5.4); freeHand(K)
end, function(K, S_)
	fx(S_, 0.25, function() forcePose("Mom", "reach") end)                -- catches his wrist
	fx(S_, 0.3, function() forcePose("Sam", "holdup") end)
	local b2 = S_.beat(2)
	cue(K, S_, "Mom", b2, nil, "scared", nil)
	for i = 0, 3 do fx(S_, math.max(b2 + 0.15, S_.ev("no26")) + i * 0.26, function() forcePose("Mom", i % 2 == 0 and "shakeL" or "shakeR") end) end   -- "No."
end)
line(27, function(K)
	pair(K, {sack = "Mom", clock = "11:55", faces = {Mom = "sad", Sam = "shocked"}, tags = town(P3, {Mom = {360, "red"}, Sam = 1}), at = {}})
	near(K, "Sam", 1.1, -5.3, -2.1, -5.4); freeHand(K); MC.tag("Sam")
end, function(K, S_)
	fx(S_, S_.beat(2) - 0.04, function() tag("Sam", 1) end)
	fx(S_, 0.05, function() forcePose("Mom", "reach") end)
	cue(K, S_, "Mom", 0.1, nil, "sad", nil)
	cue(K, S_, "Sam", S_.beat(2) + 0.35, nil, "cry", nil)
end)
line(28, function(K)
	stage(K, {at = {Mom = P(2, -3, 6.2, -5.2), Dad = P(6.2, -3, 2, -5.2)}, sack = "Mom", clock = "11:59", board = "old", faces = {Mom = "worried", Dad = "neutral"},
		tags = {Mom = {301, "red"}, Dad = 0}})
end, function(K, S_)
	local b2, b3 = S_.beat(2), S_.beat(3)
	local take = math.min(b2 - 0.8, 0.55)
	cue(K, S_, "Dad", math.max(0.05, take - 0.35), nil, nil, "reach")
	fx(S_, math.max(0.3, take), function() K.drop("Mom"); K.pose("Mom", nil, 0.2); sack(K, "Dad"); tag("Dad", {301, "red"}); tag("Mom", 0); K.face("Mom", "shocked", 0) end)
	cue(K, S_, "Mom", b2 - 0.03, nil, "cry", nil)
	fx(S_, b3 - 0.03, function() K.drop("Dad"); K.offstage("Dad"); MC.tag("Dad"); MC.shoes(1, 6.2, -3) end)
	cue(K, S_, "Mom", b3, nil, "cry", "headdown")
end)
line(29, function(K)
	pair(K, {sack = "Mom", clock = "11:56", faces = {Mom = "sad", Sam = "worried"}, tags = town(P3, {Mom = {360, "red"}, Sam = 1}), at = back({}, B)}); MC.tag("Mom")
end, function(K, S_)
	fx(S_, S_.beat(2) - 0.04, function() tag("Mom", {360, "red"}) end)
	backWalk(K, S_, B)
	cue(K, S_, "Sam", 0.15, nil, nil, "headdown")
	fx(S_, math.max(0.6, S_.beat(2) - 0.45), function() K.pose("Sam", nil, 0.15); K.turn("Sam", R(0, 4)); K.face("Sam", "brows", 0); K.face("Sam", "stare", 0) end)
end)

---------------------------------------------------------------------------------------------------------- 30-34: on the fountain
local function onRim(K, lookX, lookZ)   -- Sam stands on the front of the rim (placed at a cut, anchored)
	near(K, "Sam", 0, 0.55, lookX, lookZ)
end
local COLE = {x = -8.6, z = -1.6}
local function rim(K, o, lookX, lookZ)
	local at = wide({Mom = P(5.2, -3.4, 0, 0)}, 0, 0.5, function(x, z) return (x < -6 and x > -13 and z > -16 and z < 3) end)
	at.Baker = P(COLE.x, COLE.z, 0, 0.5); at.Juno6 = nil; at.Rosie = nil; at.Frost = P(-1, -8.8, 0, 0.5)
	for n, p in pairs(o.at or {}) do at[n] = p end
	o.at = at; o.sack = "Mom"; o.near = {Juno6 = {-7.4, -3.7, -6, -14}, Rosie = {-10.5, -3.6, -9, -14}}   -- faces to the camera on 33/34
	o.tags = town(P3, {Mom = {360, "red"}, Sam = 1, Baker = 0})
	stage(K, o)
	littleGirls(K); MC.tag("Juno6"); MC.tag("Rosie")
	workspace.Cast.W7.HumanoidRootPart.Anchored = true   -- something nudged her on lines 32-33 (slide log): hold her
	onRim(K, lookX or 0, lookZ or -20); MC.chestCoin("Sam"); tag("Sam", 1); K.face("Sam", (o.faces and o.faces.Sam) or "grimace", 0)
end
line(30, function(K)
	rim(K, {clock = "11:56", faces = {Mom = "shocked", Sam = "grimace", Baker = "suspicious"}})
	-- the town looks away until he shouts
	for i, n in ipairs(WALK) do local m = K.actor(n); local q = WIDE[i]; if m and not (q[1] < -6 and q[2] > -8 and q[2] < 3) and i % 2 == 0 then K.turn(n, R(q[1] * 3, q[2] * 3 - 6)) end end
end, function(K, S_)
	MC.tag("Sam"); fx(S_, S_.beat(2) - 0.04, function() tag("Sam", 1) end)   -- on the low shot his counter covered the sign
	cue(K, S_, "Sam", math.max(0.1, S_.ev("shout30") - 0.35), "ss_talk", "grimace", nil)
	cue(K, S_, "Sam", math.max(0.15, S_.ev("shout30") - 0.2), nil, "angry", "grab")
	fx(S_, S_.beat(2) - 0.1, function()
		for i, n in ipairs(WALK) do
			local q = WIDE[i]
			if i % 2 == 0 and not (q[1] < -6 and q[2] > -8 and q[2] < 3) then
				local d = V3(-q[1], 0, 0.5 - q[2]).Unit * 1.4
				K.walk(n, R(q[1] + d.X, q[2] + d.Z), 4); K.face(n, i % 4 == 0 and "shocked" or "uhoh", 0)
			end
		end
	end)
end)
line(31, function(K)
	rim(K, {clock = "11:56", faces = {Baker = "laugh", Sam = "grimace"}, at = {W5 = P(6, -6, 0, 0.5), W8 = P(8.6, -2, 0, 0.5), W6 = P(11, -6, 0, 0.5), W7 = P(10, -13, 0, 0.5)}}, -8.6, -1.6)
end, function(K, S_)
	cue(K, S_, "Baker", 0.1, "haha", "laugh", nil)
	cue(K, S_, "Baker", math.max(0.6, S_.beat(2) * 0.55), "point", "angry", nil)
	local b2 = S_.beat(2)
	fx(S_, b2 - 0.15, function() K.anim("W5", "disagree", 0.15); K.anim("W6", "disagree", 0.15); K.face("W5", "worried", 0); K.face("W6", "uhoh", 0); K.face("W8", "scared", 0) end)
	cue(K, S_, "W8", b2 + 0.4, "shrug", nil, nil)
end)
line(32, function(K)
	rim(K, {clock = "11:56", faces = {Sam = "grimace", Baker = "suspicious"}})
end, function(K, S_)
	cue(K, S_, "Sam", 0.05, "ss_talk", "grimace", nil)
	local b2 = S_.beat(2)
	cue(K, S_, "Sam", b2 - 0.1, "point", nil, nil)
	fx(S_, b2 - 0.1, function() for _, q in ipairs({{"W2", -3.5, -10}, {"W5", 5.2, -1.6}, {"W11", 9.8, -2}, {"W14", 1.5, 10.5}}) do K.walk(q[1], R(q[2], q[3]), 3) end end)
end)
line(33, function(K)
	rim(K, {clock = "11:56", faces = {Baker = "worried", Sam = "grimace", Juno6 = "worried", Rosie = "sad"}}, COLE.x, COLE.z)
end, function(K, S_)
	cue(K, S_, "Baker", 0.05, "ss_talk", "worried", nil)
	local b2 = S_.beat(2)
	fx(S_, b2 - 0.04, function() MC.tag("Sam") end)                     -- his own counter would sit on the lens over his shoulder
	cue(K, S_, "Sam", b2 + 0.1, "point", "grimace", nil)
	cue(K, S_, "Juno6", b2 + 0.5, nil, "worried", "lookup")
end)
line(34, function(K)
	rim(K, {clock = "11:57", faces = {Baker = "sad", Sam = "worried"}}, COLE.x, COLE.z)
end, function(K, S_)
	cue(K, S_, "Baker", 0.2, nil, nil, "shakeR")                                       -- at his girls
	cue(K, S_, "Baker", math.max(0.8, S_.beat(2) - 0.5), nil, nil, "lookup")           -- at the clock
	local b3 = S_.beat(3)
	fx(S_, b3 - 0.5, function() K.pose("Baker", "reach", 0.15); K.hold("Baker", "MC_Coin", "RightHand", CFrame.new(0, -0.55, -0.2) * CFrame.Angles(math.rad(-80), 0, 0)) end)
end)

---------------------------------------------------------------------------------------------------------- 35-37: everyone takes
local function grab(K, o)
	local at = wide({Mom = P(-1.8, -5), Sam = P(-6.2, 3.2, -6.2, -20)}, -1.8, -5, function(x, z) return z < -2 and math.abs(x) < 6 end)
	at.Frost = P(-5.4, -5.4, -1.8, -5); at.W2 = P(1.9, -5.2, -1.8, -5); at.W5 = P(5.6, -6.6, -1.8, -5)
	at.Rosie = P(-9.4, -1, -1.8, -5); at.Juno6 = P(-13, 2.8, -1.8, -5); at.Baker = P(-12.6, -3.4, -1.8, -5)
	at.W9 = P(-6, -12.5, -1.8, -5); at.W10 = P(5.2, -11.5, -1.8, -5)
	o.at = at
	stage(K, o)
end
line(35, function(K)
	grab(K, {clock = "11:58", sack = "Mom", faces = {Mom = "shocked", Frost = "neutral", W2 = "glee", Sam = "worried"}, tags = town(P3, {Mom = {360, "red"}, Baker = 0})})
end, function(K, S_)
	cue(K, S_, "Frost", 0.05, nil, nil, "reach")
	pass(S_, 0.4, "Mom", "Frost", {Frost = 3, Mom = {350, "red"}})
	local b2, b3 = S_.beat(2), S_.beat(3)
	cue(K, S_, "W2", b2 - 0.3, nil, nil, "reach")
	pass(S_, b2 + 0.1, "Mom", "W2", {W2 = 4, Mom = {340, "red"}}); pass(S_, b2 + 0.45, "Mom", "Frost", {Frost = 6, Mom = {330, "red"}})
	cue(K, S_, "Mom", b2 + 0.2, nil, "awkward", nil)
	fx(S_, b3 - 0.4, function() for _, n in ipairs({"W5", "W9", "W10", "W11", "Baker", "Rosie"}) do K.pose(n, "reach", 0.2) end end)
	local who = {"W5", "W9", "W10", "W11", "Baker", "Rosie", "W13", "W3", "W16", "Otto", "W1", "Juno6", "W8", "W12", "W19", "W6"}
	for i, n in ipairs(who) do pass(S_, b3 - 0.2 + (i - 1) * 0.09, "Mom", n, {[n] = 5, Mom = {math.floor(330 - i * 2.5), "red"}}, 0.7) end
	for i, n in ipairs(OTHERS) do fx(S_, b3 + 0.2 + (i % 9) * 0.1, function() tagIfOn(n, P3[i] + 3 + i % 3) end) end
end)
line(36, function(K)
	local t = town(P3, {Mom = {290, "red"}, Baker = 5})
	for i, n in ipairs(OTHERS) do t[n] = P3[i] + 3 + i % 3 end
	grab(K, {clock = "11:58", sack = "Mom", faces = {Mom = "awkward", Frost = "glee"}, tags = t})
end, function(K, S_)
	local t0 = S_.ev("fall36")
	local step = math.max(0.2, (S_.beat(2) - 0.2 - t0) / 3)   -- green 10 shows on the insert, before the cut to her laugh
	local falls = {{200, "red"}, {90, "red"}, {30, "red"}, {10, "green"}}
	for k, v in ipairs(falls) do
		local t = t0 + (k - 1) * step
		fx(S_, t, function() tag("Mom", v) end)
		pass(S_, t - 0.2, "Mom", ({"Frost", "W2", "W5", "Rosie"})[k], nil, 0.5)
	end
	for i, n in ipairs(OTHERS) do fx(S_, t0 + step * (1 + (i % 3)), function() tagIfOn(n, {10, "green"}) end) end
	fx(S_, t0 + step * 2, function() tag("Baker", {10, "green"}) end)
	fx(S_, t0 + step * 3, function() K.drop("Mom"); K.pose("Mom", nil, 0.2) end)
	local b2 = S_.beat(2)
	cue(K, S_, "Mom", b2 - 0.05, "happy", "laugh", nil)
end)
local function allTen(phaseSam) return town(P10, {Mom = {10, "green"}, Baker = {10, "green"}, Sam = phaseSam}) end
line(37, function(K)
	grab(K, {clock = "11:59", faces = {Mom = "glee", Sam = "worried", W2 = "glee", Frost = "glee"}, tags = allTen({11, "red"})})
end, function(K, S_)
	for i, n in ipairs({"W3", "W5", "W8", "W10", "W13", "W17"}) do cue(K, S_, n, 0.1 + i * 0.12, i % 2 == 0 and "happy" or "applaud", "glee", nil) end
	cue(K, S_, "Sam", 0.5, nil, "uhoh", "headdown")
end)

---------------------------------------------------------------------------------------------------------- 38-42: the most is Sam
line(38, function(K)
	stage(K, {at = back({Sam = P(-6.2, 3.2, -6.2, -20), Baker = P(-14, -4, -6, 3)}, B), clock = "11:59", faces = {Sam = "worried"}, tags = allTen({11, "red"})})
end, function(K, S_)
	backWalk(K, S_, B, 2)
	cue(K, S_, "Sam", 0.15, nil, nil, "headdown")
	local b2 = S_.beat(2)
	fx(S_, b2 - 0.04, function() K.pose("Sam", nil, 0.05); K.face("Sam", "shocked", 0) end)
	cue(K, S_, "Sam", S_.beat(3) - 0.04, nil, nil, "headdown")
end)
line(39, function(K)
	stage(K, {at = back({Sam = P(-6.4, 3.2, -10.6, 2.2), Mom = P(-10.8, 2.2, -6.4, 3.2)}, B), clock = "11:59", faces = {Sam = "scared", Mom = "scared"}, tags = allTen({11, "red"})})
end, function(K, S_)
	backWalk(K, S_, B, 2)
	cue(K, S_, "Mom", 0.2, nil, nil, "reach")
	walk(K, S_, 0.65, "Sam", -5.5, 3.2, 3.5)
	local b2 = S_.beat(2)
	fx(S_, 0.7, function() K.face("Sam", "scared", 0) end)
	for i = 0, 4 do cue(K, S_, "Sam", b2 + 0.05 + i * 0.27, nil, "cry", i % 2 == 0 and "shakeL" or "shakeR") end
end)
line(40, function(K)
	stage(K, {at = back({Sam = P(-6.0, 3.2, -1.8, 2.6), Mom = P(-12.4, 1.4, -6, 3)}, B), clock = "11:59", coin = false, faces = {Sam = "sad", Mom = "cry"}, tags = allTen({11, "red"})})
	MC.wear("Sam", "MC_Coin", "Head", CFrame.new(0, -0.3, -0.78))
end, function(K, S_)
	backWalk(K, S_, B, 2)
	local b2, splash = S_.beat(2), S_.ev("splash40")
	local t = math.max(b2 + 0.1, splash - 0.55)
	fx(S_, b2 - 0.04, function() local c = workspace.FX:FindFirstChild("MC_Coin_Sam"); if c then c:Destroy() end
		K.hold("Sam", "MC_Coin", "RightHand"); forcePose("Sam", "reach") end)
	fx(S_, t, function() K.drop("Sam"); MC.toss("Sam", W(MC.COIN.X, MC.WATER_Y, MC.COIN.Z), {dur = 0.55, arc = 1.6}) end)
	fx(S_, t + 0.55, function() MC.splash(); tag("Sam", {10, "green"}) end)   -- seen here: line 41 is basin only
end)
line(41, function(K)
	stage(K, {at = {Sam = P(-6.0, 3.2, -1.8, 2.6)}, clock = "11:59", coin = false, faces = {Sam = "sad"}, tags = allTen({10, "green"})})
end, function(K, S_)
	MC.sink(math.max(0.9, S_.dur * 0.7))
	fx(S_, 0.05, function() MC.splash() end)
end)
local function morningWide(K, o)
	local at = wide({Mom = P(-2.4, -5, 0, -30), Sam = P(-6.4, 3.2, -6.4, -20)}, 0, -30, function(x, z) return x < -6 and z > 0 and z < 8 end)
	o.at = at
	stage(K, o)
end
line(42, function(K)
	morningWide(K, {clock = "11:59", coin = false, faces = {Sam = "neutral", Mom = "worried"}, tags = allTen({10, "green"})})
	MC.basinCoin(true)
end, function(K, S_)
	CAL.clock("12:00", 0.4)
	local b2 = S_.beat(2)
	local t = b2 + math.max(0.5, (S_.dur - b2) * 0.45)
	local names = table.clone(WALK); for _, n in ipairs({"Sam", "Mom", "Baker", "Frost", "Juno6", "Rosie"}) do names[#names + 1] = n end
	for i, n in ipairs(names) do cue(K, S_, n, t + (i % 5) * 0.07, ({"cheer", "celebrate", "jumpcheer"})[i % 3 + 1], i % 2 == 0 and "laugh" or "glee", nil) end
end)

---------------------------------------------------------------------------------------------------------- 43-44: every morning
line(43, function(K)
	stage(K, {at = back({Mom = P(-6, 6), Sam = P(-12.4, -6.6, -6.8, 0)}, B), clock = "7:00", coin = false, faces = {Mom = "neutral", Sam = "neutral"},
		tags = allTen({10, "green"})})
	K.sit("Mom", W(-3.55, 1.85, 3.6), W(0, 1.85, 3.0))
	MC.basinCoin(true)
end, function(K, S_)
	backWalk(K, S_, B, 2.5)
	cue(K, S_, "Mom", 0.2, nil, nil, "headdown")
	walk(K, S_, S_.beat(3) - 0.5, "Sam", -6.6, 0.4, 5)
end)
line(44, function(K)
	local at = back({}, B)
	stage(K, {at = at, near = {Sam = {-5.0, -2.6, -8, -2.8}, Mom = {-7.4, -2.7, -5, -2.9}}, clock = "7:00", coin = false, faces = {Mom = "neutral", Sam = "worried"},
		tags = allTen({10, "green"})})
	MC.basinCoin(true)
end, function(K, S_)
	backWalk(K, S_, B, 2.5)
	cue(K, S_, "Sam", 0.1, "ss_talk", nil, nil)
	local b2 = S_.beat(2)
	fx(S_, math.max(0.4, b2 - 0.25), function()
		near(K, "Mom", -5.9, -2.7, -6.4, -12); near(K, "Sam", -7.5, -3.0, -6.8, -12)   -- she kneels beside him, her arm round him
		forcePose("Mom", "sidehug")
		K.face("Mom", "glee", 0); K.face("Sam", "glee", 0); MC.tag("Sam"); MC.tag("Mom")
	end)
	fx(S_, S_.beat(3) - 0.04, function() tag("Mom", {10, "green"}); tag("Sam", {10, "green"}) end)
end)

local function talk(K, S_)
	for _, q in ipairs(TALK[S_.line] or {}) do S_.at(math.max(0, q[2]), function() K.talk(q[1], q[3], q[4]) end) end
end
for n, spec in pairs(SPEC) do
	if type(n) == "number" then
		local run = spec.run
		spec.run = function(K, S_) talk(K, S_); if run then run(K, S_) end end
	end
end
return SPEC
