-- "The Spare Key" (all 42 lines, 1:51). Hook = the Copy in the yellow door (Nine Birch). Shop interior (KeyShop at 160,-380) for lines 2-17, 40, 42a; Birch Street + the Nine Birch facade for the rest.
-- MOOD TRACK: uneasy (1) -> calm shop (2-10) -> uneasy (11-23) -> scare (24-34) -> calm morning (36-37) -> uneasy/aftermath (38-42).
-- Staging rule: people face the lens (shop: Okafor behind the counter facing the room, kids in front facing the room; street: everyone faces the street, -X).
local V3 = Vector3.new
local RS = game:GetService("ReplicatedStorage")
local KEY = require(RS:WaitForChild("KEY"))

local O = KEY.SHOP
local function SP(x, z) return O + V3(x, 0, z) end                 -- shop-local to world
local OKA, SAMS, JUNOS = SP(0.6, -7.2), SP(2.9, 1.2), SP(6.9, 1.2)
local function room(p) return V3(p.X, 0, O.Z + 12) end              -- look point: toward the room (+Z), so the camera lands in the room
local PJ, PS, PCOPY = V3(-34.3, 0, 65.2), V3(-34.3, 0, 61.0), V3(-30.8, 0, 68)   -- porch: Juno, Sam, the copy in the doorway
local HALLC, HALLS = V3(-26.5, 0, 68), V3(-24.0, 0, 68)
local function st(p) return V3(-62, 0, p.Z) end                      -- look point: toward the street (-X)
local TAG9, TAG12 = "Nine Birch Street. JUNO.", "Twelve Birch Street. SAM."

local function stage(K, at, o)
	o = o or {}
	for _, c in ipairs(workspace.FX:GetChildren()) do if not (o.keep and table.find(o.keep, c.Name)) then c:Destroy() end end
	KEY.machine(o.machine and true or false)
	KEY.door(o.door and true or false, 0)
	KEY.house(o.house or "9", o.house == "12" and KEY.WOOD or KEY.YELLOW)
	KEY.lockKey(o.lock)
	local names = {}
	for who in pairs(at) do names[#names + 1] = who end
	K.only(table.unpack(names))
	for who, p in pairs(at) do K.place(who, p[1], p[2]) end
	if o.interior then K.interior() end
end
local function shop(K, at, o) o = o or {}; stage(K, at, o) end   -- open-top room under the day sun: no K.interior (it dropped the average brightness to 76)
local function cue(K, S, who, t, anim, face, say, pose)
	S.at(math.max(0, t), function()
		if anim then K.anim(who, anim, 0.15) end
		if face then K.face(who, face, 0.25) end
		if say then K.talk(who, say) end
		if pose then K.pose(who, pose ~= "none" and pose or nil, 0.3) end
	end)
end
local function walk(K, S, t, who, to, speed) S.at(t, function() task.spawn(K.walk, who, to, speed or 7) end) end

-- camera helpers (beats are plain tables: they also run on the camera client)
local function X(t, extra) for k, v in pairs(extra or {}) do t[k] = v end return t end
local function close(a, e) return X({frame = "close", actor = a}, e) end
local function med(a, e) return X({frame = "medium", actor = a}, e) end
local function two(a, b, e) return X({frame = "medium", actors = {a, b}}, e) end
local function full(a, e) return X({frame = "full", actor = a}, e) end
local function ins(focus, from, e) return X({frame = "insert", focus = focus, from = from, move = "push_in"}, e) end
local function at(pos, from, e) return X({frame = "insert", at = pos, from = from, move = "push_in"}, e) end
local STREET = V3(-1, 0.12, 0)        -- camera side for things on the facade (street = -X)
local ROOM = V3(0, 0.3, 1)            -- camera side for things in the shop (room = +Z)

local function L(t, e) for k, v in pairs(e or {}) do t[k] = v end return t end
local CALM, UNEASY, SCARE, AFTER = {look = "calm"}, {look = "uneasy"}, {look = "scare"}, {look = "aftermath"}

return {
	SET_KEEP = {"Road", "Sidewalk", "SidewalkFar", "Path", "Backdrop", "House3", "BusStop", "KeyShop", "NineBirch"},   -- Sam's House hidden: its brick wall filled the 18.1 walking shot

	---------------------------------------------------------------- 1 HOOK (cold open: the Copy stands in the yellow door)
	[1] = L({beat = "hook",
		setup = function(K, S)
			stage(K, {Copy = {PCOPY, st(PCOPY)}}, {door = true, house = "9"})
			K.pose("Copy", "stiff", 0); K.face("Copy", "creepy", 0); K.anim("Copy", "idle", 0)
		end,
		run = function(K, S)
			S.at(1.0, function() KEY.machine(true) end)
			S.at(1.8, function() KEY.dropKey(TAG9) end)
			S.at(2.55, function() KEY.door(false, 0); K.place("Copy", V3(-28.6, 0, 68), st(PCOPY)); K.pose("Copy", "stiff", 0); KEY.lockKey(TAG9) end)   -- hidden right behind the shut door
			S.at(4.2, function() KEY.door(true, 0) end)                  -- door open exactly at the cut: the copy already stands in the doorway
		end,
		beats = {
			med("Copy", {angle = "low", move = "push_in", move_strength = 0.12}),   -- 1.1 at Birch Street Hardware (the copy in the door)
			ins("Machine", V3(0.25, 0.35, 1), {dist = 1.35}),                                        -- 1.2 the key machine cuts a key nobody
			ins("LockKey", STREET, {dist = 1.8}),                                    -- 1.3 never turn it in your own door
			close("Copy", {angle = 0}),                                               -- 1.4 whoever does is never seen again
		}}, UNEASY),

	---------------------------------------------------------------- 2-7 THE SHOP
	[2] = L({
		setup = function(K, S) shop(K, {Okafor = {OKA, room(OKA)}}, {machine = true}); K.face("Okafor", "smirk", 0) end,
		run = function(K, S) cue(K, S, "Okafor", 0.1, "agree", "smirk") end,
		beats = {
			close("Okafor"),                                          -- 2.1 Mrs. Okafor runs the shop
			ins("Machine", V3(0.35, 0.1, 1), {angle = "low", dist = 1.35}),        -- 2.2 her machine grinds all day
		}}, CALM),
	[3] = L({
		setup = function(K, S) shop(K, {Okafor = {OKA, room(OKA)}}, {machine = true}); K.face("Okafor", "neutral", 0) end,
		run = function(K, S) cue(K, S, "Okafor", 1.6, "agree", "smirk") end,
		beats = {
			ins("KeyWall", ROOM, {move = "push_in", move_strength = 0.15, dist = 0.6}),   -- 3.1 behind her counter hangs every house key
			med("Okafor", {angle = "low"}),                                    -- 3.2 on Birch Street
			ins("HookKey", V3(0, 0.05, 1)),                  -- 3.3 one hook each, one tag
		}}, CALM),
	[4] = L({
		setup = function(K, S) shop(K, {Okafor = {OKA, room(OKA)}}, {machine = true}); K.face("Okafor", "worried", 0) end,
		run = function(K, S) cue(K, S, "Okafor", 0.1, "sneaky", "worried") end,
		beats = {
			med("Okafor", {angle = "high"}),                          -- 4.1 six hooks hang empty
			ins("RT_23", V3(0, 0.05, 1)),                 -- 4.2 only a red tag left
		}}, CALM),
	[5] = L({
		setup = function(K, S) stage(K, {}, {door = false, house = "9", lock = "Three Birch Street. MIA."}) end,
		beats = {
			ins("NB_Door", V3(-1, 0.12, 0.25), {move = "pull_out", dist = 2.4}),   -- 5.1 six front doors on Birch Street
			ins("LockKey", STREET),                                                      -- 5.2 a key sitting in the lock
		}}, CALM),
	[6] = L({
		setup = function(K, S) shop(K, {}, {machine = true}) end,
		beats = { ins("RT_29", V3(0.2, -0.05, 1), {move = "push_in"}) }}, CALM),   -- 6.1 nobody touches the tags
	[7] = L({
		setup = function(K, S) shop(K, {Okafor = {OKA, room(OKA)}}, {machine = true}); K.face("Okafor", "suspicious", 0) end,
		run = function(K, S) cue(K, S, "Okafor", 0.1, "tilt", "suspicious"); cue(K, S, "Okafor", 1.8, "disagree", "worried") end,
		beats = {
			med("Okafor", {angle = "low"}),   -- 7.1 Mrs. Okafor never leaves that machine alone
			close("Okafor"),                  -- 7.2 not even for lunch
		}}, CALM),

	---------------------------------------------------------------- 8-17 JUNO AND THE KEY
	[8] = L({
		setup = function(K, S) shop(K, {Juno = {JUNOS, room(JUNOS)}, Sam = {SAMS, room(SAMS)}}, {machine = false}); K.face("Juno", "smirk", 0) end,
		run = function(K, S) cue(K, S, "Juno", 0.1, "shrug", "smirk"); cue(K, S, "Sam", 0.1, "tilt", "worried") end,
		beats = { close("Juno") }}, CALM),
	[9] = L({
		setup = function(K, S) shop(K, {Juno = {JUNOS, room(JUNOS)}, Sam = {SAMS, room(SAMS)}}, {machine = false}) end,
		run = function(K, S)
			cue(K, S, "Juno", 0.1, "tilt", "neutral"); cue(K, S, "Sam", 0.1, "idle", "neutral", nil, "pockets")
			S.at(1.5, function() KEY.machine(true); K.anim("Juno", "confused", 0.15); K.face("Juno", "uhoh", 0.2) end)
		end,
		beats = {
			med("Juno", {angle = "low"}),                  -- 9.1 she was fixing her bike chain
			ins("Machine", V3(0.3, 0.15, 1), {angle = "low", dist = 1.35}),   -- 9.2 when the machine started grinding
		}}, CALM),
	[10] = L({
		setup = function(K, S) shop(K, {Juno = {JUNOS, room(JUNOS)}, Sam = {SAMS, room(SAMS)}}, {machine = true}) end,
		run = function(K, S) cue(K, S, "Juno", 0.1, "confused", "uhoh"); cue(K, S, "Sam", 0.1, "confused", "worried") end,
		beats = {
			two("Sam", "Juno", {angle = "eye_level"}),       -- 10.1 Mrs. Okafor was in the back
			ins("Machine", V3(0.15, 0.2, 1), {dist = 1.35}),              -- 10.2 nobody was near it
		}}, CALM),
	[11] = L({
		setup = function(K, S) shop(K, {Juno = {JUNOS, room(JUNOS)}, Sam = {SAMS, room(SAMS)}}, {machine = true}) end,
		run = function(K, S)
			S.at(0.05, function() KEY.machine(false); KEY.dropKey(TAG9) end)
			cue(K, S, "Juno", 0.1, "shy", "shocked"); cue(K, S, "Sam", 0.1, "cower", "scared")
		end,
		beats = {
			ins("Machine", V3(0.2, 0.45, 1), {move = "push_in", move_strength = 0.25, dist = 1.35}),       -- 11.1 click. One shiny key dropped
			ins("TrayKey", V3(0, 0.95, 0.35), {dist = 1.4, move_strength = 0.3}),                       -- 11.2 in the tray
		}}, UNEASY),
	[12] = L({
		setup = function(K, S)
			shop(K, {Juno = {JUNOS, room(JUNOS)}, Sam = {SAMS, room(SAMS)}}, {keep = {"TrayKey"}})
			if not workspace.FX:FindFirstChild("TrayKey") then KEY.dropKey(TAG9, 0.01) end
		end,
		run = function(K, S) cue(K, S, "Juno", 0.1, "confused", "worried"); cue(K, S, "Sam", 0.1, "tilt", "worried") end,
		beats = {
			two("Sam", "Juno", {angle = "high"}),                    -- 12.1 the tag, in blue marker
			ins("TrayKey", V3(0, 1, 0.12), {move = "push_in", move_strength = 0.3, dist = 1.4}),         -- 12.2 Nine Birch Street. Juno.
		}}, UNEASY),
	[13] = L({
		setup = function(K, S) shop(K, {Juno = {JUNOS, room(JUNOS)}, Sam = {SAMS, room(SAMS)}}, {keep = {"TrayKey"}}) end,
		run = function(K, S)
			cue(K, S, "Juno", 0.05, "point2", "shocked", 1.4); cue(K, S, "Sam", 0.05, "idle", "worried")
			cue(K, S, "Juno", 0.9, "agree", "worried", 0.7)
		end,
		beats = {
			close("Juno", {angle = "low"}),               -- 13.1 that's my house key, Sam
			two("Juno", "Sam"),                           -- 13.2 it cut my house key
		}}, UNEASY),
	[14] = L({
		setup = function(K, S) shop(K, {Juno = {JUNOS, room(JUNOS)}, Sam = {SAMS, room(SAMS)}}, {keep = {"TrayKey"}}) end,
		run = function(K, S) cue(K, S, "Sam", 0.1, "beckon", "worried", 1.2); cue(K, S, "Juno", 0.1, "tilt", "smirk") end,
		beats = { close("Sam") }}, UNEASY),
	[15] = L({
		setup = function(K, S) shop(K, {Juno = {JUNOS, room(JUNOS)}, Sam = {SAMS, room(SAMS)}}, {keep = {"TrayKey"}}) end,
		run = function(K, S)
			cue(K, S, "Juno", 0.1, "jumpcheer", "uhoh"); cue(K, S, "Sam", 0.1, "cower", "scared")
			S.at(0.6, function() K.place("Okafor", OKA, room(OKA)); K.anim("Okafor", "louder", 0.1); K.face("Okafor", "angry", 0.1); K.talk("Okafor", 1.3) end)
		end,
		beats = {
			two("Sam", "Juno", {angle = "high"}),         -- 15.1 from the back room
			med("Okafor", {angle = "low"}),               -- 15.2 Mrs. Okafor shouted, "Don't touch it!"
		}}, UNEASY),
	[16] = L({
		setup = function(K, S) shop(K, {Juno = {JUNOS, room(JUNOS)}, Sam = {SAMS, room(SAMS)}}, {keep = {"TrayKey"}}) end,
		run = function(K, S)
			cue(K, S, "Juno", 0.1, "shrug", "smirk", 1.3); cue(K, S, "Sam", 0.1, "disagree", "worried")
			cue(K, S, "Juno", 1.5, "haha", "laugh", 1.1)
		end,
		beats = {
			close("Juno"),                                -- 16.1 Juno shrugged. "It's my own door."
			med("Juno", {angle = "low"}),                 -- 16.2 what's it going to do, open?
		}}, UNEASY),
	[17] = L({
		setup = function(K, S) shop(K, {Juno = {JUNOS, room(JUNOS)}, Sam = {SAMS, room(SAMS)}}, {keep = {"TrayKey"}}) end,
		run = function(K, S)
			S.at(0.35, function() local k = workspace.FX:FindFirstChild("TrayKey"); if k then k:Destroy() end end)
			cue(K, S, "Juno", 0.1, "sneaky", "smirk", nil, "pockets"); cue(K, S, "Sam", 0.1, "confused", "worried")
			cue(K, S, "Juno", 0.8, "idle", "smirk", 1.3)
		end,
		beats = {
			close("Juno", {angle = "low"}),               -- 17.1 she pocketed it
			med("Juno", {angle = "low"}),                 -- 17.2 I'll test it, then bring it back
		}}, UNEASY),

	---------------------------------------------------------------- 18-23 THE WALK + THE KEY IN THE DOOR
	[18] = L({
		setup = function(K, S)
			stage(K, {Juno = {V3(-52, 0, 47), V3(-52, 0, 80)}, Sam = {V3(-52, 0, 42.5), V3(-52, 0, 80)}}, {house = "9"})
			K.pose("Juno", "pockets", 0); K.pose("Sam", "none", 0)
		end,
		run = function(K, S)
			walk(K, S, 0.05, "Juno", V3(-52, 0, 64), 8); walk(K, S, 0.25, "Sam", V3(-52, 0, 59), 8)
			cue(K, S, "Sam", 0.1, nil, "worried"); cue(K, S, "Juno", 0.1, nil, "smirk")
		end,
		beats = {
			X({frame = "full", actors = {"Juno", "Sam"}}, {move = "track", angle = "low"}),   -- 18.1 I followed her down Birch Street
			close("Sam", {angle = "low", move = "track"}),                                        -- 18.2 one step behind
		}}, UNEASY),
	[19] = L({
		setup = function(K, S)
			stage(K, {Juno = {PJ, st(PJ)}, Sam = {V3(-45, 0, 62.5), st(PS)}}, {house = "9"})
			K.pose("Juno", "pockets", 0)
		end,
		run = function(K, S)
			walk(K, S, 0.3, "Sam", PS, 7); S.at(1.8, function() K.turn("Sam", st(PS)) end)
			cue(K, S, "Juno", 0.1, "sneaky", "smirk"); cue(K, S, "Sam", 0.1, nil, "worried")
		end,
		beats = {
			ins("HouseNumber", STREET, {angle = "low"}),               -- 19.1 Nine Birch
			ins("NB_Door", V3(-1, 0.15, 0.2), {move = "tilt_up"}),         -- 19.2 yellow door, her mom's flower pots
			two("Sam", "Juno", {angle = "low"}),                        -- 19.3 same as always
		}}, UNEASY),
	[20] = L({
		setup = function(K, S) stage(K, {Juno = {PJ, st(PJ)}, Sam = {PS, st(PS)}}, {house = "9"}); K.pose("Juno", "pockets", 0) end,
		run = function(K, S) cue(K, S, "Sam", 0.1, "beckon", "worried", 1.6); cue(K, S, "Juno", 0.1, "tilt", "smirk") end,
		beats = { close("Sam", {angle = "high"}) }}, UNEASY),     -- 20.1 Juno, please. Let's ask Mrs. Okafor.
	[21] = L({
		setup = function(K, S) stage(K, {Juno = {PJ, st(PJ)}, Sam = {PS, st(PS)}}, {house = "9"}); K.pose("Juno", "pockets", 0) end,
		run = function(K, S) cue(K, S, "Juno", 0.1, "shrug", "smirk", 1.2); cue(K, S, "Sam", 0.1, "cower", "scared") end,
		beats = { close("Juno", {angle = "low"}) }}, UNEASY),     -- 21.1 it's a key, Sam. It's metal.
	[22] = L({
		setup = function(K, S)
			stage(K, {Juno = {PJ, st(PJ)}, Sam = {PS, st(PS)}}, {house = "9", lock = TAG9})
			local k = workspace.NineBirch.NB_Door:FindFirstChild("LockKey")
			if k then k:PivotTo(k:GetPivot() * CFrame.new(0, 0, -1.6)) end   -- starts outside the lock, slides in
			K.pose("Juno", "reach", 0.2)
		end,
		run = function(K, S)
			S.at(0.35, function()
				local k = workspace.NineBirch.NB_Door:FindFirstChild("LockKey"); if not k then return end
				local goal = k:GetPivot() * CFrame.new(0, 0, 1.6); local from = k:GetPivot(); local t0 = os.clock()
				local c; c = game:GetService("RunService").Heartbeat:Connect(function()
					local a = math.min(1, (os.clock() - t0) / 1.0); a = a * a * (3 - 2 * a)
					if k.Parent then k:PivotTo(from:Lerp(goal, a)) end
					if a >= 1 then c:Disconnect() end
				end)
			end)
			cue(K, S, "Sam", 0.1, "cower", "scared"); cue(K, S, "Juno", 0.1, nil, "smirk")
		end,
		beats = { ins("LockKey", V3(-1, 0.18, 0.1), {move = "push_in", move_strength = 0.2, at = V3(-30.3, 5.2, 67.0)}) }}, UNEASY),   -- 22.1 the key slid in like it had been waiting years
	[23] = L({
		setup = function(K, S)
			stage(K, {Juno = {PJ, st(PJ)}, Sam = {PS, st(PS)}}, {house = "9", lock = TAG9}); K.pose("Juno", "reach", 0)
		end,
		run = function(K, S)
			S.at(0.5, function() KEY.door(true, 0.5, 5) end)   -- the lock turns: the door gives (cracks open 5 deg), then line 24 swings it
			cue(K, S, "Sam", 0.1, "cower", "shocked"); cue(K, S, "Juno", 0.1, nil, "uhoh")
		end,
		beats = { ins("LockKey", V3(-1, 0.12, 0.05), {dist = 1.5}) }}, UNEASY),   -- 23.1 click. The knob turned itself.

	---------------------------------------------------------------- 24-35 THE DOOR, THE COPY, THE PULL
	[24] = L({
		setup = function(K, S)
			stage(K, {Juno = {PJ, st(PJ)}, Sam = {PS, st(PS)}}, {house = "9", door = false, lock = TAG9})
			K.pose("Juno", "none", 0)
		end,
		run = function(K, S)
			S.at(0.1, function() KEY.door(true, 0.9) end)
			cue(K, S, "Juno", 0.1, "cower", "shocked"); cue(K, S, "Sam", 0.1, "cower", "scared")
		end,
		beats = {
			two("Sam", "Juno", {angle = "high"}),                                  -- 24.1 the door swung open
			at(V3(-24.4, 2.6, 68.5), V3(-1, 0.1, 0.05), {dist = 0.9}),             -- 24.2 her hallway, her shoes
			two("Sam", "Juno", {angle = "low"}),                                   -- 24.3 her mom's coat
		}}, SCARE),
	[25] = L({
		setup = function(K, S) stage(K, {Juno = {PJ, st(PJ)}, Sam = {PS, st(PS)}}, {house = "9", door = true, lock = TAG9}) end,
		run = function(K, S)
			cue(K, S, "Juno", 0.1, "confused", "worried"); cue(K, S, "Sam", 0.1, "cower", "scared")
			cue(K, S, "Juno", 1.6, "cower", "shocked")
		end,
		beats = {
			ins("FamilyPhoto", V3(-1, 0.05, 0), {move = "push_in", move_strength = 0.2}),   -- 25.1 but in the family photo on the wall
			close("Juno", {angle = "high"}),                                                -- 25.2 Juno wasn't there
		}}, SCARE),
	[26] = L({beat = "scare",
		setup = function(K, S)
			stage(K, {Juno = {PJ, st(PJ)}, Sam = {PS, st(PS)}, Copy = {HALLS, st(HALLS)}}, {house = "9", door = true, lock = TAG9})
			K.pose("Copy", "stiff", 0); K.face("Copy", "creepy", 0)
		end,
		run = function(K, S)
			walk(K, S, 0.15, "Copy", PCOPY, 4.5)
			cue(K, S, "Juno", 0.1, "cower", "shocked"); cue(K, S, "Sam", 0.1, "cower", "scared")
		end,
		beats = { X({frame = "medium", actor = "Copy"}, {angle = "low", move = "hold"}) }}, SCARE),   -- 26.1 something stepped out of the dark hallway
	[27] = L({
		setup = function(K, S)
			stage(K, {Juno = {PJ, st(PJ)}, Sam = {PS, st(PS)}, Copy = {PCOPY, st(PCOPY)}}, {house = "9", door = true, lock = TAG9})
			K.pose("Copy", "stiff", 0); K.face("Copy", "creepy", 0); K.pose("Juno", "flinch", 0.2)
		end,
		run = function(K, S) cue(K, S, "Juno", 0.1, nil, "shocked"); cue(K, S, "Sam", 0.1, "cower", "scared") end,
		beats = {
			two("Juno", "Copy", {angle = "eye_level"}),   -- 27.1 Juno's height. Juno's braids.
			close("Copy", {angle = "low"}),               -- 27.2 Juno's denim jacket
		}}, SCARE),
	[28] = L({
		setup = function(K, S)
			stage(K, {Juno = {PJ, st(PJ)}, Sam = {PS, st(PS)}, Copy = {PCOPY, st(PCOPY)}}, {house = "9", door = true, lock = TAG9})
			K.pose("Copy", "stiff", 0); K.face("Copy", "creepy", 0)
		end,
		run = function(K, S) cue(K, S, "Juno", 0.1, nil, "scared"); cue(K, S, "Sam", 0.1, nil, "scared") end,
		beats = { X({frame = "extreme", actor = "Copy"}, {angle = "low"}) }}, SCARE),   -- 28.1 barefoot. Smiling too wide.
	[29] = L({
		setup = function(K, S)
			stage(K, {Juno = {PJ, st(PJ)}, Sam = {PS, st(PS)}, Copy = {PCOPY, st(PCOPY)}}, {house = "9", door = true, lock = TAG9})
			K.pose("Copy", "stiff", 0); K.face("Copy", "smirk", 0); K.pose("Juno", "holdup", 0.2)
		end,
		run = function(K, S)
			cue(K, S, "Juno", 0.1, nil, "scared"); cue(K, S, "Sam", 0.1, "cower", "scared")
			S.at(1.4, function() K.face("Copy", "smirk", 0.1); K.talk("Copy", 0.9) end)
		end,
		beats = {
			two("Juno", "Copy", {angle = "high"}),         -- 29.1 it looked at the key in Juno's hand
			X({frame = "extreme", actor = "Copy"}, {angle = "low"}),   -- 29.2 "Thanks for the swap."
		}}, SCARE),
	[30] = L({beat = "scare",
		setup = function(K, S)
			stage(K, {Juno = {PJ, st(PJ)}, Sam = {PS, st(PS)}, Copy = {PCOPY, st(PCOPY)}}, {house = "9", door = true, lock = TAG9})
			K.pose("Copy", "reach", 0.1); K.face("Copy", "creepy", 0); K.pose("Juno", "pull", 0.3)
		end,
		run = function(K, S) cue(K, S, "Juno", 0.1, nil, "scared"); cue(K, S, "Sam", 0.1, "cower", "shocked") end,
		beats = {
			close("Juno", {angle = "high"}),               -- 30.1 pale fingers wrapped around Juno's wrist
			two("Juno", "Copy", {angle = "dutch"}),        -- 30.2 and pulled
		}}, SCARE),
	[31] = L({
		setup = function(K, S)
			stage(K, {Juno = {PJ, st(PJ)}, Sam = {PS, st(PS)}, Copy = {PCOPY, st(PCOPY)}}, {house = "9", door = true, lock = TAG9})
			K.pose("Copy", "reach", 0); K.pose("Juno", "pull", 0); K.pose("Sam", "pull", 0.2)
		end,
		run = function(K, S) cue(K, S, "Sam", 0.1, nil, "angry"); cue(K, S, "Juno", 0.1, nil, "cry") end,
		beats = { close("Sam", {angle = "low"}) }}, SCARE),    -- 31.1 I grabbed her other hand
	[32] = L({
		setup = function(K, S)
			stage(K, {Juno = {PJ, st(PJ)}, Sam = {PS, st(PS)}, Copy = {PCOPY, st(PCOPY)}}, {house = "9", door = true, lock = TAG9})
			K.pose("Copy", "reach", 0); K.pose("Juno", "pull", 0); K.pose("Sam", "pull", 0)
		end,
		run = function(K, S) cue(K, S, "Juno", 0.05, nil, "cry", 1.4); cue(K, S, "Sam", 0.05, nil, "angry") end,
		beats = {
			close("Juno", {angle = "high"}),               -- 32.1 Sam, let go!
			X({frame = "extreme", actor = "Juno"}, {angle = "dutch"}),   -- 32.2 Please!
		}}, SCARE),
	[33] = L({beat = "twist",
		setup = function(K, S)
			stage(K, {Juno = {PJ, st(PJ)}, Sam = {PS, st(PS)}, Copy = {PCOPY, st(PCOPY)}}, {house = "9", door = true, lock = TAG9})
			K.pose("Copy", "reach", 0); K.pose("Juno", "pull", 0); K.pose("Sam", "pull", 0)
		end,
		run = function(K, S) cue(K, S, "Sam", 0.05, nil, "angry", 0.5) end,
		beats = { X({frame = "extreme", actor = "Sam"}, {angle = "low"}) }}, SCARE),   -- 33.1 "No."
	[34] = L({beat = "scare",
		setup = function(K, S)
			stage(K, {Juno = {PJ, st(PJ)}, Sam = {PS, st(PS)}, Copy = {PCOPY, st(PCOPY)}}, {house = "9", door = true, lock = TAG9})
			K.pose("Copy", "reach", 0); K.pose("Juno", "pull", 0); K.pose("Sam", "pull", 0)
		end,
		run = function(K, S)
			S.at(0.35, function() K.offstage("Juno"); K.pose("Sam", "holdup", 0.2); K.hold("Sam", "JunoJacket", "RightHand"); K.face("Sam", "shocked", 0.1) end)
			S.at(1.55, function() KEY.door(false, 0.18); K.offstage("Copy") end)
		end,
		beats = {
			close("Sam", {angle = "high"}),                 -- 34.1 her jacket slipped off in my hands
			ins("NB_Door", V3(-1, 0.1, 0.15), {move = "push_in", move_strength = 0.25}),   -- 34.2 the door slammed
		}}, SCARE),
	[35] = L({
		setup = function(K, S)
			stage(K, {Sam = {PS, st(PS)}}, {house = "9", door = false, lock = TAG9}); K.pose("Sam", "holdup", 0); K.hold("Sam", "JunoJacket", "RightHand"); K.face("Sam", "sad", 0)
		end,
		run = function(K, S)
			S.at(0.3, function() KEY.lockKey(nil); KEY.fallKey(TAG9, 0.35) end)
			cue(K, S, "Sam", 0.1, "sad", "sad")
		end,
		beats = {
			ins("LockKey", V3(-1, 0.2, 0.1), {dist = 1.7, move = "push_in", move_strength = 0.3}),   -- 35.1 the key dropped out of the lock
			ins("FallenKey", V3(-0.4, 1, 0.2), {move = "push_in", dist = 1.5, move_strength = 0.3}),                    -- 35.2 the tag swung back and forth
		}}, AFTER),

	---------------------------------------------------------------- 36-38 MONDAY: THE COPY AT THE BUS STOP
	[36] = L({
		setup = function(K, S)
			stage(K, {Copy = {V3(-82, 0, -22), V3(-70, 0, -22)}, Sam = {V3(-80, 0, -15.5), V3(-70, 0, -15.5)}}, {house = "9"})
			K.pose("Copy", "stiff", 0); K.face("Copy", "smirk", 0); K.pose("Sam", "pockets", 0)
		end,
		run = function(K, S)
			cue(K, S, "Copy", 0.9, "hello", "glee"); cue(K, S, "Sam", 0.1, "idle", "worried")
			cue(K, S, "Copy", 2.3, "idle", "creepy", nil, "stiff")
		end,
		beats = {
			X({frame = "full", actors = {"Copy", "Sam"}}, {move = "orbit", angle = "low"}),   -- 36.1 Monday morning
			med("Copy", {angle = "eye_level"}),                                                -- 36.2 Juno was waiting at the bus stop
			close("Copy", {angle = "low"}),                                                    -- 36.3 braids, denim jacket, smiling
		}}, X({blend = 1.2}, CALM)),
	[37] = L({
		setup = function(K, S)
			stage(K, {Copy = {V3(-82, 0, -22), V3(-70, 0, -22)}, Sam = {V3(-80, 0, -15.5), V3(-70, 0, -15.5)}}, {house = "9"})
			K.pose("Copy", "stiff", 0); K.face("Copy", "smirk", 0); K.pose("Sam", "holdup", 0.2); K.hold("Sam", "JunoJacket", "RightHand")
		end,
		run = function(K, S) cue(K, S, "Sam", 0.1, nil, "shocked"); cue(K, S, "Copy", 0.1, nil, "creepy") end,
		beats = {
			ins("Held_Sam", V3(-1, 0.3, 0.2), {angle = "high", at = V3(-80, 3.6, -15.5)}),   -- 37.1 her jacket was in my backpack
			two("Sam", "Copy", {angle = "low"}),                   -- 37.2 she was wearing one too
		}}, CALM),
	[38] = L({beat = "twist",
		setup = function(K, S)
			stage(K, {Copy = {V3(-82, 0, -22), V3(-70, 0, -22)}, Sam = {V3(-80, 0, -15.5), V3(-70, 0, -15.5)}}, {house = "9", keep = {"MatKey"}})
			K.pose("Copy", "stiff", 0); K.face("Copy", "glee", 0); K.pose("Sam", "pockets", 0.2)
			workspace.FX:ClearAllChildren(); KEY.house("12", KEY.WOOD); KEY.matKey(TAG12)   -- pre-create the mat key for line 39 (far away, off camera)
		end,
		run = function(K, S)
			cue(K, S, "Copy", 0.05, "hello", "glee", 1.3); cue(K, S, "Copy", 0.9, "idle", "stare", nil, "stiff"); cue(K, S, "Sam", 0.1, "cower", "scared")
		end,
		beats = {
			close("Copy", {angle = "low"}),                          -- 38.1 "Hi, Sam," she said
			X({frame = "extreme", actor = "Copy"}, {angle = "low"}), -- 38.2 "Missed me?" She never blinked.
		}}, UNEASY),

	---------------------------------------------------------------- 39-42 TUESDAY: THE SPARE
	[39] = L({
		setup = function(K, S)
			stage(K, {Sam = {V3(-36.6, 0, 71), st(PS)}}, {house = "12", keep = {"MatKey"}})
			if not workspace.FX:FindFirstChild("MatKey") then KEY.matKey(TAG12) end
			K.pose("Sam", "pockets", 0); K.face("Sam", "worried", 0)
		end,
		run = function(K, S) cue(K, S, "Sam", 0.1, "cower", "shocked"); cue(K, S, "Sam", 2.7, "confused", "worried") end,
		beats = {
			ins("MatKey", V3(-0.45, 1, 0.1), {angle = "high", dist = 1.5}),   -- 39.1 Tuesday, a key lay on my doormat
			ins("MatKey", V3(-0.2, 1, 0.05), {move = "push_in", move_strength = 0.3, dist = 1.3}),    -- 39.2 the tag, in blue marker
			close("Sam", {angle = "low"}),                        -- 39.3 Twelve Birch Street. Sam.
		}}, AFTER),
	[40] = L({
		setup = function(K, S) shop(K, {Okafor = {OKA, room(OKA)}}, {machine = true}); K.face("Okafor", "suspicious", 0) end,
		run = function(K, S) cue(K, S, "Okafor", 0.1, "disagree", "worried", 1.8) end,
		beats = { close("Okafor", {angle = "low"}) }}, AFTER),    -- 40.1 Mrs. Okafor swears her machine never cut it
	[41] = L({
		setup = function(K, S)
			stage(K, {Sam = {HALLS, st(HALLS)}, Copy = {V3(-32.6, 0, 68), V3(-29, 0, 68)}}, {house = "12", door = false})
			K.pose("Sam", "pockets", 0); K.face("Sam", "worried", 0); K.face("Copy", "smirk", 0); K.pose("Copy", "stiff", 0)
			K.hold("Copy", "SpareKey", "RightHand")
		end,
		run = function(K, S)
			cue(K, S, "Sam", 0.1, "cower", "worried")
			cue(K, S, "Copy", 1.2, "beckon", "smirk")       -- knocks politely
			S.at(2.0, function() K.turn("Copy", st(PCOPY)); K.pose("Copy", "holdup", 0.3); K.face("Copy", "glee", 0.2) end)
			S.at(3.0, function() K.talk("Copy", 1.2) end)
		end,
		beats = {
			close("Sam", {angle = "three_quarter"}),                      -- 41.1 every morning at
			ins("NB_Door", V3(-1, 0.1, 0.2), {move = "push_in", dist = 1.6}),   -- 41.2 seven someone knocks
			close("Copy", {angle = "low"}),                               -- 41.3 very politely
			X({frame = "extreme", actor = "Copy"}, {angle = "low"}),      -- 41.4 Sam? Open up. I have a spare.
		}}, AFTER),

	---------------------------------------------------------------- 42 THE RULE (shop first, then the door)
	[42] = L({beat = "ending",
		setup = function(K, S)
			shop(K, {Okafor = {OKA, room(OKA)}}, {machine = true, keep = {"TrayKey"}}); K.face("Okafor", "worried", 0)
			if not workspace.FX:FindFirstChild("TrayKey") then KEY.dropKey(TAG12, 0.01) end
		end,
		run = function(K, S)
			cue(K, S, "Okafor", 0.1, "disagree", "worried")
			S.at(2.2, function()      -- restage the door 0.5 s before the cut at 2.73 (actors must not appear late)
				stage(K, {Sam = {HALLS, st(HALLS)}, Copy = {V3(-32.6, 0, 68), st(PCOPY)}}, {house = "12", door = false})
				K.pose("Sam", "pockets", 0); K.face("Sam", "worried", 0); K.face("Copy", "smirk", 0); K.pose("Copy", "holdup", 0.2); K.hold("Copy", "SpareKey", "RightHand")
			end)
			S.at(4.3, function() K.anim("Sam", "disagree", 0.15); K.face("Sam", "scared", 0.2) end)
			S.at(5.3, function() K.pose("Copy", "stiff", 0.3); K.face("Copy", "creepy", 0.3) end)
			S.at(6.9, function() K.face("Copy", "glee", 0.4) end)
		end,
		beats = {
			close("Okafor", {angle = "low"}),                             -- 42.1 so at Birch Street Hardware
			ins("TrayKey", V3(0, 0.95, 0.35), {dist = 1.4, move_strength = 0.3}),                            -- 42.2 never take the key nobody ordered
			X({frame = "medium", actor = "Copy"}, {angle = "low"}),       -- 42.3 and if your best friend smiles at your door holding a spare
			close("Sam", {angle = "three_quarter"}),                      -- 42.4 don't open
			ins("NB_Door", V3(-1, 0.1, 0.1), {move = "push_in", move_strength = 0.15}),   -- 42.5 especially if she knocks
			X({frame = "extreme", actor = "Copy"}, {angle = "low", move = "push_in"}), -- 42.6 politely
		}}, AFTER),
}
