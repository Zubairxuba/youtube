-- "Locker Thirteen" (all 40 lines, ~1:55). Hall + Stairs (LK.lua), Room Nine + Kitchen (RC.lua, reused from Roll Call).
-- AI cast: Sam (hero), Leo (denim; the REAL one is pulled into locker 13, what comes back has grey sneakers), Juno, PaleMan = the hall monitor, Mom.
-- MOOD TRACK: uneasy hook (1) -> calm class (2-8) -> uneasy walk (9-14) -> scare (15-29) -> uneasy (30-36) -> calm home (37) -> aftermath (38-40).
-- Hall: corridor along x; lockers on the -z wall (L1..L12 at LK.LX(i), L13 hidden in the wall until LK.slide13). Sam walks +x along z = HZ.
-- Standing actors use K.anim / K.pose; seated ones (Room Nine, lines 3-7) use poses + faces only.
local V3 = Vector3.new
local RS = game:GetService("ReplicatedStorage")
local RC = require(RS:WaitForChild("RC"))
local LK = require(RS:WaitForChild("LK"))
local R, Kt = RC.R, RC.Kt

local HZ = -4.6                                              -- Sam's walking line (z, hall-local)
local function HX(x, z) return LK.R(x, z or HZ) end
local LX = LK.LX
local FRONT = V3(0, 0.15, 1)                                 -- camera side of the locker wall (+z)
local PASSPOS = R(0, -9.2) + V3(0, 4.45, 0)                  -- the hall pass lying on Mrs. Patel's desk
local function board(x) return R(x, -20) end                 -- look point toward the whiteboard (students)
local ALL = {"Juno", "Leo", "Sam"}

-- no sun disc / sun glow in these rooms (user: "the sun and its light is visible inside the corridor"; a ceiling blocked the camera, so hide the sun instead)
local function sunOff()
	local L = game:GetService("Lighting")
	local sky = L:FindFirstChildOfClass("Sky"); if sky then sky.CelestialBodiesShown = false end
	local sr = L:FindFirstChildOfClass("SunRaysEffect"); if sr then sr.Intensity = 0 end
end

local function greyFeet(K, on)
	local m = K.actor("Leo")
	for _, n in ipairs({"LeftFoot", "RightFoot"}) do
		local p = m:FindFirstChild(n)
		if p then
			if not p:GetAttribute("OrigC") then p:SetAttribute("OrigC", p.Color) end
			p.Color = on and Color3.fromRGB(105, 105, 110) or p:GetAttribute("OrigC")
		end
	end
end

-- Room Nine stage (lines 3-7): the three kids seated, the hall pass on the teacher desk
local function stageRoom(K, o)
	sunOff()
	for _, c in ipairs(workspace.FX:GetChildren()) do c:Destroy() end
	K.only("Juno", "Leo", "Sam")
	for _, n in ipairs(ALL) do K.sit(n, RC.seat(n), board(RC.DESK[n])) end
	RC.board("ROOM NINE"); RC.plateNow("Leo", "LEO PARK"); RC.plateNow("Sam", "SAM COLE"); RC.page("none"); RC.bowl(false)
	for _, d in ipairs(workspace.Set.RoomNine.Clipboard:GetDescendants()) do if d:IsA("BasePart") then d.Transparency = 1 end end
	if not o.nopass then K.prop("HallPass", CFrame.new(PASSPOS) * CFrame.Angles(0, math.rad(20), math.rad(90))) end
	greyFeet(K, false)
end

-- Hall stage: o.at = {Name = {pos, look}}; o.pass = Sam holds the hall pass; o.out = locker 13 already out; o.fake = Leo's grey sneakers
local function stageH(K, o)
	sunOff()
	for _, c in ipairs(workspace.FX:GetChildren()) do c:Destroy() end
	local names = {}
	for n in pairs(o.at) do names[#names + 1] = n end
	K.only(table.unpack(names))
	LK.reset()
	for n, p in pairs(o.at) do K.place(n, p[1], p[2]) end
	if o.pass then K.hold("Sam", "HallPass") end
	if o.out then LK.slide13(true, 0.01) end
	LK.label13(o.label or "LEO PARK")
	if o.at.Leo then greyFeet(K, o.fake) end
	if o.feet then   -- a marker at Leo's feet: an insert can focus it (the {actor, off} form framed blank walls)
		local fm = Instance.new("Model"); fm.Name = "FeetMark"
		local pp = Instance.new("Part"); pp.Name = "P"; pp.Size = V3(0.6, 0.6, 0.6); pp.Anchored = true; pp.CanCollide = false; pp.CanQuery = false; pp.Transparency = 1
		pp.Position = o.feet; pp.Parent = fm; fm.PrimaryPart = pp; fm.Parent = workspace.FX
	end
end

local function cue(K, S, who, t, anim, face, pose)
	S.at(math.max(0, t), function()
		if anim then K.anim(who, anim, 0.15) end
		if face then K.face(who, face, 0.25) end
		if pose then K.pose(who, pose ~= "none" and pose or nil, 0.3) end
	end)
end
local function walk(K, S, t, who, to, speed) S.at(t, function() task.spawn(K.walk, who, to, speed or 4) end) end

-- camera helpers (beats are plain tables: they also run on the camera client)
local function X(t, extra) for k, v in pairs(extra or {}) do t[k] = v end return t end
local function close(a, e) return X({frame = "close", actor = a}, e) end
local function med(a, e) return X({frame = "medium", actor = a}, e) end
local function full(a, e) return X({frame = "full", actor = a}, e) end
local function ins(focus, from, e) return X({frame = "insert", focus = focus, from = from, move = "push_in"}, e) end
local function insAt(pos, from, e) return X({frame = "insert", at = pos, from = from, move = "push_in"}, e) end
local function L(t, e) for k, v in pairs(e or {}) do t[k] = v end return t end
local CALM, UNEASY, SCARE, AFTER = {look = "calm"}, {look = "uneasy"}, {look = "scare"}, {look = "aftermath"}

-- quoted speech: {who, seconds after the shot starts, duration, lip-sync clip} (studio/lips.py, made by projects/locker-thirteen/quotes.py)
local TALK = {
	[5] = {{"Leo", 0.54, 2.02, "lk5_1"}},
	[6] = {{"Juno", 1.17, 1.06, "lk6_1"}},
	[7] = {{"Sam", 0.10, 0.25, "lk7_1"}, {"Juno", 0.22, 1.92, "lk7_2"}},
	[8] = {{"Leo", 1.39, 0.84, "lk8_1"}},
	[11] = {{"Leo", 2.06, 0.66, "lk11_1"}},
	[15] = {{"Leo", 1.08, 0.33, "lk15_1"}, {"Leo", 2.33, 0.66, "lk15_2"}},
	[18] = {{"Sam", 0.11, 1.04, "lk18_1"}, {"Leo", 1.15, 0.66, "lk18_2"}},
	[20] = {{"Leo", 2.38, 0.25, "lk20_1"}},
	[22] = {{"PaleMan", 1.23, 0.86, "lk22_1"}},
	[24] = {{"PaleMan", 0.10, 2.29, "lk24_1"}},
	[25] = {{"Sam", 0.35, 0.48, "lk25_1"}, {"PaleMan", 0.83, 2.30, "lk25_2"}},
	[26] = {{"Sam", 0.20, 0.46, "lk26_1"}},
	[27] = {{"Sam", 0.19, 0.95, "lk27_1"}},
	[28] = {{"Sam", 0.12, 0.90, "lk28_1"}},
	[29] = {{"Sam", 0.08, 0.28, "lk29_1"}},
	[30] = {{"Leo", 1.32, 1.88, "lk30_1"}},
	[32] = {{"PaleMan", 1.04, 0.60, "lk32_1"}},
	[34] = {{"Leo", 2.95, 1.19, "lk34_1"}},
	[35] = {{"Juno", 3.13, 0.88, "lk35_1"}},
	[37] = {{"Mom", 1.57, 0.68, "lk37_1"}},
}

local SAMP = HX(12.2)                              -- Sam stands here for the locker scene (lines 16-33)
local SAMLOOK = HX(26, -1.0)                        -- ...facing down the corridor: the camera lands in the open hall, never behind the lockers
local LEOP, LEOLOOK = HX(13.9, -5.8), HX(4, -3)     -- Leo beside him, turned toward Sam
local MON = HX(3.5, -1.8)                           -- the hall monitor behind Sam
local L13 = HX(LX(13), -7.2) + V3(0, 4.5, 0)       -- locker 13's door, world
local LABEL13 = HX(LX(13), -7.0) + V3(0, 5.1, 0)   -- its taped label
local OFFICE = HX(29.5, 0) + V3(0, 4.2, 0)

local SPEC = {
	SET_KEEP = {"Hall", "StairsLK", "RoomNine", "KitchenRC"},

	---------------------------------------------------------------- 1 HOOK: the thirteenth locker slides out of the wall
	[1] = L({beat = "hook",
		setup = function(K, S) stageH(K, {at = {Sam = {HX(LX(11) + 0.4), SAMLOOK}}}); K.face("Sam", "scared", 0) end,
		run = function(K, S)
			S.at(0.3, function() LK.slide13(true, 0.9) end)
			S.at(2.7, function() LK.door(13, 18, 0.7) end)
			cue(K, S, "Sam", 1.2, nil, "worried", "flinch")
		end,
		beats = {
			ins("L13", FRONT, {dist = 9}),                                            -- 1.1 in the Birch Street hallway (the wall gives up a locker)
			med("Sam", {angle = "low"}),                                              -- 1.2 never count the lockers past twelve
			ins("L13", FRONT, {dist = 3.5}),                                          -- 1.3 the thirteenth counts you back (door cracks)
		}}, UNEASY),

	---------------------------------------------------------------- 2-8 THE RULE, THE CLASS, THE BET
	[2] = L({
		setup = function(K, S) stageH(K, {at = {Sam = {HX(-26), HX(0)}}}); K.face("Sam", "neutral", 0) end,
		run = function(K, S) walk(K, S, 0.1, "Sam", HX(LX(4)), 4) end,
		beats = {
			full("Sam", {angle = "three_quarter", move = "track"}),                    -- 2.1 twelve red lockers on the left wall
			med("Sam", {angle = "high"}),                                             -- 2.2 I counted them every morning
		}}, CALM),
	[3] = L({
		setup = function(K, S) stageRoom(K, {}); K.face("Sam", "neutral", 0); K.face("Leo", "smile", 0); K.face("Juno", "neutral", 0) end,
		run = function(K, S) cue(K, S, "Sam", 1.4, nil, "worried", "reach") end,
		beats = {
			med("Sam", {angle = "high"}),                                             -- 3.1 Friday. Mrs.
			insAt(PASSPOS, V3(0, 0.9, 0.5), {dist = 2.2}),                           -- 3.2 Patel held out the hall pass
			insAt(PASSPOS, V3(1, 0.5, 0.2), {dist = 1.3}),                           -- 3.3 a wooden block. Number twelve.
		}}, CALM),
	[4] = L({
		setup = function(K, S) stageRoom(K, {}); K.face("Sam", "worried", 0); K.pose("Sam", "reach", 0) end,
		run = function(K, S) cue(K, S, "Sam", 1.6, nil, "neutral", "none") end,
		beats = { med("Sam", {angle = "eye_level"}) }}, CALM),                     -- 4.1 "Sam, take this to the office."
	[5] = L({
		setup = function(K, S) stageRoom(K, {nopass = true}); K.face("Leo", "grin", 0); K.face("Sam", "neutral", 0) end,
		run = function(K, S) cue(K, S, "Leo", 0.4, nil, "laugh", "handup") end,
		beats = {
			close("Leo", {angle = "three_quarter"}),                                  -- 5.1 Leo grinned. Bet you can't walk the hall
			med("Sam", {angle = "high"}),                                             -- 5.2 without counting out loud
		}}, CALM),
	[6] = L({
		setup = function(K, S) stageRoom(K, {nopass = true}); K.face("Juno", "neutral", 0); K.face("Leo", "grin", 0) end,
		run = function(K, S) cue(K, S, "Juno", 1.0, nil, "suspicious", "none") end,
		beats = {
			med("Juno", {angle = "eye_level"}),                                       -- 6.1 Juno didn't look up
			close("Juno", {angle = "low"}),                                           -- 6.2 "Twelve. Stop at twelve."
		}}, CALM),
	[7] = L({
		setup = function(K, S) stageRoom(K, {nopass = true}); K.face("Juno", "suspicious", 0); K.face("Sam", "worried", 0) end,
		run = function(K, S) cue(K, S, "Juno", 1.5, nil, "scared") end,
		beats = { med("Juno", {angle = "three_quarter", move_strength = 0.12}) }}, CALM),   -- 7.1 "Why?" "The last kid who said thirteen is still counting."
	[8] = L({
		setup = function(K, S) stageH(K, {pass = true, at = {Sam = {HX(-24), HX(0)}, Leo = {HX(-31), HX(0)}}}); K.face("Sam", "worried", 0); K.face("Leo", "grin", 0) end,
		run = function(K, S) walk(K, S, 0.2, "Leo", HX(-27.5), 5); cue(K, S, "Leo", 1.3, "haha", "laugh") end,
		beats = {
			med("Sam", {angle = "high"}),                                             -- 8.1 I took the pass
			med("Leo", {angle = "three_quarter"}),                                    -- 8.2 Leo followed. "Safety first, buddy."
		}}, CALM),

	---------------------------------------------------------------- 9-14 THE WALK: one tick per locker
	[9] = L({
		setup = function(K, S) stageH(K, {pass = true, at = {Sam = {HX(LX(1) - 2.2), HX(20)}, Leo = {HX(LX(1) - 5.2), HX(20)}}}); K.face("Sam", "worried", 0); K.face("Leo", "grin", 0) end,
		run = function(K, S) walk(K, S, 0.1, "Sam", HX(LX(2) + 1), 3.4); walk(K, S, 0.1, "Leo", HX(LX(2) - 2), 3.4) end,
		beats = {
			ins("L1", FRONT, {dist = 5}),                                            -- 9.1 one. a dented door
			med("Sam", {angle = "three_quarter", move = "track"}),                    -- 9.2 two. a cat sticker
		}}, UNEASY),
	[10] = L({
		setup = function(K, S) stageH(K, {pass = true, at = {Sam = {HX(LX(3) - 1), HX(20)}, Leo = {HX(LX(3) - 4), HX(20)}}}); K.face("Sam", "worried", 0); K.face("Leo", "neutral", 0) end,
		run = function(K, S) walk(K, S, 0.1, "Sam", HX(LX(4) + 1.4), 3); walk(K, S, 0.1, "Leo", HX(LX(4) - 1.6), 3) end,
		beats = {
			full("Sam", {angle = "low", move = "track"}),                             -- 10.1 three, four
			med("Leo", {angle = "three_quarter"}),                                    -- 10.2 the hall was quiet
			close("Sam", {angle = "eye_level"}),                                      -- 10.3 too quiet for a Friday
		}}, UNEASY),
	[11] = L({
		setup = function(K, S) stageH(K, {pass = true, at = {Sam = {HX(LX(5) - 1), HX(20)}, Leo = {HX(LX(5) - 4), HX(20)}}}); K.face("Sam", "scared", 0); K.face("Leo", "grin", 0) end,
		run = function(K, S) walk(K, S, 0.1, "Sam", HX(LX(8) + 1), 4.2); walk(K, S, 0.1, "Leo", HX(LX(8) - 2), 4.2) end,
		beats = {
			full("Sam", {angle = "high", move = "track"}),                            -- 11.1 five, six. Leo whispered behind
			close("Leo", {angle = "eye_level"}),                                      -- 11.2 me. seven. eight.
		}}, UNEASY),
	[12] = L({
		setup = function(K, S) stageH(K, {pass = true, at = {Sam = {HX(LX(9) - 1.2), HX(20)}, Leo = {HX(LX(9) - 4.2), HX(20)}}}); K.face("Sam", "scared", 0) end,
		run = function(K, S)
			walk(K, S, 0.1, "Sam", HX(LX(9) + 0.8), 2.2); walk(K, S, 0.1, "Leo", HX(LX(9) - 2.2), 2.2)
			S.at(S.ev("open_click"), function() LK.door(10, 55, 0.35) end)
			S.at(S.ev("open_click") + 1.5, function() LK.door(10, 0, 0.18) end)
		end,
		beats = {
			ins("L10", FRONT, {dist = 4.5}),                                          -- 12.1 nine. a locker clicked open by itself
			med("Sam", {angle = "low"}),                                              -- 12.2 empty. it closed
		}}, UNEASY),
	[13] = L({
		setup = function(K, S) stageH(K, {pass = true, at = {Sam = {HX(LX(10) - 1), HX(20)}, Leo = {HX(LX(10) - 4), HX(20)}}}); K.face("Sam", "scared", 0) end,
		run = function(K, S)
			walk(K, S, 0.1, "Sam", HX(LX(11) + 1), 4); walk(K, S, 0.1, "Leo", HX(LX(11) - 2), 4)
			for _, t in ipairs({0, 0.22, 0.4, 0.62}) do
				S.at(S.ev("buzz") + t, function() K.look((math.floor(t * 10) % 2 == 0) and "scare" or "uneasy", 0.04) end)
			end
		end,
		beats = {
			med("Sam", {angle = "three_quarter", move = "track"}),                    -- 13.1 ten, eleven
			full("Sam", {angle = "low"}),                                             -- 13.2 the lights buzzed
		}}, UNEASY),
	[14] = L({
		setup = function(K, S) stageH(K, {pass = true, at = {Sam = {HX(LX(12) - 2.4), HX(20)}, Leo = {HX(LX(12) - 5.4), HX(20)}}}); K.face("Sam", "scared", 0) end,
		run = function(K, S) walk(K, S, 0.1, "Sam", SAMP, 2.4); walk(K, S, 0.1, "Leo", HX(LX(12) - 2.8), 2.4); cue(K, S, "Sam", 1.0, nil, "worried", "flinch") end,
		beats = {
			close("Sam", {angle = "three_quarter"}),                                  -- 14.1 twelve. I stopped
			insAt(OFFICE, V3(-1, 0.1, 0), {dist = 6}),                                -- 14.2 the office door was ten steps away
		}}, UNEASY),

	---------------------------------------------------------------- 15-21 LEO SAYS THIRTEEN
	[15] = L({
		setup = function(K, S) stageH(K, {pass = true, at = {Sam = {SAMP, SAMLOOK}, Leo = {HX(8.8), HX(30)}}}); K.face("Leo", "grin", 0); K.face("Sam", "worried", 0) end,
		run = function(K, S)
			walk(K, S, 0.1, "Leo", HX(16.4, -6.2), 5.5)
			S.at(1.7, function() K.turn("Leo", SAMP); K.pose("Leo", "reach", 0.2) end)
			cue(K, S, "Leo", 2.3, "haha", "laugh")
		end,
		beats = {
			full("Leo", {angle = "low", move = "track"}),                             -- 15.1 Leo stepped past me
			close("Leo", {angle = "low"}),                                            -- 15.2 "Thirteen!" He slapped the wall
			med("Leo", {angle = "three_quarter"}),                                    -- 15.3 "See? Nothing."
		}}, SCARE),
	[16] = L({
		setup = function(K, S) stageH(K, {pass = true, at = {Sam = {SAMP, SAMLOOK}, Leo = {LEOP, LEOLOOK}}}); K.face("Leo", "grin", 0); K.face("Sam", "worried", 0) end,
		run = function(K, S)
			S.at(math.max(0, S.ev("slide") - 0.25), function() LK.slide13(true, 0.9) end)
			cue(K, S, "Leo", 1.6, nil, "scared")
		end,
		beats = {
			insAt(HX(LX(13), -8.7) + V3(0, 4.2, 0), FRONT, {dist = 8}),              -- 16.1 the wall answered
			ins("L13", FRONT, {dist = 6}),                                            -- 16.2 a thirteenth locker slid out of the
			ins("L13", FRONT, {dist = 3.2}),                                          -- 16.3 bricks. red door. number thirteen
		}}, SCARE),
	[17] = L({
		setup = function(K, S) stageH(K, {pass = true, out = true, at = {Sam = {SAMP, SAMLOOK}, Leo = {LEOP, LEOLOOK}}}); K.face("Sam", "scared", 0); K.face("Leo", "worried", 0) end,
		run = function(K, S) end,
		beats = {
			ins("L13", FRONT, {dist = 4.5}),                                          -- 17.1 a label on the door
			insAt(LABEL13, FRONT, {dist = 2.6}),                                      -- 17.2 LEO PARK
			insAt(LABEL13, V3(0.5, 0.2, 1), {dist = 1.4}),                            -- 17.3 marker. still wet
		}}, SCARE),
	[18] = L({
		setup = function(K, S) stageH(K, {pass = true, out = true, at = {Sam = {SAMP, SAMLOOK}, Leo = {LEOP, LEOLOOK}}}); K.face("Sam", "scared", 0); K.face("Leo", "worried", 0) end,
		run = function(K, S) cue(K, S, "Sam", 0.1, nil, "scared", "reach"); cue(K, S, "Leo", 1.2, nil, "grin", "none") end,
		beats = {
			med("Sam", {angle = "three_quarter"}),                                    -- 18.1 "Leo, back away."
			med("Leo", {angle = "eye_level"}),                                        -- 18.2 "It's a bit, Sam."
		}}, SCARE),
	[19] = L({
		setup = function(K, S) stageH(K, {pass = true, out = true, at = {Sam = {SAMP, SAMLOOK}, Leo = {LEOP, LEOLOOK}}}); K.face("Leo", "scared", 0); K.face("Sam", "scared", 0) end,
		run = function(K, S)
			S.at(0.1, function() LK.door(13, 105, 0.9) end)
			S.at(0.9, function() LK.sleeve(true) end)
		end,
		beats = {
			ins("L13", FRONT, {dist = 4.2}),                                          -- 19.1 the door swung open
			ins("L13", FRONT, {dist = 2.8}),                                          -- 19.2 cold. dark. a grey sleeve reached out
		}}, SCARE),
	[20] = L({
		setup = function(K, S) stageH(K, {pass = true, out = true, at = {Sam = {SAMP, SAMLOOK}, Leo = {LEOP, LEOLOOK}}}); LK.door(13, 105, 0.01); LK.sleeve(true); K.face("Leo", "scared", 0); K.face("Sam", "scared", 0) end,
		run = function(K, S)
			S.at(0.1, function() local h = K.actor("Leo"):FindFirstChildOfClass("Humanoid"); h.AutoRotate = false; K.anim("Leo", "cower", 0.1); task.spawn(K.walk, "Leo", HX(LX(13), -7.4), 9) end)
			S.at(1.7, function() K.show("Leo", false); LK.sleeve(false) end)
			cue(K, S, "Sam", 1.7, nil, "scared", "flinch")
		end,
		beats = {
			ins("L13", V3(0.35, 0.4, 1), {dist = 6}),                                  -- 20.1 it pulled. Leo's sneakers dragged
			med("Sam", {angle = "three_quarter"}),                                    -- 20.2 the floor. "Sam!"
		}}, SCARE),
	[21] = L({
		setup = function(K, S) stageH(K, {pass = true, out = true, at = {Sam = {SAMP, SAMLOOK}}}); LK.door(13, 105, 0.01); K.face("Sam", "scared", 0) end,
		run = function(K, S)
			S.at(math.max(0, S.ev("slam") - 0.1), function() LK.door(13, 0, 0.1) end)
			S.at(S.ev("knock_a"), function() LK.rattle(5) end)
			cue(K, S, "Sam", 0.3, nil, "scared", "flinch")
		end,
		beats = {
			ins("L13", FRONT, {dist = 4}),                                            -- 21.1 the door slammed
			close("Sam", {angle = "low"}),                                            -- 21.2 knocking from inside
			ins("L13", FRONT, {dist = 2.6}),                                          -- 21.3 slow. thirteen times
		}}, SCARE),

	---------------------------------------------------------------- 22-29 THE HALL MONITOR, COUNTING DOWN
	[22] = L({
		setup = function(K, S) stageH(K, {pass = true, out = true, at = {Sam = {SAMP, MON}}}); K.face("Sam", "scared", 0) end,
		run = function(K, S)
			cue(K, S, "Sam", 0.8, nil, nil, "lookback")
			S.at(1.1, function() K.only("Sam", "PaleMan"); K.place("PaleMan", MON, SAMP); K.face("PaleMan", "smile", 0); K.pose("PaleMan", "straight", 0) end)
		end,
		beats = {
			med("Sam", {angle = "three_quarter"}),                                    -- 22.1 behind me, a voice
			med("PaleMan", {angle = "low"}),                                          -- 22.2 "Someone said thirteen."
		}}, SCARE),
	[23] = L({
		setup = function(K, S) stageH(K, {out = true, at = {Sam = {SAMP, MON}, PaleMan = {MON, SAMP}}}); K.face("PaleMan", "smile", 0); K.pose("PaleMan", "straight", 0); K.face("Sam", "scared", 0) end,
		run = function(K, S) end,
		beats = {
			full("PaleMan", {angle = "low"}),                                         -- 23.1 a man in a grey
			close("PaleMan", {angle = "three_quarter", move_strength = 0.3}),         -- 23.2 suit. a smile that never moved
			med("PaleMan", {angle = "eye_level"}),                                    -- 23.3 the hall monitor
		}}, SCARE),
	[24] = L({
		setup = function(K, S) stageH(K, {out = true, at = {Sam = {SAMP, MON}, PaleMan = {MON, SAMP}}}); K.face("PaleMan", "grin", 0); K.pose("PaleMan", "straight", 0); K.face("Sam", "scared", 0) end,
		run = function(K, S) end,
		beats = {
			med("PaleMan", {angle = "three_quarter", move_strength = 0.3}),           -- 24.1 "The hall counts twelve."
			med("Sam", {angle = "high"}),                                             -- 24.2 "Whoever counts past it gets counted."
		}}, SCARE),
	[25] = L({
		setup = function(K, S) stageH(K, {out = true, at = {Sam = {SAMP, MON}, PaleMan = {MON, SAMP}}}); K.face("PaleMan", "grin", 0); K.pose("PaleMan", "straight", 0); K.face("Sam", "angry", 0) end,
		run = function(K, S) cue(K, S, "Sam", 0.3, nil, "angry", "reach"); S.at(1.9, function() LK.rattle(3) end) end,
		beats = {
			close("Sam", {angle = "three_quarter"}),                                  -- 25.1 "Give him
			med("PaleMan", {angle = "low"}),                                          -- 25.2 back!" "Count him down,
			ins("L13", FRONT, {dist = 5}),                                            -- 25.3 little counter. All the way."
		}}, SCARE),
	[26] = L({
		setup = function(K, S) stageH(K, {out = true, at = {Sam = {SAMP, SAMLOOK}}}); K.face("Sam", "scared", 0) end,
		run = function(K, S)
			S.at(S.ev("d12"), function() LK.door(12, 100, 0.12) end)
			S.at(S.ev("d12") + 0.7, function() LK.door(12, 0, 0.12) end)
			cue(K, S, "Sam", 0.2, nil, "scared", "flinch")
		end,
		beats = {
			med("Sam", {angle = "low"}),                                              -- 26.1 "Twelve." locker twelve
			ins("L12", FRONT, {dist = 4}),                                            -- 26.2 banged open
		}}, SCARE),
	[27] = L({
		setup = function(K, S) stageH(K, {out = true, at = {Sam = {SAMP, SAMLOOK}}}); K.face("Sam", "scared", 0) end,
		run = function(K, S)
			for k, t in ipairs({0.25, 0.75, 1.25}) do
				S.at(t, function() LK.door(12 - k, 100, 0.1) end)
				S.at(t + 0.45, function() LK.door(12 - k, 0, 0.1) end)
			end
			cue(K, S, "Sam", 0.3, nil, "scared", "flinch"); cue(K, S, "Sam", 1.4, nil, nil, "lookback")
		end,
		beats = {
			full("Sam", {angle = "high"}),                                            -- 27.1 eleven. ten
			ins("L10", FRONT, {dist = 4.5}),                                          -- 27.2 nine. doors slammed behind
			close("Sam", {angle = "three_quarter"}),                                  -- 27.3 me. one by one
		}}, SCARE),
	[28] = L({
		setup = function(K, S) stageH(K, {out = true, at = {Sam = {SAMP, SAMLOOK}}}); K.face("Sam", "scared", 0); K.pose("Sam", "pull", 0) end,
		run = function(K, S)
			for k, t in ipairs({0.2, 0.6, 1.0}) do
				S.at(t, function() LK.door(5 - k, 100, 0.08) end)
				S.at(t + 0.3, function() LK.door(5 - k, 0, 0.08) end)
			end
			S.at(1.0, function() LK.rattle(6) end)
		end,
		beats = {
			med("Sam", {angle = "low"}),                                              -- 28.1 four. three
			full("Sam", {angle = "three_quarter"}),                                   -- 28.2 two. the knocking got faster
		}}, SCARE),
	[29] = L({
		setup = function(K, S) stageH(K, {out = true, at = {Sam = {SAMP, SAMLOOK}}}); K.face("Sam", "scared", 0); K.pose("Sam", "straight", 0) end,
		run = function(K, S) S.at(S.ev("creak_13"), function() LK.door(13, 70, 1.4) end) end,
		beats = {
			close("Sam", {angle = "three_quarter"}),                                  -- 29.1 "One." silence
			ins("L13", FRONT, {dist = 5}),                                            -- 29.2 the thirteenth locker
			ins("L13", FRONT, {dist = 3}),                                            -- 29.3 creaked
		}}, SCARE),

	---------------------------------------------------------------- 30-36 WHAT CAME BACK
	[30] = L({
		setup = function(K, S)
			stageH(K, {out = true, fake = true, at = {Sam = {SAMP, SAMLOOK}, Leo = {LEOP, LEOLOOK}}})
			LK.door(13, 70, 0.01); K.face("Sam", "scared", 0); K.face("Leo", "scared", 0)
		end,
		run = function(K, S) S.at(0.1, function() K.anim("Leo", "dizzy", 0.1) end); cue(K, S, "Leo", 1.4, "idle", "worried", "none") end,
		beats = {
			med("Leo", {angle = "low"}),                                              -- 30.1 Leo fell out, coughing
			close("Leo", {angle = "three_quarter"}),                                  -- 30.2 "I counted in there, Sam."
			med("Leo", {angle = "eye_level"}),                                        -- 30.3 "I got to four hundred."
		}}, UNEASY),
	[31] = L({
		setup = function(K, S) stageH(K, {out = true, fake = true, at = {Sam = {SAMP, SAMLOOK}, Leo = {LEOP, LEOLOOK}}}); K.face("Leo", "grin", 0); K.pose("Leo", "stiff", 0) end,
		run = function(K, S) end,
		beats = { close("Leo", {angle = "dutch", move_strength = 0.3}) }}, UNEASY),   -- 31.1 he smiled. a little too wide
	[32] = L({
		setup = function(K, S) stageH(K, {out = true, fake = true, at = {Sam = {SAMP, SAMLOOK}, Leo = {LEOP, LEOLOOK}, PaleMan = {MON, SAMP}}}); K.face("PaleMan", "grin", 0); K.pose("PaleMan", "stiff", 0); K.pose("Leo", "stiff", 0) end,
		run = function(K, S) S.at(S.ev("gone_swell"), function() K.show("PaleMan", false) end) end,
		beats = {
			med("PaleMan", {angle = "low"}),                                          -- 32.1 the monitor tipped his head
			med("PaleMan", {angle = "three_quarter"}),                                -- 32.2 "One back." then he was gone
		}}, UNEASY),
	[33] = L({
		setup = function(K, S) stageH(K, {out = true, fake = true, at = {Sam = {SAMP, SAMLOOK}, Leo = {LEOP, LEOLOOK}}}); LK.door(13, 70, 0.01); K.face("Sam", "worried", 0) end,
		run = function(K, S)
			S.at(0.2, function() LK.door(13, 0, 0.5) end)
			S.at(math.max(0, S.ev("sink_draft") - 0.2), function() LK.slide13(false, 1.0) end)
		end,
		beats = {
			ins("L13", FRONT, {dist = 5}),                                            -- 33.1 the thirteenth locker sank into
			insAt(HX(0, -8.7) + V3(0, 4.2, 0), FRONT, {dist = 20}),                   -- 33.2 the wall. twelve red doors
			med("Sam", {angle = "three_quarter"}),                                    -- 33.3 like always
		}}, UNEASY),
	[34] = L({
		setup = function(K, S) stageH(K, {fake = true, pass = true, at = {Sam = {HX(14), HX(30)}, Leo = {HX(11), HX(30)}}}); K.face("Sam", "worried", 0); K.face("Leo", "blank", 0); K.pose("Leo", "stiff", 0) end,
		run = function(K, S) walk(K, S, 0.1, "Sam", HX(25.5), 3.2); walk(K, S, 0.1, "Leo", HX(22.5), 3.2) end,
		beats = {
			full("Sam", {angle = "three_quarter", move = "track"}),                   -- 34.1 we walked to the office
			close("Leo", {angle = "eye_level"}),                                      -- 34.2 Leo didn't blink
			med("Leo", {angle = "low"}),                                              -- 34.3 he counted under his breath
			close("Leo", {angle = "three_quarter", move_strength = 0.3}),             -- 34.4 "Twelve. Twelve. Twelve."
		}}, AFTER),
	[35] = L({
		setup = function(K, S) stageH(K, {fake = true, pass = true, feet = HX(22.5) + V3(0, 0.9, 0), at = {Sam = {HX(25.5), HX(0, 0)}, Leo = {HX(22.5), HX(0, 0)}, Juno = {HX(27, 1.6), HX(22.5)}}}); K.face("Juno", "suspicious", 0); K.face("Leo", "blank", 0); K.pose("Leo", "stiff", 0); K.face("Sam", "worried", 0) end,
		run = function(K, S) cue(K, S, "Juno", 2.4, nil, "scared") end,
		beats = {
			med("Juno", {angle = "three_quarter"}),                                   -- 35.1 Juno met us at the door
			ins("FeetMark", V3(0.3, 0.3, 1), {dist = 3.2}),   -- 35.2 she looked at his sneakers
			ins("FeetMark", V3(0.3, 0.25, 1), {dist = 2.0}),   -- 35.3 grey. dusty.
			close("Juno", {angle = "low"}),                                           -- 35.4 "That's not Leo's laugh."
		}}, AFTER),
	[36] = L({
		setup = function(K, S) stageH(K, {pass = true, at = {Sam = {HX(25.5), HX(0, 0)}}}); K.face("Sam", "worried", 0) end,
		run = function(K, S) cue(K, S, "Sam", 1.0, nil, "blank", "straight") end,
		beats = { close("Sam", {angle = "three_quarter", move_strength = 0.25}) }}, AFTER),   -- 36.1 I told myself she was wrong

	---------------------------------------------------------------- 37-40 HOME: THE STAIRS
	[37] = L({
		setup = function(K, S)
			sunOff(); for _, c in ipairs(workspace.FX:GetChildren()) do c:Destroy() end
			K.only("Mom", "Sam")
			K.place("Mom", Kt(3.6, 0.6), Kt(-5, 0.6)); K.place("Sam", LK.S(9.6, 0), LK.S(-9, 0))
			K.face("Mom", "smile", 0); K.face("Sam", "neutral", 0)
		end,
		run = function(K, S)
			cue(K, S, "Mom", 1.2, "beckon", "smile")
			walk(K, S, 1.6, "Sam", LK.S(-4.6, 0), 3.6)
		end,
		beats = {
			med("Mom", {angle = "three_quarter"}),                                    -- 37.1 that night, Mom called from the kitchen
			insAt(LK.S(3, 0) + V3(0, 5.2, 0), V3(0, 0.5, 1), {dist = 6}),                  -- 37.2 "Dinner, Sam!" I counted the stairs going down. twelve
		}}, CALM),
	[38] = L({
		setup = function(K, S)
			sunOff(); for _, c in ipairs(workspace.FX:GetChildren()) do c:Destroy() end
			K.only("Sam"); K.place("Sam", LK.S(-6.2, 0), LK.S(-19, 0)); K.face("Sam", "worried", 0)
		end,
		run = function(K, S)
			walk(K, S, 0.1, "Sam", LK.S(-12.4, 1.0), 3)
			cue(K, S, "Sam", 1.6, nil, "scared", "flinch")
		end,
		beats = { insAt(LK.S(-10.2, 0) + V3(0, 1.2, 0), V3(0.2, 0.6, 1), {dist = 3.4}) }}, AFTER),   -- 38.1 at the bottom, a thirteenth step. it creaked
	[39] = L({
		setup = function(K, S)
			sunOff(); for _, c in ipairs(workspace.FX:GetChildren()) do c:Destroy() end
			K.only("Sam"); K.place("Sam", LK.S(-12.4, 1.2), LK.S(-19, 0)); K.face("Sam", "scared", 0); K.pose("Sam", "straight", 0)
		end,
		run = function(K, S) S.at(math.max(0, S.ev("wall_knock")), function() LK.knock() end); cue(K, S, "Sam", 1.4, nil, "scared", "flinch") end,
		beats = {
			med("Sam", {angle = "three_quarter"}),                                    -- 39.1 Leo's voice, from inside the
			insAt(LK.S(-19.4, 0) + V3(0, 3.4, 0), V3(1, 0.2, 0.5), {dist = 9}),         -- 39.2 wall. soft knocking
			close("Sam", {angle = "low"}),                                            -- 39.3 "Sam? I'm still counting."
		}}, AFTER),
	[40] = L({
		setup = function(K, S)
			sunOff(); for _, c in ipairs(workspace.FX:GetChildren()) do c:Destroy() end
			K.only("Sam"); K.place("Sam", LK.S(-12.4, 1.2), LK.S(-19, 0)); K.face("Sam", "blank", 0); K.pose("Sam", "straight", 0)
		end,
		run = function(K, S) S.at(1.2, function() LK.knock() end) end,
		beats = {
			full("Sam", {angle = "high"}),                                            -- 40.1 never count past twelve
			full("Sam", {angle = "low", move = "pull_out"}),                          -- 40.2 not lockers. not stairs
			close("Sam", {angle = "dutch", move_strength = 0.3}),                     -- 40.3 not friends
		}}, AFTER),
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
