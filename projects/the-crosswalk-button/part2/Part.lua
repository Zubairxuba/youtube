-- "The Crosswalk Button" Part 2 (lines 21-41), all daylight (3:15 pm): The countdown, the mirror steps, liquid asphalt, the button slam, empty shoes, the pact.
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

local function setLiquid(vis)
	local p = ped()
	local liq = p and p:FindFirstChild("LiquidAsphalt")
	if liq then
		liq.Transparency = vis and 0.05 or 1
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
	setLiquid(false)
	setShoes(false)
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

local RED = Color3.fromRGB(255, 0, 0)
local WHITE = Color3.fromRGB(255, 255, 255)
-- Staging: Sam on the near curb (-54,-43.5); Leo walks -55 -> -69.5 at z -47.5; Tall walks -84 -> -74.5 at z -47. Always >= 3.8 apart.

return {
	---------------------------------------------------------------- 21: "Leo, stay on the curb! Do not look at him!"
	[21] = {
		look = "day", clock = 15.25,
		setup = function(K, S)
			fresh(K, true)
			K.only("Sam", "Leo", "Tall")
			put(K, "Sam", -55, -37.5, -56.5, -41.5, "scared", "idle")
			put(K, "Leo", -56.5, -41.5, -70, -47.5, "hypno", "zombie")
			put(K, "Tall", -84, -47, -70, -47, "creepy", "zombie")
			setButton(true)
			setDisplay("🚶", "10", WHITE)
		end,
		run = function(K, S)
			cue(K, S, "Sam", 0.1, "louder", "scared", 1.2)
			cue(K, S, "Sam", 1.29, "point2", "shocked", 0.8)
		end,
		beats = {
			-- 21.1 "Leo, stay on the curb!"
			{ frame = "close", actor = "Sam", angle = "three_quarter" },
			-- 21.2 "Do not look at him!": Leo does not listen
			{ frame = "close", actor = "Leo", angle = "three_quarter" },
		},
	},

	---------------------------------------------------------------- 22: But Leo was already stepping down. Like a sleepwalker pulled by a wire.
	[22] = {
		look = "day", clock = 15.25,
		setup = function(K, S)
			fresh(K, true)
			K.only("Leo", "Sam", "Tall")
			put(K, "Leo", -56.5, -41.5, -70, -47.5, "hypno", "zombie")
			put(K, "Sam", -55, -37.5, -56.5, -41.5, "scared", "cower")
			put(K, "Tall", -84, -47, -70, -47, "creepy", "zombie")
			setButton(true)
			setDisplay("🚶", "10", WHITE)
		end,
		run = function(K, S)
			-- slow sleepwalk off the curb
			go(K, S, "Leo", 0.3, -56.5, -41.5, -60.5, -47.5, 5.5, "zombie", "hypno")
		end,
		beats = {
			-- 22.1 "Leo was already stepping down": follow him off the curb
			{ frame = "medium", actor = "Leo", angle = "three_quarter", move = "track" },
			-- 22.2 "like a sleepwalker pulled by a wire"
			{ frame = "close", actor = "Leo", angle = "low" },
		},
	},

	---------------------------------------------------------------- 23: Nine. Eight. Seven.
	[23] = {
		look = "day", clock = 15.25,
		setup = function(K, S)
			fresh(K, true)
			K.only("Leo", "Sam", "Tall")
			put(K, "Leo", -60.5, -47.5, -70, -47.5, "hypno", "zombie")
			put(K, "Sam", -55, -37.5, -60, -47.5, "scared", "cower")
			put(K, "Tall", -84, -47, -70, -47, "creepy", "zombie")
			setButton(true)
			setDisplay("🚶", "9", WHITE)
		end,
		run = function(K, S)
			go(K, S, "Leo", 0, -60.5, -47.5, -62.5, -47.5, 5, "zombie", "hypno")
			S.at(0.45, function() setDisplay("🚶", "8", Color3.fromRGB(255, 200, 50)) end)
			S.at(0.9, function() setDisplay("🚶", "7", Color3.fromRGB(255, 180, 50)) end)
		end,
		beats = {
			{ frame = "insert", from = V3(-1, 0.12, 0), focus = "SignalScreen", angle = "eye_level", move = "push_in" },
		},
	},

	---------------------------------------------------------------- 24: The figure across the street stepped onto the asphalt at the exact same second.
	[24] = {
		look = "day", clock = 15.25,
		setup = function(K, S)
			fresh(K, true)
			K.only("Tall", "Leo")
			put(K, "Tall", -84, -47, -70, -47, "creepy", "zombie")
			put(K, "Leo", -62.5, -47.5, -70, -47.5, "hypno", "zombie")
			setButton(true)
			setDisplay("🚶", "7", Color3.fromRGB(255, 180, 50))
		end,
		run = function(K, S)
			go(K, S, "Tall", 0.1, -84, -47, -81.5, -47, 4.5, "zombie", "creepy")
			go(K, S, "Leo", 2.18, -62.5, -47.5, -64.5, -47.5, 5, "zombie", "hypno")
		end,
		beats = {
			-- 24.1 "the figure stepped onto the asphalt": follow him
			{ frame = "medium", actor = "Tall", angle = "three_quarter", move = "track" },
			-- 24.2 "at the exact same second": Leo steps too
			{ frame = "close", actor = "Leo", angle = "three_quarter" },
		},
	},

	---------------------------------------------------------------- 25: Six. Five. Four.
	[25] = {
		look = "day", clock = 15.25,
		setup = function(K, S)
			fresh(K, true)
			K.only("Leo", "Sam", "Tall")
			put(K, "Leo", -64.5, -47.5, -70, -47.5, "hypno", "zombie")
			put(K, "Sam", -55, -37.5, -64.5, -47.5, "scared", "cower")
			put(K, "Tall", -81.5, -47, -70, -47, "creepy", "zombie")
			setButton(true)
			setDisplay("🚶", "6", Color3.fromRGB(255, 120, 20))
		end,
		run = function(K, S)
			go(K, S, "Leo", 0.2, -64.5, -47.5, -66, -47.5, 5.5, "zombie", "hypno")
			go(K, S, "Tall", 0.2, -81.5, -47, -80, -47, 4.5, "zombie", "creepy")
			S.at(0.45, function() setDisplay("🚶", "5", Color3.fromRGB(255, 120, 20)) end)
			S.at(0.95, function() setDisplay("🚶", "4", Color3.fromRGB(255, 90, 20)) end)
		end,
		beats = {
			{ frame = "insert", from = V3(-1, 0.12, 0), focus = "SignalScreen", angle = "eye_level", move = "push_in" },
		},
	},

	---------------------------------------------------------------- 26: With every step Leo took, his shoes left dusty, fading prints.
	[26] = {
		look = "day", clock = 15.25,
		setup = function(K, S)
			fresh(K, true)
			K.only("Leo")
			put(K, "Leo", -66, -47.5, -70, -47.5, "worried", "zombie")
			setButton(true)
			setDisplay("🚶", "4", Color3.fromRGB(255, 90, 20))
		end,
		run = function(K, S)
			go(K, S, "Leo", 0.1, -66, -47.5, -67, -47.5, 5, "zombie", "worried")
			go(K, S, "Leo", 1.9, -67, -47.5, -68, -47.5, 5, "zombie", "worried")
		end,
		beats = {
			-- 26.1 "with every step Leo took": follow
			{ frame = "medium", actor = "Leo", angle = "three_quarter", move = "track" },
			-- 26.2 "his shoes left dusty, fading prints": the shoes and prints
			{ frame = "insert", at = { actor = "Leo", off = V3(0, 0.25, 0) }, span = 2.5, angle = "high", move = "track" },
		},
	},

	---------------------------------------------------------------- 27: And the stranger walking toward him grew solid. Heavy boots striking the tarmac.
	[27] = {
		look = "day", clock = 15.25,
		setup = function(K, S)
			fresh(K, true)
			K.only("Tall", "Leo")
			put(K, "Tall", -80, -47, -70, -47, "stare", "zombie")
			put(K, "Leo", -68, -47.5, -80, -47, "scared", "cower")
			setButton(true)
			setDisplay("🚶", "3", Color3.fromRGB(255, 60, 20))
		end,
		run = function(K, S)
			go(K, S, "Tall", 0.2, -80, -47, -75.5, -47, 4.5, "zombie", "creepy")
			go(K, S, "Tall", 2.3, -75.5, -47, -74.5, -47, 4.5, "zombie", "creepy")
		end,
		beats = {
			-- 27.1 "the stranger walking toward him": follow
			{ frame = "medium", actor = "Tall", angle = "three_quarter", move = "track" },
			-- 27.2 "heavy boots striking the tarmac"
			{ frame = "full", actor = "Tall", angle = "three_quarter", move = "track" },   -- the figure is all black: its walking silhouette reads, its boots do not
		},
	},

	---------------------------------------------------------------- 28: Three. Two.
	[28] = {
		look = "day", clock = 15.25,
		setup = function(K, S)
			fresh(K, true)
			K.only("Sam", "Leo", "Tall")
			put(K, "Sam", -55, -37.5, -68, -47.5, "scared", "cower")
			put(K, "Leo", -68, -47.5, -55, -37.5, "scared", "cower")
			put(K, "Tall", -74.5, -47, -70, -47, "creepy", "zombie")
			setButton(true)
			setDisplay("🚶", "3", Color3.fromRGB(255, 60, 20))
		end,
		run = function(K, S)
			go(K, S, "Leo", 0.3, -68, -47.5, -68.4, -47.5, 5, "cower", "scared")
			S.at(0.6, function() setDisplay("✋", "2", Color3.fromRGB(255, 30, 20)) end)
		end,
		beats = {
			{ frame = "insert", from = V3(-1, 0.12, 0), focus = "SignalScreen", angle = "eye_level", move = "push_in" },
		},
	},

	---------------------------------------------------------------- 29: Leo stopped dead in the center stripe. His face turned toward me, pale and terrified.
	[29] = {
		look = "day", clock = 15.25, beat = "twist",
		setup = function(K, S)
			fresh(K, true)
			K.only("Leo", "Tall")
			put(K, "Leo", -69.5, -47.5, -55, -37.5, "scared", "zombie")   -- stopped dead, face turned toward Sam (same as 30-31)
			put(K, "Tall", -74.5, -47, -69, -47, "creepy", "zombie")
			setButton(true)
			setDisplay("✋", "1", RED)
		end,
		run = function(K, S)
			cue(K, S, "Leo", 0.2, nil, "scared")
			S.at(1.7, function() K.turn("Leo", V3(-54, 0, -43.5)); K.face("Leo", "scared", 0.2) end)
			cue(K, S, "Leo", 2.85, nil, "cry")
		end,
		beats = {
			-- 29.1 "Leo stopped dead in the center stripe"
			{ frame = "close", actor = "Leo", angle = "three_quarter" },   -- camera on Sam's side; the figure stays behind Leo, out of the lens line
			-- 29.2 "his face turned toward me"
			{ frame = "close", actor = "Leo", angle = "dutch" },
			-- 29.3 "pale and terrified": the held beat right before the scare
			{ frame = "close", actor = "Leo", angle = "eye_level", move = "hold" },
		},
	},

	---------------------------------------------------------------- 30: "Sam... I cannot lift my feet!"
	[30] = {
		look = "day", clock = 15.25, beat = "scare",
		setup = function(K, S)
			fresh(K, true)
			K.only("Leo", "Sam")
			put(K, "Leo", -69.5, -47.5, -55, -37.5, "cry", "zombie")
			put(K, "Sam", -55, -37.5, -69.5, -47.5, "scared", "idle")
			setButton(true)
			setDisplay("✋", "1", RED)
		end,
		run = function(K, S)
			cue(K, S, "Leo", 0.2, nil, "cry", 1.4)
			cue(K, S, "Sam", 0.3, "beckon", "scared")
		end,
		beats = {
			{ frame = "close", actor = "Leo", angle = "dutch", move = "push_in" },
		},
	},

	---------------------------------------------------------------- 31: The timer hit zero. The asphalt beneath Leo turned black and liquid, like deep water.
	[31] = {
		look = "day", clock = 15.25, beat = "scare",
		setup = function(K, S)
			fresh(K, true)
			K.only("Leo", "Tall")
			put(K, "Leo", -69.5, -47.5, -55, -37.5, "cry", "zombie")
			put(K, "Tall", -74.5, -47, -69.5, -47.5, "creepy", "zombie")
			setButton(true)
			setDisplay("✋", "0", RED)
		end,
		run = function(K, S)
			S.at(1.2, function() setLiquid(true) end)
			cue(K, S, "Tall", 1.2, "sneaky", "creepy")
			cue(K, S, "Leo", 2.89, "dizzy", "shocked")
		end,
		beats = {
			-- 31.1 "the timer hit zero"
			{ frame = "insert", from = V3(-1, 0.12, 0), focus = "SignalScreen", angle = "low", move = "snap_zoom" },
			-- 31.2 "the asphalt beneath Leo turned black and liquid"
			{ frame = "insert", at = { actor = "Leo", off = V3(0, 0.2, 0) }, span = 4, angle = "high", move = "push_in" },
			-- 31.3 "like deep water"
			{ frame = "close", actor = "Leo", angle = "high" },
		},
	},

	---------------------------------------------------------------- 32: I lunged at the pole and slammed both palms onto the yellow button.
	[32] = {
		look = "day", clock = 15.25,
		setup = function(K, S)
			fresh(K, true)
			K.only("Sam")
			put(K, "Sam", -59.5, -42, -55.8, -45, "angry", "idle")
			setLiquid(true)
		end,
		run = function(K, S)
			go(K, S, "Sam", 0.1, -59.5, -42, -55.8, -45, 14, "herolanding", "angry")
		end,
		beats = {
			{ frame = "close", actor = "Sam", angle = "low", move = "track" },
		},
	},

	---------------------------------------------------------------- 33: CLACK.
	[33] = {
		look = "day", clock = 15.25,
		setup = function(K, S)
			fresh(K, true)
			K.only("Sam")
			put(K, "Sam", -55.8, -45, -53.5, -45, "angry", "tantrum")
			setButton(true)
			setLiquid(true)
		end,
		run = function(K, S)
			setButton(true)
		end,
		beats = {
			{ frame = "insert", from = V3(-1, 0.12, 0), focus = "ButtonPart", angle = "low", move = "snap_zoom" },
		},
	},

	---------------------------------------------------------------- 34: The countdown buzzer shrieked. Sparks flew from the metal box.
	[34] = {
		look = "day", clock = 15.25,
		setup = function(K, S)
			fresh(K, true)
			K.only("Sam")
			put(K, "Sam", -55.8, -45, -53.5, -45, "shocked", "cower")
			setButton(true)
			setDisplay("✋", "ERR", Color3.fromRGB(255, 255, 0))
			setLiquid(true)
		end,
		run = function(K, S)
			go(K, S, "Sam", 0.4, -55.8, -45, -57.5, -45, 6, "cower", "shocked")
			-- the display shrieks: flash ERR
			S.at(0.35, function() setDisplay("✋", "---", RED) end)
			S.at(0.7, function() setDisplay("✋", "ERR", Color3.fromRGB(255, 255, 0)) end)
			S.at(1.05, function() setDisplay("✋", "---", RED) end)
		end,
		beats = {
			-- 34.1 "the countdown buzzer shrieked"
			{ frame = "insert", from = V3(-1, 0.12, 0), focus = "SignalScreen", angle = "low", move = "push_in" },
			-- 34.2 "sparks flew from the metal box"
			{ frame = "insert", from = V3(-1, 0.12, 0), focus = "ButtonBox", angle = "low", move = "push_in" },
		},
	},

	---------------------------------------------------------------- 35: I threw myself forward, grabbed Leo by the jacket, and hauled him back over the curb.
	[35] = {
		look = "day", clock = 15.25,
		setup = function(K, S)
			fresh(K, true)
			K.only("Sam", "Leo")
			put(K, "Sam", -56, -46, -69.5, -47.5, "angry", "idle")
			put(K, "Leo", -69.5, -47.5, -56, -46, "scared", "cower")
			setLiquid(true)
		end,
		run = function(K, S)
			-- Sam sprints to Leo, grabs him, both go back to the curb
			go(K, S, "Sam", 0, -56, -46, -67.8, -47, 15)
			cue(K, S, "Sam", 1.0, "getout", "angry")
			cue(K, S, "Leo", 1.0, "cower", "scared")
			go(K, S, "Sam", 1.95, -67.8, -47, -55, -37.5, 10)
			go(K, S, "Leo", 1.95, -69.5, -47.5, -56.5, -41.5, 10)
		end,
		beats = {
			-- 35.1 "I threw myself forward": Sam runs (follow)
			{ frame = "close", actor = "Sam", angle = "three_quarter", move = "track" },
			-- 35.2 "grabbed Leo by the jacket": the red jacket
			{ frame = "insert", at = { actor = "Leo", off = V3(0, 1.9, 0) }, span = 2.5, angle = "eye_level", move = "push_in" },
			-- 35.3 "hauled him back over the curb": both move back (follow)
			{ frame = "medium", actors = { "Sam", "Leo" }, side = V3(0, 0, 1), angle = "eye_level", move = "track" },
		},
	},

	---------------------------------------------------------------- 36: The asphalt snapped solid. The streetlight died. The figure was gone.
	[36] = {
		look = "day", clock = 15.25,
		setup = function(K, S)
			fresh(K, false) -- streetlight dies (a lamp effect; the scene stays daylight)
			K.only("Sam", "Leo")
			put(K, "Sam", -55, -37.5, -70, -48, "worried", "cower")
			put(K, "Leo", -56.5, -41.5, -70, -48, "scared", "dizzy")
			setLiquid(false)
			setShoes(true)
			setDisplay("✋", "WAIT", Color3.fromRGB(255, 140, 0))
		end,
		run = function(K, S)
			cue(K, S, "Sam", 1.31, "sad", "worried")
			cue(K, S, "Leo", 2.31, "sad", "sad")
		end,
		beats = {
			-- 36.1 "the asphalt snapped solid"
			{ frame = "insert", at = V3(-70, 0, -48), from = V3(1, 0.5, 0), span = 6, angle = "high", move = "push_in" },
			-- 36.2 "the streetlight died": reveal of the lamp over the far curb
			{ frame = "insert", focus = "Lamp1", move = "tilt_up" },
			-- 36.3 "the figure was gone": the empty far curb
			{ frame = "insert", at = V3(-84, 3, -47), from = V3(1, 0.1, 0), span = 10 },   -- the empty far curb where the figure stood
		},
	},

	---------------------------------------------------------------- 37: In the center of the road, Leo's red sneakers sat empty on the white stripe.
	[37] = {
		look = "day", clock = 15.25,
		setup = function(K, S)
			fresh(K, false)
			K.only("Sam", "Leo")
			put(K, "Sam", -55, -37.5, -70, -48, "worried", "idle")
			put(K, "Leo", -56.5, -41.5, -70, -48, "sad", "sad")
			setShoes(true)
		end,
		run = function(K, S)
			cue(K, S, "Sam", 0.1, "point2", "worried")
		end,
		beats = {
			-- 37.1 "in the center of the road": Sam points
			{ frame = "close", actor = "Sam", angle = "three_quarter" },
			-- 37.2 "Leo's red sneakers sat empty on the white stripe": reveal
			{ frame = "insert", focus = "LeoShoes", angle = "high", move = "tilt_up" },
		},
	},

	---------------------------------------------------------------- 38: Now, Leo walks in silence. And he never runs ahead.
	[38] = {
		look = "day", clock = 15.25,
		setup = function(K, S)
			fresh(K, false)
			K.only("Sam", "Leo")
			put(K, "Sam", -52, -8, -52, -30, "neutral", "idle")
			put(K, "Leo", -52, -4, -52, -30, "sad", "idle")
			setShoes(false)
		end,
		run = function(K, S)
			-- slow, quiet walk: Leo stays beside/behind Sam
			go(K, S, "Sam", 0, -52, -8, -52, -24.5, 6)
			go(K, S, "Leo", 0, -52, -4, -52, -20.5, 6)
		end,
		beats = {
			-- 38.1 "Leo walks in silence": follow 3/4 from behind
			{ frame = "medium", actors = { "Sam", "Leo" }, side = V3(0.7, 0, 0.7), angle = "three_quarter", move = "track" },
			-- 38.2 "he never runs ahead"
			{ frame = "close", actor = "Leo", angle = "three_quarter" },
		},
	},

	---------------------------------------------------------------- 39: Every afternoon, we stop ten feet back from Birch Street.
	[39] = {
		look = "day", clock = 15.25,
		setup = function(K, S)
			fresh(K, false)
			K.only("Sam", "Leo")
			put(K, "Sam", -48, -35, -48, -43.5, "neutral", "idle")
			put(K, "Leo", -48, -39, -48, -47.5, "neutral", "idle")
		end,
		run = function(K, S)
			go(K, S, "Sam", 0, -48, -35, -48, -43.5, 7, "idle")
			go(K, S, "Leo", 0, -48, -39, -48, -47.5, 7, "idle")
			cue(K, S, "Sam", 1.4, "shrug", "smile")
		end,
		beats = {
			-- 39.1 "every afternoon": they walk up and stop (follow)
			{ frame = "medium", actors = { "Sam", "Leo" }, side = V3(1, 0, 0), angle = "three_quarter", move = "track" },
			-- 39.2 "we stop ten feet back"
			{ frame = "close", actor = "Sam", angle = "three_quarter" },
		},
	},

	---------------------------------------------------------------- 40: "Count the stripes. Eyes on the curb."
	[40] = {
		look = "golden", clock = 15.25,
		setup = function(K, S)
			fresh(K, false)
			K.only("Sam", "Leo")
			put(K, "Sam", -48, -43.5, -48, -47.5, "smile", "idle")
			put(K, "Leo", -48, -47.5, -48, -43.5, "smile", "idle")
		end,
		run = function(K, S)
			cue(K, S, "Sam", 0.2, "agree", "smile")
			cue(K, S, "Leo", 0.9, "salute", "smile")
		end,
		beats = {
			{ frame = "close", actor = "Sam", angle = "three_quarter" },
		},
	},

	---------------------------------------------------------------- 41: And if the button clicks first, we take the long way home.
	[41] = {
		look = "golden", clock = 15.25, beat = "ending",
		setup = function(K, S)
			fresh(K, false)
			K.only("Sam", "Leo")
			put(K, "Sam", -48, -43.5, -54, -45, "neutral", "idle")
			put(K, "Leo", -48, -47.5, -54, -45, "neutral", "shrug")
		end,
		run = function(K, S)
			S.at(0.5, function() setButton(true) end) -- the button clicks first
			cue(K, S, "Sam", 0.3, "shrug", "awkward")
			-- they turn and take the long way home, away from the crosswalk
			go(K, S, "Sam", 1.31, -48, -43.5, -48, -21.5, 8)
			go(K, S, "Leo", 1.31, -48, -47.5, -48, -25.5, 8)
		end,
		beats = {
			-- 41.1 "if the button clicks first"
			{ frame = "insert", from = V3(-1, 0.12, 0), focus = "ButtonBox", angle = "three_quarter", move = "push_in" },
			-- 41.2 "we take the long way home": follow them away
			{ frame = "wide", actors = { "Sam", "Leo" }, side = V3(-1, 0, 0), angle = "three_quarter", move = "pull_out" },
		},
	},
}
