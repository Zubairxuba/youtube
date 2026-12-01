-- "Roll Call" (all 38 lines, ~1:44). Room Nine (RC.lua) for lines 1-34 + 38, the kitchen for 35-37.
-- AI cast: Sam, Leo, Juno (students, seated at the 3 desks), PaleMan = Mr. Grey (stands behind the teacher desk), Mom.
-- MOOD TRACK: uneasy hook (1) -> calm roll call (2-9) -> uneasy (10-26) -> scare (27-33) -> calm kitchen (35-37) -> aftermath (38).
-- Seated actors play POSES + faces only (an emote would stop the sit clip and drop them out of the chair). Standing actors use K.anim.
-- Staging: students face the board (-z); Mr. Grey faces the class (+z); the camera lands in front of whoever it films.
local V3 = Vector3.new
local RS = game:GetService("ReplicatedStorage")
local RC = require(RS:WaitForChild("RC"))
local R, Kt = RC.R, RC.Kt

local G, GLOOK = R(0, -11.8), R(0, 10)           -- Mr. Grey behind the teacher desk, facing the class
local function board(x) return R(x, -20) end      -- look point: toward the whiteboard (students)
local LUNCH = {Juno = R(-4.6, -3.2), Sam = R(4.6, -3.2)}
local SAMB = R(2.2, -11.8)                         -- Sam behind the teacher desk (lines 23-26), facing the class: the camera lands in the open room, the clipboard lies in front of him
local SAMSTAND = R(9.8, -1.6)                      -- Sam standing beside his desk (lines 29-33), 3.8 studs aside from his nameplate

-- no sun disc / glow in the room (user feedback 2026-11-24)
local function sunOff()
	local L = game:GetService("Lighting")
	local sky = L:FindFirstChildOfClass("Sky"); if sky then sky.CelestialBodiesShown = false end
	local sr = L:FindFirstChildOfClass("SunRaysEffect"); if sr then sr.Intensity = 0 end
end

-- generic stage: o.sit = {"Juno",...} sit at their desks; o.at = {Name = {pos, look}} stands; o.grey = true puts Mr. Grey behind his desk
local function stage(K, o)
	sunOff()
	for _, c in ipairs(workspace.FX:GetChildren()) do c:Destroy() end
	local names = {}
	for _, n in ipairs(o.sit or {}) do names[#names + 1] = n end
	for n in pairs(o.at or {}) do names[#names + 1] = n end
	if o.grey then names[#names + 1] = "PaleMan" end
	K.only(table.unpack(names))
	for _, n in ipairs(o.sit or {}) do K.sit(n, RC.seat(n), board(RC.DESK[n])) end
	for n, p in pairs(o.at or {}) do K.place(n, p[1], p[2]) end
	if o.grey then K.place("PaleMan", G, GLOOK); K.pose("PaleMan", "straight", 0) end
	RC.board(o.board or "MR. GREY")
	RC.plateNow("Leo", o.leo or "LEO PARK"); RC.plateNow("Sam", o.sam or "SAM COLE")
	RC.page(o.page or "roll")
	RC.photo(o.photo or "LEO PARK")
	RC.bowl(false)
end
local ALL = {"Juno", "Leo", "Sam"}
local function cue(K, S, who, t, anim, face, pose)
	S.at(math.max(0, t), function()
		if anim then K.anim(who, anim, 0.15) end
		if face then K.face(who, face, 0.25) end
		if pose then K.pose(who, pose ~= "none" and pose or nil, 0.3) end
	end)
end
local function walk(K, S, t, who, to, speed) S.at(t, function() task.spawn(K.walk, who, to, speed or 7) end) end

-- camera helpers (beats are plain tables: they also run on the camera client)
local function X(t, extra) for k, v in pairs(extra or {}) do t[k] = v end return t end
local function close(a, e) return X({frame = "close", actor = a}, e) end
local function med(a, e) return X({frame = "medium", actor = a}, e) end
local function two(a, b, e) return X({frame = "medium", actors = {a, b}}, e) end
local function full(a, e) return X({frame = "full", actor = a}, e) end
local function wide(e) return X({frame = "wide", actors = ALL}, e) end
local function ins(focus, from, e) return X({frame = "insert", focus = focus, from = from, move = "push_in"}, e) end
local TOP = V3(0, 1, 0.25)            -- camera above the clipboard (page text reads from the +z side)
local PLATE = V3(0, 0.25, -1)         -- camera side of a nameplate (front = -z)
local BOARD = V3(0, 0.1, 1)           -- whiteboard faces +z
local PHOTO = V3(-1, 0.1, 0)          -- the photo faces -x
local BOWL = V3(0, 1, -0.6)

local function L(t, e) for k, v in pairs(e or {}) do t[k] = v end return t end
local CALM, UNEASY, SCARE, AFTER = {look = "calm"}, {look = "uneasy"}, {look = "scare"}, {look = "aftermath"}

-- quoted speech: {who, seconds after the shot starts, duration, lip-sync clip} (studio/lips.py, made by projects/roll-call/quotes.py)
local TALK = {
	[4] = {{"PaleMan", 1.29, 0.76, "rc4_1"}, {"Juno", 2.05, 0.26, "rc4_2"}},
	[5] = {{"PaleMan", 0.10, 0.56, "rc5_1"}, {"Leo", 0.66, 0.40, "rc5_2"}},
	[6] = {{"PaleMan", 0.12, 0.72, "rc6_1"}, {"Sam", 1.09, 0.27, "rc6_2"}},
	[7] = {{"PaleMan", 0.80, 0.40, "rc7_1"}},
	[9] = {{"PaleMan", 1.03, 1.83, "rc9_1"}},
	[10] = {{"Sam", 0.13, 0.55, "rc10_1"}},
	[11] = {{"Leo", 0.15, 0.37, "rc11_1"}},
	[13] = {{"PaleMan", 0.13, 0.52, "rc13_1"}},
	[15] = {{"Leo", 0.71, 0.87, "rc15_1"}},
	[16] = {{"PaleMan", 0.13, 1.00, "rc16_1"}},
	[17] = {{"Juno", 1.62, 0.66, "rc17_1"}},
	[18] = {{"Sam", 0.10, 1.28, "rc18_1"}, {"Juno", 1.38, 0.44, "rc18_2"}},
	[21] = {{"Leo", 0.11, 0.29, "rc21_1"}, {"Leo", 0.63, 1.70, "rc21_2"}},
	[27] = {{"PaleMan", 1.91, 0.75, "rc27_1"}},
	[29] = {{"Sam", 1.79, 0.40, "rc29_1"}},
	[30] = {{"PaleMan", 0.87, 0.51, "rc30_1"}},
	[32] = {{"Leo", 0.62, 0.25, "rc32_1"}},
	[35] = {{"Mom", 1.82, 0.61, "rc35_1"}},
	[37] = {{"Sam", 0.10, 0.39, "rc37_1"}},
}

local SPEC = {
	SET_KEEP = {"RoomNine", "KitchenRC"},

	---------------------------------------------------------------- 1 HOOK (cold open: Leo's nameplate flips to DANA PIKE)
	[1] = L({beat = "hook",
		setup = function(K, S)
			stage(K, {sit = ALL, grey = true, board = "ROOM NINE"})
			K.face("PaleMan", "smile", 0); K.face("Leo", "brows", 0); K.face("Sam", "worried", 0); K.face("Juno", "neutral", 0)
		end,
		run = function(K, S)
			S.at(0.25, function() RC.plate("Leo", "DANA PIKE") end)
			cue(K, S, "Leo", 2.4, nil, "stare", "straight")
			cue(K, S, "Sam", 1.9, nil, "scared")
		end,
		beats = {
			ins("NP_Leo", PLATE, {dist = 1.3}),                                      -- 1.1 in Room Nine (the plate flips)
			med("PaleMan", {angle = "low"}),                                          -- 1.2 when the substitute calls a name nobody
			close("Sam", {angle = "three_quarter"}),                                  -- 1.3 knows, never say here
			ins("Clipboard", TOP, {dist = 1.5}),                                      -- 1.4 whoever does is never called
			close("Leo", {angle = "low"}),                                            -- 1.5 by their own name again
		}}, UNEASY),

	---------------------------------------------------------------- 2-9 ROLL CALL
	[2] = L({
		setup = function(K, S) stage(K, {sit = ALL, board = "ROOM NINE"}); K.face("Sam", "neutral", 0); K.face("Leo", "smile", 0); K.face("Juno", "smile", 0) end,
		run = function(K, S) cue(K, S, "Leo", 0.8, nil, nil, "none") end,
		beats = {
			full("Juno", {angle = "high"}),                                             -- 2.1 Room Nine is the smallest class at Birch Street
			ins("Desk_Leo", V3(0.4, 0.5, -1), {dist = 2.3, angle = "low"}),           -- 2.2 three desks, three of us
		}}, CALM),
	[3] = L({
		setup = function(K, S) stage(K, {sit = ALL, grey = true, board = "OUT: MRS. PATEL"}); K.face("PaleMan", "neutral", 0) end,
		run = function(K, S)
			S.at(1.25, function() RC.board("SUB: MR. GREY") end)
			cue(K, S, "PaleMan", 2.9, nil, "smile")
		end,
		beats = {
			ins("Whiteboard", BOARD, {dist = 1.3}),                                   -- 3.1 Mrs. Patel was out sick
			med("PaleMan", {angle = "low"}),                                          -- 3.2 the sub was Mr.
			full("PaleMan", {angle = "eye_level"}),                                   -- 3.3 Grey. Grey suit.
			close("PaleMan", {angle = "low"}),                                        -- 3.4 clipboard, a smile that never moved
		}}, CALM),
	[4] = L({
		setup = function(K, S) stage(K, {sit = ALL, grey = true}); K.face("PaleMan", "smile", 0); K.face("Juno", "neutral", 0) end,
		run = function(K, S) cue(K, S, "Juno", 2.0, nil, "smile", "reach") end,
		beats = {
			med("PaleMan", {angle = "three_quarter"}),                                -- 4.1 he took roll, slowly / "Juno Reyes."
			close("Juno", {angle = "three_quarter"}),                                 -- 4.2 "Here."
		}}, CALM),
	[5] = L({
		setup = function(K, S) stage(K, {sit = ALL, grey = true}); K.face("Leo", "laugh", 0) end,
		run = function(K, S) cue(K, S, "Leo", 0.5, nil, "laugh", "handup") end,
		beats = { close("Leo", {angle = "low"}) }}, CALM),                           -- 5.1 "Leo Park." "Here, sir!"
	[6] = L({
		setup = function(K, S) stage(K, {sit = ALL, grey = true}); K.face("Sam", "neutral", 0) end,
		run = function(K, S) cue(K, S, "Sam", 0.9, nil, "worried", "holdup") end,
		beats = { med("Sam", {angle = "three_quarter"}) }}, CALM),                   -- 6.1 "Sam Cole." I said here
	[7] = L({
		setup = function(K, S) stage(K, {sit = ALL, grey = true}); K.face("PaleMan", "smile", 0) end,
		run = function(K, S) cue(K, S, "PaleMan", 0.3, nil, "stare") end,
		beats = { close("PaleMan", {angle = "low", move_strength = 0.2}) }}, UNEASY), -- 7.1 then he stopped. "Dana Pike."
	[8] = L({
		setup = function(K, S) stage(K, {sit = ALL}); K.face("Juno", "worried", 0); K.face("Sam", "worried", 0); K.face("Leo", "neutral", 0) end,
		run = function(K, S) cue(K, S, "Juno", 1.2, nil, "suspicious", "pockets") end,
		beats = {
			med("Leo", {angle = "high"}),                                             -- 8.1 nobody moved
			med("Juno", {angle = "low"}),                                             -- 8.2 there is no Dana Pike in this school
		}}, UNEASY),
	[9] = L({
		setup = function(K, S) stage(K, {sit = ALL, grey = true}); K.face("PaleMan", "smile", 0) end,
		run = function(K, S)
			S.at(0.1, function() RC.tap() end)
			cue(K, S, "PaleMan", 1.0, nil, "grin")
		end,
		beats = {
			ins("Clipboard", TOP, {dist = 1.4}),                                      -- 9.1 he tapped the clipboard
			med("PaleMan", {angle = "low", move_strength = 0.2}),                     -- 9.2 "Dana Pike. Someone is always here for Dana."
		}}, UNEASY),

	---------------------------------------------------------------- 10-16 "HERE!" -> the nameplate flips
	[10] = L({
		setup = function(K, S) stage(K, {sit = ALL}); K.face("Sam", "worried", 0); K.face("Leo", "neutral", 0) end,
		run = function(K, S)
			cue(K, S, "Sam", 0.1, nil, "worried", "reach")
			cue(K, S, "Leo", 0.95, nil, "brows", "none")
		end,
		beats = {
			close("Sam", {angle = "three_quarter"}),                                  -- 10.1 "Leo, don't," I whispered
			close("Leo", {angle = "low"}),                                            -- 10.2 he wiggled his eyebrows
			med("Leo", {angle = "three_quarter"}),                                    -- 10.3 Leo loves a bit
		}}, UNEASY),
	[11] = L({
		setup = function(K, S) stage(K, {sit = ALL}); K.face("Leo", "laugh", 0); K.pose("Leo", "handup", 0.1) end,
		run = function(K, S) cue(K, S, "Leo", 0.1, nil, "laugh", "handup") end,
		beats = { close("Leo", {angle = "dutch", move_strength = 0.3}) }}, UNEASY),  -- 11.1 "Here!"
	[12] = L({
		setup = function(K, S) stage(K, {sit = ALL, grey = true, page = "dana"}); K.face("PaleMan", "grin", 0) end,
		run = function(K, S)
			S.at(0.95, function() RC.page("tick") end)
			cue(K, S, "Leo", 0.2, nil, "smile", "none")
		end,
		beats = {
			ins("Clipboard", TOP, {dist = 1.4}),                                      -- 12.1 the pen scratched a checkmark
			med("PaleMan", {angle = "low"}),                                          -- 12.2 slow. Like a claw
		}}, UNEASY),
	[13] = L({
		setup = function(K, S) stage(K, {sit = ALL, grey = true, page = "tick"}); K.face("PaleMan", "grin", 0) end,
		run = function(K, S) end,
		beats = { close("PaleMan", {angle = "three_quarter", move_strength = 0.25}) }}, UNEASY), -- 13.1 "Thank you, Dana."
	[14] = L({
		setup = function(K, S) stage(K, {sit = ALL, page = "tick"}); K.face("Leo", "smile", 0) end,
		run = function(K, S) S.at(math.max(0, S.ev("flip_2") - 0.1), function() RC.plate("Leo", "DANA PIKE") end) end,
		beats = {
			ins("NP_Leo", PLATE, {dist = 2.2, angle = "eye_level"}),                  -- 14.1 the nameplate on Leo's desk flipped
			ins("NP_Leo", V3(0.3, 0.1, -1), {dist = 1.2}),                            -- 14.2 Leo Park. Then Dana Pike.
		}}, UNEASY),
	[15] = L({
		setup = function(K, S) stage(K, {sit = ALL, leo = "DANA PIKE", page = "tick"}); K.face("Leo", "laugh", 0) end,
		run = function(K, S)
			cue(K, S, "Leo", 0.1, nil, "laugh", "none")
			cue(K, S, "Leo", 0.7, nil, "suspicious", "none")
		end,
		beats = {
			med("Leo", {angle = "three_quarter"}),                                    -- 15.1 Leo laughed. "Funny,
			med("Leo", {angle = "high"}),                                             -- 15.2 sir. I'm Leo."
		}}, UNEASY),
	[16] = L({
		setup = function(K, S) stage(K, {sit = ALL, grey = true, leo = "DANA PIKE", page = "tick"}); K.face("PaleMan", "grin", 0); K.face("Leo", "suspicious", 0) end,
		run = function(K, S) S.at(1.2, function() K.face("Leo", "blank", 0.4); K.pose("Leo", "straight", 0.4) end) end,
		beats = {
			close("PaleMan", {angle = "three_quarter"}),                              -- 16.1 "Sit down, Dana."
			close("Leo", {angle = "eye_level"}),                                      -- 16.2 and Leo sat
		}}, UNEASY),

	---------------------------------------------------------------- 17-26 LUNCH (Mr. Grey is away; Leo sits blank at his desk)
	[17] = L({
		setup = function(K, S)
			stage(K, {sit = {"Leo"}, at = {Juno = {LUNCH.Juno, R(0, 3)}, Sam = {LUNCH.Sam, R(0, 3)}}, leo = "DANA PIKE", page = "tick"})
			K.face("Leo", "blank", 0); K.pose("Leo", "straight", 0); K.face("Juno", "suspicious", 0); K.face("Sam", "worried", 0)
		end,
		run = function(K, S)
			S.at(0.4, function() K.anim("Juno", "point2", 0.15) end)
			cue(K, S, "Juno", 1.5, nil, "suspicious")
		end,
		beats = {
			med("Juno", {angle = "three_quarter"}),                                   -- 17.1 at lunch, Juno pointed at him
			med("Juno", {angle = "low", move_strength = 0.25}),                       -- 17.2 "Who's the new kid?"
		}}, UNEASY),
	[18] = L({
		setup = function(K, S)
			stage(K, {sit = {"Leo"}, at = {Juno = {LUNCH.Juno, R(0, 3)}, Sam = {LUNCH.Sam, R(0, 3)}}, leo = "DANA PIKE", page = "tick"})
			K.face("Leo", "blank", 0); K.pose("Leo", "straight", 0); K.face("Sam", "scared", 0); K.face("Juno", "suspicious", 0)
		end,
		run = function(K, S)
			S.at(0.1, function() K.anim("Sam", "louder", 0.15) end)
			cue(K, S, "Juno", 1.4, "confused", "suspicious")
		end,
		beats = {
			med("Sam", {angle = "high"}),                                             -- 18.1 "That's Leo! Leo Park!"
			close("Juno", {angle = "three_quarter"}),                                 -- 18.2 "Who's Leo?"
		}}, UNEASY),
	[19] = L({
		setup = function(K, S)
			stage(K, {at = {Sam = {R(10.5, -5.5), R(16.3, 0)}, Juno = {R(10.5, 5.5), R(16.3, 0)}}, leo = "DANA PIKE", page = "tick", photo = "LEO PARK"})
			K.face("Sam", "worried", 0); K.face("Juno", "neutral", 0)
		end,
		run = function(K, S) S.at(math.max(0, S.ev("label_sting") - 0.35), function() RC.photo("DANA PIKE") end) end,
		beats = {
			ins("PhotoRC", PHOTO, {dist = 1.3, move = "tilt_up"}),                    -- 19.1 on the wall
			med("Sam", {angle = "low"}),                                              -- 19.2 our class photo
			ins("PhotoLabel", PHOTO, {dist = 1.2, angle = "high"}),                                   -- 19.3 Leo's face. The label under it: Dana Pike.
		}}, UNEASY),
	[20] = L({
		setup = function(K, S)
			stage(K, {sit = {"Leo"}, leo = "DANA PIKE", page = "tick", photo = "DANA PIKE"})
			K.face("Leo", "blank", 0); K.pose("Leo", "straight", 0)
		end,
		run = function(K, S) cue(K, S, "Leo", 1.6, nil, "worried", "none") end,
		beats = {
			close("Leo", {angle = "high"}),                                           -- 20.1 Leo stared at his hands like they belonged
			med("Leo", {angle = "low"}),                                              -- 20.2 to somebody else
		}}, UNEASY),
	[21] = L({
		setup = function(K, S)
			stage(K, {sit = {"Leo"}, at = {Sam = {LUNCH.Sam, R(0, 3)}}, leo = "DANA PIKE", page = "tick", photo = "DANA PIKE"})
			K.face("Leo", "worried", 0); K.face("Sam", "worried", 0)
		end,
		run = function(K, S) cue(K, S, "Sam", 1.2, "cower", "scared") end,
		beats = {
			close("Leo", {angle = "three_quarter"}),                                  -- 21.1 "Sam," he said. "How do I know your
			med("Sam", {angle = "low"}),                                              -- 21.2 name... but not mine?"
		}}, UNEASY),
	[22] = L({
		setup = function(K, S)
			stage(K, {sit = {"Leo"}, at = {Sam = {SAMB, GLOOK}}, leo = "DANA PIKE", page = "tick", photo = "DANA PIKE"})
			K.face("Leo", "blank", 0); K.pose("Leo", "straight", 0); K.face("Sam", "worried", 0); K.pose("Sam", "reach", 0.3)
		end,
		run = function(K, S) S.at(1.2, function() K.pose("Sam", "none", 0.3) end) end,
		beats = { med("Sam", {angle = "high"}) }}, UNEASY),                        -- 22.1 Mr. Grey's clipboard sat on his desk. I grabbed it.
	[23] = L({
		setup = function(K, S)
			stage(K, {sit = {"Leo"}, at = {Sam = {SAMB, GLOOK}}, leo = "DANA PIKE", page = "tick", photo = "DANA PIKE"})
			K.face("Leo", "blank", 0); K.pose("Leo", "straight", 0); K.face("Sam", "worried", 0); K.pose("Sam", "reach", 0.3)
		end,
		run = function(K, S) cue(K, S, "Sam", 3.4, nil, "scared", "none") end,
		beats = {
			med("Sam", {angle = "high"}),                                             -- 23.1 page after page
			ins("Clipboard", TOP, {dist = 1.4}),                                      -- 23.2 the same
			ins("Clipboard", V3(0.4, 0.8, 0.3), {dist = 1.0, angle = "low"}),         -- 23.3 name. Dana Pike. Checked present.
			med("Sam", {angle = "eye_level"}),                                         -- 23.4 every year. Every class.
		}}, UNEASY),
	[24] = L({
		setup = function(K, S)
			stage(K, {sit = {"Leo"}, at = {Sam = {SAMB, GLOOK}}, leo = "DANA PIKE", page = "crossed", photo = "DANA PIKE"})
			K.face("Leo", "blank", 0); K.pose("Leo", "straight", 0); K.face("Sam", "scared", 0); K.pose("Sam", "reach", 0)
		end,
		run = function(K, S) end,
		beats = {
			ins("Clipboard", TOP, {dist = 1.3}),                                      -- 24.1 and beside each Dana
			ins("Clipboard", V3(0.3, 0.9, 0.2), {dist = 1.0}),                        -- 24.2 a name crossed
			ins("Clipboard", V3(-0.3, 0.8, 0.3), {dist = 0.9, angle = "low"}),        -- 24.3 out. Tim. Priya.
			med("Sam", {angle = "high"}),                                             -- 24.4 Marcus. And at the bottom,
			ins("Clipboard", TOP, {dist = 0.8}),                                      -- 24.5 still wet: Leo.
		}}, UNEASY),
	[25] = L({
		setup = function(K, S)
			stage(K, {sit = {"Leo"}, at = {Sam = {SAMB, GLOOK}}, leo = "DANA PIKE", page = "crossed", photo = "DANA PIKE"})
			K.face("Leo", "blank", 0); K.pose("Leo", "straight", 0); K.face("Sam", "scared", 0)
		end,
		run = function(K, S) cue(K, S, "Sam", 1.2, "cower", "scared") end,
		beats = {
			med("Sam", {angle = "high"}),                                             -- 25.1 he doesn't need a kid
			full("Leo", {angle = "low"}),                                             -- 25.2 he needs someone to say here
		}}, UNEASY),
	[26] = L({
		setup = function(K, S)
			stage(K, {sit = {"Leo"}, at = {Sam = {SAMB, GLOOK}}, leo = "DANA PIKE", page = "crossed", photo = "DANA PIKE"})
			K.face("Leo", "blank", 0); K.pose("Leo", "straight", 0); K.face("Sam", "worried", 0)
		end,
		run = function(K, S) walk(K, S, 0.2, "Sam", R(6.0, -3.0), 7) end,
		beats = {
			full("Sam", {move = "track", angle = "three_quarter"}),                   -- 26.1 and a Dana only goes home when somebody else
			close("Leo", {angle = "low"}),                                            -- 26.2 says it instead
		}}, UNEASY),

	---------------------------------------------------------------- 27-34 THE SWAP
	[27] = L({
		setup = function(K, S)
			stage(K, {sit = ALL, grey = true, leo = "DANA PIKE", page = "crossed", photo = "DANA PIKE"})
			K.face("PaleMan", "grin", 0); K.face("Leo", "blank", 0); K.pose("Leo", "straight", 0); K.face("Sam", "worried", 0); K.face("Juno", "neutral", 0)
		end,
		run = function(K, S) cue(K, S, "Leo", 1.8, nil, "scared", "flinch") end,
		beats = {
			med("Sam", {angle = "high"}),                                             -- 27.1 last bell
			med("PaleMan", {angle = "low", move_strength = 0.2}),                     -- 27.2 Mr. Grey lifted his pen
			close("Leo", {angle = "low"}),                                            -- 27.3 "Dana Pike."
		}}, SCARE),
	[28] = L({
		setup = function(K, S)
			stage(K, {sit = ALL, grey = true, leo = "DANA PIKE", page = "crossed", photo = "DANA PIKE"})
			K.face("PaleMan", "grin", 0); K.face("Leo", "scared", 0); K.pose("Leo", "flinch", 0); K.face("Sam", "scared", 0); K.face("Juno", "scared", 0)
		end,
		run = function(K, S) S.at(0.2, function() K.face("Leo", "scared", 0.1); K.talk("Leo", 1.0) end) end,
		beats = {
			close("Leo", {angle = "low", move_strength = 0.3}),                       -- 28.1 Leo's mouth opened
			med("Juno", {angle = "high"}),                                            -- 28.2 nothing came out
		}}, SCARE),
	[29] = L({
		setup = function(K, S)
			stage(K, {sit = ALL, grey = true, leo = "DANA PIKE", page = "crossed", photo = "DANA PIKE"})
			K.face("PaleMan", "grin", 0); K.face("Leo", "scared", 0); K.pose("Leo", "flinch", 0); K.face("Sam", "scared", 0); K.face("Juno", "scared", 0)
			K.pose("Sam", "lookback", 0)
		end,
		run = function(K, S)
			S.at(0.9, function() K.pose("Sam", "none", 0.3) end)
			S.at(1.45, function()   -- "I stood up": Sam rises beside his desk
				K.place("Sam", SAMSTAND, board(9.8)); K.face("Sam", "worried", 0.2); K.pose("Sam", "straight", 0.3)
			end)
		end,
		beats = {
			med("Sam", {angle = "three_quarter"}),                                    -- 29.1 I looked at Juno. I looked at
			full("Sam", {angle = "low", move_strength = 0.2}),                        -- 29.2 Leo. I stood up. "Here."
		}}, SCARE),
	[30] = L({
		setup = function(K, S)
			stage(K, {sit = {"Juno", "Leo"}, at = {Sam = {SAMSTAND, board(9.8)}}, grey = true, leo = "DANA PIKE", page = "crossed", photo = "DANA PIKE"})
			K.face("PaleMan", "grin", 0); K.face("Leo", "scared", 0); K.face("Juno", "scared", 0); K.face("Sam", "blank", 0)
		end,
		run = function(K, S) end,
		beats = { med("PaleMan", {angle = "three_quarter", move_strength = 0.2}) }}, SCARE),   -- 30.1 the pen scratched. "Thank you, Dana."
	[31] = L({
		setup = function(K, S)
			stage(K, {sit = {"Juno", "Leo"}, at = {Sam = {SAMSTAND, board(9.8)}}, leo = "DANA PIKE", sam = "SAM COLE", page = "crossed", photo = "DANA PIKE"})
			K.face("Leo", "scared", 0); K.face("Juno", "scared", 0); K.face("Sam", "blank", 0)
		end,
		run = function(K, S) S.at(math.max(0, S.ev("flip_3") - 0.1), function() RC.plate("Sam", "DANA PIKE") end) end,
		beats = {
			ins("NP_Sam", PLATE, {dist = 2.2}),                                       -- 31.1 my nameplate flipped
			ins("NP_Sam", V3(-0.3, 0.1, -1), {dist = 1.2, angle = "low"}),            -- 31.2 Sam Cole. Then Dana Pike.
		}}, SCARE),
	[32] = L({
		setup = function(K, S)
			stage(K, {sit = {"Juno", "Leo"}, at = {Sam = {SAMSTAND, board(9.8)}}, leo = "DANA PIKE", sam = "DANA PIKE", page = "crossed", photo = "DANA PIKE"})
			K.face("Leo", "scared", 0); K.face("Juno", "worried", 0); K.face("Sam", "blank", 0)
		end,
		run = function(K, S)
			S.at(1.3, function() RC.plate("Leo", "LEO PARK"); RC.photo("LEO PARK") end)
			cue(K, S, "Leo", 0.1, nil, "scared", "none")
			cue(K, S, "Leo", 2.2, nil, "smile")
			cue(K, S, "Juno", 2.9, nil, "smile")
			cue(K, S, "Juno", 4.4, "haha", "laugh")
		end,
		beats = {
			close("Leo", {angle = "three_quarter"}),                                  -- 32.1 Leo gasped. "Sam?"
			ins("NP_Leo", PLATE, {dist = 1.8}),                                       -- 32.2 his nameplate said Leo Park again
			med("Leo", {angle = "low"}),                                              -- 32.3 he remembered
			med("Juno", {angle = "three_quarter"}),                                   -- 32.4 Juno remembered
			close("Leo", {angle = "high"}),                                            -- 32.5 everybody remembered Leo
		}}, SCARE),
	[33] = L({
		setup = function(K, S)
			stage(K, {sit = {"Juno", "Leo"}, at = {Sam = {SAMSTAND, board(9.8)}}, leo = "LEO PARK", sam = "DANA PIKE", page = "crossed", photo = "LEO PARK"})
			K.face("Leo", "smile", 0); K.face("Juno", "smile", 0); K.face("Sam", "sad", 0)
		end,
		run = function(K, S) cue(K, S, "Sam", 0.3, nil, "sad", "pockets") end,
		beats = { close("Sam", {angle = "dutch", move_strength = 0.3}) }}, UNEASY),   -- 33.1 nobody remembered me
	[34] = L({
		setup = function(K, S)
			stage(K, {sit = {"Juno", "Leo"}, at = {Sam = {SAMSTAND, board(9.8)}}, grey = true, leo = "LEO PARK", sam = "DANA PIKE", page = "crossed", photo = "LEO PARK"})
			K.face("PaleMan", "neutral", 0); K.face("Sam", "sad", 0)
			K.place("Mom", Kt(3.6, 0.6), Kt(-5, 0.6))   -- pre-staged in the kitchen for line 35
		end,
		run = function(K, S) S.at(1.05, function() K.face("PaleMan", "grin", 0.8) end) end,
		beats = {
			med("Sam", {angle = "high"}),                                             -- 34.1 for the first time
			close("PaleMan", {angle = "low", move_strength = 0.3}),                   -- 34.2 Mr. Grey's smile moved
		}}, AFTER),

	---------------------------------------------------------------- 35-37 MONDAY MORNING (the kitchen)
	[35] = L({
		setup = function(K, S)
			sunOff(); for _, c in ipairs(workspace.FX:GetChildren()) do c:Destroy() end
			K.only("Sam", "Mom")
			K.sit("Sam", Kt(0, 3.6) + V3(0, 2.4, 0), Kt(0, -10)); K.place("Mom", Kt(3.6, 0.6), Kt(-5, 0.6))
			RC.bowl(false); K.face("Sam", "neutral", 0); K.face("Mom", "smile", 0); K.pose("Sam", "straight", 0)
		end,
		run = function(K, S)
			S.at(1.0, function() RC.bowl(true); K.pose("Mom", "reach", 0.25) end)
			S.at(1.6, function() K.pose("Mom", "none", 0.25) end)
		end,
		beats = {
			full("Sam", {angle = "high"}),                                            -- 35.1 Monday morning
			ins("Bowl", BOWL, {dist = 1.5}),                                          -- 35.2 Mom set a bowl in front of me
			close("Mom", {angle = "three_quarter"}),                                  -- 35.3 "Eat up, Dana."
		}}, CALM),
	[36] = L({
		setup = function(K, S)
			sunOff(); for _, c in ipairs(workspace.FX:GetChildren()) do c:Destroy() end
			K.only("Sam", "Mom")
			K.sit("Sam", Kt(0, 3.6) + V3(0, 2.4, 0), Kt(0, -10)); K.place("Mom", Kt(3.6, 0.6), Kt(-5, 0.6))
			RC.bowl(true); K.face("Sam", "worried", 0); K.face("Mom", "smile", 0)
		end,
		run = function(K, S) S.at(1.9, function() K.face("Sam", "blank", 0.5); K.pose("Sam", "straight", 0.5) end) end,
		beats = {
			med("Sam", {angle = "three_quarter"}),                                    -- 36.1 I opened my mouth to correct her
			close("Sam", {angle = "low", move_strength = 0.25}),                      -- 36.2 a small voice that wasn't mine answered first
		}}, CALM),
	[37] = L({
		setup = function(K, S)
			sunOff(); for _, c in ipairs(workspace.FX:GetChildren()) do c:Destroy() end
			K.only("Sam", "Mom")
			K.sit("Sam", Kt(0, 3.6) + V3(0, 2.4, 0), Kt(0, -10)); K.place("Mom", Kt(3.6, 0.6), Kt(-5, 0.6))
			RC.bowl(true); K.face("Sam", "blank", 0); K.pose("Sam", "straight", 0)
		end,
		run = function(K, S) end,
		beats = { close("Sam", {angle = "dutch", move_strength = 0.3}) }}, AFTER),   -- 37.1 "Here."
	[38] = L({
		setup = function(K, S)
			stage(K, {sit = ALL, grey = true, leo = "LEO PARK", sam = "DANA PIKE", page = "tick", photo = "LEO PARK"})
			K.face("Sam", "blank", 0); K.face("Leo", "smile", 0); K.face("Juno", "smile", 0); K.face("PaleMan", "grin", 0)
		end,
		run = function(K, S) S.at(3.2, function() K.pose("Sam", "handup", 0.5) end) end,
		beats = {
			ins("NP_Sam", PLATE, {dist = 1.5}),                                       -- 38.1 so if a substitute calls a name nobody
			med("Sam", {angle = "low"}),                                              -- 38.2 knows, keep your hand down
			med("Sam", {angle = "three_quarter", move_strength = 0.3}),               -- 38.3 mine went up
		}}, AFTER),
}

-- every quoted line: the speaker's mouth follows the voice (lip-sync clip made from the narration)
for line, quotes in pairs(TALK) do
	local spec = SPEC[line]
	local run0 = spec.run
	spec.run = function(K, S)
		for _, q in ipairs(quotes) do
			S.at(q[2], function() K.talk(q[1], q[3], q[4]) end)
		end
		if run0 then run0(K, S) end
	end
end
return SPEC
