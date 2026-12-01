-- "Every Promise Shrinks You" (27 lines). Sets: Street (MN, Birch Street) + SP (roblox/src/SP.lua). Plan: projects/small-promises/PLAN.md.
-- Camera side is -z. Street coords are MN local (x, z); world y = y. Pipe + lawn coords: SP.P(x, y, z).
-- Looks: sp_dusk (1-4), sp_storm (5-13), sp_pipe (14-17), sp_pond (18-22), sp_morning (23-27).
local V3 = Vector3.new
local RS = game:GetService("ReplicatedStorage")
local SP = require(RS:WaitForChild("SP"))
local MN = require(RS:WaitForChild("MN"))
local P, IN, PY = SP.P, SP.IN, SP.PORCHY
local FLOOR = 0.9

local function R(x, y, z) return V3(x, y, -250 + z) end                 -- street local -> world
local function F(x, z) return R(x, FLOOR, z) end                         -- feet on the street
local function D(x, z) return R(x, PY, z) end                            -- feet on Sam's porch deck

local function sunOff()
	local L = game:GetService("Lighting")
	local sky = L:FindFirstChildOfClass("Sky"); if sky then sky.CelestialBodiesShown = false end
	local sr = L:FindFirstChildOfClass("SunRaysEffect"); if sr then sr.Intensity = 0 end
	local at = L:FindFirstChildOfClass("Atmosphere"); if at then at.Glare = 0 end
end
local function hideNames()
	for _, m in ipairs(workspace.Cast:GetChildren()) do local h = m:FindFirstChildOfClass("Humanoid"); if h then h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end end
end
local function trucksAway()
	local st = workspace.Set:FindFirstChild("Street"); if not st then return end
	for _, n in ipairs({"Truck1", "Truck2"}) do local t = st:FindFirstChild(n); if t then t.Parent = game:GetService("ServerStorage") end end
end

-- a spot = {position, look-at}; default faces the camera (-z)
local function at(pos, dx, dz) return {pos, pos + V3((dx or 0) * 20, 0, (dz or (dx and 0 or -1)) * 20)} end

local function marks(o)
	local m = o.marks or {}
	SP.mark("Pip", m.Pip or 40); SP.mark("Sam", m.Sam or 50); SP.mark("Mom", m.Mom or 65); SP.mark("MomOld", 65)
	local old = workspace.Set.SP:FindFirstChild("Mark_MomOld"); if old then old.Transparency = o.momold and 0.55 or 1 end
end
local function tweenMark(S_, t, who, a, b, dur)
	S_.at(math.max(0, t), function()
		task.spawn(function()
			local t0 = os.clock()
			while true do
				local u = math.min(1, (os.clock() - t0) / dur)
				SP.mark(who, a + (b - a) * u)
				if u >= 1 then break end
				task.wait()
			end
		end)
	end)
end

-- o.at = actors on stage; o.keep = actors that stay as they are; o.scale = {name = s} (set instantly after placing)
local function stage(K, o)
	sunOff(); hideNames(); trucksAway()
	local names = {}
	for n in pairs(o.at or {}) do names[#names + 1] = n end
	for _, n in ipairs(o.keep or {}) do names[#names + 1] = n end
	K.only(table.unpack(names))
	SP.crowd(o.crowd == true)
	marks(o)
	for n, p in pairs(o.at or {}) do K.place(n, p[1], p[2]); K.noFidget(n); K.anim(n, "idle", 0) end
	for n, s in pairs(o.scale or {}) do K.shrink(n, s, 0) end
	for _, n in ipairs(o.float or {}) do local m = K.actor(n); if m then m:SetAttribute("Float", true); m.HumanoidRootPart.Anchored = true end end
	for n, f in pairs(o.faces or {}) do K.face(n, f, 0) end
	for n, p in pairs(o.poses or {}) do K.pose(n, p, 0) end
end
local function cue(K, S_, who, t, anim, face, pose)
	S_.at(math.max(0, t), function()
		if anim then K.anim(who, anim, 0.15) end
		if face then K.face(who, face, 0.2) end
		if pose then K.pose(who, pose ~= "none" and pose or nil, 0.25) end
	end)
end
local function clip(K, S_, who, t, which, o) S_.at(math.max(0, t), function() K.clip(who, which, o) end) end
local function walk(K, S_, t, who, pos, speed) S_.at(math.max(0, t), function() task.spawn(K.walk, who, pos, speed or 7) end) end
local function fx(S_, t, f) S_.at(math.max(0, t), f) end
local function shrink(K, S_, t, who, s, secs) S_.at(math.max(0, t), function() K.shrink(who, s, secs) end) end

local function X(t, extra) for k, v in pairs(extra or {}) do t[k] = v end return t end
local function med(a, yaw, e) return X({frame = "medium", actor = a, angle = yaw or 0}, e) end
local function full(a, yaw, e) return X({frame = "full", actor = a, angle = yaw or 0}, e) end
local function close(a, yaw, e) return X({frame = "close", actor = a, angle = yaw or 0}, e) end
local function react(a, yaw, e) return X({frame = "close", actor = a, angle = yaw or 0, react = true}, e) end
local function two(a, b, e) return X({frame = "medium", actors = {a, b}, side = V3(0, 0, -1)}, e) end
-- hand-placed camera: from -> look, one or two keys (world coords)
local function keys(a, la, fov, b, lb) return {{0, a, la, fov}, {1, b or a, lb or la, fov}} end
local function L(t, e) for k, v in pairs(e or {}) do t[k] = v end return t end
local DUSK, STORM, PIPE, POND, MORN = {look = "sp_dusk"}, {look = "sp_storm"}, {look = "sp_pipe"}, {look = "sp_pond"}, {look = "sp_morning"}
local LOW, HIGH = {height = "low"}, {height = "high"}

--<TIMING>
local CUE = {
}
local TALK = {
	[2] = {{"Mom", 2.60, 0.52, "sp2_1"}},
	[6] = {{"Pip", 2.10, 0.44, "sp6_1"}},
	[10] = {{"Sam", 0.09, 1.25, "sp10_1"}},
	[12] = {{"Mom", 0.08, 0.46, "sp12_1"}, {"Mom", 1.16, 2.16, "sp12_2"}},
	[14] = {{"Sam", 0.15, 0.25, "sp14_1"}},
	[15] = {{"Pip", 0.08, 0.61, "sp15_1"}, {"Sam", 1.28, 0.60, "sp15_2"}},
	[17] = {{"Pip", 2.81, 1.07, "sp17_1"}},
	[20] = {{"Sam", 1.14, 0.36, "sp20_1"}},
	[25] = {{"Mom", 1.54, 1.30, "sp25_1"}},
}
--</TIMING>

local T = require(RS:WaitForChild("Timeline"))
local function beat(l, k) for _, b in ipairs(T.beats) do if b.line == l and b.k == k then return b end end end
local function bt(l, k) local b = beat(l, k); return b and (b.start - T.shots[l].start) or 0 end   -- seconds into the line where beat k starts

-- cap ride: the bottle cap + riders move together along x (anchored, moved by code)
local function ride(K, S_, t0, dur, x0, x1, riders)
	fx(S_, t0, function()
		local cap = workspace.Set.SP:FindFirstChild("BottleCap")
		local offs = {}
		for _, n in ipairs(riders) do
			local m = K.actor(n); local r = m.HumanoidRootPart; r.Anchored = true; m:SetAttribute("Float", true)
			offs[n] = r.Position - cap.Position
		end
		task.spawn(function()
			local c0 = cap.CFrame; local t = os.clock()
			while true do
				local u = math.min(1, (os.clock() - t) / dur)
				local e = u * u * (3 - 2 * u)
				local dx = (x1 - x0) * e
				cap.CFrame = c0 + V3(dx, 0, 0)
				for _, n in ipairs(riders) do
					local m = K.actor(n); local r = m.HumanoidRootPart
					m:PivotTo(m:GetPivot() + (cap.Position + offs[n] - r.Position))
				end
				if u >= 1 then break end
				task.wait()
			end
		end)
	end)
end

local G = {   -- hand-placed inserts
	pipP    = keys(R(23.2, PY + 1.2, 24.8), R(24.2, PY + 0.6, 28.6), 42),            -- tiny Pip on the porch, medium
	pipC    = keys(R(23.6, PY + 0.9, 26.4), R(24.2, PY + 0.7, 28.6), 36),            -- tiny Pip, close
	pipH    = keys(R(22.4, PY + 2.6, 25.0), R(24.3, PY + 0.5, 28.6), 42),            -- tiny Pip from above
	pipS    = keys(R(16.5, FLOOR + 1.2, 6.8), R(19, FLOOR + 0.5, 12), 46),           -- tiny Pip walking in the street
	samC    = keys(R(21.2, FLOOR + 0.9, 7.6), R(22, FLOOR + 0.35, 10.4), 38),        -- tiny Sam, close
	chart1  = keys(R(27.2, 6.2, 16.5), R(27.2, 6.0, 29.2), 52),
	chart2  = keys(R(27.2, 4.4, 21.5), R(27.2, 4.2, 29.2), 40),
	chartLo = keys(R(27.2, 3.8, 21.5), R(27.2, 4.0, 29.2), 40),
	grate   = keys(R(22, 4.2, 8.2), R(22, 0.9, 14), 38),
	grate2  = keys(R(19, 3.8, 9.5), R(22, 0.9, 14), 44),
	mat     = keys(R(22, 3.4, 23.5), R(22, PY, 29.4), 42),
	ring    = keys(R(22, 11, -2), R(22, 2.2, 16), 52),
	pipeW   = keys(P(-26, 6, -8), P(-12, 2.5, 0), 55),
	mouth   = keys(P(24, 4.0, -22), P(36, 2.8, 0), 52, P(30, 5.0, -19), P(42, 2.4, 0)),
	pipPip  = keys(P(-26, 6, -8.5), P(-12, 5.6, 2.2), 62),
	pipTwo15 = keys(P(-24, 5, -8.5), P(-12.8, 5.5, 0), 54),
	pipTwo17 = keys(P(0, 5, -8.5), P(11.5, 5.5, 0.3), 52),
	pipPip17 = keys(P(-1, 6, -8.5), P(13, 5.6, 1.4), 62),
	pipSam17 = keys(P(3, 4, -8.5), P(10, 4.2, -1.4), 44),
	cap14   = keys(P(-30, 6, -8.5), P(-14, 4.5, 0), 58),
}

local CAM = {
	[1]  = {G.chart1, G.pipP, G.chart2},
	[2]  = {two("Sam", "Mom", {height = "low"})},
	[3]  = {G.pipP, G.chart2, G.pipC},
	[4]  = {G.pipH},
	[5]  = {G.pipS},
	[6]  = {keys(R(14, 6.4, 2), R(22, 2.2, 12.5), 50), react("Sam", -20), G.grate2},
	[7]  = {G.ring, med("Sam", -35), G.grate},
	[8]  = {G.grate, G.chart2},
	[9]  = {med("Sam", -40, {pad = 0.8})},
	[10] = {med("Sam", -20, LOW)},
	[11] = {med("Sam", -25, HIGH), G.chartLo, keys(R(22, 5, -2), R(22, 2, 16), 50), G.samC},
	[12] = {keys(R(19, 4.6, 2), R(21, 2.4, 12.5), 50), react("Mom", -15), G.grate2},
	[13] = {G.grate, G.pipeW},
	[14] = {G.cap14, G.pipPip},
	[15] = {G.pipTwo15},
	[16] = {keys(P(-22, 4.5, -8.5), P(-12, 3.2, 0), 46, P(0, 4.5, -8.5), P(12, 3.2, 0))},
	[17] = {G.pipTwo17, G.pipPip17, G.pipSam17},
	[18] = {G.mouth},
	[19] = {keys(P(78, 4.5, -14), P(90, 3.0, -2), 50, P(98, 4.5, -14), P(108, 3.0, -2))},
	[20] = {keys(R(21.5, 3.0, 26.2), R(21.9, PY + 0.7, 29.2), 40)},
	[21] = {full("Sam", -25, {height = "low", pad = 1.2}), react("Sam", -20), G.chartLo, G.mat},
	[22] = {G.ring, G.pipP, med("Sam", -25)},
	[23] = {G.pipP, G.chart2, G.pipC},
	[24] = {med("Mom", -30)},
	[25] = {react("Mom", -25), two("Mom", "Pip")},
	[26] = {G.chartLo, med("Mom", -20)},
	[27] = {X(keys(R(23.5, 6.4, 20), R(24.2, 4.0, 29.4), 50), {})},
}

local SPEC = {
	SET_KEEP = {"Street", "SP"},
	CLIENT = SP.client,

	---------------------------------------------------------------- dusk, Friday
	[1] = L({beat = "hook",
		setup = function(K) stage(K, {marks = {Pip = 10, Sam = 50, Mom = 65}, at = {Pip = at(D(24.2, 28.6))}, scale = {Pip = 0.2}, faces = {Pip = "neutral"}}) end,
		run = function(K, S_)
			tweenMark(S_, 0.1, "Pip", 40, 10, 1.1)
			cue(K, S_, "Pip", S_.ev("inch1") - 0.3, nil, "shocked")
		end, beats = CAM[1]}, DUSK),
	[2] = L({
		setup = function(K) stage(K, {at = {Sam = at(F(18.2, 24.0), 1, 0.05), Mom = at(F(22.4, 24.0), -1, -0.05)}, scale = {Pip = 0.8}, faces = {Sam = "neutral", Mom = "neutral"}}) end,
		run = function(K, S_)
			cue(K, S_, "Sam", 0.3, nil, nil, "reach")
			cue(K, S_, "Mom", S_.ev("see2") - 0.4, nil, "stare", "pockets")
			walk(K, S_, S_.ev("see2") + 0.4, "Sam", F(8, 18), 7)
		end, beats = CAM[2]}, DUSK),
	[3] = L({
		setup = function(K) stage(K, {marks = {Pip = 40}, at = {Pip = at(D(24.2, 28.6)), Mom = at(D(20.4, 30.6), 1, -0.5)}, scale = {Pip = 0.8}, faces = {Pip = "glee", Mom = "neutral"}}) end,
		run = function(K, S_)
			cue(K, S_, "Pip", 0.1, nil, nil, "reach")
			shrink(K, S_, 0.15, "Pip", 0.2, 1.6)
			tweenMark(S_, 0.15, "Pip", 40, 10, 1.6)
			cue(K, S_, "Pip", S_.ev("ten4") or 1.8, nil, "shocked")
		end, beats = CAM[3]}, DUSK),
	[4] = L({
		setup = function(K) stage(K, {marks = {Pip = 10, Sam = 50, Mom = 65}, at = {Pip = at(D(24.4, 28.6))}, scale = {Pip = 0.2}, faces = {Pip = "uhoh"}}) end,
		beats = CAM[4]}, DUSK),
	---------------------------------------------------------------- the storm
	[5] = L({
		setup = function(K) stage(K, {at = {Pip = at(F(17.5, 10.8), 1, 0.4), Sam = at(F(12, 9), 1, 0.2)}, scale = {Pip = 0.2}, faces = {Pip = "worried", Sam = "worried"}}) end,
		run = function(K, S_) walk(K, S_, 0.1, "Pip", F(20.6, 12.9), 3.5) end, beats = CAM[5]}, STORM),
	[6] = L({
		setup = function(K) stage(K, {at = {Pip = at(F(20.4, 12.8), 1, 0.4), Sam = at(F(15, 10.5), 1, 0.3)}, scale = {Pip = 0.2}, faces = {Pip = "scared", Sam = "scared"}}) end,
		run = function(K, S_)
			walk(K, S_, 0.1, "Pip", F(22, 14), 6)
			fx(S_, S_.ev("slid6") - 0.1, function() K.offstage("Pip") end)
			walk(K, S_, S_.ev("slid6") - 0.2, "Sam", F(20.8, 12.6), 13)
			cue(K, S_, "Sam", S_.ev("slid6") + 0.2, nil, "scared", "reach")
		end, beats = CAM[6]}, STORM),
	[7] = L({
		setup = function(K) stage(K, {crowd = true, at = {Sam = at(F(20.6, 11.8), 1, 0.4)}, faces = {Sam = "worried"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", 0.3, nil, "scared", "headdown") end, beats = CAM[7]}, STORM),
	[8] = L({
		setup = function(K) stage(K, {crowd = true, at = {Sam = at(F(20.6, 11.8), 1, 0.4)}, faces = {Sam = "worried"}}) end,
		run = function(K, S_)
			cue(K, S_, "Sam", 0.1, nil, nil, "reach")
			cue(K, S_, "Sam", S_.ev("lose8") - 0.4, nil, "stare", "none")
		end, beats = CAM[8]}, STORM),
	[9] = L({
		setup = function(K) stage(K, {crowd = true, at = {Sam = at(F(22, 10.8), -1, 0.9)}, faces = {Sam = "stare"}}) end,
		run = function(K, S_)
			fx(S_, 0.5, function() K.turn("Sam", F(30, 14)) end)
			fx(S_, 1.5, function() K.turn("Sam", F(22, 22)) end)
			fx(S_, 2.3, function() K.turn("Sam", F(12, 16)) end)
		end, beats = CAM[9]}, STORM),
	[10] = L({
		setup = function(K) stage(K, {crowd = true, at = {Sam = at(F(22, 10.4), 0, 1)}, faces = {Sam = "stare"}}) end,
		run = function(K, S_)
			cue(K, S_, "Sam", S_.ev("promise10") - 0.4, nil, "worried", "reach")
		end, beats = CAM[10]}, STORM),
	[11] = L({
		setup = function(K) stage(K, {crowd = true, marks = {Sam = 50}, at = {Sam = at(F(22, 10.4), 0, 1)}, faces = {Sam = "worried"}}) end,
		run = function(K, S_)
			shrink(K, S_, S_.ev("shrank11") - 0.15, "Sam", 0.12, 0.7)
			tweenMark(S_, S_.ev("shrank11") - 0.15, "Sam", 50, 6, 0.7)
			cue(K, S_, "Sam", S_.ev("shrank11") + 0.9, nil, "stare", "none")
		end, beats = CAM[11]}, STORM),
	[12] = L({
		setup = function(K) stage(K, {crowd = true, marks = {Sam = 6}, at = {Sam = at(F(21.6, 11.8), -1, 1), Mom = at(D(22, 30.2), 0, -1)}, scale = {Sam = 0.12}, faces = {Sam = "scared", Mom = "scared"}}) end,
		run = function(K, S_)
			walk(K, S_, 0.05, "Mom", F(19.4, 10.8), 13)
			cue(K, S_, "Mom", 1.3, nil, "scared", "reach")
			walk(K, S_, 1.9, "Sam", F(22, 14.4), 3)
		end, beats = CAM[12]}, STORM),
	[13] = L({
		setup = function(K) stage(K, {crowd = true, marks = {Sam = 6}, at = {Sam = at(F(22, 11.6), 0, 1)}, scale = {Sam = 0.12}, faces = {Sam = "worried"}}) end,
		run = function(K, S_)
			walk(K, S_, 0.1, "Sam", F(22, 14), 3.5)
			fx(S_, bt(13, 2) - 0.05, function()
				K.place("Sam", P(-26, 0, -4), P(-12, 0, -4)); K.noFidget("Sam"); K.shrink("Sam", 1, 0); K.face("Sam", "scared", 0)
			end)
		end, beats = CAM[13]}, STORM),
	---------------------------------------------------------------- the pipe
	[14] = L({
		setup = function(K)
			stage(K, {at = {Sam = at(P(-22, 0, -4), 1, 0), Pip = at(P(-12, 1.55, 2.2), -1, -0.2)}, scale = {Sam = 1, Pip = 1.67}, faces = {Sam = "shocked", Pip = "cry"}})
		end,
		run = function(K, S_)
			cue(K, S_, "Sam", S_.ev("clinging14") - 0.3, nil, nil, "reach")
			clip(K, S_, "Pip", 0.2, "fp_help", {loop = true})
		end, beats = CAM[14]}, PIPE),
	[15] = L({
		setup = function(K)
			stage(K, {at = {Sam = at(P(-14.6, 1.55, -1.4), 1, 0.4), Pip = at(P(-11, 1.55, 1.4), -1, -0.4)}, scale = {Sam = 1, Pip = 1.67}, faces = {Sam = "worried", Pip = "cry"}})
		end,
		run = function(K, S_)
			clip(K, S_, "Pip", 0.15, "fp_hug", {})
			cue(K, S_, "Sam", S_.ev("came15") + 0.3, nil, "glee")
		end, beats = CAM[15]}, PIPE),
	[16] = L({
		setup = function(K)
			stage(K, {at = {Sam = at(P(-14, 1.55, -1.4), 1, 0), Pip = at(P(-11, 1.55, 1.4), 1, 0)}, scale = {Sam = 1, Pip = 1.67}, float = {"Sam", "Pip"}, faces = {Sam = "worried", Pip = "scared"}})
		end,
		run = function(K, S_) ride(K, S_, 0.4, 3.2, -12, 12, {"Sam", "Pip"}) end, beats = CAM[16]}, PIPE),
	[17] = L({
		setup = function(K)
			stage(K, {at = {Sam = at(P(10, 1.55, -1.4), 1, 0), Pip = at(P(13, 1.55, 1.4), 1, 0)}, scale = {Sam = 1, Pip = 1.67}, float = {"Sam", "Pip"}, faces = {Sam = "worried", Pip = "cry"}})
			local cap = workspace.Set.SP.BottleCap; cap.CFrame = CFrame.new(P(12, 0.95, 0)) * CFrame.Angles(0, 0, math.rad(90))
		end,
		run = function(K, S_)
			cue(K, S_, "Pip", S_.ev("counted17"), nil, nil, "reach")
			cue(K, S_, "Sam", S_.ev("counted17") + 1.2, nil, "glee", "reach")
		end, beats = CAM[17]}, PIPE),
	---------------------------------------------------------------- the pond, then home
	[18] = L({
		setup = function(K)
			stage(K, {at = {Sam = at(P(14, 1.55, -1.4), 1, 0), Pip = at(P(17, 1.55, 1.4), 1, 0)}, scale = {Sam = 1, Pip = 1.67}, float = {"Sam", "Pip"}, faces = {Sam = "glee", Pip = "glee"}})
			local cap = workspace.Set.SP.BottleCap; cap.CFrame = CFrame.new(P(16, 0.95, 0)) * CFrame.Angles(0, 0, math.rad(90))
		end,
		run = function(K, S_) ride(K, S_, 0.05, 1.7, 16, 50, {"Sam", "Pip"}) end, beats = CAM[18]}, POND),
	[19] = L({
		setup = function(K) stage(K, {at = {Sam = at(P(82, 0, -2), 1, 0), Pip = at(P(85.4, 0, -2), 1, 0)}, scale = {Sam = 1, Pip = 1.67}, faces = {Sam = "worried", Pip = "worried"}}) end,
		run = function(K, S_)
			walk(K, S_, 0.1, "Sam", P(112, 0, -2), 6)
			walk(K, S_, 0.1, "Pip", P(115.4, 0, -2), 6)
		end, beats = CAM[19]}, POND),
	[20] = L({
		setup = function(K) stage(K, {marks = {Sam = 6, Pip = 10}, at = {Sam = at(D(19.6, 28.7), 1, 0.3), Pip = at(D(20.6, 28.7), 1, 0.3)}, scale = {Sam = 0.12, Pip = 0.2}, faces = {Sam = "worried", Pip = "worried"}}) end,
		run = function(K, S_)
			walk(K, S_, 0.1, "Sam", D(21.5, 29.4), 2.5)
			walk(K, S_, 0.1, "Pip", D(22.5, 29.4), 2.5)
			cue(K, S_, "Sam", S_.ev("home20") - 0.1, nil, "glee")
		end, beats = CAM[20]}, POND),
	[21] = L({
		setup = function(K) stage(K, {crowd = true, marks = {Sam = 6, Pip = 10}, at = {Sam = at(D(21.4, 29.2)), Pip = at(D(23.4, 29.0))}, scale = {Sam = 0.12, Pip = 0.2}, faces = {Sam = "glee", Pip = "worried"}}) end,
		run = function(K, S_)
			shrink(K, S_, S_.ev("kept21") - 0.05, "Sam", 1, 0.5)
			tweenMark(S_, S_.ev("kept21") - 0.05, "Sam", 6, 50, 0.5)
			fx(S_, S_.ev("burst21"), function()   -- the boots fly off
				local r = K.actor("Sam").HumanoidRootPart
				for i = 1, 2 do
					local b = Instance.new("Part"); b.Size = V3(0.9, 0.7, 1.4); b.Color = Color3.fromRGB(200, 40, 40); b.Name = "Boot"
					b.CFrame = r.CFrame * CFrame.new(i == 1 and -0.7 or 0.7, -2.6, 0); b.CanCollide = false; b.Parent = workspace.FX
					b.AssemblyLinearVelocity = V3(i == 1 and -9 or 9, 14, -6); b.AssemblyAngularVelocity = V3(6, 4, 5)
					game:GetService("Debris"):AddItem(b, 2.5)
				end
				K.face("Sam", "shocked", 0.1)
			end)
		end, beats = CAM[21]}, POND),
	[22] = L({
		setup = function(K) stage(K, {crowd = true, marks = {Sam = 50, Pip = 10}, at = {Sam = at(D(21.4, 28.8)), Pip = at(D(24.2, 28.8))}, scale = {Sam = 1, Pip = 0.2}, faces = {Sam = "glee", Pip = "stare"}}) end,
		run = function(K, S_) cue(K, S_, "Pip", S_.ev("owed22") - 0.2, nil, "worried", "reach") end, beats = CAM[22]}, POND),
	---------------------------------------------------------------- next morning
	[23] = L({
		setup = function(K) stage(K, {marks = {Pip = 10, Sam = 50}, at = {Pip = at(D(24.2, 28.7))}, scale = {Pip = 0.2}, faces = {Pip = "neutral"}}) end,
		run = function(K, S_)
			shrink(K, S_, S_.ev("grew23") - 0.2, "Pip", 0.24, 1.0)
			tweenMark(S_, S_.ev("grew23") - 0.2, "Pip", 10, 12, 1.0)
			cue(K, S_, "Pip", S_.ev("grew23"), nil, "glee")
		end, beats = CAM[23]}, MORN),
	[24] = L({
		setup = function(K) stage(K, {marks = {Pip = 12}, at = {Mom = at(D(23.4, 29.0)), Pip = at(D(20.6, 28.7), 1, 0)}, scale = {Pip = 0.24}, faces = {Mom = "worried", Pip = "neutral"}}) end,
		run = function(K, S_) cue(K, S_, "Mom", 0.2, nil, nil, "clutch") end, beats = CAM[24]}, MORN),
	[25] = L({
		setup = function(K) stage(K, {marks = {Pip = 12}, at = {Mom = at(D(23.4, 28.9), -1, 0.1), Pip = at(D(20.6, 28.7), 1, 0)}, scale = {Pip = 0.24}, faces = {Mom = "worried", Pip = "neutral"}}) end,
		run = function(K, S_)
			walk(K, S_, 0.1, "Mom", D(22.2, 28.8), 3)
			cue(K, S_, "Mom", S_.ev("promise25") - 0.3, nil, "glee", "reach")
		end, beats = CAM[25]}, MORN),
	[26] = L({
		setup = function(K) stage(K, {marks = {Pip = 12, Mom = 65}, momold = true, at = {Mom = at(D(22.2, 28.8), -1, 0.1), Pip = at(D(20.6, 28.7), 1, 0)}, scale = {Pip = 0.24}, faces = {Mom = "glee", Pip = "glee"}}) end,
		run = function(K, S_) tweenMark(S_, S_.ev("inch26") - 0.1, "Mom", 65, 63.5, 0.5) end, beats = CAM[26]}, MORN),
	[27] = L({beat = "ending",
		setup = function(K) stage(K, {marks = {Pip = 12, Mom = 63.5}, momold = true, at = {Sam = at(D(19.9, 29.6)), Mom = at(D(21.6, 28.8)), Pip = at(D(24.2, 28.8))}, scale = {Pip = 0.24}, faces = {Sam = "glee", Mom = "glee", Pip = "glee"}}) end,
		beats = CAM[27]}, MORN),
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
