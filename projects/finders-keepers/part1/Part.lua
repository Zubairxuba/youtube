-- Finders Keepers, Part 1 (script lines 1-17: the rule, the trunk, the town, the mitten, Wren, the ritual).
local function V(x, y, z) return Vector3.new(x, y, z) end

-- beat starts below are relative to the line start (T.beats start minus the line's start)
local TRUNK = V(181.2, 2.85, 15) -- lid centre
local SW1, SW2 = V(203.9, 2.98, 78), V(212.1, 2.98, 78) -- swing seats

------------------------------------------------------------------ helpers
local function padPos()
	local ok, r = pcall(function()
		local p = workspace.Set.SchoolYard.Trunk.Padlock
		return p:IsA("Model") and p:GetPivot().Position or p.Position
	end)
	return (ok and typeof(r) == "Vector3") and r or V(182.8, 2.5, 15)
end
local PAD = padPos()

local function padlock(show)
	local ok, p = pcall(function() return workspace.Set.SchoolYard.Trunk.Padlock end)
	if not (ok and p) then return end
	local tr = show and 0 or 1
	if p:IsA("BasePart") then p.Transparency = tr end
	for _, d in ipairs(p:GetDescendants()) do if d:IsA("BasePart") then d.Transparency = tr end end
end

local function ev(S, id, fallback)
	local ok, t = pcall(S.ev, id)
	return (ok and type(t) == "number") and t or fallback
end

-- clean slate: no old props, only these actors on set, all idle / neutral
local function stage(K, ...)
	K.clearFX()
	K.only(...)
	for _, n in ipairs({...}) do K.anim(n, "idle", 0.1); K.face(n, "neutral", 0) end
end

-- trunk state: lid angle, only the 31 old names, padlock on
local function trunk(K, lid)
	K.lid(lid or 0)
	K.trunkNames({})
	padlock(true)
end

local function lamps(K, on) pcall(K.lights, on) end

local function go(K, name, pos, speed) task.spawn(K.walk, name, pos, speed) end

local function say(K, S, name, rel, sec) S.at(rel, function() K.talk(name, sec) end) end

-- move a prop (or anything with PivotTo) between two CFrames; ease "in" = gravity, otherwise smoothstep
local function glide(inst, a, b, dur, gravity)
	task.spawn(function()
		local t0 = os.clock()
		while inst.Parent do
			local u = math.clamp((os.clock() - t0) / dur, 0, 1)
			u = gravity and u * u or u * u * (3 - 2 * u)
			inst:PivotTo(a:Lerp(b, u))
			if u >= 1 then break end
			task.wait()
		end
	end)
end

local function kill(inst) if inst and inst.Parent then inst:Destroy() end end

local function swingSit(K, name, seat) K.sit(name, seat, V(seat.X, 3, 60)) end

-- Sam stands in front of the trunk, turned toward the yard (the lens side)
local function samAtTrunk(K, x, z)
	K.place("Sam", V(x or 186.5, 1, z or 19), V(196, 1, (z or 19) + 6))
end

-- the ritual spot: Sam and Wren face each other 4 studs apart on the yard side of the gate
local function ritual(K)
	-- facing each other, both cheated ~35 deg toward the yard (+X) so two-shots from +X see faces, not profiles
	K.place("Sam", V(186, 1, 33.5), V(189, 1, 37.5))
	K.place("Wren", V(186, 1, 37.5), V(189, 1, 33.5))
	K.place("Kid1", V(171, 1, 30), V(190, 1, 30))
	K.place("Kid2", V(172, 1, 41), V(190, 1, 41))
end
-- two kids walk past through the gate for `sec` seconds
local function passers(K, sec)
	local d = 4.5 * math.max(sec - 0.2, 0.5)
	go(K, "Kid1", V(171 + d, 1, 30), 4.5)
	go(K, "Kid2", V(172 + d, 1, 41), 4.5)
end

------------------------------------------------------------------ the part
local hand1, sneaker1, mitten9, mitten10

return {
	-- 1 HOOK: night, the lid cracks, pale fingers, a sneaker drops; then day at the gate
	[1] = {
		look = "night",
		beat = "hook",
		setup = function(K, S)
			stage(K, "Sam", "Kid1", "Kid2")
			trunk(K, 0)
			lamps(K, true)
			K.offstage("Sam", "Kid1", "Kid2")   -- nobody near the trunk in the night shot; they come on at the day cut
			hand1, sneaker1 = nil, nil
			-- cold moonlight on the trunk front so the hook reads in the dark
			local m = Instance.new("Part"); m.Name = "Moon"; m.Anchored = true; m.CanCollide = false; m.CanQuery = false
			m.Transparency = 1; m.Size = V(0.2, 0.2, 0.2); m.Position = V(186, 5, 15)
			local l = Instance.new("PointLight"); l.Color = Color3.fromRGB(190, 210, 255); l.Brightness = 3; l.Range = 12; l.Parent = m
			m.Parent = workspace.FX
		end,
		run = function(K, S)
			local lift = ev(S, "lid_lift", 0.133)
			S.at(math.max(lift - 0.05, 0), function() K.lid(10, 0.6) end)
			-- pale fingers slide out of the gap in the front edge (+X) over 0.8 s
			S.at(0.25, function()
				-- big, and curling DOWN over the front edge (the fingers droop toward the lens)
				local a = CFrame.lookAt(V(181.9, 2.95, 15), V(182.9, 2.8, 15))
				local b = CFrame.lookAt(V(183.2, 2.9, 15), V(184.0, 2.2, 15))
				hand1 = K.prop("PaleHand", a)
				if hand1 then hand1:ScaleTo(1.8); glide(hand1, a, b, 0.8) end
			end)
			-- the sneaker drops on the lid, landing exactly on sneaker_drop
			local land = ev(S, "sneaker_drop", 1.0)
			S.at(math.max(land - 0.3, 0), function()
				local pos = V(181.4, 3.65, 15)
				local rest = CFrame.new(pos) * CFrame.Angles(0, math.rad(75), math.rad(10))
				local from = rest + V(0, 3.6, 0)
				sneaker1 = K.prop("Sneaker", from)
				if sneaker1 then glide(sneaker1, from, rest, 0.3, true) end
			end)
			-- beat 2 starts at 2.03: day, props gone, lid shut, kids walk in through the gate
			S.at(1.96, function()
				kill(hand1); kill(sneaker1); kill(workspace.FX:FindFirstChild("Moon"))
				K.lid(0)
				samAtTrunk(K); K.face("Sam", "neutral", 0)
				K.place("Kid1", V(172, 1, 31), V(190, 1, 31)); K.place("Kid2", V(173.5, 1, 39), V(190, 1, 39))
				go(K, "Kid1", V(188, 1, 31), 4.5); go(K, "Kid2", V(189, 1, 39), 4.5)
			end)
			S.at(2.03, function() K.look("day"); lamps(K, false) end)
			S.at(2.9, function() K.face("Sam", "worried", 0.3) end)
			S.at(4.9, function() K.face("Sam", "scared", 0.2) end)
		end,
		beats = {
			-- HOOK: looking down at the cracked lid from the front-left, so the fingers show their whole length as they
			-- slide out and curl over the edge (the dry run's low, square-on lens saw them end-on: a thin grey bar),
			-- and the sneaker landing on the lid is in the same frame. (A fixed point is filmed from 7.5 studs.)
			{frame = "insert", at = V(182.4, 3.0, 15), from = V(0.7, 0.75, -0.8), span = 3, move = "push_in"},
			-- "and found. keep it": the trunk at the gate, kids walking in behind it
			{frame = "insert", at = V(181.5, 3.2, 17), from = V(0.7, 0.25, -1), span = 8},
			-- "and something comes looking"
			{frame = "close", actor = "Sam", angle = "eye_level"},
			-- "not for the thing": the names on the lid (they read upright only from the -Z end)
			{frame = "insert", at = TRUNK, from = V(0.3, 1, -0.6), span = 5},
			-- "for you"
			{frame = "close", actor = "Sam", angle = "low", move = "push_in"},
		},
	},

	-- 2: the old green trunk, chained to the school gate
	[2] = {
		look = "day",
		setup = function(K, S)
			stage(K, "Sam")
			trunk(K, 0); lamps(K, false)
			samAtTrunk(K)   -- same spot as lines 1 and 3: line 3's first insert is pinned to him (no stale position at the cut)
		end,
		beats = {
			-- "the lost and found is an old green": front of the trunk and the padlock
			{frame = "insert", at = V(182.7, 2.9, 15), from = V(1, 0.15, 0.3), span = 4},
			-- "trunk chained to the school gate": the chain to the pillar
			{frame = "insert", at = V(179.5, 3, 19.5), from = V(1, 0.3, -0.4), span = 7},
		},
	},

	-- 3: gloves, lunchboxes, a teddy with one eye, inside the open lid
	[3] = {
		look = "day",
		setup = function(K, S)
			stage(K, "Sam")
			trunk(K, 70); padlock(false); lamps(K, false)
			samAtTrunk(K); K.face("Sam", "neutral", 0)
		end,
		run = function(K, S)
			S.at(2.8, function() K.face("Sam", "worried", 0.3) end)
			-- "never_out": the lid slams shut behind Sam
			S.at(math.max(ev(S, "never_out", 4.1) - 0.2, 0), function() K.lid(0, 0.25) end)
			S.at(4.1, function() padlock(true) end)
		end,
		beats = {
			-- Each thing in its own close-up: pinned to Sam (186.5, ~3.5, 19) because a fixed point is never filmed from
			-- closer than 7.5 studs (the dry run showed the whole box three times). Inside: gloves ~(181.2, 1.6, 15.05),
			-- lunchbox (181.5, 1.6, 15.9), teddy (181.2, 1.6, 13.8).
			-- "gloves"
			{frame = "insert", at = {actor = "Sam", off = V(-5.3, -1.75, -3.95)}, from = V(0.5, 1, 0.3), span = 2.2},
			-- "lunchboxes"
			{frame = "insert", at = {actor = "Sam", off = V(-5.0, -1.75, -3.1)}, from = V(0.7, 0.9, -0.2), span = 2.0},
			-- "a teddy bear with one eye"
			{frame = "insert", at = {actor = "Sam", off = V(-5.3, -1.65, -5.2)}, from = V(0.6, 1, -0.45), span = 2.4},
			-- "nobody ever takes anything out"
			{frame = "close", actor = "Sam", angle = "three_quarter"},
		},
	},

	-- 4: painted on the lid, in white
	[4] = {
		look = "day",
		setup = function(K, S)
			stage(K, "Sam")
			trunk(K, 0); lamps(K, false)
			K.place("Sam", V(196, 1, 24), V(181, 1, 15))
		end,
		beats = {
			-- "every kid who did is painted on the lid": 3/4 from the front-left, the label and the names (readable side)
			{frame = "insert", at = V(181.6, 2.6, 14.6), from = V(0.75, 0.7, -0.75), span = 5.5},
			-- "in white": a few names big, pinned to Sam (196, ~3.5, 24) -> lid point (181.0, 2.86, 15.2)
			{frame = "insert", at = {actor = "Sam", off = V(-15, -0.64, -8.8)}, from = V(0.15, 1, -0.45), span = 2.2},
		},
	},

	-- 5: thirty-one names, the first from before mom was born
	[5] = {
		look = "day",
		setup = function(K, S)
			stage(K, "Sam")
			trunk(K, 0); lamps(K, false)
			K.place("Sam", V(196, 1, 24), V(181, 1, 15))
		end,
		beats = {
			-- "thirty-one names": the whole lid, almost straight down (upright text)
			{frame = "insert", at = TRUNK, from = V(-0.2, 1, -0.5), span = 5.5},
			-- "the first one's from before my mom was born": E. WARD '58, first row (+Z end), front half ~(181.9, 2.86, 17.5);
			-- pinned to Sam (196, ~3.5, 24); punch-in on the "born" boom
			{frame = "insert", at = {actor = "Sam", off = V(-14.1, -0.64, -6.5)}, from = V(0.2, 1, -0.45), span = 2.0, move = "snap_zoom"},
		},
	},

	-- 6: dusk, Mr. Dunn locks the trunk and hums; it knocks
	[6] = {
		look = "dusk",
		setup = function(K, S)
			stage(K, "Dunn")
			trunk(K, 0); lamps(K, true)
			K.place("Dunn", V(186.5, 1, 19), V(195, 1, 24)) -- faces the lens for "Mr. Dunn"
		end,
		run = function(K, S)
			-- before the beat-2 cut (0.753) he steps up to the lock
			S.at(0.76, function() K.place("Dunn", V(184.7, 1, 16.8), PAD) end)   -- just after the cut: 6.1 ended on his back
			S.at(0.9, function() K.anim("Dunn", "point", 0.2) end)
			S.at(2.3, function() K.anim("Dunn", "idle", 0.2); K.face("Dunn", "worried", 0.4) end)
			-- the lid jumps a crack on each knock
			local a, b = ev(S, "knock_a", 3.925), ev(S, "knock_b", 4.259)
			S.at(a, function() K.lid(4, 0.08) end); S.at(a + 0.14, function() K.lid(0, 0.1) end)
			S.at(b, function() K.lid(4, 0.08) end); S.at(b + 0.14, function() K.lid(0, 0.1) end)
		end,
		beats = {
			-- "Mr. Dunn"
			{frame = "close", actor = "Dunn", angle = "low"},
			-- "the janitor locks it every night": the padlock
			{frame = "insert", at = PAD, from = V(0.8, 0.2, -0.6), span = 2.6},
			-- "he hums so he doesn't have to hear it knocking": the lid, knocking
			{frame = "insert", at = V(181.2, 3.0, 15), from = V(0.5, 1.2, -1), span = 4.2, move = "static"},
		},
	},

	-- 7: parents check pockets at the door
	[7] = {
		look = "day",
		setup = function(K, S)
			stage(K, "Okafor", "Kid2")
			lamps(K, false)
			-- the parent stands IN the doorway facing the street, the kid arrives from the street side (dry run: both from behind)
			K.place("Okafor", V(-32, 3, 8.6), V(-40, 3, 8.6)); K.face("Okafor", "neutral", 0)
			K.place("Kid2", V(-35.8, 3, 8.6), V(-32, 3, 8.6)); K.face("Kid2", "neutral", 0)
		end,
		run = function(K, S)
			S.at(0.5, function() K.anim("Okafor", "point", 0.2) end)
			S.at(1.9, function() K.anim("Okafor", "idle", 0.2); K.face("Kid2", "sad", 0.3) end)
			S.at(2.6, function() K.anim("Okafor", "point", 0.2) end)
		end,
		beats = {
			-- "our parents check our pockets at the door": the parent from the street side, the kid's shoulder at the edge
			{frame = "medium", actors = {"Okafor", "Kid2"}, side = V(-0.3, 0, 1)},
			-- "every single day": the parent, past the kid's shoulder
			{frame = "insert", at = {actor = "Kid2", off = V(0.6, 0.6, 0)}, from = V(0.35, 0.05, 1), span = 4},
		},
	},

	-- 8: mom leaves at dusk, Sam alone at the door
	[8] = {
		look = "sunset",
		setup = function(K, S)
			stage(K, "Mom", "Sam")
			lamps(K, true)
			K.place("Sam", V(-32, 3, 8.6), V(-45, 3, 8.6)); K.face("Sam", "neutral", 0)
			K.place("Mom", V(-35.8, 3, 8.6), V(-45, 3, 8.6)); K.face("Mom", "smile", 0)
		end,
		run = function(K, S)
			go(K, "Mom", V(-42, 3, 8.6), 2.5)
			S.at(1.2, function() K.face("Sam", "sad", 0.4) end)
			S.at(1.28, function() K.offstage("Mom") end)   -- gone at the cut: she stood in front of the lens in 8.2
		end,
		beats = {
			-- "my mom works nights": she walks down the path toward us, Sam small in the doorway behind her
			-- (the two-shot kept her at the strip edge as she walked off it)
			{frame = "full", actor = "Mom", angle = "three_quarter"},
			-- "nobody checks mine"
			{frame = "close", actor = "Sam", angle = "high"},
		},
	},

	-- 9: the red mitten by the swings
	[9] = {
		look = "day",
		setup = function(K, S)
			stage(K, "Sam", "Kid1", "Kid2", "Kid3")
			trunk(K, 0); lamps(K, false)
			K.place("Kid1", V(168, 1, 31), V(192, 1, 31))
			K.place("Kid2", V(166, 1, 34.5), V(192, 1, 34.5))
			K.place("Kid3", V(170, 1, 38), V(192, 1, 38))
			K.place("Sam", V(208, 1, 66.5), V(208, 1, 72))
			mitten9 = K.prop("Mitten", CFrame.new(208, 0.85, 72) * CFrame.Angles(0, math.rad(35), 0))
		end,
		run = function(K, S)
			go(K, "Kid1", V(192, 1, 31), 5); go(K, "Kid2", V(190, 1, 34.5), 5); go(K, "Kid3", V(194, 1, 38), 5)
			S.at(ev(S, "mitten", 1.9), function() K.face("Sam", "worried", 0.3) end)
			-- before the beat-3 cut (3.149) the mitten is in Sam's hand, in front of his chest
			S.at(3.0, function()
				if mitten9 then mitten9:PivotTo(K.actor("Sam"):GetPivot() * CFrame.new(0.3, 0.5, -1.2)) end
			end)
			S.at(ev(S, "warm1", 4.485) - 0.1, function() K.face("Sam", "smile", 0.5) end)
		end,
		beats = {
			-- "on the first day of fourth grade": kids walk in through the gate
			{frame = "wide", actors = {"Kid1", "Kid2", "Kid3"}, dist = 1.2},
			-- "I found a red mitten by the swings": on the wood chips, the swings behind it; pinned to Sam (208, ~3.5, 66.5)
			-- so it is a real close-up (fixed points are filmed from 7.5 studs: the dry run's mitten was a dot)
			{frame = "insert", at = {actor = "Sam", off = V(0, -2.65, 5.5)}, from = V(0.3, 0.3, -1), span = 1.6},
			-- "tiny": in his hand
			{frame = "insert", at = {actor = "Sam", off = V(-0.3, 0.5, 1.2)}, from = V(-0.3, 0.2, 1), span = 1.4},
			-- "soft. warm."
			{frame = "close", actor = "Sam", angle = "three_quarter"},
		},
	},

	-- 10: I meant to put it in the trunk. I really did. (it goes into the pocket)
	[10] = {
		look = "day",
		setup = function(K, S)
			stage(K, "Sam")
			trunk(K, 0); lamps(K, false)
			K.place("Sam", V(187, 1, 17), V(195, 1, 17)) -- faces +X, the trunk behind him
			K.face("Sam", "sad", 0)
			mitten10 = K.prop("Mitten", K.actor("Sam"):GetPivot() * CFrame.new(0.3, 0.5, -1.2))
		end,
		run = function(K, S)
			S.at(1.3, function() K.face("Sam", "worried", 0.3) end)
			S.at(1.35, function()
				local m = mitten10
				if not m then return end
				local sam = K.actor("Sam"):GetPivot()
				glide(m, m:GetPivot(), sam * CFrame.new(0, -0.3, -0.35), 0.5)
				task.delay(0.6, function() kill(m) end)
			end)
		end,
		beats = {
			-- "I meant to put it in the trunk": Sam with the trunk behind him
			{frame = "medium", actor = "Sam", angle = "eye_level"},
			-- "I really did": the mitten slides into the hoodie pocket
			{frame = "insert", at = {actor = "Sam", off = V(0.6, -0.3, 0)}, from = V(1, 0.3, 0.1), span = 1.8},
		},
	},

	-- 11: a new girl sat on the swing next to me
	[11] = {
		clock = 17.3,
		look = "golden",
		setup = function(K, S)
			stage(K, "Sam")
			trunk(K, 0); lamps(K, false)
			swingSit(K, "Sam", SW1)
			K.swing("Sam", 0.6, 2.4)
		end,
		run = function(K, S)
			-- Wren is on the swing at the beat-2 cut (0.998)
			S.at(0.9, function()
				K.place("Wren", V(212.1, 1, 70), V(212.1, 1, 60))
				swingSit(K, "Wren", SW2)
				K.face("Wren", "neutral", 0)
			end)
			S.at(1.2, function() K.face("Sam", "worried", 0.3) end)
		end,
		beats = {
			-- "that afternoon": the playground
			{frame = "wide", actor = "Sam", dist = 1.3},
			-- "a new girl sat on the swing next to me"
			{frame = "full", actors = {"Sam", "Wren"}},
			-- "her name was Wren"
			{frame = "close", actor = "Wren", angle = "three_quarter"},
		},
	},

	-- 12: one red mitten, the other hand bare, and freezing
	[12] = {
		clock = 17.3,
		look = "golden",
		setup = function(K, S)
			stage(K, "Sam", "Wren")
			trunk(K, 0); lamps(K, false)
			swingSit(K, "Sam", SW1); K.swing("Sam", 0.4, 2.4)
			swingSit(K, "Wren", SW2); K.face("Wren", "neutral", 0)
		end,
		run = function(K, S)
			S.at(2.9, function() K.face("Sam", "worried", 0.3) end)
		end,
		beats = {
			-- "wore one red mitten": her left side, lap to head (the 2.2 spans only showed a giant knee)
			{frame = "insert", at = {actor = "Wren", off = V(-0.5, 0.2, -0.3)}, from = V(-0.45, 0.3, -1), span = 3.2},
			-- "her other hand was bare": her right side, the pale bare hand
			{frame = "insert", at = {actor = "Wren", off = V(0.5, 0.2, -0.3)}, from = V(0.45, 0.3, -1), span = 3.2},
			-- "and freezing"
			{frame = "close", actor = "Wren", angle = "eye_level"},
		},
	},

	-- 13: she asked, "Finders keepers?" (first meeting: still on the swings)
	[13] = {
		clock = 17.2,
		look = "golden",
		setup = function(K, S)
			stage(K, "Sam", "Wren")
			trunk(K, 0); lamps(K, false)
			swingSit(K, "Sam", SW1); K.swing("Sam", 0.3, 2.4)
			swingSit(K, "Wren", SW2); K.face("Wren", "neutral", 0)
		end,
		run = function(K, S)
			say(K, S, "Wren", 1.7, 0.9)
			S.at(0.2, function() K.face("Sam", "worried", 0.3) end)
		end,
		beats = {
			-- "she didn't ask my name"
			{frame = "medium", actors = {"Sam", "Wren"}},
			-- "she asked, 'Finders keepers?'"
			{frame = "close", actor = "Wren", angle = -25},
		},
	},

	-- 14: "Losers weepers." She laughed like she'd waited years
	[14] = {
		clock = 17.2,
		look = "golden",
		setup = function(K, S)
			stage(K, "Sam", "Wren")
			trunk(K, 0); lamps(K, false)
			swingSit(K, "Sam", SW1); K.stopSwing("Sam")
			swingSit(K, "Wren", SW2); K.face("Wren", "neutral", 0)
		end,
		run = function(K, S)
			say(K, S, "Sam", 0.75, 0.95)
			S.at(1.6, function() K.face("Wren", "laugh", 0.2) end)
			S.at(1.7, function() K.face("Sam", "smile", 0.3); K.swing("Wren", 0.5, 2.2) end)
		end,
		beats = {
			-- "I said"
			{frame = "full", actors = {"Sam", "Wren"}, angle = "high"},   -- 13.1 was the low two-shot
			-- "'Losers weepers.'"
			{frame = "close", actor = "Sam", angle = 25},
			-- "she laughed like she'd waited years to hear it"
			{frame = "close", actor = "Wren", angle = "three_quarter"},
		},
	},

	-- 15: after that, every morning at the gate
	[15] = {
		look = "day",
		setup = function(K, S)
			stage(K, "Sam", "Wren", "Kid1", "Kid2")
			trunk(K, 0); lamps(K, false)
			ritual(K)
			K.face("Sam", "smile", 0); K.face("Wren", "smile", 0)
		end,
		run = function(K, S) passers(K, S.dur) end,
		beats = {
			-- "after that"
			{frame = "wide", actors = {"Sam", "Wren"}, dist = 1.2},
			-- "it was our thing"
			{frame = "medium", actors = {"Sam", "Wren"}},
			-- "every morning at the gate": the arch sign from the street side, kids walking in under it, the two of them
			-- inside (from the yard side the lens was blocked, and Sam and Wren stood in its way)
			{frame = "insert", at = V(176.5, 7, 35), from = V(-1, 0.12, 0), span = 9},
		},
	},

	-- 16: "Finders keepers?" (Wren steps up to Sam in silence, then asks)
	[16] = {
		look = "day",
		setup = function(K, S)
			stage(K, "Sam", "Wren", "Kid1", "Kid2")
			trunk(K, 0); lamps(K, false)
			ritual(K)
			K.place("Wren", V(186, 1, 40.2), V(186, 1, 33.5))
			K.face("Sam", "smile", 0)
		end,
		run = function(K, S)
			passers(K, S.dur)
			go(K, "Wren", V(186, 1, 37.5), 2.2)
			say(K, S, "Wren", 2.05, 1.25)
		end,
		beats = {
			-- the pause: she walks up to him
			{frame = "full", actors = {"Sam", "Wren"}},
			-- "Finders keepers?"
			{frame = "close", actor = "Wren", angle = "ots"},
		},
	},

	-- 17: "Losers weepers."
	[17] = {
		look = "day",
		setup = function(K, S)
			stage(K, "Sam", "Wren", "Kid1", "Kid2")
			trunk(K, 0); lamps(K, false)
			ritual(K)
			K.face("Sam", "smile", 0)
		end,
		run = function(K, S)
			passers(K, S.dur)
			say(K, S, "Sam", 0.12, 1.4)
		end,
		beats = {
			-- pinned 3/4 on his (cheated) facing: the ots / 3/4 presets put Wren's back over half the frame
			{frame = "insert", at = {actor = "Sam", off = V(0.15, 0.3, 0.2)}, from = V(0.6, 0.05, 0.8), span = 4.1},
		},
	},
}
