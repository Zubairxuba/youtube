-- "The Mailbox Flag" (all 41 lines, 1:44). Birch Street in daylight. MOOD TRACK: calm (1-10) -> uneasy (11-21) -> scare (22-34) -> calm morning (35-39) -> aftermath (40-41).
-- Rules used: no extra lights; `blend` only on lines that do not set clock/interior/cloud; every line stages itself; actors face the road so the camera lands on the open road side.
local V3 = Vector3.new
local RS = game:GetService("ReplicatedStorage")
local MBX = require(RS:WaitForChild("MBX"))
local cue = MBX.cue

local ROAD = -70
local X = -53.5                         -- actors stand on the near sidewalk, facing the road (-X)
local SAMZ, LEOZ = 15.5, -3.6           -- Sam's box is at z 12.5, Leo's at z -8.5: actors stand 3 / 2.5 studs aside so inserts stay clear
local DOWN, UP = math.pi / 2, 0

local function stage(K, at, o)
	o = o or {}
	for _, c in ipairs(workspace.FX:GetChildren()) do if not (o.keep and table.find(o.keep, c.Name)) then c:Destroy() end end
	MBX.reset(); MBX.tongs(false)
	local names = {}
	for who in pairs(at) do names[#names + 1] = who end
	K.only(table.unpack(names))
	for who, p in pairs(at) do K.place(who, V3(p[1] or X, 0, p[2]), V3(ROAD, 0, p[3] or p[2])) end
	for n, up in pairs(o.flags or {}) do MBX.applyFlag(MBX.box(n), up and UP or DOWN) end
	for _, n in ipairs(o.open or {}) do MBX.applyDoor(MBX.box(n), math.rad(100)) end
	for _, n in ipairs(o.stamped or {}) do local t = MBX.box(n).Door.StampGui.Stamp; t.TextTransparency = 0; t.UIStroke.Transparency = 0 end
end

local function setText(p, t) local g = p and p:FindFirstChildOfClass("SurfaceGui"); if g then g:FindFirstChildOfClass("TextLabel").Text = t end end
local function paper(K, text, pos, name, size)
	local old = workspace.FX:FindFirstChild(name)
	if old then
		old.Size = size or V3(2.4, 3.0, 0.08); old.CFrame = CFrame.lookAt(pos, pos + V3(-1, 0, 0)); old.Transparency = 0; setText(old, text); return old
	end
	local p = K.sign(text, CFrame.lookAt(pos, pos + V3(-1, 0, 0)), size or V3(2.4, 3.0, 0.08),
		{bg = Color3.fromRGB(250, 244, 225), fg = Color3.fromRGB(45, 45, 90), font = Enum.Font.Kalam, glow = true})
	p.Name = name; return p
end
local function clock(K, text, name)
	local old = workspace.FX:FindFirstChild(name or "Clock"); if old then setText(old, text); return old end
	local p = K.sign(text, CFrame.lookAt(V3(-45.5, 6.5, 4), V3(-46.5, 6.5, 4)), V3(4.6, 2.4, 0.2),
		{bg = Color3.fromRGB(252, 250, 245), fg = Color3.fromRGB(200, 30, 30), glow = true})
	p.Name = name or "Clock"; return p
end

-- camera helpers
local function box(n, extra)
	local b = {frame = "insert", focus = "MB_" .. n, from = V3(-1, 0.12, 0), move = "push_in"}
	for k, v in pairs(extra or {}) do b[k] = v end
	return b
end
local function obj(n, extra)
	local b = {frame = "insert", focus = n, from = V3(-1, 0.05, 0), move = "push_in"}
	for k, v in pairs(extra or {}) do b[k] = v end
	return b
end
local function close(a, extra) local b = {frame = "close", actor = a}; for k, v in pairs(extra or {}) do b[k] = v end return b end
local function med(a, extra) local b = {frame = "medium", actor = a}; for k, v in pairs(extra or {}) do b[k] = v end return b end
local function two(extra) local b = {frame = "medium", actors = {"Sam", "Leo"}}; for k, v in pairs(extra or {}) do b[k] = v end return b end
local function rowbox(i, extra) return box("Row" .. i, {from = V3(1, 0.15, 0), move = "push_in"}) end

local SAM_AT, LEO_AT = {X, SAMZ}, {-52.4, LEOZ}   -- Leo stands 4.9 studs along the sidewalk from his box so the pale arm crosses the frame sideways
local function leoHand()
	local leo = workspace.Cast:FindFirstChild("Leo"); local h = leo and (leo:FindFirstChild("RightHand") or leo:FindFirstChild("HumanoidRootPart"))
	return h and h.Position or V3(X, 3.5, LEOZ)
end
-- stage() clears FX every line, so lines 24-31 re-create the pale arm at full length (pull = squeezing)
local function armOn(pull) workspace:SetAttribute("PaleArmPull", pull or nil); MBX.arm("Leo", leoHand, 0) end
local CALM = {look = "calm", clock = 15.0}
local function L(t, extra) for k, v in pairs(extra or {}) do t[k] = v end return t end

return {
	-- story-first set (Director hides every other Set piece at Play start)
	SET_KEEP = {"Road", "Sidewalk", "Path", "SidewalkFar", "House", "House3", "House4", "ForSale", "Fence", "Mailboxes", "Backdrop"},

	---------------------------------------------------------------- 1 HOOK: the rule + the danger (cold open: the flag snaps up, the little door creaks open)
	[1] = L({
		beat = "hook",
		setup = function(K, S) stage(K, {Sam = SAM_AT, Kid1 = {X, -24}, Kid4 = {X, -29}}) end,   -- kids pre-staged for line 2
		run = function(K, S)
			S.at(0.2, function() MBX.flag("Sam", true, 0.18) end)
			S.at(0.65, function() MBX.door("Sam", true, 0.7) end)
			cue(K, S, "Sam", 3.0, "disagree", "worried")
			S.at(4.4, function() paper(K, "Sam", V3(-51.8, 5.5, 12.5), "HandNote", V3(2.0, 2.6, 0.08)) end)
		end,
		beats = {
			box("Sam", {move_strength = 0.3}),                       -- 1.1 on birch street (the flag, the door)
			box("Sam", {from = V3(-1, 0.45, 0.5)}),                  -- 1.2 if your mailbox flag is up and you didn't raise it
			close("Sam", {angle = "low"}),                           -- 1.3 never open the box
			obj("HandNote", {from = V3(-1, 0.05, 0)}),               -- 1.4 the letter inside is in your own handwriting
			{frame = "wide", actor = "Sam", move = "pull_out"},      -- 1.5 you must obey it by sunset
		},
	}, CALM),

	---------------------------------------------------------------- 2 So every kid walks past their mailbox with both hands in their pockets
	[2] = L({
		setup = function(K, S) stage(K, {Kid1 = {X, -24}, Kid4 = {X, -29}}) end,
		run = function(K, S) K.pose("Kid1", "pockets", 0.05); K.pose("Kid4", "pockets", 0.05);
			K.walk("Kid1", V3(X, 0, 14), 7); K.walk("Kid4", V3(X, 0, 9), 7)
			cue(K, S, "Kid1", 0.1, nil, "worried"); cue(K, S, "Kid4", 0.1, nil, "neutral")
		end,
		beats = {
			{frame = "full", actors = {"Kid1", "Kid4"}, move = "track"},       -- 2.1 so every kid walks past their mailbox
			{frame = "medium", actor = "Kid1", move = "track", angle = "low"}, -- 2.2 with both hands in their pockets
		},
	}, CALM),

	---------------------------------------------------------------- 3 Even Mr. Hale, the mailman, delivers with tongs
	[3] = L({
		setup = function(K, S) stage(K, {Hale = {X, 17}}); MBX.tongs(true) end,
		run = function(K, S)
			cue(K, S, "Hale", 0.2, "point2", "worried")
			cue(K, S, "Hale", 1.2, "agree", "grimace")
		end,
		beats = {
			med("Hale", {angle = "three_quarter"}),                -- 3.1 even mr hale
			{frame = "full", actor = "Hale", angle = "low"},       -- 3.2 the mailman delivers with tongs
		},
	}, CALM),

	---------------------------------------------------------------- 4 Mrs. Okafor checks her flag from the porch. Twice a day.
	[4] = L({
		setup = function(K, S) stage(K, {Okafor = {X, 89}}) end,
		run = function(K, S)
			cue(K, S, "Okafor", 0.2, "point2", "suspicious")
			cue(K, S, "Okafor", 1.6, "agree", "stare")
		end,
		beats = {
			close("Okafor", {angle = "three_quarter"}),            -- 4.1 mrs okafor checks her flag from the
			box("Okafor"),                                          -- 4.2 porch, twice a day
		},
	}, CALM),

	---------------------------------------------------------------- 5 Since 1991, nine kids have opened one.
	[5] = L({
		setup = function(K, S)
			stage(K, {})
			local s = K.sign("SINCE 1991", CFrame.lookAt(V3(-88.5, 5.2, 58), V3(-87.5, 5.2, 58)), V3(5.2, 2.2, 0.2), {bg = Color3.fromRGB(252, 250, 245), fg = Color3.fromRGB(200, 30, 30), glow = true})
			s.Name = "SinceSign"
		end,
		beats = {
			obj("SinceSign", {from = V3(1, 0.05, 0)}),                          -- 5.1 since 1991
			{frame = "insert", focus = "MB_Row3", from = V3(1, 0.15, 0), span = 26, move = "pull_out"},   -- 5.2 nine kids have opened one (the row)
		},
	}, CALM),

	---------------------------------------------------------------- 6 Their mailboxes still stand on Birch Street, stamped in red: RETURN TO SENDER
	[6] = L({
		setup = function(K, S) stage(K, {}) end,
		beats = {
			{frame = "insert", focus = "MB_Row2", from = V3(1, 0.12, 0), span = 22, move = "track"},   -- 6.1 their mailboxes still stand
			rowbox(4, {move_strength = 0.25}),                                                              -- 6.2 stamped in red: return to sender
		},
	}, CALM),

	---------------------------------------------------------------- 7 The houses behind them are empty. The lawns are always mowed.
	[7] = L({
		setup = function(K, S) stage(K, {}) end,
		beats = {
			{frame = "insert", at = V3(-104, 7, 64), from = V3(1, 0.1, 0), span = 40, move = "push_in"},   -- 7.1 the houses behind them are empty
			{frame = "insert", at = V3(-100, 2, 54.5), from = V3(1, 0.3, 0), span = 18, move = "pull_out"}, -- 7.2 the lawns are always mowed
		},
	}, CALM),

	---------------------------------------------------------------- 8 My best friend Leo thought it was all a joke
	[8] = L({
		setup = function(K, S) stage(K, {Sam = {X, 0}, Leo = {X, -6}}) end,
		run = function(K, S)
			cue(K, S, "Leo", 0.3, "haha", "laugh"); cue(K, S, "Sam", 0.3, "shrug", "worried")
		end,
		beats = {two({angle = "three_quarter"})},
	}, CALM),

	---------------------------------------------------------------- 9 He mailed himself fake letters in his curly handwriting. "Dear Leo, you are awesome."
	[9] = L({
		setup = function(K, S)
			stage(K, {Leo = LEO_AT})
			paper(K, "Dear Leo,\nyou are\nawesome.", V3(-45.5, 5.5, 0), "FakeLetter")
		end,
		run = function(K, S)
			cue(K, S, "Leo", 0.2, "agree", "glee"); cue(K, S, "Leo", 2.5, "haha", "laugh")
		end,
		beats = {
			close("Leo", {angle = "three_quarter"}),                -- 9.1 he mailed himself fake letters in his curly
			obj("FakeLetter", {from = V3(-1, 0.05, 0.1)}),           -- 9.2 handwriting
			obj("FakeLetter", {move = "tilt_up"}),                   -- 9.3 dear leo you are awesome
		},
	}, CALM),

	---------------------------------------------------------------- 10 "Relax, Sam. It's probably a coupon."
	[10] = L({
		setup = function(K, S) stage(K, {Sam = {X, 0}, Leo = {X, -6}}) end,
		run = function(K, S)
			cue(K, S, "Leo", 0.1, "shrug", "smirk", 1.6); cue(K, S, "Sam", 0.8, "disagree", "worried")
		end,
		beats = {
			close("Leo", {angle = "three_quarter"}),                -- 10.1 relax sam
			two({angle = "ots"}),                                    -- 10.2 it's probably a coupon
		},
	}, CALM),

	---------------------------------------------------------------- 11 Monday morning, Leo's flag was up.   (calm -> uneasy, melting in)
	[11] = {
		look = "uneasy", blend = 1.5,
		setup = function(K, S) stage(K, {Sam = {X, 0}, Leo = LEO_AT}, {flags = {Leo = false}}) end,
		run = function(K, S) S.at(1.1, function() MBX.flag("Leo", true, 0.18) end) end,
		beats = {box("Leo", {move_strength = 0.3})},     -- 11.1 monday morning leo's flag was up
	},

	---------------------------------------------------------------- 12 Bright red. Straight up. Nobody near it.
	[12] = {
		look = "uneasy",
		setup = function(K, S) stage(K, {}, {flags = {Leo = true}}) end,
		beats = {
			box("Leo", {from = V3(-1, 0.04, 0.35), move_strength = 0.2}),         -- 12.1 bright red, straight up (low, against the sky)
			box("Leo", {from = V3(-1, 0.25, 0), dist = 2.4, move = "pull_out"}),    -- 12.2 nobody near it (the empty street)
		},
	},

	---------------------------------------------------------------- 13 "Leo. Don't touch it."
	[13] = {
		look = "uneasy", beat = "clue",
		setup = function(K, S) stage(K, {Sam = {X, 0}, Leo = LEO_AT}, {flags = {Leo = true}}) end,
		run = function(K, S) cue(K, S, "Sam", 0.1, "disagree", "scared", 1.2) end,
		beats = {close("Sam", {angle = "low"})},
	},

	---------------------------------------------------------------- 14 "It's my own handwriting, Sam. How bad can it be?"
	[14] = {
		look = "uneasy",
		setup = function(K, S) stage(K, {Sam = {X, 0}, Leo = LEO_AT}, {flags = {Leo = true}}) end,
		run = function(K, S)
			cue(K, S, "Leo", 0.1, "shrug", "smirk", 1.0)
			S.at(1.2, function() K.face("Leo", "smirk", 0.2); K.walk("Leo", V3(-52.4, 0, LEOZ), 4) end)
		end,
		beats = {
			close("Leo", {angle = "three_quarter"}),   -- 14.1 it's my own handwriting
			med("Leo", {angle = "low"}),                -- 14.2 sam, how bad can it be
		},
	},

	---------------------------------------------------------------- 15 The little door squeaked open. One folded note.
	[15] = {
		look = "uneasy",
		setup = function(K, S)
			stage(K, {Leo = {-52.4, LEOZ, -8.5}}, {flags = {Leo = true}})
			paper(K, "", V3(-51.9, 5.6, -8.5), "Note", V3(1.1, 1.4, 0.05)); workspace.FX.Note.Transparency = 1
		end,
		run = function(K, S)
			S.at(0.15, function() MBX.door("Leo", true, 0.6) end)
			S.at(1.3, function() local n = workspace.FX:FindFirstChild("Note"); if n then n.Transparency = 0; setText(n, "") end end)
			cue(K, S, "Leo", 0.1, "tilt", "uhoh")
		end,
		beats = {
			box("Leo", {from = V3(-1, 0.1, 0.25)}),   -- 15.1 the little door squeaked open
			obj("Note", {move_strength = 0.2}),        -- 15.2 one folded note
		},
	},

	---------------------------------------------------------------- 16 In Leo's curly letters: "Raise Sam's flag."
	[16] = {
		look = "uneasy", beat = "clue",
		setup = function(K, S)
			stage(K, {Leo = {-52.4, LEOZ, -8.5}}, {flags = {Leo = true}, open = {"Leo"}, keep = {"Note"}})
			paper(K, "Raise\nSam's\nflag.", V3(-51.9, 5.6, -8.5), "Note", V3(2.0, 2.6, 0.05))
		end,
		beats = {
			obj("Note", {from = V3(-1, 0.05, 0.12)}),   -- 16.1 in leo's curly letters
			obj("Note", {move = "tilt_up"}),             -- 16.2 raise sam's flag
		},
	},

	---------------------------------------------------------------- 17 Leo went pale. "It wants me to raise yours."
	[17] = {
		look = "uneasy",
		setup = function(K, S) stage(K, {Sam = {X, 0}, Leo = LEO_AT}, {flags = {Leo = true}, open = {"Leo"}}) end,
		run = function(K, S)
			cue(K, S, "Leo", 0.1, "cower", "scared"); cue(K, S, "Leo", 1.1, "point2", "worried", 1.1); cue(K, S, "Sam", 1.0, "confused", "worried")
		end,
		beats = {
			close("Leo", {angle = "three_quarter"}),   -- 17.1 leo went pale
			two({angle = "three_quarter"}),             -- 17.2 it wants me to raise yours
		},
	},

	---------------------------------------------------------------- 18 "Then don't."
	[18] = {
		look = "uneasy",
		setup = function(K, S) stage(K, {Sam = {X, 0}, Leo = LEO_AT}, {flags = {Leo = true}, open = {"Leo"}, keep = {"Clock"}}); clock(K, "SUNSET\n6:52", "Clock") end,
		run = function(K, S) cue(K, S, "Sam", 0.05, "disagree", "angry", 0.8) end,
		beats = {close("Sam", {angle = "eye_level"})},
	},

	---------------------------------------------------------------- 19 "By sunset, Sam. Or the box keeps me."
	[19] = {
		look = "uneasy",
		setup = function(K, S)
			stage(K, {Sam = {X, 0}, Leo = LEO_AT}, {flags = {Leo = true}, open = {"Leo"}, keep = {"Clock"}})
			clock(K, "SUNSET\n6:52", "Clock")
		end,
		run = function(K, S) cue(K, S, "Leo", 0.1, "sad", "scared", 1.2) end,
		beats = {
			obj("Clock", {from = V3(-1, 0.05, 0)}),   -- 19.1 by sunset
			close("Leo", {angle = "low"}),             -- 19.2 sam, or the box keeps me
		},
	},

	---------------------------------------------------------------- 20 We sat on his curb. The sun sank. Four fifteen. Five thirty. Six forty.
	[20] = {
		look = "uneasy",
		setup = function(K, S)
			stage(K, {Sam = {X, 1.5}, Leo = LEO_AT}, {flags = {Leo = true}, open = {"Leo"}, keep = {"Clock"}})
			clock(K, "4:15", "Clock")
			K.tweenTime(15.2, 16.4, 3.4)
		end,
		run = function(K, S)
			cue(K, S, "Sam", 0.1, "bored", "worried"); cue(K, S, "Leo", 0.1, "bored", "worried")
			S.at(2.2, function() setText(workspace.FX:FindFirstChild("Clock"), "5:30") end)
			S.at(2.85, function() setText(workspace.FX:FindFirstChild("Clock"), "6:40") end)
		end,
		beats = {
			two({angle = "three_quarter"}),                            -- 20.1 we sat on his curb
			obj("Clock", {from = V3(-1, 0.05, 0)}),                    -- 20.2 the sun sank. four fifteen
			obj("Clock", {from = V3(-1, 0.05, 0), move_strength = 0.3}), -- 20.3 five thirty, six forty
		},
	},

	---------------------------------------------------------------- 21 His hand kept twitching toward my mailbox. He sat on it.
	[21] = {
		look = "uneasy", clock = 16.5,
		setup = function(K, S) stage(K, {Leo = LEO_AT}, {flags = {Leo = true}, open = {"Leo"}, keep = {"Clock"}}) end,
		run = function(K, S)
			cue(K, S, "Leo", 0.1, "sneaky", "worried"); cue(K, S, "Leo", 1.4, "shy", "grimace")
		end,
		beats = {{frame = "full", actor = "Leo", angle = "three_quarter", move = "push_in", move_strength = 0.2}},
	},

	---------------------------------------------------------------- 22 At six fifty-two, the box door swung wide open.   (uneasy -> scare)
	[22] = {
		look = "scare", blend = 1.2,
		setup = function(K, S)
			stage(K, {Leo = LEO_AT}, {flags = {Leo = true}, keep = {"Clock"}})
			clock(K, "6:52", "Clock")
		end,
		run = function(K, S)
			S.at(1.05, function() MBX.door("Leo", true, 0.25) end)
			cue(K, S, "Leo", 0.1, "cower", "scared")
		end,
		beats = {
			obj("Clock", {from = V3(-1, 0.05, 0), move = "hold"}),     -- 22.1 at six fifty-two
			box("Leo", {from = V3(-1, 0.1, 0.2), move = "snap_zoom"}),   -- 22.2 the box door swung wide open
		},
	},

	---------------------------------------------------------------- 23 A long pale arm slid out and wrapped around Leo's sleeve.
	[23] = {
		look = "scare",
		setup = function(K, S) stage(K, {Leo = LEO_AT}, {flags = {Leo = true}, open = {"Leo"}}) end,
		run = function(K, S) S.at(1.4, function() K.pose("Leo", "flinch", 0.2) end);
			S.at(0.1, function() workspace:SetAttribute("PaleArmPull", nil); MBX.arm("Leo", leoHand, 1.1) end)
			cue(K, S, "Leo", 1.4, "cower", "shocked")
		end,
		beats = {
			box("Leo", {from = V3(-1, 0.18, 0.35), move_strength = 0.2}),   -- 23.1 a long pale arm slid out and wrapped
			med("Leo", {angle = "low"}),                                     -- 23.2 around leo's sleeve
		},
	},

	---------------------------------------------------------------- 24 "SAM!"
	[24] = {
		look = "scare", beat = "scare",
		setup = function(K, S) stage(K, {Leo = LEO_AT}, {flags = {Leo = true}, open = {"Leo"}}); armOn(false) end,
		run = function(K, S) K.pose("Leo", "reach", 0.12); cue(K, S, "Leo", 0.0, "louder", "shocked", 0.9) end,
		beats = {close("Leo", {angle = "eye_level"})},
	},

	---------------------------------------------------------------- 25 My flag was ten steps away. One push, and he'd be free.
	[25] = {
		look = "scare",
		setup = function(K, S) stage(K, {Sam = {X, SAMZ}, Leo = LEO_AT}, {flags = {Leo = true, Sam = false}}); armOn(false) end,
		run = function(K, S) S.at(0.4, function() K.pose("Sam", "lookback", 0.3) end); K.pose("Leo", "flinch", 0.05); cue(K, S, "Sam", 0.4, "confused", "worried"); cue(K, S, "Sam", 1.7, "point2", "scared") end,
		beats = {
			box("Sam", {from = V3(-1, 0.1, 0.2), move_strength = 0.2}),   -- 25.1 my flag was ten steps away
			med("Sam", {angle = "three_quarter"}),                         -- 25.2 one push, and he'd be free
		},
	},

	---------------------------------------------------------------- 26 I ran to him instead, and pulled.
	[26] = {
		look = "scare",
		setup = function(K, S) stage(K, {Sam = {X, SAMZ}, Leo = LEO_AT}, {flags = {Leo = true}, open = {"Leo"}}); armOn(false) end,
		run = function(K, S) K.pose("Leo", "flinch", 0.05); S.at(1.4, function() K.pose("Sam", "pull", 0.15) end);
			K.walk("Sam", V3(X, 0, 1.5), 14)
			S.at(1.45, function() K.face("Sam", "angry", 0.15) end)
		end,
		beats = {
			{frame = "full", actor = "Sam", move = "track"},          -- 26.1 i ran to him instead
			two({angle = "three_quarter", move = "push_in"}),          -- 26.2 and pulled
		},
	},

	---------------------------------------------------------------- 27 "Let go, Sam! It'll take you too!"
	[27] = {
		look = "scare",
		setup = function(K, S) stage(K, {Sam = {X, 1.5}, Leo = LEO_AT}, {flags = {Leo = true}, open = {"Leo"}}); armOn(false) end,
		run = function(K, S) K.pose("Sam", "pull", 0.05); K.pose("Leo", "flinch", 0.05); cue(K, S, "Leo", 0.1, "louder", "scared", 2.0); cue(K, S, "Sam", 0.1, "tantrum", "angry") end,
		beats = {
			close("Leo", {angle = "three_quarter"}),   -- 27.1 let go
			two({angle = "ots"}),                       -- 27.2 sam, it'll take you too
		},
	},

	---------------------------------------------------------------- 28 "No."
	[28] = {
		look = "scare",
		setup = function(K, S) stage(K, {Sam = {X, 1.5}, Leo = LEO_AT}, {flags = {Leo = true}, open = {"Leo"}}); armOn(false) end,
		run = function(K, S) K.pose("Sam", "pull", 0.05); cue(K, S, "Sam", 0.0, "disagree", "angry", 0.6) end,
		beats = {close("Sam", {angle = "low"})},
	},

	---------------------------------------------------------------- 29 The sun touched the rooftops. The arm squeezed tighter.
	[29] = {
		look = "scare",
		setup = function(K, S)
			stage(K, {Sam = {X, 1.5}, Leo = LEO_AT}, {flags = {Leo = true}, open = {"Leo"}})
			K.tweenTime(16.3, 17.2, 2.7)
			armOn(true)
		end,
		run = function(K, S) K.pose("Sam", "pull", 0.05); K.pose("Leo", "flinch", 0.05);
			S.at(0.0, function() workspace:SetAttribute("PaleArmPull", true) end)
			cue(K, S, "Leo", 1.7, "cower", "grimace"); cue(K, S, "Sam", 1.7, "tantrum", "scared")
		end,
		beats = {
			{frame = "wide", actors = {"Sam", "Leo"}, angle = "low", move = "pull_out"},   -- 29.1 the sun touched the rooftops
			obj("PaleArm", {from = V3(-1, 0.3, 0.5), move_strength = 0.3}),                -- 29.2 the arm squeezed tighter
		},
	},

	---------------------------------------------------------------- 30 Then Leo smiled. The calmest I've ever seen him.
	[30] = {
		look = "uneasy", blend = 0.8,   -- the storm eases while Leo smiles (his face must read on the twist)
		setup = function(K, S) stage(K, {Sam = {X, 1.5}, Leo = LEO_AT}, {flags = {Leo = true}, open = {"Leo"}}); armOn(true) end,
		run = function(K, S) K.pose("Sam", "pull", 0.05); cue(K, S, "Leo", 0.0, "idle", "glee"); cue(K, S, "Leo", 1.0, "agree", "glee"); cue(K, S, "Sam", 0.2, "idle", "worried") end,
		beats = {
			close("Leo", {angle = "eye_level"}),                             -- 30.1 then leo smiled
			{frame = "extreme", actor = "Leo", angle = "eye_level", move = "push_in", move_strength = 0.12},   -- 30.2 the calmest i've ever seen him
		},
	},

	---------------------------------------------------------------- 31 "Hands in your pockets, Sam."   (THE TWIST: the callback)
	[31] = {
		look = "uneasy", beat = "twist",
		setup = function(K, S) stage(K, {Sam = {X, 1.5}, Leo = LEO_AT}, {flags = {Leo = true}, open = {"Leo"}}); armOn(true) end,
		run = function(K, S) K.pose("Sam", "pull", 0.05); cue(K, S, "Leo", 0.0, "agree", "glee", 0.95) end,
		beats = {close("Leo", {angle = "dutch"})},
	},

	---------------------------------------------------------------- 32 He shoved me back. The door slammed. The flag dropped.
	[32] = {
		look = "scare",
		setup = function(K, S) stage(K, {Sam = {X, 1.5}, Leo = LEO_AT}, {flags = {Leo = true}, open = {"Leo"}}); armOn(true) end,
		run = function(K, S) K.pose("Sam", "pull", 0.05); S.at(0.1, function() K.pose("Leo", "shove", 0.12) end); S.at(0.4, function() K.pose("Sam", "flinch", 0.15) end);
			cue(K, S, "Leo", 0.1, "getout", "grimace"); cue(K, S, "Sam", 0.35, "cower", "shocked")
			S.at(0.5, function() K.walk("Sam", V3(X, 0, 5.5), 9) end)
			S.at(1.05, function()
				MBX.door("Leo", false, 0.1); K.offstage("Leo")
				local a = workspace.FX:FindFirstChild("PaleArm"); if a then a:Destroy() end
				local h = workspace.FX:FindFirstChild("PaleHand"); if h then h:Destroy() end
			end)
			S.at(1.95, function() MBX.flag("Leo", false, 0.35) end)
		end,
		beats = {
			two({angle = "low"}),                                         -- 32.1 he shoved me back
			box("Leo", {from = V3(-1, 0.1, 0.25), move = "snap_zoom"}),     -- 32.2 the door slammed
			box("Leo", {from = V3(-1, 0.15, 0.55), move_strength = 0.25}),  -- 32.3 the flag dropped
		},
	},

	---------------------------------------------------------------- 33 A red stamp bloomed on the lid: "RETURN TO SENDER."
	[33] = {
		look = "scare",
		setup = function(K, S) stage(K, {}, {flags = {Leo = false}}) end,
		run = function(K, S) S.at(0.55, function() MBX.stamp("Leo", true, 0.55) end) end,
		beats = {
			box("Leo", {from = V3(-1, 0.12, 0.3), move_strength = 0.2}),           -- 33.1 a red stamp bloomed on the lid
			box("Leo", {from = V3(-1, 0.05, 0.05), dist = 0.55, move_strength = 0.25}), -- 33.2 return to sender
		},
	},

	---------------------------------------------------------------- 34 Nobody on Birch Street asked where he went. They already knew.
	[34] = {
		look = "scare",
		setup = function(K, S)
			stage(K, {Sam = {X, 2.5}, Okafor = {X, -14}, Hale = {X, -22}}, {stamped = {"Leo"}})
		end,
		run = function(K, S)
			cue(K, S, "Okafor", 0.3, "sad", "sad"); cue(K, S, "Hale", 0.3, "sad", "grimace"); cue(K, S, "Sam", 0.3, "cower", "sad")
		end,
		beats = {
			{frame = "wide", actors = {"Sam", "Okafor", "Hale"}, angle = "three_quarter"},    -- 34.1 nobody on birch street asked where he went
			close("Okafor", {angle = "three_quarter"}),                                -- 34.2 they already knew
		},
	},

	---------------------------------------------------------------- 35 The next morning, my flag was up.   (a bright morning)
	[35] = {
		look = "calm", blend = 2.0,
		setup = function(K, S) stage(K, {Sam = {X, SAMZ}}, {flags = {Sam = false}, stamped = {"Leo"}}) end,
		run = function(K, S) S.at(0.5, function() MBX.flag("Sam", true, 0.2) end) end,
		beats = {box("Sam", {move_strength = 0.3})},      -- 35.1 the next morning my flag was up
	},

	---------------------------------------------------------------- 36 I didn't touch it. I stood there with both hands in my pockets.
	[36] = {
		look = "calm",
		setup = function(K, S) stage(K, {Sam = {X, SAMZ}}, {flags = {Sam = true}, stamped = {"Leo"}}) end,
		run = function(K, S) S.at(0.9, function() K.pose("Sam", "pockets", 0.35) end); cue(K, S, "Sam", 0.1, "shy", "worried"); cue(K, S, "Sam", 1.2, "shy", "scared") end,
		beats = {
			close("Sam", {angle = "three_quarter"}),                  -- 36.1 i didn't touch it
			med("Sam", {angle = "low", move = "push_in"}),             -- 36.2 i stood there with both hands in my pockets
		},
	},

	---------------------------------------------------------------- 37 A note slid out under the little door. Curly letters. Not mine.
	[37] = {
		look = "calm",
		setup = function(K, S)
			stage(K, {Sam = {X, SAMZ}}, {flags = {Sam = true}, stamped = {"Leo"}})
			paper(K, "Dear Sam,\nyou are\nawesome.", V3(-51.6, 5.4, 12.5), "NoteS", V3(2.0, 2.6, 0.05)); workspace.FX.NoteS.Transparency = 1
		end,
		run = function(K, S)
			S.at(0.35, function() local n = workspace.FX:FindFirstChild("NoteS"); if n then n.Transparency = 0 end end)
			cue(K, S, "Sam", 0.1, "shy", "worried")
		end,
		beats = {
			box("Sam", {from = V3(-1, 0.05, 0.2)}),                  -- 37.1 a note slid out under the little door
			obj("NoteS", {from = V3(-1, 0.05, 0.1)}),                 -- 37.2 curly letters, not mine
		},
	},

	---------------------------------------------------------------- 38 "Dear Sam, you are awesome. Don't open anything. I'm still holding the door. Leo."
	[38] = {
		look = "calm", beat = "clue",
		setup = function(K, S)
			stage(K, {Sam = {X, SAMZ}}, {flags = {Sam = true}, stamped = {"Leo"}, keep = {"NoteS"}})
			paper(K, "Dear Sam,\nyou are\nawesome.", V3(-51.6, 5.4, 12.5), "NoteS", V3(2.0, 2.6, 0.05))
		end,
		run = function(K, S)
			S.at(1.4, function() setText(workspace.FX:FindFirstChild("NoteS"), "Don't open\nanything.") end)
			S.at(2.2, function() setText(workspace.FX:FindFirstChild("NoteS"), "I'm still\nholding the\ndoor. -Leo") end)
		end,
		beats = {
			obj("NoteS", {move = "tilt_up"}),            -- 38.1 dear sam, you are awesome
			obj("NoteS", {move_strength = 0.2}),         -- 38.2 don't open anything
			obj("NoteS", {move_strength = 0.3}),         -- 38.3 i'm still holding the door, leo
		},
	},

	---------------------------------------------------------------- 39 I never opened the box. A new note comes every morning.
	[39] = {
		look = "calm",
		setup = function(K, S) stage(K, {Sam = {X, SAMZ}}, {flags = {Sam = true}, stamped = {"Leo"}}) end,
		run = function(K, S) cue(K, S, "Sam", 0.1, "disagree", "sad"); cue(K, S, "Sam", 1.6, "idle", "worried") end,
		beats = {
			close("Sam", {angle = "three_quarter"}),                 -- 39.1 i never opened the box
			box("Sam", {from = V3(-1, 0.1, 0.4), move = "pull_out"}),  -- 39.2 a new note comes every morning
		},
	},

	---------------------------------------------------------------- 40 So on Birch Street, never open the box. Even if the handwriting belongs to your best friend.   (calm -> aftermath)
	[40] = {
		look = "aftermath", blend = 2.5,
		setup = function(K, S)
			stage(K, {Sam = {X, SAMZ}, Kid1 = {X, -10}, Kid4 = {X, -15}}, {flags = {Sam = true}, stamped = {"Leo"}})
		end,
		run = function(K, S) K.pose("Kid1", "pockets", 0.05); K.pose("Kid4", "pockets", 0.05); K.pose("Sam", "pockets", 0.05);
			K.walk("Kid1", V3(X, 0, 30), 7); K.walk("Kid4", V3(X, 0, 26), 7)
			cue(K, S, "Sam", 0.2, "idle", "worried")
		end,
		beats = {
			{frame = "wide", actors = {"Sam", "Kid1", "Kid4"}, angle = "three_quarter", move = "pull_out"},   -- 40.1 so on birch street
			box("Sam", {from = V3(-1, 0.1, 0.35)}),                                                    -- 40.2 never open the box
			close("Sam", {angle = "three_quarter", move = "push_in"}),                                -- 40.3 even if the handwriting belongs to your best friend
		},
	},

	---------------------------------------------------------------- 41 Especially then. Hands in your pockets.   (the ending, circular)
	[41] = {
		look = "aftermath", beat = "ending",
		setup = function(K, S)
			stage(K, {Sam = {X, SAMZ}, Kid1 = {X, 2}, Kid4 = {X, -4}}, {flags = {Sam = true}, stamped = {"Leo"}})
		end,
		run = function(K, S) K.pose("Kid1", "pockets", 0.05); K.pose("Kid4", "pockets", 0.05); K.pose("Sam", "pockets", 0.05);
			cue(K, S, "Sam", 0.1, "idle", "stare")
			S.at(1.8, function() K.walk("Sam", V3(X, 0, 30), 5); K.walk("Kid1", V3(X, 0, 30), 6); K.walk("Kid4", V3(X, 0, 30), 6) end)
		end,
		beats = {
			close("Sam", {angle = "eye_level", move = "push_in"}),                              -- 41.1 especially then
			{frame = "wide", actors = {"Sam", "Kid1", "Kid4"}, move = "pull_out"},              -- 41.2 hands in your pockets
		},
	},
}
