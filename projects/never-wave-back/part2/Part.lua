-- Part 2 (lines 20-34): June's dad, the clues, the plan. See ../BRIEF.md and DIRECTION.md. All lines look = "day".
local V3 = Vector3.new
local G = 1.0 -- assumed sidewalk height; K.place snaps feet to the real ground
local NEAR, FAR = -52, -88 -- Birch Street sidewalks (Sam's side / "across the street")
local BUS = V3(FAR, G, -22) -- far-side bus stop (-88, -22)
local DADX = BUS.X + 2 -- Dad's spot (-86, -22), the same as part 3 (at -86.5 he vanished on take 2, 22.1)
local FENCE = V3(-47.4, 3.4, -14.5) -- spot on the picket tops where Mrs. Pell's ruler lands (line 24)

-- stand an actor: place + face + idle pose + sun shadow
local function put(K, name, x, z, look, face, anim)
	K.place(name, V3(x, G, z), look)
	K.face(name, face or "neutral", 0)
	K.anim(name, anim or "idle", 0.1)
	K.castShadow(name, true)
end

-- a pale kid on the far sidewalk, facing the near side; speed 0 = standing still
local function waver(K, name, z, speed)
	put(K, name, FAR, z, V3(NEAR, G, z), "smile")
	if speed > 0 then K.wave(name, speed) end
end

-- mouth moves from fraction f0 to f1 of the spoken line
local function talk(K, S, who, f0, f1)
	local d = S.say1 - S.say0
	S.at(S.say0 + d * f0, function() K.talk(who, d * (f1 - f0)) end)
end
-- face change at a fraction of the spoken line
local function faceAt(K, S, who, f, face, sec)
	S.at(S.say0 + (S.say1 - S.say0) * f, function() K.face(who, face, sec or 0.3) end)
end

-- Mrs. Pell with her ruler held in the right hand; returns the ruler prop (may be nil if the prop is missing)
local function pell(K, x, z, look, face)
	put(K, "Pell", x, z, look, face or "suspicious")
	local cf = K.actor("Pell"):GetPivot()
	local p = cf.Position + cf.RightVector * 0.9 + cf.LookVector * 0.6 + V3(0, 0.2, 0)
	return K.prop("Ruler", CFrame.lookAt(p, p + cf.LookVector)), p
end

-- ground height under (x, z) ignoring actors and FX
local function groundY(x, z)
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = { workspace:FindFirstChild("FX"), workspace:FindFirstChild("Cast") }
	local hit = workspace:Raycast(V3(x, 20, z), V3(0, -60, 0), rp)
	return hit and hit.Position.Y or G
end

-- glide a prop's pivot from cf a to cf b over sec seconds
local function swing(obj, a, b, sec)
	task.spawn(function()
		local t0 = os.clock()
		while obj.Parent and os.clock() - t0 < sec do
			obj:PivotTo(a:Lerp(b, (os.clock() - t0) / sec)); task.wait()
		end
		if obj.Parent then obj:PivotTo(b) end
	end)
end

local st = {} -- handles from a line's setup to its run

return {
	---------------------------------------------------------------- 20: Dad left; he used to wave from his bus
	[20] = {
		look = "day",
		setup = function(K, S)
			K.clearFX()
			K.only("June", "Dad")
			put(K, "June", NEAR, 20, V3(FAR, G, 20), "sad")
			put(K, "Dad", DADX, BUS.Z, V3(NEAR, G, BUS.Z), "smile")
			K.wave("Dad", 1) -- the memory beat: a friendly wave
		end,
		run = function(K, S) end,
		beats = {
			{ frame = "close", actor = "June", angle = 12, push = 0.07 },                   -- "June's dad left when she was four"
			{ frame = "close", actor = "Dad", angle = 10, polaroid = true, push = 0.04 },  -- "he used to wave at her from his bus"
		},
	},

	---------------------------------------------------------------- 21: at the bus stop, a tall man in a bus driver's coat
	[21] = {
		look = "day",
		setup = function(K, S)
			K.clearFX()
			K.only("Dad")
			put(K, "Dad", DADX, BUS.Z, V3(NEAR, G, BUS.Z), "neutral")
		end,
		run = function(K, S)
			S.at(math.max(0, S.ev("bus_dad") - 0.2), function() K.face("Dad", "smile", 0.5) end)
		end,
		beats = {
			{ frame = "wide", at = V3(BUS.X + 3, 4, BUS.Z), from = V3(1, 0.12, 0.25), span = 12 }, -- "one day, at the bus stop"
			-- "a tall man in a bus driver's coat": gentle low angle as a number ("low" sank the lens into the ground)
			{ frame = "medium", actor = "Dad", angle = -12, height = -1, push = 0.05 },
		},
	},

	---------------------------------------------------------------- 22: Waving. At June.
	[22] = {
		look = "day",
		setup = function(K, S)
			K.clearFX()
			K.only("Dad", "June")
			put(K, "Dad", DADX, BUS.Z, V3(NEAR, G, BUS.Z), "smile")
			K.wave("Dad", 1.3)
			put(K, "June", NEAR, -22, V3(FAR, G, -22), "stare")
		end,
		run = function(K, S)
			S.at(math.max(0, S.ev("at_june") - 0.1), function() K.face("June", "scared", 0.25) end)
		end,
		beats = {
			{ frame = "close", actor = "Dad", angle = 8, push = 0.05 },
			{ frame = "close", actor = "June", angle = 0, push = 0.08 },
		},
	},

	---------------------------------------------------------------- 23: "That's him," she whispered. "That's my dad."
	[23] = {
		look = "day",
		setup = function(K, S)
			K.clearFX()
			K.only("June", "Sam")
			put(K, "June", NEAR, -22, V3(FAR, G, -22), "sad")
			put(K, "Sam", NEAR, -24.6, V3(FAR, G, -22), "worried")
		end,
		run = function(K, S)
			talk(K, S, "June", 0, 0.3) -- "That's him,"
			talk(K, S, "June", 0.6, 1) -- "That's my dad."
			faceAt(K, S, "June", 0.55, "smile", 0.5)
		end,
		beats = {
			{ frame = "medium", actors = { "June", "Sam" }, side = V3(-1, 0, 0) },  -- "That's him," she whispered
			{ frame = "close", actor = "June", angle = -15, push = 0.08 },          -- "That's my dad."
		},
	},

	---------------------------------------------------------------- 24: Mrs. Pell smacks her ruler on the fence. "Walk. Now."
	[24] = {
		look = "day",
		setup = function(K, S)
			K.clearFX()
			K.only("Pell", "June", "Sam")
			put(K, "June", NEAR, -22, V3(FAR, G, -22), "worried")
			put(K, "Sam", NEAR, -24.6, V3(FAR, G, -22), "worried")
			-- Pell stands in front of the fence facing the kids/street (the camera side) the whole line;
			-- facing the fence put every front camera behind the pickets
			st.ruler, st.hand = pell(K, -49.5, -17.4, V3(-60, G, -20), "suspicious")
		end,
		run = function(K, S)
			local t = S.ev("fence_smack") -- 2.19, inside beat 2 (1.93-2.93)
			local raised = CFrame.new(FENCE + V3(-0.9, 1.4, 0)) * CFrame.Angles(0, 0, math.rad(55))
			local rest = CFrame.new(FENCE) * CFrame.Angles(0, math.rad(90), 0)
			if st.ruler and st.hand then -- nil when setup failed (Part2:156)
				local hand = CFrame.new(st.hand)
				S.at(math.max(0, t - 0.5), function() swing(st.ruler, hand, raised, 0.35) end)
				S.at(math.max(0, t - 0.12), function() swing(st.ruler, raised, rest, 0.12) end)
			end
			S.at(t + 0.2, function() K.face("Pell", "stare", 0.2) end)
			talk(K, S, "Pell", 0.8, 1) -- "Walk. Now."
		end,
		beats = {
			{ frame = "medium", actor = "Pell", angle = 20, push = 0.05 },                         -- came out of nowhere
			{ frame = "insert", at = FENCE, from = V3(-1, 0.15, 0.35), span = 3, shake = 0.004 }, -- smack on the fence
			{ frame = "close", actor = "Pell", angle = 0, push = 0.1 },                            -- "Now."
		},
	},

	---------------------------------------------------------------- 25: I started noticing things
	[25] = {
		look = "day",
		setup = function(K, S)
			K.clearFX()
			K.only("Sam")
			put(K, "Sam", NEAR, -5, V3(FAR, G, -5), "suspicious")
		end,
		run = function(K, S)
			faceAt(K, S, "Sam", 0.6, "worried", 0.4)
		end,
		beats = {
			{ frame = "close", actor = "Sam", angle = 12, push = 0.06 },
		},
	},

	---------------------------------------------------------------- 26: wavers never wave at pairs, only kids alone
	[26] = {
		look = "day",
		setup = function(K, S)
			K.clearFX()
			K.only("Kid1", "Kid2", "Kid3", "Kid4", "Kid5", "Kid6", "Ava")
			-- a pair walks south on the near sidewalk; Kid3 is parked until "alone"
			put(K, "Kid1", NEAR, -29.8, V3(NEAR, G, -80), "neutral")
			put(K, "Kid2", NEAR, -32.2, V3(NEAR, G, -80), "neutral")
			K.offstage("Kid3")
			-- wavers across the street, standing still for now
			for i, n in ipairs({ "Kid4", "Kid5", "Kid6", "Ava" }) do waver(K, n, -24 - i * 4, 0) end
		end,
		run = function(K, S)
			task.spawn(function() K.walk("Kid1", V3(NEAR, G, -90), 3.5) end)
			task.spawn(function() K.walk("Kid2", V3(NEAR, G, -90), 3.5) end)
			local t = S.ev("pairs")
			-- Kid3 walks alone from just before "alone"; the pair is gone
			S.at(math.max(0.4, t - 0.8), function()
				put(K, "Kid3", NEAR, -28, V3(NEAR, G, -80), "neutral")
				task.spawn(function() K.walk("Kid3", V3(NEAR, G, -90), 3.5) end)
			end)
			-- the pair leaves only after the beat-2 cut (2.24): offstaging them during beat 1 dragged its camera across the map
			S.at(2.32, function() K.offstage("Kid1", "Kid2") end)
			-- the wavers start waving
			S.at(t, function()
				for _, n in ipairs({ "Kid4", "Kid5", "Kid6", "Ava" }) do K.wave(n, 2.6) end
			end)
		end,
		beats = {
			-- from the house side (+X): the pair in profile, the wavers still across the street
			{ frame = "medium", actors = { "Kid1", "Kid2" }, side = V3(1, 0, 0), push = 0.04 },
			-- beat 2 (2.24) = "only kids alone": Kid3 is placed at 2.05, the pair leaves at 2.32
			{ frame = "medium", actor = "Kid3", angle = -90, push = 0.04 },
		},
	},

	---------------------------------------------------------------- 27: they wave fast, like shooing a bird
	[27] = {
		look = "day",
		setup = function(K, S)
			K.clearFX()
			K.only("Kid5", "Ava", "Kid4", "Kid6")
			waver(K, "Kid5", -6, 3)
			waver(K, "Ava", -11.5, 3)
			waver(K, "Kid4", -1, 3)
			waver(K, "Kid6", -17, 3)
		end,
		run = function(K, S) end,
		beats = {
			{ frame = "close", actor = "Kid5", angle = 8, push = 0.05 },   -- "they don't wave hello"
			{ frame = "medium", actor = "Ava", angle = 12, push = 0.05 },  -- "they wave fast"
			{ frame = "close", actor = "Kid4", angle = -15, push = 0.1 },  -- "like they're shooing away a bird"
		},
	},

	---------------------------------------------------------------- 28: they look just over your shoulder
	[28] = {
		look = "day",
		setup = function(K, S)
			K.clearFX()
			K.only("Leo", "Sam")
			waver(K, "Leo", 2, 1.8)
			put(K, "Sam", NEAR, 2, V3(FAR, G, 2), "worried")
		end,
		run = function(K, S)
			-- on "shoulder" Leo goes faster
			S.at(math.max(0, S.ev("shoulder") - 0.2), function() K.wave("Leo", 2.6) end)
		end,
		beats = {
			-- angle 20: the camera sits off his line of sight, so he looks just past the lens
			{ frame = "close", actor = "Leo", angle = 20, push = 0.05 },
			{ frame = "close", actor = "Sam", angle = 15, push = 0.07 },
		},
	},

	---------------------------------------------------------------- 29: Leo did it too, always looking behind me
	[29] = {
		look = "day",
		setup = function(K, S)
			K.clearFX()
			K.only("Leo", "Sam")
			waver(K, "Leo", 2, 2.2)
			put(K, "Sam", NEAR, 2, V3(FAR, G, 2), "worried")
		end,
		run = function(K, S)
			faceAt(K, S, "Sam", 0.75, "scared", 0.4)
		end,
		beats = {
			{ frame = "medium", actor = "Leo", angle = 18, push = 0.05 },
			{ frame = "close", actor = "Leo", angle = -24, push = 0.07 },
			{ frame = "close", actor = "Sam", angle = 12, push = 0.08 },
		},
	},

	---------------------------------------------------------------- 30: I asked Mrs. Pell why. She went very pale.
	[30] = {
		look = "day",
		setup = function(K, S)
			K.clearFX()
			K.only("Pell", "Sam")
			pell(K, -56, -48, V3(-88, G, -48), "worried")
			put(K, "Sam", -56, -51.2, V3(-88, G, -48), "worried")
			local gy = groundY(-56, -44.6)
			K.prop("StopSign", CFrame.lookAt(V3(-56, gy, -44.6), V3(-100, gy, -44.6)))
		end,
		run = function(K, S)
			S.at(math.max(0, S.ev("pale") - 0.3), function() K.face("Pell", "scared", 0.5) end)
		end,
		beats = {
			{ frame = "medium", actors = { "Pell", "Sam" }, side = V3(-1, 0, 0), push = 0.05 },
			{ frame = "close", actor = "Pell", angle = 20, push = 0.06 },
		},
	},

	---------------------------------------------------------------- 31: "Kid," she said. "When they wave, don't you ever turn around."
	[31] = {
		look = "day",
		setup = function(K, S)
			K.clearFX()
			K.only("Pell", "Sam")
			pell(K, -56, -48, V3(-88, G, -48), "scared")
			put(K, "Sam", -56, -51.2, V3(-88, G, -48), "scared")
			local gy = groundY(-56, -44.6)
			K.prop("StopSign", CFrame.lookAt(V3(-56, gy, -44.6), V3(-100, gy, -44.6)))
		end,
		run = function(K, S)
			talk(K, S, "Pell", 0, 0.09) -- "Kid,"
			talk(K, S, "Pell", 0.27, 1) -- "When they wave, don't you ever turn around."
		end,
		beats = {
			{ frame = "medium", actor = "Pell", angle = 10, shake = 0.003, push = 0.05 },  -- "Kid," she said
			{ frame = "close", actor = "Sam", angle = -15, shake = 0.003, push = 0.06 },   -- "When they wave,"
			{ frame = "extreme", actor = "Pell", angle = 0, shake = 0.003, push = 0.12 }, -- "don't you ever turn around"
		},
	},

	---------------------------------------------------------------- 32: June didn't care. She had a plan.
	[32] = {
		look = "day",
		setup = function(K, S)
			K.clearFX()
			K.only("June")
			put(K, "June", NEAR, 19, V3(FAR, G, 0), "stare")
		end,
		run = function(K, S)
			faceAt(K, S, "June", 0.55, "smile", 0.5)
		end,
		beats = {
			{ frame = "close", actor = "June", angle = 12, push = 0.06 },
			{ frame = "medium", actor = "June", angle = -18, push = 0.08 },
		},
	},

	---------------------------------------------------------------- 33: On Friday she'd walk home alone and wave back. Just once.
	[33] = {
		look = "day",
		setup = function(K, S)
			K.clearFX()
			K.only("June")
			put(K, "June", NEAR, 19, V3(FAR, G, 0), "smile")
			-- "FRIDAY" chalked on the sidewalk in front of her, filmed from above
			-- (the old board on the fence was hidden behind something blue: 33.1 blocked)
			local pos = V3(NEAR, groundY(NEAR, 15.5) + 0.03, 15.5)
			K.sign("FRIDAY", CFrame.lookAt(pos, pos + V3(0, 1, 0), V3(1, 0, 0)), V3(2.4, 1.1, 0.05),
				{ bg = Color3.fromRGB(150, 150, 150), fg = Color3.fromRGB(255, 225, 60), font = Enum.Font.PermanentMarker })
			st.friday = pos
		end,
		run = function(K, S)
			-- she rehearses the one wave on "wave back. Just once."
			S.at(S.say0 + (S.say1 - S.say0) * 0.7, function() K.anim("June", "wave", 0.15) end)
			S.at(S.say0 + (S.say1 - S.say0) * 0.7 + 1.3, function() K.anim("June", "idle", 0.3) end)
		end,
		beats = {
			-- "On Friday," first: the board, then June (story order beats the direction file's order)
			{ frame = "insert", at = V3(NEAR, 1.1, 15.5), from = V3(-0.35, 1, 0), span = 2.6, push = 0.05 },
			{ frame = "medium", actor = "June", angle = 12, push = 0.05 },
			{ frame = "close", actor = "June", angle = -14, push = 0.08 },
		},
	},

	---------------------------------------------------------------- 34: "So he knows I still remember him."
	[34] = {
		look = "day",
		setup = function(K, S)
			K.clearFX()
			K.only("June")
			put(K, "June", NEAR, 19, V3(FAR, G, 0), "sad")
		end,
		run = function(K, S)
			talk(K, S, "June", 0, 0.8) -- the quote; "she said" is silent
		end,
		beats = {
			{ frame = "extreme", actor = "June", angle = 10, push = 0.06 }, -- "so he knows I still remember him"
			{ frame = "medium", actor = "June", angle = -18, push = 0.05 }, -- "she said"
		},
	},
}
