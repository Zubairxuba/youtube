-- Never Wave Back, Part 1 (script lines 1-19: the rule, the wavers, Leo, school, Mrs. Pell, June). Bright daylight.
local function V(x, y, z) return Vector3.new(x, y, z) end

local NEAR, FAR = -52, -88 -- near sidewalk x (Sam's side), far sidewalk x (the wavers)
-- action times below are beat starts relative to the line start, copied from Timeline.lua T.beats

------------------------------------------------------------------ helpers
local function fx() return workspace:FindFirstChild("FX") or workspace end

local function groundY(x, z, startY)
	local skip = {workspace.Cast}
	if workspace:FindFirstChild("FX") then table.insert(skip, workspace.FX) end
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = skip
	local hit = workspace:Raycast(V(x, startY or 30, z), V(0, -90, 0), rp)
	return hit and hit.Position.Y or 1
end

-- head tilt (rad, + = look down) through the neck joint's C0; stage() resets it to 0
local function headTilt(K, name, rad)
	pcall(function()
		local n = K.actor(name):FindFirstChild("Neck", true)
		if not (n and n:IsA("Motor6D")) then return end
		local c0 = n:GetAttribute("C0orig")
		if not c0 then c0 = n.C0; n:SetAttribute("C0orig", c0) end
		n.C0 = c0 * CFrame.Angles(-rad, 0, 0)
	end)
end

-- Biscuit the dog is a static model: remember his home so every line can put him back
local dogHome
local function dogTo(pos, lookAt)
	local b = workspace.Set:FindFirstChild("Biscuit")
	if not b then return end
	dogHome = dogHome or b:GetPivot()
	local p = dogHome.Position
	b:PivotTo(CFrame.lookAt(V(pos.X, p.Y, pos.Z), V(lookAt.X, p.Y, lookAt.Z)))
end

-- clean slate: no old props, only these actors on set, all idle / neutral / head level, dog at home
local function stage(K, ...)
	K.clearFX()
	K.only(...)
	local b = workspace.Set:FindFirstChild("Biscuit")
	if b and dogHome then b:PivotTo(dogHome) end
	for _, n in ipairs({...}) do
		K.anim(n, "idle", 0.1); K.face(n, "neutral", 0); headTilt(K, n, 0)
	end
end

-- event time relative to the line, with a fallback if Timeline has no such event
local function ev(S, id, fallback)
	local ok, t = pcall(S.ev, id)
	return (ok and type(t) == "number") and t or fallback
end

-- mouth flap for a fraction a..b of the spoken part of the line
local function talk(K, S, name, a, b)
	local L = S.say1 - S.say0
	S.at(S.say0 + L * a, function() K.talk(name, L * (b - a)) end)
end

local function go(K, name, pos, speed) task.spawn(K.walk, name, pos, speed) end

-- one-shot gesture that freezes on its pose after `hold` s; the next K.anim(..., "idle") releases it
local function gesture(K, name, which, hold)
	local t = K.anim(name, which, 0.2)
	t:AdjustSpeed(1)
	task.delay(hold or 0.7, function() if t.IsPlaying then t:AdjustSpeed(0) end end)
end

local function pin(m)
	if not m then return m end
	for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true; d.CanCollide = false end end
	if m:IsA("BasePart") then m.Anchored = true; m.CanCollide = false end
	return m
end

-- a smiling waver on the far sidewalk, facing the near side
local function waver(K, name, z, speed, x)
	K.place(name, V(x or FAR, 1, z), V(NEAR, 1, z))
	K.face(name, "smile", 0)
	K.wave(name, speed or 1)
end

-- a kid on the near sidewalk looking across the street
local function nearKid(K, name, z, face)
	K.place(name, V(NEAR, 1, z), V(FAR, 1, z))
	K.face(name, face or "neutral", 0)
end

------------------------------------------------------------------ the part
local FY = groundY(162, -220, 6) -- classroom floor height
local LINE3 = {Kid1 = {NEAR - 2, 28}, Kid2 = {NEAR + 2, 28}, NeighborKid = {NEAR, 31.8}}   -- clear of Tree2's low canopy (z 24-57)
local CLASS = {"Kid1", "Kid2", "Kid3", "Sam", "Kid4", "Kid5", "Kid6"} -- line 9, Sam is 4th (z -220.4)

-- HOOK pre-place (server, at load): the client plans beat 1.1 during the black pre-roll, long before line 1's
-- setup runs, and the 0.6 s re-plan window has expired by t = 0. Parking Leo on his hook spot, facing the
-- camera side, makes that early plan the right one; setup then re-places him on the same spot (no jump).
if game:GetService("RunService"):IsServer() then
	local cast = workspace:FindFirstChild("Cast")
	local leo = cast and cast:FindFirstChild("Leo")
	local root = leo and leo:FindFirstChild("HumanoidRootPart")
	local hum = leo and leo:FindFirstChildOfClass("Humanoid")
	if root and hum then
		local y = groundY(FAR, 0) + hum.HipHeight + root.Size.Y / 2
		leo:PivotTo(CFrame.lookAt(V(FAR, y, 0), V(NEAR, y, 0)))
	end
end

return {
	-- 1 HOOK: Leo waves slowly straight at the lens, then the row of wavers, then Sam
	[1] = {
		look = "day",
		setup = function(K, S)
			stage(K, "Leo", "Sam", "Kid1", "Kid2", "Kid5", "Kid6")
			waver(K, "Leo", 0, 0.8)
			waver(K, "Kid5", -9, 1.1); waver(K, "Kid1", -4.5, 1.0)
			waver(K, "Kid2", 4.5, 1.2); waver(K, "Kid6", 9, 1.0)
			nearKid(K, "Sam", 0, "neutral")
		end,
		run = function(K, S)
			S.at(1.0, function() K.face("Sam", "worried", 0.4) end)
			S.at(2.85, function() K.face("Sam", "scared", 0.3) end)
		end,
		beats = {
			-- HOOK: Leo faces east (the camera side), slow wave, smile, straight into the lens
			{frame = "close", actor = "Leo", angle = 0, push = 0.1},
			-- "if a stranger waves at you from across the street": the row of wavers, seen diagonally
			{frame = "wide", actor = "Leo", angle = 30},
			-- "never wave back"
			{frame = "close", actor = "Sam", angle = -20},
		},
	},

	-- 2: Kid3 waves back on the near sidewalk; next beat he is the one across the street, waving
	[2] = {
		look = "day",
		setup = function(K, S)
			stage(K, "Kid3", "Okafor")
			waver(K, "Okafor", 20, 1.2)
			nearKid(K, "Kid3", 20, "neutral")
		end,
		run = function(K, S)
			S.at(math.max(0, math.min(ev(S, "wave_back", 0.8), 0.7)), function() K.face("Kid3", "smile", 0.2); K.wave("Kid3", 1.3) end)
			S.at(1.02, function() -- by morning: across the street (just before the beat-2 cut at 1.12)
				K.place("Kid3", V(FAR, 1, 23), V(NEAR, 1, 23))
				K.face("Kid3", "smile", 0); K.wave("Kid3", 1.6)
			end)
		end,
		beats = {
			{frame = "medium", actor = "Kid3", angle = 20},
			{frame = "wide", actor = "Kid3", dist = 1.4},
			{frame = "close", actor = "Kid3", angle = 0},
		},
	},

	-- 3: hands in pockets, a group walks south on the near sidewalk
	[3] = {
		look = "day",
		setup = function(K, S)
			stage(K, "Kid1", "Kid2", "NeighborKid")
			-- two side by side + one just behind: three abreast (3.8 apart) doesn't fit the 8-stud sidewalk (pushed one over the fence)
			for n, xz in pairs(LINE3) do
				K.place(n, V(xz[1], 1, xz[2]), V(xz[1], 1, 0))
				K.face(n, "neutral", 0)
			end
		end,
		run = function(K, S)
			for n, xz in pairs(LINE3) do go(K, n, V(xz[1], 1, xz[2] - 30), 4.5) end
		end,
		beats = {
			{frame = "full", actors = {"Kid1", "Kid2", "NeighborKid"}, dist = 1.2},
			{frame = "medium", actor = "Kid2", angle = 20},
		},
	},

	-- 4: even in July, even holding an ice cream
	[4] = {
		look = "day",
		setup = function(K, S)
			stage(K, "Kid4")
			K.place("Kid4", V(NEAR, 1, 20), V(FAR, 1, 20))
			K.face("Kid4", "worried", 0)
			pin(K.prop("IceCream", K.actor("Kid4"):GetPivot() * CFrame.new(1, -0.2, -0.4)))
		end,
		beats = {
			{frame = "close", actor = "Kid4", angle = 20},
			{frame = "insert", at = {actor = "Kid4", off = V(-0.4, -0.2, -1)}, from = V(-1, 0.2, 0.3), span = 1.8},
		},
	},

	-- 5: since 1958, forty-four. The sign at the bus stop, then the row of wavers
	[5] = {
		look = "day",
		setup = function(K, S)
			stage(K, "Kid5", "Kid6", "Ava", "Milo", "Okafor")
			local names = {"Kid5", "Kid6", "Ava", "Milo", "Okafor"}
			for i, n in ipairs(names) do waver(K, n, -9 + (i - 1) * 4.5, 1.2) end
			local pos = V(-82, 3.4, -14)
			K.sign("SINCE 1958\nWAVERS: 44", CFrame.lookAt(pos, pos + V(1, 0, 0)), V(5, 2.4, 0.3), {bg = Color3.fromRGB(250, 205, 35)})
			local post = Instance.new("Part")
			post.Anchored = true; post.CanCollide = false; post.Size = V(0.4, 4.6, 0.4)
			post.CFrame = CFrame.new(V(pos.X - 0.35, 2.3, pos.Z)); post.Color = Color3.fromRGB(60, 45, 35); post.Material = Enum.Material.Wood
			post.Parent = fx()
		end,
		beats = {
			{frame = "insert", at = V(-82, 3.4, -14), from = V(1, 0, 0.15), span = 3},
			{frame = "wide", actor = "Ava", dist = 1.6},
		},
	},

	-- 6: corners, porches, smiling, in broad daylight
	[6] = {
		look = "day",
		setup = function(K, S)
			stage(K, "Kid6", "Milo", "Kid5", "Okafor")
			waver(K, "Kid6", -44, 1.0)  -- the corner by the crosswalk
			waver(K, "Milo", 20, 1.1)  -- z 30 put him under House4's porch corner
			waver(K, "Kid5", 12, 0.9)
			waver(K, "Okafor", 60, 1.0)
		end,
		beats = {
			{frame = "medium", actor = "Kid6", angle = 20},
			{frame = "medium", actor = "Milo", angle = -20},
			{frame = "close", actor = "Kid5", angle = 0},
			{frame = "wide", actor = "Okafor", height = -1, dist = 1.2}, -- "low" + dist put the lens under the ground (blocked)
		},
	},

	-- 7: Leo is number forty-four
	[7] = {
		look = "day",
		setup = function(K, S)
			stage(K, "Leo", "Sam")
			waver(K, "Leo", 0, 1.0)
			nearKid(K, "Sam", 0, "worried")
		end,
		beats = { -- one beat in the timeline
			{frame = "close", actor = "Leo", angle = 0},
		},
	},

	-- 8: waving at me for three years
	[8] = {
		look = "day",
		setup = function(K, S)
			stage(K, "Leo", "Kid1", "Kid2", "Sam")
			waver(K, "Leo", 0, 1.1); waver(K, "Kid1", -6, 1.2); waver(K, "Kid2", 6, 1.0)
			K.place("Sam", V(NEAR, 1, 0), V(NEAR, 1, -40)) -- looks away, down the street
			K.face("Sam", "sad", 0)
		end,
		beats = {
			{frame = "full", actor = "Leo", dist = 1.6},
		},
	},

	-- 9: the classroom, hands in pockets, eyes on your shoes
	[9] = {
		look = "day",
		setup = function(K, S)
			stage(K, table.unpack(CLASS))
			for i, n in ipairs(CLASS) do
				local z = -227 + (i - 1) * 2.2
				K.place(n, V(162, -14, z), V(140, -14, z)) -- y = -14 so the ray starts under the roof
				K.face(n, "worried", 0); headTilt(K, n, 0.5)
			end
		end,
		run = function(K, S)
			-- module-level list: S.names was nil whenever setup failed early (Part1:260)
			S.at(S.dur - 0.03, function() for _, n in ipairs(CLASS) do headTilt(K, n, 0) end end)
		end,
		beats = {
			{frame = "wide", actor = "Sam", dist = 1.8},
			{frame = "medium", actor = "Sam", angle = 20},
			{frame = "insert", at = {actor = "Sam", off = V(-0.3, -2.6, 0)}, from = V(-1, 1.2, 0), span = 1.6}, -- from above: the neighbours' legs hid the shoes,
		},
	},

	-- 10: Mrs. Pell, the ruler, smack
	[10] = {
		look = "day",
		setup = function(K, S)
			stage(K, "Pell", "Kid2")
			K.place("Pell", V(-56, 1, -40), V(-56, 1, -22))   -- z -40: the lamp at -44 stays behind her
			K.face("Pell", "suspicious", 0)
			-- beside her, both facing north (the camera side); face-to-face blocked every front camera
			K.place("Kid2", V(-53, 1, -40), V(-53, 1, -22))
			K.face("Kid2", "worried", 0)
			local cf = K.actor("Pell"):GetPivot()
			pin(K.prop("Ruler", cf * CFrame.new(1, 0.2, -0.5)))
			pin(K.prop("StopSign", cf * CFrame.new(-1.3, 0.8, -0.6)))
		end,
		run = function(K, S)
			S.at(ev(S, "smack", S.dur - 0.6), function()
				gesture(K, "Pell", "point", 0.5)
				K.face("Kid2", "scared", 0.1)
			end)
		end,
		beats = {
			{frame = "medium", actor = "Pell", angle = -20},
			{frame = "insert", at = {actor = "Pell", off = V(-1, 0.1, 0.5)}, from = V(0, 0.15, 1), span = 1.8},
			{frame = "close", actor = "Pell", angle = -15},
			{frame = "close", actor = "Kid2", angle = 20, shake = 0.3},
		},
	},

	-- 11: everybody hates Mrs. Pell (Pell's point of view: the kids glare at the lens)
	[11] = {
		look = "day",
		setup = function(K, S)
			stage(K, "Kid1", "Kid2", "Pell")
			K.place("Pell", V(-56, 1, -40), V(-52, 1, -22))
			K.place("Kid1", V(-53, 1, -22), V(-56, 1, -40)); K.face("Kid1", "suspicious", 0.1)
			K.place("Kid2", V(-51, 1, -22), V(-56, 1, -40)); K.face("Kid2", "suspicious", 0.1)
		end,
		beats = {
			{frame = "medium", actors = {"Kid1", "Kid2"}, dist = 1.4},
		},
	},

	-- 12: June moved in next door
	[12] = {
		look = "day",
		setup = function(K, S)
			stage(K, "June")
			K.place("June", V(NEAR, 1, 90), V(FAR, 1, 90))
			K.face("June", "smile", 0)
			K.wave("June", 1)
		end,
		beats = {
			{frame = "full", actor = "June", angle = 15},
		},
	},

	-- 13: she waved at everybody: the mailman, the dog, me
	[13] = {
		look = "day",
		setup = function(K, S)
			stage(K, "June", "Hale", "Sam")
			K.place("June", V(NEAR, 1, 90), V(NEAR, 1, 82))
			K.place("Hale", V(NEAR, 1, 82), V(NEAR, 1, 90)); K.face("Hale", "smile", 0)
			K.place("Sam", V(NEAR, 1, 104), V(NEAR, 1, 90)); K.face("Sam", "worried", 0)   -- 14 studs: behind the close-up lens, not in it
			dogTo(V(NEAR + 3, 1, 88), V(NEAR, 1, 90))
			K.face("June", "smile", 0); K.wave("June", 1.3)
		end,
		run = function(K, S)
			-- turn BEFORE each cut (beats at 1.17 and 1.89): the camera picks its side from her facing at the cut
			S.at(0.97, function() K.turn("June", V(NEAR + 3, 1, 88)) end)
			S.at(1.69, function() K.turn("June", V(NEAR, 1, 104)) end)
		end,
		beats = {
			{frame = "close", actor = "June", angle = 25},
			{frame = "medium", actor = "June", angle = 20}, -- the dog: camera stays over the sidewalk, not the yards
			{frame = "close", actor = "June", angle = 10}, -- "me": she waves into Sam's lens
		},
	},

	-- 14: I grabbed her wrist so hard she cried
	[14] = {
		look = "day",
		setup = function(K, S)
			stage(K, "Sam", "June")
			K.place("Sam", V(NEAR, 1, 58.5), V(FAR, 1, 58.5)); K.face("Sam", "scared", 0)
			K.place("June", V(NEAR, 1, 61), V(FAR, 1, 61)); K.face("June", "smile", 0)
			K.wave("June", 1)
		end,
		run = function(K, S)
			S.at(ev(S, "grab", 1.0), function()
				K.anim("June", "idle", 0.1); K.face("June", "cry", 0.4)
				gesture(K, "Sam", "point", 0.8)
			end)
		end,
		beats = {
			{frame = "medium", actors = {"Sam", "June"}},
		},
	},

	-- 15: "Hands in pockets," I said. "Always."
	[15] = {
		look = "day",
		setup = function(K, S)
			stage(K, "Sam", "June")
			-- side by side facing the street (the camera side), turned a little toward each other:
			-- face to face on the sidewalk, each one blocked the other's front camera (backs of heads on take 2)
			K.place("Sam", V(NEAR, 1, 51.5), V(FAR, 1, 47)); K.face("Sam", "suspicious", 0.1)
			K.place("June", V(NEAR, 1, 48.5), V(FAR, 1, 53)); K.face("June", "sad", 0.1)
		end,
		run = function(K, S)
			talk(K, S, "Sam", 0, 0.45); talk(K, S, "Sam", 0.65, 1)
		end,
		beats = {
			{frame = "close", actor = "Sam", angle = -25},  -- camera on June's side
			{frame = "medium", actor = "June", angle = 25}, -- camera on Sam's side (line 16 opens on her close)
		},
	},

	-- 16: "Pockets," she said. And she meant it.
	[16] = {
		look = "day",
		setup = function(K, S)
			stage(K, "June", "Sam")
			K.place("June", V(NEAR, 1, 48.5), V(FAR, 1, 53)); K.face("June", "sad", 0)
			K.place("Sam", V(NEAR, 1, 51.5), V(FAR, 1, 47)); K.face("Sam", "neutral", 0)
		end,
		run = function(K, S)
			talk(K, S, "June", 0, 0.3)
			S.at(1.07, function() K.face("June", "smile", 0.4) end) -- beat 2 starts at 1.17
		end,
		beats = {
			{frame = "close", actor = "June", angle = 25},
			{frame = "medium", actors = {"June", "Sam"}, side = V(-1, 0, 0)},
		},
	},

	-- 17: after that, we walked home together every afternoon
	[17] = {
		look = "day",
		setup = function(K, S)
			stage(K, "Sam", "June")
			K.place("Sam", V(NEAR - 1.5, 1, 70), V(NEAR - 1.5, 1, 0)); K.face("Sam", "smile", 0)
			K.place("June", V(NEAR + 1.5, 1, 70), V(NEAR + 1.5, 1, 0)); K.face("June", "smile", 0)
		end,
		run = function(K, S)
			go(K, "Sam", V(NEAR - 1.5, 1, 20), 4.5); go(K, "June", V(NEAR + 1.5, 1, 20), 4.5)
		end,
		beats = {
			{frame = "full", actors = {"Sam", "June"}, dist = 1.3},
		},
	},

	-- 18: "Pockets?"
	[18] = {
		look = "day",
		setup = function(K, S)
			stage(K, "June", "Sam")
			-- side by side facing the street, turned a little toward each other (see line 15)
			K.place("June", V(NEAR, 1, 24), V(FAR, 1, 28.5)); K.face("June", "smile", 0)
			K.place("Sam", V(NEAR, 1, 27), V(FAR, 1, 22.5)); K.face("Sam", "smile", 0)
		end,
		run = function(K, S) talk(K, S, "June", 0, 1) end,
		beats = {
			{frame = "close", actor = "June", angle = 25},
		},
	},

	-- 19: "Pockets."
	[19] = {
		look = "day",
		setup = function(K, S)
			stage(K, "June", "Sam")
			K.place("June", V(NEAR, 1, 24), V(FAR, 1, 28.5)); K.face("June", "smile", 0)
			K.place("Sam", V(NEAR, 1, 27), V(FAR, 1, 22.5)); K.face("Sam", "smile", 0)
		end,
		run = function(K, S) talk(K, S, "Sam", 0, 1) end,
		beats = {
			{frame = "close", actor = "Sam", angle = -25},
		},
	},
}
