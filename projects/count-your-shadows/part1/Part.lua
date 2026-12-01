-- Count Your Shadows, Part 1 (script lines 1-9, 0-31.3 s)
local function V(x, y, z) return Vector3.new(x, y, z) end

-- clean slate for a shot: no old shadows, lamps off, only these actors on set
local function stage(K, ...)
	K.clearFX()
	K.lights(false, "Lamp")
	K.only(...)
end

-- K.walk may block, so always run it in its own thread
local function go(K, name, pos, speed)
	task.spawn(K.walk, name, pos, speed)
end

local st = {} -- per-shot objects shared between setup and run

-- Sam / Milo conversation spot (z = 2). Milo is west of Sam, so the sun is behind him.
local SAM_X, MILO_X, CZ = -51.2, -53.8, 2
local function conversation(K)
	K.place("Sam", V(SAM_X, 1, CZ), V(MILO_X, 1, CZ))
	K.place("Milo", V(MILO_X, 1, CZ), V(SAM_X, 1, CZ))
	K.face("Sam", "smile", 0)
	K.face("Milo", "smile", 0)
end

return {
	-- 1: establishing, high wide, sun behind the pines, descending to Sam
	[1] = {
		clock = 17.3,
		setup = function(K, S)
			stage(K, "Sam", "Mom", "NeighborMan")
			K.place("Sam", V(-52, 1, 0.5), V(-30, 1, 0.5))
			K.place("Mom", V(-50.5, 1, 11), V(-30, 1, 11))
			K.place("NeighborMan", V(-88, 1, -6), V(-30, 1, -6))
		end,
		run = function(K, S) end,
		cam = {
			{0, V(-32, 14, 0.5), V(-80, 3, 0.5), 50},
			{1, V(-36, 9, 0.5), V(-84, 2, 0.5), 46},
		},
	},

	-- 2: ground level, Sam's sun shadow toward camera, a second fake shadow fades in and out
	[2] = {
		clock = 17.35,
		setup = function(K, S)
			stage(K, "Sam")
			K.place("Sam", V(-52, 1, 0.5), V(-30, 1, 0.5))
			K.face("Sam", "neutral", 0)
			local sh = K.shadow("Sam", 0)
			local r = math.rad(22) -- narrow fan so both shadows stay inside the 9:16 crop
			sh:lie(V(math.cos(r), 0, math.sin(r)), 3.5)
			st.sh2 = sh
		end,
		run = function(K, S)
			local function fade(from, to, secs)
				local n = math.max(1, math.floor(secs / 0.05))
				for i = 1, n do
					st.sh2:opacity(from + (to - from) * i / n)
					task.wait(0.05)
				end
			end
			S.at(S.ev("two1"), function() task.spawn(fade, 0, 0.85, 0.4) end)
			S.at(S.dur - 1.0, function()
				task.spawn(function()
					fade(0.85, 0, 0.7)
					st.sh2:destroy()
				end)
			end)
		end,
		cam = {
			-- high on the shadow side, looking down the shadows to Sam (head at top, shadows run to frame bottom)
			{0, V(-40, 7.5, 1.6), V(-52, 1.8, 1.6), 52},
			{1, V(-41.5, 7.2, 1.6), V(-52, 2.0, 1.6), 50},
		},
	},

	-- 3: the whole street stops, everyone looks down. Wide lateral dolly, then tilt to the shadows
	[3] = {
		clock = 17.4,
		setup = function(K, S)
			stage(K, "Mom", "NeighborMan", "NeighborKid")
			K.place("Mom", V(-52, 1, -7.5), V(-52, 1, 30))
			K.place("NeighborKid", V(-50, 1, -3), V(-50, 1, 30))
			K.place("NeighborMan", V(-88, 1, -9), V(-88, 1, 30))
			for _, n in ipairs({"Mom", "NeighborKid", "NeighborMan"}) do K.face(n, "neutral", 0) end
		end,
		run = function(K, S)
			-- speed 4 / 3.5 so each walker covers (speed * time-to-stop) studs and halts as the stop event hits
			local t = S.ev("stop")
			local walkers = {
				{"Mom", -52, -7.5, 4},
				{"NeighborKid", -50, -3, 4},
				{"NeighborMan", -88, -9, 3.5},
			}
			for _, w in ipairs(walkers) do
				go(K, w[1], V(w[2], 1, w[3] + w[4] * t), w[4])
			end
			S.at(t, function()
				for _, w in ipairs(walkers) do
					K.anim(w[1], "idle", 0.2)
					K.turn(w[1], V(-30, 1, w[3] + w[4] * t)) -- face the camera side (east)
				end
			end)
			S.at(S.ev("look_down"), function()
				for _, w in ipairs(walkers) do K.face(w[1], "worried", 0.4) end
			end)
		end,
		cam = {
			{0,    V(-34, 8, -2),   V(-80, 2.5, -2),  46},
			{0.75, V(-34, 8, 3.2),  V(-80, 2.5, 3.2), 46},
			{1,    V(-34, 8, 3.6),  V(-50, 0.5, 3.6), 48},
		},
	},

	-- 4: medium two-shot, Milo has the sun behind him and no shadow, Sam has one
	[4] = {
		clock = 17.45,
		setup = function(K, S)
			stage(K, "Sam", "Milo")
			K.place("Sam", V(-51.5, 1, 0.8), V(-40, 1, 5))   -- 3/4 toward Milo, face still to camera
			K.place("Milo", V(-51.5, 1, 3.4), V(-40, 1, -1))
			K.face("Sam", "neutral", 0)
			K.face("Milo", "stare", 0)
		end,
		run = function(K, S)
			-- "I checked his": Sam glances at Milo's (empty) ground, Milo relaxes
			S.at(S.dur * 0.5, function()
				K.turn("Sam", V(-46, 1, 6))
				K.face("Sam", "suspicious", 0.3)
				K.face("Milo", "smile", 0.4)
			end)
		end,
		cam = { -- from the east: both faces, Sam's long shadow runs toward the lens, Milo's ground is empty
			{0, V(-38, 6, 2.1),   V(-51.5, 3.4, 2.1), 42},
			{1, V(-39.5, 5.8, 2.1), V(-51.5, 3.4, 2.1), 42},
		},
	},

	-- 5: Milo: "Just one?" Over Sam's shoulder, close on Milo's face
	[5] = {
		clock = 17.5,
		setup = function(K, S)
			stage(K, "Sam", "Milo")
			conversation(K)
		end,
		run = function(K, S)
			S.waitUntil(S.say0)
			K.talk("Milo", S.say1 - S.say0)
		end,
		cam = {
			{0, V(-48, 6.4, 4.3),   {actor = "Milo", off = V(0, 1.8, 0)}, 30},
			{1, V(-48.4, 6.4, 4.2), {actor = "Milo", off = V(0, 1.8, 0)}, 28},
		},
	},

	-- 6: Sam: "Just one." Over Milo's shoulder, close on Sam's face
	[6] = {
		clock = 17.5,
		setup = function(K, S)
			stage(K, "Sam", "Milo")
			conversation(K)
		end,
		run = function(K, S)
			S.waitUntil(S.say0)
			K.talk("Sam", S.say1 - S.say0)
		end,
		cam = {
			{0, V(-57, 6.4, 4.3),   {actor = "Sam", off = V(0, 1.8, 0)}, 30},
			{1, V(-56.6, 6.4, 4.2), {actor = "Sam", off = V(0, 1.8, 0)}, 28},
		},
	},

	-- 7: low wide backlit silhouette, sun right behind Milo, Sam's long shadow beside him
	[7] = {
		clock = 17.6,
		setup = function(K, S)
			stage(K, "Sam", "Milo")
			K.place("Milo", V(-52, 1, 0.4), V(-34, 1, 0.4))
			K.place("Sam", V(-52, 1, -2.2), V(-52, 1, 0.4))
			K.face("Milo", "neutral", 0)
			K.face("Sam", "neutral", 0)
		end,
		run = function(K, S) end,
		cam = {
			{0, V(-34, 1.9, -0.9), V(-52, 4.4, -0.9), 38},
			{1, V(-38, 1.9, -0.9), V(-52, 4.5, -0.9), 34},
		},
	},

	-- 8: Milo walks, his shadow lags a second behind. High-angle tracking camera
	[8] = {
		clock = 17.1, -- earlier sun: brighter sidewalk and a shorter shadow that stays in frame
		setup = function(K, S)
			stage(K, "Milo")
			K.place("Milo", V(-53, 1, 8), V(-53, 1, -30))
			K.face("Milo", "neutral", 0)
			st.ls = K.lateShadow("Milo", 1.0)
		end,
		run = function(K, S)
			-- 11 studs at 5 = 2.2 s, then he stops and the shadow keeps sliding for 1 s (lands on "late")
			go(K, "Milo", V(-53, 1, -3), 5)
			S.at(2.4, function() K.face("Milo", "stare", 0.3) end)
			S.at(S.dur - 0.05, function() st.ls:stop() end)
		end,
		cam = { -- in front of him (south), low 3/4: his face, empty ground at his feet, the shadow trailing behind
			{0, {actor = "Milo", off = V(4, 5.5, -10)}, {actor = "Milo", off = V(1.5, -1, 3)}, 50},
			{1, {actor = "Milo", off = V(4, 5.2, -9)},  {actor = "Milo", off = V(1.5, -1, 3)}, 50},
		},
	},

	-- 9: Sam walks right past the lit lamp, Milo swings out onto the lawn around its light. Static high view down the sidewalk
	[9] = {
		clock = 17.9, -- late enough for the lamp pool to read
		setup = function(K, S)
			stage(K, "Sam", "Milo")
			K.lights(true, "Lamp")
			K.place("Sam", V(-53, 1, -6.5), V(-53, 1, -30))
			K.place("Milo", V(-50, 1, -6.5), V(-50, 1, -30))
			K.face("Sam", "neutral", 0)
			K.face("Milo", "neutral", 0)
		end,
		run = function(K, S)
			go(K, "Sam", V(-53, 1, -22), 5) -- beside the post at (-55, -14), through the pool
			-- Milo: out onto the lawn (x -45.5) round the light and back, 18.8 studs at 6.1 in about 3.07 s
			local sp = 6.1
			local legs = {
				{0,    V(-45.5, 1, -11)},
				{1.05, V(-45.5, 1, -17)},
				{2.03, V(-50, 1, -21.5)},
			}
			for _, l in ipairs(legs) do
				S.at(l[1], function() go(K, "Milo", l[2], sp) end)
			end
			S.at(1.2, function() K.face("Milo", "worried", 0.3) end)
		end,
		cam = { -- behind them (north), high: sees the pool on the ground and Milo's detour; clear of the tree at (-44, -26)
			{0, V(-51, 12, 4), V(-51, 1, -15), 50},
			{1, V(-51, 11, 2), V(-51, 1, -16), 50},
		},
	},
}
