-- Part 2 (lines 17-33): Leo warns Sam, the bells, Leo taken, the bike on the slide, Juno's clues, Mom's soup, Friday night.
-- See ../BRIEF.md. Every line stages itself in setup().
local V3 = Vector3.new
local GY = 0.5   -- outdoor ground top y (K.place snaps feet to the real ground)
local KY = 0.7   -- kitchen floor top y
local RunService = game:GetService("RunService")

-- originals captured at module load (restored by every line that needs them)
local SET = workspace:FindFirstChild("Set")
local BIKE = SET and SET:FindFirstChild("Bike")
local BIKE0 = BIKE and BIKE:GetPivot()
local KIT = SET and SET:FindFirstChild("Kitchen")
local DOOR = KIT and KIT:FindFirstChild("FrontDoor")
local DOOR0 = DOOR and DOOR:GetPivot()
local THUMB = KIT and KIT:FindFirstChild("Thumb", true)
local THUMB0 = THUMB and THUMB:GetPivot()

local WIN = { day = Color3.fromRGB(150, 200, 240), sunset = Color3.fromRGB(240, 150, 90), dusk = Color3.fromRGB(25, 35, 80) }

local st = {} -- handles from a line's setup to its run

---------------------------------------------------------------- helpers
-- every Light on, except Juno's yellow house (House4 stays dark, always)
local function lightsOn(K)
	K.lights(true)
	local h = SET and SET:FindFirstChild("House4", true)
	if h then
		for _, d in ipairs(h:GetDescendants()) do
			if d:IsA("Light") then d.Enabled = false end
		end
	end
end

local function bikeHome()
	if BIKE and BIKE0 then BIKE:PivotTo(BIKE0) end
end

-- kitchen door shut, deadbolt open/closed, window colour
local function setThumb(on)
	if not (THUMB and THUMB0) then return end
	local p = THUMB0.Position
	THUMB:PivotTo(on and (CFrame.new(p) * CFrame.Angles(math.rad(90), 0, 0) * CFrame.new(-p) * THUMB0) or THUMB0)
end
local function kitchen(window, locked)
	if DOOR and DOOR0 then DOOR:PivotTo(DOOR0) end
	setThumb(locked or false)
	local pane = KIT and KIT:FindFirstChild("WindowPane")
	if pane then pane.Color = WIN[window] or WIN.day end
end

local function stand(K, name, pos, look, face, anim)
	K.place(name, pos, look)
	K.face(name, face or "neutral", 0)
	K.anim(name, anim or "idle", 0.1)
end

local function faceAt(K, S, who, t, face, sec)
	S.at(math.max(0, t), function() K.face(who, face, sec or 0.3) end)
end
local function talk(K, S, who, t, dur)
	S.at(math.max(0, t), function() K.talk(who, dur) end)
end
local function animAt(K, S, who, t, a)
	S.at(math.max(0, t), function() K.anim(who, a, 0.15) end)
end

-- Sam and Juno side by side on the near sidewalk, both facing the street (west)
local STREET = V3(-70, 3, 0)
local function sidewalkPair(K, junoFace, samFace)
	K.only("Sam", "Juno")
	stand(K, "Sam", V3(-52, GY, 7.5), STREET, samFace)
	stand(K, "Juno", V3(-52, GY, 12), STREET, junoFace)
	K.hold("Juno", "Apple") -- after clearFX
end

-- Leo on his own porch (Okafor house), facing south toward the park
local function leoPorch(K, face)
	K.only("Leo")
	stand(K, "Leo", V3(-43.5, GY, 109.5), V3(-43.5, 3, 60), face)
end

-- Sam and Leo on the near sidewalk, facing the For Sale sign across the street
local SIGN = V3(-94, 3, 47.5)
local function warnPair(K)
	K.only("Sam", "Leo")
	stand(K, "Leo", V3(-50, GY, 24), SIGN, "suspicious")
	stand(K, "Sam", V3(-50, GY, 20.5), SIGN, "worried")
end

-- Sam alone against the kitchen door, facing the room (lines 32-33)
local SAMDOOR = V3(150.4, KY, -301.5)
local THUMBPIN = { frame = "insert", at = { actor = "Sam", off = V3(-1.9, 1.6, 2.9) }, from = V3(1, 0.1, 0), span = 1.6 } -- deadbolt (148.5, 5.3, -298.6); Sam pivot y ~3.7

return {
	---------------------------------------------------------------- 17: Leo Okafor lived two doors down. He said Juno was weird.
	[17] = {
		look = "golden", clock = 16.8,
		setup = function(K, S)
			K.clearFX(); K.lights(false); bikeHome(); kitchen("day")
			warnPair(K)
		end,
		run = function(K, S)
			animAt(K, S, "Leo", 1.7, "point")
		end,
		beats = {
			{ frame = "medium", actors = { "Leo", "Sam" } },                  -- "Leo Okafor lived two doors down"
			{ frame = "close", actor = "Leo", angle = "three_quarter" },      -- "he said Juno was weird"
		},
	},

	---------------------------------------------------------------- 18: "Nobody's lived there since my grandpa was a kid," he said. The For Sale sign ... faded white.
	[18] = {
		look = "golden", clock = 16.9,
		setup = function(K, S)
			K.clearFX(); K.lights(false); bikeHome(); kitchen("day")
			warnPair(K)
		end,
		run = function(K, S)
			animAt(K, S, "Leo", 0.1, "point")
			talk(K, S, "Leo", S.say0, 2.2)                 -- "Nobody's lived there since my grandpa was a kid,"
			faceAt(K, S, "Sam", S.ev("sign"), "worried", 0.4)
		end,
		beats = {
			{ frame = "close", actor = "Leo", angle = "low" },                                                        -- "Nobody's lived there since my grandpa was a"
			{ frame = "wide", at = V3(-102.6, 5, 37), from = V3(1, 0.03, 0.25), span = 30 },                          -- "kid he said": Juno's yellow house, dark, wide
			{ frame = "insert", focus = "Board", from = V3(1, 0.1, 0), span = 4 },                           -- "the For Sale sign ... faded white"
		},
	},

	---------------------------------------------------------------- 19: That Tuesday, the lights came on. The bells rang. Then Leo heard his mom. From the park.
	[19] = {
		look = "sunset", clock = 17.55,
		setup = function(K, S)
			K.clearFX(); K.lights(false); bikeHome(); kitchen("sunset")
			leoPorch(K, "neutral")
		end,
		run = function(K, S)
			S.at(0.25, function() lightsOn(K) end)                                     -- "the lights came on"
			S.at(math.max(0, S.ev("bells2")), function()
				K.ring("OkaforBell", 1.8); K.ring("SamBell", 1.8); K.ring("NeighborBell", 1.8)
			end)
			faceAt(K, S, "Leo", 3.4, "worried", 0.3)
			faceAt(K, S, "Leo", S.ev("leo_mom") - 0.2, "scared", 0.2)
		end,
		beats = {
			{ frame = "wide", actor = "Leo" },                                                                                    -- "That Tuesday the lights came on"
			{ frame = "insert", focus = "OkaforBell", from = V3(-1, 0.1, 0.15), span = 2.4 },          -- "the bells rang": OkaforBell (-40, 7.4, 113)
			{ frame = "medium", actor = "Leo", angle = "three_quarter" },                                                         -- "then Leo heard his mom"
			{ frame = "close", actor = "Leo", angle = "eye_level", move = "snap_zoom" },                                          -- "from the park"
		},
	},

	---------------------------------------------------------------- 20: "Leo! Leo, honey, I fell. I can't get up." (a voice from the park: nobody talks)
	[20] = {
		look = "dusk",
		setup = function(K, S)
			K.clearFX(); bikeHome(); kitchen("dusk"); lightsOn(K)
			leoPorch(K, "scared")
		end,
		run = function(K, S) end,
		beats = {
			{ frame = "close", actor = "Leo", angle = "three_quarter" },                 -- "Leo!"
			{ frame = "medium", actor = "Leo", angle = "high" },                         -- "Leo, honey, I fell. I can't get up."
		},
	},

	---------------------------------------------------------------- 21: His real mom was right there in the kitchen. He pulled free.
	[21] = {
		look = "dusk",
		setup = function(K, S)
			K.clearFX(); bikeHome(); kitchen("dusk"); lightsOn(K); K.interior()
			K.only("Okafor", "Leo")
			stand(K, "Leo", V3(154, KY, -306), V3(160, 3, -306), "scared")
			stand(K, "Okafor", V3(158, KY, -306), V3(154, 3, -306), "worried")
		end,
		run = function(K, S)
			animAt(K, S, "Okafor", 1.0, "point")                                         -- she reaches for him
			S.at(math.max(0, S.ev("free") - 0.5), function()                             -- he pulls free, runs for the door
				K.turn("Leo", V3(150.5, 3, -306))
				task.spawn(K.walk, "Leo", V3(150.5, KY, -306), 14)
			end)
		end,
		beats = {
			{ frame = "full", actors = { "Okafor", "Leo" }, side = V3(0, 0, 1) },        -- "His real mom was right there in the kitchen"
			{ frame = "close", actor = "Okafor", angle = "three_quarter" },               -- "he pulled free" (her face: shocked)
		},
	},

	---------------------------------------------------------------- 22: "But that's you," he said. And he ran down Birch Street, into the dark.
	[22] = {
		look = "dusk",
		setup = function(K, S)
			K.clearFX(); bikeHome(); kitchen("dusk"); lightsOn(K)
			K.only("Leo")
			stand(K, "Leo", V3(-52, GY, 32), V3(-52, 3, -100), "scared") -- facing south, the park
		end,
		run = function(K, S)
			talk(K, S, "Leo", S.say0, 0.9)                                               -- "But that's you,"
			S.at(0.95, function() task.spawn(K.walk, "Leo", V3(-52, GY, -92), 14) end)   -- RUNS south down Birch Street
		end,
		beats = {
			{ frame = "close", actor = "Leo", angle = "eye_level" },                     -- "But that's you"
			{ frame = "wide", actor = "Leo", move = "track" },                           -- "he said and he ran down Birch Street"
			{ frame = "wide", actor = "Leo", move = "pull_out" },                        -- "into the dark"
		},
	},

	---------------------------------------------------------------- 23: In the morning, Leo's bike was on top of the slide. The wheel was still spinning.
	[23] = {
		look = "night",
		setup = function(K, S)
			K.clearFX(); kitchen("day"); lightsOn(K)
			K.only() -- nobody in the shot
			if BIKE then BIKE:PivotTo(CFrame.new(-14, 13.2, -73.5) * CFrame.Angles(0, 0, math.rad(180))) end
			st.wheel = K.prop("Wheel", CFrame.new(-12.2, 13.6, -73.5))
		end,
		run = function(K, S)
			local w = st.wheel
			if w then
				local c
				c = RunService.Heartbeat:Connect(function(dt)
					if not w.Parent then c:Disconnect() return end
					w:PivotTo(w:GetPivot() * CFrame.Angles(dt * 9, 0, 0))
				end)
			end
			S.at(0.86, function() K.look("day"); K.setTime(8.5); K.lights(false) end)    -- "leo's bike": it is morning now
		end,
		beats = {
			{ frame = "wide", at = V3(-14, 10, -74), from = V3(1, 0.2, 0.35), span = 24 },     -- "In the morning": the dark park, the slide
			{ frame = "wide", at = V3(-14, 12.5, -73.5), from = V3(1, 0.1, 0.5), span = 14 },  -- "Leo's bike was on top of the slide"
			{ frame = "insert", focus = "Wheel", from = V3(1, 0.15, 0.3), span = 6 }, -- "the wheel was still spinning"
		},
	},

	---------------------------------------------------------------- 24: That's when I started noticing things about Juno.
	[24] = {
		look = "golden", clock = 16.8,
		setup = function(K, S)
			K.clearFX(); K.lights(false); bikeHome(); kitchen("day")
			sidewalkPair(K, "smile", "suspicious")
		end,
		run = function(K, S) end,
		beats = {
			{ frame = "close", actor = "Juno", angle = "eye_level", move = "push_in" },
		},
	},

	---------------------------------------------------------------- 25: She never ate the apple. Same apple, every day. Never one bite.
	[25] = {
		look = "golden", clock = 16.9,
		setup = function(K, S)
			K.clearFX(); K.lights(false); bikeHome(); kitchen("day")
			sidewalkPair(K, "smile", "suspicious")
		end,
		run = function(K, S)
			faceAt(K, S, "Sam", S.ev("bite_never") - 0.3, "worried", 0.3)
		end,
		beats = {
			{ frame = "medium", actor = "Juno", angle = "eye_level" },                                                   -- "She never ate the apple"
			-- Juno faces west, right hand at her -Z side, about hip height
			{ frame = "insert", at = { actor = "Juno", off = V3(-0.3, -1.1, -1.2) }, from = V3(-1, 0.25, -0.5), span = 2.6 }, -- "same apple every day": the unbitten apple
			{ frame = "close", actor = "Sam", angle = "three_quarter" },                                                  -- "never one bite"
		},
	},

	---------------------------------------------------------------- 26: Her porch light never came on. Nobody ever called her in. Nobody.
	[26] = {
		look = "golden", clock = 17.9,
		setup = function(K, S)
			K.clearFX(); bikeHome(); kitchen("day"); lightsOn(K)
			K.only("Juno")
			stand(K, "Juno", V3(-101, GY, 37.6), V3(-70, 3, 37.6), "neutral") -- in her dark doorway, facing the road
			K.hold("Juno", "Apple")
		end,
		run = function(K, S)
			faceAt(K, S, "Juno", 1.6, "sad", 0.5)
		end,
		beats = {
			{ frame = "wide", actor = "Juno", move = "pull_out" },     -- "Her porch light never came on": the dark yellow house
			{ frame = "close", actor = "Juno", angle = "eye_level" },  -- "Nobody ever called her in. Nobody."
		},
	},

	---------------------------------------------------------------- 27: I asked Mom about the yellow house. She stopped stirring the soup.
	[27] = {
		look = "day",
		setup = function(K, S)
			K.clearFX(); bikeHome(); kitchen("day"); lightsOn(K); K.interior()
			K.only("Mom", "Sam")
			stand(K, "Mom", V3(168.4, KY, -305), V3(160, 3, -298), "neutral")
			stand(K, "Sam", V3(164.5, KY, -307.5), V3(168.4, 3, -305), "worried")
			K.prop("SoupPot", CFrame.new(170.5, 4.15, -305))
		end,
		run = function(K, S)
			faceAt(K, S, "Mom", 2.0, "stare", 0.3) -- she stops stirring
		end,
		beats = {
			{ frame = "medium", actors = { "Sam", "Mom" }, side = V3(-0.3, 0, 1) },   -- "I asked Mom about the yellow house"
			{ frame = "close", actor = "Mom", angle = "three_quarter" },              -- "She stopped stirring the soup"
		},
	},

	---------------------------------------------------------------- 28: "Nobody's lived there in fifty years. Never let anything in."
	[28] = {
		look = "day",
		setup = function(K, S)
			K.clearFX(); bikeHome(); kitchen("day"); lightsOn(K); K.interior()
			K.only("Mom", "Sam")
			stand(K, "Mom", V3(168.4, KY, -305), V3(160, 3, -298), "worried")
			stand(K, "Sam", V3(164.5, KY, -307.5), V3(168.4, 3, -305), "worried")
			K.prop("SoupPot", CFrame.new(170.5, 4.15, -305))
		end,
		run = function(K, S)
			talk(K, S, "Mom", S.say0, S.say1 - S.say0)                               -- the whole quote
			faceAt(K, S, "Sam", 2.0, "scared", 0.4)
		end,
		beats = {
			{ frame = "medium", actor = "Mom", angle = "low" },                       -- "Nobody's lived there in fifty"
			{ frame = "close", actor = "Sam", angle = "high" },                       -- "years. Never let anything in." (Sam, reacting)
		},
	},

	---------------------------------------------------------------- 29: I didn't tell her what I'd already said.
	[29] = {
		look = "golden", clock = 16.8,
		setup = function(K, S)
			K.clearFX(); K.lights(false); bikeHome(); kitchen("day")
			K.only("Sam")
			stand(K, "Sam", V3(-34.5, GY, 8.6), V3(-70, 3, 8.6), "worried")
		end,
		run = function(K, S) end,
		beats = {
			{ frame = "close", actor = "Sam", angle = "high", move = "push_in" },
		},
	},

	---------------------------------------------------------------- 30: On Friday, Mom left for work at six. "Ring the bell. Lock the door. Don't answer."
	[30] = {
		look = "sunset", clock = 17.3,
		setup = function(K, S)
			K.clearFX(); K.lights(false); bikeHome(); kitchen("sunset")
			K.only("Mom", "Sam")
			stand(K, "Mom", V3(-37, GY, 6.5), V3(-70, 3, 6.5), "smile")
			stand(K, "Sam", V3(-33.8, GY, 11), V3(-70, 3, 11), "worried")
		end,
		run = function(K, S)
			animAt(K, S, "Mom", 1.0, "wave")                                          -- "Mom left for work at six"
			animAt(K, S, "Mom", 2.25, "point")                                        -- "Ring the bell."
			faceAt(K, S, "Mom", 2.25, "worried", 0.3)
			talk(K, S, "Mom", 2.3, S.say1 - 2.3)                                      -- "Ring the bell. Lock the door. Don't answer."
		end,
		beats = {
			{ frame = "wide", actor = "Mom", move = "pull_out" },                     -- "On Friday"
			{ frame = "medium", actor = "Mom", angle = "three_quarter" },             -- "Mom left for work at six"
			{ frame = "close", actor = "Mom", angle = "low" },                        -- "Ring the bell. Lock the door. Don't answer."
		},
	},

	---------------------------------------------------------------- 31: The lights came on. I rang the bell. (I locked the door: lock3 lands at the cut into line 32.)
	[31] = {
		look = "sunset", clock = 17.75,
		setup = function(K, S)
			K.clearFX(); K.lights(false); bikeHome(); kitchen("sunset")
			K.only("Sam")
			stand(K, "Sam", V3(-37.0, GY, 13.6), V3(-40.4, 3, 11.4), "worried") -- beside SamBell (-30.4, 7.4, 5.6), facing it
		end,
		run = function(K, S)
			S.at(0.2, function() lightsOn(K) end)                                     -- "the lights came on"
			local t = math.max(0, S.ev("ring3"))
			animAt(K, S, "Sam", t - 0.1, "point")                                     -- he pulls the bell
			S.at(t, function() K.ring("SamBell", 1.3) end)
			faceAt(K, S, "Sam", t + 0.5, "scared", 0.3)
		end,
		beats = {
			{ frame = "wide", actor = "Sam", move = "pull_out" },                     -- "The lights came on"
			{ frame = "medium", actor = "Sam", angle = "three_quarter" },             -- "I rang the bell"
		},
	},

	---------------------------------------------------------------- 32: Then, from the park: "Sam? It's Mom. I forgot my keys. Please, let me in." (offscreen voice)
	[32] = {
		look = "dusk",
		setup = function(K, S)
			K.clearFX(); bikeHome(); kitchen("dusk", false); lightsOn(K); K.interior()
			K.only("Sam")
			stand(K, "Sam", SAMDOOR, V3(160, 3, -301.5), "worried") -- back to the door, facing the room
		end,
		run = function(K, S)
			S.at(0.05, function()                                                      -- lock3: the bolt turns at the cut
				if not (THUMB and THUMB0) then return end
				local p = THUMB0.Position
				task.spawn(function()
					local t0 = os.clock()
					while os.clock() - t0 < 0.2 do
						local a = math.rad(90) * ((os.clock() - t0) / 0.2)
						THUMB:PivotTo(CFrame.new(p) * CFrame.Angles(a, 0, 0) * CFrame.new(-p) * THUMB0)
						task.wait()
					end
					setThumb(true)
				end)
			end)
			faceAt(K, S, "Sam", 1.2, "scared", 0.4)
		end,
		beats = {
			THUMBPIN,                                                                  -- "then from the park:" the deadbolt turns
			{ frame = "close", actor = "Sam", angle = "high" },                        -- "Sam? It's Mom. I forgot my keys."
			{ frame = "medium", actor = "Sam", angle = "high", move = "push_in" },     -- "Please, let me in."
		},
	},

	---------------------------------------------------------------- 33: Her voice. Exactly her voice. I didn't move. I didn't answer.
	[33] = {
		look = "dusk",
		setup = function(K, S)
			K.clearFX(); bikeHome(); kitchen("dusk", true); lightsOn(K); K.interior()
			K.only("Sam")
			stand(K, "Sam", SAMDOOR, V3(160, 3, -301.5), "scared")
		end,
		run = function(K, S) end,
		beats = {
			{ frame = "close", actor = "Sam", angle = "high", move = "hold" },                          -- "Her voice."
			{ frame = "medium", actor = "Sam", angle = "eye_level", move = "static" },              -- "Exactly her voice": the dark window toward the park
			{ frame = "full", actor = "Sam", angle = "eye_level", move = "hold" },                      -- "I didn't move."
			{ frame = "close", actor = "Sam", angle = "three_quarter", move = "hold" },                 -- "I didn't answer."
		},
	},
}
