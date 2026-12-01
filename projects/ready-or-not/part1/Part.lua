-- "Ready or Not" Part 1 (lines 1-20): the rule, the six hiders, Juno's clues, Ava's turn, the posters, Juno alone at the oak.
-- See ../BRIEF.md. Every line stages itself in setup(); `beats` tables are pure constants (the camera client requires this module too).
local V3 = Vector3.new
local O = require(game:GetService("ReplicatedStorage"):WaitForChild("Spots")).OAK
local TweenService = game:GetService("TweenService")

---------------------------------------------------------------- helpers
local function oak() local s = workspace:FindFirstChild("Set"); return s and s:FindFirstChild("OakPark") end

-- shade door / pool transparency, instant or tweened over dur seconds
local function shade(door, pool, dur)
	local o = oak()
	for _, a in ipairs({ { "ShadeDoor", door }, { "ShadePool", pool } }) do
		local p = o and o:FindFirstChild(a[1])
		if p then
			if dur then TweenService:Create(p, TweenInfo.new(dur), { Transparency = a[2] }):Play() else p.Transparency = a[2] end
		end
	end
end

-- first call of every setup: effects gone, lamps, shade door/pool at rest (or the line's own start values)
local function fresh(K, lights, door, pool)
	K.clearFX(); K.lights(lights); shade(door or 1, pool or 0.82)
end

local function flat(v) return V3(v.X, 0, v.Z) end

-- stand `who` on a registry spot; side = 4 studs per unit across the spot's facing; look overrides the facing point
local function put(K, who, spot, side, face, anim, look)
	local d = flat(spot.look - spot.pos); d = d.Magnitude > 0 and d.Unit or V3(0, 0, 1)
	local off = V3(d.Z, 0, -d.X) * (4 * (side or 0))
	K.place(who, spot.pos + off, look or (spot.look + off))
	K.face(who, face or "neutral", 0); K.anim(who, anim or "idle", 0.1)
end

-- a line-up across a spot, `gap` studs apart, all facing the spot's look
local function row(K, names, spot, gap, face, anims)
	for i, n in ipairs(names) do put(K, n, spot, (i - (#names + 1) / 2) * gap / 4, face, anims and anims[i]) end
end

-- two actors 4 studs apart, centred on the spot, facing each other
local function pair(K, a, b, spot, fa, fb, aa, ab)
	local d = flat(spot.look - spot.pos).Unit
	local s = V3(d.Z, 0, -d.X) * 2
	put(K, a, spot, 0.5, fa, aa, spot.pos - s)
	put(K, b, spot, -0.5, fb, ab, spot.pos + s)
end

-- at story-relative time t: gesture, face, mouth flap
local function cue(K, S, who, t, anim, face, say)
	S.at(math.max(0, t), function()
		if anim then K.anim(who, anim, 0.15) end
		if face then K.face(who, face, 0.3) end
		if say then K.talk(who, say) end
	end)
end

-- Juno's pink button: a tiny part welded to her chest (insert target "JunoButton"); she faces +X in line 10
local function button(K)
	local m = K.actor("Juno")
	local t = m and (m:FindFirstChild("UpperTorso") or m:FindFirstChild("Torso") or m:FindFirstChild("HumanoidRootPart"))
	if not t then return end
	local p = Instance.new("Part")
	p.Name = "JunoButton"; p.Shape = Enum.PartType.Ball; p.Size = V3(0.4, 0.4, 0.4); p.Color = Color3.fromRGB(255, 105, 180)
	p.Material = Enum.Material.SmoothPlastic; p.CanCollide = false; p.CanQuery = false; p.Massless = true
	p.CFrame = t.CFrame * CFrame.new(0, 0.3, -0.7)
	local w = Instance.new("WeldConstraint"); w.Part0 = t; w.Part1 = p; w.Parent = p
	local mod = Instance.new("Model"); mod.Name = "JunoButton"; p.Name = "Bead"; p.Parent = mod; mod.PrimaryPart = p
	mod.Parent = workspace:FindFirstChild("FX") or workspace
end

local SIX = { "Kid1", "Leo", "Sam", "Juno", "Ava", "Kid2" }
local FRONT = { pos = V3(O.oak_front.pos.X, 0, O.oak_front.pos.Z + 4.5), look = O.lawn_oak.look }   -- 4.5 studs in front of the Extra, facing the trunk
local SHOES = CFrame.new(O.oak_front.pos.X, 0.5, O.oak_front.pos.Z - 1.5)                           -- shoe rows at the oak base
local BOARD = V3(236, 0, -75)                                                          -- the poster board, from board_in
local PINKY = { actor = "Sam", off = V3(-2, -0.4, 0) }                                              -- L11: Sam faces -X toward Juno

return {
	---------------------------------------------------------------- 1: HOOK. In our town, if you count one extra hider, never find them. Whoever does is never found again.
	[1] = {
		look = "sunset", clock = 17.6, beat = "hook",
		setup = function(K, S)
			fresh(K, true); K.only("Sam", "Extra")
			K.place("Sam", O.oak_front.pos, O.oak_front.pos + V3(-10, 0, 0))   -- profile, arms on the trunk, eyes shut, counting
			K.face("Sam", "sleepy", 0); K.anim("Sam", "shy", 0.1)
			put(K, "Extra", O.oak_front, 1, "stare", "idle")                    -- right behind her shoulder, staring at the lens
		end,
		run = function(K, S)
			cue(K, S, "Extra", 2.13, nil, "creepy")                             -- "never find them"
			cue(K, S, "Extra", 2.94, nil, "stare")
			cue(K, S, "Sam", 2.94, "cower", "scared")                           -- "never found again": she opens her eyes
		end,
		beats = {
			{ frame = "medium", actors = { "Sam", "Extra" }, side = V3(0, 0, 1), angle = "eye_level", move = "push_in" }, -- Sam profile, the Extra centred behind: the scariest image
			{ frame = "close", actor = "Extra", angle = "low", move = "snap_zoom" },                                      -- "never find them"
			{ frame = "wide", actors = { "Sam", "Extra" }, side = V3(0, 0, 1), angle = "high", move = "pull_out" },       -- "whoever does is never found again"
		},
	},

	---------------------------------------------------------------- 2: So before every game, we count. Six kids. Six hiders. Always.
	[2] = {
		look = "golden", clock = 16.8,
		setup = function(K, S)
			fresh(K, false); K.only(table.unpack(SIX))
			row(K, SIX, O.lawn, 4.4, "smile", { "agree", "happy", "point", "hello", "wave", "haha" })
		end,
		run = function(K, S)
			cue(K, S, "Sam", 1.44, "point", "smile")                            -- "we count six kids"
			cue(K, S, "Juno", 2.65, "agree", "glee"); cue(K, S, "Ava", 2.65, "cheer", "laugh")
		end,
		beats = {
			{ frame = "wide", actor = "Sam", angle = "eye_level" },        -- "so before every game": the six in a row (Sam is mid-row)
			{ frame = "close", actor = "Sam", angle = "three_quarter" },                      -- "we count six kids": finger counting
			{ frame = "medium", actors = { "Juno", "Ava" }, side = V3(0, 0, 1) },             -- "six hiders always"
		},
	},

	---------------------------------------------------------------- 3: At dusk, Mrs. Okafor stands on her porch and counts us too. Out loud.
	[3] = {
		look = "golden", clock = 17.3,
		setup = function(K, S)
			fresh(K, true); K.only("Okafor")
			K.place("Okafor", V3(-43.5, 0.5, 109.5), V3(-43.5, 3, 60))   -- her porch on Birch Street (BRIEF)
			K.face("Okafor", "smile", 0); K.anim("Okafor", "idle", 0.1)
		end,
		run = function(K, S)
			cue(K, S, "Okafor", 1.06, "point", "smile")                   -- counting with her finger
		end,
		beats = {
			{ frame = "wide", actor = "Okafor", angle = "low", move = "push_in" },                 -- "at dusk Mrs": the porch against the sunset sky
			{ frame = "medium", actor = "Okafor", angle = "three_quarter" },                       -- "Okafor stands on her porch and counts us too"
		},
	},

	---------------------------------------------------------------- 4: Since 1987, nineteen kids have found the extra.
	[4] = {
		look = "golden", clock = 16.9,
		setup = function(K, S)
			fresh(K, false); K.only("Sam")
			put(K, "Sam", O.board_in, 0, "neutral", "point")
		end,
		run = function(K, S)
			cue(K, S, "Sam", 0.84, "sad", "worried")                      -- "nineteen kids"
		end,
		beats = {
			{ frame = "wide", actor = "Sam", angle = "eye_level", move = "pull_out" },     -- "since 1987": the park
			{ frame = "close", actor = "Sam", angle = "three_quarter" },                   -- "nineteen kids have found the extra"
		},
	},

	---------------------------------------------------------------- 5: Their posters hang on the park gate.
	[5] = {
		look = "golden", clock = 17.0,
		setup = function(K, S)
			fresh(K, false); K.only("Sam")
			K.place("Sam", O.board_in.pos, BOARD); K.face("Sam", "worried", 0); K.anim("Sam", "point", 0.1)
		end,
		run = function(K, S) end,
		beats = {
			{ frame = "insert", focus = "PosterMia", from = V3(0.15, 0.3, -1), span = 10, move = "push_in" },   -- overhead on the 19 posters
		},
	},

	---------------------------------------------------------------- 6: The extra never looks scary. Just a kid behind the old oak. Standing still.
	[6] = {
		look = "golden", clock = 17.1, beat = "scare",
		setup = function(K, S)
			fresh(K, false); K.only("Extra")
			put(K, "Extra", O.oak_front, 0, "stare", "idle")
		end,
		run = function(K, S) end,
		beats = {
			{ frame = "close", actor = "Extra", angle = "eye_level", move = "push_in" },   -- "the extra never looks scary"
			{ frame = "full", actor = "Extra", angle = "low", move = "hold" },             -- "just a kid behind the old oak standing still"
		},
	},

	---------------------------------------------------------------- 7: My best friend Juno moved here two summers ago. She never says why.
	[7] = {
		look = "golden", clock = 16.8,
		setup = function(K, S)
			fresh(K, false); K.only("Juno", "Sam")
			put(K, "Juno", O.bench, 0, "smile", "hello")
			put(K, "Sam", O.bench, 1, "smile", "point")
		end,
		run = function(K, S)
			cue(K, S, "Juno", 2.2, "shrug", "sad")                          -- "she never says why"
			cue(K, S, "Sam", 2.2, "tilt", "worried")
		end,
		beats = {
			{ frame = "medium", actors = { "Juno", "Sam" }, side = V3(-1, 0, 0), angle = "three_quarter" },   -- "my best friend Juno moved here two summers ago"
			{ frame = "close", actor = "Juno", angle = "low" },                                               -- "she never says why"
		},
	},

	---------------------------------------------------------------- 8: She hides in the slide tunnel.
	[8] = {
		look = "golden", clock = 16.9,
		setup = function(K, S)
			fresh(K, false); K.only("Juno")
			put(K, "Juno", O.tunnel, 0, "smirk", "idle")
		end,
		run = function(K, S)
			S.at(0.1, function() task.spawn(K.walk, "Juno", V3(O.tunnel_in.pos.X, 0.5, O.tunnel_in.pos.Z), 9) end)   -- into the tube slide
		end,
		beats = {
			{ frame = "full", actor = "Juno", angle = "three_quarter", move = "track" },
		},
	},

	---------------------------------------------------------------- 9: And when she seeks, she counts to ten slow. Like she's waiting for somebody to arrive.
	[9] = {
		look = "golden", clock = 17.0, beat = "clue",
		setup = function(K, S)
			fresh(K, false); K.only("Juno", "Extra")
			put(K, "Juno", O.lawn_oak, 0, "sleepy", "shy")                   -- eyes shut, facing the oak
			put(K, "Extra", O.oak_front, 0, "stare", "idle")                 -- 17 studs behind her, waiting
		end,
		run = function(K, S)
			cue(K, S, "Juno", 1.16, "agree", "sleepy")                       -- counting, nodding
			cue(K, S, "Juno", 2.46, "sad", "sad")
		end,
		beats = {
			{ frame = "medium", actor = "Juno", angle = "three_quarter" },                   -- "and when she seeks"
			{ frame = "close", actor = "Juno", angle = "eye_level", move = "push_in" },      -- "she counts to ten slow"
			{ frame = "wide", actor = "Extra", angle = "low", move = "hold" },               -- "like she's waiting for somebody to": the Extra, her back in front
		},
	},

	---------------------------------------------------------------- 10: Around her neck, one tiny pink button on a string.
	[10] = {
		look = "golden", clock = 17.1, beat = "clue",
		setup = function(K, S)
			fresh(K, false); K.only("Juno")
			put(K, "Juno", O.tunnel, 0, "neutral", "point")                  -- faces +X
			button(K)
		end,
		run = function(K, S)
			cue(K, S, "Juno", 1.13, "shy", "sad")                            -- "one tiny pink button"
		end,
		beats = {
			{ frame = "close", actor = "Juno", angle = "eye_level" },                                          -- "around her neck"
			{ frame = "insert", focus = "JunoButton", from = V3(1, 0.05, 0), span = 1.4, move = "push_in" },   -- "one tiny pink button on a string"
		},
	},

	---------------------------------------------------------------- 11: Before every game, we hook pinkies. "Ready or not." "I'll find you."
	[11] = {
		look = "golden", clock = 17.2,
		setup = function(K, S)
			fresh(K, false); K.only("Sam", "Juno")
			pair(K, "Sam", "Juno", O.lawn, "smile", "smile", "hello", "hello")
		end,
		run = function(K, S)
			cue(K, S, "Sam", 0.87, "point", "smile"); cue(K, S, "Juno", 0.87, "point", "smile")   -- pinkies out
			cue(K, S, "Sam", 1.74, "cheer", "glee", 0.7)                                          -- "Ready or not."
			cue(K, S, "Juno", 2.48, "wave", "smirk", 0.7)                                         -- "I'll find you."
		end,
		beats = {
			{ frame = "medium", actors = { "Sam", "Juno" }, side = V3(0, 0, 1), angle = "three_quarter" },            -- "before every game"
			{ frame = "insert", at = PINKY, from = V3(0, 0.05, 1), span = 1.8 },                                    -- "we hook pinkies"
			{ frame = "close", actor = "Sam", angle = "three_quarter" },                                              -- "ready or not"
			{ frame = "close", actor = "Juno", angle = "three_quarter" },                                             -- "I'll find you"
		},
	},

	---------------------------------------------------------------- 12: Last Friday, Ava was seeking.
	[12] = {
		look = "sunset", clock = 17.5,
		setup = function(K, S)
			fresh(K, true); K.only("Ava")
			put(K, "Ava", O.lawn_oak, 0, "sleepy", "shy")
		end,
		run = function(K, S)
			cue(K, S, "Ava", 0.85, "agree", "sleepy")                        -- counting
		end,
		beats = {
			{ frame = "wide", actor = "Ava", angle = "eye_level", move = "pull_out" },     -- "last Friday"
			{ frame = "close", actor = "Ava", angle = "three_quarter" },                   -- "Ava was seeking"
		},
	},

	---------------------------------------------------------------- 13: I was in the slide tunnel. Through the gap, I counted shoes at the oak. Seven pairs.
	[13] = {
		look = "sunset", clock = 17.6, beat = "clue",
		setup = function(K, S)
			fresh(K, true); K.only("Sam", "Ava")
			put(K, "Sam", O.tunnel, 0, "worried", "sneaky")
			put(K, "Ava", O.lawn_oak, 0, "sleepy", "shy")
			K.prop("ShoeRow6", SHOES)
		end,
		run = function(K, S)
			cue(K, S, "Sam", 1.18, "point", "worried")                        -- "through the gap I counted shoes"
			S.at(3.05, function()                                             -- "Seven pairs": the grey 7th pair appears
				local r = workspace.FX:FindFirstChild("ShoeRow6"); if r then r:Destroy() end
				K.prop("ShoeRow7", SHOES)
			end)
			cue(K, S, "Sam", 3.11, "cower", "scared")
		end,
		beats = {
			{ frame = "medium", actor = "Sam", angle = "three_quarter" },                                                             -- "I was in the slide tunnel"
			{ frame = "insert", at = { actor = "ShoeRow6", off = V3(0, 0.5, 0) }, from = V3(1, 0.22, 0.1), span = 5 },                                               -- ground level: six pairs of shoes
			{ frame = "insert", at = { actor = "ShoeRow7", off = V3(0, 0.5, 0) }, from = V3(1, 0.22, 0.1), span = 5, move = "snap_zoom" },                          -- "seven pairs"
		},
	},

	---------------------------------------------------------------- 14: Six hiders. Seven pairs. Extra.
	[14] = {
		look = "sunset", clock = 17.7, beat = "scare",
		setup = function(K, S)
			fresh(K, true); K.only("Sam", "Juno", "Extra")
			K.prop("ShoeRow7", SHOES)
			put(K, "Sam", O.tunnel, 0.5, "worried", "point")
			put(K, "Juno", O.tunnel, -0.5, "worried", "sneaky")
			put(K, "Extra", O.oak_front, 1, "stare", "idle")                   -- standing on the grey 7th pair
		end,
		run = function(K, S)
			cue(K, S, "Sam", 1.65, "cower", "scared"); cue(K, S, "Juno", 1.65, "cower", "scared")   -- "Extra"
		end,
		beats = {
			{ frame = "medium", actors = { "Sam", "Juno" }, side = V3(1, 0, 0), angle = "eye_level" },     -- "six hiders"
			{ frame = "insert", at = { actor = "ShoeRow7", off = V3(0, 0.5, 0) }, from = V3(1, 0.22, 0.1), span = 5 },                   -- "seven pairs"
			{ frame = "close", actor = "Extra", angle = "low", move = "snap_zoom" },                        -- "extra": the Extra's face
		},
	},

	---------------------------------------------------------------- 15: We screamed. "Ava, don't look!"
	[15] = {
		look = "dusk", beat = "scare",
		setup = function(K, S)
			fresh(K, true); K.only("Sam", "Juno", "Leo")
			put(K, "Leo", O.tunnel, -1, "scared", "cower")
			put(K, "Sam", O.tunnel, 0, "scared", "getout")
			put(K, "Juno", O.tunnel, 1, "scared", "getout")
		end,
		run = function(K, S)
			cue(K, S, "Sam", 0.75, "point", "shocked", 1.1)                  -- "Ava, don't look!"
			cue(K, S, "Juno", 0.75, "point2", "shocked")
		end,
		beats = {
			{ frame = "full", actors = { "Leo", "Sam", "Juno" }, side = V3(1, 0, 0), angle = "high" },    -- "we screamed"
			{ frame = "close", actor = "Sam", angle = "high", move = "snap_zoom" },                         -- "Ava, don't look"
		},
	},

	---------------------------------------------------------------- 16: She opened her eyes. Walked to the oak. And whispered, "Found you."
	[16] = {
		look = "dusk", beat = "scare",
		setup = function(K, S)
			fresh(K, true); K.only("Ava", "Extra")
			put(K, "Ava", O.lawn_oak, 0, "sleepy", "shy")
			put(K, "Extra", O.oak_front, 0, "stare", "idle")
		end,
		run = function(K, S)
			cue(K, S, "Ava", 0.1, "confused", "stare")                         -- "opened her eyes"
			S.at(0.95, function() task.spawn(K.walk, "Ava", V3(FRONT.pos.X, 0.5, FRONT.pos.Z), 9) end)   -- "walked to the oak"
			cue(K, S, "Ava", 2.45, "point", "creepy", 0.9)                     -- "Found you." (found_ava boom at 2.87)
		end,
		beats = {
			{ frame = "close", actor = "Ava", angle = "three_quarter" },                                        -- "opened her eyes"
			{ frame = "full", actors = { "Ava", "Extra" }, side = V3(1, 0, 0), angle = "eye_level" },           -- "walked to the oak": profile of the approach
			{ frame = "close", actor = "Ava", angle = 30, move = "snap_zoom" },                                  -- "and whispered found you"
		},
	},

	---------------------------------------------------------------- 17: The shade folded around her. Like a door. And Ava was gone.
	[17] = {
		look = "dusk", beat = "scare",
		setup = function(K, S)
			fresh(K, true); K.only("Ava", "Extra")
			put(K, "Ava", FRONT, 0, "shocked", "idle")
			put(K, "Extra", O.oak_front, 0, "stare", "idle")
		end,
		run = function(K, S)
			S.at(S.ev("fold_ava"), function() shade(0.05, 0.35, 0.5) end)                 -- the door opens in the shade
			S.at(0.4, function() task.spawn(K.walk, "Ava", V3(FRONT.pos.X, 0.5, FRONT.pos.Z - 8), 6) end)
			cue(K, S, "Ava", 1.46, nil, "scared")
			S.at(S.ev("gone_ava"), function() K.offstage("Ava"); shade(1, 0.82, 0.8) end)  -- "gone": the door closes, the Extra still stands
		end,
		beats = {
			{ frame = "full", actors = { "Ava", "Extra" }, side = V3(-1, 0, 0), angle = "eye_level" },                       -- "the shade folded around her"
			{ frame = "insert", focus = "ShadeDoor", from = V3(0, 0.05, 1), span = 9, move = "push_in" },                    -- "like a door"
			{ frame = "close", actor = "Extra", angle = -50, move = "hold" },                                                  -- "and Ava was gone"
		},
	},

	---------------------------------------------------------------- 18: That night, I went to the park gate to read the posters.
	[18] = {
		look = "dusk",
		setup = function(K, S)
			fresh(K, true); K.only("Sam")
			put(K, "Sam", O.board_in, 0, "worried", "confused")
		end,
		run = function(K, S) end,
		beats = {
			{ frame = "medium", actor = "Sam", angle = "low", move = "push_in" },
		},
	},

	---------------------------------------------------------------- 19: The newest was two years old. A little girl in a pink raincoat. Missing its top button.
	[19] = {
		look = "dusk", beat = "clue",
		setup = function(K, S)
			fresh(K, true); K.only("Sam")
			K.place("Sam", O.board_in.pos, BOARD); K.face("Sam", "worried", 0); K.anim("Sam", "point", 0.1)
		end,
		run = function(K, S)
			cue(K, S, "Sam", 2.89, "cower", "scared")                          -- "missing its top button"
		end,
		beats = {
			{ frame = "insert", focus = "OldPoster1", from = V3(0.2, 0.2, -1), move = "push_in" },                         -- "the newest was two years old": overhead on the posters
			{ frame = "insert", focus = "PosterMia", from = V3(0, 0.1, -1), move = "push_in" },                             -- "a little girl in a pink raincoat"
			{ frame = "insert", focus = "PosterMia", from = V3(0, 0.1, -1), span = 1.6, move = "snap_zoom" },               -- "missing its top button": the dark hole
		},
	},

	---------------------------------------------------------------- 20: The next dusk, Juno was waiting at the oak. Alone.
	[20] = {
		look = "sunset", clock = 17.85,
		setup = function(K, S)
			fresh(K, true); K.only("Juno")
			put(K, "Juno", O.oak_front, 0, "sad", "sad")
		end,
		run = function(K, S)
			cue(K, S, "Juno", 0.71, nil, "cry")                                 -- "alone"
		end,
		beats = {
			{ frame = "wide", actor = "Juno", angle = "low", move = "pull_out" },               -- "the next dusk"
			{ frame = "close", actor = "Juno", angle = "eye_level", move = "push_in" },         -- "Juno was waiting at the oak alone"
		},
	},
}
