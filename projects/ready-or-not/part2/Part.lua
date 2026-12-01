-- "Ready or Not" Part 2 (lines 21-40): Juno's story, the twist, inside the shade, the new rule, the epilogue.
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

-- warm fill light so faces read in the night scenes (a hidden PointLight part in FX; K.clearFX removes it)
local function fill(pos, bright)
	local p = Instance.new("Part")
	p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.Transparency = 1; p.Size = V3(1, 1, 1); p.Position = pos
	local l = Instance.new("PointLight"); l.Color = Color3.fromRGB(255, 190, 120); l.Brightness = bright or 1.0; l.Range = 22; l.Parent = p
	p.Parent = workspace:FindFirstChild("FX") or workspace
end

-- ring of kids holding hands round the lawn centre, all facing in (radius 6.5 -> 5 studs between neighbours)
local function ring(K, names, face, anims)
	for i, n in ipairs(names) do
		local a = (i - 1) / #names * 2 * math.pi
		K.place(n, O.lawn.pos + V3(math.cos(a), 0, math.sin(a)) * 6.5, O.lawn.pos)
		K.face(n, face, 0); K.anim(n, anims and anims[i] or "idle", 0.1)
	end
end

-- the crowd (BRIEF: kids only, 10 available), two rows flanking a free lane at x 211..219 in front of the oak, facing the lawn
local CROWD = { "Kid3", "Kid4", "Kid5", "Kid6", "June", "Pell", "Wren", "Brody", "Milo", "NeighborKid" }
local CPOS = { V3(200, 0, -116), V3(205, 0, -116), V3(210, 0, -116), V3(220, 0, -116), V3(225, 0, -116), V3(230, 0, -116),
	V3(202.5, 0, -111.5), V3(207.5, 0, -111.5), V3(222.5, 0, -111.5), V3(227.5, 0, -111.5) }
local function crowd(K, face, anim)
	for i, n in ipairs(CROWD) do
		local p = CPOS[i]
		K.place(n, p, p + V3(0, 0, 30)); K.face(n, face, 0); K.anim(n, anim, 0.1)
	end
end

-- inside the shade (lines 30-33): night, the door open, Juno + Mia at the trunk, the crowd crouched in the dark, warm fill on them
local function inside(K, withSam, jface, janim)
	local names = { "Juno", "Mia", table.unpack(CROWD) }
	if withSam then table.insert(names, "Sam") end
	K.only(table.unpack(names))
	put(K, "Juno", O.oak_front, -0.5, jface, janim)
	put(K, "Mia", O.oak_front, 0.5, "smile", "shy")
	crowd(K, "stare", "cower")
	fill(V3(215, 8, -114), 1.0)
end

-- Sam and Juno talking at the oak: Juno at lawn_oak, Sam at lawn, 4 studs apart, facing each other (lines 21-26)
local function talkPair(K, jface, sface, janim, sanim)
	K.only("Juno", "Sam")
	put(K, "Juno", O.lawn_oak, 0, jface, janim, O.lawn.pos)
	put(K, "Sam", O.lawn, 0, sface, sanim, O.lawn_oak.pos)
end

local FRONT = { pos = V3(O.oak_front.pos.X, 0, O.oak_front.pos.Z + 4.5), look = O.lawn_oak.look }   -- 4.5 studs in front of the Extra, facing the trunk
local SAMIN = { pos = V3(O.lawn_oak.pos.X, 0, O.lawn_oak.pos.Z - 6), look = O.lawn_oak.look }       -- where Sam stops inside the shade
local PINKY2 = { actor = "Sam", off = V3(0, -0.4, -2) }                                                -- Sam faces -Z toward Juno
local RING = { "Sam", "Juno", "Mia", "Ava", "Leo", "Kid1", "Kid2", "Kid3" }
local STREET = { "Kid1", "Leo", "Kid2", "Ava", "Mia", "Juno", "Sam" }

return {
	---------------------------------------------------------------- 21: "Mia's my sister," she said. "She vanished our first week."
	[21] = {
		look = "sunset", clock = 17.85, beat = "dialogue",
		setup = function(K, S)
			fresh(K, true); talkPair(K, "sad", "worried", "sad", "idle")
		end,
		run = function(K, S)
			cue(K, S, "Juno", 0.1, nil, nil, 0.6)                               -- "Mia's my sister,"
			cue(K, S, "Juno", 1.25, "shrug", "cry", 1.1)                        -- "She vanished our first week."
			cue(K, S, "Sam", S.ev("vanished"), "cower", "scared")
		end,
		beats = {
			{ frame = "close", actor = "Juno", angle = "three_quarter" },
			{ frame = "medium", actor = "Juno", angle = "ots" },
		},
	},

	---------------------------------------------------------------- 22: "I've counted every night since."
	[22] = {
		look = "sunset", clock = 17.85, beat = "dialogue",
		setup = function(K, S)
			fresh(K, true); talkPair(K, "cry", "worried", "sad", "idle")
		end,
		run = function(K, S)
			cue(K, S, "Juno", 0.1, "sad", "cry", 1.4)
			cue(K, S, "Sam", 0.1, "tilt", "worried")
		end,
		beats = {
			{ frame = "close", actor = "Juno", angle = "three_quarter", move = "push_in" },   -- every night (crying)
		},
	},

	---------------------------------------------------------------- 23: "You can't find someone from out here, Sam. You have to be in there."
	[23] = {
		look = "sunset", clock = 17.85, beat = "dialogue",
		setup = function(K, S)
			fresh(K, true); talkPair(K, "worried", "worried", "disagree", "idle")
		end,
		run = function(K, S)
			cue(K, S, "Juno", 0.1, nil, nil, 2.4)
			cue(K, S, "Juno", 1.4, "point", "sad")                               -- "you have to be in there"
			cue(K, S, "Sam", S.ev("in_there"), "cower", "scared")
		end,
		beats = {
			{ frame = "medium", actors = { "Juno", "Sam" }, side = V3(0, 0, 1) },
			{ frame = "close", actor = "Juno", angle = "low", move = "push_in" },
		},
	},

	---------------------------------------------------------------- 24: "But then nobody's left to find me. I needed someone who'd count slow."
	[24] = {
		look = "sunset", clock = 17.85, beat = "dialogue",
		setup = function(K, S)
			fresh(K, true); talkPair(K, "cry", "worried", "sad", "idle")
		end,
		run = function(K, S)
			cue(K, S, "Juno", 0.1, nil, nil, 2.8)
			cue(K, S, "Juno", 1.3, "beckon", "sad")                              -- "I needed someone"
			cue(K, S, "Sam", 1.3, "confused", "worried")
		end,
		beats = {
			{ frame = "close", actor = "Juno", angle = "three_quarter" },
			{ frame = "medium", actors = { "Juno", "Sam" }, side = V3(1, 0, 0), angle = "three_quarter" },
		},
	},

	---------------------------------------------------------------- 25: The whole town would've said no.
	[25] = {
		look = "sunset", clock = 17.85, beat = "dialogue",
		setup = function(K, S)
			fresh(K, true); talkPair(K, "sad", "worried", "sad", "disagree")
		end,
		run = function(K, S)
			cue(K, S, "Sam", S.ev("town_no"), "shrug", "scared")
		end,
		beats = {
			{ frame = "close", actor = "Sam", angle = "low", move = "push_in" },
		},
	},

	---------------------------------------------------------------- 26: I hooked her pinky. "Ready or not." She smiled. "I'll find you."
	[26] = {
		look = "sunset", clock = 17.85, beat = "dialogue",
		setup = function(K, S)
			fresh(K, true); talkPair(K, "worried", "worried", "point", "point")
		end,
		run = function(K, S)
			cue(K, S, "Sam", 0.9, "agree", "smile", 0.7)                        -- "Ready or not."
			cue(K, S, "Juno", 1.6, "happy", "smile")                            -- she smiled
			cue(K, S, "Juno", 1.8, nil, nil, 0.6)                               -- "I'll find you."
		end,
		beats = {
			{ frame = "insert", at = PINKY2, from = V3(1, 0.05, 0), span = 1.8 },                                    -- "I hooked her pinky"
			{ frame = "medium", actors = { "Sam", "Juno" }, side = V3(1, 0, 0), angle = "three_quarter" },            -- "ready or not, she smiled, I'll find you"
		},
	},

	---------------------------------------------------------------- 27: TWIST. She walked to the oak. And whispered, "Found you."
	[27] = {
		look = "sunset", clock = 17.85, beat = "twist",
		setup = function(K, S)
			fresh(K, true); K.only("Juno", "Extra")
			put(K, "Juno", O.lawn_oak, 0, "smile", "idle")
			put(K, "Extra", O.oak_front, 0, "stare", "idle")
		end,
		run = function(K, S)
			S.at(0.1, function() task.spawn(K.walk, "Juno", V3(FRONT.pos.X, 0.5, FRONT.pos.Z), 9) end)   -- "she walked to the oak"
			cue(K, S, "Juno", 0.9, nil, "smirk")
			cue(K, S, "Juno", 1.62, "point", "creepy", 0.8)                     -- "Found you." (found_juno boom at 1.87)
		end,
		beats = {
			{ frame = "full", actors = { "Juno", "Extra" }, side = V3(1, 0, 0), angle = "eye_level" },     -- "she walked to the oak"
			{ frame = "close", actor = "Extra", angle = "low", move = "hold" },                           -- "and whispered"
			{ frame = "close", actor = "Juno", angle = "dutch", move = "snap_zoom" },                     -- "found you"
		},
	},

	---------------------------------------------------------------- 28: The shade folded around her.
	[28] = {
		look = "sunset", clock = 17.85, beat = "scare",
		setup = function(K, S)
			fresh(K, true); K.only("Juno", "Extra")
			put(K, "Juno", FRONT, 0, "creepy", "idle")
			put(K, "Extra", O.oak_front, 0, "stare", "idle")
		end,
		run = function(K, S)
			S.at(S.ev("fold_juno"), function() shade(0.05, 0.35, 0.5) end)
			S.at(0.25, function() task.spawn(K.walk, "Juno", V3(FRONT.pos.X, 0.5, FRONT.pos.Z - 8), 6) end)
			S.at(1.45, function() K.offstage("Juno", "Extra"); shade(1, 0.82, 0.8) end)       -- both gone, the door closes
		end,
		beats = {
			{ frame = "insert", focus = "ShadeDoor", from = V3(0.3, 0.1, 1), span = 14, move = "static" },   -- the door and everyone in front of it (the subjects leave the frame)
		},
	},

	---------------------------------------------------------------- 29: I closed my eyes. One. Two. All the way to ten. Slow.
	[29] = {
		look = "dusk", clock = 18.2, beat = "scare",
		setup = function(K, S)
			fresh(K, true); K.only("Sam")
			put(K, "Sam", O.lawn_oak, 0, "sleepy", "shy")
			fill(V3(215, 8, -106), 0.8)
		end,
		run = function(K, S)
			cue(K, S, "Sam", 0.84, "sad", "sleepy")                              -- alone, counting
		end,
		beats = {
			{ frame = "close", actor = "Sam", angle = "three_quarter", move = "push_in" },       -- "I closed my eyes"
			{ frame = "wide", actor = "Sam", angle = "eye_level", move = "pull_out" },           -- "one two all the way to ten slow": the empty park
		},
	},

	---------------------------------------------------------------- 30: "Ready or not." I walked into the shade. It was warm. And dark. And full of breathing.
	[30] = {
		look = "night",
		setup = function(K, S)
			fresh(K, true)
			inside(K, true, "sad", "sad")
			put(K, "Sam", O.lawn_oak, 0, "worried", "idle")
		end,
		run = function(K, S)
			cue(K, S, "Sam", S.say0, nil, "smirk", 1.0)                                       -- "Ready or not."
			S.at(1.0, function() task.spawn(K.walk, "Sam", V3(SAMIN.pos.X, 0.5, SAMIN.pos.Z), 3) end)   -- slowly in
			S.at(S.ev("enter") - 0.5, function() shade(0.15, 0.4, 0.6) end)                   -- the door opens
			cue(K, S, "Sam", 1.8, nil, "scared")
		end,
		beats = {
			{ frame = "full", actor = "Sam", angle = "three_quarter", move = "track" },          -- "ready or not I walked into the shade"
			{ frame = "wide", actor = "Brody", angle = "low", move = "push_in" },                -- "it was warm and dark and full of breathing": the crouched crowd
		},
	},

	---------------------------------------------------------------- 31: Juno was kneeling beside a little girl in a pink raincoat.
	[31] = {
		look = "night",
		setup = function(K, S)
			fresh(K, true, 0.15, 0.4)
			inside(K, false, "cry", "sad")
		end,
		run = function(K, S)
			cue(K, S, "Mia", 1.2, "wave", "smile"); cue(K, S, "Juno", 1.2, "happy", "smile")
		end,
		beats = {
			{ frame = "medium", actors = { "Juno", "Mia" }, side = V3(0, 0, 1), angle = "eye_level", move = "push_in" },
		},
	},

	---------------------------------------------------------------- 32: TWIST. "Found you," I said.
	[32] = {
		look = "night", beat = "twist",
		setup = function(K, S)
			fresh(K, true, 0.15, 0.4)
			inside(K, true, "smile", "happy")
			put(K, "Sam", SAMIN, 0, "glee", "happy")
		end,
		run = function(K, S)
			cue(K, S, "Sam", 0.1, nil, nil, 1.0)                                 -- "Found you,"
			cue(K, S, "Mia", S.ev("found_mia"), "cheer", "laugh")
		end,
		beats = {
			{ frame = "close", actor = "Sam", angle = "dutch", move = "snap_zoom" },
		},
	},

	---------------------------------------------------------------- 33: Behind them, twenty kids stood up.
	[33] = {
		look = "night", beat = "scare",
		setup = function(K, S)
			fresh(K, true, 0.15, 0.4)
			inside(K, false, "smile", "happy")
		end,
		run = function(K, S)
			S.at(S.ev("rise"), function()                                        -- they stand up together
				for _, n in ipairs(CROWD) do K.anim(n, "idle", 0.3); K.face(n, "smile", 0.4) end
				K.anim("Mia", "cheer", 0.2)
			end)
		end,
		beats = {
			{ frame = "wide", actors = { "Juno", "Mia" }, side = V3(0, 0, 1), angle = "low", move = "pull_out" },
		},
	},

	---------------------------------------------------------------- 34: We walked out together. The sun was coming up.
	[34] = {
		look = "golden", clock = 6.9,
		setup = function(K, S)
			fresh(K, false, 0.15, 0.4)
			K.tweenTime(6.2, 6.9, 1.5)                                                -- sunrise comes up, it does not snap
			local names = { "Sam", "Juno", "Mia", table.unpack(CROWD) }
			K.only(table.unpack(names))
			put(K, "Juno", O.oak_front, -0.5, "smile", "idle")
			put(K, "Mia", O.oak_front, 0.5, "smile", "idle")
			put(K, "Sam", FRONT, 0, "smile", "idle")
			crowd(K, "smile", "idle")
		end,
		run = function(K, S)
			S.at(0.1, function()                                                  -- everyone walks 24 studs onto the lawn, towards the camera
				for _, n in ipairs({ "Sam", "Juno", "Mia", table.unpack(CROWD) }) do
					local p = K.actor(n):GetPivot().Position
					task.spawn(K.walk, n, V3(p.X, 0.5, p.Z + 10), 3)
				end
			end)
			S.at(1.0, function() shade(1, 0.82, 1.5) end)                         -- the door closes behind them
			cue(K, S, "Juno", 0.93, nil, "glee")
		end,
		beats = {
			{ frame = "wide", actor = "Sam", angle = 80, move = "static" },                  -- "we walked out together" (side-on: they walk past)
			{ frame = "medium", actor = "Mia", angle = "low", move = "static" },                -- "the sun was coming up"
		},
	},

	---------------------------------------------------------------- 35: Mrs. Okafor counted us all. Then she started to cry.
	[35] = {
		look = "golden", clock = 7.1,
		setup = function(K, S)
			fresh(K, false); K.only("Okafor")
			put(K, "Okafor", O.gate_in, 0, "worried", "point")                        -- at the park gate, counting
		end,
		run = function(K, S)
			cue(K, S, "Okafor", 1.41, "sad", "cry")                                   -- hand to her mouth: "then she started to cry"
		end,
		beats = {
			{ frame = "medium", actor = "Okafor", angle = "three_quarter" },
			{ frame = "close", actor = "Okafor", angle = "eye_level", move = "push_in" },
		},
	},

	---------------------------------------------------------------- 36: Now, if you count one extra, we find them together.
	[36] = {
		look = "golden", clock = 7.3,
		setup = function(K, S)
			fresh(K, false); K.only(table.unpack(RING))
			ring(K, RING, "smile", { "happy", "hello", "cheer", "agree", "wave", "happy", "hello", "agree" })
		end,
		run = function(K, S)
			cue(K, S, "Sam", 1.16, "celebrate", "glee"); cue(K, S, "Juno", 1.16, "cheer", "glee")   -- "we find them together"
		end,
		beats = {
			{ frame = "wide", actor = "Sam", angle = "low", move = "orbit" },                                  -- "now if you count one extra": the ring against the sky
			{ frame = "medium", actors = { "Sam", "Juno" }, angle = "three_quarter" },                         -- "we find them together"
		},
	},

	---------------------------------------------------------------- 37: Nobody hides alone.
	[37] = {
		look = "golden", clock = 7.4,
		setup = function(K, S)
			fresh(K, false); K.only(table.unpack(RING))
			ring(K, RING, "smile", { "happy", "hello", "agree", "cheer", "wave", "happy", "hello", "agree" })
		end,
		run = function(K, S) end,
		beats = {
			{ frame = "close", actor = "Mia", angle = "eye_level", move = "push_in" },
		},
	},

	---------------------------------------------------------------- 38: Every dusk, the whole street counts.
	[38] = {
		look = "sunset", beat = "ending",
		setup = function(K, S)
			fresh(K, true); K.only("Okafor", table.unpack(STREET))
			row(K, STREET, O.lawn, 4.2, "smile", { "agree", "happy", "agree", "hello", "wave", "happy", "salute" })
			put(K, "Okafor", O.gate_in, 0, "smile", "point")
		end,
		run = function(K, S)
			cue(K, S, "Okafor", 0.8, "wave", "smile")
		end,
		beats = {
			{ frame = "wide", actor = "Sam", angle = 75, move = "pull_out" },   -- the whole line of kids, Okafor at the gate
		},
	},

	---------------------------------------------------------------- 39: Juno and I hook pinkies. "Ready or not."
	[39] = {
		look = "sunset", clock = 17.55, beat = "ending",
		setup = function(K, S)
			fresh(K, true); K.only("Sam", "Juno")
			pair(K, "Sam", "Juno", O.lawn, "smile", "smile", "point", "point")
		end,
		run = function(K, S)
			cue(K, S, "Sam", 1.1, "happy", "glee", 0.7)                           -- "Ready or not."
			cue(K, S, "Juno", 1.1, "agree", "smile")
		end,
		beats = {
			{ frame = "medium", actors = { "Sam", "Juno" }, side = V3(0, 0, -1), angle = "three_quarter" },
		},
	},

	---------------------------------------------------------------- 40: "I'll find you." (last shot: hold)
	[40] = {
		look = "sunset", clock = 17.7, beat = "ending",
		setup = function(K, S)
			fresh(K, true); K.only("Sam", "Juno")
			pair(K, "Sam", "Juno", O.lawn, "smile", "smile", "idle", "idle")
		end,
		run = function(K, S)
			cue(K, S, "Sam", 0.08, "wave", "smile", 0.55)                         -- "I'll find you."
			cue(K, S, "Juno", 0.7, "happy", "glee")
		end,
		beats = {
			{ frame = "close", actor = "Sam", angle = "eye_level", move = "pull_out" },
		},
	},
}
