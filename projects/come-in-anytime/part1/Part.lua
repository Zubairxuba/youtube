-- Come In Anytime, Part 1 (script lines 1-16: the rule, the bells, Juno, the race, "Come in anytime").
-- Beat starts below are relative to the line start (T.beats start minus the line's start).
local RunService = game:GetService("RunService")
local function V(x, y, z) return Vector3.new(x, y, z) end

------------------------------------------------------------------ module-load state
local BIKE0 = (pcall(function() return workspace.Set.Bike end) and workspace.Set.Bike:GetPivot()) or CFrame.new(-38, 2.48, -95)
local BIKE_SLIDE = CFrame.new(-14, 13.2, -73.5) * CFrame.Angles(0, 0, math.rad(180))
local WHEEL_AT = CFrame.new(-12.2, 13.6, -73.5)
local wheel1, hand1

------------------------------------------------------------------ helpers
local function bikeHome() pcall(function() workspace.Set.Bike:PivotTo(BIKE0) end) end
local function bikeSlide() pcall(function() workspace.Set.Bike:PivotTo(BIKE_SLIDE) end) end

-- streetlamps + porch bulbs; Juno's yellow house never gets light
local function lamps(K, on)
	pcall(K.lights, on)
	if on then
		pcall(function()
			for _, d in ipairs(workspace.Set.House4:GetDescendants()) do
				if d:IsA("Light") then d.Enabled = false end
			end
		end)
	end
end

local function ev(S, id, fallback)
	local ok, t = pcall(S.ev, id)
	return (ok and type(t) == "number") and t or fallback
end

-- clean slate: no old props, only these actors on set, all idle / neutral, bike back on the grass
local function stage(K, ...)
	K.clearFX()
	K.only(...)
	for _, n in ipairs({...}) do K.anim(n, "idle", 0.1); K.face(n, "neutral", 0) end
	bikeHome()
end

local function go(K, name, pos, speed) task.spawn(K.walk, name, pos, speed) end
local function say(K, S, name, rel, sec) S.at(rel, function() K.talk(name, sec) end) end
local function face(K, S, name, rel, preset, blend) S.at(rel, function() K.face(name, preset, blend or 0.25) end) end
local function kill(inst) if inst and inst.Parent then inst:Destroy() end end

-- play a one-shot gesture, then return to idle after `len` seconds
local function gesture(K, S, name, anim, rel, len)
	S.at(rel, function() K.anim(name, anim, 0.12) end)
	S.at(rel + len, function() K.anim(name, "idle", 0.25) end)
end

-- slide a prop between two CFrames (smoothstep)
local function glide(inst, a, b, dur)
	task.spawn(function()
		local t0 = os.clock()
		while inst.Parent do
			local u = math.clamp((os.clock() - t0) / dur, 0, 1)
			inst:PivotTo(a:Lerp(b, u * u * (3 - 2 * u)))
			if u >= 1 then break end
			task.wait()
		end
	end)
end

-- Birch Street sign on a pole at the park end, text facing north (+Z)
local function streetSign(K)
	local pole = Instance.new("Part"); pole.Name = "SignPole"; pole.Anchored = true; pole.CanCollide = false
	pole.Size = V(0.35, 6.5, 0.35); pole.Position = V(-49.5, 3.75, -60); pole.Color = Color3.fromRGB(70, 70, 75)
	pole.Parent = workspace.FX
	K.sign("BIRCH ST", CFrame.lookAt(V(-49.5, 6.9, -59.65), V(-49.5, 6.9, 0)), V(4.2, 1.3, 0.25),
		{bg = Color3.fromRGB(30, 95, 55), fg = Color3.new(1, 1, 1)})
end

-- Sam on his front steps looking at the street; Juno on the path (used by 3, 5, 14-16)
local function onSteps(K, withJuno)
	K.place("Sam", V(-34.5, 1, 8.6), V(-60, 1, 8.6))
	if withJuno then
		K.place("Juno", V(-40, 1, 5.5), V(-34.5, 1, 8.6))
		K.hold("Juno", "Apple")
	end
end

-- Sam and Juno side by side on the near sidewalk (x ~ -52) at z, facing home (north), Juno holding the apple
local function lineUp(K, z)
	K.place("Sam", V(-49.2, 1, z), V(-49.2, 1, z + 30))
	K.place("Juno", V(-53, 1, z - 0.5), V(-53, 1, z + 30))
	K.hold("Juno", "Apple")
end
-- the race home: Sam wins by a step, Juno lets him
local function race(K)
	go(K, "Sam", V(-49.2, 1, 8.6), 14)
	go(K, "Juno", V(-53, 1, 5.5), 12.5)
end

------------------------------------------------------------------ the part
return {
	-- 1 HOOK: night, Leo's bike on top of the slide, wheel spinning, a pale hand slips off; then Sam at his door at dusk
	[1] = {
		look = "night",
		beat = "hook",
		setup = function(K, S)
			stage(K, "Sam")
			lamps(K, true)
			bikeSlide()
			wheel1 = K.prop("Wheel", WHEEL_AT)
			hand1 = nil
			K.place("Sam", V(-34.5, 1, 8.6), V(-34.5, 1, -60))   -- far from the park shot; he is on set for the dusk cut
		end,
		run = function(K, S)
			local w = wheel1
			if w then
				local c
				c = RunService.Heartbeat:Connect(function(dt)
					if not w.Parent then c:Disconnect() return end
					w:PivotTo(w:GetPivot() * CFrame.Angles(dt * 9, 0, 0))
				end)
			end
			-- pale fingers over the slide's east edge, sliding down out of frame at hand_slip (~1.0 s)
			local slip = ev(S, "hand_slip", 1.0)
			S.at(math.max(slip - 0.35, 0), function()
				local a = CFrame.lookAt(V(-11.7, 12.3, -72.6), V(-11.7, 11.3, -72.6))
				local b = CFrame.lookAt(V(-11.7, 9.6, -72.6), V(-11.7, 8.6, -72.6))
				hand1 = K.prop("PaleHand", a)
				if hand1 then glide(hand1, a, b, 0.9) end
			end)
			-- beat 2 (1.83): cut to Birch Street at dusk; the park props go away behind the cut
			S.at(1.75, function()
				kill(hand1); kill(wheel1); bikeHome()
				K.look("dusk"); lamps(K, true)
			end)
			face(K, S, "Sam", 1.9, "worried", 0.4)
			face(K, S, "Sam", ev(S, "mom_boom", 4.93) - 0.1, "scared", 0.15)
		end,
		beats = {
			-- HOOK: low, the spinning wheel on the slide top with the pale hand below it
			{frame = "insert", focus = "Wheel", at = V(-12.2, 13.6, -73.5), from = V(1, 0.15, 0.3), angle = "low", move = "push_in", span = 6},
			-- "never answer a voice calling from the": Sam small at his door, the whole dusk street with its lamps lit
			{frame = "wide", actor = "Sam", angle = "eye_level"},
			-- "park, even if it sounds like your mom": Sam scared, still, then the boom
			{frame = "close", actor = "Sam", angle = "high"},
		},
	},

	-- 2: sunset, the park at the end of the street is empty
	[2] = {
		look = "sunset",
		setup = function(K, S)
			stage(K)
			lamps(K, true)
			streetSign(K)
		end,
		beats = {
			-- "after dark": the empty park and the dark pines
			{frame = "insert", at = V(-26, 3, -75), from = V(0.3, 0.15, 1), span = 22},
			-- "nobody goes near the park at the end of Birch Street": the street sign
			{frame = "insert", focus = "Sign", from = V(0.15, 0.05, 1), span = 5},
			-- "not even dogs": the empty seesaw
			{frame = "insert", at = V(-37, 2, -66), from = V(-1, 0.2, -0.1), span = 12},
		},
	},

	-- 3: sunset, the lights come on, every house rings its bell
	[3] = {
		look = "sunset",
		setup = function(K, S)
			stage(K, "Sam")
			lamps(K, false)
			onSteps(K, false)
			K.face("Sam", "neutral", 0)
		end,
		run = function(K, S)
			S.at(0.35, function() lamps(K, true) end)
			local b1 = ev(S, "bells1", 2.2)
			S.at(1.1, function() K.ring("SamBell", 1.6) end)
			S.at(b1 - 0.3, function() K.ring("OkaforBell", 1.5) end)
			S.at(ev(S, "bells1b", 2.6) - 0.3, function() K.ring("NeighborBell", 1.5) end)
			face(K, S, "Sam", 3.0, "worried", 0.4)
		end,
		beats = {
			-- "when the lights come on": a streetlamp glows
			{frame = "insert", at = V(-55, 9.5, -14), from = V(1, -0.6, 0.3), span = 5},
			-- "every house rings the bell by its door": the brass bell swings
			{frame = "insert", focus = "SamBell", from = V(-1, 0.1, 0.2), span = 2.6},
			-- "time to come in": Sam on the porch, the street behind him
			{frame = "medium", actor = "Sam", angle = "eye_level"},
		},
	},

	-- 4: dusk, the doors lock, the calling starts
	[4] = {
		look = "dusk",
		setup = function(K, S)
			stage(K)
			lamps(K, true)
		end,
		beats = {
			-- "then the doors lock": Sam's front door (the bolt lands on `locks`)
			{frame = "insert", at = V(-29.6, 4.6, 8.6), from = V(-1, 0.05, -0.15), span = 6},
			-- "and the calling starts": the dark park
			{frame = "insert", at = V(-26, 3, -70), from = V(-1, 0.25, 0.1), span = 26},
			-- "every voice, perfect": the slide against the dark pines
			{frame = "insert", at = V(-14, 6, -72), from = V(-0.4, 0.2, 1), span = 14},
		},
	},

	-- 5: sunset, Mom works nights, so Sam rings the bell
	[5] = {
		look = "sunset",
		setup = function(K, S)
			stage(K, "Sam")
			lamps(K, true)
			K.place("Sam", V(-34, 1, 7), V(-60, 1, 7))
			K.face("Sam", "sad", 0)
		end,
		run = function(K, S)
			S.at(math.max(ev(S, "our_bell", 2.6) - 0.15, 0), function() K.ring("SamBell", 1.6) end)
		end,
		beats = {
			-- "my mom works nights"
			{frame = "close", actor = "Sam", angle = "eye_level"},
			-- "so I'm the one who rings our bell": the bell swings on the word "bell"
			{frame = "insert", focus = "SamBell", from = V(-1, 0.1, 0.25), span = 2.6},
		},
	},

	-- 6: day, a girl moved into the yellow house across the street
	[6] = {
		look = "day",
		setup = function(K, S)
			stage(K, "Sam", "Juno")
			lamps(K, false)
			K.place("Sam", V(-52, 1, 0), V(-95, 1, 37))
			K.place("Juno", V(-98, 1, 38), V(-60, 1, 38))
			K.hold("Juno", "Apple")
			K.face("Juno", "smile", 0)
		end,
		run = function(K, S)
			gesture(K, S, "Juno", "wave", 3.1, 0.9)
		end,
		beats = {
			-- "that summer": Sam on the near sidewalk, the street between him and the yellow house
			{frame = "wide", actor = "Sam", angle = "eye_level"},
			-- "a girl moved into the yellow house across the street": the house, Juno in the yard
			{frame = "insert", at = V(-102.6, 5, 37), from = V(1, 0.03, 0.25), span = 30},
			-- "her name was Juno": she waves
			{frame = "close", actor = "Juno", angle = "eye_level"},
		},
	},

	-- 7: day, Juno on Sam's fence with the apple
	[7] = {
		look = "day",
		setup = function(K, S)
			stage(K, "Juno")
			lamps(K, false)
			K.sit("Juno", V(-47.2, 3.4, 16), V(-60, 3, 16))
			K.hold("Juno", "Apple")
			K.face("Juno", "smile", 0)
		end,
		beats = {
			-- "she was sitting on my fence when I": facing the lens from the street side
			{frame = "medium", actor = "Juno", angle = "eye_level"},
			-- "got off the bus, eating an apple": the red apple in her hand
			{frame = "close", actor = "Juno", angle = "three_quarter"},
		},
	},

	-- 8: golden, "Race you home?" she said (the start of the near sidewalk, x -52, z -34)
	[8] = {
		look = "golden",
		setup = function(K, S)
			stage(K, "Sam", "Juno")
			lamps(K, false)
			lineUp(K, -34)
			K.face("Juno", "smile", 0)
			K.face("Sam", "smile", 0)
		end,
		run = function(K, S)
			say(K, S, "Juno", 0.12, 1.05)
		end,
		beats = {
			{frame = "close", actor = "Juno", angle = "three_quarter"},
		},
	},

	-- 9: Sam: "Last one's it." and they run; she lets him win
	[9] = {
		look = "golden",
		setup = function(K, S)
			stage(K, "Sam", "Juno")
			lamps(K, false)
			lineUp(K, -34)
			K.face("Juno", "smile", 0)
			K.face("Sam", "smile", 0)
		end,
		run = function(K, S)
			say(K, S, "Sam", 0.5, 0.95)
			S.at(1.42, function() race(K) end)
			face(K, S, "Sam", 2.8, "laugh", 0.2)
		end,
		beats = {
			-- "I said, last one's it"
			{frame = "close", actor = "Sam", angle = "eye_level"},
			-- "and we ran, she let me win": both runners along the sidewalk
			{frame = "full", actors = {"Sam", "Juno"}, move = "track", angle = "eye_level"},
		},
	},

	-- 10: after that, every day: another run, another afternoon
	[10] = {
		look = "golden",
		setup = function(K, S)
			stage(K, "Sam", "Juno")
			lamps(K, false)
			lineUp(K, -24)
			K.face("Juno", "laugh", 0)
			K.face("Sam", "laugh", 0)
		end,
		run = function(K, S)
			S.at(0.1, function() race(K) end)
		end,
		beats = {
			-- "after that it was our thing"
			{frame = "full", actors = {"Sam", "Juno"}, move = "track", angle = "low"},
			-- "every day"
			{frame = "medium", actor = "Juno", angle = "three_quarter"},
		},
	},

	-- 11: "Race you home?"
	[11] = {
		look = "golden",
		setup = function(K, S)
			stage(K, "Sam", "Juno")
			lamps(K, false)
			lineUp(K, -34)
			K.face("Juno", "smile", 0)
			K.face("Sam", "smile", 0)
		end,
		run = function(K, S)
			say(K, S, "Juno", 0.1, 1.5)
			gesture(K, S, "Juno", "point", 0.1, 1.3)
		end,
		beats = {
			{frame = "medium", actors = {"Sam", "Juno"}, angle = "eye_level"},
		},
	},

	-- 12: "Last one's it." and off they go
	[12] = {
		look = "golden",
		setup = function(K, S)
			stage(K, "Sam", "Juno")
			lamps(K, false)
			lineUp(K, -34)
			K.face("Juno", "smile", 0)
			K.face("Sam", "smile", 0)
		end,
		run = function(K, S)
			say(K, S, "Sam", 0.1, 0.95)
			S.at(0.9, function() race(K) end)
		end,
		beats = {
			{frame = "close", actor = "Sam", angle = "low", move = "push_in"},
		},
	},

	-- 13: Juno could do any voice (cupped mouth: teacher, mailman, Mom)
	[13] = {
		look = "golden",
		setup = function(K, S)
			stage(K, "Sam", "Juno")
			lamps(K, false)
			K.place("Sam", V(-52, 1, 22.5), V(-70, 1, 24))
			K.place("Juno", V(-52, 1, 28), V(-70, 1, 26))
			K.hold("Juno", "Apple")
			K.face("Juno", "smile", 0)
			K.face("Sam", "smile", 0)
		end,
		run = function(K, S)
			-- beats start at 0 / 1.51 / 2.28 / 3.15: she cups her mouth for each voice
			say(K, S, "Juno", 1.55, 0.75); gesture(K, S, "Juno", "point", 1.55, 0.6)
			say(K, S, "Juno", 2.3, 0.8);   gesture(K, S, "Juno", "point", 2.3, 0.7)
			say(K, S, "Juno", 3.2, 1.2);   gesture(K, S, "Juno", "point", 3.2, 1.1)
			face(K, S, "Sam", 3.2, "laugh", 0.25)
		end,
		beats = {
			-- "Juno could do any voice"
			{frame = "medium", actor = "Juno", angle = "eye_level"},
			-- "our teacher"
			{frame = "close", actor = "Juno", angle = "three_quarter"},
			-- "the mailman": Sam grinning at her
			{frame = "medium", actors = {"Sam", "Juno"}, angle = "three_quarter"},
			-- "my mom, perfectly"
			{frame = "close", actor = "Juno", angle = "low", move = "push_in"},
		},
	},

	-- 14: Sam on his steps: "I'd never had a friend over. So I told her, 'Come in anytime.'"
	[14] = {
		look = "golden",
		clock = 17.0,
		setup = function(K, S)
			stage(K, "Sam", "Juno")
			lamps(K, false)
			onSteps(K, true)
			K.face("Sam", "neutral", 0)
			K.face("Juno", "smile", 0)
		end,
		run = function(K, S)
			face(K, S, "Sam", 1.9, "smile", 0.3)
			say(K, S, "Sam", 1.94, 1.0)
		end,
		beats = {
			-- "I'd never had a friend over": the front door
			{frame = "insert", at = V(-29.6, 4.6, 8.6), from = V(-1, 0.05, -0.2), span = 6},
			-- "so I told her": the two of them, Sam on the steps over her shoulder
			{frame = "medium", actors = {"Sam", "Juno"}, angle = "ots"},
			-- "come in anytime"
			{frame = "close", actor = "Sam", angle = "eye_level", move = "push_in"},
		},
	},

	-- 15: she went really quiet. Then she smiled. "Anytime?"
	[15] = {
		look = "golden",
		clock = 17.0,
		setup = function(K, S)
			stage(K, "Sam", "Juno")
			lamps(K, false)
			onSteps(K, true)
			K.face("Sam", "smile", 0)
			K.face("Juno", "neutral", 0)
		end,
		run = function(K, S)
			face(K, S, "Juno", 0.35, "stare", 0.5)     -- "really quiet": neutral -> stare
			face(K, S, "Juno", 1.12, "smile", 0.3)     -- "then she smiled"
			say(K, S, "Juno", 1.9, 0.65)               -- "Anytime?"
		end,
		beats = {
			{frame = "close", actor = "Juno", angle = "eye_level"},
			{frame = "medium", actor = "Juno", angle = "low"},
			{frame = "medium", actors = {"Sam", "Juno"}, angle = "ots"},
		},
	},

	-- 16: Sam: "Anytime."
	[16] = {
		look = "golden",
		clock = 17.0,
		setup = function(K, S)
			stage(K, "Sam", "Juno")
			lamps(K, false)
			onSteps(K, true)
			K.face("Sam", "smile", 0)
			K.face("Juno", "smile", 0)
		end,
		run = function(K, S)
			say(K, S, "Sam", 0.12, 0.8)
		end,
		beats = {
			{frame = "close", actor = "Sam", angle = "eye_level", move = "push_in"},
		},
	},
}
