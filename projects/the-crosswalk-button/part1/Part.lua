-- "The Crosswalk Button" Part 1 (lines 1-20), all daylight (3:15 pm): The rule, warning, Leo, button clack, stranger across the street, walk signal.
local V3 = Vector3.new
local RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local function ped()
	return workspace.Set:FindFirstChild("PedSignal")
end

local function setButton(inward)
	local p = ped()
	local btn = p and p:FindFirstChild("ButtonPart")
	if btn then
		local x = inward and -53.88 or -54.08
		btn.CFrame = CFrame.new(x, 0.73 + 3.4, -45) * CFrame.Angles(0, 0, math.rad(90))
	end
end

local function setDisplay(icon, text, col)
	local p = ped()
	local scr = p and p:FindFirstChild("SignalScreen")
	local d = scr and scr:FindFirstChild("Display")
	local f = d and d:FindFirstChild("Frame")
	if f then
		local w = f:FindFirstChild("WalkIcon")
		local c = f:FindFirstChild("Countdown")
		if w and icon then w.Text = icon end
		if c and text then
			c.Text = text
			if col then c.TextColor3 = col end
		end
	end
end

local function setShoes(vis)
	local p = ped()
	local sh = p and p:FindFirstChild("LeoShoes")
	if sh then
		for _, c in ipairs(sh:GetChildren()) do
			c.Transparency = vis and 0 or 1
		end
	end
end


local function fresh(K, lights)
	K.clearFX()
	K.lights(lights ~= false)
	setButton(false)
	setDisplay("✋", "WAIT", Color3.fromRGB(255, 140, 0))
end

local function put(K, who, x, z, lookX, lookZ, face, anim)
	K.place(who, V3(x, 0, z), V3(lookX, 0, lookZ))
	K.face(who, face or "neutral", 0)
	K.anim(who, anim or "idle", 0.1)
end

-- walk/run `who` from (x0,z0) to (x,z) at time t; optionally play `after` once it arrives (K.walk ends in idle)
local function go(K, S, who, t, x0, z0, x, z, spd, after, face)
	S.at(math.max(0, t), function() K.walk(who, V3(x, 0, z), spd) end)
	if after then
		local d = math.sqrt((x - x0) ^ 2 + (z - z0) ^ 2)
		S.at(t + d / spd + 0.15, function()
			K.anim(who, after, 0.15)
			if face then K.face(who, face, 0.3) end
		end)
	end
end

local function cue(K, S, who, t, anim, face, say)
	S.at(math.max(0, t), function()
		if anim then K.anim(who, anim, 0.15) end
		if face then K.face(who, face, 0.3) end
		if say then K.talk(who, say) end
	end)
end

-- Staging reference coordinates (all daylight, 3:15 pm = clock 15.25):
-- Near curb (Sam side): x = -54, z = -43.5 (Sam) / -47.5 (Leo); pole + button at (-53.5, -45)
-- Far curb (Tall side): x = -84, z = -47 ; crosswalk center: x = -70, z = -48
-- Characters >= 3.8 studs apart; walkers use K.walk (go helper), K.place only for a line's first beat.

return {
	---------------------------------------------------------------- 1: HOOK. At the Birch Street crosswalk, if the yellow button clicks...
	[1] = {
		look = "day", clock = 15.25, beat = "hook",
		setup = function(K, S)
			fresh(K, true)
			setShoes(true)
			K.only("Sam", "Tall")
			put(K, "Sam", -55, -37.5, -70, -45, "scared", "cower")
			put(K, "Tall", -84, -47, -70, -47, "stare", "zombie")
			setButton(true)
			setDisplay("🚶", "10", Color3.fromRGB(255, 255, 255))
		end,
		run = function(K, S)
			cue(K, S, "Sam", 2.71, "disagree", "worried")
			cue(K, S, "Tall", 4.19, "sneaky", "creepy")
		end,
		beats = {
			-- 1.1 "at the Birch Street crosswalk": HOOK = the empty red sneakers on the stripe (the figure is an all-black silhouette, unreadable up close)
			{ frame = "insert", focus = "LeoShoes", from = V3(0.4, 1.0, 0.2), move = "push_in", move_strength = 0.2 },
			-- 1.2 "if the yellow button clicks": the button box
			{ frame = "insert", from = V3(-1, 0.12, 0), focus = "ButtonBox", angle = "low", move = "push_in" },
			-- 1.3 "never step off the curb"
			{ frame = "close", actor = "Sam", angle = "three_quarter" },
			-- 1.4 "never reaches the other side": the street, Sam on the near curb, the figure across
			{ frame = "wide", actors = { "Sam", "Tall" }, side = V3(0, 0, 1), angle = "high" },
		},
	},

	---------------------------------------------------------------- 2: So before every crossing, we check. Hands deep in our pockets...
	[2] = {
		look = "day", clock = 15.25,
		setup = function(K, S)
			fresh(K, false)
			K.only("Sam", "Leo")
			put(K, "Sam", -50, -34, -55, -37.5, "suspicious", "idle")
			put(K, "Leo", -50, -38, -54, -47.5, "smile", "idle")
		end,
		run = function(K, S)
			go(K, S, "Sam", 0, -50, -34, -55, -37.5, 8, "shy", "suspicious")
			go(K, S, "Leo", 0, -50, -38, -56.5, -41.5, 8, "shy", "smile")
		end,
		beats = {
			-- 2.1 "so before every crossing": both walk up to the curb (follow)
			{ frame = "medium", actors = { "Sam", "Leo" }, side = V3(1, 0, 0.6), angle = "three_quarter", move = "track" },
			-- 2.2 "eyes on the light": reveal of the signal head
			{ frame = "insert", from = V3(-1, 0.12, 0), focus = "SignalHead", angle = "low", move = "tilt_up" },
		},
	},

	---------------------------------------------------------------- 3: Screwed to the steel pole, a dented yellow box reads...
	[3] = {
		look = "day", clock = 15.25,
		setup = function(K, S)
			fresh(K, false)
			K.only("Sam")
			put(K, "Sam", -57, -41.5, -54, -45, "suspicious", "idle")
			setDisplay("✋", "0", Color3.fromRGB(255, 0, 0))
		end,
		run = function(K, S)
			go(K, S, "Sam", 0, -57, -41.5, -55, -37.5, 6, "point2", "neutral")
		end,
		beats = {
			-- 3.1 "screwed to the steel pole": Sam points up at it
			{ frame = "close", actor = "Sam", angle = "three_quarter" },
			-- 3.2 "a dented yellow box reads": reveal
			{ frame = "insert", from = V3(-1, 0.12, 0), focus = "ButtonBox", angle = "eye_level", move = "tilt_up" },
			-- 3.3 "wait for audible chirp"
			{ frame = "insert", from = V3(-1, 0.12, 0), focus = "SignPlaque", angle = "eye_level", move = "push_in" },
			-- 3.4 "never cross on zero"
			{ frame = "close", actor = "Sam", angle = "three_quarter" },
		},
	},

	---------------------------------------------------------------- 4: Mrs. Okafor warned us when we were seven.
	[4] = {
		look = "day", clock = 15.25,
		setup = function(K, S)
			fresh(K, true)
			K.only("Okafor")
			put(K, "Okafor", -37, 13.6, -50, 13.6, "angry", "idle") -- porch
		end,
		run = function(K, S)
			go(K, S, "Okafor", 0, -37, 13.6, -40.5, 13.6, 6, "point2", "angry")
		end,
		beats = {
			{ frame = "close", actor = "Okafor", angle = "low" },
		},
	},

	---------------------------------------------------------------- 5: Since 1994, four kids have stepped down when the button clicked alone.
	[5] = {
		look = "day", clock = 15.25,
		setup = function(K, S)
			fresh(K, true)
			K.only("Sam")
			put(K, "Sam", -55, -37.5, -70, -48, "worried", "idle")
		end,
		run = function(K, S)
			cue(K, S, "Sam", 0.3, "cower", "scared")
		end,
		beats = {
			-- 5.1 "since 1994"
			{ frame = "close", actor = "Sam", angle = "three_quarter" },
			-- 5.2 "when the button clicked alone"
			{ frame = "insert", from = V3(-1, 0.12, 0), focus = "ButtonPart", angle = "three_quarter", move = "push_in" },
		},
	},

	---------------------------------------------------------------- 6: Their sneakers were left behind, neat on the white crosswalk stripe.
	[6] = {
		look = "day", clock = 15.25,
		setup = function(K, S)
			fresh(K, true)
			K.only("Sam")
			put(K, "Sam", -54, -41.5, -70, -48, "sad", "sad")
			setShoes(true)
		end,
		run = function(K, S)
			go(K, S, "Sam", 0.2, -54, -41.5, -55.5, -39, 6, "cower", "scared")
		end,
		beats = {
			-- 6.1 "their sneakers were left behind"
			{ frame = "close", actor = "Sam", angle = "low" },
			-- 6.2 "neat on the white crosswalk stripe": the sneakers (reveal)
			{ frame = "insert", focus = "LeoShoes", angle = "high", move = "tilt_up" },
		},
	},

	---------------------------------------------------------------- 7: My best friend Leo never believed town rules.
	[7] = {
		look = "day", clock = 15.25,
		setup = function(K, S)
			fresh(K, false)
			K.only("Leo")
			put(K, "Leo", -52, -12, -52, -40, "smirk", "shrug")
			setShoes(false)
		end,
		run = function(K, S)
			go(K, S, "Leo", 1.0, -52, -12, -52, -30, 13, "haha", "laugh")
		end,
		beats = {
			-- Leo shrugs, then runs ahead (follow)
			{ frame = "medium", actor = "Leo", angle = "three_quarter", move = "track" },
		},
	},

	---------------------------------------------------------------- 8: He wore worn red high-tops and always ran ahead.
	[8] = {
		look = "day", clock = 15.25,
		setup = function(K, S)
			fresh(K, false)
			K.only("Leo")
			put(K, "Leo", -52, -14, -52, -43, "glee", "idle")
		end,
		run = function(K, S)
			go(K, S, "Leo", 0.1, -52, -14, -56.5, -41.5, 13, "celebrate", "glee")
		end,
		beats = {
			-- red high-tops running (follow the feet)
			{ frame = "full", actor = "Leo", angle = "low", move = "track" },   -- the red high-tops running: a follow shot (a 2.5-stud insert lost him at run speed)
		},
	},

	---------------------------------------------------------------- 9: "It is just a sticky relay, Sam. Watch."
	[9] = {
		look = "day", clock = 15.25,
		setup = function(K, S)
			fresh(K, false)
			K.only("Leo", "Sam")
			put(K, "Leo", -56.5, -40, -54.5, -45, "smirk", "idle")
			put(K, "Sam", -52, -36, -56.5, -41.5, "worried", "shy")
		end,
		run = function(K, S)
			go(K, S, "Leo", 0, -56.5, -40, -56.5, -41.5, 7, "point2", "smirk")
			S.at(0.7, function() K.talk("Leo", 1.2) end)
		end,
		beats = {
			{ frame = "close", actor = "Leo", angle = "three_quarter" },
		},
	},

	---------------------------------------------------------------- 10: Before every street, we had a pact: "Count the stripes. Eyes on the curb."
	[10] = {
		look = "day", clock = 15.25,
		setup = function(K, S)
			fresh(K, false)
			K.only("Sam", "Leo")
			put(K, "Sam", -51, -33, -55, -37.5, "neutral", "idle")
			put(K, "Leo", -51, -37, -56.5, -41.5, "smile", "idle")
		end,
		run = function(K, S)
			go(K, S, "Sam", 0, -51, -33, -55, -37.5, 9, "agree", "neutral")
			go(K, S, "Leo", 0, -51, -37, -56.5, -41.5, 9, "salute", "smile")
		end,
		beats = {
			-- 10.1 "before every street": the two walking in (follow)
			{ frame = "medium", actors = { "Sam", "Leo" }, side = V3(1, 0, 0.6), angle = "three_quarter", move = "track" },
			-- 10.2 "we had a pact"
			{ frame = "close", actor = "Sam", angle = "three_quarter" },
			-- 10.3 "count the stripes": the ground in front of Leo
			{ frame = "insert", at = { actor = "Leo", off = V3(-3, -0.3, 0) }, angle = "high" },
		},
	},

	---------------------------------------------------------------- 11: Last Tuesday at 3:15, the sun beat down behind the hardware store.
	[11] = {
		look = "day", clock = 15.25,
		setup = function(K, S)
			fresh(K, false)
			K.only("Sam", "Leo")
			put(K, "Sam", -52, 0, -52, -30, "smile", "idle")
			put(K, "Leo", -52, -4, -52, -30, "smirk", "idle")
		end,
		run = function(K, S)
			go(K, S, "Sam", 0, -52, 0, -52, -22, 7)
			go(K, S, "Leo", 0, -52, -4, -52, -26, 7)
		end,
		beats = {
			-- 11.1 "last Tuesday at 3:15": the pair walking (follow)
			{ frame = "medium", actors = { "Sam", "Leo" }, side = V3(0.7, 0, 0.7), angle = "three_quarter", move = "track" },
			-- 11.2 "the sun beat down behind the hardware store"
			{ frame = "insert", focus = "BusStop", move = "tilt_up" },   -- the bus stop itself (the old wide hid it behind its own roof)
		},
	},

	---------------------------------------------------------------- 12: We were heading home past the bus stop.
	[12] = {
		look = "day", clock = 15.25,
		setup = function(K, S)
			fresh(K, false)
			K.only("Sam", "Leo")
			put(K, "Sam", -52, -22, -52, -34, "smile", "idle")
			put(K, "Leo", -52, -26, -52, -38, "smirk", "idle")
		end,
		run = function(K, S)
			go(K, S, "Sam", 0, -52, -22, -52, -34, 8)
			go(K, S, "Leo", 0, -52, -26, -52, -38, 8)
		end,
		beats = {
			-- walking home, the bus stop across the road behind them (follow, 3/4 from behind)
			{ frame = "medium", actors = { "Sam", "Leo" }, side = V3(0.7, 0, 0.7), angle = "three_quarter", move = "track" },
		},
	},

	---------------------------------------------------------------- 13: The crosswalk pole stood ten yards ahead. Nobody was near it.
	[13] = {
		look = "day", clock = 15.25,
		setup = function(K, S)
			fresh(K, true)
			K.only("Sam", "Leo")
			put(K, "Sam", -52, -34, -53.5, -45, "suspicious", "point2")
			put(K, "Leo", -56, -38, -53.5, -45, "neutral", "idle")
		end,
		run = function(K, S)
			go(K, S, "Leo", 0.3, -56, -38, -56.5, -41.5, 6)
			go(K, S, "Sam", 1.6, -52, -34, -53.5, -38, 5)
		end,
		beats = {
			{ frame = "close", actor = "Sam", angle = "three_quarter" },
		},
	},

	---------------------------------------------------------------- 14: CLACK.
	[14] = {
		look = "day", clock = 15.25,
		setup = function(K, S)
			fresh(K, true)
			K.only("Sam", "Leo")
			put(K, "Sam", -53.5, -38, -53.5, -45, "shocked", "cower")
			put(K, "Leo", -56.5, -41.5, -53.5, -45, "shocked", "cower")
			setButton(true)
		end,
		run = function(K, S)
			setButton(true)
		end,
		beats = {
			{ frame = "insert", from = V3(-1, 0.12, 0), focus = "ButtonPart", angle = "low", move = "snap_zoom" },
		},
	},

	---------------------------------------------------------------- 15: The heavy yellow button punched inward with a violent metallic snap.
	[15] = {
		look = "day", clock = 15.25,
		setup = function(K, S)
			fresh(K, true)
			K.only("Sam", "Leo")
			put(K, "Sam", -53.5, -38, -53.5, -45, "scared", "cower")
			put(K, "Leo", -56.5, -41.5, -53.5, -45, "shocked", "confused")
			setButton(true)
		end,
		run = function(K, S)
			cue(K, S, "Leo", 2.04, "cower", "scared")
		end,
		beats = {
			-- 15.1 "the heavy yellow button punched inward"
			{ frame = "insert", from = V3(-1, 0.12, 0), focus = "ButtonPart", angle = "three_quarter", move = "push_in" },
			-- 15.2 "a violent metallic snap"
			{ frame = "close", actor = "Leo", angle = "three_quarter" },
		},
	},

	---------------------------------------------------------------- 16: The speaker on the pole gave three sharp, broken chirps.
	[16] = {
		look = "day", clock = 15.25,
		setup = function(K, S)
			fresh(K, true)
			K.only("Sam", "Leo")
			put(K, "Sam", -53.5, -38, -53.5, -45, "worried", "cower")
			put(K, "Leo", -56.5, -41.5, -53.5, -45, "worried", "idle")
			setButton(true)
		end,
		run = function(K, S)
			cue(K, S, "Sam", 1.86, "cower", "uhoh")
		end,
		beats = {
			-- 16.1 "the speaker on the pole": the signal head
			{ frame = "insert", from = V3(-1, 0.12, 0), focus = "SignalHead", angle = "low", move = "push_in" },
			-- 16.2 "broken chirps"
			{ frame = "close", actor = "Sam", angle = "three_quarter" },
		},
	},

	---------------------------------------------------------------- 17: Across the empty road, the streetlight flickered.
	[17] = {
		look = "day", clock = 15.25,
		setup = function(K, S)
			fresh(K, true)
			K.only("Sam", "Leo")
			put(K, "Sam", -53.5, -38, -84, -47, "scared", "idle")
			put(K, "Leo", -56.5, -41.5, -84, -47, "stare", "idle")
			setButton(true)
		end,
		run = function(K, S)
			go(K, S, "Sam", 0.2, -53.5, -38, -55, -37.5, 6, "confused", "worried")
			go(K, S, "Leo", 0.2, -56.5, -41.5, -56.5, -41.5, 6, "cower", "stare")
			-- the streetlight flickers (a lamp effect only: the scene stays daylight)
			S.at(1.2, function() K.lights(false) end)
			S.at(1.4, function() K.lights(true) end)
			S.at(1.7, function() K.lights(false) end)
			S.at(1.9, function() K.lights(true) end)
		end,
		beats = {
			-- 17.1 "across the empty road": Sam looks
			{ frame = "close", actor = "Sam", angle = "three_quarter" },
			-- 17.2 "the streetlight flickered": reveal of the lamp over the far curb
			{ frame = "insert", focus = "Lamp1", move = "tilt_up" },
		},
	},

	---------------------------------------------------------------- 18: Under the lamp, a tall figure in a red jacket stood on the far curb.
	[18] = {
		look = "day", clock = 15.25,
		setup = function(K, S)
			fresh(K, true)
			K.only("Tall", "Sam", "Leo")
			put(K, "Tall", -87, -47, -70, -47, "creepy", "idle")
			put(K, "Sam", -55, -37.5, -84, -47, "scared", "cower")
			put(K, "Leo", -56.5, -41.5, -84, -47, "shocked", "cower")
		end,
		run = function(K, S)
			go(K, S, "Tall", 0.2, -87, -47, -84, -47, 5, "zombie", "creepy")
		end,
		beats = {
			-- 18.1 "a tall figure in a red jacket": reveal tilting up onto him
			{ frame = "close", actor = "Tall", angle = "three_quarter", move = "tilt_up" },
			-- 18.2 "on the far curb"
			{ frame = "medium", actor = "Tall", angle = "three_quarter" },   -- was an 81-stud wide that sat still for 1.6 s
		},
	},

	---------------------------------------------------------------- 19: Leo froze. "Sam... why is he wearing my jacket?"
	[19] = {
		look = "day", clock = 15.25,
		setup = function(K, S)
			fresh(K, true)
			K.only("Leo", "Sam", "Tall")
			put(K, "Leo", -56.5, -41.5, -84, -47, "shocked", "cower")
			put(K, "Sam", -55, -37.5, -84, -47, "scared", "confused")
			put(K, "Tall", -84, -47, -70, -47, "creepy", "zombie")
		end,
		run = function(K, S)
			cue(K, S, "Leo", 1.18, "louder", "shocked", 1.3)
		end,
		beats = {
			-- 19.1 "Leo froze"
			{ frame = "close", actor = "Leo", angle = "three_quarter" },
			-- 19.2 "why is he wearing my jacket": the red jacket on the figure
			{ frame = "insert", at = { actor = "Tall", off = V3(0, 2, 0) }, span = 3, angle = "eye_level", move = "push_in" },
		},
	},

	---------------------------------------------------------------- 20: The signal flipped to the walking white man. The digital timer started at ten.
	[20] = {
		look = "day", clock = 15.25,
		setup = function(K, S)
			fresh(K, true)
			K.only("Sam", "Leo", "Tall")
			put(K, "Leo", -56.5, -41.5, -70, -47.5, "hypno", "zombie")
			put(K, "Sam", -55, -37.5, -56.5, -41.5, "scared", "cower")
			put(K, "Tall", -84, -47, -70, -47, "creepy", "zombie")
			setButton(true)
			setDisplay("✋", "WAIT", Color3.fromRGB(255, 140, 0))
		end,
		run = function(K, S)
			S.at(0.3, function() setDisplay("🚶", "10", Color3.fromRGB(255, 255, 255)) end)
		end,
		beats = {
			-- 20.1 "the signal flipped to the walking white man"
			{ frame = "insert", from = V3(-1, 0.12, 0), focus = "SignalScreen", angle = "eye_level", move = "push_in" },
			-- 20.2 "the digital timer started at ten": Leo drawn to it
			{ frame = "close", actor = "Leo", angle = "three_quarter" },
		},
	},
}
