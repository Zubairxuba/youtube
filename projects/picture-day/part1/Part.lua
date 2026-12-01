-- "Picture Day" Part 1 (lines 1-22): the rule, the sign, Leo, the camera, the pale kid, the countdown, FLASH. All daytime.
local V3 = Vector3.new
local RS = game:GetService("ReplicatedStorage")
local PD = require(RS:WaitForChild("PD"))
local P, H = PD.PIC, PD.HALL
local cue = PD.cue

local STEPS = {look = "day", clock = 15.5}      -- sun in the west = behind the camera, faces lit
local HALLWAY = {look = "day", clock = 13.0}    -- the hallway has no ceiling: sun from above

-- reusable camera lists ----------------------------------------------------------------------------------------------------
local function photo(year, extra)
	local b = {frame = "insert", focus = "Photo" .. year, from = V3(0, 0.08, 1), move = "push_in"}
	for k, v in pairs(extra or {}) do b[k] = v end
	return b
end
local CAMERA = {frame = "insert", focus = "BigCamera", from = V3(0.2, 0.12, -1), move = "push_in"}

return {
	---------------------------------------------------------------- 1 HOOK: the rule + the danger
	[1] = {
		look = "day", clock = 15.5, beat = "hook",
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			PD.stage(K, {pale = "b4"})
			PD.hall({y26 = true, leo = true, sam = false, pale = true})
		end,
		run = function(K, S)
			cue(K, S, "Sam", 3.9, "disagree", "worried")
			cue(K, S, "Leo", 4.7, "haha", "laugh")
			cue(K, S, "Ava", 2.8, "agree", "glee")
		end,
		beats = {
			-- 1.1 COLD OPEN: the new photo, a boy pressing both hands on the glass, a pale kid grinning
			photo(2026, {move_strength = 0.28}),
			-- 1.2 "count the heads before the flash": the big camera
			CAMERA,
			-- 1.3 "if there is one extra": the pale kid in the crowd
			{frame = "close", actor = "PaleKid", angle = "low"},
			-- 1.4 "never smile"
			{frame = "close", actor = "Sam", angle = "three_quarter"},
			-- 1.5 "because whoever smiles at the extra kid takes": Leo beams, the pale kid beside him
			{frame = "medium", actors = {"Leo", "PaleKid"}, angle = "three_quarter"},
			-- 1.6 "his place in the photo"
			photo(2022, {move = "tilt_up"}),
		},
	},

	---------------------------------------------------------------- 2 So every year, we count out loud
	[2] = {
		look = "day", clock = 15.5,
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			PD.stage(K, {})
		end,
		run = function(K, S)
			cue(K, S, "Sam", 0.1, "point2", "neutral")
			cue(K, S, "Ava", 1.0, "agree", "glee")
		end,
		beats = {
			{frame = "medium", actor = "Sam", angle = "three_quarter"},
			{frame = "close", actor = "Ava", angle = "three_quarter"},
			photo(2025),    -- "twenty-four heads"
		},
	},

	---------------------------------------------------------------- 3 The sign on the gym door
	[3] = {
		look = "day", clock = 15.5,
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			K.only("Sam")
			K.place("Sam", V3(186, 0, 30), V3(209, 0, 24)); K.face("Sam", "neutral", 0); K.anim("Sam", "idle", 0.1)
		end,
		run = function(K, S)
			S.at(0.0, function() K.walk("Sam", V3(207, 0, 24), 8) end)
			cue(K, S, "Sam", 2.4, "point2", "suspicious")
		end,
		beats = {
			{frame = "full", actor = "Sam", move = "track", angle = "three_quarter"},
			{frame = "insert", focus = "GymSign", from = V3(-1, 0.1, 0), move = "tilt_up"},
			{frame = "insert", focus = "GymSign", from = V3(-1, 0.1, 0.1), angle = "low", move = "push_in"},
		},
	},

	---------------------------------------------------------------- 4 Mrs. Okafor made us memorize it
	[4] = {
		look = "day", clock = 15.5,
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			K.only("Okafor", "Sam")
			K.place("Okafor", V3(211, 0, 28), V3(198, 0, 33)); K.face("Okafor", "angry", 0)
			K.place("Sam", V3(205, 0, 33), V3(212, 0, 29)); K.face("Sam", "worried", 0)
		end,
		run = function(K, S)
			cue(K, S, "Okafor", 0.0, "point2", "angry")
			cue(K, S, "Sam", 1.2, "shy", "worried")
		end,
		beats = {
			{frame = "close", actor = "Okafor", angle = "low"},
			{frame = "medium", actors = {"Okafor", "Sam"}, angle = "three_quarter"},
		},
	},

	---------------------------------------------------------------- 5 Seven years of class photos hang in the hallway
	[5] = {
		look = "day", clock = 13.0,
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			K.only()
			PD.hall({y26 = false, leo = false, sam = false, pale = true})
		end,
		beats = {
			photo(2021, {move = "tilt_up"}),
		},
	},

	---------------------------------------------------------------- 6 And in every one, a pale kid stands in the back row
	[6] = {
		look = "day", clock = 13.0, beat = "clue",
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			K.only()
			PD.hall({y26 = false, leo = false, sam = false, pale = true})
		end,
		beats = {
			photo(2023, {move_strength = 0.2}),
			photo(2024, {from = V3(0.35, 0.05, 1), move_strength = 0.3}),
		},
	},

	---------------------------------------------------------------- 7 My best friend Leo thought that was hilarious
	[7] = {
		look = "day", clock = 15.5,
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			K.only("Leo", "Sam")
			K.place("Leo", V3(190, 0, 37), V3(222, 0, 35)); K.face("Leo", "laugh", 0)
			K.place("Sam", V3(190, 0, 31.5), V3(222, 0, 35)); K.face("Sam", "neutral", 0)
		end,
		run = function(K, S)
			S.at(0, function() K.walk("Leo", V3(206, 0, 37), 7); K.walk("Sam", V3(206, 0, 31.5), 7) end)
			cue(K, S, "Leo", 1.3, "haha", "laugh")
		end,
		beats = {
			{frame = "close", actor = "Leo", angle = "low", move = "track"},
		},
	},

	---------------------------------------------------------------- 8 He wore his lucky striped shirt and smiled at everything
	[8] = {
		look = "day", clock = 15.5,
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			K.only("Leo", "Sam")
			K.place("Leo", V3(200, 0, 37), V3(222, 0, 35)); K.face("Leo", "glee", 0)
			K.place("Sam", V3(200, 0, 31.5), V3(222, 0, 35)); K.face("Sam", "neutral", 0)
		end,
		run = function(K, S)
			S.at(0, function() K.walk("Leo", V3(214, 0, 37), 7); K.walk("Sam", V3(214, 0, 31.5), 7) end)
			cue(K, S, "Leo", 1.7, "jumpcheer", "glee")
		end,
		beats = {
			{frame = "full", actor = "Leo", angle = "low", move = "track"},   -- the stripes, head to toe
			{frame = "extreme", actor = "Leo", angle = "three_quarter"},
		},
	},

	---------------------------------------------------------------- 9 "It's just a photo, Sam. Relax."
	[9] = {
		look = "day", clock = 15.5,
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			K.only("Leo", "Sam")
			K.place("Leo", V3(207, 0, 36), V3(207, 0, 31)); K.face("Leo", "glee", 0)
			K.place("Sam", V3(207, 0, 31), V3(207, 0, 36)); K.face("Sam", "worried", 0)
		end,
		run = function(K, S)
			cue(K, S, "Leo", 0.0, "shrug", "glee", S.say1 - S.say0)
			cue(K, S, "Sam", 1.3, "shy", "worried")
		end,
		beats = {
			{frame = "close", actor = "Leo", angle = "three_quarter"},
			{frame = "medium", actors = {"Leo", "Sam"}, angle = "ots"},
		},
	},

	---------------------------------------------------------------- 10 Last Thursday, Mr. Hale set up his big camera
	[10] = {
		look = "day", clock = 15.5,
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			K.only("Hale")
			K.place("Hale", V3(208, 0, 44), V3(222, 0, 40)); K.face("Hale", "glee", 0)
			PD.signText("SMILE!")
		end,
		run = function(K, S)
			S.at(0.0, function() K.walk("Hale", V3(221.5, 0, 40), 6) end)
			cue(K, S, "Hale", 2.4, "agree", "glee")
		end,
		beats = {
			{frame = "insert", focus = "BigCamera", from = V3(0.2, 0.12, -1), move = "tilt_up"},
			{frame = "full", actor = "Hale", angle = "low", move = "track"},
		},
	},

	---------------------------------------------------------------- 11 "Tight together, kids! Heads up, eyes front!"
	[11] = {
		look = "day", clock = 15.5,
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			PD.stage(K, {gather = true})
		end,
		run = function(K, S)
			cue(K, S, "Hale", 0.0, "louder", "glee", S.say1 - S.say0)
		end,
		beats = {
			{frame = "close", actor = "Hale", angle = "low"},
			{frame = "full", actors = {"Ava", "Kid1", "Kid5"}, move = "track"},
		},
	},

	---------------------------------------------------------------- 12 Ava took the front row. Leo stood right behind me.
	[12] = {
		look = "day", clock = 15.5,
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			PD.stage(K, {})
		end,
		run = function(K, S)
			cue(K, S, "Ava", 0.0, "hello", "glee")
			cue(K, S, "Leo", 1.6, "haha", "glee")
		end,
		beats = {
			{frame = "close", actor = "Ava", angle = "three_quarter"},
			{frame = "full", actors = {"Sam", "Leo"}, side = V3(0.1, 0, -1), angle = "three_quarter"},
		},
	},

	---------------------------------------------------------------- 13 I counted under my breath. "Twenty-two. Twenty-three. Twenty-four."
	[13] = {
		look = "day", clock = 15.5,
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			PD.stage(K, {})
		end,
		run = function(K, S)
			cue(K, S, "Sam", 0.0, "point2", "worried", 3.0)
			cue(K, S, "Sam", 2.4, "confused", "worried")
		end,
		beats = {
			{frame = "close", actor = "Sam", angle = "low"},
			{frame = "extreme", actor = "Sam", angle = "eye_level"},
		},
	},

	---------------------------------------------------------------- 14 "Twenty-five."
	[14] = {
		look = "day", clock = 15.5, beat = "scare",
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			PD.stage(K, {pale = "b4"})
			K.face("Sam", "shocked", 0)
		end,
		run = function(K, S)
			cue(K, S, "Sam", 0.0, "dizzy", "shocked", S.say1 - S.say0)
		end,
		beats = {
			{frame = "extreme", actor = "Sam", move = "snap_zoom"},
		},
	},

	---------------------------------------------------------------- 15 Over Leo's shoulder, a pale kid in a mustard vest was already smiling
	[15] = {
		look = "day", clock = 15.5, beat = "scare",
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			PD.stage(K, {pale = "b4"})
		end,
		run = function(K, S)
			cue(K, S, "Sam", 0.0, "dizzy", "worried")
			cue(K, S, "Leo", 0.3, "agree", "glee")
		end,
		beats = {
			{frame = "medium", actors = {"Leo", "PaleKid"}, angle = "three_quarter"},
			{frame = "close", actor = "PaleKid", angle = "low", move = "push_in", move_strength = 0.3},
		},
	},

	---------------------------------------------------------------- 16 Nobody saw him walk up. He had not blinked once.
	[16] = {
		look = "day", clock = 15.5, beat = "scare",
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			PD.stage(K, {pale = "b4"})
			K.face("PaleKid", "glee", 0)
		end,
		beats = {
			{frame = "extreme", actor = "PaleKid", angle = "eye_level", move = "push_in", move_strength = 0.3},
		},
	},

	---------------------------------------------------------------- 17 "Leo. Don't look at him. Don't smile."
	[17] = {
		look = "day", clock = 15.5,
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			PD.stage(K, {pale = "b4"})
		end,
		run = function(K, S)
			cue(K, S, "Sam", 0.0, "disagree", "worried", S.say1 - S.say0)
		end,
		beats = {
			{frame = "close", actor = "Sam", angle = "three_quarter"},
		},
	},

	---------------------------------------------------------------- 18 But Leo grinned right back. "Hey, buddy. Cool vest."
	[18] = {
		look = "day", clock = 15.5,
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			PD.stage(K, {pale = "b4"})
		end,
		run = function(K, S)
			cue(K, S, "Leo", 0.2, "hello", "glee", S.say1 - S.say0 - 0.2)
			cue(K, S, "PaleKid", 0.0, nil, "glee")
		end,
		beats = {
			{frame = "close", actor = "Leo", angle = "three_quarter"},
		},
	},

	---------------------------------------------------------------- 19 Mr. Hale raised one finger. "On three!"
	[19] = {
		look = "day", clock = 15.5,
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			PD.stage(K, {pale = "b4"})
		end,
		run = function(K, S)
			cue(K, S, "Hale", 0.3, "point2", "glee", S.say1 - S.say0 - 0.3)
		end,
		beats = {
			{frame = "medium", actor = "Hale", angle = "low"},
		},
	},

	---------------------------------------------------------------- 20 One. The pale kid's smile stretched wider.
	[20] = {
		look = "day", clock = 15.5, beat = "scare",
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			PD.stage(K, {pale = "b4"})
			K.face("PaleKid", "glee", 0)
		end,
		run = function(K, S)
			cue(K, S, "PaleKid", 0.8, nil, "glee")
			cue(K, S, "PaleKid", 1.5, nil, "smirk")
		end,
		beats = {
			{frame = "extreme", actor = "PaleKid", angle = "low", move = "push_in", move_strength = 0.3},
		},
	},

	---------------------------------------------------------------- 21 Two. The stripes on Leo's shirt faded like ink in water.
	[21] = {
		look = "day", clock = 15.5, beat = "scare",
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			PD.stage(K, {pale = "b4"})
			K.face("PaleKid", "smirk", 0)
		end,
		run = function(K, S)
			cue(K, S, "Leo", 0.1, "confused", "shocked")
			S.at(0.5, function() PD.fade("Leo", 0.85, 2.0) end)
			cue(K, S, "Sam", 0.4, "dizzy", "scared")
		end,
		beats = {
			{frame = "medium", actor = "Leo", angle = "three_quarter", move = "push_in", move_strength = 0.2},
		},
	},

	---------------------------------------------------------------- 22 Three. FLASH.
	[22] = {
		look = "day", clock = 15.5, beat = "scare",
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			PD.stage(K, {pale = "b4"})
			K.face("PaleKid", "smirk", 0)
			PD.fade("Leo", 0.85, 0)
		end,
		run = function(K, S)
			S.at(S.ev("flash1_boom"), function()
				PD.flash()
				K.offstage("Leo")
				K.place("PaleKid", P.b3.pos, P.b3.look); K.noFidget("PaleKid")
				PD.stripes(true)
			end)
		end,
		beats = {
			{frame = "insert", focus = "BigCamera", from = V3(0.2, 0.12, -1), move = "snap_zoom"},
		},
	},
}
