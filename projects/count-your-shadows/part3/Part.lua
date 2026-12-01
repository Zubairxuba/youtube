-- Part 3 (lines 18-29): the twist and the ending. See ../BRIEF.md for the K/S API.
local G = 1.0 -- assumed ground height; K.place snaps feet, so this only seeds positions
local function V(x, z) return Vector3.new(x, G, z) end

-- run `fn` at shot-relative time t in its own thread (safe even if K calls yield)
local function go(S, t, fn)
	task.spawn(function() S.waitUntil(t); fn() end)
end

local function fade(sh, from, to, secs)
	local t0 = os.clock()
	while true do
		local a = math.clamp((os.clock() - t0) / secs, 0, 1)
		sh:opacity(from + (to - from) * a)
		if a >= 1 then break end
		task.wait(0.03)
	end
end

-- Sam's two long fake shadows: A along the sun, B ~50 deg away (toward -Z)
local function twoShadows(K, opA, opB)
	local dir = K.shadowDir()
	local shA = K.shadow("Sam", opA); shA:lie(dir)
	local dirB = CFrame.Angles(0, math.rad(50), 0):VectorToWorldSpace(dir)
	local shB = K.shadow("Sam", opB); shB:lie(dirB, K.shadowRatio() * 0.85)
	return shA, shB
end

-- Milo placed, turned into a standing black figure, real Milo parked offstage
local function blackMilo(K, pos, lookAt, opacity)
	K.place("Milo", pos, lookAt)
	local sh = K.shadow("Milo", 0.9)
	sh:rise(0.01)
	K.offstage("Milo")
	sh:opacity(opacity)
	return sh
end

-- shared stage for lines 18-23 (lawn at Sam's front path)
local SAM = V(-46.8, 4)
local MILO = V(-46, 7.4)

local st = {} -- per-shot handles, rebuilt in every setup

return {
	-- 18: Milo close-up "Don't look down."
	[18] = {
		clock = 17.85,
		setup = function(K, S)
			K.clearFX()
			K.only("Sam", "Milo")
			K.place("Sam", SAM, MILO)
			K.place("Milo", MILO, SAM)
			K.castShadow("Sam", true)
			K.face("Sam", "worried", 0)
			K.face("Milo", "scared", 0)
		end,
		run = function(K, S)
			go(S, S.say0, function() K.talk("Milo", S.say1 - S.say0) end)
			go(S, S.say1, function() K.face("Milo", "worried", 0.3) end)
		end,
		cam = {
			{0, {actor = "Milo", off = Vector3.new(2.4, 1.7, -6.2)}, {actor = "Milo", off = Vector3.new(0, 1.2, 0)}, 34},
			{1, {actor = "Milo", off = Vector3.new(2.0, 1.7, -5.2)}, {actor = "Milo", off = Vector3.new(0, 1.2, 0)}, 31},
		},
		shake = 0.004,
	},

	-- 19: Sam's face, then tilt down to his feet
	[19] = {
		clock = 17.85,
		setup = function(K, S)
			K.clearFX()
			K.only("Sam")
			K.place("Sam", SAM, MILO)
			K.castShadow("Sam", true)
			K.face("Sam", "worried", 0)
		end,
		run = function(K, S)
			go(S, S.say1, function() K.face("Sam", "scared", 0.4) end)
		end,
		cam = {
			{0, {actor = "Sam", off = Vector3.new(0.8, 1.5, 4.0)}, {actor = "Sam", off = Vector3.new(0, 1.5, 0)}, 28},
			{0.6, {actor = "Sam", off = Vector3.new(0.8, 1.5, 4.0)}, {actor = "Sam", off = Vector3.new(0, 1.5, 0)}, 28},
			{1, {actor = "Sam", off = Vector3.new(0.8, 2.2, 4.2)}, {actor = "Sam", off = Vector3.new(0, -2.8, 0)}, 34},
		},
		shake = 0.003,
	},

	-- 20: the reveal. Backlit, from the shadow side: two shadows fan out from Sam's feet toward the lens, Milo's ground is empty
	[20] = {
		clock = 17.85,
		setup = function(K, S)
			K.clearFX()
			K.only("Sam", "Milo")
			-- on the sidewalk, both facing east (down at the shadows), away from the porch roof
			K.place("Sam", V(-52, 4), V(-30, 4))
			K.place("Milo", V(-52, 6.8), V(-30, 6.8))
			K.castShadow("Sam", false)
			K.face("Sam", "scared", 0)
			K.face("Milo", "sad", 0)
			local dir = K.shadowDir()
			st.a = K.shadow("Sam", 0.85); st.a:lie(dir, 3)
			-- 18 deg toward -Z: a narrow V that stays inside the 9:16 crop, away from Milo's side
			local dirB = CFrame.Angles(0, math.rad(18), 0):VectorToWorldSpace(dir)
			st.b = K.shadow("Sam", 0); st.b:lie(dirB, 3)
		end,
		run = function(K, S)
			go(S, S.ev("two_shadows"), function() fade(st.b, 0, 0.85, 0.4) end)
			go(S, S.ev("none") - 0.2, function() K.face("Milo", "worried", 0.3) end)
		end,
		cam = {
			{0, Vector3.new(-38.5, 8.5, 4.7), Vector3.new(-50, 3.0, 4.7), 50},
			{1, Vector3.new(-40, 8.0, 5.0), Vector3.new(-50, 3.0, 5.0), 48},
		},
		shake = 0.002,
	},

	-- 21: "Every sunset, I stood on it..." Milo from slightly below, Sam's shoulder in front
	[21] = {
		clock = 17.85,
		setup = function(K, S)
			K.clearFX()
			K.only("Sam", "Milo")
			K.place("Sam", SAM, MILO)
			K.place("Milo", MILO, SAM)
			K.castShadow("Sam", false)
			K.face("Sam", "worried", 0)
			K.face("Milo", "sad", 0.2)
			st.a, st.b = twoShadows(K, 0.8, 0.8)
		end,
		run = function(K, S)
			go(S, S.say0, function() K.talk("Milo", S.say1 - S.say0) end)
		end,
		cam = {
			{0, {actor = "Sam", off = Vector3.new(2.3, 1.9, -3.6)}, {actor = "Milo", off = Vector3.new(0, 1.4, 0)}, 38},
			{1, {actor = "Sam", off = Vector3.new(2.1, 1.9, -3.2)}, {actor = "Milo", off = Vector3.new(0, 1.4, 0)}, 34},
		},
		shake = 0.003,
	},

	-- 22: "I was someone's second shadow once..." Milo crying
	[22] = {
		clock = 17.85,
		setup = function(K, S)
			K.clearFX()
			K.only("Milo")
			K.place("Milo", MILO, SAM)
			K.face("Milo", "cry", 0.2)
		end,
		run = function(K, S)
			go(S, S.say0, function() K.talk("Milo", S.say1 - S.say0) end)
		end,
		cam = {
			{0, {actor = "Milo", off = Vector3.new(-1.8, 1.7, -6.8)}, {actor = "Milo", off = Vector3.new(0, 1.2, 0)}, 34},
			{1, {actor = "Milo", off = Vector3.new(-1.5, 1.7, -6.0)}, {actor = "Milo", off = Vector3.new(0, 1.2, 0)}, 32},
		},
		shake = 0.004,
	},

	-- 23: "But I'm not taking you." gentle smile, slight push
	[23] = {
		clock = 17.85,
		setup = function(K, S)
			K.clearFX()
			K.only("Milo")
			K.place("Milo", MILO, SAM)
			K.face("Milo", "smile", 0.4)
		end,
		run = function(K, S)
			go(S, S.say0, function() K.talk("Milo", S.say1 - S.say0) end)
		end,
		cam = {
			{0, {actor = "Milo", off = Vector3.new(1.2, 1.6, -6.5)}, {actor = "Milo", off = Vector3.new(0, 1.2, 0)}, 34},
			{1, {actor = "Milo", off = Vector3.new(0.9, 1.6, -5.4)}, {actor = "Milo", off = Vector3.new(0, 1.2, 0)}, 31},
		},
		shake = 0.003,
	},

	-- 24: backlit row Sam | his second shadow | Milo. The flat shadow peels up into a black figure between them
	[24] = {
		clock = 17.85,
		setup = function(K, S)
			K.clearFX()
			K.only("Sam", "Milo")
			-- cast the second shadow from a temporary Sam spot so the figure stands between Sam and Milo
			st.P = V(-50, 4.5)
			K.place("Sam", st.P, V(-30, 4.5))
			st.b = K.shadow("Sam", 0.85)
			st.b:lie(K.shadowDir(), 1.6) -- lies toward the lens
			K.place("Sam", V(-50, 2.3), V(-30, 2.3))
			K.place("Milo", V(-50, 6.7), V(-30, 6.7))
			K.castShadow("Sam", true) -- Sam keeps his normal one
			K.face("Sam", "scared", 0)
			K.face("Milo", "smile", 0.3)
		end,
		run = function(K, S)
			go(S, 0.05, function() st.b:rise(1.1) end)
			go(S, S.ev("hand_out") - 0.25, function() K.turn("Milo", st.P) end)
			go(S, S.ev("hand_out"), function() K.anim("Milo", "point", 0.2) end)
		end,
		cam = { -- from the east, 12-13 studs: all three side by side against the sunset
			{0, Vector3.new(-37.5, 5.2, 4.5), Vector3.new(-50, 2.8, 4.5), 46},
			{1, Vector3.new(-39, 5.0, 4.5), Vector3.new(-50, 2.9, 4.5), 44},
		},
		shake = 0.002,
	},

	-- 25: from behind Sam, Milo and the black figure walk south into the mist
	[25] = {
		clock = 17.85,
		setup = function(K, S)
			K.clearFX()
			K.only("Sam", "Milo")
			local south = V(-52, -60)
			st.F0 = V(-52.4, 0.5)
			K.place("Sam", st.F0, south) -- temporary spot, to cast the figure from
			st.fig = K.shadow("Sam", 0.9)
			st.fig:rise(0.01)
			K.place("Sam", V(-50.7, 6.7), south)
			K.place("Milo", V(-50.6, 0.5), south)
			K.castShadow("Sam", true)
			K.face("Sam", "sad", 0)
			K.face("Milo", "neutral", 0.2)
		end,
		run = function(K, S)
			K.walk("Milo", V(-50.6, -118), 4)
			st.fig:glide(V(-52.4, 0.5 - 4 * S.dur), S.dur)
		end,
		cam = {
			{0, {actor = "Sam", off = Vector3.new(3.2, 3.2, 4.5)}, {actor = "Milo", off = Vector3.new(-0.9, 0.4, 0)}, 44},
			{1, {actor = "Sam", off = Vector3.new(3.2, 3.4, 4.5)}, {actor = "Milo", off = Vector3.new(-0.9, 0.4, 0)}, 36},
		},
		shake = 0.002,
	},

	-- 26: dusk, Sam alone with one shadow, lamps on, slow pull back
	[26] = {
		clock = 18.03,
		setup = function(K, S)
			K.clearFX()
			K.only("Sam")
			K.place("Sam", V(-50.5, 4), V(-50.5, -40))
			K.castShadow("Sam", true)
			K.lights(true)
			K.face("Sam", "sad", 0)
		end,
		run = function(K, S) end,
		cam = {
			{0, {actor = "Sam", off = Vector3.new(2.4, 1.2, -3.9)}, {actor = "Sam", off = Vector3.new(0, 0.4, 0)}, 36},
			{1, {actor = "Sam", off = Vector3.new(9, 3.6, -12.5)}, {actor = "Sam", off = Vector3.new(0, 0.6, 0)}, 44},
		},
		shake = 0.002,
	},

	-- 27: a new evening, the whole street looks down (high wide, down the street)
	[27] = {
		clock = 17.5,
		setup = function(K, S)
			K.clearFX()
			K.lights(false)
			K.only("Sam", "Mom", "NeighborMan", "NeighborKid")
			local spots = {
				Sam = V(-50, 12), Mom = V(-47, 3),
				NeighborMan = V(-53.5, -5), NeighborKid = V(-49, -13),
			}
			for name, p in pairs(spots) do
				K.place(name, p, V(-30, p.Z)) -- face east, toward their shadows
				K.castShadow(name, true)
				K.face(name, "worried", 0)
			end
		end,
		run = function(K, S) end,
		cam = {
			{0, Vector3.new(-50.5, 14, 26), Vector3.new(-50.5, 1, -2), 55},
			{1, Vector3.new(-50.5, 11.5, 22.5), Vector3.new(-50.5, 1, -2), 55},
		},
		shake = 0.002,
	},

	-- 28: Sam from the front, a black Milo-shaped figure fades in over his shoulder (frame left), against the red sky
	[28] = {
		clock = 17.5,
		setup = function(K, S)
			K.clearFX()
			K.lights(false)
			K.only("Sam", "Milo")
			K.place("Sam", V(-50, 4), V(-50, -40))
			K.castShadow("Sam", true)
			K.face("Sam", "worried", 0)
			st.fig = blackMilo(K, V(-48.4, 6.6), V(-50, 4), 0.15)
		end,
		run = function(K, S)
			fade(st.fig, 0.15, 0.9, S.dur * 0.55) -- fully there for the last ~1 s
		end,
		cam = { -- slightly low so both heads sit against the sky; centred between Sam's head and the figure's
			{0, {actor = "Sam", off = Vector3.new(-0.2, 1.1, -7)}, {actor = "Sam", off = Vector3.new(0.75, 1.8, 0.8)}, 46},
			{1, {actor = "Sam", off = Vector3.new(0, 1.1, -6.2)}, {actor = "Sam", off = Vector3.new(0.75, 1.8, 0.8)}, 44},
		},
		shake = 0.003,
	},

	-- 29: the figure's head right at Sam's ear, both heads in frame (hard cut)
	[29] = {
		clock = 17.5,
		setup = function(K, S)
			K.clearFX()
			K.lights(false)
			K.only("Sam", "Milo")
			K.place("Sam", V(-50, 4), V(-50, -40)) -- Sam faces the camera
			K.castShadow("Sam", true)
			K.face("Sam", "scared", 0)
			-- just behind and beside him (frame left), turned to his ear
			st.fig = blackMilo(K, V(-48.5, 5.1), V(-50, 4), 0.9)
		end,
		run = function(K, S) end,
		cam = {
			{0, {actor = "Sam", off = Vector3.new(0.2, 1.5, -8.2)}, {actor = "Sam", off = Vector3.new(0.75, 1.6, 0.5)}, 40},
			{1, {actor = "Sam", off = Vector3.new(0.3, 1.5, -7.4)}, {actor = "Sam", off = Vector3.new(0.75, 1.6, 0.5)}, 37},
		},
		shake = 0.006,
	},
}
