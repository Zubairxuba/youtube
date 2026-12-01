-- "The Secret Santa" (28 lines). Set: SS (roblox/src/SS.lua). Plan: projects/the-secret-santa/PLAN.md (shot list §4).
-- Room local coords: x right (+x = windows), z toward the back wall (shelf). Kids sit facing the board (-z). Cameras mostly from the front (-z side).
-- Looks: ss_day lines 1-16 and 24-28, ss_party lines 17-23 (switched on line 17's 3:00 clock insert).
local V3, CF = Vector3.new, CFrame.new
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SS = require(RS:WaitForChild("SS"))
local W = SS.W

local function sunOff()
	local L = game:GetService("Lighting")
	local sky = L:FindFirstChildOfClass("Sky"); if sky then sky.CelestialBodiesShown = false end
	local sr = L:FindFirstChildOfClass("SunRaysEffect"); if sr then sr.Intensity = 0 end
	local at = L:FindFirstChildOfClass("Atmosphere"); if at then at.Glare = 0 end
end
local function hideNames()
	for _, m in ipairs(workspace.Cast:GetChildren()) do local h = m:FindFirstChildOfClass("Humanoid"); if h then h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end end
end

-- seats: {col, row}; col 1 = door side (x -22.5), row 1 = front (z -8)
local SEAT = {
	Kid1 = {1, 1}, Kid2 = {2, 1}, Mia = {3, 1}, Ava = {4, 1}, Kid3 = {5, 1}, Kid4 = {6, 1},
	Kid5 = {1, 2}, Kid6 = {2, 2}, Leo = {3, 2}, Sam = {4, 2}, Juno = {5, 2}, Kid7 = {6, 2},
	Kid8 = {1, 3}, Kid9 = {2, 3}, Kid10 = {3, 3}, Kid11 = {4, 3}, Kid12 = {5, 3}, Kid13 = {6, 3},
	Kid14 = {1, 4}, W2 = {2, 4}, W3 = {3, 4}, W5 = {4, 4}, W6 = {5, 4}, W8 = {6, 4},
}
-- who is gone (in a globe) by line: Mon Leo; Tue Kid1, Kid2; Wed Ava, Kid3, Kid4; Thu Kid5, Kid6, Kid7 (9 = line 9's nine globes)
local GONE = {{"Leo", 2}, {"Kid1", 5}, {"Kid2", 5}, {"Kid3", 5}, {"Kid4", 5}, {"Ava", 7}, {"Kid5", 9}, {"Kid6", 9}, {"Kid7", 9}}
local OLD = {}   -- 44 old-class kids for line 22
local OLDPOS = {}
for _, i in ipairs({9, 11, 12, 14, 15, 17, 18, 20, 21, 23, 24, 26, 27, 29, 30, 32, 33, 35, 36, 38}) do OLD[#OLD + 1] = "W" .. i end
for i = 1, 24 do OLD[#OLD + 1] = "OK" .. i end

local function goneBy(line)   -- set of kids already in globes at the start of `line`
	local g = {}
	for _, e in ipairs(GONE) do if line > e[2] or (line == e[2] and e[1]:match("^Kid[3-7]$")) then g[e[1]] = true end end   -- Kid1/Kid2, Leo, Ava vanish on camera during their line; Kid3-7 between lines
	return g
end
local function seatOf(n) local s = SEAT[n]; return SS.seat(s[1], s[2]) end
local function sitAt(K, n) local p = seatOf(n); K.sit(n, p, p - V3(0, 0, 10)) end
local function stand(K, n, x, z, lx, lz) K.place(n, W(x, 0.1, z), W(lx, 0.1, lz)); K.noFidget(n); K.anim(n, "idle", 0) end

-- ---------------------------------------------------------------------------------------------- props built at runtime
local RT   -- workspace.Set.SS.Runtime
local G = {}       -- globe cache (built once on the server)
local SCALE0 = {}  -- each actor's normal scale (K.shrink changes it)
local function runtime()
	local set = workspace.Set.SS
	RT = set:FindFirstChild("Runtime") or Instance.new("Folder"); RT.Name = "Runtime"; RT.Parent = set
	return RT
end
local PARK = CF(0, -200, 0)   -- above the world's destroy height (-500)
local function hideG(g) if g then g:PivotTo(PARK) end end
local function showG(g, pos) if g then g:PivotTo(CF(pos)) end end   -- pos = base bottom centre
local NEW = {"Leo", "Kid1", "Kid2", "Kid3", "Kid4", "Ava", "Kid5", "Kid6", "Kid7"}   -- shelf row 1, cols 1-9
local SURV = {"Mia", "Kid8", "Kid9", "Kid10", "Kid11", "Kid12", "Kid13", "Kid14", "W2", "W3", "W5", "W6", "W8"}   -- seated on Friday (+ Sam, Juno standing)
local function buildGlobes(K)
	if G.built then return end
	runtime()
	local C = workspace.Cast
	-- the part is required twice on the server (rehearsal 2 built 50 globes): reuse globes another copy already made
	local made = SS.globe
	local SSg = setmetatable({}, {__index = SS})
	SSg.globe = function(parent, name, ...) return parent:FindFirstChild(name) or made(parent, name, ...) end
	local SS = SSg
	for _, n in ipairs(NEW) do
		G[n] = SS.globe(RT, "G_" .. n, {C[n]}, PARK.Position, n:match("^Kid") and "2026" or "2026", {animated = (n == "Leo" or n == "Ava")})
		hideG(G[n])
	end
	for i, n in ipairs(SURV) do
		G["H" .. i] = SS.globe(RT, "G_H" .. i, {C.Hale}, PARK.Position, "", {animated = (n == "Kid8")}); hideG(G["H" .. i])
	end
	G.HSam = SS.globe(RT, "G_HSam", {C.Hale}, PARK.Position, "", {}); hideG(G.HSam)
	G.HJuno = SS.globe(RT, "G_HJuno", {C.Hale}, PARK.Position, "", {}); hideG(G.HJuno)
	G.Hale = SS.globe(RT, "G_Hale", {C.Hale}, PARK.Position, "2026", {animated = true}); hideG(G.Hale)
	SS.globeClip(G.Leo, K.ANIM.ss_bang); SS.globeClip(G.Ava, K.ANIM.ss_bang); SS.globeClip(G.Hale, K.ANIM.ss_bang); SS.globeClip(G.H1, K.ANIM.ss_bang)
	for _, n in ipairs(workspace.Cast:GetChildren()) do SCALE0[n.Name] = n:GetScale() end
	G.built = true
end
-- a globe (or any model) held in an actor's hand: it stays anchored and follows the hand every frame (no physics weld to the actor:
-- a welded globe dragged Mia out of the world on rehearsal 1). drop() stops the follow and places it.
local held = {}
local function carry(K, g, who, off)
	local m = K.actor(who); local h = m and m:FindFirstChild("RightHand"); if not (g and h) then return end
	if held[g] then held[g]:Disconnect() end
	off = off or CF(0, -0.4, -0.9)
	g:PivotTo(h.CFrame * off)
	held[g] = RunService.Heartbeat:Connect(function() if h.Parent then g:PivotTo(h.CFrame * off) end end)
end
local function drop(g, pos)
	if g and held[g] then held[g]:Disconnect(); held[g] = nil end
	if g and pos then showG(g, pos) end
end

-- desk gifts (tag = kid name), the red marker, Sam's Monday stack. Cleared and rebuilt by every stage.
local function clearRT()
	runtime()
	for _, c in ipairs(RT:GetChildren()) do if not c.Name:match("^G_") and not c.Name:match("^FM_G_") then c:Destroy() end end
	for g in pairs(held) do drop(g) end   -- (drop edits `held` while iterating: Lua allows clearing fields)
	for _, g in pairs(G) do if typeof(g) == "Instance" then hideG(g) end end
end
local function deskGift(n, tag)
	local s = SEAT[n]; local top = SS.deskTop(s[1], s[2])
	return SS.gift(RT, "Gift_" .. n, CF(top + V3(0.5, 0.62, -0.2)), 1.2, tag or string.upper(n:match("^Kid") and "" or n))
end
local function marker(pos)
	local m = Instance.new("Model"); m.Name = "Marker"
	local b = Instance.new("Part"); b.Size = V3(0.2, 0.2, 0.9); b.Color = Color3.fromRGB(200, 30, 30); b.Anchored = true; b.CanCollide = false; b.CFrame = CF(pos); b.Parent = m
	m.PrimaryPart = b; m.Parent = RT
	return m
end

-- ---------------------------------------------------------------------------------------------- stage
local FACE = {grin = "creepy", sly = "smirk", determined = "grimace", dazed = "uhoh", pleading = "worried"}
-- o.seated = list of kids seated at their desks; o.stand = {name = {x, z, lookX, lookZ}}; o.gifts = true (desk gifts for the seated kids);
-- o.shelf = number of new globes on the shelf; o.faces = {name = face}
local function stage(K, o)
	sunOff(); hideNames(); buildGlobes(K); clearRT()
	local names = {}
	for _, n in ipairs(o.seated or {}) do names[#names + 1] = n end
	for n in pairs(o.stand or {}) do names[#names + 1] = n end
	for _, n in ipairs(o.extra or {}) do names[#names + 1] = n end
	K.only(table.unpack(names))
	for _, n in ipairs(names) do local m = K.actor(n); if m and SCALE0[n] and math.abs(m:GetScale() - SCALE0[n]) > 1e-3 then m:ScaleTo(SCALE0[n]) end end
	for _, n in ipairs(o.seated or {}) do sitAt(K, n); K.noFidget(n) end
	for n, p in pairs(o.stand or {}) do stand(K, n, p[1], p[2], p[3], p[4]) end
	if o.gifts then for _, n in ipairs(o.seated or {}) do deskGift(n) end end
	for i = 1, math.min(o.shelf or 0, #NEW) do showG(G[NEW[i]], SS.slot(i, 1)) end
	SS.clock(o.clock and o.clock[1] or 9, o.clock and o.clock[2] or 0)
	SS.bolt(o.bolt == true)
	for n, f in pairs(o.faces or {}) do K.face(n, FACE[f] or f, 0) end
end
local function class(line, without)   -- the seated class at the start of `line` (minus gone kids and `without`)
	local g = goneBy(line); local skip = {}; for _, n in ipairs(without or {}) do skip[n] = true end
	local out = {}
	for n in pairs(SEAT) do if not g[n] and not skip[n] then out[#out + 1] = n end end
	table.sort(out)
	return out
end
local function cue(K, S_, who, t, clip, face, opts)
	S_.at(math.max(0, t), function()
		if clip then K.clip(who, clip, opts or {}) end
		if face then K.face(who, FACE[face] or face, 0.2) end
	end)
end
local function fx(S_, t, f) S_.at(math.max(0, t), f) end
local function oldGlobes()   -- the 30 dated globes only (Globes also holds their FM_ focus marks)
	local out = {}
	for _, g in ipairs(workspace.Set.SS.Globes:GetChildren()) do if g.Name:match("^Old%d") then out[#out + 1] = g end end
	return out
end
local function vanish(K, n) local m = K.actor(n); if m then K.offstage(n) end end

-- ---------------------------------------------------------------------------------------------- camera beats
local function X(t, extra) for k, v in pairs(extra or {}) do t[k] = v end return t end
local function med(a, yaw, e) return X({frame = "medium", actor = a, angle = yaw or 0}, e) end
local function full(a, yaw, e) return X({frame = "full", actor = a, angle = yaw or 0}, e) end
local function close(a, yaw, e) return X({frame = "close", actor = a, angle = yaw or 0}, e) end
local function react(a, yaw, e) return X({frame = "close", actor = a, angle = yaw or 0, react = true}, e) end
local function two(a, b, e) return X({frame = "medium", actors = {a, b}, side = V3(0, 0, -1)}, e) end
local function ins(focus, fx_, fy, fz, e) return X({frame = "insert", focus = focus, from = V3(fx_, fy, fz), dist = 1.35}, e) end
local function keys(a, la, fov, b, lb) return {{0, W(table.unpack(a)), W(table.unpack(la)), fov}, {1, W(table.unpack(b or a)), W(table.unpack(lb or la)), fov}} end
local function L(t, e) for k, v in pairs(e or {}) do t[k] = v end return t end
local DAY, PARTY = {look = "ss_day"}, {look = "ss_party"}
local LOW, HIGH = {height = "low"}, {height = "high"}
-- shelf row-1 / slot helpers in local coords (for hand keys)
local function sx(col) return SS.SHELF_X[col] end

--<TIMING>
local CUE = {
}
local TALK = {
	[3] = {{"Hale", 2.20, 1.85, "ss3_1"}},
	[8] = {{"Juno", 0.03, 0.93, "ss8_1"}, {"Juno", 1.87, 1.01, "ss8_2"}},
	[12] = {{"Juno", 0.14, 1.35, "ss12_1"}, {"Juno", 2.22, 0.86, "ss12_2"}},
	[14] = {{"Hale", 0.09, 0.78, "ss14_1"}, {"Hale", 1.29, 1.15, "ss14_2"}},
	[17] = {{"Hale", 1.51, 1.01, "ss17_1"}},
	[19] = {{"Hale", 2.47, 0.71, "ss19_1"}},
	[21] = {{"Leo", 4.16, 0.47, "ss21_1"}},
}
--</TIMING>

-- one camera per beat; force.json cuts each line into exactly #CAM[line] beats (gen_force.py)
local CAM = {
	-- 1: hand-keyed push on the 2011 globe + rule label; then the class wide from the front, high, Hale dropping tags in the centre aisle
	[1] = {keys({-1.3, 11.0, 21.2}, {-1.3, 10.5, 26.4}, 50, {-1.3, 10.9, 22.0}, {-1.3, 10.5, 26.4}), keys({20, 22, -24}, {0, 2, 6}, 60)},
	[2] = {med("Leo", -30), keys({-4.5, 5.0, -3.4}, {-4.5, 3.7, 1.0}, 45, {-4.5, 4.8, -2.6}, {-4.5, 3.7, 1.0})},
	[3] = {med("Hale", -35, LOW)},
	[4] = {med("Sam", 30, HIGH)},
	[5] = {med("Kid1", 30), keys({8.4, 5.0, 18.6}, {8.4, 4.1, 26.4}, 50)},   -- slots 2-3: Kid1 and Kid2 land here on "globes"
	[6] = {keys({10.5, 6.2, 6.0}, {-0.6, 3.4, -9.0}, 46), keys({-2.4, 4.3, -10.2}, {-4.5, 3.4, -8.4}, 40)},
	[7] = {keys({-2.0, 4.4, -12.0}, {-4.5, 3.3, -5.6}, 50), react("Ava", 25)},
	[8] = {keys({8.2, 5.8, -3.8}, {6.6, 3.8, 3.8}, 52)},
	[9] = {keys({1.3, 6.0, 16.0}, {1.3, 4.3, 26.4}, 62), keys({9, 5.2, 13}, {3, 3.6, 16}, 55, {9, 5.2, 21}, {3, 3.6, 24})},
	[10] = {{{0, W(11.7, 7.9, 23.0), W(11.7, 7.3, 26.4), 48}, {0.5, W(-6.5, 7.9, 23.0), W(-6.5, 7.3, 26.4), 48}, {1, W(-1.3, 11.4, 23.0), W(-1.3, 10.8, 26.4), 48}}},   -- 1996 -> 2003 -> 2011
	[11] = {keys({-1.3, 18.6, 21.6}, {-1.3, 19.6, 27.4}, 50, {-1.3, 21.2, 22.6}, {-1.3, 21.6, 27.4}), med("Sam", -30, LOW)},
	[12] = {med("Juno", -40), keys({3.4, 6.2, 25.5}, {-22, 3.5, -21}, 42)},
	[13] = {keys({22, 24, -24}, {-2, 2, 8}, 62), keys({-31.2, 6.2, -13.6}, {-34.8, 5.4, -15.6}, 45)},
	[14] = {med("Hale", 30, LOW)},
	[15] = {two("Sam", "Juno", {height = "high"})},
	[16] = {keys({5.8, 3.9, -17.0}, {2, 3.0, -15.8}, 38), med("Sam", -40)},
	[17] = {ins("FM_SS_CLOCK", 0, 0, 1, {dist = 1.2}), med("Hale", -35, LOW)},
	[18] = {keys({0, 12, -26}, {0, 2.5, -2}, 62), react("Kid8", 20), keys({-22.5, 4.2, 3.4}, {-22.5, 3.4, 10.2}, 40)},
	[19] = {med("Hale", -20), keys({9.6, 5.0, -15.2}, {7.2, 3.8, -9.8}, 50)},
	[20] = {med("Hale", 90, LOW), keys({1.2, 1.5, -5.5}, {0, 0.7, -14}, 45)},
	[21] = {keys({8, 5.2, 20.2}, {8, 4.2, 26.4}, 50, {-6, 5.2, 20.2}, {-6, 4.2, 26.4}), med("Leo", -30)},
	[22] = {keys({14, 12, -22}, {14, 3, 16}, 62), med("Sam", 35, LOW)},
	[23] = {keys({sx(10) + 6.4, 5.6, 20.6}, {sx(10) + 1.4, 4.4, 24.2}, 50), keys({sx(10) - 0.1, 4.8, 23.4}, {sx(10), 4.3, 26.4}, 45)},
	[24] = {med("Sam", -30)},
	[25] = {react("Sam", -15), keys({7.8, 6.2, -1.6}, {4.5, 3.2, 1.0}, 46)},
	[26] = {keys({4.6, 4.6, -3.6}, {4.6, 3.4, 0.6}, 42, {4.6, 4.4, -3.0}, {4.6, 3.4, 0.6})},
	[28] = {close("Sam", 0)},
	[27] = {med("Sam", 20, HIGH)},
}
-- lines 26-27: one insert (26) then Sam pulling his hand back (27) (frame review)

-- ---------------------------------------------------------------------------------------------- lines
local SPEC = {SET_KEEP = {"SS"}}
local all = {}; for n in pairs(SEAT) do all[#all + 1] = n end

-- 1: shelf globe (2011, animated figure: SS.buildGlobes made it animated) + the class with 24 gifts under the tree; Hale drops tags
SPEC[1] = L({beat = "hook",
	setup = function(K)
		stage(K, {seated = class(1, {"Leo"}), stand = {Hale = {0, 16, 0, -10}, Leo = {-1.6, 4.2, -4.5, 1}}, faces = {Hale = "grin"}})
		local g = workspace.Set.SS.Globes:FindFirstChild("Old2011"); if g then SS.globeClip(g, K.ANIM.ss_bang) end
	end,
	run = function(K, S_) fx(S_, 0.2, function() K.walk("Hale", W(0, 0.1, -4), 6) end) end, beats = CAM[1]}, DAY)
SPEC[2] = L({
	setup = function(K) stage(K, {seated = class(2), gifts = true, faces = {Leo = "glee"}}) end,
	run = function(K, S_)
		cue(K, S_, "Leo", S_.ev("opened2") - 0.3, "ss_tear_sit", "glee", {loop = true})
		fx(S_, S_.beat(2) - 0.25, function() vanish(K, "Leo"); local gf = RT:FindFirstChild("Gift_Leo"); if gf then gf:Destroy() end
			showG(G.Leo, SS.deskTop(3, 2) + V3(0, 0, 0)) end)
	end, beats = CAM[2]}, DAY)
SPEC[3] = L({
	setup = function(K)
		stage(K, {seated = class(3), gifts = true, stand = {Hale = {0, 12, 0, 0}}, faces = {Hale = "grin"}})
		showG(G.Leo, SS.deskTop(3, 2))
	end,
	run = function(K, S_)
		fx(S_, 0.05, function() K.walk("Hale", W(-1.4, 0.1, 1.4), 7) end)
		fx(S_, 1.4, function() K.clip("Hale", "ss_talk", {}); carry(K, G.Leo, "Hale") end)
	end, beats = CAM[3]}, DAY)
SPEC[4] = L({
	setup = function(K) stage(K, {seated = class(4), gifts = true, faces = {Sam = "worried"}}) end,
	run = function(K, S_) cue(K, S_, "Sam", 0.3, "ss_write_sit", "worried", {}) end, beats = CAM[4]}, DAY)
SPEC[5] = L({
	setup = function(K) stage(K, {seated = class(5), gifts = true, shelf = 1, faces = {Kid1 = "glee", Kid2 = "glee"}}) end,
	run = function(K, S_)
		cue(K, S_, "Kid1", S_.ev("peeked5") - 0.4, "ss_tear_sit", "glee", {}); cue(K, S_, "Kid2", S_.ev("peeked5") - 0.2, "ss_tear_sit", "glee", {})
		fx(S_, S_.beat(2) - 0.2, function() vanish(K, "Kid1"); vanish(K, "Kid2") end)
		fx(S_, S_.ev("globes5"), function() showG(G.Kid1, SS.slot(2, 1)); showG(G.Kid2, SS.slot(3, 1)) end)
		fx(S_, S_.ev("three5"), function() showG(G.Kid3, SS.slot(4, 1)); showG(G.Kid4, SS.slot(5, 1)) end)   -- montage: Wednesday (Ava follows on line 7)
	end, beats = CAM[5]}, DAY)
SPEC[6] = L({
	setup = function(K)
		stage(K, {seated = class(6, {"Ava", "Mia"}), gifts = true, shelf = 5, stand = {Ava = {-0.6, -9.4, -4.5, -8}}, faces = {Ava = "sly", Sam = "suspicious"}})
		local gm = RT:FindFirstChild("Gift_Sam"); if gm then gm:Destroy() end
		local mia = SS.gift(RT, "Gift_Mia", CF(SS.deskTop(3, 1) + V3(0.5, 0.62, -0.2)), 1.2, "MIA")
	end,
	run = function(K, S_)
		cue(K, S_, "Ava", 0.1, "ss_write", "sly", {loop = true})
		fx(S_, math.min(S_.ev("marker6"), S_.beat(2) + 0.3), function() local t = RT.Gift_Mia.Tag; SS.tagText(t, "MIA", true, "AVA") end)
	end, beats = CAM[6]}, DAY)
SPEC[7] = L({
	setup = function(K)
		stage(K, {seated = class(7), gifts = true, shelf = 5, faces = {Mia = "glee", Ava = "neutral"}})
		local g = RT:FindFirstChild("Gift_Mia"); if g then SS.tagText(g.Tag, "MIA", true, "AVA") end
	end,
	run = function(K, S_)
		cue(K, S_, "Mia", S_.ev("opened7") - 0.4, "ss_tear_sit", "glee", {})
		fx(S_, S_.ev("shrank7") - 0.3, function()
			K.face("Ava", "shocked", 0.05)
			local m = K.actor("Ava"); if m then K.shrink("Ava", m:GetScale() * 0.12, 0.9) end
		end)
		fx(S_, S_.ev("shrank7") + 1.0, function() vanish(K, "Ava"); local g = RT:FindFirstChild("Gift_Mia"); if g then g:Destroy() end
			carry(K, G.Ava, "Mia", CF(0.3, 0.2, -0.8)); K.face("Mia", "shocked", 0.1) end)
	end, beats = CAM[7]}, DAY)
SPEC[8] = L({
	setup = function(K)
		stage(K, {seated = class(8, {"Juno"}), gifts = true, shelf = 6, stand = {Juno = {8.6, 4.4, 4.5, 3.6}}, faces = {Juno = "worried", Sam = "worried"}})
		local g = SS.gift(RT, "JunoTag", CF(W(8.0, 3.6, 3.6)) * CFrame.Angles(0, math.rad(70), 0), 0.01, ""); SS.tagText(g.Tag, "MIA", true, "AVA")
		g.Box.Transparency = 1; for _, p in ipairs(g:GetChildren()) do if p:IsA("BasePart") and p.Name ~= "Box" then p.Transparency = 1 end end
	end,
	run = function(K, S_) cue(K, S_, "Juno", 0.05, "ss_whisper", "worried", {}) ; cue(K, S_, "Juno", S_.ev("tag8") - 0.6, "ss_talk", nil, {}) end, beats = CAM[8]}, DAY)
SPEC[9] = L({
	setup = function(K) stage(K, {seated = class(9, {"Sam"}), gifts = true, shelf = 9, stand = {Sam = {3, 12, 2, 26}}, faces = {Sam = "scared"}}) end,
	run = function(K, S_)
		for i = 1, 9 do SS.globeFill(G[NEW[i]], 0.05, 0.1) end
		fx(S_, S_.ev("rising9") - 0.4, function() for i = 1, 9 do SS.globeFill(G[NEW[i]], 0.3, 1.6) end end)
		fx(S_, S_.beat(2) - 0.1, function() K.walk("Sam", W(2, 0.1, 24.2), 7) end)
	end, beats = CAM[9]}, DAY)
SPEC[10] = L({
	setup = function(K) stage(K, {seated = class(10, {"Sam", "Juno"}), gifts = true, shelf = 9, stand = {Sam = {2, 24.2, 2, 30}, Juno = {-3.5, 24.0, -3.5, 30}}, faces = {Sam = "scared"}}) end,
	run = function(K, S_) for i = 1, 9 do SS.globeFill(G[NEW[i]], 0.3, 0) end end, beats = CAM[10]}, DAY)
SPEC[11] = L({
	setup = function(K) stage(K, {seated = class(11, {"Sam", "Juno"}), gifts = true, shelf = 9, stand = {Sam = {2, 24.2, 2, 30}, Juno = {-3.5, 24.0, -3.5, 30}}, faces = {Sam = "shocked"}}) end,
	run = function(K, S_) for i = 1, 9 do SS.globeFill(G[NEW[i]], 0.3, 0) end end, beats = CAM[11]}, DAY)
SPEC[12] = L({
	setup = function(K)
		stage(K, {seated = class(12, {"Sam", "Juno"}), gifts = true, shelf = 9, stand = {Sam = {2, 24.2, -22, -21}, Juno = {-3.5, 24.0, 2, 22.4}, Hale = {-22, -21.8, -22, 0}}, faces = {Juno = "worried", Hale = "grin"}})
		local p = W(-21, 3.6, -19); SS.gift(RT, "HaleGift", CF(p), 1.4, "")
	end,
	run = function(K, S_)
		for i = 1, 9 do SS.globeFill(G[NEW[i]], 0.3, 0) end
		cue(K, S_, "Juno", 0.05, "ss_talk", "worried", {})
		cue(K, S_, "Hale", S_.beat(2) - 0.1, "ss_wrap", "grin", {loop = true})
	end, beats = CAM[12]}, DAY)
-- Friday: 15 left (13 seated + Sam + Juno). 13-16 ss_day (morning, lunch), 17-23 ss_party
local FRI = {"Mia", "Kid8", "Kid9", "Kid10", "Kid11", "Kid12", "Kid13", "Kid14", "W2", "W3", "W5", "W6", "W8"}
local FRI15 = {table.unpack(FRI)}; FRI15[#FRI15 + 1] = "Sam"; FRI15[#FRI15 + 1] = "Juno"
SPEC[13] = L({
	setup = function(K) stage(K, {seated = FRI15, gifts = true, shelf = 9, stand = {Hale = {-32.8, -18.6, -40, -16}}, faces = {Hale = "grin", Sam = "worried", Juno = "worried"}}) end,
	run = function(K, S_) fx(S_, S_.ev("locked13") - 0.1, function() SS.bolt(true) end) end, beats = CAM[13]}, DAY)
SPEC[14] = L({
	setup = function(K) stage(K, {seated = FRI15, gifts = true, shelf = 9, bolt = true, stand = {Hale = {11, -23.6, 11, 0}}, faces = {Hale = "grin"}}) end,
	run = function(K, S_) cue(K, S_, "Hale", 0.1, "ss_talk", "grin", {}) end, beats = CAM[14]}, DAY)
local function table15()   -- 15 gold tags + the red marker on the gift table
	for i = 1, 15 do
		local x, z = -4 + ((i - 1) % 5) * 2, -17.8 + math.floor((i - 1) / 5) * 1.0
		SS.tag(RT, "TT" .. i, CF(W(x, 3.05, z)) * CFrame.Angles(math.rad(-90), 0, 0), FRI15[i] == "Sam" and "SAM" or (FRI15[i] == "Juno" and "JUNO" or string.upper(FRI15[i]:match("^Kid") and "" or FRI15[i])))
	end
	marker(W(3.5, 3.1, -16.4))
end
SPEC[15] = L({
	setup = function(K) stage(K, {seated = FRI, gifts = true, shelf = 9, bolt = true, clock = {12, 10}, stand = {Sam = {1.5, -14.4, 1.5, -20}, Juno = {-3.8, -14.4, -3.8, -20}}, faces = {Sam = "grimace", Juno = "grimace"}}); table15() end,
	run = function(K, S_) end, beats = CAM[15]}, DAY)
SPEC[16] = L({
	setup = function(K) stage(K, {seated = FRI, gifts = true, shelf = 9, bolt = true, clock = {12, 30}, stand = {Sam = {1.5, -14.4, 1.5, -20}, Juno = {-3.8, -14.4, -3.8, -20}}, faces = {Sam = "grimace"}}); table15() end,
	run = function(K, S_)
		cue(K, S_, "Sam", 0.05, "ss_write", "grimace", {loop = true})
		fx(S_, math.min(S_.ev("crossed16"), 0.6), function() local t = RT:FindFirstChild("TT" .. 14); if t then SS.tagText(t, "SAM", true) end end)
	end, beats = CAM[16]}, DAY)
local function party(K, o)
	o.seated = FRI; o.gifts = true; o.shelf = 9; o.bolt = true; o.clock = {3, 0}
	stage(K, o)
	for _, n in ipairs(FRI) do local g = RT:FindFirstChild("Gift_" .. n); if g then SS.tagText(g.Tag, "MR. HALE") end end
end
local function hales(show)   -- the 15 tiny-Hale globes on the desks / table
	for i, n in ipairs(FRI) do local s = SEAT[n]; if show then showG(G["H" .. i], SS.deskTop(s[1], s[2]) + V3(0.5, 0, -0.2)) else hideG(G["H" .. i]) end end
	if show then showG(G.HSam, W(2.5, 2.9, -16.8)); showG(G.HJuno, W(-2.5, 2.9, -16.8)) else hideG(G.HSam); hideG(G.HJuno) end
end
SPEC[17] = L({
	setup = function(K) party(K, {stand = {Hale = {0, -21.6, 0, 0}, Sam = {6, -12.6, 0, -20}, Juno = {-6, -12.6, 0, -20}}, faces = {Hale = "grin", Sam = "grimace", Juno = "worried"}}) end,
	run = function(K, S_) cue(K, S_, "Hale", S_.ev("clapped17") - 0.3, "applaud", "grin", {}) end, beats = CAM[17]}, PARTY)
SPEC[18] = L({
	setup = function(K) party(K, {stand = {Hale = {0, -21.6, 0, 0}, Sam = {6, -12.6, 0, -20}, Juno = {-6, -12.6, 0, -20}}, faces = {Hale = "grin", Kid8 = "glee"}}) end,
	run = function(K, S_)
		for _, n in ipairs(FRI) do cue(K, S_, n, S_.ev("tore18") - 0.3 + math.random() * 0.2, "ss_tear_sit", "glee", {}) end
		fx(S_, S_.ev("tore18") + 0.5, function()
			for _, n in ipairs(FRI) do local g = RT:FindFirstChild("Gift_" .. n); if g then g.Box.Transparency = 1; g.RibbonA.Transparency = 1; g.RibbonB.Transparency = 1; g.Bow.Transparency = 1 end end
			hales(true)
		end)
		fx(S_, S_.beat(2) - 0.1, function() K.face("Kid8", "shocked", 0.05) end)
	end, beats = CAM[18]}, PARTY)
SPEC[19] = L({
	setup = function(K)
		party(K, {stand = {Hale = {0, -21.6, 0, 0}, Sam = {6, -12.6, 0, -20}, Juno = {-6, -12.6, 0, -20}}, faces = {Hale = "shocked", Sam = "grimace"}})
		hales(true); for _, n in ipairs(FRI) do local g = RT:FindFirstChild("Gift_" .. n); if g then g:Destroy() end end
	end,
	run = function(K, S_)
		cue(K, S_, "Hale", 0.05, "ss_shrink", "shocked", {})
		fx(S_, 0.1, function() local m = K.actor("Hale"); if m then K.shrink("Hale", SCALE0.Hale * 0.85, math.max(0.5, S_.dur - 0.3)) end end)
		fx(S_, S_.beat(2) - 0.1, function() K.walk("Sam", W(7.2, 0.1, -9.8), 4); K.face("Sam", "grimace", 0.1) end)
	end, beats = CAM[19]}, PARTY)
SPEC[20] = L({
	setup = function(K)
		party(K, {stand = {Hale = {0, -21.6, 0, 0}, Sam = {7.2, -9.8, 0, -20}, Juno = {-6, -12.6, 0, -20}}, faces = {Hale = "shocked", Sam = "stare"}})
		hales(true); for _, n in ipairs(FRI) do local g = RT:FindFirstChild("Gift_" .. n); if g then g:Destroy() end end
		local m = K.actor("Hale"); if m then K.shrink("Hale", SCALE0.Hale * 0.85, 0) end
	end,
	run = function(K, S_)
		fx(S_, 0.05, function() K.shrink("Hale", SCALE0.Hale * 0.11, 1.1) end)
		fx(S_, 1.15, function()
			vanish(K, "Hale"); showG(G.Hale, W(0, 0, -21.6)); hales(false)
			local TS = game:GetService("TweenService"); local v = Instance.new("CFrameValue"); v.Value = CF(W(0, 0, -21.6))
			v.Changed:Connect(function(c) G.Hale:PivotTo(c) end)
			TS:Create(v, TweenInfo.new(1.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Value = CF(W(0, 0, -11.6)) * CFrame.Angles(math.rad(-30), 0, 0)}):Play()
		end)
	end, beats = CAM[20]}, PARTY)
SPEC[21] = L({
	setup = function(K)
		party(K, {stand = {Sam = {7.2, -9.8, 0, -20}, Juno = {-6, -12.6, 0, -20}}, extra = {}, faces = {Sam = "stare"}})
		for _, n in ipairs(FRI) do local g = RT:FindFirstChild("Gift_" .. n); if g then g:Destroy() end end
		showG(G.Hale, W(0, 0, -11.6))
	end,
	run = function(K, S_)
		fx(S_, S_.ev("cracked21") - 0.05, function() for i = 1, 9 do SS.globeCrack(G[NEW[i]]) end end)
		fx(S_, S_.beat(2) - 0.25, function() sitAt(K, "Leo"); K.noFidget("Leo"); K.face("Leo", "shocked", 0); K.face("Leo", "shocked", 0) end)
	end, beats = CAM[21]}, PARTY)
SPEC[22] = L({
	setup = function(K)
		local st = {Sam = {7.2, -9.8, 0, 20}, Juno = {-6, -12.6, 0, 20}}
		party(K, {seated = FRI, stand = st, extra = {"Leo"}, faces = {Sam = "shocked"}})
		sitAt(K, "Leo")
		for _, n in ipairs(FRI) do local g = RT:FindFirstChild("Gift_" .. n); if g then g:Destroy() end end
		showG(G.Hale, W(0, 0, -11.6))
		-- the old classes come out of the cracked globes at the shelf: 44 kids. They are moved ANCHORED (K.slide) with a walk cycle:
		-- these extras use a collision group that ignores the floor, so a physics walk dropped them through it (rehearsal 4).
		-- window aisle: 3 files x 7 (x 27.5-32.5); centre aisle: 2 files x 7 (x -1.1, 1.1); the rest in a row along the shelf
		OLDPOS = {}
		for i, n in ipairs(OLD) do
			local x, z
			if i <= 21 then x, z = 27.5 + ((i - 1) % 3) * 2.5, 24.5 - math.floor((i - 1) / 3) * 2.6
			elseif i <= 35 then local k = i - 22; x, z = (k % 2 == 0) and -1.2 or 1.2, 24.5 - math.floor(k / 2) * 2.6
			else local k = i - 36; x, z = 9 + k * 2.2, 24.6 end
			OLDPOS[n] = {x, z}
			K.place(n, W(x, 0.1, z), W(x, 0.1, z - 10)); K.noFidget(n); K.face(n, "uhoh", 0)
			local m = K.actor(n); if m then m.PrimaryPart.Anchored = true end
		end
	end,
	run = function(K, S_)
		for _, gl in ipairs(oldGlobes()) do fx(S_, 0.02, function() SS.globeCrack(gl) end) end
		for i, n in ipairs(OLD) do
			fx(S_, 0.15 + (i % 7) * 0.08, function()
				local m = K.actor(n); local p = OLDPOS[n]; if not (m and p) then return end
				local here = m:GetPivot().Position
				local dist = (i > 35) and 2.5 or 8
				K.anim(n, "walk", 0.1)
				K.slide(n, Vector3.new(here.X, here.Y, here.Z - dist), math.max(1, S_.dur - 0.3))
			end)
		end
	end, beats = CAM[22]}, PARTY)
-- (line 22 lists the OLD kids as extra actors so K.only keeps them)
local s22 = SPEC[22].setup
SPEC[22].setup = function(K)
	local keep = {"Sam", "Juno", "Leo"}; for _, n in ipairs(FRI) do keep[#keep + 1] = n end; for _, n in ipairs(OLD) do keep[#keep + 1] = n end
	s22(K); K.only(table.unpack(keep))
end
SPEC[23] = L({
	setup = function(K)
		stage(K, {seated = FRI, extra = {"Leo"}, bolt = false, clock = {3, 20}, stand = {Sam = {sx(10) + 1.4, 23.0, sx(10), 30}}, faces = {Sam = "sad"}})
		sitAt(K, "Leo")
		for _, gl in ipairs(oldGlobes()) do SS.globeCrack(gl) end
		for i = 1, 9 do SS.globeCrack(G[NEW[i]]) end
		carry(K, G.Hale, "Sam", CF(0, -0.3, -1.0))
	end,
	run = function(K, S_)
		fx(S_, S_.ev("shelf23") - 0.2, function() drop(G.Hale, SS.slot(10, 1)) end)
	end, beats = CAM[23]}, PARTY)
-- Monday (ss_day): the class back (all 24 incl. the nine), Sam alone at his desk with the red hat + red paper
local function monday(K, o)
	stage(K, o)
	local top = SS.deskTop(4, 2)
	local hat = Instance.new("Part"); hat.Name = "SantaHat"; hat.Shape = Enum.PartType.Ball; hat.Size = V3(1.2, 0.8, 1.2); hat.Color = Color3.fromRGB(200, 30, 36)
	hat.Material = Enum.Material.Fabric; hat.Anchored = true; hat.CanCollide = false; hat.CFrame = CF(top + V3(1.45, 0.4, 0.6)); hat.Parent = RT
	local roll = Instance.new("Part"); roll.Name = "Roll"; roll.Shape = Enum.PartType.Cylinder; roll.Size = V3(2.6, 0.5, 0.5); roll.Color = Color3.fromRGB(200, 30, 36)
	roll.Material = Enum.Material.Fabric; roll.Anchored = true; roll.CanCollide = false; roll.CFrame = CF(top + V3(0.4, 0.3, 0.85)); roll.Parent = RT
	showG(G.Hale, SS.slot(10, 1))
	for _, gl in ipairs(oldGlobes()) do SS.globeCrack(gl) end
end
local stackN = 0
local function stackGift(i, tag)
	local top = SS.deskTop(4, 2)
	local x = ({-0.9, 0.3, 1.3})[(i - 1) % 3 + 1]
	return SS.gift(RT, "Stack" .. i, CF(top + V3(x, 0.4 + math.floor((i - 1) / 3) * 0.8, -0.3)), 0.8, tag or "")
end
SPEC[24] = L({
	setup = function(K) monday(K, {seated = class(1, {"Sam"}), stand = {Sam = {0, -10, 0, 4}}, faces = {Sam = "stare"}}) end,
	run = function(K, S_)
		fx(S_, 0.05, function() K.walk("Sam", W(0.2, 0.1, 2.6), 6) end)
		fx(S_, math.max(0.5, S_.dur - 0.6), function() K.face("Sam", "stare", 0.1) end)
	end, beats = CAM[24]}, DAY)
SPEC[25] = L({
	setup = function(K) monday(K, {seated = class(1), faces = {Sam = "scared"}}) end,
	run = function(K, S_)
		cue(K, S_, "Sam", 0.05, "ss_wrap_sit", "scared", {loop = true, speed = 1.6})
		for i = 1, 9 do fx(S_, 0.2 + i * (S_.dur - 0.4) / 9, function() stackGift(i) end) end
	end, beats = CAM[25]}, DAY)
local NAMES = {"JUNO", "LEO", "MIA", "AVA", "KAI", "ZOE", "BEN", "NIA", "OWEN"}
SPEC[26] = L({
	setup = function(K) monday(K, {seated = class(1), faces = {Sam = "stare"}}); for i = 1, 9 do stackGift(i, i == 1 and "" or "") end end,
	run = function(K, S_)
		for i = 1, 8 do   -- every tag but one writes itself, letter by letter
			local tg = RT:FindFirstChild("Stack" .. i) and RT["Stack" .. i].Tag
			local nm = NAMES[i]
			for k = 1, #nm do fx(S_, 0.1 + (i - 1) * 0.18 + k * 0.06, function() if tg then SS.tagText(tg, nm:sub(1, k)) end end) end
		end
	end, beats = CAM[26]}, DAY)
SPEC[27] = L({
	setup = function(K)
		monday(K, {seated = class(1), faces = {Sam = "stare"}})
		for i = 1, 9 do local g = stackGift(i); if i <= 8 then SS.tagText(g.Tag, NAMES[i]) end end
	end,
	run = function(K, S_) end, beats = CAM[27]}, DAY)
SPEC[28] = L({
	setup = function(K)
		monday(K, {seated = class(1, {"Sam"}), stand = {Sam = {0, -3.0, 0, -12}}, faces = {Sam = "stare"}})
		local t = SS.tag(RT, "BlankTag", CF(0, -500, 0), "")
		t.Card.Size = V3(1.2, 0.8, 0.05)
		local r = K.actor("Sam").HumanoidRootPart.CFrame
		t:PivotTo(r * CF(0.9, 1.5, -1.3) * CFrame.Angles(math.rad(-5), 0, 0))   -- card front (-Z) faces where Sam faces
		K.pose("Sam", "holdup", 0)
	end,
	run = function(K, S_) end, beats = CAM[28]}, DAY)

-- the Leo stand-in on line 1 is not needed: Leo sits at his desk (the class is complete on line 1)
SPEC[1].setup = function(K)
	stage(K, {seated = class(1), stand = {Hale = {0, 16, 0, -10}}, faces = {Hale = "grin"}})
	local g = workspace.Set.SS.Globes:FindFirstChild("Old2011"); if g then SS.globeClip(g, K.ANIM.ss_bang) end
end

-- build the globe cache when the part loads (server), not during line 1's setup (rehearsal 1: line 1 staged 7.6 s late)
if RunService:IsServer() then task.defer(function() buildGlobes(require(RS:WaitForChild("Kit"))) end) end

local function talk(K, S_)
	for _, q in ipairs(TALK[S_.line] or {}) do S_.at(math.max(0, q[2]), function() K.talk(q[1], q[3], q[4]) end) end
end
for line, spec in pairs(SPEC) do
	if type(line) == "number" then
		local run = spec.run
		spec.run = function(K, S_) talk(K, S_); if run then run(K, S_) end end
	end
end
return SPEC
