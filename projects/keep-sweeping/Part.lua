-- "Keep Sweeping" (14 lines, 26 beats, B4 arm A). Set SW (one living room); all motion and light on the client (SWM). Plan: PLAN.md.
-- Room frame (SW.lua): x right, z toward the camera, y up from the floor top. Everybody faces +z (the camera) at yaw 0; yaw -90 faces -x (the window).
local RS = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local T = require(RS:WaitForChild("Timeline"))
local V3, CF, rad = Vector3.new, CFrame.new, math.rad

local SPEC = {SET_KEEP = {"SW"}}
if not Run:IsClient() then
	for i = 1, 14 do SPEC[i] = {beats = {}} end
	return SPEC
end

local B = require(RS:WaitForChild("SWM"))
local O = B.O
local function L(n, d) return T.shots[n].start + (d or 0) end
local function E(id, d) return T.ev[id] + (d or 0) end
local function BT(line, k)
	for _, b in ipairs(T.beats) do if b.line == line and b.k == k then return b.start end end
	error("no beat " .. line .. "." .. k)
end
local function A(x, y, z) return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0)) end
local function W(x, y, z) return O + V3(x, y, z) end

---------------------------------------------------------------- poses (R15 joints; +X on a shoulder or hip swings forward, + on Waist leans forward)
local PO = {}
PO.stand = {}
PO.sweepA = {Waist = A(14), Neck = A(-10), LeftShoulder = A(52, 0, -6), RightShoulder = A(50, 0, 6), LeftElbow = A(34), RightElbow = A(34), LeftHip = A(-8), RightHip = A(10)}
PO.sweepB = {Waist = A(12), Neck = A(-8), LeftShoulder = A(24, 0, -6), RightShoulder = A(22, 0, 6), LeftElbow = A(30), RightElbow = A(30), LeftHip = A(10), RightHip = A(-8)}
PO.lean = {Waist = A(8), Neck = A(-6), LeftShoulder = A(70, 0, -6), RightShoulder = A(70, 0, 6), LeftElbow = A(50), RightElbow = A(50)}
PO.yawn = {Waist = A(-8), Neck = A(-22), LeftShoulder = A(165, 0, -22), RightShoulder = A(165, 0, 22), LeftElbow = A(10), RightElbow = A(10)}
PO.shock = {Waist = A(-6), Neck = A(-6), LeftShoulder = A(35, 0, -30), RightShoulder = A(35, 0, 30), LeftElbow = A(20), RightElbow = A(20)}
PO.swat = {Waist = A(16), LeftShoulder = A(30, 0, -8), RightShoulder = A(110, 0, 12), RightElbow = A(20), LeftElbow = A(30)}
PO.wind = {Waist = A(-14), LeftShoulder = A(170, 0, -14), RightShoulder = A(175, 0, 8), LeftElbow = A(30), RightElbow = A(40)}
PO.chop = {Waist = A(28), LeftShoulder = A(60, 0, -10), RightShoulder = A(60, 0, 10), LeftElbow = A(20), RightElbow = A(20)}
PO.kneel = {Waist = A(38), Neck = A(-6), LeftHip = A(38), RightHip = A(38), LeftKnee = A(-60), RightKnee = A(-60), LeftShoulder = A(30, 0, -8), RightShoulder = A(30, 0, 8), LeftElbow = A(20), RightElbow = A(20)}
PO.holdUp = {Neck = A(0), RightShoulder = A(120, 0, 14), RightElbow = A(50), LeftShoulder = A(20, 0, -10), LeftElbow = A(20)}
PO.poke = {Waist = A(18), Neck = A(-10), LeftShoulder = A(48, 0, -8), RightShoulder = A(52, 0, 8), LeftElbow = A(40), RightElbow = A(40), LeftHip = A(-10), RightHip = A(14)}
PO.look = {Waist = A(-4), Neck = A(-4), LeftShoulder = A(30, 0, -14), RightShoulder = A(30, 0, 14), LeftElbow = A(18), RightElbow = A(18)}
PO.point = {Waist = A(-4), LeftShoulder = A(20, 0, -12), RightShoulder = A(95, 0, -24), RightElbow = A(6)}
PO.yell = {Waist = A(8), Neck = A(-10), LeftShoulder = A(150, 0, -20), RightShoulder = A(150, 0, 20), LeftElbow = A(14), RightElbow = A(14)}
PO.clutch = {Waist = A(6), LeftShoulder = A(70, 0, -14), RightShoulder = A(70, 0, 14), LeftElbow = A(100), RightElbow = A(100)}
PO.shake = {Neck = A(0, 26, 0), LeftShoulder = A(70, 0, -14), RightShoulder = A(70, 0, 14), LeftElbow = A(100), RightElbow = A(100)}
PO.pull = {Waist = A(16), LeftShoulder = A(75, 0, -10), RightShoulder = A(80, 0, 10), LeftElbow = A(40), RightElbow = A(40)}
PO.throw = {Waist = A(-10), LeftShoulder = A(30, 0, -10), RightShoulder = A(165, 0, 8), RightElbow = A(30)}
PO.sit = {Waist = A(-2), LeftHip = A(90), RightHip = A(90), LeftKnee = A(-90), RightKnee = A(-90), LeftShoulder = A(30, 0, -8), RightShoulder = A(45, 0, 8), LeftElbow = A(60), RightElbow = A(70)}
PO.sitHold = {Waist = A(-2), LeftHip = A(90), RightHip = A(90), LeftKnee = A(-90), RightKnee = A(-90), LeftShoulder = A(55, 0, -8), RightShoulder = A(55, 0, 8), LeftElbow = A(80), RightElbow = A(80)}
PO.offer = {Waist = A(6), LeftShoulder = A(20, 0, -10), RightShoulder = A(85, 0, -20), RightElbow = A(25)}
PO.cheer = {LeftShoulder = A(170, 0, -20), RightShoulder = A(170, 0, 20)}

local PARK = {Sam = {x = -11.5, z = -7.5}, Dad = {x = 11.0, z = -7.0}, Mom = {x = 12.0, z = -4.0}, Grandpa = {x = -11.5, z = 4.0}}
local function park(list, name, t, extra)
	local f = {x = PARK[name].x, z = PARK[name].z, h = 0, yaw = 0, pose = PO.stand}
	for k, v in pairs(extra or {}) do f[k] = v end
	list[#list + 1] = {t}; f[1] = t; list[#list + 1] = f
end
-- alternate two poses every dt seconds between t0 and t1
local function alt(list, t0, t1, a, b, dt)
	local i = 0
	local t = t0
	while t < t1 do list[#list + 1] = {t, pose = (i % 2 == 0) and a or b}; i += 1; t += dt or 0.3 end
end
-- a jump: the previous state until t, then the new fields at t
local function jump(list, t, f) list[#list + 1] = {t}; f[1] = t; list[#list + 1] = f end
local function stable(list)
	for i, r in ipairs(list) do r.__i = i end
	table.sort(list, function(a, b) if a[1] ~= b[1] then return a[1] < b[1] end return a.__i < b.__i end)
	for _, r in ipairs(list) do r.__i = nil end
end

---------------------------------------------------------------- the people
local SAMC = {x = -1.2, z = -2.2}
local SEAT = 3.55
local sam = {{0, x = -1.0, z = -5.2, h = 0, yaw = 35, pose = PO.sweepA, mood = "determined"}}
alt(sam, 0.2, 3.35, PO.sweepA, PO.sweepB, 0.3)
sam[#sam + 1] = {3.4, pose = PO.swat, mood = "angry"}; sam[#sam + 1] = {3.75, pose = PO.sweepA, mood = "scared"}
alt(sam, 3.9, 5.2, PO.sweepA, PO.sweepB, 0.3)
jump(sam, BT(2, 1), {x = SAMC.x, z = SAMC.z, pose = PO.lean, mood = "blank"})
sam[#sam + 1] = {E("yawn2", -0.5), pose = PO.lean}; sam[#sam + 1] = {E("yawn2", -0.1), pose = PO.yawn, mood = "shocked"}
sam[#sam + 1] = {E("yawn2", 0.9), pose = PO.yawn}; sam[#sam + 1] = {E("yawn2", 1.1), pose = PO.lean, mood = "blank"}
sam[#sam + 1] = {E("rose2", 0.15), pose = PO.lean}; sam[#sam + 1] = {E("rose2", 0.4), pose = PO.shock, mood = "scared"}
park(sam, "Sam", BT(3, 1))
park(sam, "Sam", BT(4, 1))
jump(sam, BT(4, 2), {x = -2.2, z = -5.5, h = -0.55, yaw = -30, pose = PO.kneel, mood = "suspicious"})
sam[#sam + 1] = {BT(4, 2) + 1.0, yaw = 25, mood = "worried"}
park(sam, "Sam", BT(5, 1))
jump(sam, BT(6, 1), {x = 3.5, z = -6.3, h = 0, yaw = -25, pose = PO.poke, mood = "worried"})
sam[#sam + 1] = {E("soft6", -0.2), pose = PO.poke}; sam[#sam + 1] = {E("soft6", 0.15), pose = PO.shock, mood = "shocked"}
sam[#sam + 1] = {BT(7, 1), yaw = -30, pose = PO.look, mood = "suspicious"}
sam[#sam + 1] = {BT(7, 2) + 0.3, yaw = 0, pose = PO.shock, mood = "scared"}
sam[#sam + 1] = {E("stared7", -0.2), mood = "scared"}; sam[#sam + 1] = {E("stared7", 0.4), mood = "shocked"}
jump(sam, BT(8, 1), {x = -0.3, z = -3.6, yaw = 0, pose = PO.point, mood = "angry"})
jump(sam, BT(9, 1), {x = -0.4, z = -2.8, pose = PO.sweepA, mood = "determined"})
alt(sam, BT(9, 1) + 0.3, E("sank9") + 0.2, PO.sweepA, PO.sweepB, 0.3)
jump(sam, BT(10, 1), {x = -2.2, z = 1.8, h = 0, pose = PO.shock, mood = "scared"})
local bulgeH = {{BT(10, 1), 0}, {E("rose10", 0.15), 0.1}, {E("rose10", 1.1), 2.0}}   -- Sam rides the rising floor
park(sam, "Sam", BT(10, 2))
jump(sam, BT(11, 1), {x = -0.4, z = -0.5, h = 0, pose = PO.yell, mood = "scared"})
sam[#sam + 1] = {E("screamed11", 0.3), mood = "angry"}
park(sam, "Sam", BT(12, 1))
jump(sam, BT(12, 2), {x = -9.4, z = 0.6, yaw = 15, pose = PO.pull, mood = "determined"})
sam[#sam + 1] = {E("threw12", -0.3), pose = PO.pull}; sam[#sam + 1] = {E("threw12", -0.05), pose = PO.throw, mood = "angry"}
sam[#sam + 1] = {E("threw12", 0.5), pose = PO.stand, mood = "grin"}
jump(sam, BT(13, 1), {x = -4.2, z = -7.7, h = SEAT - 1.1, yaw = 0, pose = PO.sit, mood = "scared"})
sam[#sam + 1] = {BT(13, 2), pose = PO.sitHold, mood = "grin"}

local dad = {{0, x = -7.0, z = -1.5, h = 0, yaw = 35, pose = PO.sweepA, mood = "determined"}}
alt(dad, 0.2, 5.2, PO.sweepA, PO.sweepB, 0.3)
jump(dad, BT(1, 2), {x = -4.6}); jump(dad, BT(1, 3), {x = -7.0})
jump(dad, BT(3, 1), {x = -1.6, z = -2.2, pose = PO.sweepA, mood = "angry"})
dad[#dad + 1] = {E("swept3", -0.5), pose = PO.wind}; dad[#dad + 1] = {E("swept3", -0.12), pose = PO.wind}
dad[#dad + 1] = {E("swept3", 0.15), pose = PO.chop, mood = "angry"}
dad[#dad + 1] = {E("hissed3", -0.2), pose = PO.chop}; dad[#dad + 1] = {E("hissed3", 0.2), pose = PO.shock, mood = "scared"}
park(dad, "Dad", BT(4, 1))
jump(dad, BT(9, 1), {x = -4.6, z = -2.8, pose = PO.sweepA, mood = "determined"})
alt(dad, BT(9, 1) + 0.3, E("sank9") + 0.2, PO.sweepA, PO.sweepB, 0.3)
jump(dad, BT(11, 1), {x = -5.2, z = -0.5, pose = PO.clutch, mood = "scared"})
jump(dad, BT(12, 1), {x = -1.0, z = -0.5, pose = PO.clutch, mood = "stare"})
for i = 0, 5 do dad[#dad + 1] = {BT(12, 1) + 0.1 + i * 0.2, pose = (i % 2 == 0) and PO.shake or PO.clutch} end
park(dad, "Dad", BT(12, 2))
park(dad, "Dad", BT(13, 1))

local mom = {{0, x = 5.0, z = -0.5, h = 0, yaw = 35, pose = PO.sweepB, mood = "determined"}}
alt(mom, 0.2, 5.2, PO.sweepA, PO.sweepB, 0.3)
jump(mom, BT(1, 2), {x = 3.4}); jump(mom, BT(1, 3), {x = 5.0})
jump(mom, BT(4, 1), {x = 4.6, z = -1.2, pose = PO.sweepA, mood = "determined"})   -- sweeping under the dining table
alt(mom, BT(4, 1) + 0.3, BT(4, 2), PO.sweepA, PO.sweepB, 0.3)
park(mom, "Mom", BT(4, 2))
jump(mom, BT(9, 1), {x = 3.8, z = -2.8, pose = PO.sweepA, mood = "determined"})
alt(mom, BT(9, 1) + 0.3, E("sank9") + 0.2, PO.sweepA, PO.sweepB, 0.3)
jump(mom, BT(11, 1), {x = 4.8, z = -0.5, pose = PO.shock, mood = "scared"})
mom[#mom + 1] = {E("screamed11", 0.3), pose = PO.yell}
park(mom, "Mom", BT(13, 1))

local grandpa = {{0, x = -11.5, z = 4.0, h = 0, yaw = 0, pose = PO.stand, mood = "neutral"}}
jump(grandpa, BT(5, 1), {x = -0.4, z = -2.2, pose = PO.holdUp, mood = "grin"})
grandpa[#grandpa + 1] = {E("swears5", -0.2), mood = "grin"}
park(grandpa, "Grandpa", BT(6, 1))
jump(grandpa, BT(10, 2), {x = 9.5, z = -0.7, h = 2.2 - 1.1, yaw = -22, pose = PO.sit, mood = "neutral"})   -- seated at the table
grandpa[#grandpa + 1] = {E("dropped10", -0.1), mood = "neutral"}; grandpa[#grandpa + 1] = {E("dropped10", 0.1), mood = "shocked", pose = PO.shock}
jump(grandpa, BT(14, 1), {x = -0.2, z = -5.0, h = 0, pose = PO.offer, mood = "grin"})
grandpa[#grandpa + 1] = {BT(14, 2), pose = PO.stand, mood = "grin"}
grandpa[#grandpa + 1] = {E("wrote14", -0.2), mood = "sly"}

---------------------------------------------------------------- Biscuit
local D0 = {x = 0, z = -2.2, y = -3, s = 1, sz = 1, flat = 0, yaw = 0, teeth = 0, open = 0, ear = 0, calm = 0, vis = 0}
local bunny = {{0, x = D0.x, z = D0.z, y = D0.y, s = D0.s, sz = D0.sz, flat = 0, yaw = 0, teeth = 0, open = 0, ear = 0, calm = 0, vis = 0}}
local function bk(t, f) f[1] = t; bunny[#bunny + 1] = f end
local function bjump(t, f) bk(t, {}); bk(t, f) end   -- hold the old state until t, then the new one
bk(E("rose2", -0.1), {vis = 0}); bk(E("rose2", -0.1), {vis = 1, x = 1.9, z = -0.8, y = -2.6, s = 1})
bk(E("rose2", 0.6), {y = 0.15}); bk(E("rose2", 0.85), {y = 0})
bjump(BT(3, 1), {x = 1.3, z = -0.5, y = 0}); bk(E("swept3", -0.02), {flat = 0}); bk(E("swept3", 0.13), {flat = 1, ear = 20})
bk(E("hissed3", -0.25), {flat = 0.9}); bk(E("hissed3", 0.15), {flat = 0.45, open = 1, teeth = 1, ear = -35})
bk(BT(4, 1), {vis = 1}); bk(BT(4, 1), {vis = 0})
-- behind the sofa: heaves, then rises
bk(BT(6, 1), {vis = 0}); bk(BT(6, 1), {vis = 1, x = 2.0, z = -11.6, y = -4.7, s = 2.9, sz = 0.55, flat = 0, open = 0, teeth = 0, ear = 0, yaw = 0})
bk(E("soft6", 0.1), {y = -4.7}); bk(E("soft6", 0.35), {y = -4.3}); bk(E("breathed6", 0), {y = -4.7}); bk(E("breathed6", 0.3), {y = -4.1}); bk(E("breathed6", 0.7), {y = -4.7})
bk(BT(7, 2) + 0.2, {y = -4.7}); bk(BT(7, 2) + 1.2, {y = 0.1}); bk(BT(7, 2) + 1.5, {y = 0, ear = 10})
-- onto the rug, then it sinks
bjump(BT(9, 1), {x = -2.0, z = -6.9, y = 0, sz = 0.6, ear = 0})
bk(BT(9, 2), {y = 0}); bk(E("sank9", 0.3), {y = -3.2, ear = -20}); bk(E("sank9", 1.1), {y = -6.8})
-- hissing at the brooms, half out of the rug
bk(L(11, -0.6), {y = -6.8, x = 1.4, z = -5.0, yaw = -8, open = 0, teeth = 0}); bk(L(11, 0.3), {y = -1.5, open = 1, teeth = 1, ear = -35})
bk(L(11, 1.8), {y = -1.5}); bk(BT(12, 1), {y = -6.8, open = 0, teeth = 0})
-- crawls out, sneezes, shrinks, curls up
bjump(BT(13, 1), {x = 2.5, z = -3.6, y = -6.8, yaw = 0, ear = 0, s = 2.9, sz = 0.7}); bk(BT(13, 1) + 0.9, {y = 0})
bk(E("sneezed13", -0.15), {ear = 25, open = 0}); bk(E("sneezed13", 0.0), {open = 1, ear = -15, s = 2.9}); bk(E("sneezed13", 0.5), {open = 0, s = 1.25, ear = 0, calm = 0.8, y = 0})
bjump(BT(13, 2), {x = -3.9, z = -6.2, y = 4.0, s = 0.8, sz = 1, flat = 0.3, calm = 1, ear = -70})
bk(BT(14, 2), {flat = 0.2})
stable(bunny)

---------------------------------------------------------------- props
-- brooms are placed from the owner's root (top T, bristles B in the owner's frame; front is -Z): the arms only suggest the grip
local function bar(T0, B0)
	return CFrame.lookAt(T0, B0) * CF(0, 0, -1.1) * A(90, 0, 0)
end
local function rootPt(owner, x, y, z) return B.root(owner) * V3(x, y, z) end
-- the handle runs from the floor point Bp through the right hand and 0.9 beyond it: the hand always holds the broom
local function hold(owner, Bp)
	local h = B.handCF(owner, "Right").Position
	return bar(h + (h - Bp).Unit * 0.9, Bp)
end
local function hand(owner, t)   -- sweeping: bristles brush the floor ahead, across the frame
	return hold(owner, rootPt(owner, -0.6 + 0.9 * math.sin(t * 10.5), -2.9, -2.8))
end
local function clutchBroom(owner) return hold(owner, rootPt(owner, 0.5, -2.9, -0.8)) end
local function swingBroom(owner, t)   -- Dad: up over the shoulder, then down onto the floor ahead
	local u = math.clamp((t - E("swept3", -0.45)) / 0.3, 0, 1)
	local v = math.clamp((t - E("swept3", 0.0)) / 0.2, 0, 1)
	local up = u * (1 - v)
	return hold(owner, rootPt(owner, 0.2, -2.9 + 5.8 * up, -2.8 + 3.2 * up))
end
local FLOOR = {a = CF(O + V3(0.8, 0.35, 0.8)) * A(0, 35, 90), b = CF(O + V3(-1.8, 0.35, 1.4)) * A(0, -40, 90), c = CF(O + V3(2.8, 0.35, 0.4)) * A(0, 120, 90)}
local function aim(owner, tip) return hold(owner, tip) end
local PROPS = {}
PROPS.BroomSam = function(t)
	if t < BT(2, 1) then return hand("Sam", t) end
	if t < BT(3, 1) then return hold("Sam", W(SAMC.x + 0.5, 0.3, SAMC.z + 1.8)) end
	if t < BT(6, 1) then return hand("Sam", t) end
	if t < E("soft6", 0.3) then return aim("Sam", W(1.9, 0.9, -10.3)) end
	if t < BT(11, 1) then return hand("Sam", t) end
	if t < L(11, 1.9) then return clutchBroom("Sam") end
	return FLOOR.a
end
PROPS.BroomMom = function(t)
	if t < BT(11, 1) then return hand("Mom", t) end
	if t < L(11, 1.9) then return clutchBroom("Mom") end
	return FLOOR.c
end
PROPS.BroomDad = function(t)
	if t < E("swept3", -0.6) then return hand("Dad", t) end
	if t < E("hissed3", 0.3) then return swingBroom("Dad", t) end
	if t < BT(11, 1) then return hand("Dad", t) end
	if t < BT(12, 2) then return clutchBroom("Dad") end
	if t < BT(12, 2) + 0.01 then return nil end
	if t < E("threw12", -0.1) then return hold("Sam", rootPt("Sam", 1.5, -2.9, -1.6)) end
	-- thrown out of the window: flight from Sam's hand through the window to the snow
	local u = (t - (E("threw12", -0.1))) / 0.75
	if u > 1 then return CF(W(-17.5, 0.4, 3.2)) * A(0, 60, 90) end
	local p0 = B.handCF("Sam", "Right").Position
	local pa, pb = W(-14.2, 6.6, -0.5), W(-17.5, 0.5, 3.2)
	local p = (u < 0.45) and p0:Lerp(pa, u / 0.45) or pa:Lerp(pb, (u - 0.45) / 0.55) + V3(0, 3 * math.sin(math.pi * (u - 0.45) / 0.55), 0)
	return CF(p) * A(u * 540, 20, 0)
end
local PHOTO = function(t)
	if t < BT(5, 1) or t >= BT(6, 1) then return nil end
	local p = B.head("Grandpa") + V3(-2.9, 0.2, 0.9)
	return CFrame.lookAt(p, p + V3(0, 0, 1)) * A(0, 0, -6)
end
PROPS.Photo = PHOTO
PROPS.Carrot = function(t)
	if t < BT(14, 1) then return nil end
	local p = B.handCF("Grandpa", "Right").Position
	return CF(p + V3(-1.3, 0.3, 0.3)) * A(0, 0, 8)
end
PROPS.SideTable = function(t) if t < BT(2, 1) then return CF(W(1.7, 3.0, -5.4)) end end
PROPS.Eyes = function(t)   -- two red eyes glinting under the sofa, only in the opening wide
	if t >= BT(1, 2) - 0.05 and t < BT(1, 3) then return CF(W(0.2, 0.4, -7.0)) end
end
local clumpAt = CF(W(1.7, 4.2, -5.4)) * A(0, 180, 0)   -- the clump is built facing -Z; turn it to the camera
PROPS.ClumpA = function(t)
	if t < BT(1, 3) - 0.05 then return clumpAt * A(0, 0, 8 * math.sin(t * 25)) end
end
PROPS.ClumpB = function(t)
	if t >= BT(1, 3) - 0.05 and t < BT(2, 1) then return clumpAt * CF(0, 0.3, 0) * A(0, 0, 8 * math.sin(t * 25)) end
end
local chandAt = {{0, 10.0}, {E("dropped10", -0.12), 10.0}, {E("dropped10", 0.12), 6.0}}
PROPS.Chandelier = function(t)
	local y = 10.0
	if t >= chandAt[2][1] then local u = math.min(1, (t - chandAt[2][1]) / (chandAt[3][1] - chandAt[2][1])); y = 10.0 - 4.0 * u * u end
	if t >= chandAt[3][1] then y = 6.0 + 0.12 * math.exp(-(t - chandAt[3][1]) * 4) * math.sin((t - chandAt[3][1]) * 18) end
	return CF(W(9.5, y, 2.5))
end
PROPS.Bulge = function(t)
	local u = math.clamp((t - (BT(10, 1) + 0.15)) / 1.0, 0, 1)
	local d = (t > BT(11, 1) - 0.01) and math.clamp(1 - (t - BT(11, 1)) / 0.6, 0, 1) or 1
	if t < BT(10, 1) + 0.15 or t >= BT(11, 1) + 0.6 then return nil end
	local s = math.max(0.05, u * (t < BT(11, 1) and 1 or d))
	return CF(W(-0.5, 0, -2.2)), V3(1, s, 1)
end
PROPS.Sofa = function(t)
	local dz = 0
	local b = E("breathed6", 0)
	if t >= b and t < b + 0.5 then dz = 0.35 * math.sin((t - b) * 22) * (1 - (t - b) / 0.5) end
	local r = BT(7, 2) + 1.0
	if t >= r and t < r + 0.7 then local u = (t - r) / 0.7; dz = 0.9 * math.sin(u * math.pi) end
	return CF(0, 0, dz)
end

local bursts = {
	{E("sneezed13", 0.02), at = W(2.5, 5.0, -1.2), n = 26, spd = 5, up = 3, size = 0.7, color = Color3.fromRGB(176, 172, 170), dur = 0.9, g = 0.2},
	{E("rose2", 0.5), at = W(0.3, 0.5, -2.2), n = 10, spd = 1.6, up = 2.5, size = 0.35, color = Color3.fromRGB(150, 148, 150), dur = 0.7},
	{E("swept3", 0.15), at = W(0.3, 0.4, -2.2), n = 12, spd = 2.5, up = 2, size = 0.35, color = Color3.fromRGB(150, 148, 150), dur = 0.6},
	{E("dropped10", 0.12), at = W(9.5, 5.8, 2.5), n = 46, spd = 4.2, up = 9, size = 0.55, color = Color3.fromRGB(230, 104, 36), dur = 1.1, g = 1, zs = 1},
	{E("sank9", 0.8), at = W(-2.0, 0.5, -6.0), n = 14, spd = 2.5, up = 2, size = 0.5, color = Color3.fromRGB(140, 138, 140), dur = 0.8},
	{BT(10, 1) + 0.2, at = W(-0.5, 0.8, -2.2), n = 12, spd = 3.5, up = 2, size = 0.5, color = Color3.fromRGB(140, 120, 100), dur = 0.9},
	{3.45, at = W(1.7, 4.2, -5.4), n = 12, spd = 2.5, up = 2, size = 0.4, color = Color3.fromRGB(140, 138, 140), dur = 0.6},
}

---------------------------------------------------------------- light
local function lk(t, f) f[1] = t; return f end
local base = {br = 1.3, ex = -0.6, ar = 84, ag = 70, ab = 58, tr = 255, tg = 246, tb = 232, sat = 0.0, con = 0.1, cb = -0.14, ad = 0.0, dr = 128, dg = 124, db = 120, hz = 1.2}
local function mix(a, b) local r = {}; for k, v in pairs(a) do r[k] = v end; for k, v in pairs(b) do r[k] = v end; return r end
local dusty = mix(base, {ar = 70, ag = 64, ab = 58, tr = 214, tg = 208, tb = 202, sat = -0.18, cb = -0.2, ad = 0.34, ex = -0.2})
local light = {lk(0, mix(base, {})), lk(BT(1, 3), mix(base, {})), lk(BT(1, 3) + 1.4, mix(base, {ad = 0.1, sat = -0.05})),
	lk(BT(7, 1), mix(base, {ad = 0.08})), lk(BT(9, 1), dusty), lk(BT(11, 1), mix(dusty, {ex = -0.2})), lk(BT(12, 2) + 1.5, dusty), lk(E("curled13"), mix(base, {tr = 255, tg = 244, tb = 226, ex = 0.05}))}
stable(light)

local story = {
	actors = {Sam = sam, Dad = dad, Mom = mom, Grandpa = grandpa}, bunny = bunny, props = PROPS, bursts = bursts, light = light, fill = 0.6,
	shakes = {{E("teeth1"), 0.25, 0.3}, {E("rose2"), 0.2, 0.3}, {E("swept3", 0.1), 0.3, 0.3}, {E("soft6"), 0.2, 0.4}, {E("breathed6"), 0.2, 0.4}, {E("stared7"), 0.4, 0.5},
		{E("rose10"), 0.5, 0.8}, {E("dropped10", 0.1), 0.6, 0.6}, {E("screamed11"), 0.3, 0.5}, {E("sneezed13"), 0.25, 0.3}},
}
story.warm = function() return W(-0.7, 5.6, 1.0), W(-0.7, 4.7, -5.2), 50 end
task.spawn(B.start, story)

---------------------------------------------------------------- cameras: one lens (FOV 50), the speaker centred at medium distance
local FOV = 50
local function shot(from, to, k, shake)
	k = k or 0.96
	local function a() return from() + (B.shake or V3()) * (shake or 1) end
	local function z() local l = to(); return l + (from() - l) * k + (B.shake or V3()) * (shake or 1) end
	return {{0, a, to, FOV}, {1, z, to, FOV}, hold = true}
end
local function hd(n, x, y, z) return function() return B.head(n) + V3(x or 0, y or 0, z or 0) end end
-- the camera in front of a person (toward +z), `d` away, level with the head, aimed at the chest-and-head centre
local function med(n, d, ox, la, k) return shot(hd(n, ox or 0, 0.2, d or 9.2), hd(n, ox or 0, la or -0.9, 0), k, 0.5) end
local function fixed(x, y, z) local v = W(x, y, z); return function() return v end end
local function at(p) return function() return p end end
local function bunnyAt(dy) return function() return (B.bunnyPos or W(0, 2, 0)) + V3(0, dy or 0, 0) end end

local shots = {
	[1] = {
		med("Sam", 10.5, 0.9, 0.1),                                          -- 1.1 Sam sweeping, sign above, clump on the shelf
		shot(fixed(-0.5, 5.3, 11.2), fixed(-0.5, 4.2, -3), 0.97, 0.4),    -- 1.2 the one wide: Mom and Dad sweeping, eyes under the sofa
		med("Sam", 10.5, 0.9, 0.1),                                          -- 1.3 it grows teeth
	},
	[2] = {
		med("Sam", 9.2),                                                  -- 2.1 leaning, yawning
		med("Sam", 10.5, 1.5, -1.3),                                       -- 2.2 the bunny rises beside him
	},
	[3] = {
		med("Dad", 10.5, 0.8, -1.2),                                       -- 3.1 the swing
		med("Dad", 10.5, 0.8, -1.2),                                       -- 3.2 it hisses
	},
	[4] = {
		med("Mom", 9.2, 0, -0.9),                                         -- 4.1 Mom sweeping under the table
		med("Sam", 9.0, 0, -1.3),                                         -- 4.2 kneeling by the sofa
	},
	[5] = {med("Grandpa", 9.6, -1.0, -0.6)},                               -- 5.1 the photo
	[6] = {med("Sam", 9.6, 0, -0.8)},                                  -- 6.1 poking behind the sofa
	[7] = {
		med("Sam", 9.4, 0, -0.9),                                         -- 7.1 looks behind the sofa
		med("Sam", 10.0, -1.0, 0.0),                                       -- 7.2 red eyes above his head
	},
	[8] = {med("Sam", 9.2, 0, -0.9)},                                     -- 8.1 sweep it under the rug
	[9] = {
		med("Sam", 13.6, 0, -0.6),                                        -- 9.1 three sweeping
		med("Dad", 10.0, 1.2, -0.5),                                       -- 9.2 the bunny sinks
	},
	[10] = {
		med("Sam", 9.4, 1.0, -1.9),                                       -- 10.1 the floor rises
		shot(function() return B.head("Grandpa") + V3(-2.8, 1.0, 7.2) end, hd("Grandpa", 0, -0.6, 0), 0.96, 0.6), -- 10.2 the chandelier drops
	},
	[11] = {med("Sam", 9.6, 0, -0.7)},                                    -- 11.1 it hates the broom
	[12] = {
		med("Dad", 9.2, 0, -0.9),                                         -- 12.1 Dad clutches
		shot(function() return W(-4.4, 6.4, 5.8) end, hd("Sam", 0, -0.9, 0), 0.96, 0.4), -- 12.2 prying and throwing, seen from the yard through the window
	},
	[13] = {
		shot(function() return W(2.5, 5.0, 10.4) end, function() return W(2.5, 4.6, -3.6) end, 0.96, 0.4), -- 13.1 the bunny crawls out, sneezes
		med("Sam", 9.0, 0, -1.1),                                         -- 13.2 it curls up in his lap
	},
	[14] = {
		med("Grandpa", 10.5, -1.9, -0.9),                                -- 14.1 the carrot
		shot(hd("Grandpa", -1.9, 0.8, 10.5), hd("Grandpa", -1.9, 0.9, 0), 0.97, 0.4),  -- 14.2 Grandpa, the rule above him
	},
}
for i = 1, 14 do
	local want = 0
	for _, b in ipairs(T.beats) do if b.line == i then want += 1 end end
	assert(#shots[i] == want, "line " .. i .. ": " .. #shots[i] .. " shots for " .. want .. " beats")
	SPEC[i] = {beats = shots[i], nowait = true}
end
return SPEC
