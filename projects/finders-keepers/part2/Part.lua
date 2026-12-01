-- Part 2 (lines 18-36): Wren knows the trunk, the gold watch, Brody takes it and is gone, the clues, Mr. Dunn's warning.
-- See ../BRIEF.md. Every line stages itself in setup().
local V3 = Vector3.new
local GY = 0.5 -- ground top y; K.place snaps feet to the real ground
local SX = 186.5 -- kids stand here, in front of the trunk (trunk front face is x 182.7)
local LIDC = V3(181.2, 2.85, 15) -- lid centre

local st = {} -- handles from a line's setup to its run

---------------------------------------------------------------- helpers
local function trunk()
	local s = workspace:FindFirstChild("Set")
	local y = s and s:FindFirstChild("SchoolYard")
	return y and y:FindFirstChild("Trunk")
end

-- show / hide the padlock (a part or a model)
local function setLock(vis)
	local t = trunk()
	local p = t and t:FindFirstChild("Padlock")
	if not p then return end
	local tr = vis and 0 or 1
	if p:IsA("BasePart") then p.Transparency = tr end
	for _, d in ipairs(p:GetDescendants()) do
		if d:IsA("BasePart") then d.Transparency = tr end
	end
end

-- Brody's gold wrist watch: visible only after he took it (lines 22-23)
local function setWatch(K, vis)
	local a = K.actor("Brody")
	local w = a and a:FindFirstChild("Watch", true)
	if w then w.Transparency = vis and 0 or 1 end
end

-- the state every line sets: trunk names, lid angle, padlock, Brody's watch
local function base(K, names, lid, lock, watch)
	K.trunkNames(names)
	K.lid(lid)
	setLock(lock)
	setWatch(K, watch)
end

local function stand(K, name, pos, look, face)
	K.place(name, pos, look)
	K.face(name, face or "neutral", 0)
	K.anim(name, "idle", 0.1)
end

local function sit(K, name, seat, look, face)
	K.sit(name, seat, look)
	K.face(name, face or "neutral", 0)
end

-- face change / mouth flap at a time (seconds from the line start)
local function faceAt(K, S, who, t, face, sec)
	S.at(math.max(0, t), function() K.face(who, face, sec or 0.3) end)
end
local function talk(K, S, who, t, dur)
	S.at(math.max(0, t), function() K.talk(who, dur) end)
end

-- glide a prop's pivot from cf a to cf b over sec seconds
local function glide(obj, a, b, sec)
	task.spawn(function()
		local t0 = os.clock()
		while obj.Parent and os.clock() - t0 < sec do
			obj:PivotTo(a:Lerp(b, (os.clock() - t0) / sec)); task.wait()
		end
		if obj.Parent then obj:PivotTo(b) end
	end)
end

-- the paperclip jiggles in the lock
local function wiggle(obj, cf, sec)
	task.spawn(function()
		local t0 = os.clock()
		while obj.Parent and os.clock() - t0 < sec do
			local t = os.clock() - t0
			obj:PivotTo(cf * CFrame.new(0, math.sin(t * 28) * 0.03, math.sin(t * 19) * 0.04) * CFrame.Angles(math.sin(t * 23) * 0.18, 0, 0))
			task.wait()
		end
	end)
end

-- a gold sparkle on the watch
local function glint(obj)
	local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
	if part then
		local l = Instance.new("PointLight")
		l.Color = Color3.fromRGB(255, 215, 90); l.Range = 5; l.Brightness = 3
		l.Parent = part
	end
end

-- an invisible lamp (FX is cleared by the next clearFX)
local function lamp(pos, color, range, bright)
	local p = Instance.new("Part")
	p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.Transparency = 1
	p.Size = V3(0.2, 0.2, 0.2); p.Position = pos
	local l = Instance.new("PointLight")
	l.Color = color; l.Range = range; l.Brightness = bright
	l.Parent = p
	p.Parent = workspace:FindFirstChild("FX") or workspace
	return p
end

-- the padlock's world position (fallback: the middle of the trunk front)
local function padPos()
	local t = trunk()
	local p = t and t:FindFirstChild("Padlock")
	if p then
		local ok, cf = pcall(function() return p:GetPivot() end)
		if ok then return cf.Position end
	end
	return V3(182.9, 2.1, 15)
end

-- the lid jumps on a knock event
local function knock(K, S, id)
	local t = S.ev(id)
	S.at(math.max(0, t - 0.03), function() K.lid(9, 0.05) end)
	S.at(t + 0.07, function() K.lid(0, 0.1) end)
end

-- Small things are pinned to a nearby actor (at = {actor, off}): the camera requires the Part module on its own,
-- so values set in setup() never reach it, and a FIXED insert point is never filmed from closer than 7.5 studs.
-- Pivot heights assumed: Brody ~3.35, Wren ~3.2, Sam ~3.5 (ground 0.5 + hip height + half the root).
local B22pad = { frame = "insert", at = { actor = "Brody", off = V3(-2.3, -1.25, -2.4) }, from = V3(0.85, 0.12, -0.5), span = 1.6 } -- padlock (182.9, 2.1, 15)
local B30box = { frame = "insert", at = V3(197.55, 3.5, 45), from = V3(1, 0.15, 0.1), span = 1.4 }   -- snaps to the "1987" sticker (nearest text part)
local B30shoe = { frame = "insert", at = { actor = "Wren", off = V3(0.35, -2.4, 0) }, from = V3(1, 0.3, -0.5), span = 2.2 }
local B35pocket = { frame = "insert", at = { actor = "Sam", off = V3(0, -0.4, -0.75) }, from = V3(0.15, 0.8, -1), span = 2.2 } -- Sam faces -Z

-- Mr. Dunn and Sam face to face in front of the trunk (lines 33-36)
local function dunnSam(K, dunnFace, samFace)
	K.only("Dunn", "Sam")
	stand(K, "Dunn", V3(SX, GY, 13.5), V3(SX, 3, 20.5), dunnFace)
	stand(K, "Sam", V3(SX, GY, 20.5), V3(SX, 3, 13.5), samFace)
end

return {
	---------------------------------------------------------------- 18: Wren knew everything in the trunk. Without looking.
	[18] = {
		look = "day",
		setup = function(K, S)
			K.clearFX()
			K.only("Wren", "Sam")
			base(K, {}, 0, true, false)
			stand(K, "Wren", V3(SX, GY, 17), V3(SX, 3, 22), "neutral")
			stand(K, "Sam", V3(SX, GY, 22), V3(SX, 3, 17), "neutral")
		end,
		run = function(K, S)
			faceAt(K, S, "Sam", S.ev("without_looking"), "worried", 0.4)
		end,
		beats = {
			{ frame = "medium", actors = { "Wren", "Sam" }, side = V3(1, 0, 0) }, -- "knew everything in the trunk" (trunk behind them)
			{ frame = "insert", at = { actor = "Wren", off = V3(0.2, 0.3, 0.2) }, from = V3(-0.7, 0.05, 0.7), span = 4.3 }, -- "without looking" (pinned 3/4: Sam's shoulder out of frame)
		},
	},

	---------------------------------------------------------------- 19: "There's a gold watch at the bottom," she'd say. "Nobody's claimed it in years."
	[19] = {
		look = "day",
		setup = function(K, S)
			K.clearFX()
			K.only("Wren", "Sam")
			base(K, {}, 70, true, false) -- open for the insert; shut again on beat 2
			stand(K, "Wren", V3(SX, GY, 17), V3(SX, 3, 22), "neutral")
			stand(K, "Sam", V3(SX, GY, 22), V3(SX, 3, 17), "neutral")
			local p = V3(181.4, 1.3, 15.2)
			st.watch = K.prop("Watch", CFrame.lookAt(p, p + V3(0, 1, 0)))
			if st.watch then glint(st.watch) end
		end,
		run = function(K, S)
			talk(K, S, "Wren", S.say0, 1.3)              -- "There's a gold watch at the bottom,"
			talk(K, S, "Wren", 1.98, S.say1 - 1.98)      -- "Nobody's claimed it in years."
			S.at(1.5, function() K.lid(0, 0.3) end)       -- beat 2 (1.492): shut again, she never looked (not inside the close watch insert)
			faceAt(K, S, "Wren", 1.9, "smile", 0.4)
		end,
		beats = {
			-- the watch glinting at the bottom: pinned to Wren (186.5, ~3.2, 17) so it is a real close-up (fixed points stay >= 7.5 studs away)
			{ frame = "insert", at = { actor = "Wren", off = V3(-5.1, -1.8, -1.8) }, from = V3(0.45, 1, 0.1), span = 2.2 },
			{ frame = "insert", at = { actor = "Wren", off = V3(0.2, 0.3, 0.2) }, from = V3(0.75, 0.05, 0.65), span = 4.1 }, -- "she'd say": 3/4, Sam out of frame
		},
	},

	---------------------------------------------------------------- 20: Brody Kemp heard her. Brody heard everything.
	[20] = {
		look = "day",
		setup = function(K, S)
			K.clearFX()
			K.only("Wren", "Sam", "Brody")
			base(K, {}, 0, true, false)
			stand(K, "Wren", V3(SX, GY, 17), V3(SX, 3, 22), "neutral")
			stand(K, "Sam", V3(SX, GY, 22), V3(SX, 3, 17), "neutral")
			stand(K, "Brody", V3(190.5, GY, 25), V3(200, 3, 23), "suspicious") -- behind them, listening, his face to the lens
		end,
		run = function(K, S)
			faceAt(K, S, "Brody", S.ev("brody") - 0.3, "smile", 0.3)
		end,
		beats = {
			{ frame = "full", actors = { "Wren", "Sam", "Brody" }, side = V3(1, 0, -0.3) },  -- Brody behind the two of them
			{ frame = "close", actor = "Brody", angle = "low" },       -- "Brody heard everything"
		},
	},

	---------------------------------------------------------------- 21: Wren sat with Brody at lunch. Sam watches, jealous.
	[21] = {
		look = "day",
		setup = function(K, S)
			K.clearFX()
			K.only("Wren", "Brody", "Sam", "Kid1", "Kid2", "Kid3")
			base(K, {}, 0, true, false)
			-- table 1: Wren (west bench) across from Brody (east bench)
			-- side by side on the west bench (across the table they were 7 apart: tiny in the 9:16 strip)
			sit(K, "Wren", V3(214.5, 2.5, -14), V3(221.5, 3, -14), "smile")
			sit(K, "Brody", V3(214.5, 2.5, -10), V3(221.5, 3, -10), "smile")
			-- table 2: the lunch crowd
			sit(K, "Kid1", V3(214.5, 2.5, -2), V3(218, 3, -2), "smile")
			sit(K, "Kid2", V3(221.5, 2.5, -2), V3(218, 3, -2), "neutral")
			sit(K, "Kid3", V3(214.5, 2.5, 2), V3(218, 3, 2), "smile")
			-- Sam alone, far off, watching
			stand(K, "Sam", V3(232, GY, -6), V3(218, 3, -10), "neutral")
		end,
		run = function(K, S)
			faceAt(K, S, "Brody", 0.9, "laugh", 0.3)
			faceAt(K, S, "Sam", S.say0 + 2.0, "suspicious", 0.4) -- beat 3: jealous
		end,
		beats = {
			{ frame = "wide", at = V3(221, 4, -9), from = V3(0.5, 0.7, -1), span = 16 },       -- "that week": high over the tables (a bench blocked the low one)
			{ frame = "medium", actors = { "Wren", "Brody" }, side = V3(1, 0, 0), angle = "high" }, -- "Wren sat with Brody at lunch": across the table

			{ frame = "close", actor = "Sam", angle = "three_quarter" },                       -- "I was kind of jealous"
		},
	},

	---------------------------------------------------------------- 22: Brody picked the lock with a paperclip. And took the watch.
	[22] = {
		look = "day",
		setup = function(K, S)
			K.clearFX()
			K.only("Brody")
			base(K, {}, 0, true, false) -- the watch part shows only after he takes it
			stand(K, "Brody", V3(185.2, GY, 17.4), V3(182.7, 2.2, 15.3), "suspicious")
			local pad = padPos()
			st.pad = pad
			B22pad.at = pad
			st.clipCF = CFrame.lookAt(pad + V3(0.5, -0.15, -0.1), pad)
			st.clip = K.prop("Paperclip", st.clipCF)
			st.w0 = CFrame.lookAt(V3(181.4, 1.3, 15.2), V3(181.4, 2.3, 15.2))
			st.w1 = CFrame.lookAt(V3(183.0, 3.9, 15.2), V3(183.0, 4.9, 15.2))
			st.watch = K.prop("Watch", st.w0)
			if st.watch then glint(st.watch) end
		end,
		run = function(K, S)
			local tp, tk = S.ev("pick"), S.ev("took")
			S.at(0.85, function() if st.clip and st.clip.Parent then wiggle(st.clip, st.clipCF, tp - 0.85) end end)
			S.at(tp, function()
				setLock(false)
				K.lid(10, 0.12)
				if st.clip and st.clip.Parent then st.clip:Destroy() end
				K.face("Brody", "smile", 0.2)
			end)
			S.at(tp + 0.45, function() K.lid(70, 0.5) end)
			-- before the beat-3 cut (2.375) he turns to the lens with the lid open behind him (the pad insert doesn't show him)
			S.at(2.05, function()
				K.turn("Brody", V3(196, 3, 21))
				local p = K.actor("Brody"):GetPivot().Position
				st.w1 = CFrame.new(p + V3(1.15, 0.5, 0.38))   -- held up in front of his chest
			end)
			-- he lifts the gold watch into view
			S.at(tk - 0.3, function()
				if st.watch and st.watch.Parent and st.w1 then
					local a = st.w1 - V3(0, 0.7, 0)
					st.watch:PivotTo(a); glide(st.watch, a, st.w1, 0.35)
				end
			end)
			S.at(tk + 0.5, function() -- the watch ends up on his wrist
				setWatch(K, true)
				if st.watch and st.watch.Parent then st.watch:Destroy() end
			end)
		end,
		beats = {
			{ frame = "wide", at = V3(183.5, 2.5, 15), from = V3(0.45, 0.3, -1), span = 10 }, -- "On Thursday": Brody alone at the trunk (3/4 front, not his back)
			B22pad,                                                                          -- the padlock + paperclip (pick)
			{ frame = "insert", at = { actor = "Brody", off = V3(0.3, 0.4, 0.1) }, from = V3(1, 0.05, 0.3), span = 4.3 }, -- "took the watch": Brody holds it up, the open trunk behind
		},
	},

	---------------------------------------------------------------- 23: "Finders keepers," he said, and wore it to class.
	[23] = {
		look = "day",
		setup = function(K, S)
			K.clearFX()
			K.only("Brody", "Kid1")
			base(K, {}, 0, false, true) -- the watch is on his wrist
			sit(K, "Brody", V3(165, 2.35, -220.2), V3(165, 3, -207), "smile")
			sit(K, "Kid1", V3(169.4, 2.35, -220.2), V3(165, 3, -220.2), "neutral")
		end,
		run = function(K, S)
			talk(K, S, "Brody", S.say0, 0.7)                    -- "Finders keepers,"
			faceAt(K, S, "Brody", S.say0 + 0.8, "laugh", 0.3)
		end,
		beats = {
			{ frame = "close", actor = "Brody", angle = "three_quarter" },        -- "Finders keepers"
			{ frame = "medium", actor = "Brody", angle = "eye_level" }, -- "wore it to class" (the two-shot backed into the front wall: white frame)
		},
	},

	---------------------------------------------------------------- 24: That night I couldn't sleep. Something was knocking.
	[24] = {
		look = "night",
		setup = function(K, S)
			K.clearFX()
			K.only("Sam")
			base(K, {}, 0, false, false)
			K.lights(true)
			stand(K, "Sam", V3(-36, 1, 8.6), V3(-36, 3, 40), "worried") -- on his front path, awake
			lamp(V3(186, 7, 15), Color3.fromRGB(175, 195, 255), 18, 1.6) -- moonlight on the trunk
		end,
		run = function(K, S)
			faceAt(K, S, "Sam", 1.3, "scared", 0.4)
			knock(K, S, "knock_n1")
			knock(K, S, "knock_n2")
			knock(K, S, "knock_n3")
		end,
		beats = {
			{ frame = "close", actor = "Sam", angle = "three_quarter" },                        -- "That night I couldn't sleep"
			{ frame = "wide", actor = "Sam", angle = "high" },                                  -- "somewhere across town"
			{ frame = "insert", at = V3(181.2, 2.0, 15), from = V3(1, 0.3, 0.1), span = 7.5 }, -- the trunk knocking
		},
	},

	---------------------------------------------------------------- 25: In the morning, Brody's seat was empty.
	[25] = {
		look = "day",
		setup = function(K, S)
			K.clearFX()
			K.only("Sam", "Kid1", "Kid2")
			base(K, {}, 0, false, false) -- Brody is gone: no watch, offstage
			sit(K, "Sam", V3(150.5, 2.35, -220.2), V3(165, 3, -220.2), "worried")
			sit(K, "Kid1", V3(169.4, 2.35, -220.2), V3(165, 3, -220.2), "worried")
			sit(K, "Kid2", V3(165, 2.35, -232.6), V3(165, 3, -220.2), "neutral")
		end,
		run = function(K, S)
			faceAt(K, S, "Kid1", S.ev("empty_seat"), "scared", 0.4)
		end,
		beats = {
			{ frame = "close", actor = "Sam", angle = "three_quarter" },                        -- "In the morning"
			-- the empty chair with Kid1 beside it, looking down over the desks (the low lens was blocked by the desk row)
			{ {0, V3(170.6, 5.6, -214.8), V3(165, 2.6, -220.4), 52}, {1, V3(170.0, 5.3, -215.4), V3(165, 2.6, -220.4), 46} },   -- fixed lens from the window side onto the empty chair (presets ended in a wall)
		},
	},

	---------------------------------------------------------------- 26: a new name on the trunk, still wet. Brody K.
	[26] = {
		look = "day",
		setup = function(K, S)
			K.clearFX()
			K.only("Sam", "Kid1", "Kid2")
			K.lights(false)
			base(K, { "BRODY K." }, 0, false, false)
			stand(K, "Sam", V3(SX, GY, 20.5), LIDC, "worried")
			stand(K, "Kid1", V3(SX, GY, 9.5), LIDC, "scared")
			stand(K, "Kid2", V3(SX + 1, GY, 6.5), LIDC, "worried")
		end,
		run = function(K, S) end,
		beats = {
			-- the names read upright only from the -Z end; BRODY K. is the last name: bottom row, back half, ~(180.5, 2.86, 12.5)
			{ frame = "insert", at = LIDC, from = V3(0.3, 1, -0.6), span = 5 },                  -- "a new name on the trunk": the whole lid, readable
			-- "still wet": tight on BRODY K., pinned to Kid1 (186.5, ~3.4, 9.5) so it can come close; punch-in on the stinger
			{ frame = "insert", at = { actor = "Kid1", off = V3(-6.0, -0.55, 3.0) }, from = V3(0.2, 1, -0.45), span = 2.6, move = "snap_zoom" },
			{ frame = "close", actor = "Sam", angle = "high" },                                  -- "Brody K.": Sam reads it
		},
	},

	---------------------------------------------------------------- 27: And on the lid, one sneaker. Laces still tied.
	[27] = {
		look = "day",
		setup = function(K, S)
			K.clearFX()
			K.only("Sam", "Kid1")
			base(K, { "BRODY K." }, 0, false, false)
			stand(K, "Sam", V3(SX, GY, 20.5), LIDC, "scared")
			stand(K, "Kid1", V3(SX, GY, 9.5), LIDC, "scared")
			local p = V3(181.2, 3.25, 15)
			K.prop("Sneaker", CFrame.lookAt(p, p + V3(1, 0, 0))) -- one shoe, laces tied
		end,
		run = function(K, S) end,
		beats = {
			{ frame = "wide", at = V3(182.5, 2.8, 15), from = V3(1, 0.4, -0.35), span = 12 },                   -- "on the lid"
			-- pinned to the shoe itself (an FX prop is a valid holder): fixed points never come closer than 7.5 studs
			{ frame = "insert", at = { actor = "Sneaker", off = V3(0, 0, 0) }, from = V3(1, 0.45, 0.35), span = 2.0 },               -- "one sneaker"
			{ frame = "insert", at = { actor = "Sneaker", off = V3(0, 0.1, 0) }, from = V3(0.35, 1, 0.25), span = 1.4, move = "snap_zoom" }, -- the tied laces (boom)
		},
	},

	---------------------------------------------------------------- 28: Wren on the swings, humming Mr. Dunn's song
	[28] = {
		look = "day",
		setup = function(K, S)
			K.clearFX()
			K.only("Wren", "Dunn")
			base(K, { "BRODY K." }, 0, false, false)
			sit(K, "Wren", V3(203.9, 2.98, 78), V3(203.9, 3, 60), "smile")
			K.swing("Wren", 0.6, 2.4)
			stand(K, "Dunn", V3(222, GY, 62), V3(222, 3, 40), "neutral") -- adults never look at Wren
		end,
		run = function(K, S)
			talk(K, S, "Dunn", 2.5, 0.7) -- "Dunn hums"
		end,
		beats = {
			{ frame = "wide", actor = "Wren", angle = "eye_level" }, -- "Wren was on the swings" (square on: the 3/4 put a swing pole in front)
			{ frame = "close", actor = "Wren", angle = "eye_level" }, -- "humming the song Mr."
			{ frame = "medium", actor = "Dunn", angle = "low" },  -- "Dunn hums"
		},
	},

	---------------------------------------------------------------- 29: That's when I started noticing things about Wren.
	[29] = {
		look = "day",
		setup = function(K, S)
			K.clearFX()
			K.only("Wren", "Sam")
			base(K, { "BRODY K." }, 0, false, false)
			sit(K, "Wren", V3(203.9, 2.98, 78), V3(203.9, 3, 60), "smile")
			K.swing("Wren", 0.6, 2.4)
			stand(K, "Sam", V3(197, GY, 72), V3(203.9, 3, 78), "suspicious")
		end,
		run = function(K, S)
			faceAt(K, S, "Sam", S.ev("noticing") - 0.3, "worried", 0.4)
		end,
		beats = {
			-- Sam watching her (she is off-screen right, behind the lens); the two-shot had a swing pole between them
			{ frame = "insert", at = { actor = "Sam", off = V3(0.25, 0.3, 0.1) }, from = V3(0.95, 0.1, 0.3), span = 4.4 },
		},
	},

	---------------------------------------------------------------- 30: Her lunchbox was from 1987. Her shoes were the kind nobody's sold in years.
	[30] = {
		look = "day",
		setup = function(K, S)
			K.clearFX()
			K.only("Wren")
			base(K, { "BRODY K." }, 0, false, false)
			stand(K, "Wren", V3(196, GY, 45), V3(210, 3, 45), "neutral")
			local wp = K.actor("Wren"):GetPivot().Position
			local box = wp + V3(1.1, 0.3, 0) -- held in front of her, front face toward the camera
			K.prop("Lunchbox", CFrame.lookAt(box, box + V3(1, 0, 0)))
			-- the prop's own "1987" sticker didn't face the lens in the dry run: a big sticker on the front (the insert frames it)
			local stk = box + V3(0.45, 0, 0)
			K.sign("1987", CFrame.lookAt(stk, stk + V3(1, 0, 0)), V3(0.9, 0.45, 0.05), {bg = Color3.fromRGB(240, 205, 40), fg = Color3.fromRGB(200, 30, 30), font = Enum.Font.Arcade})

		end,
		run = function(K, S) end,
		beats = {
			B30box,  -- "Her lunchbox was from 1987"
			B30shoe, -- "Her shoes were the kind nobody's sold in years"
		},
	},

	---------------------------------------------------------------- 31: She never walked home. "Getting picked up."
	[31] = {
		look = "day",
		setup = function(K, S)
			K.clearFX()
			K.only("Wren", "Kid1", "Kid2", "Kid3", "Kid4")
			base(K, { "BRODY K." }, 0, false, false)
			stand(K, "Wren", V3(186, GY, 35), V3(170, 3, 35), "neutral") -- waiting at the gate
			stand(K, "Kid1", V3(196, GY, 31.5), V3(150, 3, 31.5), "smile")
			stand(K, "Kid2", V3(199, GY, 38.5), V3(150, 3, 38.5), "neutral")
			stand(K, "Kid3", V3(192, GY, 38.8), V3(150, 3, 38.8), "smile")
			stand(K, "Kid4", V3(204, GY, 32), V3(150, 3, 32), "smile")
		end,
		run = function(K, S)
			-- the other kids stream out through the gate; she stays
			task.spawn(function() K.walk("Kid1", V3(150, GY, 31.5), 5.5) end)
			task.spawn(function() K.walk("Kid2", V3(150, GY, 38.5), 5.5) end)
			task.spawn(function() K.walk("Kid3", V3(150, GY, 38.8), 5) end)
			task.spawn(function() K.walk("Kid4", V3(150, GY, 32), 6) end)
		end,
		beats = {
			{ frame = "wide", actor = "Wren", angle = "eye_level" },  -- "She never walked home": kids leaving, Wren staying
			{ frame = "close", actor = "Wren", angle = "low" },        -- "getting picked up"
		},
	},

	---------------------------------------------------------------- 32: And no grown-up ever said hi to her. Not even Mr. Dunn.
	[32] = {
		look = "day",
		setup = function(K, S)
			K.clearFX()
			K.only("Wren", "Okafor", "Dunn")
			base(K, { "BRODY K." }, 0, false, false)
			-- Wren faces the lens on the path; the adults walk past BEHIND her (4.5 studs back), looking straight ahead.
			-- (dry run: the lens sat behind the gate bars and then inside Okafor as he walked through it)
			stand(K, "Wren", V3(196, GY, 39), V3(196, 3, 25), "neutral")
			stand(K, "Okafor", V3(204, GY, 43.5), V3(150, 3, 43.5), "neutral")  -- adults look straight ahead, never at her
			stand(K, "Dunn", V3(203, GY, 44), V3(150, 3, 44), "neutral")
		end,
		run = function(K, S)
			task.spawn(function() K.walk("Okafor", V3(150, GY, 43.5), 5) end)        -- right behind her at ~1.6 s
			S.at(1.6, function() task.spawn(function() K.walk("Dunn", V3(150, GY, 44), 3.5) end) end)   -- behind her at ~3.0 s
			faceAt(K, S, "Wren", 1.9, "sad", 0.5)
		end,
		beats = {
			{ frame = "full", actor = "Wren", angle = "eye_level" },    -- "no grown-up ever said hi to her": Okafor walks past behind her
			{ frame = "close", actor = "Wren", angle = "eye_level" },   -- "Not once."
			{ frame = "medium", actor = "Wren", angle = "low" },        -- "Not even Mr. Dunn": he passes behind her
		},
	},

	---------------------------------------------------------------- 33: I asked him about her. He stopped humming.
	[33] = {
		look = "golden",
		setup = function(K, S)
			K.clearFX()
			base(K, { "BRODY K." }, 0, false, false)
			dunnSam(K, "neutral", "worried")
		end,
		run = function(K, S)
			local t = S.ev("stop_hum")
			talk(K, S, "Dunn", 0.1, t - 0.1)            -- he hums until he stops
			faceAt(K, S, "Dunn", t, "worried", 0.2)
		end,
		beats = {
			{ frame = "medium", actors = { "Sam", "Dunn" }, side = V3(1, 0, 0) }, -- "I asked him about her"
			{ frame = "close", actor = "Dunn", angle = "low" },                    -- "He stopped humming"
		},
	},

	---------------------------------------------------------------- 34: "Kid," he said. "Things don't get lost by themselves. Something always comes looking."
	[34] = {
		look = "golden",
		setup = function(K, S)
			K.clearFX()
			base(K, { "BRODY K." }, 0, false, false)
			dunnSam(K, "worried", "worried")
		end,
		run = function(K, S)
			talk(K, S, "Dunn", S.say0, 0.45)                -- "Kid,"
			talk(K, S, "Dunn", 1.5, S.say1 - 1.5)           -- "Things don't get lost by themselves. Something always comes looking."
			faceAt(K, S, "Dunn", S.ev("looking") - 0.4, "stare", 0.4)
		end,
		beats = {
			{ frame = "medium", actor = "Dunn", angle = "three_quarter" },         -- "Kid," he said (33.2 was already low on him)
			{ frame = "medium", actor = "Dunn", angle = "ots" },                   -- "Things don't get lost by themselves": over Sam's shoulder
			{ frame = "close", actor = "Dunn", angle = "low", move = "push_in", move_strength = 0.08 }, -- "Something always comes looking"
		},
	},

	---------------------------------------------------------------- 35: Then he looked at my hoodie. "Empty your pockets."
	[35] = {
		look = "golden",
		setup = function(K, S)
			K.clearFX()
			base(K, { "BRODY K." }, 0, false, false)
			dunnSam(K, "stare", "worried")
		end,
		run = function(K, S)
			talk(K, S, "Dunn", 1.3, S.say1 - 1.3)          -- "Empty your pockets."
			faceAt(K, S, "Sam", S.ev("pockets"), "scared", 0.2)
		end,
		beats = {
			B35pocket,                                                                  -- "he looked at my hoodie": down at the pocket
			{ frame = "close", actor = "Dunn", angle = "low", move = "snap_zoom" },     -- "Empty your pockets" (boom)
		},
	},

	---------------------------------------------------------------- 36: I didn't. I was nine. I thought he meant candy.
	[36] = {
		look = "golden",
		setup = function(K, S)
			K.clearFX()
			base(K, { "BRODY K." }, 0, false, false)
			dunnSam(K, "worried", "worried")
		end,
		run = function(K, S)
			S.at(0.75, function() -- he shrugs it off and walks away
				K.face("Sam", "smile", 0.3)
				task.spawn(function() K.walk("Sam", V3(222, GY, 21), 3.5) end)
			end)
			-- Dunn leaves before the walking shot: a tracked full shot ignores people in front, his head filled the frame
			S.at(0.7, function() K.offstage("Dunn") end)
		end,
		beats = {
			{ frame = "close", actor = "Sam", angle = "three_quarter" },        -- "I didn't."
			{ frame = "full", actor = "Sam", move = "track" },                  -- "I was nine. I thought he meant candy." (walking away)
		},
	},
}
