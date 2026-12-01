-- "Picture Day" Part 2 (lines 23-40): the swap, nobody remembers, the hallway photo, the retake, the trade, the ending. All daytime.
local V3 = Vector3.new
local RS = game:GetService("ReplicatedStorage")
local PD = require(RS:WaitForChild("PD"))
local P, H = PD.PIC, PD.HALL
local cue = PD.cue

local function photo(year, extra)
	local b = {frame = "insert", focus = "Photo" .. year, from = V3(0, 0.08, 1), move = "push_in"}
	for k, v in pairs(extra or {}) do b[k] = v end
	return b
end
-- Sam's retake spot: right beside the corner where the pale kid (wearing Leo's stripes) stands (b1 = z 26.5)
local SAM_BESIDE = {pos = V3(244.5, 0, 22.2), look = V3(224, 0, 35)}
local SAM_START = {pos = V3(232, 0, 22.2), look = V3(244.5, 0, 22.2)}

return {
	---------------------------------------------------------------- 23 When my eyes cleared, the pale kid stood in Leo's spot, wearing Leo's stripes
	[23] = {
		look = "day", clock = 15.5, beat = "twist",
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			PD.stage(K, {pale = "b3", leo = false, stripes = true})
			K.face("Sam", "shocked", 0)
		end,
		run = function(K, S)
			cue(K, S, "Sam", 0.0, "dizzy", "shocked")
			cue(K, S, "PaleKid", 1.4, nil, "glee")
		end,
		beats = {
			{frame = "close", actor = "Sam", angle = "three_quarter"},
			{frame = "medium", actors = {"Sam", "PaleKid"}, angle = "high"},
			{frame = "close", actor = "PaleKid", angle = "low", move = "push_in", move_strength = 0.25},   -- Leo's stripes on a stranger
		},
	},

	---------------------------------------------------------------- 24 "What's wrong, Sam?" Ava asked. "Who's Leo?"
	[24] = {
		look = "day", clock = 15.5,
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			PD.stage(K, {pale = "b3", leo = false, stripes = true})
		end,
		run = function(K, S)
			cue(K, S, "Ava", 0.0, "confused", "worried", 0.9)
			S.at(1.4, function() K.talk("Ava", 0.8) end)
			cue(K, S, "Sam", 1.0, "dizzy", "shocked")
		end,
		beats = {
			{frame = "close", actor = "Ava", angle = "three_quarter"},
			{frame = "close", actor = "Sam", angle = "low"},
		},
	},

	---------------------------------------------------------------- 25 Nobody remembered him. Not Ava. Not Mrs. Okafor.
	[25] = {
		look = "day", clock = 15.5,
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			PD.stage(K, {pale = "b3", leo = false, stripes = true, okafor = true, sam = false})
			K.place("Sam", V3(113, 0, 270), V3(101, 0, 257)); K.face("Sam", "worried", 0)
		end,
		run = function(K, S)
			cue(K, S, "Okafor", 0.0, "confused", "stare")
			cue(K, S, "Ava", 1.2, "shrug", "worried")
			cue(K, S, "Kid1", 1.2, "shrug", "worried")
		end,
		beats = {
			{frame = "close", actor = "Okafor", angle = "three_quarter"},
			{frame = "full", actors = {"Ava", "Kid1", "Kid5"}, angle = "three_quarter"},
		},
	},

	---------------------------------------------------------------- 26 At lunch, I ran to the hallway and checked the new photo
	[26] = {
		look = "day", clock = 13.0,
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			K.only("Sam")
			PD.hall({y26 = true, leo = true, sam = false, pale = true})
			K.place("Sam", V3(113, 0, 270), V3(101, 0, 257)); K.face("Sam", "worried", 0)
		end,
		run = function(K, S)
			S.at(0.0, function() K.walk("Sam", V3(101, 0, 257.5), 11) end)
		end,
		beats = {
			{frame = "full", actor = "Sam", move = "track", angle = "three_quarter"},
		},
	},

	---------------------------------------------------------------- 27 Back row, far corner: a boy in a striped shirt, pressing both hands against the glass
	[27] = {
		look = "day", clock = 13.0, beat = "scare",
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			K.only("Sam")
			PD.hall({y26 = true, leo = true, sam = false, pale = true})
			K.place("Sam", H.c.pos, H.c.look); K.face("Sam", "shocked", 0)
		end,
		run = function(K, S)
			cue(K, S, "Sam", 0.5, "dizzy", "shocked")
		end,
		beats = {
			photo(2026, {move = "tilt_up"}),
			photo(2026, {from = V3(0.3, 0.05, 1), move_strength = 0.15}),
		},
	},

	---------------------------------------------------------------- 28 A photo can hold only one extra. A second extra pushes the first one out.
	[28] = {
		look = "day", clock = 13.0, beat = "clue",
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			K.only("Sam")
			PD.hall({y26 = true, leo = true, sam = false, pale = true})
			K.place("Sam", H.r.pos, H.r.look); K.face("Sam", "worried", 0)
		end,
		run = function(K, S)
			cue(K, S, "Sam", 0.2, "point2", "suspicious")
		end,
		beats = {
			{frame = "close", actor = "Sam", angle = "low"},
			photo(2026, {from = V3(-0.35, 0.1, 1), move_strength = 0.25}),
		},
	},

	---------------------------------------------------------------- 29 I had one chance: Friday's retake.
	[29] = {
		look = "day", clock = 15.5,
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			K.only("Sam")
			K.place("Sam", V3(215, 0, 24), V3(219, 0, 28.5)); K.face("Sam", "worried", 0)
			PD.signText("RETAKES\nFRIDAY")
		end,
		beats = {
			{frame = "insert", focus = "AFrame", from = V3(-1, 0.15, 0), move = "push_in"},
		},
	},

	---------------------------------------------------------------- 30 I walked past the front row and stood in the back, right beside Leo.
	[30] = {
		look = "day", clock = 15.5,
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			PD.stage(K, {pale = "b1", leo = false, stripes = true, sam = SAM_START})
		end,
		run = function(K, S)
			S.at(0.1, function() K.walk("Sam", SAM_BESIDE.pos, 8) end)
			cue(K, S, "Sam", 1.9, "sneaky", "worried")
		end,
		beats = {
			{frame = "full", actor = "Sam", move = "track", angle = "three_quarter"},
			{frame = "medium", actors = {"Sam", "PaleKid"}, angle = "three_quarter"},
		},
	},

	---------------------------------------------------------------- 31 Twenty-six heads. The camera shuddered.
	[31] = {
		look = "day", clock = 15.5, beat = "scare",
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			PD.stage(K, {pale = "b1", leo = false, stripes = true, sam = SAM_BESIDE})
		end,
		run = function(K, S)
			S.at(0.3, function() PD.shudder(1.4) end)
		end,
		beats = {
			{frame = "insert", focus = "BigCamera", from = V3(0.2, 0.12, -1), move = "push_in"},
		},
	},

	---------------------------------------------------------------- 32 FLASH. The pale kid screamed without a sound and burned white.
	[32] = {
		look = "day", clock = 15.5, beat = "scare",
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			PD.stage(K, {pale = "b1", leo = false, stripes = true, sam = SAM_BESIDE})
		end,
		run = function(K, S)
			S.at(S.ev("flash2_boom"), function() PD.flash(); K.face("PaleKid", "shocked", 0) end)
			S.at(2.2, function() PD.burn("PaleKid", 1.1) end)
		end,
		beats = {
			{frame = "insert", focus = "BigCamera", from = V3(0.2, 0.12, -1), move = "snap_zoom"},
			{frame = "extreme", actor = "PaleKid", angle = "low"},
		},
	},

	---------------------------------------------------------------- 33 Leo dropped out of the photo onto the grass, gasping
	[33] = {
		look = "day", clock = 15.5, beat = "twist",
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			PD.stage(K, {leo = false, sam = "f5", hale = false})
			K.offstage("PaleKid")
			K.place("Leo", V3(227.5, 0, 36), V3(236, 0, 36)); K.face("Leo", "scared", 0)
		end,
		run = function(K, S)
			cue(K, S, "Leo", 0.0, "dizzy", "scared")
			cue(K, S, "Sam", 0.4, "jumpcheer", "worried")
		end,
		beats = {
			{frame = "full", actor = "Leo", angle = "high"},
			{frame = "close", actor = "Leo", angle = "three_quarter"},
		},
	},

	---------------------------------------------------------------- 34 "Leo!" I shouted. He looked right through me.
	[34] = {
		look = "day", clock = 15.5,
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			PD.stage(K, {leo = false, hale = false, sam = {pos = V3(231, 0, 41), look = V3(227.5, 0, 36)}})
			K.offstage("PaleKid")
			K.place("Leo", V3(227.5, 0, 36), V3(236, 0, 36)); K.face("Leo", "stare", 0)
		end,
		run = function(K, S)
			cue(K, S, "Sam", 0.0, "louder", "shocked", 0.6)
			cue(K, S, "Leo", 0.8, "confused", "stare")
		end,
		beats = {
			{frame = "medium", actors = {"Sam", "Leo"}, angle = "ots"},
		},
	},

	---------------------------------------------------------------- 35 "Weird. I think I fell asleep," he said. He walked back to class.
	[35] = {
		look = "day", clock = 15.5,
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			PD.stage(K, {leo = false, hale = false, sam = {pos = V3(231, 0, 41), look = V3(227.5, 0, 36)}})
			K.offstage("PaleKid")
			K.place("Leo", V3(227.5, 0, 36), V3(212, 0, 36)); K.face("Leo", "glee", 0)
		end,
		run = function(K, S)
			cue(K, S, "Leo", 0.0, "shrug", "glee", 1.8)
			S.at(1.9, function() K.walk("Leo", V3(190, 0, 36), 7) end)
			cue(K, S, "Sam", 1.0, "sad", "sad")
		end,
		beats = {
			{frame = "close", actor = "Leo", angle = "three_quarter"},
			{frame = "close", actor = "Leo", angle = "low"},
			{frame = "full", actor = "Leo", move = "track", angle = "three_quarter"},
		},
	},

	---------------------------------------------------------------- 36 Now I'm the kid in the back row nobody remembers
	[36] = {
		look = "day", clock = 15.5, beat = "twist",
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			PD.stage(K, {ending = true, sam = "b1", leo = true})
			PD.hall({y26 = true, leo = false, sam = true, pale = false})
		end,
		run = function(K, S)
			cue(K, S, "Sam", 1.2, "sad", "sad")
		end,
		beats = {
			photo(2026, {from = V3(-0.3, 0.05, 1), move = "tilt_up"}),    -- Sam in the back row of the new photo
			{frame = "medium", actor = "Sam", angle = "low"},
		},
	},

	---------------------------------------------------------------- 37 So count the heads before the flash.
	[37] = {
		look = "day", clock = 15.5, beat = "ending",
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			PD.stage(K, {ending = true, sam = "b1", leo = true})
		end,
		run = function(K, S)
			cue(K, S, "Sam", 0.0, "sad", "sad", S.say1 - S.say0)
		end,
		beats = {
			{frame = "close", actor = "Sam", angle = "three_quarter"},
		},
	},

	---------------------------------------------------------------- 38 And if there is one extra, that's me.
	[38] = {
		look = "day", clock = 13.0, beat = "ending",
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			K.only()
			PD.hall({y26 = true, leo = false, sam = true, pale = false})
		end,
		beats = {
			photo(2026, {from = V3(0.3, 0.05, 1), move_strength = 0.3}),
		},
	},

	---------------------------------------------------------------- 39 Please don't smile at me.
	[39] = {
		look = "day", clock = 15.5, beat = "ending",
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			PD.stage(K, {ending = true, sam = "b1", leo = true})
		end,
		run = function(K, S)
			cue(K, S, "Sam", 0.0, "sad", "worried", S.say1 - S.say0)
		end,
		beats = {
			{frame = "extreme", actor = "Sam", angle = "eye_level", move = "push_in", move_strength = 0.2},
		},
	},

	---------------------------------------------------------------- 40 I don't want to do this to you.
	[40] = {
		look = "day", clock = 15.5, beat = "ending",
		setup = function(K, S)
			K.clearFX(); K.lights(true)
			PD.stage(K, {ending = true, sam = "b1", leo = true})
		end,
		run = function(K, S)
			cue(K, S, "Sam", 0.0, "sad", "sad", S.say1 - S.say0)
		end,
		beats = {
			{frame = "full", actor = "Sam", angle = "eye_level", move = "pull_out", move_strength = 0.3},
		},
	},
}
