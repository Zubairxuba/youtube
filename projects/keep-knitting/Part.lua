-- "Keep Knitting" (15 lines, B4 arm A). Set SH built with {knit = true, sign = "KEEP\nKNITTING"}; motion on the client (SHM).
-- CAMERA/ACTING v6 (user 2026-12-10): people travel, every shot has one move (lead, truck, dolly, pan, tilt). Plan: PLAN.md.
-- STYLE SAMPLE: lines 1-3 are built; lines 4-15 hold a placeholder shot until the user rates the sample.
-- Street frame (SH.lua): x right, z toward the street, y up from the snow top; yaw 0 faces +z, yaw 90 faces +x.
local RS = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local T = require(RS:WaitForChild("Timeline"))
local V3, CF, rad = Vector3.new, CFrame.new, math.rad

local SPEC = {SET_KEEP = {"SH"}}
if not Run:IsClient() then
	for i = 1, 15 do SPEC[i] = {beats = {}} end
	return SPEC
end

local B = require(RS:WaitForChild("SHM"))
local SH = require(RS:WaitForChild("SH"))
local O = B.O
local function E(id, d) return T.ev[id] + (d or 0) end
local function BT(line, k)
	for _, b in ipairs(T.beats) do if b.line == line and b.k == k then return b.start end end
	error("no beat " .. line .. "." .. k)
end
local function A(x, y, z) return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0)) end
local function W(x, y, z) return O + V3(x, y, z) end
local function sm(u) u = math.clamp(u, 0, 1); return u * u * (3 - 2 * u) end
local function lerp(a, b, u) return a + (b - a) * u end

---------------------------------------------------------------- poses (+X on a shoulder or hip swings forward, + on Waist leans forward, - on Neck looks up)
local PO = {}
PO.stand = {}
PO.knitA = {Neck = A(16), LeftShoulder = A(52, 0, 14), RightShoulder = A(52, 0, -14), LeftElbow = A(64), RightElbow = A(58)}
PO.knitB = {Neck = A(16), LeftShoulder = A(46, 0, 12), RightShoulder = A(58, 0, -16), LeftElbow = A(56), RightElbow = A(66)}
PO.wave = {Neck = A(8), LeftShoulder = A(52, 0, 14), LeftElbow = A(62), RightShoulder = A(95, 0, 70), RightElbow = A(40)}     -- out to his side, clear of his face
PO.waveB = {Neck = A(8), LeftShoulder = A(52, 0, 14), LeftElbow = A(62), RightShoulder = A(95, 0, 55), RightElbow = A(70)}
PO.shockKnit = {Waist = A(-6), Neck = A(-4), LeftShoulder = A(40, 0, 22), RightShoulder = A(40, 0, -22), LeftElbow = A(48), RightElbow = A(48)}
PO.run = {Waist = A(14), LeftShoulder = A(40, 0, -10), RightShoulder = A(-20, 0, 10), LeftElbow = A(60), RightElbow = A(60)}
PO.bite = {Waist = A(30), Neck = A(10), LeftShoulder = A(-18, 0, -12), RightShoulder = A(-18, 0, 12), LeftElbow = A(20), RightElbow = A(20)}   -- hands back: her face stays clear
PO.momKnitA = {Waist = A(10), Neck = A(14), LeftShoulder = A(56, 0, 14), RightShoulder = A(56, 0, -14), LeftElbow = A(66), RightElbow = A(60)}
PO.momKnitB = {Waist = A(10), Neck = A(14), LeftShoulder = A(48, 0, 12), RightShoulder = A(62, 0, -16), LeftElbow = A(58), RightElbow = A(68)}
PO.relief = {Waist = A(-4), Neck = A(-6), LeftShoulder = A(46, 0, 12), RightShoulder = A(46, 0, -12), LeftElbow = A(50), RightElbow = A(50)}

local function key(list, t, f) f[1] = t; list[#list + 1] = f end
local function jump(list, t, f) list[#list + 1] = {t}; f[1] = t; list[#list + 1] = f end
-- off stage = under the snow (v6 cameras look every way, so a parking row would show up in the background)
local function park(list, t) jump(list, t, {x = 0, z = 60, h = -40, yaw = 0, pose = PO.stand, walk = 0, cad = 1, heave = 0}) end
-- knitting hands: alternate two poses every 0.22 s from t0 to t1, keeping the other fields
local function knitting(list, t0, t1, a, b, extra)
	local k = 0
	while t0 + k * 0.22 < t1 do
		local f = {pose = (k % 2 == 0) and (a or PO.knitA) or (b or PO.knitB)}
		for n, v in pairs(extra or {}) do f[n] = v end
		key(list, t0 + k * 0.22, f); k += 1
	end
end
local function stable(list)
	for i, r in ipairs(list) do r.__i = i end
	table.sort(list, function(p, q) if p[1] ~= q[1] then return p[1] < q[1] end return p.__i < q.__i end)
	for _, r in ipairs(list) do r.__i = nil end
end

---------------------------------------------------------------- the people (lines 1-3)
local WALKZ, SPEED = 3.6, 2.6                  -- Sam walks the sidewalk toward +x; stride matches walk 0.75 (no foot slide)
local SAM_STOP = E("dropped2", 0.05)           -- he stops when the stitch drops
local X0 = 4.5 - SPEED * SAM_STOP              -- ...in front of his own right window (x 5.8)
local function samX(t) return X0 + SPEED * math.min(t, SAM_STOP) end

local sam = {{0, x = X0, z = WALKZ, h = 0, yaw = 90, pose = PO.knitA, mood = "determined", walk = 0.75, heave = 0}}
key(sam, SAM_STOP, {x = samX(SAM_STOP), z = WALKZ, yaw = 90, walk = 0.75})
knitting(sam, 0, E("dropped2", -0.05))
key(sam, E("dropped2", 0.15), {x = samX(SAM_STOP), yaw = 90, walk = 0, pose = PO.shockKnit, mood = "shocked"})
key(sam, E("wave2", -0.25), {yaw = 45, pose = PO.shockKnit, mood = "grin"})     -- turns to the dog running up beside him
key(sam, E("wave2", 0), {pose = PO.wave}); key(sam, E("wave2", 0.25), {pose = PO.waveB}); key(sam, E("wave2", 0.5), {pose = PO.wave})
key(sam, E("dog2", 0.05), {pose = PO.waveB, mood = "grin"})
jump(sam, BT(2, 2), {x = samX(SAM_STOP), z = WALKZ, yaw = 25, walk = 0, pose = PO.knitA, mood = "grin"})
key(sam, E("frost2", 0.1), {yaw = 25, pose = PO.knitA, mood = "worried"})
key(sam, E("frost2", 0.5), {yaw = 20, pose = PO.shockKnit, mood = "scared"})       -- the frost behind him: he freezes, eyes wide
jump(sam, BT(3, 1), {x = samX(SAM_STOP), z = WALKZ, yaw = 25, walk = 0, pose = PO.shockKnit, mood = "scared"})
key(sam, E("teeth3", 0.1), {pose = PO.shockKnit, mood = "shocked"})
key(sam, E("shut3", 0.1), {pose = PO.relief, mood = "grin"})
park(sam, BT(4, 1))
stable(sam)

local MOMZ, MOM_AT = 4.6, 9.0                  -- 4.6 from Sam: her knitting hands stay clear of his arms (contact check)
local mom = {}
park(mom, 0)
jump(mom, BT(3, 1), {x = 12.5, z = MOMZ, h = 0, yaw = -90, pose = PO.run, mood = "determined", walk = 1.2, cad = 1.8, heave = 0})
key(mom, E("caught3", -0.05), {x = MOM_AT, z = MOMZ, yaw = -90, walk = 1.2, pose = PO.run})
key(mom, E("caught3", 0.15), {x = MOM_AT, yaw = -60, walk = 0, pose = PO.bite, mood = "determined"})
key(mom, E("teeth3", 0.15), {pose = PO.bite})
knitting(mom, E("shut3", -0.6), E("shut3", 0.2), PO.momKnitA, PO.momKnitB, {yaw = -25, mood = "grin"})   -- knits toward the street, not into Sam
park(mom, BT(4, 1))
stable(mom)

local function idle(list) park(list, 0) end
local dad, grandpa, juno, leo = {}, {}, {}, {}
idle(dad); idle(grandpa); idle(juno); idle(leo)

---------------------------------------------------------------- the dog: runs up beside Sam on line 2, sits by him, trots aside for Mom
local DOGZ = 7.2                               -- runs up the street side, clear of Sam's arms
local function dog(t)
	if t < BT(2, 1) or t >= BT(4, 1) then return nil end
	local SX0 = samX(SAM_STOP)
	local stopX, stopZ = SX0 + 3.6, 4.8
	local face = math.deg(math.atan2(SX0 - stopX, WALKZ - stopZ))                -- looking up at Sam (yaw 0 = +z, 90 = +x)
	if t < BT(3, 1) then
		local t0, t1 = BT(2, 1), E("wave2", 0.1)
		local u = (t - t0) / (t1 - t0)
		if u < 1 then return {x = lerp(stopX - 11, stopX, u), z = lerp(DOGZ, stopZ, sm((u - 0.82) / 0.18)), yaw = lerp(90, face, sm((u - 0.85) / 0.15)), run = 1} end
		return {x = stopX, z = stopZ, yaw = face, run = 0, wag = 1}                -- ahead of Sam on his path, turned up to him
	end
	return {x = SX0 - 3.4, z = 6.4, yaw = 90, run = 0, wag = 1}                   -- on Sam's other side, watching Mom come in
end
local DOG_BODY_Y = 1.25                         -- the store Beagle is 2.5 tall; its nose is local -Z, so yaw + 180 matches the actors' yaw
local function dogBody(t)
	local d = dog(t); if not d then return nil end
	local run = d.run or 0
	local bob = run * 0.15 * math.abs(math.sin(t * 12))                            -- bounce-trot (a rigid mesh must not glide)
	local rock = run * 5 * math.sin(t * 12) + (d.wag or 0) * 2 * math.sin(t * 9)    -- pitch rock on the run, a small happy sway when it stands
	return CF(W(d.x, DOG_BODY_Y + bob, d.z)) * A(0, d.yaw + 180, 0) * A(rock, 0, 0)
end

---------------------------------------------------------------- the scarf: lies on the snow, then a short run up to Sam's needles
local SC = SH.SCARF
local function needlesAt()
	local l, r = B.handCF("Sam", "Left").Position, B.handCF("Sam", "Right").Position
	if (l - r).Magnitude > 1.6 then return l end                                  -- waving: the needles stay in his left hand
	return (l + r) / 2
end
local function needleCF() return CF(needlesAt()) * B.root("Sam").Rotation * A(-25, 0, 0) * CF(0, 0, -1.0) end   -- held at the back end: the sticks and rows sit out in front of his jacket
local function strandPts()
	local root = B.root("Sam")
	local n = (needleCF() * CF(0, -0.45, -0.3)).Position                          -- under the knitted rows on the needles
	local fwd = (root.LookVector * V3(1, 0, 1)).Unit
	local base = V3(root.Position.X, O.Y + 0.15, root.Position.Z)
	local drop = base + fwd * 2.0                                                  -- down to the snow in front of him, past his stride (feet are 1 stud)
	local G = V3(math.min(root.Position.X, samX(SAM_STOP)) - 2.0, O.Y + 0.15, O.Z + SC.z)   -- where the yarn meets the laid scarf (frozen once he stops)
	local right = (root.RightVector * V3(1, 0, 1)).Unit
	local side = ((G - base):Dot(right) >= 0) and right or -right
	local P = base + side * 1.8 + fwd * 1.2                                        -- around him on the scarf's side, never under his feet
	return n, drop, G, P
end
local function scarf(t, i, base)
	if t >= BT(4, 1) then return base end                                         -- (placeholder after the sample)
	local _, _, G = strandPts()
	if base.Position.X <= G.X then return base end                                 -- laid scarf: world-fixed stripes, grows as he walks
	return nil                                                                     -- not knitted yet
end
local function yarn(a, b)                                                          -- a 0.14 strand from a to b
	local len = math.max((b - a).Magnitude, 0.05)
	return CFrame.lookAt((a + b) / 2, b), V3(1, 1, len)
end

---------------------------------------------------------------- props
local PROPS = {}
PROPS.Needles = function(t)
	if t >= BT(4, 1) then return nil end
	return needleCF()
end
local WIN = V3(5.8, 7.8, -7.62)                                                    -- Sam's right front window
local function frostK(t)
	if t < E("frost2", -0.05) then return 0 end
	local k = sm((t - E("frost2", -0.05)) / 1.3)
	if t > E("shut3", -0.1) then k = k * (1 - sm((t - E("shut3", -0.1)) / 0.6)) end
	return k
end
PROPS.StrandA = function(t) if t >= BT(4, 1) then return nil end local n, _, _, P = strandPts(); return yarn(n, P) end   -- one clean line from the needles down beside him
PROPS.StrandC = function(t) if t >= BT(4, 1) then return nil end local _, _, G, P = strandPts(); return yarn(P, G) end
PROPS.Frost = function(t)
	local k = frostK(t)
	if k < 0.02 or t >= BT(4, 1) then return nil end
	return CF(W(WIN.X - 1.9 + 1.9 * k, WIN.Y - 2.0 + 2.0 * k, WIN.Z)), V3(k, k, 1)  -- grows from the lower-left corner
end
PROPS.Loop = function(t)
	if t < E("dropped2", -0.05) or t >= E("shut3", 0.05) or t >= BT(4, 1) then return nil end
	local tip = (needleCF() * CF(0.12, 0, -0.9)).Position                         -- the right needle's tip
	if t < E("caught3", 0.1) then return CF(tip) end
	local mouth = (B.root("Mom") * CF(0, 1.2, -1.2)).Position                     -- into Mom's teeth, then she knits it shut
	return CF(tip:Lerp(mouth, sm((t - E("caught3", 0.1)) / 0.45)))
end
PROPS.Fog = function(t)                                                            -- the Cold at the end of the street; edges in on "walks in"
	local x = -112 + 8 * sm((t - E("cold1", 0.0)) / 0.9) - 6 * sm((t - E("shut3", 0)) / 1.0)
	return CF(W(x, 17, 10))
end
PROPS.CloudDeck = function() return CF(W(0, 120, 0)) end                          -- overcast grey sky (as Keep Shoveling)
PROPS.DogBody = dogBody

---------------------------------------------------------------- light: grey snowy overcast (Keep Shoveling's measured look)
local function lk(t, f) f[1] = t; return f end
local base = {br = 1.4, ex = -0.7, ar = 150, ag = 156, ab = 168, tr = 226, tg = 232, tb = 246, sat = -0.12, con = 0.12, cb = -0.03, ad = 0.3, dr = 186, dg = 190, db = 198, hz = 2.0, cl = 0.95}
local light = {lk(0, base)}

local story = {
	actors = {Sam = sam, Dad = dad, Mom = mom, Grandpa = grandpa, Juno = juno, Leo = leo},
	drift = function() return nil end, giant = function() return nil end, props = PROPS, chains = {Scarf = scarf},
	bursts = {}, flights = {}, light = light, fill = 0.9, shakes = {},
}
-- the only contacts allowed by SHM's contact check: Sam's hands on his needles, the loop in Mom's teeth
story.contactOK = function(a, b, t)
	if a:sub(1, 8) == "Needles." and (b == "Sam.LeftHand" or b == "Sam.RightHand") then return true end
	if a:sub(1, 5) == "Loop." and b:sub(1, 4) == "Mom." and b:find("Head") and t > E("caught3", 0.3) then return true end
	return false
end
story.warm = function() return W(X0 + 7.5, 4.8, WALKZ - 2.5), W(X0, 4.4, WALKZ), 50 end
task.spawn(B.start, story)

---------------------------------------------------------------- cameras v6: one lens (FOV 50), eye level, one motivated move per shot.
-- Walk shots follow the ROOT at a fixed height (no step bob in the frame); aims sit at head height.
local FOV, EYE, HEAD = 50, 4.8, 4.4
local function rt(n, ox, y, oz) return function() local p = B.root(n).Position; return V3(p.X + ox, O.Y + y, p.Z + oz) end end
local function mid(a, b, y, oz) return function() local p = (B.root(a).Position + B.root(b).Position) / 2; return V3(p.X, O.Y + y, p.Z + (oz or 0)) end end
local function at(v) return function() return v end end
local function cam(keys, ease) local out = {hold = true, ease = ease}; for _, k in ipairs(keys) do out[#out + 1] = {k[1], k[2], k[3], FOV} end; return out end

local SX = samX(SAM_STOP)
local shots = {
	[1] = {
		-- 1.1 LEAD: ahead of Sam on the house side, 20 deg off his path; he knits toward us, the scarf and the street run back to the Cold
		cam({{0, rt("Sam", 9.6, EYE, -3.2), rt("Sam", 0, HEAD - 0.6, 0)}, {1, rt("Sam", 8.6, EYE, -2.9), rt("Sam", 0, HEAD - 0.6, 0)}}),
		-- 1.2 PAN: the camera holds; it turns from Sam down the scarf to the white wall of the Cold at the end of the street
		cam({{0, at(W(5, EYE, 8.5)), rt("Sam", 0, HEAD, 0)}, {0.25, at(W(5, EYE, 8.5)), rt("Sam", 0, HEAD, 0)}, {1, at(W(5, EYE, 8.5)), at(W(-104, 11, 6))}}, true),
	},
	[2] = {
		-- 2.1 DOLLY IN: 3/4 front from the street side; he walks, drops the stitch, the dog runs up beside him, he waves
		cam({{0, rt("Sam", 6.4, EYE, 8.6), rt("Sam", 0.6, HEAD - 1.9, 0.8)}, {1, rt("Sam", 5.4, EYE, 7.3), rt("Sam", 1.0, HEAD - 1.7, 0.6)}}),   -- aim at his waist: feet and the dog in frame
		-- 2.2 TILT UP: low in the street, from the dangling loop up past his face to the frost crawling over the window behind him
		cam({{0, at(W(SX + 4.0, 2.6, WALKZ + 8.0)), at(W(SX + 0.6, 1.4, WALKZ + 0.6))}, {1, at(W(SX + 4.0, 2.6, WALKZ + 8.0)), at(W(SX + 0.6, 5.4, -0.5))}}, true),
	},
	[3] = {
		-- 3.1 TRUCK: the camera runs in with Mom from screen-right and settles on the two-shot as she bites the loop and knits it shut
		cam({{0, rt("Mom", 0, EYE, 11), rt("Mom", 0, HEAD - 0.6, 0)}, {0.4, mid("Sam", "Mom", EYE, 14.5), mid("Sam", "Mom", 3.6)}, {1, mid("Sam", "Mom", EYE, 13.5), mid("Sam", "Mom", 3.6)}}, true),
	},
}
-- lines 4-15: placeholder (the sample is lines 1-3)
for i = 4, 15 do
	shots[i] = {}
	for _, b in ipairs(T.beats) do if b.line == i then table.insert(shots[i], cam({{0, at(W(0, EYE, 14)), at(W(0, HEAD, 0))}})) end end
end
for i = 1, 15 do
	local want = 0
	for _, b in ipairs(T.beats) do if b.line == i then want += 1 end end
	assert(#shots[i] == want, "line " .. i .. ": " .. #shots[i] .. " shots for " .. want .. " beats")
	SPEC[i] = {beats = shots[i], nowait = true}
end
return SPEC
