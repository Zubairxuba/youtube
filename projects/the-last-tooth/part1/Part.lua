-- "The Last Tooth" (33 lines, ~2:00). Birch Street (MN) + TF set pieces + CLASSIC avatars.
-- Cast: Sam (yellow smiley shirt, orange aviator beanie), Juno (braids, denim), Leo (stripes, fine print), Mom (lavender cardigan, red cap, NEVER smiles = "stare"),
-- Pell = Dr. Pell the Tooth Fairy (white coat, pink gloves, silver hair, a grin that gets wider), Kid1-14 = the Flat kids (flat-line mouths).
-- MOOD TRACK: strange (1) -> calm (2-10) -> uneasy (11-14) -> calm Thursday/Friday (15-16) -> uneasy (17-18) -> scare (19-25) -> aftermath (26-30) -> uneasy ending (31-33).
-- Street-local S(x, z): Juno's stoop x -26 z 31.4 (red door, RENT notes), Sam's porch x 22, Leo's stoop x 48, Pell's van parks at x -14 z 17.5.
local V3 = Vector3.new
local RS = game:GetService("ReplicatedStorage")
local MN = require(RS:WaitForChild("MN"))
local TF = require(RS:WaitForChild("TF"))

local function S(x, z) return MN.R(x, z) end
local JSTOOP, STREETLOOK = S(-26, 31.2), S(-26, 8)
local PORCH, SAMLAWN = S(22, 30.4), S(26.8, 23.2)
local LSTOOP = S(48, 31.2)
local PJ, PS, PP = S(-21, 12.5), S(-31, 12.5), S(-26, 12.5)    -- the tooth scene: Juno, Sam, Pell in a row facing the camera (-z)
local LJ, LS, LP = S(-21, -30), S(-31, -30), S(-26, -30)
local GROUND = 1.4

local function sunOff()
	local L = game:GetService("Lighting")
	local sky = L:FindFirstChildOfClass("Sky"); if sky then sky.CelestialBodiesShown = false end
	local sr = L:FindFirstChildOfClass("SunRaysEffect"); if sr then sr.Intensity = 0 end
	local at = L:FindFirstChildOfClass("Atmosphere"); if at then at.Glare = 0 end
end
local function hideNames()
	for _, m in ipairs(workspace.Cast:GetChildren()) do local h = m:FindFirstChildOfClass("Humanoid"); if h then h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end end
end

-- the Flat kids: three rows facing the camera (-z); kids(o, n) places Kid1..Kidn
local ROWS = {{-6.3, 6}, {-2.1, 6}, {2.1, 6}, {6.3, 6}, {-8.4, 10.5}, {-4.2, 10.5}, {0, 10.5}, {4.2, 10.5}, {8.4, 10.5}, {-8.4, 15}, {-4.2, 15}, {0, 15}, {4.2, 15}, {8.4, 15}}
local function kids(o, n, dz)
	for i = 1, n do local q = ROWS[i]; o.at["Kid" .. i] = {S(q[1], q[2] + (dz or 0)), S(q[1], -30)} end
end

-- o.at = {Name = {pos, look}}; o.rent=false hides RENT notes; o.van = x shows the van at x; o.env = {"J","S","L"}; o.hold = {Name = "PropName"}
local function stageT(K, o)
	sunOff(); hideNames()
	for _, c in ipairs(workspace.FX:GetChildren()) do if not (o.keep and o.keep[c.Name]) then c:Destroy() end end
	local names = {}
	for n in pairs(o.at) do names[#names + 1] = n end
	K.only(table.unpack(names))
	MN.reset(); MN.truck(1, false); MN.truck(2, false)
	TF.reset()
	TF.rent(o.rent ~= false)
	if o.van then TF.van(true, o.van) end
	for _, w in ipairs(o.env or {}) do TF.envelope(w, true) end
	if o.photo then TF.photo() end
	for n, p in pairs(o.at) do K.place(n, p[1], p[2]) end
	for n, pn in pairs(o.hold or {}) do K.hold(n, pn) end
end
local function cue(K, S_, who, t, anim, face, pose)
	S_.at(math.max(0, t), function()
		if not K.actor(who) then return end
		if anim then K.anim(who, anim, 0.15) end
		if face then K.face(who, face, 0.2) end
		if pose then K.pose(who, pose ~= "none" and pose or nil, 0.3) end
	end)
end
local function walk(K, S_, t, who, to, speed) S_.at(t, function() task.spawn(K.walk, who, to, speed or 4) end) end
local function faces(K, o) for n, f in pairs(o) do K.face(n, f, 0) end end

-- a readable board in FX, wrapped in a Model (inserts need a Model focus)
local function board(K, name, text, pos, size, bg, fg)
	local m = Instance.new("Model"); m.Name = name
	local p = K.sign(text, CFrame.new(pos), size, {bg = bg, fg = fg, parent = m})
	m.PrimaryPart = p; m.Parent = workspace.FX
	return m
end
local function finePrint()
	local m = Instance.new("Model"); m.Name = "FinePrint"
	local p = Instance.new("Part"); p.Name = "Paper"; p.Anchored = true; p.CanCollide = false; p.Size = V3(5.2, 3.2, 0.2); p.CFrame = CFrame.new(S(0, 9) + V3(0, 5.2, 0))
	p.Color = Color3.fromRGB(252, 244, 214); p.Material = Enum.Material.SmoothPlastic; p.Parent = m
	local g = Instance.new("SurfaceGui"); g.Face = Enum.NormalId.Front; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud = 70; g.Parent = p
	local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(0.94, 0.9); t.Position = UDim2.fromScale(0.03, 0.05); t.BackgroundTransparency = 1; t.TextScaled = true; t.TextWrapped = true
	t.RichText = true; t.Font = Enum.Font.GothamBold; t.TextColor3 = Color3.fromRGB(40, 40, 50)
	t.Text = 'PAYABLE ON RECEIPT OF <font color="#D21E1E">ANY</font> LAST TOOTH.'; t.Parent = g
	m.PrimaryPart = p; m.Parent = workspace.FX
	return m
end

-- camera helpers
local function X(t, extra) for k, v in pairs(extra or {}) do t[k] = v end return t end
local function close(a, e) return X({frame = "close", actor = a}, e) end
local function med(a, e) return X({frame = "medium", actor = a}, e) end
local function full(a, e) return X({frame = "full", actor = a}, e) end
local function wide(a, e) return X({frame = "wide", actor = a}, e) end
local function ext(a, e) return X({frame = "extreme", actor = a}, e) end
local function two(a, b, e) return X({frame = "medium", actors = {a, b}}, e) end
local function ins(focus, from, e) return X({frame = "insert", focus = focus, from = from, move = "push_in"}, e) end
local function insAt(pos, from, e) return X({frame = "insert", at = pos, from = from, move = "push_in"}, e) end
local function L(t, e) for k, v in pairs(e or {}) do t[k] = v end return t end
local STRANGE, CALM, UNEASY, SCARE, AFTER = {look = "uneasy"}, {look = "calm"}, {look = "uneasy"}, {look = "scare"}, {look = "aftermath"}
local FRONT = V3(0.1, 0.1, -1)   -- boards built by this file face -z

-- quoted speech: {who, seconds after the shot starts, duration, lip-sync clip} (studio/lips.py, made by quotes.py once the voice exists)
local TALK = {
	[9] = {{"Juno", 1.72, 2.24, "lt9_1"}},
	[19] = {{"Pell", 2.03, 0.75, "lt19_1"}},
	[21] = {{"Sam", 0.34, 1.74, "lt21_1"}},
	[22] = {{"Sam", 2.66, 0.38, "lt22_1"}},
	[23] = {{"Pell", 0.08, 1.09, "lt23_1"}, {"Pell", 1.86, 1.64, "lt23_2"}},
	[26] = {{"Juno", 1.94, 0.25, "lt26_1"}, {"Sam", 2.12, 2.16, "lt26_2"}},
}

local CAM = {
	[1] = {{{0, S(0, -7) + V3(0, 7.0, 0), S(0, 11) + V3(0, 4.3, 0), 46}, {1, S(0, -3.6) + V3(0, 6.5, 0), S(0, 11) + V3(0, 4.4, 0), 42}},
		{{0, S(-7, -6) + V3(0, 9.5, 0), S(-1, 12) + V3(0, 3.6, 0), 50}, {1, S(6, -6) + V3(0, 9.0, 0), S(1, 12) + V3(0, 3.8, 0), 50}}},
	[2] = {ins("FM_MatJ", V3(0.1, 0.9, -1), {dist = 1.3}), close("Juno", {angle = "eye_level"}), ext("Juno", {angle = "eye_level"})},
	[3] = {ins("Price1", FRONT, {dist = 1.1, at = S(-8, 10) + V3(0, 3.4, 0)}), ins("Price2", FRONT, {dist = 1.1}), ins("Price3", FRONT, {dist = 1.1}), ins("Price4", FRONT, {dist = 1.1}), ins("Price5", FRONT, {dist = 1.1, move = "tilt_up"})},
	[4] = {ins("FM_MatJ", V3(0.1, 0.8, -1), {dist = 1.3}), ins("FM_Bell", V3(0.1, 0, -1), {dist = 1.2}), med("Pell", {angle = "low"}), ext("Pell", {angle = "eye_level"}), close("Pell", {angle = "low"})},
	[5] = {close("Kid1", {angle = "eye_level"}), close("Leo", {angle = "low"}), close("Kid2", {angle = "eye_level"}), close("Kid4", {angle = "three_quarter"})},
	[6] = {close("Juno", {angle = "three_quarter"}), med("Sam", {angle = "low"}), ext("Juno", {angle = "eye_level"})},
	[7] = {close("Juno", {angle = "low"}), med("Juno", {angle = "low"}), ext("Juno", {angle = "eye_level"})},
	[8] = {med("Mom", {angle = "low"}), close("Mom", {angle = "eye_level"}), ins("FamilyPhoto", FRONT, {dist = 1.1})},
	[9] = {close("Juno", {angle = 12}), two("Juno", "Sam", {angle = "eye_level"}), close("Sam", {angle = -12})},
	[10] = {close("Sam", {angle = "eye_level"}), ext("Sam", {angle = "low"}), med("Sam", {angle = "high"})},
	[11] = {close("Sam", {angle = "three_quarter"}), wide("Sam", {angle = "high"})},
	[12] = {ins("FM_MatL", V3(0.1, 0.9, -1), {dist = 1.3}), close("Leo", {angle = "eye_level"}), med("Leo", {angle = "low"})},
	[13] = {close("Kid1", {angle = 70, move = "track"}), ins("FM_VanSign", V3(0.1, 0, -1), {dist = 1.4}), close("Pell", {angle = "low"}), ext("Pell", {angle = "eye_level"})},
	[14] = {close("Leo", {angle = "three_quarter"}), ins("FinePrint", FRONT, {dist = 1.0}), ins("FinePrint", V3(0.35, 0.15, -1), {dist = 1.5}), close("Leo", {angle = "low"})},
	[15] = {ins("FM_MatJ", V3(0.1, 0.9, -1), {dist = 1.3}), close("Juno", {angle = "eye_level"}), med("Juno", {angle = "low"})},
	[16] = {close("Juno", {angle = "low"}), med("Juno", {angle = "three_quarter"}), close("Juno", {angle = "eye_level"})},
	[17] = {{{0, S(-4, -6) + V3(0, 7.0, 0), S(-46, 17.5) + V3(0, 4.0, 0), 55}, {1, S(-4, -6) + V3(0, 6.5, 0), S(-22, 17.5) + V3(0, 4.0, 0), 50}}, ins("Clock", FRONT, {dist = 1.2}), ins("FM_VanSign", V3(0.1, 0, -1), {dist = 1.3}), full("Sam", {angle = "three_quarter", move = "track"})},
	[18] = {close("Juno", {angle = "eye_level"}), med("Juno", {angle = "low"}), close("Sam", {angle = "three_quarter"})},
	[19] = {ins("Clock", FRONT, {dist = 1.2, at = S(-34, 3.2) + V3(0, 3.0, -4)}), med("Pell", {angle = 12}), ext("Pell", {angle = -8}), close("Juno", {angle = 12})},
	[20] = {close("Juno", {angle = 12}), med("Juno", {angle = -18}), ext("Juno", {angle = 8})},
	[21] = {med("Sam", {angle = "low"}), ins("FinePrint", FRONT, {dist = 1.2}), ext("Sam", {angle = "eye_level"})},
	[22] = {close("Sam", {angle = "eye_level"}), ext("Sam", {angle = "low"}), close("Sam", {angle = "three_quarter"}), ext("Sam", {angle = "eye_level"})},
	[23] = {close("Pell", {angle = "low"}), ext("Pell", {angle = "eye_level"}), close("Pell", {angle = "three_quarter"})},
	[24] = {close("Pell", {angle = "eye_level"}), ext("Pell", {angle = "low"}), close("Juno", {angle = "low"}), close("Sam", {angle = "eye_level"})},
	[25] = {ext("Sam", {angle = "eye_level"}), close("Sam", {angle = "low"})},
	[26] = {two("Juno", "Sam", {angle = "eye_level"}), two("Juno", "Sam", {angle = "low"}), close("Sam", {angle = -12})},
	[27] = {med("Mom", {angle = "low"}), close("Mom", {angle = "three_quarter"}), close("Mom", {angle = "eye_level"})},
	[28] = {close("Mom", {angle = "eye_level"}), ext("Mom", {angle = "low"})},
	[29] = {ins("FamilyPhoto", FRONT, {dist = 1.1, at = S(27.2, 0) + V3(0, 4.9, 0)}), close("Mom", {angle = "three_quarter"}), med("Mom", {angle = "low"}), close("Sam", {angle = "low"})},
	[30] = {two("Sam", "Mom", {angle = "eye_level"}), two("Sam", "Mom", {angle = "low"}), close("Mom", {angle = "eye_level"})},
	[31] = {ins("FM_MatL", V3(0.1, 0.9, -1), {dist = 1.3}), close("Leo", {angle = "eye_level"}), close("Sam", {angle = "three_quarter"}), ext("Sam", {angle = "low"})},
	[32] = {wide("Pell", {angle = "low"}), close("Pell", {angle = "low"}), close("Pell", {angle = "eye_level"})},
	[33] = {close("Sam", {angle = "eye_level"}), ext("Sam", {angle = "low"}), wide("Sam", {angle = "high", move = "pull_out"})},
}

-- beats that measured frozen in take 2: a bigger push (people 0.18, inserts 0.3)
for _, key in ipairs({"25.1", "9.1", "3.1", "3.2", "4.5", "22.2", "32.3", "10.2", "17.2", "23.1", "9.2", "8.2", "18.2", "10.1", "23.2", "33.1", "19.1", "5.3", "27.1"}) do
	local l, k = key:match("(%d+)%.(%d+)")
	local list = CAM[tonumber(l)]; local e = list and list[((tonumber(k) - 1) % #list) + 1]
	if e then e.move_strength = (e.frame == "insert") and 0.3 or 0.18; if e.move == "hold" then e.move = nil end end
end
local SPEC = {
	SET_KEEP = {"Street", "TF"},

	---------------------------------------------------------------- 1 HOOK: fourteen flat faces
	[1] = L({beat = "hook",
		setup = function(K, S_) local o = {at = {}}
			local PYR = {{-2.1, 6}, {2.1, 6}, {-4.2, 10}, {0, 10}, {4.2, 10}, {-6.3, 14}, {-2.1, 14}, {2.1, 14}, {6.3, 14}, {-8.4, 18}, {-4.2, 18}, {0, 18}, {4.2, 18}, {8.4, 18}}
			for i, q in ipairs(PYR) do o.at["Kid" .. i] = {S(q[1], q[2]), S(q[1], -30)} end
			stageT(K, o); for i = 1, 14 do K.face("Kid" .. i, "stare", 0) end end,
		run = function(K, S_) for i = 1, 14 do cue(K, S_, "Kid" .. i, 0.1, "idle", nil, "straight") end end,
		beats = CAM[1]}, STRANGE),
	[2] = L({
		setup = function(K, S_) stageT(K, {at = {Juno = {S(-30.4, 31.2), STREETLOOK}}, env = {"J"}}); K.face("Juno", "awkward", 0) end,
		run = function(K, S_) cue(K, S_, "Juno", 1.6, nil, "worried", "reach") end,
		beats = CAM[2]}, CALM),
	[3] = L({
		setup = function(K, S_)
			stageT(K, {at = {}})
			for i, v in ipairs({"$1", "$5", "$20", "$100", "$500"}) do
				board(K, "Price" .. i, v, S(-8 + (i - 1) * 4, 10) + V3(0, 3.4 + (i - 1) * 0.5, 0), V3(3.4, 2.6 + (i - 1) * 0.35, 0.3), Color3.fromRGB(255, 252, 240), i == 5 and Color3.fromRGB(30, 140, 60) or Color3.fromRGB(40, 40, 50))
			end
		end,
		run = function(K, S_)
			S_.at(0, function()
				local base, t0, c = {}, os.clock(), nil
				for i = 1, 5 do local m = workspace.FX:FindFirstChild("Price" .. i); if m then base[i] = {m, m:GetPivot()} end end
				c = game:GetService("RunService").Heartbeat:Connect(function()
					local t = os.clock() - t0
					if t > S_.dur + 0.5 then c:Disconnect(); return end
					for i, b in pairs(base) do if b[1].Parent then b[1]:PivotTo(b[2] * CFrame.Angles(0, math.sin(t * 2.2 + i) * 0.13, 0) * CFrame.new(0, math.sin(t * 3 + i) * 0.18, 0)) end end
				end)
			end)
		end, beats = CAM[3]}, CALM),
	[4] = L({
		setup = function(K, S_) stageT(K, {at = {Pell = {S(-30.6, 29.8), STREETLOOK}}, env = {"J"}}); K.face("Pell", "laugh", 0) end,
		run = function(K, S_) cue(K, S_, "Pell", 2.6, "hello", "glee", "reach"); cue(K, S_, "Pell", 4.6, nil, "laugh", "none") end,
		beats = CAM[4]}, CALM),
	[5] = L({
		setup = function(K, S_)
			local o = {at = {Leo = {S(-8, 1), S(-4, 9)}}}; kids(o, 5); stageT(K, o)
			for i = 1, 5 do K.face("Kid" .. i, "stare", 0) end; K.face("Leo", "glee", 0)
		end,
		run = function(K, S_) cue(K, S_, "Leo", 0.4, "haha", "laugh"); cue(K, S_, "Leo", 2.4, "tantrum", "glee") end,
		beats = CAM[5]}, CALM),
	[6] = L({
		setup = function(K, S_) stageT(K, {at = {Juno = {S(-24, 16), S(-24, -10)}, Sam = {S(-28.4, 16), S(-24, -10)}}}); faces(K, {Juno = "laugh", Sam = "smile"}) end,
		run = function(K, S_) cue(K, S_, "Juno", 0.5, "haha", "glee"); cue(K, S_, "Sam", 2.0, "happy", "smile") end,
		beats = CAM[6]}, CALM),
	[7] = L({
		setup = function(K, S_) stageT(K, {at = {Juno = {JSTOOP, STREETLOOK}}}); K.face("Juno", "worried", 0) end,
		run = function(K, S_) cue(K, S_, "Juno", 1.2, nil, "sad", "none") end,
		beats = CAM[7]}, CALM),
	[8] = L({
		setup = function(K, S_) stageT(K, {at = {Mom = {PORCH, S(22, 10)}, Sam = {SAMLAWN, PORCH}}, photo = true}); faces(K, {Mom = "stare", Sam = "neutral"}) end,
		run = function(K, S_) cue(K, S_, "Mom", 0.4, nil, nil, "reach"); cue(K, S_, "Sam", 2.4, "shrug", "awkward") end,
		beats = CAM[8]}, CALM),
	[9] = L({
		setup = function(K, S_) stageT(K, {at = {Juno = {S(-24, 12.5), S(-27, -4)}, Sam = {S(-28.2, 12.5), S(-25, -4)}}}); faces(K, {Juno = "glee", Sam = "neutral"}) end,
		run = function(K, S_) cue(K, S_, "Juno", 0.6, nil, "awkward", "reach"); cue(K, S_, "Juno", 2.6, "haha", "laugh", "none") end,
		beats = CAM[9]}, CALM),
	[10] = L({
		setup = function(K, S_) stageT(K, {at = {Sam = {PS, S(-30, 0)}}}); K.face("Sam", "worried", 0) end,
		run = function(K, S_) cue(K, S_, "Sam", 0.5, nil, "uhoh", "reach"); cue(K, S_, "Sam", 2.8, nil, "worried", "none") end,
		beats = CAM[10]}, CALM),
	[11] = L({
		setup = function(K, S_) stageT(K, {at = {Sam = {S(0, 8), S(0, -10)}}}); K.face("Sam", "suspicious", 0) end,
		run = function(K, S_) cue(K, S_, "Sam", 1.0, "tilt", nil, "lookback") end,
		beats = CAM[11]}, UNEASY),
	[12] = L({
		setup = function(K, S_) stageT(K, {at = {Leo = {S(52, 31.2), S(52, 8)}}, env = {"L"}}); K.face("Leo", "glee", 0) end,
		run = function(K, S_) cue(K, S_, "Leo", 1.2, "hello", "laugh") end,
		beats = CAM[12]}, UNEASY),
	[13] = L({
		setup = function(K, S_)
			stageT(K, {at = {Pell = {S(-17, 22.2), S(-17, 0)}, Kid1 = {S(-17, 5), S(-17, 18)}}, van = -14}); faces(K, {Pell = "glee", Kid1 = "stare"})
		end,
		run = function(K, S_) walk(K, S_, 0.3, "Kid1", S(-17, 16), 5); cue(K, S_, "Pell", 2.2, nil, "laugh", "reach") end,
		beats = CAM[13]}, UNEASY),
	[14] = L({
		setup = function(K, S_) stageT(K, {at = {Leo = {S(0, 5), S(0, -10)}}}); finePrint(); K.face("Leo", "suspicious", 0) end,
		run = function(K, S_) cue(K, S_, "Leo", 0.3, nil, nil, "holdup"); cue(K, S_, "Leo", 3.0, nil, "uhoh", "none") end,
		beats = CAM[14]}, UNEASY),
	[15] = L({
		setup = function(K, S_) stageT(K, {at = {Juno = {S(-30.4, 31.2), STREETLOOK}}}); K.face("Juno", "smile", 0) end,
		run = function(K, S_) S_.at(0.3, function() TF.envelope("J", true) end); cue(K, S_, "Juno", 1.6, nil, "worried", "reach") end,
		beats = CAM[15]}, CALM),
	[16] = L({
		setup = function(K, S_) stageT(K, {at = {Juno = {S(-26, 26), S(-26, 8)}}, hold = {Juno = "Apple"}, env = {"J"}}); K.face("Juno", "glee", 0) end,
		run = function(K, S_)
			cue(K, S_, "Juno", 1.0, nil, "shocked", "flinch"); cue(K, S_, "Juno", 2.0, nil, "cry", "none")
			S_.at(3.2, function() TF.rent(false); TF.envelope("J", false) end); cue(K, S_, "Juno", 3.4, "haha", "laugh")
		end,
		beats = CAM[16]}, CALM),
	[17] = L({
		setup = function(K, S_) stageT(K, {at = {Sam = {S(-34, 8), S(-14, 17)}}}); K.face("Sam", "worried", 0); board(K, "Clock", "11:58", S(-34, 3.2) + V3(0, 3.0, -4), V3(3.8, 1.8, 0.3), Color3.fromRGB(30, 30, 40), Color3.fromRGB(255, 80, 80)) end,
		run = function(K, S_) S_.at(0.2, function() TF.vanArrive(2.8) end); cue(K, S_, "Sam", 2.2, nil, "scared", "flinch") end,
		beats = CAM[17]}, UNEASY),
	[18] = L({
		setup = function(K, S_) stageT(K, {at = {Juno = {PJ, S(-26, 0)}, Sam = {PS, S(-26, 0)}}, van = -14, hold = {Juno = "PinkBox"}}); faces(K, {Juno = "glee", Sam = "worried"}) end,
		run = function(K, S_) cue(K, S_, "Juno", 0.3, nil, nil, "holdup"); cue(K, S_, "Juno", 2.4, nil, "worried") end,
		beats = CAM[18]}, UNEASY),
	[19] = L({
		setup = function(K, S_)
			stageT(K, {at = {Juno = {PJ, LJ}, Sam = {PS, LS}, Pell = {PP, LP}}, van = -14, hold = {Juno = "PinkBox"}}); faces(K, {Juno = "worried", Sam = "scared", Pell = "laugh"})
			board(K, "Clock", "12:00", S(-34, 3.2) + V3(0, 3.0, -4), V3(3.8, 1.8, 0.3), Color3.fromRGB(30, 30, 40), Color3.fromRGB(255, 80, 80))
		end,
		run = function(K, S_) S_.at(0.3, function() K.turn("Pell", PJ) end); cue(K, S_, "Pell", 0.6, nil, "laugh", "reach") end,
		beats = CAM[19]}, SCARE),
	[20] = L({
		setup = function(K, S_) stageT(K, {at = {Juno = {PJ, LJ}, Sam = {PS, LS}, Pell = {PP, LP}}, van = -14, hold = {Juno = "PinkBox"}}); faces(K, {Juno = "scared", Sam = "scared", Pell = "laugh"}); K.pose("Pell", "reach", 0) end,
		run = function(K, S_) S_.at(0.1, function() K.turn("Pell", PJ) end); cue(K, S_, "Juno", 0.5, nil, "cry", "flinch") end,
		beats = CAM[20]}, SCARE),
	[21] = L({
		setup = function(K, S_) stageT(K, {at = {Juno = {PJ, LJ}, Sam = {PS, LS}, Pell = {PP, LP}}, van = -14}); faces(K, {Juno = "worried", Sam = "angry", Pell = "laugh"}); finePrint() end,
		run = function(K, S_) S_.at(0.1, function() K.turn("Pell", PS) end); cue(K, S_, "Sam", 0.2, "point2", "shocked", "holdup") end,
		beats = CAM[21]}, SCARE),
	[22] = L({
		setup = function(K, S_) stageT(K, {at = {Juno = {PJ, LJ}, Sam = {PS, LS}, Pell = {PP, LP}}, van = -14}); faces(K, {Juno = "scared", Sam = "grimace", Pell = "laugh"}); K.pose("Sam", "pull", 0) end,
		run = function(K, S_) cue(K, S_, "Sam", 1.4, nil, "shocked", "reach"); S_.at(2.0, function() K.hold("Sam", "Tooth") end); cue(K, S_, "Sam", 2.6, nil, "grimace", "holdup") end,
		beats = CAM[22]}, SCARE),
	[23] = L({
		setup = function(K, S_) stageT(K, {at = {Pell = {PP, LP}, Sam = {PS, LS}, Juno = {PJ, LJ}}, van = -14, hold = {Sam = "Tooth"}}); faces(K, {Pell = "laugh", Sam = "worried", Juno = "scared"}) end,
		run = function(K, S_) cue(K, S_, "Pell", 0.3, nil, nil, "reach") end,
		beats = CAM[23]}, SCARE),
	[24] = L({beat = "dialogue",
		setup = function(K, S_) stageT(K, {at = {Pell = {PP, LP}, Sam = {PS, LS}, Juno = {PJ, LJ}}, van = -14, hold = {Pell = "Bag"}}); faces(K, {Pell = "laugh", Sam = "worried", Juno = "glee"}) end,
		run = function(K, S_) cue(K, S_, "Sam", 2.2, nil, "stare", "stiff"); cue(K, S_, "Pell", 2.4, nil, "laugh") end,
		beats = CAM[24]}, SCARE),
	[25] = L({
		setup = function(K, S_) stageT(K, {at = {Sam = {PS, LS}}}); K.face("Sam", "stare", 0); K.pose("Sam", "stiff", 0) end,
		run = function(K, S_) cue(K, S_, "Sam", 1.4, "tilt", "stare") end,
		beats = CAM[25]}, SCARE),
	[26] = L({
		setup = function(K, S_) stageT(K, {at = {Juno = {S(-24.4, 12.5), PS}, Sam = {PS, S(-28.5, -4)}}}); faces(K, {Juno = "cry", Sam = "stare"}) end,
		run = function(K, S_)
			walk(K, S_, 0.1, "Juno", S(-27.2, 12.5), 8); S_.at(0.7, function() K.turn("Juno", S(-30, 5)); K.turn("Sam", S(-28.5, 4)) end)
			cue(K, S_, "Juno", 0.8, nil, "cry", "reach"); cue(K, S_, "Sam", 0.9, nil, "stare", "reach"); cue(K, S_, "Juno", 2.8, nil, "smile")
		end,
		beats = CAM[26]}, AFTER),
	[27] = L({
		setup = function(K, S_) stageT(K, {at = {Mom = {PORCH, S(22, 10)}, Sam = {S(22, 14), PORCH}}, hold = {Mom = "Envelope"}}); faces(K, {Mom = "stare", Sam = "stare"}) end,
		run = function(K, S_) walk(K, S_, 0.2, "Sam", SAMLAWN, 6); cue(K, S_, "Mom", 2.4, nil, "worried", "holdup") end,
		beats = CAM[27]}, AFTER),
	[28] = L({
		setup = function(K, S_) stageT(K, {at = {Mom = {PORCH, S(22, 10)}, Sam = {SAMLAWN, PORCH}}}); faces(K, {Mom = "stare", Sam = "stare"}) end,
		run = function(K, S_) cue(K, S_, "Mom", 1.0, nil, "worried"); cue(K, S_, "Mom", 2.2, nil, "cry", "none") end,
		beats = CAM[28]}, AFTER),
	[29] = L({beat = "dialogue",
		setup = function(K, S_) stageT(K, {at = {Mom = {PORCH, S(22, 10)}, Sam = {S(17.5, 22), PORCH}}, env = {"S"}, photo = true}); faces(K, {Mom = "cry", Sam = "stare"}) end,
		run = function(K, S_) cue(K, S_, "Mom", 0.5, nil, nil, "holdup") end,
		beats = CAM[29]}, AFTER),
	[30] = L({
		setup = function(K, S_) stageT(K, {at = {Mom = {PORCH, S(22, 10)}, Sam = {S(26.4, 24), PORCH}}}); faces(K, {Mom = "cry", Sam = "stare"}) end,
		run = function(K, S_) walk(K, S_, 0.1, "Sam", S(25.9, 29.5), 8); S_.at(0.8, function() K.turn("Sam", S(23, 21)); K.turn("Mom", S(25, 21)) end); cue(K, S_, "Sam", 0.9, nil, "stare", "reach"); cue(K, S_, "Mom", 0.9, nil, "cry", "reach") end,
		beats = CAM[30]}, AFTER),
	[31] = L({
		setup = function(K, S_) stageT(K, {at = {Leo = {S(52, 31.2), S(52, 8)}, Sam = {S(48, 20), LSTOOP}}, env = {"L"}}); faces(K, {Leo = "worried", Sam = "stare"}) end,
		run = function(K, S_) cue(K, S_, "Leo", 0.6, nil, "uhoh", "reach"); cue(K, S_, "Sam", 3.2, "disagree", "stare") end,
		beats = CAM[31]}, UNEASY),
	[32] = L({beat = "dialogue",
		setup = function(K, S_) stageT(K, {at = {Pell = {S(-5, 9), S(-5, -30)}}, van = -14}); K.face("Pell", "laugh", 0) end,
		run = function(K, S_) cue(K, S_, "Pell", 0.4, "wave", "laugh") end,
		beats = CAM[32]}, UNEASY),
	[33] = L({beat = "ending",
		setup = function(K, S_) stageT(K, {at = {Sam = {S(0, 14), S(0, -10)}}}); K.face("Sam", "stare", 0); K.pose("Sam", "stiff", 0.1) end,
		run = function(K, S_) cue(K, S_, "Sam", 2.0, "tilt", "stare") end,
		beats = CAM[33]}, UNEASY),
}

-- every quoted line: the speaker's mouth follows the voice (lip-sync clips from quotes.py)
for line, quotes in pairs(TALK) do
	local spec = SPEC[line]
	local run0 = spec.run
	spec.run = function(K, S_)
		for _, q in ipairs(quotes) do S_.at(q[2], function() if K.actor(q[1]) then K.talk(q[1], q[3], q[4]) end end) end
		if run0 then run0(K, S_) end
	end
end
return SPEC
