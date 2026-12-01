-- "The Carousel" (40 lines, ~2:00). Set CR (night fairground). Looks: dusk lines 1-5, night 6-36, morning 37-40 (one look per story time).
-- Coordinates are set-local (CR.W). The camera side is -z, so screen-right is -x. Calm camera (SPEC.CALM): holds, follows and slow orbits.
local V3 = Vector3.new
local RS = game:GetService("ReplicatedStorage")
local CR = require(RS:WaitForChild("CR"))
local W = CR.W
local GY = 0.9   -- ground under actors outside the ride

local function G(x, z) return W(x, GY, z) end
local function front(x, z) return W(x, GY, z - 20) end   -- face the camera side
local function spot(x, z, lx, lz) return {G(x, z), lx and G(lx, lz) or front(x, z)} end

local function sunOff()
	local L = game:GetService("Lighting")
	local sky = L:FindFirstChildOfClass("Sky"); if sky then sky.CelestialBodiesShown = false end
	local sr = L:FindFirstChildOfClass("SunRaysEffect"); if sr then sr.Intensity = 0 end
	local at = L:FindFirstChildOfClass("Atmosphere"); if at then at.Glare = 0 end
end
local function hideNames()
	for _, m in ipairs(workspace.Cast:GetChildren()) do local h = m:FindFirstChildOfClass("Humanoid"); if h then h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end end
end
local function role(n) return workspace.Set.CR:GetAttribute(n) end

-- o.at = {Name = spot} standing, o.ride = {Name = {role, back}}, o.cr = CR.reset options, o.faces, o.wood = {Sam = level}, o.keep = FX names to keep
local function stage(K, o)
	sunOff(); hideNames()
	for _, c in ipairs(workspace.FX:GetChildren()) do if not (o.keep and table.find(o.keep, c.Name)) then c:Destroy() end end
	CR.reset(o.cr)
	local names = {}
	for _, key in ipairs({"at", "ride", "deck"}) do for n in pairs(o[key] or {}) do names[#names + 1] = n end end
	K.only(table.unpack(names))
	for _, n in ipairs({"Sam"}) do CR.wood(K, n, o.wood or 0) end
	for n, p in pairs(o.at or {}) do K.place(n, p[1], p[2]); K.noFidget(n); K.anim(n, "idle", 0) end   -- no random emotes: they turned faces out of close-ups
	for n, p in pairs(o.deck or {}) do K.place(n, p[1], p[2]) end
	for n, p in pairs(o.ride or {}) do CR.ride(K, n, role(p[1]), p[2]) end
	if o.ride then CR.vis(CR.horse(role("Sam") + 1), false) end   -- the inward neighbour would stand in the lens
	for n, f in pairs(o.faces or {}) do K.face(n, f, 0) end
end
local function cue(K, S_, who, t, anim, face, pose)
	S_.at(math.max(0, t), function()
		if not K.actor(who) then return end
		if anim then K.anim(who, anim, 0.15) end
		if face then K.face(who, face, 0.2) end
		if pose then K.pose(who, pose ~= "none" and pose or nil, 0.3) end
	end)
end
local function lean(K, who, by, dur)   -- slide a seated (anchored) actor sideways: the stretch out of the saddle
	local m = K.actor(who); local from = m:GetPivot(); local t0 = os.clock()
	if (dur or 0) <= 0 then m:PivotTo(from + by) return end
	task.spawn(function()
		while true do local u = math.clamp((os.clock() - t0) / dur, 0, 1); m:PivotTo(from + by * u * u * (3 - 2 * u)); if u >= 1 then break end task.wait() end
	end)
end
local function walk(K, S_, t, who, to, speed) S_.at(t, function() task.spawn(K.walk, who, to, speed or 7) end) end
local function balloonIn(K, who)   -- a red balloon on a string in the actor's hand
	local m = K.actor(who); local h = m.LeftHand
	local b = CR.balloon(h.Position, "Balloon", 2.2)   -- floats clear above the head on a long string
	for _, p in ipairs(b:GetDescendants()) do if p:IsA("BasePart") then p.Anchored = false; p.CanCollide = false; p.Massless = true; local w = Instance.new("WeldConstraint"); w.Part0 = h; w.Part1 = p; w.Parent = p end end
	return b
end

-- camera helpers
local function X(t, extra) for k, v in pairs(extra or {}) do t[k] = v end return t end
local function close(a, e) return X({frame = "close", actor = a}, e) end
local function med(a, e) return X({frame = "medium", actor = a}, e) end
local function full(a, e) return X({frame = "full", actor = a}, e) end
local function ext(a, e) return X({frame = "extreme", actor = a}, e) end
local function two(a, b, e) return X({frame = "medium", actors = {a, b}}, e) end
local function ins(focus, from, e) return X({frame = "insert", focus = focus, from = from}, e) end
local function track(a, e) return X({frame = "full", actor = a, move = "track"}, e) end
-- keyframe camera in set-local coordinates (position, look, fov) -> (position, look, fov)
local function key(x0, y0, z0, lx0, ly0, lz0, f0, x1, y1, z1, lx1, ly1, lz1, f1)
	return {{0, W(x0, y0, z0), W(lx0, ly0, lz0), f0}, {1, W(x1 or x0, y1 or y0, z1 or z0), W(lx1 or lx0, ly1 or ly0, lz1 or lz0), f1 or f0}}
end
local FRONT = V3(0.1, 0.06, -1)
local function L(t, e) for k, v in pairs(e or {}) do t[k] = v end return t end
local DUSK, NIGHT, MORN = {look = "fair_dusk"}, {look = "fair_night"}, {look = "fair_morning"}

-- CUE / TALK: seconds after each line starts, measured from the voice (quotes.py rewrites the block between the markers)
--<TIMING>
local CUE = {
	[1] = {["only"] = 2.43},
	[2] = {["stopped"] = 1.75},
	[3] = {["why"] = 1.33},
	[5] = {["we"] = 2.77},
	[6] = {["frowned"] = 1.46, ["who"] = 2.75},
	[7] = {["give"] = 2.09},
	[8] = {["midnight"] = 2.38, ["you"] = 3.14},
	[9] = {["color"] = 1.35},
	[10] = {["backward"] = 1.37},
	[11] = {["wrong"] = 1.37},
	[12] = {["never"] = 1.90},
	[14] = {["stepped"] = 1.09},
	[17] = {["lights"] = 0.81, ["climbed"] = 1.65},
	[18] = {["wood"] = 1.26},
	[19] = {["sneakers"] = 0.60, ["hard"] = 1.52},
	[21] = {["legs"] = 0.48},
	[22] = {["now"] = 1.59},
	[23] = {["hand"] = 1.55},
	[24] = {["jumped"] = 1.71},
	[26] = {["chest"] = 1.36, ["neck"] = 1.89},
	[29] = {["stretched"] = 1.19, ["chipped"] = 2.18},
	[30] = {["stopped"] = 0.49, ["sneezed"] = 1.41},
	[31] = {["balloon"] = 2.01},
	[33] = {["knock"] = 0.14, ["desk"] = 0.78},
	[34] = {["past"] = 1.79},
	[35] = {["took"] = 2.03},
	[36] = {["always"] = 1.19},
	[38] = {["holding"] = 2.10},
	[39] = {["never"] = 1.98},
	[40] = {["carousel"] = 1.16, ["family"] = 2.49},
}
local TALK = {
	[6] = {{"Sam", 0.18, 1.03, "cr6_1"}, {"Mom", 2.30, 0.47, "cr6_2"}},
	[7] = {{"Sam", 2.09, 0.81, "cr7_1"}},
	[8] = {{"Otto", 1.23, 2.10, "cr8_1"}},
	[10] = {{"Otto", 0.08, 0.67, "cr10_1"}, {"Otto", 1.06, 1.75, "cr10_2"}},
	[11] = {{"Otto", 0.04, 2.19, "cr11_1"}},
	[18] = {{"Otto", 0.30, 0.39, "cr18_1"}, {"Otto", 1.09, 1.57, "cr18_2"}},
	[22] = {{"Otto", 0.08, 0.28, "cr22_1"}, {"Otto", 1.32, 1.58, "cr22_2"}},
	[23] = {{"Sam", 0.00, 1.19, "cr23_1"}},
	[24] = {{"Otto", 0.08, 0.50, "cr24_1"}, {"Otto", 1.00, 1.70, "cr24_2"}},
	[36] = {{"Otto", 0.08, 0.62, "cr36_1"}, {"Otto", 0.99, 1.11, "cr36_2"}},
}
--</TIMING>
local function at(line, name, default) return (CUE[line] and CUE[line][name]) or default end

-- fixed spots
local SAM_F, MOM_F = spot(2.6, -41, -1, -46), spot(-3.0, -40.5, 1, -46)
local OTTO_L = spot(18.2, -35.2, 10, -42)      -- behind the lever
local SAM_L = spot(9.6, -39.5, 17, -37)         -- facing Otto
local OTTO_T = spot(14, -40, 8, -48)

-- reusable shots (set-local): horse coordinates measured from the built set
local WIDE_FRONT = key(-3, 12.5, -68, 0, 9, -8, 50, 3, 11.5, -62, 0, 9, -8, 50)
local PASS = key(-1, 10.2, -31.2, 0, 9.0, -21, 64)                      -- fixed inside the rail (behind the ENTER sign): front horses go by
-- Sam in the saddle: hand-placed (the auto camera's ground ray lands on the canopy beams). Head at (-12.8, 10.7, -12.5), facing the camera side.
local SAMC = key(-7.9, 11.3, -15.8, -12.8, 10.4, -12.5, 38, -8.6, 11.2, -15.2, -12.8, 10.4, -12.5, 34)
local SAMX = key(-9.2, 11.0, -15.2, -12.8, 10.7, -12.5, 30, -9.8, 10.9, -14.7, -12.8, 10.7, -12.5, 27)
local SAMM = key(-5.0, 12.4, -18.4, -12.7, 9.2, -12.5, 42, -6.0, 12.0, -17.4, -12.7, 9.3, -12.5, 38)
local SAML = key(-6.4, 8.9, -16.4, -12.8, 10.0, -12.5, 42, -7.2, 9.1, -15.8, -12.8, 10.1, -12.5, 38)
local LEGS = key(-9.4, 9.2, -18.0, -13.1, 7.5, -13.7, 42, -10.1, 8.9, -17.3, -13.2, 7.3, -13.8, 37)   -- his near foot and shin (the horse stands between his two feet)
local LEGS2 = key(-9.4, 9.8, -18.0, -12.9, 7.8, -14.2, 40, -10.0, 9.4, -17.3, -12.9, 7.8, -14.3, 33)   -- the same leg stuck straight out
local RIBBONS = key(2.0, 10.3, -29.0, 8.4, 9.2, -20.4, 40, -11.0, 10.3, -29.6, -5.0, 9.2, -21.0, 42)   -- a pan along the front row, seen from ahead of the horses
local OTTOC = key(12.4, 4.6, -40.6, 18.0, 5.4, -35.3, 40, 13.4, 4.8, -39.8, 18.1, 5.7, -35.3, 34)      -- Otto behind the lever, from just below
local NEWH = key(-26.5, 10.4, -18.6, -16.4, 8.8, -13.4, 38, -24.5, 10.0, -17.6, -16.4, 8.8, -13.4, 34)
local NEWGRIN = key(-21.2, 9.0, -16.2, -17.3, 8.75, -12.9, 26, -20.3, 8.9, -15.5, -17.3, 8.75, -12.9, 22)
local CROWNH = key(-9.4, 10.6, -30, -5.6, 9.6, -21.2, 36, -8.2, 10.4, -28, -5.8, 9.8, -21.0, 31)
local CROWNG = key(-7.4, 8.9, -25.6, -5.5, 8.8, -21.4, 24, -7.0, 8.9, -24.8, -5.5, 8.8, -21.4, 22)

local CAM = {   -- one entry per beat, in beats.json order
	[1] = {key(4.0, 12.8, -25.4, 10.4, 11.7, -19.4, 48, 4.8, 12.6, -24.6, 10.4, 11.5, -19.4, 43),
		key(3.0, 7.0, -35.0, 10.5, 10.5, -19.4, 46, 2.0, 5.6, -38.0, 10.8, 19.0, -18.6, 54)},
	[2] = {WIDE_FRONT, NEWH},
	[3] = {key(-39.0, 15.0, -3.0, -31.0, 3.0, -28.0, 50, -38.6, 13.4, -6.0, -31.0, 3.2, -28.6, 46), key(-39.5, 11.0, -6.0, -31.5, 4.0, -29.0, 44, -38.8, 10.0, -9.0, -31.5, 4.0, -29.5, 40)},
	[4] = {ins("FM_CRSign", FRONT, {dist = 1.35, move = "push_in", move_strength = 0.14})},
	[5] = {key(-0.9, 4.25, -54.6, -1.6, 3.9, -50.4, 30, -1.3, 4.1, -53.4, -1.6, 3.9, -50.4, 26), ins("FM_CRClock", V3(0.25, 0.05, -1), {dist = 1.3}), key(1.0, 8.0, -63, 0.4, 6.0, -40, 46, 0.5, 7.4, -57, 0.4, 5.6, -34, 44)},
	[6] = {key(-1.0, 8.2, -60, 0.0, 6.2, -36, 52, 0.0, 7.6, -55, 0.0, 5.8, -36, 47), med("Mom", {angle = "eye_level"})},
	[7] = {key(-3.0, 6.8, -58, 8.0, 4.6, -39, 46, 2.0, 6.4, -53, 13.5, 4.6, -37, 40)},
	[8] = {med("Otto", {angle = "eye_level"}), close("Otto", {angle = "low"})},
	[9] = {key(14.9, 5.9, -41.3, 9.6, 5.0, -39.5, 32, 14.1, 5.8, -41.1, 9.6, 5.1, -39.5, 28)},
	[10] = {med("Otto", {angle = "three_quarter"})},
	[11] = {OTTOC},
	[12] = {WIDE_FRONT, close("Sam", {angle = "three_quarter"})},
	[13] = {key(-4, 8.5, -58, 13, 4.5, -37, 44, 0, 7.5, -54, 13, 4.5, -37, 40)},
	[14] = {key(0.0, 3.4, -45.0, 13.5, 4.0, -35.0, 48, 1.5, 3.0, -43.5, 13.5, 3.8, -35.0, 44)},
	[15] = {key(8.0, 2.8, -46.4, 15.8, 2.8, -39.8, 44, 4.0, 2.5, -48.0, 10.6, 2.8, -41.4, 40)},
	[16] = {key(-12.6, 9.6, -33.6, -4.5, 8.0, -24.3, 52, -11.2, 9.5, -31.8, -4.5, 8.1, -24.1, 48)},
	[17] = {key(-4, 12.5, -66, 0, 10, -8, 50, -2, 12.0, -60, 0, 10, -8, 46), SAMM},
	[18] = {close("Otto", {angle = "low"}), SAMC},
	[19] = {LEGS},
	[20] = {RIBBONS},
	[21] = {LEGS2},
	[22] = {close("Otto", {angle = "eye_level"}), med("Otto", {angle = "eye_level"})},
	[23] = {SAMC, ins("FM_CRLever", V3(-0.45, 0.3, -1), {dist = 1.35})},
	[24] = {close("Otto", {angle = "eye_level"}), med("Otto", {angle = "three_quarter"})},
	[25] = {CROWNH},
	[26] = {SAML, SAMX},
	[27] = {key(-5.4, 4.2, -50.4, -6.0, 3.95, -46.4, 28, -5.8, 4.05, -49.0, -6.0, 3.95, -46.4, 23)},
	[28] = {PASS, CROWNG},
	[29] = {{{0, W(-5.6, 11.8, -18.0), W(-14.2, 9.4, -13.2), 44}, {0.55, W(-6.6, 11.3, -17.7), W(-14.6, 9.3, -13.1), 41},
		{0.551, W(-21.4, 9.0, -16.4), W(-17.4, 8.6, -13.0), 28}, {1, W(-20.5, 8.9, -15.7), W(-17.4, 8.65, -13.0), 23}}},
	[30] = {NEWH},
	[31] = {med("Juno6", {angle = "eye_level"}), key(-33, 5.0, -42, -26, 11, -24, 46, -33, 4.0, -43, -29.5, 27, -25, 52)},
	[32] = {SAMM},
	[33] = {ins("FM_CRKnock", V3(-0.5, 0.75, -1), {dist = 1.5, move = "push_in", move_strength = 0.12})},
	[34] = {ins("FM_CRClock", V3(-0.25, 0.05, -1), {dist = 1.3}), key(3.0, 6.8, -54.0, 4.2, 4.4, -37.8, 42, 1.5, 6.4, -51.0, 2.4, 4.4, -37.0, 38)},
	[35] = {key(5.0, 11.8, -29.0, -3.2, 10.0, -21.6, 42, 2.6, 11.4, -27.0, -3.0, 10.4, -21.6, 38)},
	[36] = {key(3.4, 11.7, -27.8, -3.0, 10.7, -21.6, 30, 2.4, 11.5, -26.8, -3.0, 10.8, -21.6, 26)},
	[37] = {key(3.0, 15.0, -60, -5.0, 8.4, -18, 48, -7.0, 10.6, -31, -3.6, 7.4, -20.5, 36)},
	[38] = {key(14, 6.5, -52, 24, 4.0, -38, 42, 19, 6.0, -49, 24, 4.2, -38, 38), key(20.6, 6.6, -44.0, 23.9, 3.9, -38.8, 30, 21.8, 6.0, -42.6, 23.8, 3.5, -39.0, 24)},
	[39] = {key(-3.0, 7.6, -64, -7.0, 4.2, -44, 58, -2.0, 6.8, -59, -3.0, 4.2, -40, 48)},
	[40] = {close("Sam", {angle = "eye_level"}), key(-2, 8.5, -54, 0, 8.0, -20, 50, -3, 18, -84, 0, 8, -10, 55)},
}

local SPEC = {
	SET_KEEP = {"CR"},
	CALM = true,
	CLIENT = function() CR.client() end,

	---------------------------------------------------------------- DUSK: the ride, the balloon, the count, the sign
	[1] = L({beat = "hook",
		setup = function(K) stage(K, {ride = {Juno6 = {"Juno"}}, faces = {Juno6 = "glee"}}); balloonIn(K, "Juno6"); CR.spin("world", 20) end,
		run = function(K, S_)
			local only = at(1, "only", 3.0)
			S_.at(only - 0.15, function()
				CR.spin("", 0); K.offstage("Juno6"); local old = workspace.FX:FindFirstChild("Balloon"); if old then old:Destroy() end
				CR.balloon(W(10.6, 9.0, -19.4), "Balloon"); CR.fly("Balloon", W(12.5, 34, -17), S_.dur - only + 1.2)
			end)
		end,
		beats = CAM[1]}, DUSK),
	[2] = L({
		setup = function(K) stage(K, {}); CR.spin("car", 24) end,
		run = function(K, S_) S_.at(at(2, "stopped", 2.0), function() CR.spin("", 0); CR.vis(CR.horse(role("New")), true); CR.vis(CR.horse(role("New")).Decor.Grins, false) end) end,
		beats = CAM[2]}, DUSK),
	[3] = L({
		setup = function(K) stage(K, {cr = {new = true, ribbons = "new"}}); CR.spin("car", 14) end,
		run = function(K, S_) S_.at(math.max(0.3, at(3, "why", 1.5) - 0.4), function() CR.heads(true) end) end,
		beats = CAM[3]}, DUSK),
	[4] = L({setup = function(K) stage(K, {cr = {new = true, ribbons = "new"}}) end, beats = CAM[4]}, DUSK),
	[5] = L({
		setup = function(K) stage(K, {at = {Juno6 = spot(-1.6, -50), Sam = spot(40, -60)}, faces = {Juno6 = "glee", Sam = "smile"}}); balloonIn(K, "Juno6"); K.pose("Juno6", "none") end,
		run = function(K, S_)
			local t = at(5, "we", 3.4)
			cue(K, S_, "Juno6", 0.5, nil, "laugh")
			S_.at(t, function() K.place("Juno6", G(-1.8, -51), G(-1.8, -30)); K.place("Sam", G(2.6, -52), G(2.6, -30)); local b = workspace.FX:FindFirstChild("Balloon"); if b then b:Destroy() end; balloonIn(K, "Juno6")
				task.spawn(K.walk, "Juno6", G(-1.8, -37), 6); task.spawn(K.walk, "Sam", G(2.6, -38), 6) end)
		end,
		beats = CAM[5]}, DUSK),

	---------------------------------------------------------------- NIGHT: nobody remembers her
	[6] = L({
		setup = function(K) stage(K, {at = {Sam = SAM_F, Mom = MOM_F}, cr = {new = true, ribbons = "new", clock = "8:01"}, faces = {Sam = "scared", Mom = "neutral"}}); CR.balloon(W(10.0, 1.4, -43), "Balloon") end,
		run = function(K, S_)
			cue(K, S_, "Sam", 0.05, "point2", "shocked"); cue(K, S_, "Mom", at(6, "frowned", 1.4) - 0.2, nil, "suspicious")
			cue(K, S_, "Mom", at(6, "who", 2.6) - 0.3, "shrug", "awkward"); cue(K, S_, "Sam", at(6, "who", 2.6), nil, "scared", "flinch")
		end,
		beats = CAM[6]}, NIGHT),
	[7] = L({
		setup = function(K) stage(K, {at = {Sam = spot(-4, -42, 9, -40), Otto = OTTO_L}, cr = {new = true, ribbons = "new", clock = "8:01"}, faces = {Sam = "worried", Otto = "neutral"}}); K.pose("Otto", "headdown") end,
		run = function(K, S_)
			walk(K, S_, 0.05, "Sam", SAM_L[1], 12); S_.at(1.5, function() K.turn("Sam", G(18, -35)) end)
			cue(K, S_, "Sam", at(7, "give", 2.8) - 0.2, "point2", "angry")
		end,
		beats = CAM[7]}, NIGHT),
	[8] = L({
		setup = function(K) stage(K, {at = {Sam = SAM_L, Otto = OTTO_L}, cr = {new = true, ribbons = "new"}, faces = {Sam = "worried", Otto = "neutral"}}); K.pose("Otto", "headdown") end,
		run = function(K, S_) cue(K, S_, "Otto", at(8, "midnight", 2.6) - 0.3, nil, "suspicious", "none"); cue(K, S_, "Sam", at(8, "you", 3.2), nil, "shocked", "flinch") end,
		beats = CAM[8]}, NIGHT),
	[9] = L({
		setup = function(K) stage(K, {at = {Sam = SAM_L}, cr = {new = true, ribbons = "new"}, faces = {Sam = "worried"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", 0.2, nil, "uhoh"); cue(K, S_, "Sam", at(9, "color", 1.4) - 0.2, nil, "sad") end,
		beats = CAM[9]}, NIGHT),
	[10] = L({
		setup = function(K) stage(K, {at = {Sam = SAM_L, Otto = OTTO_L}, cr = {new = true, ribbons = "new"}, faces = {Sam = "worried", Otto = "neutral"}}) end,
		run = function(K, S_) cue(K, S_, "Otto", 0.1, nil, "stare"); cue(K, S_, "Otto", at(10, "backward", 2.4) - 0.3, nil, nil, "reach") end,
		beats = CAM[10]}, NIGHT),
	[11] = L({
		setup = function(K) stage(K, {at = {Sam = SAM_L, Otto = OTTO_L}, cr = {new = true, ribbons = "new"}, faces = {Sam = "worried", Otto = "stare"}}) end,
		run = function(K, S_) cue(K, S_, "Otto", at(11, "wrong", 1.6) - 0.2, nil, "suspicious", "reach") end,
		beats = CAM[11]}, NIGHT),
	[12] = L({
		setup = function(K) stage(K, {at = {Sam = SAM_L, Otto = OTTO_L}, cr = {new = true, ribbons = "new"}, faces = {Sam = "worried", Otto = "stare"}}); CR.spin("car", 10) end,
		run = function(K, S_) cue(K, S_, "Sam", at(12, "never", 2.0) - 0.2, nil, "suspicious") end,
		beats = CAM[12]}, NIGHT),
	[13] = L({
		setup = function(K) stage(K, {at = {Sam = SAM_L, Otto = OTTO_L}, cr = {new = true}, faces = {Sam = "suspicious", Otto = "neutral"}}) end,
		run = function(K, S_) cue(K, S_, "Otto", 0.3, nil, nil, "reach"); cue(K, S_, "Sam", 0.8, "tilt", "suspicious") end,
		beats = CAM[13]}, NIGHT),
	[14] = L({
		setup = function(K) stage(K, {at = {Otto = spot(14, -35.4, 6, -46)}, cr = {new = true}, faces = {Otto = "neutral"}}) end,
		run = function(K, S_) cue(K, S_, "Otto", at(14, "stepped", 1.6), "disagree", "stare") end,
		beats = CAM[14]}, NIGHT),
	[15] = L({
		setup = function(K) stage(K, {at = {Otto = spot(17, -39.5, 4, -43)}, cr = {new = true}, faces = {Otto = "neutral"}}) end,
		run = function(K, S_) walk(K, S_, 0.1, "Otto", G(5, -43), 4) end,
		beats = CAM[15]}, NIGHT),
	[16] = L({
		setup = function(K) stage(K, {at = {Otto = spot(-3.6, -26.4, -5.0, -21)}, cr = {new = true}, faces = {Otto = "sad"}}) end,
		run = function(K, S_) for i = 0, 5 do cue(K, S_, "Otto", 0.2 + i * 0.55, nil, nil, (i % 2 == 0) and "reach" or "holdup") end end,
		beats = CAM[16]}, NIGHT),
	[17] = L({
		setup = function(K) stage(K, {at = {Sam = spot(-14, -35, -14, -60)}, cr = {new = true, dark = true, clock = "11:50"}, faces = {Sam = "worried"}}) end,
		run = function(K, S_)
			S_.at(at(17, "lights", 1.3), function() CR.lights(true) end)
			S_.at(at(17, "climbed", 2.4), function() CR.ride(K, "Sam", role("Sam"), true); CR.vis(CR.horse(role("Sam") + 1), false); K.face("Sam", "uhoh", 0) end)
		end,
		beats = CAM[17]}, NIGHT),
	[18] = L({
		setup = function(K) stage(K, {at = {Otto = OTTO_L}, ride = {Sam = {"Sam", true}}, cr = {new = true, ribbons = "new", clock = "11:50"}, faces = {Sam = "worried", Otto = "stare"}}) end,
		run = function(K, S_) cue(K, S_, "Otto", 0.2, nil, nil, "reach"); cue(K, S_, "Otto", at(18, "wood", 2.0), nil, "sad") end,
		beats = CAM[18]}, NIGHT),

	---------------------------------------------------------------- THE RIDE (the fair turns round Sam = the same picture as riding)
	[19] = L({
		setup = function(K) stage(K, {ride = {Sam = {"Sam", true}}, cr = {new = true, ribbons = "new"}, faces = {Sam = "worried"}}); CR.spin("world", 22) end,
		run = function(K, S_)
			S_.at(at(19, "sneakers", 1.2), function() CR.wood(K, "Sam", 1) end)
			cue(K, S_, "Sam", at(19, "hard", 2.0), nil, "shocked")
		end,
		beats = CAM[19]}, NIGHT),
	[20] = L({
		setup = function(K) stage(K, {ride = {Sam = {"Sam", true}}, wood = 1, cr = {new = true, ribbons = "all"}, faces = {Sam = "shocked"}}) end,
		beats = CAM[20]}, NIGHT),
	[21] = L({
		setup = function(K) stage(K, {ride = {Sam = {"Sam", true}}, wood = 1, cr = {new = true, ribbons = "all"}, faces = {Sam = "uhoh"}}); CR.spin("world", 24) end,
		run = function(K, S_) S_.at(at(21, "legs", 1.1), function() CR.wood(K, "Sam", 2); K.pose("Sam", "ridestiff", 0.5); K.face("Sam", "scared", 0) end) end,
		beats = CAM[21]}, NIGHT),
	[22] = L({
		setup = function(K) stage(K, {at = {Otto = OTTO_L}, ride = {Sam = {"Sam", true}}, wood = 2, cr = {new = true, ribbons = "all"}, faces = {Sam = "scared", Otto = "scared"}}); K.pose("Sam", "ridestiff", 0) end,
		run = function(K, S_) cue(K, S_, "Otto", 0.05, "tantrum", "shocked"); cue(K, S_, "Otto", at(22, "now", 1.6), "beckon", "scared") end,
		beats = CAM[22]}, NIGHT),
	[23] = L({
		setup = function(K) stage(K, {at = {Otto = OTTO_L}, ride = {Sam = {"Sam", true}}, wood = 2, cr = {new = true, ribbons = "all"}, faces = {Sam = "angry", Otto = "scared"}}); K.pose("Sam", "ridestiff", 0); K.pose("Otto", "reach", 0) end,
		run = function(K, S_) cue(K, S_, "Otto", at(23, "hand", 2.2) - 0.1, nil, "sad", "straight") end,
		beats = CAM[23]}, NIGHT),
	[24] = L({
		setup = function(K) stage(K, {at = {Otto = OTTO_L}, faces = {Otto = "sad"}, cr = {new = true, ribbons = "all"}}) end,
		run = function(K, S_) cue(K, S_, "Otto", at(24, "jumped", 2.6) - 0.2, nil, "cry", "headdown") end,
		beats = CAM[24]}, NIGHT),
	[25] = L({
		setup = function(K) stage(K, {at = {Otto = OTTO_L}, faces = {Otto = "cry"}, cr = {new = true}}) end,
		run = function(K, S_) cue(K, S_, "Otto", 0.3, "sad", "cry") end,
		beats = CAM[25]}, NIGHT),
	[26] = L({
		setup = function(K) stage(K, {ride = {Sam = {"Sam", true}}, wood = 2, cr = {new = true, ribbons = "all"}, faces = {Sam = "scared"}}); K.pose("Sam", "ridestiff", 0); CR.spin("world", 28) end,
		run = function(K, S_) S_.at(at(26, "chest", 1.8) - 0.2, function() CR.wood(K, "Sam", 3) end); cue(K, S_, "Sam", at(26, "neck", 2.8), nil, "shocked") end,
		beats = CAM[26]}, NIGHT),
	[27] = L({
		setup = function(K) stage(K, {at = {Juno6 = spot(-6, -46), Sam = spot(40, -62)}, cr = {new = true, ribbons = "all"}, faces = {Juno6 = "glee", Sam = "smile"}}) end,
		run = function(K, S_)
			cue(K, S_, "Juno6", 0.2, nil, "glee")
		end,
		beats = CAM[27]}, NIGHT),
	[28] = L({
		setup = function(K) stage(K, {ride = {Sam = {"Sam", true}}, wood = 3, cr = {new = true, ribbons = "all", grins = true}, faces = {Sam = "stare"}}); CR.spin("car", 24, {"Sam"}) end,
		run = function(K, S_) S_.at(1.35, function() CR.spin("world", 20); K.face("Sam", "stare", 0) end) end,   -- the ride stops turning before the smile close-up
		beats = CAM[28]}, NIGHT),
	[29] = L({
		setup = function(K) stage(K, {ride = {Sam = {"Sam", true}}, wood = 3, cr = {new = true, ribbons = "all", grins = true}, faces = {Sam = "worried"}}) end,
		run = function(K, S_) cue(K, S_, "Sam", at(29, "stretched", 1.7) - 0.2, nil, "worried", "ridereachL"); cue(K, S_, "Sam", at(29, "chipped", 3.0), nil, "smile")
			S_.at(at(29, "stretched", 1.7) - 0.2, function() lean(K, "Sam", V3(-1.5, 0, -0.3), 0.7) end)
			S_.at(S_.dur * 0.55, function()   -- his wooden hand reaches into the close-up and touches the chip
				local from, to, grin = W(-18.7, 6.9, -14.0), W(-17.65, 8.14, -13.19), W(-17.48, 8.72, -13.04)
				local h = CR.woodHand(CFrame.lookAt(from, from + (grin - to))); h.Name = "TouchHand"; h:ScaleTo(0.42)   -- fingertips only: the teeth stay readable
				h:PivotTo(CFrame.lookAt(from, from + (grin - to)))
				CR.fly("TouchHand", to, 0.5)
			end) end,
		beats = CAM[29]}, NIGHT),
	[30] = L({
		setup = function(K) stage(K, {ride = {Sam = {"Sam", true}}, wood = 3, cr = {new = true, ribbons = "all", grins = true}, faces = {Sam = "stare"}}); K.pose("Sam", "ridereachL", 0); lean(K, "Sam", V3(-1.5, 0, -0.3), 0); CR.spin("car", 26, {"Sam"}) end,
		run = function(K, S_) S_.at(at(30, "stopped", 0.7), function() CR.spin("", 0) end); S_.at(at(30, "sneezed", 2.0) - 0.15, function() CR.sneeze(role("New")); K.face("Sam", "shocked", 0) end) end,
		beats = CAM[30]}, NIGHT),
	[31] = L({
		setup = function(K) stage(K, {deck = {Juno6 = {CR.D(-19.5, -17.5), CR.D(-24, -24)}}, cr = {new = false, ribbons = "all"}, faces = {Juno6 = "smile"}}); CR.balloon(W(-26, 6, -24), "Balloon"); CR.fly("Balloon", W(-31, 36, -26), 4) end,
		run = function(K, S_) cue(K, S_, "Juno6", 0.15, nil, "glee"); cue(K, S_, "Juno6", at(31, "balloon", 2.4) - 0.5, "point2", "worried") end,
		beats = CAM[31]}, NIGHT),
	[32] = L({
		setup = function(K) stage(K, {ride = {Sam = {"Sam", true}}, wood = 3, cr = {ribbons = "all"}, faces = {Sam = "shocked"}}) end,
		run = function(K, S_)
			S_.at(0.35, function() CR.wood(K, "Sam", 2) end); S_.at(0.7, function() CR.wood(K, "Sam", 1) end)
			S_.at(1.05, function() CR.wood(K, "Sam", "finger"); K.face("Sam", "smile", 0); K.pose("Sam", "holdup", 0.3) end)
		end,
		beats = CAM[32]}, NIGHT),
	[33] = L({
		setup = function(K) stage(K, {}) end,
		run = function(K, S_) S_.at(math.max(0.1, at(33, "knock", 0.5) - 0.2), function() CR.knock(2, 0.18) end); S_.at(at(33, "desk", 1.3), function() CR.knock(3, 0.2) end) end,
		beats = CAM[33]}, NIGHT),
	[34] = L({
		setup = function(K) stage(K, {at = {Otto = spot(7, -38.5, -6, -33), Sam = spot(-9.5, -45), Juno6 = spot(-13, -44)}, cr = {ribbons = "all", clock = "11:59"}, wood = "finger", faces = {Sam = "stare", Juno6 = "smile", Otto = "sad"}}); K.pose("Otto", "headdown", 0) end,
		run = function(K, S_) walk(K, S_, 0.8, "Otto", G(-7, -34), 3.5); cue(K, S_, "Sam", at(34, "past", 2.2), nil, "worried", "lookback") end,
		beats = CAM[34]}, NIGHT),
	[35] = L({
		setup = function(K) stage(K, {ride = {Otto = {"Crowned", true}}, cr = {ribbons = "all", clock = "11:59"}, faces = {Otto = "sad"}}) end,
		run = function(K, S_)
			S_.at(at(35, "took", 2.4) - 0.2, function()
				local m = K.actor("Otto")
				local b = Instance.new("Model"); b.Name = "OttoCap"
				for _, d in ipairs(m:GetChildren()) do if d.Name == "Cap" then local c = d:Clone(); c:ClearAllChildren(); c.Anchored = false; c.Parent = b; d.Transparency = 1 end end
				local h = m.RightHand; local first = b:FindFirstChildWhichIsA("BasePart")
				if first then
					local rel = first.CFrame
					for _, p in ipairs(b:GetChildren()) do p.CFrame = h.CFrame * CFrame.new(0, -0.5, -0.3) * rel:ToObjectSpace(p.CFrame); local w = Instance.new("WeldConstraint"); w.Part0 = h; w.Part1 = p; w.Parent = p end
				end
				b.Parent = workspace.FX
				K.pose("Otto", "holdup", 0.4); K.face("Otto", "smile", 0)
			end)
		end,
		beats = CAM[35]}, NIGHT),
	[36] = L({
		setup = function(K) stage(K, {ride = {Otto = {"Crowned", true}}, cr = {ribbons = "all", clock = "12:00"}, faces = {Otto = "smile"}}) end,
		run = function(K, S_) cue(K, S_, "Otto", at(36, "always", 1.8) - 0.2, nil, "cry") end,
		beats = CAM[36]}, NIGHT),

	---------------------------------------------------------------- MORNING
	[37] = L({
		setup = function(K) stage(K, {cr = {noCrown = true, crowd = false, clock = "7:00"}}); for _, d in ipairs(workspace.Cast.Otto:GetChildren()) do if d.Name == "Cap" then d.Transparency = 0 end end end,
		beats = CAM[37]}, MORN),
	[38] = L({
		setup = function(K) stage(K, {cr = {noCrown = true, crowd = false, clock = "7:00"}, faces = {}})
			K.only("Rosie"); K.place("Rosie", G(24, -39), G(20, -52)); K.sit("Rosie", W(24, 2.6, -38.2), G(20, -52)); K.face("Rosie", "smile", 0); K.pose("Rosie", "carry", 0)
			local h = CR.woodHand(CFrame.new(W(23.8, 3.55, -39.2)) * CFrame.Angles(0, math.rad(20), 0)) end,
		run = function(K, S_) cue(K, S_, "Rosie", at(38, "holding", 2.4), nil, "glee") end,
		beats = CAM[38]}, MORN),
	[39] = L({
		setup = function(K) stage(K, {at = {Juno6 = spot(-11, -45, 2, -38), Sam = spot(-12.5, -47.5, -2, -40)}, cr = {noCrown = true, crowd = false}, faces = {Juno6 = "laugh", Sam = "scared"}}) end,
		run = function(K, S_) walk(K, S_, 0.05, "Juno6", G(0.5, -37.5), 6); walk(K, S_, 0.7, "Sam", G(-5.0, -40), 11); cue(K, S_, "Sam", S_.dur - 0.7, nil, "shocked", "reach") end,
		beats = CAM[39]}, MORN),
	[40] = L({
		setup = function(K) stage(K, {at = {Sam = spot(0, -50), Juno6 = spot(-5.5, -44)}, wood = "finger", cr = {noCrown = true, crowd = false}, faces = {Sam = "smile", Juno6 = "glee"}}); CR.spin("car", 12) end,
		run = function(K, S_) cue(K, S_, "Sam", at(40, "carousel", 1.8), nil, "stare", "holdup"); cue(K, S_, "Sam", at(40, "family", 3.4), nil, "smile") end,
		beats = CAM[40]}, MORN),
}

-- lip talk + turn the speaker's clip on at its time
for line, list in pairs(TALK) do
	local s = SPEC[line]
	if s then
		local run = s.run
		s.run = function(K, S_)
			for _, t in ipairs(list) do S_.at(t[2], function() K.talk(t[1], t[3], t[4]) end) end
			if run then run(K, S_) end
		end
	end
end

return SPEC
