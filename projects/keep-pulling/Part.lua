-- "Keep Pulling" (16 lines, 53 beats, B3). Set B3U on the B3P road; all motion and light on the client (B3UM). Plan: PLAN.md.
-- Road frame: s = studs uphill, x = across, h = above the road (L3.at). Sun starts at s=230 (R 28), crowd 300-325 facing downhill, oak at s=400.
-- At the cut of 9.2 sun, crowd and heroes JUMP to the square (sun 352, crowd 422-447, oak 400, Sam/Dad/Grandpa at the oak).
local RS = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local T = require(RS:WaitForChild("Timeline"))
local V3, CF, rad = Vector3.new, CFrame.new, math.rad

local SPEC = {SET_KEEP = {"B3P", "B3U"}}
if not Run:IsClient() then
	for i = 1, 16 do SPEC[i] = {beats = {}} end
	return SPEC
end

local B = require(RS:WaitForChild("B3UM"))
local L3 = require(RS:WaitForChild("B3P"))
local function L(n, d) return T.shots[n].start + (d or 0) end
local function E(id, d) return T.ev[id] + (d or 0) end
local function BT(line, k)
	for _, b in ipairs(T.beats) do if b.line == line and b.k == k then return b.start end end
	error("no beat " .. line .. "." .. k)
end
local END = T.END + 9
local function A(x, y, z) return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0)) end
local function w(s, x, h) return L3.at(s, x, h) end
local JUMP = BT(9, 2)

---------------------------------------------------------------- the sun, crowd, effects: paths {t0, t1, v0, v1, ease}
local sunS = {
	{0, 0, 230, 230},
	{E("rolled2", -0.15), E("rolled2", 1.0), 230, 205},       -- Sam let go: it rolls back toward the dark
	{E("dragged3"), L(4) - 0.2, 205, 230, "lin"},              -- Dad drags it up, inch by inch
	{E("hauled9"), JUMP - 0.01, 230, 240, "lin"},
	{JUMP, JUMP, 240, 352},                                    -- cut: the sun is among the houses
	{E("dropped15", -0.1), E("dropped15", 1.6), 352, -215, "in"}, -- falls down the whole road into the dark
}
local crowdDs = {{0, 0, 0, 0}, {JUMP, JUMP, 0, 122}}
local lurch = {{0, 0, 0, 0}, {E("rolled2", -0.1), E("rolled2", 0.35), 0, -3}, {E("rolled2", 0.35), E("rolled2", 1.2), -3, 0}}
local heave = {{0, 0, 1, 1}, {E("rolled2"), E("rolled2", 0.4), 1, 0.2}, {E("dug3"), E("dug3", 0.5), 0.2, 1.6}, {L(4), L(4) + 0.5, 1.6, 1.0},
	{E("hauled9"), E("hauled9", 0.4), 1.0, 1.8}, {JUMP, JUMP + 0.4, 1.8, 0.1}}
local back = {{0, 0, 0, 0}, {E("lights16", -0.2), E("lights16", 0.6), 0, 16}}
local laugh = {{0, 0, 0, 0}, {E("laughs5"), E("laughs5", 0.2), 0, 1}, {L(6), L(6) + 0.2, 1, 0}}
local mouth = {{0, 0, 0, 0}, {E("grinning7", -0.1), E("grinning7", 0.3), 0, 0.5}, {E("opened10", -0.05), E("opened10", 0.4), 0.5, 1},
	{L(12), L(12) + 0.6, 1, 0.35}, {E("dropped15", -0.2), E("dropped15", 0.2), 0.35, 1}}
local light = {{0, look = "morning"}, {L(7), look = "noon"}, {L(12), look = "dusk"}, {E("cool15", -0.3), look = "night"}}

---------------------------------------------------------------- Sam, Dad, Grandpa (B3A.drive keys; yaw 180 = facing downhill)
local PO = {}
PO.haul = {Waist = A(10), Neck = A(-8), LeftShoulder = A(58, 0, -10), RightShoulder = A(58, 0, 10), LeftElbow = A(26), RightElbow = A(26), LeftHip = A(-14), RightHip = A(18), LeftKnee = A(26)}
PO.dig = {Waist = A(22), Neck = A(-14), LeftShoulder = A(62, 0, -10), RightShoulder = A(62, 0, 10), LeftElbow = A(30), RightElbow = A(30), LeftHip = A(-30), RightHip = A(34), LeftKnee = A(40), RightKnee = A(10)}
PO.nose = {Waist = A(6), LeftShoulder = A(58, 0, -10), LeftElbow = A(26), RightShoulder = A(105, 0, 12), RightElbow = A(135), LeftHip = A(-14), RightHip = A(18)}
PO.shock = {Waist = A(-6), Neck = A(-6), LeftShoulder = A(35, 0, -30), RightShoulder = A(35, 0, 30), LeftElbow = A(20), RightElbow = A(20)}
PO.look = {Waist = A(-6), Neck = A(-34), LeftShoulder = A(30, 0, -14), RightShoulder = A(30, 0, 14), LeftElbow = A(18), RightElbow = A(18)}
PO.point = {Waist = A(-4), LeftShoulder = A(20, 0, -12), RightShoulder = A(165, 0, 8), RightElbow = A(6)}
PO.yell = {Waist = A(8), Neck = A(-10), LeftShoulder = A(150, 0, -20), RightShoulder = A(150, 0, 20), LeftElbow = A(14), RightElbow = A(14)}
PO.stand = {Neck = A(0)}
PO.cling = {Waist = A(-6), LeftShoulder = A(150, 0, -14), RightShoulder = A(150, 0, 14), LeftElbow = A(30), RightElbow = A(30)}
PO.shakeL, PO.shakeR = {Neck = A(0, 26, 0), LeftShoulder = A(150, 0, -14), RightShoulder = A(150, 0, 14), LeftElbow = A(30), RightElbow = A(30)}, {Neck = A(0, -26, 0), LeftShoulder = A(150, 0, -14), RightShoulder = A(150, 0, 14), LeftElbow = A(30), RightElbow = A(30)}
PO.sharpA = {Waist = A(8), LeftShoulder = A(80, 0, -16), LeftElbow = A(60), RightShoulder = A(52, 0, 14), RightElbow = A(80)}
PO.sharpB = {Waist = A(8), LeftShoulder = A(80, 0, -16), LeftElbow = A(60), RightShoulder = A(92, 0, 14), RightElbow = A(60)}
PO.offer = {Waist = A(4), LeftShoulder = A(80, 0, -10), RightShoulder = A(85, 0, 10), LeftElbow = A(20), RightElbow = A(20)}
PO.grab = {Waist = A(6), RightShoulder = A(85, 0, 10), RightElbow = A(30), LeftShoulder = A(60, 0, -10), LeftElbow = A(40)}
PO.wind = {Waist = A(-16), RightShoulder = A(175, 0, 8), RightElbow = A(40), LeftShoulder = A(165, 0, -14), LeftElbow = A(40)}
PO.chop = {Waist = A(26), RightShoulder = A(40, 0, 8), RightElbow = A(20), LeftShoulder = A(40, 0, -14), LeftElbow = A(20)}
PO.cheer = {LeftShoulder = A(170, 0, -20), RightShoulder = A(170, 0, 20)}

local SX = {s = 300, x = 1.9}      -- Sam in the haul line
local OAK = {s = 390, x = -0.5}    -- Sam at the oak's foot after the jump
local sam = {
	{0, s = SX.s, x = SX.x, h = 0, yaw = 180, pose = PO.haul, mood = "determined", heave = 1},
	{E("scratch2", -0.5), pose = PO.haul}, {E("scratch2", 0.1), pose = PO.nose, mood = "worried"},
	{E("rolled2", -0.05), pose = PO.nose}, {E("rolled2", 0.2), pose = PO.shock, mood = "shocked"},
	{E("dug3", -0.2), pose = PO.shock}, {E("dug3", 0.3), pose = PO.haul, mood = "scared"},
	{L(5), mood = "determined"}, {L(6), mood = "worried", pose = PO.haul},
	{E("melting6"), mood = "scared", pose = PO.shock}, {L(7), mood = "shocked", pose = PO.look},
	{E("grinning7", 0.2), pose = PO.look, mood = "shocked"},
	{L(8), pose = PO.point, yaw = 180, mood = "angry"}, {E("yelled8", -0.2), yaw = 120, pose = PO.point}, {BT(8, 2) + 0.2, yaw = 120, pose = PO.point},
	{L(9), yaw = 180, pose = PO.haul, mood = "determined"},
	{JUMP}, -- hold the old row until the cut
	-- the jump: the heroes stand at the oak, face to the sun
	{JUMP, s = OAK.s, x = OAK.x + 3, yaw = 180, pose = PO.stand, mood = "worried"},
	{E("opened10"), mood = "scared"}, {E("caught11"), mood = "shocked", pose = PO.shock},
	{L(13), pose = PO.yell, mood = "scared"}, {E("screamed13", 0.6), pose = PO.cling, mood = "determined"},
	{E("grabbed14", -0.3), pose = PO.stand, x = OAK.x + 3, s = OAK.s}, {E("grabbed14", 0.1), pose = PO.grab, mood = "determined", x = OAK.x + 1.4, s = OAK.s},
	{E("swung14", -0.6), pose = PO.grab, x = OAK.x, s = OAK.s}, {E("swung14", -0.25), pose = PO.wind, mood = "angry"},
	{E("swung14", 0.2), pose = PO.chop}, {E("dropped15"), pose = PO.shock, mood = "shocked"},
	{E("cool15"), pose = PO.stand, mood = "worried"}, {E("lights16"), pose = PO.look, mood = "grin"},
}
local dad = {
	{0, s = 300, x = -5.5, h = 0, yaw = 180, pose = PO.haul, mood = "angry", heave = 1},
	{E("rolled2"), pose = PO.shock, mood = "shocked"}, {E("dug3", -0.2), pose = PO.shock}, {E("dug3", 0.3), pose = PO.dig, mood = "determined"},
	{L(4), pose = PO.dig}, {L(5), pose = PO.haul, mood = "angry"}, {L(9), pose = PO.dig, mood = "determined"},
	{JUMP},
	{JUMP, s = 394, x = -6.5, yaw = 180, pose = PO.cling, mood = "worried"},
	{L(13), mood = "stare"},
}
do -- Dad shakes his head, hands on the rope, while Sam grabs the axe (line 14)
	local t = L(14)
	for i = 0, 9 do dad[#dad + 1] = {t + i * 0.22, pose = (i % 2 == 0) and PO.shakeL or PO.shakeR, mood = "stare"} end
	dad[#dad + 1] = {E("dropped15"), pose = PO.shock, mood = "shocked"}
	dad[#dad + 1] = {E("cool15"), pose = PO.stand, mood = "worried"}
	dad[#dad + 1] = {E("lights16"), pose = PO.look, mood = "grin"}
end
local grandpa = {
	{0, s = 316, x = -15, h = 0, yaw = 180, pose = PO.stand, mood = "determined"},
	{L(5) - 0.1, pose = PO.sharpA, mood = "grin"},
}
for i = 0, 9 do grandpa[#grandpa + 1] = {L(5) + i * 0.3, pose = (i % 2 == 0) and PO.sharpB or PO.sharpA} end
grandpa[#grandpa + 1] = {BT(5, 2) - 0.1, pose = PO.point, mood = "grin"}
grandpa[#grandpa + 1] = {BT(5, 3) - 0.1, pose = PO.stand, mood = "determined"}
grandpa[#grandpa + 1] = {JUMP}
grandpa[#grandpa + 1] = {JUMP, s = 391, x = -9, yaw = 180, pose = PO.stand, mood = "worried"}
grandpa[#grandpa + 1] = {E("grabbed14", -0.4), pose = PO.offer}
grandpa[#grandpa + 1] = {E("grabbed14", 0.5), pose = PO.shock, mood = "shocked"}
grandpa[#grandpa + 1] = {E("cool15"), pose = PO.stand, mood = "worried"}
grandpa[#grandpa + 1] = {E("lights16"), pose = PO.cheer, mood = "grin"}
-- a jump pair (two rows at one time) must be time-ordered
local function stable(list)
	for i, r in ipairs(list) do r.__i = i end
	table.sort(list, function(a, b) if a[1] ~= b[1] then return a[1] < b[1] end return a.__i < b.__i end)
	for _, r in ipairs(list) do r.__i = nil end
end
for _, list in ipairs({sam, dad, grandpa, light}) do stable(list) end

local story = {
	sunS = sunS, crowdDs = crowdDs, lurch = lurch, heave = heave, back = back, laugh = laugh, mouth = mouth,
	sunGone = -205, bob = function(t) return 0.25 * math.sin(t * 3.1) end,
	jumpAt = JUMP, cutAt = E("swung14", 0.2), smokeAt = E("smoke6", -0.1), meltAt = E("melting6"), fireAt = E("caught11", -0.1), fireOut = E("cool15"),
	oakAt = JUMP, starsAt = E("lights16", -0.2), axeFrom = E("sharpens5", -0.3), axeToSam = E("grabbed14", 0.25), axeRot = A(0, 0, 0),
	light = light, fill = {morning = 0.55, noon = 0.55, dusk = 0.75, night = 0.8},
	actors = {Sam = sam, Dad = dad, Grandpa = grandpa},
	shakes = {{0, 0.06, 0.5}, {E("rolled2"), 0.5, 0.8}, {E("dug3"), 0.3, 0.4}, {E("grinning7"), 0.3, 0.5}, {JUMP, 0.5, 0.5}, {E("opened10"), 0.5, 0.8},
		{E("caught11"), 0.4, 0.8}, {E("swung14", 0.2), 0.5, 0.5}, {E("dropped15", 1.5), 0.7, 0.8}},
}
task.spawn(B.start, story)

---------------------------------------------------------------- cameras
local function who(n, x, h, z) return function() return B.head(n) + V3(x or 0, h or 0, z or 0) end end
local function sunAt(x, h, ds) return function() return B.sun(x, h, ds) end end
local function fixed(s, x, h) local v = w(s, x, h); return function() return v end end
local function cut() return B.cutPoint() end
-- look at `to` from `from`, creeping to `k` of the distance by the cut
local function shot(from, to, fov, k, shake)
	k = k or 0.94
	local function a() return from() + (B.shake or V3()) * (shake or 1) end
	local function z() local l = to(); return l + (from() - l) * k + (B.shake or V3()) * (shake or 1) end
	return {{0, a, to, fov}, {1, z, to, fov}, hold = true}
end
-- in front of a hero's face (the heroes face downhill, so the camera sits downhill of them): `dist` out, `side` right, `up` above
local function front(n, dist, side, up, fov, k)
	return shot(function() return B.head(n) + V3(side or 0, up or 0, -dist) end, function() return B.head(n) - V3(0, 0.2, 0) end, fov, k, 0.5)
end
local W = fixed
story.warm = function() return w(340, 0, 26), w(250, 0, 46), 62 end

local shots = {
	[1] = {
		shot(W(340, 0, 26), W(250, 0, 46), 62, 0.95),                 -- 1.1 rule sign + giant sun + dark
		front("Sam", 13, 3, 1.5, 48, 0.93),                           -- 1.2 Sam mid-heave
		shot(W(348, 6, 32), W(310, 0, 6), 58, 0.95),                  -- 1.3 the hauling crowd from behind
		shot(W(190, 8, 16), W(-80, 0, 8), 58, 0.96),                  -- 1.4 the dark ahead
		shot(W(312, -38, 38), sunAt(0, 6, 0), 56, 0.94),              -- 1.5 the sun's face
		shot(W(296, -58, 44), W(268, 0, 20), 58, 0.95),               -- 1.6 wide, all of us
	},
	[2] = {
		front("Sam", 12, -4, 1.0, 46, 0.94),                          -- 2.1 lets go
		shot(function() return B.head("Sam") + V3(4, 0.5, -9) end, who("Sam", 0, -0.3, 0), 46, 0.94), -- 2.2 scratches his nose
		shot(W(300, -95, 52), sunAt(0, 10, 0), 60, 0.95),             -- 2.3 the sun rolls back
		shot(W(352, 10, 36), W(300, 0, 6), 58, 0.94),                 -- 2.4 the crowd stumbles
	},
	[3] = {
		shot(W(290, -12, 2.5), W(300, -5.5, 1.5), 46, 0.92),          -- 3.1 Dad's heels
		shot(W(305, 60, 34), sunAt(0, 8, 0), 56, 0.94),               -- 3.2 the sun creeps up
		front("Dad", 12, 3, 1.0, 44, 0.93),                           -- 3.3 Dad straining
	},
	[4] = {
		shot(W(314, -4, 11), W(282, -19, 8), 52, 0.94),               -- 4.1 DAYS WITHOUT NIGHT post
		shot(W(335, -28, 52), W(250, 0, 26), 62, 0.95),               -- 4.2 wide, high
	},
	[5] = {
		front("Grandpa", 11, 2, 1.0, 46, 0.93),                       -- 5.1 sharpening
		shot(function() return B.head("Grandpa") + V3(5, -5, -8) end, who("Grandpa", 0, 1, 0), 46, 0.93), -- 5.2 points up
		shot(W(333, 12, 12), W(318, -5, 7), 52, 0.94),                -- 5.3 the crowd
		shot(W(285, 10, 6), W(300, -2, 7), 50, 0.94),                 -- 5.4 laughing faces
		front("Grandpa", 14, -3, 0.8, 46, 0.94),                      -- 5.5 Grandpa
	},
	[6] = {
		shot(W(288, -3, 1.2), W(300, 1.9, 0.6), 40, 0.93),            -- 6.1 melting shoes
		shot(W(270, 12, 12), W(285, 0, 9), 46, 0.94),                 -- 6.2 the rope smokes
		front("Sam", 12, -2.5, 1.2, 46, 0.94),                        -- 6.3 Sam
	},
	[7] = {
		shot(function() return B.head("Sam") + V3(2, -3, -9) end, who("Sam", 0, 0.5, 0), 46, 0.93), -- 7.1 looks up
		shot(W(318, 32, 36), sunAt(0, 6, 0), 54, 0.94),               -- 7.2 the sun grins
	},
	[8] = {
		front("Sam", 10, 4, 1.4, 44, 0.93),                           -- 8.1 yelling
		shot(W(300, -30, 40), W(400, 0, 25), 58, 0.95),               -- 8.2 the oak in the square
		front("Dad", 13, -3, 1.0, 46, 0.93),                          -- 8.3 Dad
	},
	[9] = {
		shot(W(344, -24, 26), W(310, 0, 6), 56, 0.95),                -- 9.1 hauling
		shot(W(420, -72, 34), sunAt(0, 10, 0), 60, 0.95),             -- 9.2 the sun among the houses (after the jump)
		shot(W(412, 14, 12), W(398, 0, 9), 40, 0.93),                 -- 9.3 the rope round the oak
	},
	[10] = {
		shot(W(420, 62, 32), sunAt(0, 8, 0), 52, 0.94),               -- 10.1 the mouth opens
		shot(W(442, -48, 52), sunAt(0, 12, 0), 56, 0.95),             -- 10.2 laughs
	},
	[11] = {
		shot(W(470, -92, 72), sunAt(0, 6, 0), 64, 0.95),              -- 11.1 wide: houses, oak, sun
		shot(W(405, -30, 28), W(327, -43, 14), 52, 0.94),             -- 11.2 roofs burn
		front("Sam", 9, 3, 1.5, 48, 0.94),                            -- 11.3 the glow on Sam
	},
	[12] = {
		shot(W(440, -30, 80), W(150, 0, 10), 62, 0.96),                 -- 12.1 the sun glows low against the void
		shot(W(40, 0, 4), W(-215, 0, 10), 60, 0.96),                   -- 12.2 the road into the dark
		shot(W(120, -40, 50), W(-160, 0, 10), 60, 0.95),              -- 12.3 a bed waiting
	},
	[13] = {
		front("Sam", 9, 0, 1.2, 44, 0.93),                            -- 13.1 screams
		front("Dad", 12, -4, 1.0, 46, 0.93),                          -- 13.2 Dad frozen
		shot(W(402, -84, 42), sunAt(0, 16, 0), 56, 0.94),             -- 13.3 the sun looms
	},
	[14] = {
		front("Dad", 12, 2, 1.0, 46, 0.93),                           -- 14.1 Dad shakes his head
		shot(function() return B.head("Sam") + V3(3.5, -0.8, -10) end, function() return B.head("Sam") - V3(0, 1.8, 0) end, 52, 0.94), -- 14.2 Sam takes the axe
		shot(function() return B.head("Sam") + V3(17, -1.5, -2) end, function() return (B.head("Sam") + cut()) / 2 - V3(0, 1.5, 0) end, 60, 0.95), -- 14.3 the swing
	},
	[15] = {
		shot(W(290, -30, 100), sunAt(0, 0, 0), 62, 0.97),             -- 15.1 the sun falls away
		shot(W(300, -70, 50), sunAt(0, 0, 0), 62, 0.97),               -- 15.2 into the dark
		shot(W(300, -20, 30), W(150, 0, 2), 56, 0.95),                -- 15.3 the road cools
		front("Sam", 11, -3, 1.2, 46, 0.94),                          -- 15.4 relief
	},
	[16] = {
		shot(W(452, -42, 16), W(-150, 0, 60), 60, 0.97),               -- 16.1 lights over the dark
		shot(W(430, -45, 12), W(-215, 0, 230), 62, 0.97),             -- 16.2 the tiny lights come on over the dark
		front("Grandpa", 12, 0, 1.0, 46, 0.93),                       -- 16.3 Grandpa
		front("Grandpa", 9.5, -2, 1.0, 42, 0.9),                      -- 16.4 "Told you."
	},
}
for i = 1, 16 do
	local want = 0
	for _, b in ipairs(T.beats) do if b.line == i then want += 1 end end
	assert(#shots[i] == want, "line " .. i .. ": " .. #shots[i] .. " shots for " .. want .. " beats")
	SPEC[i] = {beats = shots[i], nowait = true}
end
return SPEC
