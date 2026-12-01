-- "Keep Walking" (22 lines). Set: KW (roblox/src/KW.lua). Plan: projects/keep-walking/PLAN.md.
-- Camera side is -z; the street runs along x, walkers go +x; the Edge (fog wall) is fixed at the -x end. Night 1-20, overcast noon 21-22.
local V3 = Vector3.new
local RS = game:GetService("ReplicatedStorage")
local KW = require(RS:WaitForChild("KW"))
local W, R = KW.W, KW.ROAD

local function sunOff()
	local L = game:GetService("Lighting")
	local sky = L:FindFirstChildOfClass("Sky"); if sky then sky.CelestialBodiesShown = false end
	local sr = L:FindFirstChildOfClass("SunRaysEffect"); if sr then sr.Intensity = 0 end
	local at = L:FindFirstChildOfClass("Atmosphere"); if at then at.Glare = 0 end
end
local function hideNames()
	for _, m in ipairs(workspace.Cast:GetChildren()) do local h = m:FindFirstChildOfClass("Humanoid"); if h then h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end end
end
local NAMED = {"Sam", "Mom", "Juno", "Leo", "Grandpa", "Mayor"}
local EXTRAS = {}
for i = 1, 38 do EXTRAS[i] = "W" .. i end
local function at(x, z, dx, dz) return {W(x, R, z), W(x + (dx or 1) * 20, R, z + (dz or 0) * 20)} end

-- base layout, lines 1-6 (tail of the crowd 30 studs from the fog wall); Sam walks beside Mom, the Mayor leads
local B = {Mom = {-108, -8}, Sam = {-101, -8}, Grandpa = {-94, -4}, Juno = {-104, -4}, Leo = {-79, -4}, Mayor = {-64, -8}}
local FACE = {scream = "shocked", shocked = "uhoh", determined = "grimace", pleading = "worried", relief = "laugh", tender = "glee", calm = "neutral", scared = "scared", neutral = "neutral", worried = "worried", laugh = "laugh"}

-- lattice slots for the 38 extras: 5 rows 4 studs apart, columns 7 apart, odd rows shifted 3.5 (never within 4.2 studs of a named actor)
local function crowdSlots(x0, named)
	local slots = {}
	for col = 0, 13 do for row = 0, 4 do
		local x, z = x0 + col * 7 + (row % 2) * 3.5, -8 + row * 4
		local ok = true
		for _, p in pairs(named) do if (x - p[1]) ^ 2 + (z - p[2]) ^ 2 < 4.2 ^ 2 then ok = false end end
		if ok then slots[#slots + 1] = {x, z} end
	end end
	return slots
end

-- o.pos = {name = {x, z}} for the named actors on stage; o.x0 = crowd tail x; o.speed = belt mph; o.walk = named actors that walk in place;
-- o.crowd = false hides the extras; o.bare = Sam's left sneaker is gone; o.faces = {name = face key}
local function stage(K, o)
	sunOff(); hideNames()
	K.beltClear()
	local names = {}
	for n in pairs(o.pos or {}) do names[#names + 1] = n end
	if o.crowd ~= false then for _, n in ipairs(EXTRAS) do names[#names + 1] = n end end
	K.only(table.unpack(names))
	KW.reveal(o.reveal == true)
	for n, p in pairs(o.pos or {}) do
		K.place(n, W(p[1], R, p[2]), W(p[1] + 20, R, p[2])); K.noFidget(n); K.anim(n, "idle", 0)
	end
	local walkers = o.walk or {}
	if o.crowd ~= false then
		local slots = crowdSlots(o.x0 or -112, o.pos or {})
		for i, n in ipairs(EXTRAS) do
			local s = slots[i]
			if s then K.place(n, W(s[1], R, s[2]), W(s[1] + 20, R, s[2])); K.noFidget(n); K.anim(n, "idle", 0) end
		end
		for _, n in ipairs(EXTRAS) do table.insert(walkers, n) end
	end
	K.belt.set(o.speed or 4); KW.pole(o.speed or 4)
	for _, n in ipairs(walkers) do K.beltWalk(n, 0) end
	for n, f in pairs(o.faces or {}) do K.face(n, FACE[f] or f, 0) end
	local sam = K.actor("Sam")
	local lf = sam and sam:FindFirstChild("LeftFoot")
	if lf then
		if not lf:GetAttribute("C0") then lf:SetAttribute("C0", lf.Color) end
		lf.Color = o.bare and sam.Head.Color or lf:GetAttribute("C0")
	end
end
local function cue(K, S_, who, t, anim, face, pose)
	S_.at(math.max(0, t), function()
		if anim then K.anim(who, anim, 0.15) end
		if face then K.face(who, FACE[face] or face, 0.2) end
		if pose then K.pose(who, pose ~= "none" and pose or nil, 0.25) end
	end)
end
local function fx(S_, t, f) S_.at(math.max(0, t), f) end
local function spd(K, S_, t, mph, ramp) fx(S_, t, function() K.belt.set(mph, ramp or 0.4); KW.pole(mph) end) end
local function X(t, extra) for k, v in pairs(extra or {}) do t[k] = v end return t end
local function med(a, yaw, e) return X({frame = "medium", actor = a, angle = yaw or 0}, e) end
local function full(a, yaw, e) return X({frame = "full", actor = a, angle = yaw or 0}, e) end
local function close(a, yaw, e) return X({frame = "close", actor = a, angle = yaw or 0}, e) end
local function react(a, yaw, e) return X({frame = "close", actor = a, angle = yaw or 0, react = true}, e) end
local function two(a, b, e) return X({frame = "medium", actors = {a, b}, side = V3(0, 0, -1)}, e) end
local function ins(focus, fx_, fy, fz, e) return X({frame = "insert", focus = "FM_KW_" .. focus, from = V3(fx_, fy, fz), dist = 1.35}, e) end
local function keys(a, la, fov, b, lb) return {{0, W(table.unpack(a)), W(table.unpack(la)), fov}, {1, W(table.unpack(b or a)), W(table.unpack(lb or la)), fov}} end
local function L(t, e) for k, v in pairs(e or {}) do t[k] = v end return t end
local NIGHT, NOON = {look = "kw_night"}, {look = "kw_noon"}
local LOW, HIGH = {height = "low"}, {height = "high"}

--<TIMING>
local CUE = {
}
local TALK = {
	[2] = {{"Mom", 3.35, 0.76, "kw2_1"}},
	[5] = {{"Mayor", 0.07, 0.49, "kw5_1"}},
	[8] = {{"Sam", 0.08, 0.25, "kw8_1"}},
	[10] = {{"Sam", -0.01, 0.38, "kw10_1"}, {"Sam", 0.78, 0.49, "kw10_2"}},
	[14] = {{"Sam", 0.15, 0.38, "kw14_1"}, {"Sam", 1.07, 0.25, "kw14_2"}},
	[22] = {{"Mom", 0.70, 0.48, "kw22_1"}, {"Mom", 2.88, 0.38, "kw22_2"}},
}
--</TIMING>

local function P(over) local t = {}; for k, v in pairs(B) do t[k] = v end; for k, v in pairs(over or {}) do t[k] = v end; return t end
local function stopWave(K, S_, from, to)   -- extras stop one after another, sorted by x (the wave runs from the tail to the front)
	local list = {}
	for _, n in ipairs(EXTRAS) do local m = K.actor(n); if m then list[#list + 1] = {n, m:GetPivot().Position.X} end end
	table.sort(list, function(a, b) return a[2] < b[2] end)
	for i, e in ipairs(list) do
		fx(S_, from + (to - from) * (i - 1) / math.max(1, #list - 1), function() K.beltOff(e[1]); K.anim(e[1], "idle", 0.2); K.face(e[1], "uhoh", 0.1) end)
	end
end
local function sitDown(K, S_, who, t, x, z, face)
	fx(S_, t, function() K.beltOff(who); K.sit(who, W(x, R, z), W(x + 4, R, z)); if face then K.face(who, FACE[face] or face, 0.1) end end)
end

local CAM = {
	[1] = {keys({60, 14, 0}, {-70, 6, 0}, 55), ins("BANNER", 1, 0.12, 0, {dist = 1.1}), med("Sam", -25)},
	[2] = {two("Mom", "Sam"), med("Mom", -35), med("Sam", 25), med("Mom", 30, LOW)},
	[3] = {med("Grandpa", -25), med("Sam", 25)},
	[4] = {med("Mayor", -30, LOW), med("Mayor", 20), two("Juno", "Leo")},
	[5] = {react("Mayor", -20), two("Sam", "Mom")},
	[6] = {med("Sam", -30, HIGH), ins("FOG", 0.2, 0.1, -1, {dist = 1.8}), med("Mom", -35), med("Sam", 50), two("Mom", "Sam")},
	[7] = {med("Mom", -35, LOW), react("Mom", -20), keys({-112, 6, -22}, {-124, 3, -8}, 50, {-122, 6, -22}, {-128, 3, -8})},
	[8] = {med("Sam", -35), ins("POLE", 1, 0.1, -0.3, {dist = 1.0}), med("Mom", 30)},
	[9] = {med("Juno", -30), med("Sam", -20, LOW), ins("POLE", 1, 0.1, -0.3, {dist = 1.0}), med("Sam", 35)},
	[10] = {med("Sam", -30, LOW), keys({-64, 14, -26}, {-80, 3, 0}, 50), med("Mayor", -25)},
	[11] = {med("Sam", -40, LOW)},
	[12] = {keys({-92, 6, -22}, {-96, 3.5, -8}, 52, {-124, 6, -22}, {-128, 3.5, -8}), med("Juno", -30), two("Mom", "Sam")},
	[13] = {X(two("Sam", "Mom"), {height = "low"}), med("Sam", -45, LOW)},
	[14] = {med("Juno", -25), two("Sam", "Mom")},
	[15] = {ins("POLE", 1, 0.1, -0.3, {dist = 1.0}), med("Leo", -25), med("Mayor", -20), keys({-96, 16, -30}, {-84, 3, 0}, 55)},
	[16] = {keys({-96, 16, -30}, {-84, 3, 0}, 55), ins("SIGN", 1, 0.3, 0, {dist = 1.8}), med("Sam", -30, LOW)},
	[17] = {ins("POLE", 1, 0.1, -0.3, {dist = 1.0}), keys({-84, 5, -20}, {-92, 4, 0}, 52, {-86, 5, -18}, {-92, 4, 0})},
	[18] = {med("Sam", -40, LOW), react("Mom", -20)},
	[19] = {ins("SIGN", 1, 0.5, 0, {dist = 1.8}), keys({-112, 6, -20}, {-136, 4, -5}, 55)},
	[20] = {med("Grandpa", -25), keys({-96, 14, -30}, {-90, 2, -4}, 55)},
	[21] = {keys({-40, 28, -40}, {-40, 1, 0}, 55), med("Leo", -25), med("Juno", 25)},
	[22] = {X(two("Sam", "Mom"), {}), med("Mom", -25), ins("SIGN", 1, 0.5, 0, {dist = 2.2})},
}

local SPEC = {
	SET_KEEP = {"KW"},
	[1] = L({beat = "hook",
		setup = function(K) stage(K, {pos = P(), walk = NAMED, speed = 4, faces = {Sam = "neutral", Mom = "calm", Grandpa = "calm", Juno = "neutral", Leo = "neutral", Mayor = "neutral"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("edge1") - 0.4, nil, "worried") end, beats = CAM[1]}, NIGHT),
	[2] = L({
		setup = function(K) stage(K, {pos = P(), walk = NAMED, speed = 4, faces = {Sam = "neutral", Mom = "calm"}}) end,
		run = function(K, S_) cue(K, S_, "Mom", S_.ev("walking2") - 0.3, "wave", "calm") end, beats = CAM[2]}, NIGHT),
	[3] = L({
		setup = function(K) stage(K, {pos = P(), walk = NAMED, speed = 4, faces = {Grandpa = "calm", Sam = "neutral"}}) end,
		run = function(K, S_) cue(K, S_, "Grandpa", S_.ev("beaten3") - 0.4, "point", "calm") end, beats = CAM[3]}, NIGHT),
	[4] = L({
		setup = function(K) stage(K, {pos = P(), walk = NAMED, speed = 4, faces = {Mayor = "shocked", Juno = "worried", Leo = "worried"}}) end,
		run = function(K, S_)
			spd(K, S_, S_.ev("six4") - 0.2, 6, 0.6)
			cue(K, S_, "Mayor", S_.ev("midnight4") - 0.2, "louder", "shocked")
		end, beats = CAM[4]}, NIGHT),
	[5] = L({
		setup = function(K) stage(K, {pos = P(), walk = NAMED, speed = 6, faces = {Mayor = "scream", Sam = "scared", Mom = "scared"}}) end,
		run = function(K, S_)
			spd(K, S_, S_.ev("run5") - 0.1, 8, 0.5)
			cue(K, S_, "Mayor", S_.ev("faster5") - 0.4, "louder", "scream")
		end, beats = CAM[5]}, NIGHT),
	[6] = L({
		setup = function(K) stage(K, {pos = P(), walk = NAMED, speed = 8, faces = {Sam = "scared", Mom = "scared"}}) end,
		run = function(K, S_)
			spd(K, S_, S_.ev("ten6") - 0.1, 10, 0.5)
			cue(K, S_, "Sam", S_.ev("edge6") - 0.3, nil, "scared")
		end, beats = CAM[6]}, NIGHT),
	[7] = L({
		setup = function(K) stage(K, {pos = P(), walk = NAMED, speed = 10, faces = {Mom = "scream", Sam = "scared"}}) end,
		run = function(K, S_)
			fx(S_, S_.ev("dragged7") - 0.2, function() K.slide("Mom", W(-126, R, -8), 1.2, "fp_startle"); K.face("Mom", "shocked", 0.1) end)
		end, beats = CAM[7]}, NIGHT),
	[8] = L({
		setup = function(K)
			local p = P({Mom = {-126, -8}}); stage(K, {pos = p, walk = {"Sam", "Mom", "Juno", "Leo", "Grandpa", "Mayor"}, speed = 10, faces = {Sam = "scared", Mom = "scared"}})
		end,
		run = function(K, S_) spd(K, S_, S_.ev("twelve8") - 0.1, 12, 0.4); cue(K, S_, "Sam", S_.ev("noticed8") - 0.2, nil, "shocked") end, beats = CAM[8]}, NIGHT),
	[9] = L({
		setup = function(K) stage(K, {pos = P({Mom = {-126, -8}}), walk = NAMED, speed = 12, faces = {Sam = "shocked", Juno = "scared"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("copying9") - 0.4, nil, "shocked") end, beats = CAM[9]}, NIGHT),
	[10] = L({
		setup = function(K) stage(K, {pos = P({Mom = {-126, -8}}), walk = NAMED, speed = 12, faces = {Sam = "scream", Mayor = "scream"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", S_.ev("stop10") - 0.5, "louder", "scream") end, beats = CAM[10]}, NIGHT),
	[11] = L({
		setup = function(K) stage(K, {pos = P({Mom = {-126, -8}, Sam = {-80, -8}}), walk = NAMED, speed = 12, faces = {Sam = "determined"}}) end,
		run = function(K, S_)
			fx(S_, S_.ev("alone11") - 0.2, function() K.beltOff("Sam"); K.anim("Sam", "idle", 0.1) end)
		end, beats = CAM[11]}, NIGHT),
	[12] = L({
		setup = function(K) stage(K, {pos = P({Mom = {-126, -8}, Sam = {-80, -8}, Juno = {-104, -4}}), walk = {"Mom", "Juno", "Leo", "Grandpa", "Mayor"}, speed = 12, faces = {Sam = "scream", Juno = "pleading"}}) end,
		run = function(K, S_) fx(S_, 0.05, function() K.slide("Sam", W(-123.4, R, -8), S_.dur - 0.3, "fp_startle") end) end, beats = CAM[12]}, NIGHT),
	[13] = L({
		setup = function(K) stage(K, {pos = P({Mom = {-126, -8}, Sam = {-123.4, -8}, Juno = {-104, -4}}), walk = {"Mom", "Juno", "Leo", "Grandpa", "Mayor"}, speed = 12, faces = {Sam = "scared", Mom = "scared"}}) end,
		run = function(K, S_) fx(S_, 0.05, function() K.beltWalk("Sam", 0) end) end, beats = CAM[13]}, NIGHT),
	[14] = L({
		setup = function(K) stage(K, {pos = P({Mom = {-126, -8}, Sam = {-123.4, -8}, Juno = {-104, -4}}), walk = NAMED, speed = 12, faces = {Juno = "shocked", Sam = "pleading", Mom = "scared"}}) end,
		run = function(K, S_)
			cue(K, S_, "Sam", S_.ev("planted14") - 1.2, "point", "pleading")
			fx(S_, S_.ev("planted14"), function() K.beltOff("Juno"); K.anim("Juno", "idle", 0.2); K.face("Juno", "grimace", 0.1) end)
		end, beats = CAM[14]}, NIGHT),
	[15] = L({
		setup = function(K) stage(K, {pos = P({Mom = {-126, -8}, Sam = {-123.4, -8}}), walk = NAMED, speed = 12, faces = {Leo = "worried", Mayor = "uhoh", Sam = "scared", Mom = "scared"}}) end,
		run = function(K, S_)
			K.beltOff("Juno"); K.anim("Juno", "idle", 0.1)
			spd(K, S_, S_.ev("ten15") - 0.1, 9, 0.5)
			fx(S_, S_.ev("ten15") + 0.2, function() K.beltOff("Leo"); K.anim("Leo", "idle", 0.2); K.face("Leo", "laugh", 0.1) end)
			fx(S_, S_.ev("ten15") + 0.9, function() K.beltOff("Mayor"); K.anim("Mayor", "idle", 0.2); K.face("Mayor", "uhoh", 0.1) end)
			spd(K, S_, S_.ev("three15") - 0.1, 3, 0.6)
			stopWave(K, S_, 0.1, S_.dur - 0.2)
		end, beats = CAM[15]}, NIGHT),
	[16] = L({
		setup = function(K) stage(K, {pos = P({Mom = {-126, -8}, Sam = {-123.4, -8}}), walk = {"Sam", "Mom"}, speed = 3, crowd = true, faces = {Sam = "scared", Mom = "scared"}}) end,
		run = function(K, S_)
			for _, n in ipairs(EXTRAS) do K.beltOff(n); K.anim(n, "idle", 0) end
			spd(K, S_, S_.ev("shoe16") - 0.1, 0, 0.8)
			fx(S_, S_.ev("shoe16"), function() local m = K.actor("Sam"); local lf = m:FindFirstChild("LeftFoot"); if lf then lf.Color = m.Head.Color end end)
		end, beats = CAM[16]}, NIGHT),
	[17] = L({
		setup = function(K) stage(K, {pos = P({Mom = {-126, -8}, Sam = {-123.4, -8}}), speed = 0, bare = true, faces = {Sam = "neutral", Mom = "neutral", Leo = "uhoh", Juno = "uhoh"}}) end,
		run = function(K, S_) end, beats = CAM[17]}, NIGHT),
	[18] = L({
		setup = function(K) stage(K, {pos = P({Mom = {-126, -8}, Sam = {-123.4, -8}}), speed = 0, bare = true, faces = {Sam = "neutral", Mom = "scared"}}) end,
		run = function(K, S_)
			cue(K, S_, "Sam", S_.ev("moved18") - 0.8, "point", "neutral")
			cue(K, S_, "Mom", S_.ev("moved18") + 0.2, "laugh", "relief")
		end, beats = CAM[18]}, NIGHT),
	[19] = L({
		setup = function(K) stage(K, {pos = P({Mom = {-126, -8}, Sam = {-123.4, -8}}), speed = 0, bare = true, faces = {Sam = "uhoh", Mom = "relief"}}) end,
		run = function(K, S_) fx(S_, S_.ev("dead19") - 0.6, function() KW.reveal(true) end) end, beats = CAM[19]}, NIGHT),
	[20] = L({
		setup = function(K) stage(K, {pos = P({Mom = {-126, -8}, Sam = {-123.4, -8}}), speed = 0, bare = true, reveal = true, faces = {Grandpa = "laugh", Sam = "relief"}}) end,
		run = function(K, S_)
			cue(K, S_, "Grandpa", S_.ev("laughed20") - 0.2, "laugh", "laugh")
			sitDown(K, S_, "Grandpa", S_.ev("laughed20") + 0.9, -94, -4, "laugh")
			for i, n in ipairs(EXTRAS) do local m = K.actor(n); local p = m and m:GetPivot().Position; if p then sitDown(K, S_, n, S_.ev("laughed20") + 1.3 + i * 0.05, p.X, p.Z + 1300, "laugh") end end
		end, beats = CAM[20]}, NIGHT),
	[21] = L({
		setup = function(K)
			stage(K, {pos = {Leo = {-40, -8}, Juno = {-46, -2}}, speed = 0, reveal = true, crowd = true, x0 = -90, faces = {Leo = "tender", Juno = "tender"}})
			for _, n in ipairs(EXTRAS) do K.beltOff(n) end
			for i, n in ipairs(EXTRAS) do local a = i / 38 * math.pi * 2; local r = 11 + (i % 2) * 7; K.sit(n, W(-40 + math.cos(a) * r, R, math.sin(a) * r * 0.6), W(-40, R, 0)); K.face(n, "glee", 0) end
			K.sit("Leo", W(-40, R, -8), W(-30, R, -8)); K.sit("Juno", W(-46, R, -2), W(-36, R, -2))
		end, run = function(K, S_) end, beats = CAM[21]}, NOON),
	[22] = L({
		setup = function(K)
			stage(K, {pos = {Sam = {-123.4, -8}, Mom = {-126, -8}}, speed = 0, crowd = false, bare = true, reveal = true, faces = {Sam = "tender", Mom = "tender"}})
			K.sit("Mom", W(-126, R, -8), W(-122, R, -8))
		end, run = function(K, S_) cue(K, S_, "Mom", S_.ev("stay22") - 0.4, nil, "tender") end, beats = CAM[22]}, NOON),
}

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
