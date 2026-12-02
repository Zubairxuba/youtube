-- "Whoever Is Picked Last Gets Kept" (35 lines, 102 beats). Sets: reused YD yard + LP (roblox/src/LP.lua) + IF bedroom (line 9 only). Plan: PLAN.md sections 4 + 7.
-- Coordinates are yard-local (LP.R / LP.W). Camera side -z; screen-right = -x. Fence z 22 with the sign above it, bench z 14 (x 6.5..35, kids face -z), court between.
-- Layout: Juno + Tobias + W kids on the line at z 20.6 (face the court); Coach (8, 9.5) faces the camera; captains at z 12.8 (later 6.8) face +z toward the line / Juno.
-- Flashback / memory grades (lines 7-8, 22) are done by the line's look; assembly may desaturate line 22.
local V3 = Vector3.new
local C3 = Color3.fromRGB
local RS = game:GetService("ReplicatedStorage")
local LP = require(RS:WaitForChild("LP"))
local IF = require(RS:WaitForChild("IF"))
local R, W = LP.R, LP.W
local DEZ, RINA, TOB = "Kid1", "Kid2", "Kid3"

local function sunOff()
	local L = game:GetService("Lighting")
	local sky = L:FindFirstChildOfClass("Sky"); if sky then sky.CelestialBodiesShown = false end
	local sr = L:FindFirstChildOfClass("SunRaysEffect"); if sr then sr.Intensity = 0 end
	local at = L:FindFirstChildOfClass("Atmosphere"); if at then at.Glare = 0 end
end
local function hideNames()
	for _, m in ipairs(workspace.Cast:GetChildren()) do local h = m:FindFirstChildOfClass("Humanoid"); if h then h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end end
end
local function hideTables()   -- YD lunch tables are not in this story
	local yard = workspace.Set:FindFirstChild("Yard")
	for i = 1, 3 do
		local t = yard and yard:FindFirstChild("Table" .. i)
		if t then for _, d in ipairs(t:GetDescendants()) do if d:IsA("BasePart") then d.Transparency = 1; d.CanCollide = false; d.CanQuery = false end end end
	end
end
local function bagShow(on)   -- the static ball bag of LP
	local b = workspace.Set.LP:FindFirstChild("LP_Bag")
	if b then for _, d in ipairs(b:GetDescendants()) do if d:IsA("BasePart") then d.Transparency = on and 0 or 1 end end end
end

---------------------------------------------------------------------------------------------------------- layout
local FZ = 20.6                                       -- the line stands 1.2 studs in front of the fence boards
local function sx(i) return -12.5 + 2.2 * (i - 1) end -- 16 slots along the fence
local JX, TX = sx(8), sx(7)                           -- Juno 2.9 (under the sign), Tobias 0.7
local WSLOT = {}                                      -- W1..W14 fill the other slots, nearest the centre first (they leave last)
do
	local s = {}
	for i = 1, 16 do if i ~= 7 and i ~= 8 then s[#s + 1] = i end end
	table.sort(s, function(a, b) local da, db = math.abs(sx(a) - 1.8), math.abs(sx(b) - 1.8); if da ~= db then return da < db end return a < b end)
	for k, i in ipairs(s) do WSLOT[k] = sx(i) end
end
local function WN(k) return "W" .. k end
local BK = {"Kid4", "Kid14", "Kid6", "Kid7", "Kid8", "Kid9", "Kid10", "Kid11", "Kid12", "Kid13", "Kid5"}   -- seat 1..11 = shirt number 1..11 (No.7 = Kid10, No.3 = Kid6, the girl Kid5 on seat 11)
local function bench(n) local t = {}; for i = 1, n or 11 do t[BK[i]] = i end return t end
local COACH = {8, 9.5}
local DEZP, RINAP = {-3, 12.8, 2, FZ}, {4, 12.8, 2, FZ}            -- captains pick, facing the line
local DEZQ, RINAQ = {-7.5, 6.8, -4.5, 11.5}, {-1, 6.8, -4.5, 11.5} -- later: facing Juno at (-4.5, 11.5)
local JTEAM = {-9.5, 5.8}
local TOBEND = {36.2, 12.8}                           -- Tobias stands just past the bench end
local function team(k) local j = (k - 1) // 2; if k % 2 == 1 then return {-6 - 2.2 * (j % 7), 3.2} end return {9 + 2.2 * (j % 7), 3.2} end
local function lineKids(at, n, faces)
	for k = 1, n do at[WN(k)] = {WSLOT[k], FZ}; if faces then faces[WN(k)] = faces[WN(k)] or (k % 2 == 0 and "scared" or "worried") end end
end
local function teams(at, from, to) for k = from, to do local s = team(k); at[WN(k)] = {s[1], s[2]} end end

---------------------------------------------------------------------------------------------------------- staging
local function rootOf(n) return workspace.Cast[n].HumanoidRootPart end
-- exact spot (K.place's spread rule would shove close kids): placed, then anchored and moved by hand until the next K.place
local function near(K, name, x, z, lx, lz)
	local pos, look = R(x, z), R(lx or x, lz or (z - 20))
	K.place(name, pos, look); K.noFidget(name)
	local m = K.actor(name); local r = m.HumanoidRootPart
	local p = V3(pos.X, r.Position.Y, pos.Z)
	r.Anchored = true
	m:PivotTo(CFrame.lookAt(p, V3(look.X, p.Y, look.Z)) * r.CFrame:ToObjectSpace(m:GetPivot()))
end
local function sitAt(K, name, i)
	local seat = LP.seat(i)
	K.place(name, seat, seat + V3(0, 0, -10)); K.noFidget(name)
	K.sit(name, seat + V3(0, 1.8, 0), seat + V3(0, 0, -10))
end
-- a plate welded to a torso: bench numbers and Coach's "12" (model in workspace.FX, so K.clearFX removes it with the line)
local function badge(K, who, text, name, bg, fg, hidden)
	local m = K.actor(who); local t = m and (m:FindFirstChild("UpperTorso") or m:FindFirstChild("Torso")); if not t then return end
	local mod = Instance.new("Model"); mod.Name = name
	local p = Instance.new("Part"); p.Name = "Plate"; p.Size = V3(1.5, 1.3, 0.12); p.Color = bg; p.Material = Enum.Material.SmoothPlastic
	p.CanCollide = false; p.CanQuery = false; p.Massless = true; p.CastShadow = false
	p.CFrame = t.CFrame * CFrame.new(0, 0.1, -(t.Size.Z / 2 + 0.06))
	local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Front; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 80; sg.Parent = p
	local l = Instance.new("TextLabel"); l.Size = UDim2.fromScale(1, 1); l.BackgroundTransparency = 1; l.Text = text; l.TextScaled = true
	l.Font = Enum.Font.GothamBlack; l.TextColor3 = fg; l.Parent = sg
	local w = Instance.new("WeldConstraint"); w.Part0 = t; w.Part1 = p; w.Parent = p
	p.Parent = mod; mod.PrimaryPart = p; mod.Parent = workspace.FX
	if hidden then p.Transparency = 0.99; sg.Enabled = false end
	return p, sg
end
-- a small welded prop (lunch box, ball bag, shoelace, whistle); the Model `name` in workspace.FX is the insert focus
local function prop(name, who, limb, size, color, off, mat)
	local a = workspace.Cast[who]; local h = a:FindFirstChild(limb); if not h then return end
	local old = workspace.FX:FindFirstChild(name); if old then old:Destroy() end
	local mod = Instance.new("Model"); mod.Name = name
	local p = Instance.new("Part"); p.Name = "Body"; p.Size = size; p.Color = color; p.Material = mat or Enum.Material.SmoothPlastic
	p.CanCollide = false; p.CanQuery = false; p.Massless = true; p.CFrame = h.CFrame * off
	local w = Instance.new("WeldConstraint"); w.Part0 = h; w.Part1 = p; w.Parent = p
	p.Parent = mod; mod.PrimaryPart = p; mod.Parent = workspace.FX
	return mod, p
end
local function lunchBox(who)
	local mod, p = prop("LP_Box", who, "RightHand", V3(1.4, 0.7, 1.0), C3(214, 70, 60), CFrame.new(0, -0.55, -0.8))
	if not mod then return end
	local cup = Instance.new("Part"); cup.Name = "Pudding"; cup.Shape = Enum.PartType.Cylinder; cup.Size = V3(0.5, 0.6, 0.6); cup.Color = C3(92, 52, 36)
	cup.CanCollide = false; cup.CanQuery = false; cup.Massless = true; cup.CFrame = p.CFrame * CFrame.new(0, 0.55, 0) * CFrame.Angles(0, 0, math.rad(90))
	local w = Instance.new("WeldConstraint"); w.Part0 = p; w.Part1 = cup; w.Parent = cup; cup.Parent = mod
end
local function bagHeld(who) return prop("LP_BagHeld", who, "RightHand", V3(1.6, 1.4, 1.6), C3(200, 160, 90), CFrame.new(-0.8, -0.6, -0.3), Enum.Material.Fabric) end
local function whistle(who) return prop("LP_Whistle", who, "UpperTorso", V3(0.3, 0.18, 0.45), C3(214, 214, 220), CFrame.new(0, -0.15, -0.7), Enum.Material.Metal) end
local function lace() return prop("LP_Lace", TOB, "LeftFoot", V3(0.12, 0.1, 1.4), C3(240, 240, 230), CFrame.new(0.2, -0.25, -1.3), Enum.Material.Fabric) end

-- Coach's two stopwatch dials (LP.dials), rebuilt by every stage after he is placed; D drives the hands
local D
local function dials(K, state) D = LP.dials(K.actor("Coach")); D.setState(state or "calm") end
local function fx(S_, t, f) S_.at(math.max(0, t), f) end
local function cue(K, S_, who, t, anim, face, pose)
	fx(S_, t, function()
		if anim then K.anim(who, anim, 0.15) end
		if face then K.face(who, face, 0.2) end
		if pose then K.pose(who, pose ~= "none" and pose or nil, 0.25) end
	end)
end
local function go(K, S_, t, who, x, z, speed) fx(S_, t, function() rootOf(who).Anchored = false; K.walk(who, R(x, z), speed or 6.5) end) end
local function snap(K, S_, t, who, x, z, lx, lz) fx(S_, t, function() near(K, who, x, z, lx, lz) end) end   -- a move hidden by a cut
local function ticks(S_, from, to, every, step)   -- the dial hands tick on a fixed rhythm
	local a, t = 0, from
	while t < to do a += (step or 30); local ang = a; fx(S_, t, function() if D then D.tick(ang) end end); t += every end
end
local function dialState(S_, t, s) fx(S_, t, function() if D then D.setState(s) end end) end

-- o.near = {name = {x, z, lookX, lookZ}} (exact spots); o.sit = {name = seat}; o.faces; o.dial (nil = calm); o.nums (bench shirt numbers);
-- o.twelve = "on" | "hidden"; o.whistle = who; o.box = who; o.lace = true; o.bag = false (hide the ball bag); o.leo = IF bed. Every line is self-contained.
local function stage(K, o)
	sunOff(); hideNames(); hideTables(); K.clearFX()
	do local w = workspace.Cast:FindFirstChild("OK1"); local r = w and w:FindFirstChild("HumanoidRootPart"); if r then r.Anchored = true end end   -- the line-3 walker was left unanchored and fell out of the world when parked
	local names = {}
	for n in pairs(o.near or {}) do names[#names + 1] = n end
	for n in pairs(o.sit or {}) do names[#names + 1] = n end
	if o.leo then names[#names + 1] = "Leo" end
	K.only(table.unpack(names))
	for n, p in pairs(o.near or {}) do near(K, n, p[1], p[2], p[3], p[4]); K.anim(n, "idle", 0) end
	for n, i in pairs(o.sit or {}) do sitAt(K, n, i) end
	if o.leo then
		K.place("Leo", IF.Bd(-6.6, 3, 6.2), IF.Bd(-3.6, 3, -6)); K.noFidget("Leo")
		K.sit("Leo", IF.Bd(-6.6, 1.9, 6.2), IF.Bd(-3.6, 1.9, -6))
	end
	for _, n in ipairs(names) do K.face(n, (o.faces and o.faces[n]) or (o.sit and o.sit[n] and "blank") or "neutral", 0) end
	if o.near and o.near[TOB] then K.shrink(TOB, 0.78, 0) end
	if o.nums then
		for n, i in pairs(o.sit or {}) do badge(K, n, tostring(i), "LP_Num" .. i, C3(250, 238, 210), C3(150, 36, 36)) end
	end
	if o.near and o.near.Coach then
		dials(K, o.dial)
		if o.twelve then badge(K, "Coach", "12", "FM_LP_TWELVE", C3(250, 238, 210), C3(150, 36, 36), o.twelve == "hidden") end
	elseif o.sit and o.sit.Coach then
		dials(K, o.dial)
		if o.twelve then badge(K, "Coach", "12", "FM_LP_TWELVE", C3(250, 238, 210), C3(150, 36, 36), o.twelve == "hidden") end
	end
	if o.whistle then whistle(o.whistle) end
	if o.box then lunchBox(o.box) end
	if o.lace then lace() end
	bagShow(o.bag ~= false)
end

---------------------------------------------------------------------------------------------------------- camera helpers (nothing moves unless asked)
local function X(t, extra) for k, v in pairs(extra or {}) do t[k] = v end return t end
local function med(a, yaw, e) return X({frame = "medium", actor = a, angle = yaw or 0}, e) end
local function close(a, yaw, e) return X({frame = "close", actor = a, angle = yaw or 0, dist = 0.75}, e) end   -- dist < 1 closes in: pass 1 at 1.2 gave HEAD 10-17%, target about 30
local function react(a, yaw, e) if a == "Juno" then return close(a, yaw, e) end return X({frame = "close", actor = a, angle = yaw or 0, react = true}, e) end   -- Juno react = braids filled 81% of the frame (take 1)   -- pass 6: react at dist 1 cropped faces at the 9:16 edges (cut-off x15)
local function two(a, b, e) return X({frame = "medium", actors = {a, b}, side = V3(0, 0, -1)}, e) end
local function grp(list, e) return X({frame = "medium", actors = list, side = V3(0, 0, -1)}, e) end
local function ins(focus, fx_, fy, fz, e) return X({frame = "insert", focus = focus, from = V3(fx_, fy, fz)}, e) end
local function keys(a, la, fov, b, lb) return {{0, W(table.unpack(a)), W(table.unpack(la)), fov}, {1, W(table.unpack(b or a)), W(table.unpack(lb or la)), fov}} end
local function hand(e, a, la, fov, b, lb) return X(keys(a, la, fov, b, lb), e) end   -- hand keys always carry the subject in e (actor / actors / focus)
local function lin(k) k.linear = true return k end
local function L(t, e) for k, v in pairs(e or {}) do t[k] = v end return t end
local DAY = {look = "uneasy"}
local PROFILE = {}   -- captains face the line: their faces are seen from the side

-- locked hand framings
local function benchSide() return hand({actor = "Kid10"}, {14.5, 4.3, 8.5}, {21.8, 4.5, 14.2}, 50, {15.4, 4.3, 9.2}, {21.8, 4.5, 14.2}) end   -- No.7 about 22
local function benchFront() return hand({actor = "Kid10"}, {19.5, 4.3, 6.0}, {21.8, 4.6, 14}, 52, {20.0, 4.3, 7.2}, {21.8, 4.6, 14}) end
local function sign() return hand({focus = "FM_LP_SIGN"}, {6, 5.4, 12}, {0, 6.4, 21.6}, 42, nil, {4.5, 6.4, 21.6}) end            -- tilt across WHOEVER
local function lineEnd() return hand({actor = TOB}, {-6.5, 4.2, 14.5}, {0.7, 5.3, 20.6}, 54, {-5.8, 4.2, 15.2}, {0.7, 5.3, 20.6}) end -- rows of faces, Tobias in front

--<TIMING>
local CUE = {
}
local TALK = {
	[6] = {{"Coach", 1.46, 1.51, "lp6_1"}},
	[10] = {{"Kid1", 1.89, 1.48, "lp10_1"}},
	[12] = {{"Juno", 1.73, 1.48, "lp12_1"}},
	[13] = {{"Kid1", 0.08, 1.12, "lp13_1"}},
	[15] = {{"Juno", 1.59, 1.00, "lp15_1"}, {"Juno", 3.04, 0.68, "lp15_2"}},
	[16] = {{"Kid1", 1.31, 0.25, "lp16_1"}},
	[18] = {{"Coach", 3.30, 0.35, "lp18_1"}},
	[19] = {{"Kid2", 0.75, 0.42, "lp19_1"}},
	[22] = {{"Coach", 2.49, 0.84, "lp22_1"}},
	[24] = {{"Juno", 0.12, 0.31, "lp24_1"}, {"Juno", 1.03, 1.27, "lp24_2"}, {"Kid2", 2.71, 1.04, "lp24_3"}},
	[25] = {{"Juno", 1.92, 1.44, "lp25_1"}, {"Kid1", 4.04, 0.76, "lp25_2"}},
	[27] = {{"Coach", 0.14, 0.54, "lp27_1"}, {"Juno", 1.31, 0.76, "lp27_2"}, {"Juno", 2.42, 1.59, "lp27_3"}},
	[31] = {{"Kid5", 2.87, 1.12, "lp31_1"}},
}
--</TIMING>

-- one camera per beat; force.json cuts each line into exactly #CAM[line] beats. HEAD% in the comments; C = close-up (>= 30), I = insert.
local CAM = {
	[1] = {lin(hand({actor = "Juno"}, {6.0, 3.5, 13.0}, {2.9, 5.0, 20.6}, 52, {5.6, 3.5, 14.2}, {2.9, 5.3, 20.6})),   -- shot 1: low 3/4 push, Juno worried, sign behind her (C 33-39)
		hand({actor = "Coach"}, {4.6, 3.8, 11.5}, {6.0, 5.6, 17.6}, 50, {4.9, 3.9, 12.3}, {6.0, 5.6, 17.6}),            -- Coach's dials land by 1.0 s (C 30)
		close("Juno", 25), med("Coach", 15, {height = "low"}), two(TOB, "W1")},
	[2] = {close("Coach", 0), close("Coach", 25, {dist = 1.35}), med("Coach", 0, {height = "low"}), grp({"Juno", TOB, "W1"}), react("Juno", -20)},
	[3] = {med(DEZ, 0, PROFILE), med("OK1", 60), med(RINA, 0, PROFILE), med("OK1", 15, {dist = 1.1})},
	[4] = {ins("FM_LP_TALLY", 0, 0, -1), benchSide(), react("Juno", 15)},
	[5] = {benchSide(), close("Kid6", 0), benchFront()},
	[6] = {close("Coach", 0), med("Coach", 25, {height = "low"}), react("Juno", -15)},
	[7] = {close("Juno", 10), two("Leo", "Juno"), med("Leo", 30)},
	[8] = {two("Leo", "Juno", {top = 3}), close("Juno", -10), med("Juno", 30, {height = "low"})},
	[9] = {med("Leo", 0), close("Leo", 10), med(DEZ, 0, PROFILE)},
	[10] = {close(DEZ, 0, PROFILE), react("Juno", 10), two(DEZ, "Juno")},
	[11] = {lineEnd(), med("Juno", -25), close("Juno", 10)},
	[12] = {ins("FM_LP_BAG", 0, 0, -1), med("Juno", 0, {pad = 2}), react("Juno", 15)},
	[13] = {med(DEZ, 35), close(RINA, -35)},
	[14] = {hand({actor = TOB}, {0.5, 3.0, 13.0}, {0.7, 5.0, 20.6}, 66, {0.6, 3.1, 13.8}, {0.7, 5.0, 20.6}),             -- the crowd wide: 12 kids, front face Tobias
		grp({TOB, "Juno", "W1", "W2"}), med("Juno", -30, {height = "low"})},
	[15] = {react("Juno", 15), ins("LP_Box", 0.1, 0.4, -1, {dist = 0.8}), med(DEZ, 0, PROFILE)},
	[16] = {med(DEZ, 0, PROFILE), med("Juno", 35, {dist = 1.2}), close("Juno", -10)},
	[17] = {react(TOB, 0), med(TOB, 30, {dist = 1.2}), react("Juno", -20)},
	[18] = {react("Coach", 0), med("Coach", 150), med(TOB, 0, {height = "high"})},
	[19] = {med(RINA, -35), ins("LP_Lace", 0.2, 0.6, -1), med(TOB, 80)},
	[20] = {react("Juno", 0), med("Juno", 40)},
	[21] = {benchFront(), close("Kid10", 0), react("Juno", 15)},
	[22] = {react("Juno", 0), med("Coach", 0), close("Coach", 15)},
	[23] = {sign(), med("Juno", 20)},
	[24] = {med("Juno", 0, {height = "low"}), med(DEZ, 0, PROFILE), close(RINA, 0, PROFILE)},
	[25] = {med("Juno", 25, {pad = 2.5}),   -- Juno's pointing arm (take 1: the hand key fell back to 36 studs)
		react(DEZ, 15, PROFILE), close(RINA, 0, PROFILE)},
	[26] = {close("Coach", 0, {dist = 1.1}), hand({actor = "Juno"}, {8.5, 3.4, 4.0}, {1.5, 5.3, 13.5}, 56, {8.7, 3.5, 4.8}, {1.5, 5.3, 13.5})},   -- wide: front face Juno
	[27] = {close("Coach", 0), med("Juno", 20, {height = "low"}), close("Juno", 10)},
	[28] = {ins("LP_Whistle", 0.1, 0.1, -1, {dist = 0.7, at = R(COACH[1], COACH[2]) + V3(0, 2.9, -0.5)}), react("Coach", 0)},
	[29] = {med("Coach", 70), med("Coach", 20, {height = "low"}), med("Kid5", 15)},
	[30] = {ins("FM_LP_TWELVE", 0.1, 0.1, -1, {dist = 0.8, at = LP.seat(12) + V3(0, 3.4, -0.6)}), med(TOB, 20), close(TOB, 10)},
	[31] = {hand({actor = "Kid10"}, {21.0, 4.5, 6.5}, {21.8, 4.6, 14}, 52, {21.4, 4.5, 7.6}, {21.8, 4.6, 14}), close("Kid5", 0), close(TOB, 15)},
	[32] = {hand({actor = TOB}, {6, 3.2, 3}, {-1, 4.8, 10}, 62, {6.3, 3.3, 3.8}, {-1, 4.8, 10}),                     -- the third act's wide: front face Tobias
		med("Leo", 25), close(TOB, 10)},
	[33] = {two("Leo", "Juno"), close("Juno", -15)},
	[34] = {med("Coach", 20, {height = "low"}), ins("FM_LP_TWELVE", 0.15, 0.1, -1)},
	[35] = {react("Coach", 0), med("Coach", 0, {dist = 1.5})},
}
-- END CAM

local SPEC = {SET_KEEP = {"Yard", "LP", "IF"}}   -- no SL: line 32 plays in the bright yard
local function line(n, setup, run, look) SPEC[n] = L({setup = setup, run = run, beats = CAM[n]}, look and {look = look} or DAY) end

---------------------------------------------------------------------------------------------------------- 1-4: the rule, happening (frame 1)
-- Juno hugs herself under the sign; Coach strides in behind the bench (already mid-stride on frame 1); the line shuffles
line(1, function(K, S_)
	local faces = {Juno = "worried", [TOB] = "scared", Coach = "neutral"}
	local at = {Juno = {JX, FZ}, [TOB] = {TX, FZ}, Coach = {13, 17.6, 6, 17.6}}
	lineKids(at, 4, faces)
	stage(K, {near = at, sit = bench(), nums = true, faces = faces})
	S_.at(-0.9, function() rootOf("Coach").Anchored = false; K.walk("Coach", R(6.0, 17.6), 6.5) end)
end, function(K, S_)
	ticks(S_, 0, S_.dur, 0.25)
	fx(S_, 0.4, function() K.turn("Coach", R(6.0, -10)); K.anim("Coach", "idle", 0.1) end)
	cue(K, S_, "Juno", 0.2, nil, nil, "clutch")
	for k = 1, 4 do cue(K, S_, WN(k), 0.4 + k * 0.2, nil, nil, "clutch") end
	cue(K, S_, TOB, 0.5, nil, nil, "clutch")
	cue(K, S_, "Juno", S_.beat(3) - 0.1, nil, "scared", nil)
end)
line(2, function(K)
	local faces = {Juno = "scared", [TOB] = "scared", Coach = "neutral"}
	local at = {Juno = {JX, FZ}, [TOB] = {TX, FZ}, Coach = {COACH[1], COACH[2]}}
	lineKids(at, 6, faces)
	stage(K, {near = at, sit = bench(), nums = true, faces = faces})
end, function(K, S_)
	ticks(S_, 0, S_.dur, 0.25)
	local b2, b3 = S_.beat(2), S_.beat(3)
	cue(K, S_, "Coach", b2 - 0.1, nil, nil, "showL")                          -- he checks one dial
	cue(K, S_, "Coach", b3 - 0.2, nil, nil, "none")
	cue(K, S_, "Juno", S_.beat(5) - 0.2, nil, "worried", "clutch")
end)
line(3, function(K)
	local faces = {Juno = "scared", [TOB] = "scared", Coach = "neutral", [DEZ] = "smirk", [RINA] = "neutral"}
	local at = {Juno = {JX, FZ}, [TOB] = {TX, FZ}, Coach = {COACH[1], COACH[2]}, [DEZ] = DEZP, [RINA] = RINAP}
	lineKids(at, 8, faces)
	at.OK1 = {-3.5, FZ}   -- the last kid left, on the fence line (a parked actor that walks would fall)
	stage(K, {near = at, sit = bench(), nums = true, faces = faces})
end, function(K, S_)
	ticks(S_, 0, S_.dur, 0.25)
	local b2, b3, b4 = S_.beat(2), S_.beat(3), S_.beat(4)
	cue(K, S_, DEZ, 0.2, "point", nil, nil); cue(K, S_, RINA, 0.9, "point", nil, nil)
	go(K, S_, b2 - 0.2, "OK1", 4, 11.2, 7)                                   -- the last kid left: the long walk to the bench end
	go(K, S_, b2 + 1.4, "OK1", TOBEND[1], 11.2, 8)
	fx(S_, b4 - 0.05, function() near(K, "OK1", TOBEND[1], 11.6, TOBEND[1], -20); K.face("OK1", "blank", 0) end)   -- stands there, eyes gone blank
end)
line(4, function(K)
	local faces = {Juno = "scared", [TOB] = "scared", Coach = "neutral", [DEZ] = "neutral", [RINA] = "neutral"}
	local at = {Juno = {JX, FZ}, [TOB] = {TX, FZ}, Coach = {COACH[1], COACH[2]}, [DEZ] = DEZP, [RINA] = RINAP}
	lineKids(at, 5, faces)
	stage(K, {near = at, sit = bench(), nums = true, faces = faces})
end, function(K, S_)
	ticks(S_, 0, S_.dur, 0.25)
	cue(K, S_, "Juno", S_.beat(3) - 0.1, nil, "shocked", "headdown")        -- she swallows at "nineteen"
end)

---------------------------------------------------------------------------------------------------------- 5-6: the bench, the one sentence
line(5, function(K)
	stage(K, {near = {Coach = {COACH[1], COACH[2]}}, sit = bench(), nums = true})
end, function(K, S_) ticks(S_, 0, S_.dur, 0.25) end)
line(6, function(K)
	local faces = {Coach = "neutral", Juno = "scared", [TOB] = "scared"}
	local at = {Coach = {COACH[1], COACH[2]}, Juno = {JX, FZ}, [TOB] = {TX, FZ}}
	lineKids(at, 5, faces)
	stage(K, {near = at, sit = bench(), nums = true, faces = faces, whistle = "Coach"})
end, function(K, S_)
	ticks(S_, 0, S_.dur, 0.25)
	cue(K, S_, "Coach", 0.3, "agree", nil, nil)                              -- one calm nod as he says it
	cue(K, S_, "Juno", S_.beat(3) - 0.1, nil, "worried", "headdown")
end)

---------------------------------------------------------------------------------------------------------- 7-9: Leo, then the fever
line(7, function(K)
	local faces = {Juno = "neutral", Leo = "glee", Coach = "neutral"}
	stage(K, {near = {Juno = {JX, FZ}, Leo = {-1.5, 17.8, JX, FZ}, Coach = {COACH[1], COACH[2]}}, sit = bench(), nums = true, faces = faces})
end, function(K, S_)
	ticks(S_, 0, S_.dur, 0.25)
	local b2 = S_.beat(2)
	cue(K, S_, "Leo", b2 - 0.05, "point", "glee", nil)                        -- Leo points at her
	cue(K, S_, "Juno", b2 + 0.15, nil, "shocked", nil)
end, "golden")
line(8, function(K)
	stage(K, {near = {Juno = {JX, FZ}, Leo = {-1.5, 17.8, JX, FZ}}, sit = bench(), nums = true, faces = {Juno = "glee", Leo = "glee"}})
end, function(K, S_)
	for i = 0, 2 do cue(K, S_, "Leo", 0.1 + i * 0.95, "point", nil, nil) end   -- eleven Fridays: the pointing hand, again and again
	cue(K, S_, "Juno", S_.beat(2), nil, "glee", nil)
end, "golden")
line(9, function(K)
	stage(K, {near = {[DEZ] = DEZP, [RINA] = RINAP}, leo = true, faces = {Leo = "sad", [DEZ] = "smirk", [RINA] = "neutral"}})
	K.pose("Leo", "clutch", 0)
end, function(K, S_)
	local b2, b3 = S_.beat(2), S_.beat(3)
	cue(K, S_, "Leo", b2 - 0.1, nil, "worried", nil)
	cue(K, S_, DEZ, b3, "point", "glee", nil); cue(K, S_, RINA, b3 + 0.5, "agree", nil, nil)   -- they take the captains' bibs
end, "if_day")

---------------------------------------------------------------------------------------------------------- 10-13: "Not her"
line(10, function(K)
	local faces = {Juno = "worried", [DEZ] = "smirk", [RINA] = "neutral", Coach = "neutral"}
	local at = {Juno = {JX, FZ}, [DEZ] = DEZP, [RINA] = RINAP, Coach = {COACH[1], COACH[2]}}
	lineKids(at, 6, faces)
	stage(K, {near = at, sit = bench(), nums = true, faces = faces})
end, function(K, S_)
	ticks(S_, 0, S_.dur, 0.25)
	cue(K, S_, DEZ, 0.3, "haha", "laugh", nil)                               -- looks her up and down, laughs
	cue(K, S_, DEZ, S_.beat(2) - 0.5, "point2", nil, nil)                    -- "Not her."
	cue(K, S_, "Juno", S_.beat(2) + 0.1, nil, "sad", "headdown")
end)
line(11, function(K)
	local faces = {Juno = "scared", [TOB] = "scared", Coach = "neutral", [DEZ] = "neutral", [RINA] = "neutral"}
	local at = {Juno = {JX, FZ}, [TOB] = {TX, FZ}, Coach = {COACH[1], COACH[2]}, [DEZ] = DEZP, [RINA] = RINAP}
	lineKids(at, 14, faces)                                                  -- sixteen against the fence
	stage(K, {near = at, sit = bench(), nums = true, faces = faces})
end, function(K, S_)
	ticks(S_, 0, S_.dur, 0.25)
	cue(K, S_, "Juno", S_.beat(2) + 0.1, nil, "worried", "lookup")           -- she counts them
	cue(K, S_, "Juno", S_.beat(3) - 0.1, nil, "scared", "headdown")
end)
line(12, function(K)
	stage(K, {near = {Juno = {-1.6, 1.2, -4, -20}, [DEZ] = DEZP, [RINA] = RINAP, Coach = {COACH[1], COACH[2]}}, sit = bench(), nums = true,
		faces = {Juno = "worried", [DEZ] = "smirk", [RINA] = "neutral"}})
end, function(K, S_)
	ticks(S_, 0, S_.dur, 0.25)
	local b2, b3 = S_.beat(2), S_.beat(3)
	fx(S_, b2 - 0.05, function() bagShow(false); bagHeld("Juno"); K.pose("Juno", "carry", 0.15); K.face("Juno", "scared", 0) end)   -- she heaves the whole bag
	cue(K, S_, "Juno", b3 - 0.1, "louder", "scared", nil)                    -- "Pick me!"
end)
line(13, function(K)
	stage(K, {near = {Juno = {JX, FZ}, [DEZ] = DEZP, [RINA] = RINAP, Coach = {COACH[1], COACH[2]}}, sit = bench(), nums = true,
		faces = {Juno = "sad", [DEZ] = "smirk", [RINA] = "neutral"}})
end, function(K, S_)
	ticks(S_, 0, S_.dur, 0.25)
	cue(K, S_, DEZ, 0.2, "point2", "smirk", nil)
	cue(K, S_, RINA, S_.beat(2) - 0.1, "haha", "laugh", nil)                 -- she snorts
end)

---------------------------------------------------------------------------------------------------------- 14-16: the fence empties, the pudding
-- 12 kids (10 W + Juno + Tobias), then 8, then 5 (3 W): the leavers jump to the teams at the cuts
line(14, function(K)
	local faces = {Juno = "scared", [TOB] = "scared", Coach = "neutral", [DEZ] = "neutral", [RINA] = "neutral"}
	local at = {Juno = {JX, FZ}, [TOB] = {TX, FZ}, Coach = {COACH[1], COACH[2]}, [DEZ] = DEZP, [RINA] = RINAP}
	lineKids(at, 10, faces); teams(at, 11, 14)
	stage(K, {near = at, sit = bench(), nums = true, faces = faces})
end, function(K, S_)
	ticks(S_, 0, S_.dur, 0.25)
	local b2, b3 = S_.beat(2), S_.beat(3)
	for k = 7, 10 do local s = team(k); snap(K, S_, b2 - 0.04, WN(k), s[1], s[2]) end   -- eight left
	for k = 4, 6 do local s = team(k); snap(K, S_, b3 - 0.04, WN(k), s[1], s[2]) end    -- five left
	cue(K, S_, DEZ, 0.3, "point", nil, nil); cue(K, S_, RINA, b2 + 0.2, "point", nil, nil); cue(K, S_, DEZ, b3 + 0.2, "point", nil, nil)
	cue(K, S_, "Juno", b3, nil, "scared", "clutch")
end)
line(15, function(K)
	local faces = {Juno = "scared", [TOB] = "scared", W1 = "worried", [DEZ] = "suspicious", [RINA] = "neutral", Coach = "neutral"}
	local at = {Juno = {JX, FZ}, [TOB] = {TX, FZ}, W1 = {WSLOT[1], FZ}, Coach = {COACH[1], COACH[2]}, [DEZ] = DEZP, [RINA] = RINAP}
	teams(at, 2, 14)
	stage(K, {near = at, sit = bench(), nums = true, faces = faces, box = "Juno"})
end, function(K, S_)
	ticks(S_, 0, S_.dur, 0.25)
	cue(K, S_, "Juno", 0.15, nil, "scared", "holdup")                         -- she holds out the lunch box and whispers
	cue(K, S_, DEZ, S_.beat(3) - 0.1, "point2", "glee", nil)
end)
line(16, function(K)
	local faces = {Juno = "worried", [TOB] = "scared", W1 = "worried", [DEZ] = "glee", [RINA] = "neutral", Coach = "neutral"}
	local at = {Juno = {JX, FZ}, [TOB] = {TX, FZ}, W1 = {WSLOT[1], FZ}, Coach = {COACH[1], COACH[2]}, [DEZ] = DEZP, [RINA] = RINAP}
	teams(at, 2, 14)
	stage(K, {near = at, sit = bench(), nums = true, faces = faces, box = "Juno"})
end, function(K, S_)
	ticks(S_, 0, S_.dur, 0.25)
	local b2, b3 = S_.beat(2), S_.beat(3)
	cue(K, S_, DEZ, 0.1, nil, nil, "reach")                                   -- Dez grabs the cup
	fx(S_, 0.5, function() K.pose("Juno", nil, 0.1); lunchBox(DEZ); K.pose(DEZ, nil, 0.2); K.face(DEZ, "smirk", 0) end)
	go(K, S_, b2 - 0.2, "Juno", -7.5, 16.5, 14)                               -- she runs over so fast she nearly falls
	go(K, S_, b2 + 0.7, "Juno", JTEAM[1], JTEAM[2], 14)
	cue(K, S_, "Juno", b3 - 0.1, nil, "shocked", "flinch")
	snap(K, S_, b2, WN(1), team(1)[1], team(1)[2])
end)

---------------------------------------------------------------------------------------------------------- 17-20: Tobias
local function after(at, withTob)   -- Juno on Dez's team; teams full; captains and Coach in place
	at.Juno = JTEAM; at[DEZ] = DEZP; at[RINA] = RINAP; at.Coach = {COACH[1], COACH[2]}
	teams(at, 1, 14)
	if withTob then at[TOB] = {TX, FZ} end
	return at
end
line(17, function(K)
	stage(K, {near = after({}, true), sit = bench(), nums = true, faces = {[TOB] = "scared", Juno = "worried", [DEZ] = "neutral", [RINA] = "neutral", Coach = "neutral"}})
end, function(K, S_)
	ticks(S_, 0, S_.dur, 0.25)
	cue(K, S_, TOB, 0.1, nil, "scared", "clutch")                             -- holds his own elbows
	cue(K, S_, "Juno", S_.beat(3) - 0.1, nil, "sad", "headdown")
end)
line(18, function(K)
	stage(K, {near = after({}, true), sit = bench(), nums = true, dial = "fast",
		faces = {[TOB] = "scared", Juno = "worried", [DEZ] = "neutral", [RINA] = "neutral", Coach = "neutral"}})
	K.pose(TOB, "clutch", 0)
end, function(K, S_)
	ticks(S_, 0, S_.dur, 0.12, 45)                                            -- ticking faster, almost happy
	fx(S_, 0.2, function() K.turn("Coach", R(JTEAM[1], JTEAM[2])) end)        -- he looks right at Juno
	fx(S_, S_.beat(2) + 0.1, function() K.turn("Coach", R(TX, FZ)) end)
end)
line(19, function(K)
	stage(K, {near = after({}, true), sit = bench(), nums = true, lace = true,
		faces = {[TOB] = "worried", Juno = "sad", [DEZ] = "neutral", [RINA] = "neutral", Coach = "neutral"}})
end, function(K, S_)
	ticks(S_, 0, S_.dur, 0.25)
	local b2, b3 = S_.beat(2), S_.beat(3)
	cue(K, S_, RINA, 0.2, nil, "sad", "headdown")                             -- the sigh
	cue(K, S_, RINA, 0.9, nil, nil, "none")
	go(K, S_, b2 - 0.3, TOB, 4, 11.2, 7.5)                                    -- the long walk, shoelace dragging
	go(K, S_, b2 + 1.3, TOB, TOBEND[1], 11.2, 7.5)
	fx(S_, math.max(b3 + 1.2, S_.dur - 0.3), function() near(K, TOB, TOBEND[1], TOBEND[2], TOBEND[1], -20); K.face(TOB, "scared", 0) end)
end)
line(20, function(K)
	local at = after({}); at[TOB] = {TOBEND[1], TOBEND[2]}
	stage(K, {near = at, sit = bench(), nums = true, lace = true, faces = {[TOB] = "scared", Juno = "sad", [DEZ] = "neutral", [RINA] = "neutral", Coach = "neutral"}})
end, function(K, S_)
	ticks(S_, 0, S_.dur, 0.25)
	cue(K, S_, "Juno", 0.2, nil, "sad", "headdown")                          -- "I did this."
end)

---------------------------------------------------------------------------------------------------------- 21-23: she hears it
line(21, function(K)
	local at = after({}); at[TOB] = {TOBEND[1], TOBEND[2]}
	stage(K, {near = at, sit = bench(), nums = true, faces = {[TOB] = "scared", Juno = "sad", [DEZ] = "neutral", [RINA] = "neutral", Coach = "neutral"}})
end, function(K, S_)
	ticks(S_, 0, S_.dur, 0.25)
	for i = 1, 11 do   -- the eleven turn their heads to Juno one after another
		fx(S_, 0.2 + (i - 1) * 0.2, function() K.turn(BK[i], R(JTEAM[1], JTEAM[2])); K.face(BK[i], "stare", 0) end)
	end
	cue(K, S_, "Juno", S_.beat(3) - 0.1, nil, "shocked", nil)
end)
line(22, function(K)   -- the memory: Coach says it (assembly desaturates this line)
	local at = after({}); at[TOB] = {TOBEND[1], TOBEND[2]}
	stage(K, {near = at, sit = bench(), nums = true, faces = {Juno = "shocked", Coach = "neutral"}})
end, function(K, S_)
	ticks(S_, 0, S_.dur, 0.25)
	cue(K, S_, "Juno", 0.2, nil, "shocked", nil)
	cue(K, S_, "Coach", S_.beat(2) + 0.1, "agree", nil, nil)
end, "aftermath")
line(23, function(K)
	local at = after({}); at.Juno = {-4.5, 11.5}; at[DEZ] = DEZQ; at[RINA] = RINAQ; at[TOB] = {TOBEND[1], TOBEND[2]}
	stage(K, {near = at, sit = bench(), nums = true, faces = {Juno = "stare", Coach = "neutral", [DEZ] = "neutral", [RINA] = "neutral"}})
end, function(K, S_)
	ticks(S_, 0, S_.dur, 0.25)
	cue(K, S_, "Juno", 0.2, nil, "stare", "lookup")                           -- her eyes go from Coach up to the sign
	cue(K, S_, "Juno", S_.beat(2) - 0.1, "agree", "glee", "none")             -- nods to herself
end)

---------------------------------------------------------------------------------------------------------- 24-26: "Pick him"
local function showdown(extra)
	local at = {Juno = {-4.5, 11.5}, [DEZ] = DEZQ, [RINA] = RINAQ, Coach = {COACH[1], COACH[2]}, [TOB] = {TOBEND[1], TOBEND[2]}}
	teams(at, 1, 14)
	for k, v in pairs(extra or {}) do at[k] = v end
	return at
end
line(24, function(K)
	stage(K, {near = showdown(), sit = bench(), nums = true, faces = {Juno = "angry", [DEZ] = "uhoh", [RINA] = "suspicious", Coach = "neutral"}})
end, function(K, S_)
	ticks(S_, 0, S_.dur, 0.25)
	cue(K, S_, "Juno", 0.1, nil, "angry", "holdup")                           -- "Wait!"
	cue(K, S_, RINA, S_.beat(2) + 0.3, "point2", "suspicious", nil)           -- sweeps a hand at the empty fence
end)
line(25, function(K)
	stage(K, {near = showdown(), sit = bench(), nums = true, faces = {Juno = "angry", [DEZ] = "worried", [RINA] = "suspicious", Coach = "neutral"}})
end, function(K, S_)
	ticks(S_, 0, S_.dur, 0.25)
	local b2, b3 = S_.beat(2), S_.beat(3)
	cue(K, S_, "Juno", 0.1, "point", nil, nil)                                -- at the stopwatches
	fx(S_, 0.4, function() K.turn("Coach", R(DEZQ[1], DEZQ[2])) end)          -- the dials swivel to Dez
	cue(K, S_, DEZ, b2, nil, "scared", "headdown")                            -- Dez gulps
	cue(K, S_, DEZ, b2 + 0.7, "point2", "scared", nil)                        -- "I pick... Coach"
	cue(K, S_, RINA, b3, nil, "shocked", nil)                                 -- Rina's jaw drops
end)
line(26, function(K)
	stage(K, {near = showdown(), sit = bench(), nums = true, faces = {Juno = "stare", [DEZ] = "scared", [RINA] = "shocked", Coach = "neutral"}})
end, function(K, S_)
	ticks(S_, 0, 0.7, 0.25)
	dialState(S_, 0.75, "calm")                                              -- the ticking stops: both hands freeze
end)

---------------------------------------------------------------------------------------------------------- 27-30: the win
line(27, function(K)
	stage(K, {near = showdown(), sit = bench(), nums = true, faces = {Juno = "angry", Coach = "neutral", [DEZ] = "scared", [RINA] = "shocked"}})
end, function(K, S_)
	local b2, b3 = S_.beat(2), S_.beat(3)
	cue(K, S_, "Coach", 0.2, "disagree", nil, nil)                            -- "I don't play"
	cue(K, S_, "Juno", b2 - 0.1, nil, "angry", "holdup")
	cue(K, S_, "Juno", b3 - 0.1, "point", "glee", nil)
end)
line(28, function(K)
	stage(K, {near = showdown(), sit = bench(), nums = true, whistle = "Coach", faces = {Juno = "angry", Coach = "neutral"}})
end, function(K, S_)
	local b2 = S_.beat(2)
	cue(K, S_, "Coach", 0.1, nil, "shocked", "flinch")                        -- the whistle shrieks
	fx(S_, b2 - 0.05, function() if D then D.setState("cracked") end; K.face("Coach", "shocked", 0) end)
end)
line(29, function(K)
	local at = showdown(); at.Coach = {COACH[1], COACH[2], 2, -20}
	stage(K, {near = at, sit = bench(), nums = true, dial = "cracked", faces = {Coach = "blank", Juno = "stare"}})
end, function(K, S_)
	local b2 = S_.beat(2)
	go(K, S_, 0.05, "Coach", 25, 12.2, 5)                                    -- dragged along the bench front, jerky
	go(K, S_, 3.3, "Coach", 32.5, 12.2, 5)
	fx(S_, math.max(b2 + 0.6, S_.dur - 0.7), function()
		K.place("Coach", LP.seat(12), LP.seat(12) + V3(0, 0, -10)); K.noFidget("Coach")
		K.sit("Coach", LP.seat(12) + V3(0, 1.8, 0), LP.seat(12) + V3(0, 0, -10)); K.face("Coach", "blank", 0)
		if D then D.setState("dark") end
	end)
end)
line(30, function(K)
	local at = showdown(); at.Coach = nil; at[TOB] = {TOBEND[1], TOBEND[2]}
	local sit = bench(); sit.Coach = 12
	stage(K, {near = at, sit = sit, nums = true, dial = "dark", twelve = "hidden", faces = {Coach = "blank", Juno = "glee", [TOB] = "worried"}})
end, function(K, S_)
	local b2 = S_.beat(2)
	fx(S_, 0.1, function() local p = workspace.FX:FindFirstChild("FM_LP_TWELVE"); if p then p.Plate.Transparency = 0; p.Plate.SurfaceGui.Enabled = true end end)   -- "12" appears on his chest
	fx(S_, b2 - 0.3, function() rootOf(TOB).Anchored = false; K.walk(TOB, R(-2.5, 11.5), 14) end)                                                        -- Tobias runs over and grabs her sleeve
	cue(K, S_, "Juno", b2 + 0.6, nil, "glee", "sleeves")
	cue(K, S_, TOB, b2 + 0.7, nil, "glee", "reach")
end)

---------------------------------------------------------------------------------------------------------- 31-35: kept, free, ticking again
line(31, function(K)
	local at = showdown(); at.Coach = nil; at[TOB] = {-2.5, 11.5}
	local sit = bench(); sit.Coach = 12
	stage(K, {near = at, sit = sit, nums = true, dial = "dark", twelve = "on", faces = {Coach = "blank", Juno = "glee", [TOB] = "glee"}})
end, function(K, S_)
	for i = 1, 11 do   -- one by one they blink and stand
		local t = 0.3 + (i - 1) * 0.17
		fx(S_, t, function() K.face(BK[i], "neutral", 0.1) end)
		fx(S_, t + 0.35, function() K.place(BK[i], LP.seat(i) + V3(0, 0, -2), LP.seat(i) + V3(0, 0, -12)); K.noFidget(BK[i]); K.anim(BK[i], "idle", 0.2) end)
	end
	cue(K, S_, "Kid5", S_.beat(2) - 0.05, nil, "worried", nil)                -- "Is it still Friday?"
end)
line(32, function(K)   -- the next Friday: bright, warm, the whole town plays, no captains and no fence line
	local at = {Juno = {2, 6.5}, Leo = {-4, 9}, [TOB] = {-1, 10.5}}
	local spots = {{8, 4}, {-9, 3}, {12, 12}, {-12, 8}, {4, 14}, {-6, 15}, {14, 6}, {-2, 3}, {10, 8}, {-8, 12}, {6, 11}, {-14, 4}, {1, 16}, {-10, 17}}
	local faces = {Juno = "glee", Leo = "glee", [TOB] = "laugh"}
	for k = 1, 14 do at[WN(k)] = {spots[k][1], spots[k][2]}; faces[WN(k)] = "glee" end
	stage(K, {near = at, faces = faces})
end, function(K, S_)
	for k = 1, 14, 2 do cue(K, S_, WN(k), 0.1 + k * 0.05, "cheer", "laugh", nil) end
	cue(K, S_, TOB, 0.2, "happy", "laugh", nil)
	cue(K, S_, "Leo", S_.beat(2), "agree", "glee", nil)
end, "day")
line(33, function(K)
	stage(K, {near = {Juno = {2.5, 9}, Leo = {-1.5, 9}}, faces = {Juno = "glee", Leo = "uhoh"}, whistle = "Juno"})
end, function(K, S_)
	cue(K, S_, "Leo", 0.2, nil, "uhoh", "lookup")                             -- "How did you do it?"
	cue(K, S_, "Juno", S_.beat(2) - 0.2, nil, "smirk", "holdup")              -- she holds up the whistle on her neck
end, "day")
line(34, function(K)
	local sit = {Coach = 12, Kid5 = 11}
	stage(K, {sit = sit, dial = "dark", twelve = "on", faces = {Coach = "blank", Kid5 = "neutral"}})
end, function(K, S_) end)
line(35, function(K)   -- night at the bench: the dials tick again
	stage(K, {sit = {Coach = 12}, dial = "calm", faces = {Coach = "stare"}})
end, function(K, S_)
	ticks(S_, 0.2, S_.dur, 0.5, 30)
	dialState(S_, S_.beat(2) - 0.1, "fast")                                  -- one quick tick-light flash for the end hold
	dialState(S_, S_.beat(2) + 0.3, "calm")
end, "if_midnight")

local function talk(K, S_)
	for _, q in ipairs(TALK[S_.line] or {}) do S_.at(math.max(0, q[2]), function() K.talk(q[1], q[3], q[4]) end) end
end
for n, spec in pairs(SPEC) do
	if type(n) == "number" then
		local run = spec.run
		spec.run = function(K, S_) talk(K, S_); if run then run(K, S_) end end
	end
end
return SPEC
