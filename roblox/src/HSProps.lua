-- "Every Secret Gets Heavier By The Hour" props, built at RUNTIME into workspace.FX by the Part (K.clearFX removes them each line).
-- weigher(): the villain (rises through the floor). arm(), spike(), dog(), crack(), scale(), chair(), sign().
local RS = game:GetService("ReplicatedStorage")
local IA = require(RS:WaitForChild("IAProps"))
local P, text = IA.P, IA.text
local M = {}
local V3, C3, CF, CFA = Vector3.new, Color3.fromRGB, CFrame.new, CFrame.Angles
local WHITE, STEEL, GREY, DARK, RED = C3(238, 236, 228), C3(176, 180, 190), C3(120, 122, 128), C3(16, 14, 18), C3(214, 30, 34)
local UP = CFA(0, 0, math.pi / 2)   -- a cylinder standing upright
local DISC = CFA(0, math.pi / 2, 0)   -- a cylinder facing -Z

-- base = floor point CFrame, front = -Z. rig.up = head centre above the floor (<= -2.4 hides it), rig.tilt (rad, + looks up),
-- rig.grin (-1..1), rig.swing (rad), rig.val = the number on the face
function M.weigher(base, parent)
	local m = Instance.new("Model"); m.Name = "Weigher"; m.Parent = parent or workspace.FX
	local parts = {}
	local function add(name, size, rel, color, mat, shape, kind)
		local p = P(m, name, size, CF(), color, mat, shape); parts[#parts + 1] = {p, rel, kind}; return p
	end
	add("Rim", V3(0.8, 3.7, 3.7), DISC, STEEL, Enum.Material.Metal, Enum.PartType.Cylinder)
	add("Face", V3(0.2, 3.25, 3.25), CF(0, 0, -0.42) * DISC, WHITE, nil, Enum.PartType.Cylinder)
	local plate = add("Num", V3(1.7, 0.85, 0.04), CF(0, 0.78, -0.54), WHITE)
	local label = text(plate, Enum.NormalId.Front, "20", DARK, 80)
	for i = 0, 10 do
		local a = math.rad(200 - i * 22)
		add("Tick", V3(i > 7 and 0.3 or 0.07, i > 7 and 0.34 or 0.26, 0.04), CF(math.cos(a) * 1.42, math.sin(a) * 1.42, -0.54) * CFA(0, 0, a - math.pi / 2), i > 7 and RED or DARK)
	end
	for _, s in ipairs({-1, 1}) do
		add("Eye", V3(0.34, 0.5, 0.1), CF(s * 0.62, 0.06, -0.55), DARK)
		add("Glint", V3(0.1, 0.1, 0.04), CF(s * 0.62, 0.14, -0.62), C3(255, 80, 70), Enum.Material.Neon)
		add("Mouth", V3(1.15, 0.13, 0.08), CF(), RED, Enum.Material.Neon, nil, s)
	end
	add("Hub", V3(0.16, 0.34, 0.34), CF(0, -0.75, -0.6) * DISC, RED, nil, Enum.PartType.Cylinder, "hub")
	add("Neck", V3(3.4, 1.3, 1.3), CF(0, -3.2, 0) * UP, GREY, nil, Enum.PartType.Cylinder)
	local hole = P(m, "Hole", V3(0.04, 4.4, 4.4), base * CF(0, 0.03, 0) * UP, DARK, nil, Enum.PartType.Cylinder); hole.CastShadow = false
	local rig = {m = m, base = base, up = 1.9, tilt = 0.25, grin = 0.5, swing = 0, val = "20", hole = hole}
	function rig.head() return rig.base * CF(0, rig.up, 0) * CFA(rig.tilt, 0, 0) end
	function rig.facePos() return rig.head():PointToWorldSpace(V3(0, 0, -0.6)) end
	function rig.apply()
		local h = rig.head()
		for _, q in ipairs(parts) do
			local p, rel, k = q[1], q[2], q[3]
			if k == 1 or k == -1 then   -- the two halves of the needle mouth, hinged at the hub
				local a = rig.grin * 0.42
				rel = CF(0, -0.75, -0.58) * CFA(0, 0, rig.swing + k * a) * CF(k * 0.55, 0, 0)
			end
			p.CFrame = h * rel
		end
		label.Text = rig.val
	end
	rig.apply()
	return rig
end

-- a long grey arm from `a` (under the floor) to the hand at `b`
function M.arm(parent)
	local m = Instance.new("Model"); m.Name = "Arm"; m.Parent = parent or workspace.FX
	local up = P(m, "Upper", V3(1, 0.75, 0.75), CF(), GREY, nil, Enum.PartType.Cylinder)
	local lo = P(m, "Lower", V3(1, 0.6, 0.6), CF(), GREY, nil, Enum.PartType.Cylinder)
	local elbow = P(m, "Elbow", V3(0.9, 0.9, 0.9), CF(), STEEL, Enum.Material.Metal, Enum.PartType.Ball)
	local palm = P(m, "Palm", V3(1.3, 0.55, 1.1), CF(), GREY)
	local fingers = {}
	for i = 1, 4 do fingers[i] = P(m, "Finger", V3(0.28, 0.28, 1.1), CF(), GREY) end
	local rig = {m = m, grip = V3()}
	local function seg(p, a, b, d)
		local l = (b - a).Magnitude
		p.Size = V3(math.max(0.05, l), d, d); p.CFrame = CFrame.lookAt((a + b) / 2, b) * DISC
	end
	function rig.set(a, b, curl)   -- curl 0 = open hand, 1 = closed round what it holds
		rig.grip = b
		local mid = a:Lerp(b, 0.5) + V3(0, 0.9, 0)
		seg(up, a, mid, 0.75); seg(lo, mid, b, 0.6); elbow.CFrame = CF(mid)
		local f = CFrame.lookAt(b, b + (b - mid).Unit)
		palm.CFrame = f
		for i = 1, 4 do
			local x = (i - 2.5) * 0.34
			fingers[i].CFrame = f * CF(x, 0, -0.55) * CFA(-(curl or 0) * 1.5, 0, 0) * CF(0, 0, -0.45)
		end
	end
	return rig
end

-- the red needle poking up through the boards: set(height, direction it leans toward, lean rad)
function M.spike(pos, parent)
	local m = Instance.new("Model"); m.Name = "Spike"; m.Parent = parent or workspace.FX
	local shaft = P(m, "Shaft", V3(0.24, 1, 0.24), CF(pos), RED, Enum.Material.Neon)
	local tip = P(m, "Tip", V3(0.42, 0.42, 0.42), CF(pos), RED, Enum.Material.Neon)
	P(m, "Hole", V3(0.04, 1.3, 1.3), CF(pos + V3(0, 0.03, 0)) * UP, DARK, nil, Enum.PartType.Cylinder)
	local rig = {m = m, pos = pos, h = 0.1, dir = V3(1, 0, 0), lean = 0}
	function rig.apply()
		local d = V3(rig.dir.X, 0, rig.dir.Z).Unit
		local axis = (V3(0, 1, 0) * math.cos(rig.lean) + d * math.sin(rig.lean)).Unit
		local top = rig.pos + axis * rig.h
		shaft.Size = V3(0.24, math.max(0.05, rig.h), 0.24)
		shaft.CFrame = CFrame.lookAt(rig.pos + axis * rig.h / 2, top) * CFA(-math.pi / 2, 0, 0)
		tip.CFrame = shaft.CFrame * CF(0, rig.h / 2, 0) * CFA(math.pi / 4, 0, math.pi / 4)
	end
	function rig.needleTip() return tip.Position end
	rig.apply()
	return rig
end

-- jagged dark cracks on a floor around `c`
function M.crack(c, n, len, seed, parent)
	local m = Instance.new("Model"); m.Name = "Crack"; m.Parent = parent or workspace.FX
	local rng = Random.new(seed or 3)
	for i = 1, n do
		local a = i / n * math.pi * 2 + rng:NextNumber()
		local p0 = c
		for j = 1, 3 do
			a += rng:NextNumber() - 0.5
			local p1 = p0 + V3(math.cos(a), 0, math.sin(a)) * (len / 3)
			P(m, "C", V3(0.16 - j * 0.035, 0.03, (p1 - p0).Magnitude + 0.05), CFrame.lookAt((p0 + p1) / 2 + V3(0, 0.02, 0), p1 + V3(0, 0.02, 0)), DARK).CastShadow = false
			p0 = p1
		end
	end
	return m
end

-- a bathroom scale on the floor; cf = floor point, the readout stands at its front and faces -Z
function M.scale(cf, str, parent)
	P(parent or workspace.FX, "ScaleBase", V3(2.2, 0.3, 2.0), cf * CF(0, 0.15, 0), STEEL, Enum.Material.Metal)
	local top = P(parent or workspace.FX, "ScaleRead", V3(1.5, 0.85, 0.1), cf * CF(0, 0.62, -1.08) * CFA(0.45, 0, 0), WHITE)
	top.CastShadow = false
	return text(top, Enum.NormalId.Front, str, DARK, 80)
end

function M.chair(cf, color, parent)   -- cf = floor point, back toward +Z of cf; seat top 2.0
	local m = Instance.new("Model"); m.Name = "Chair"; m.Parent = parent or workspace.FX
	local seat = P(m, "Seat", V3(2, 0.25, 2), cf * CF(0, 1.875, 0), color or C3(110, 150, 190))
	P(m, "Back", V3(2, 1.8, 0.2), cf * CF(0, 2.9, 1), color or C3(110, 150, 190))
	for _, sx in ipairs({-1, 1}) do for _, sz in ipairs({-1, 1}) do P(m, "Leg", V3(0.22, 1.75, 0.22), cf * CF(sx * 0.8, 0.875, sz * 0.8), C3(120, 86, 60)) end end
	m.PrimaryPart = seat
	return m
end

-- the rule: three separate plates, facing -Z of cf (cf = centre of the middle plate)
function M.sign(cf, w, h, parent)
	for i, s in ipairs({"EVERY SECRET", "GETS HEAVIER", "BY THE HOUR"}) do
		local p = P(parent or workspace.FX, "Rule" .. i, V3(w, h, 0.12), cf * CF(0, (2 - i) * (h + 0.05), 0), C3(250, 240, 214))
		p.CastShadow = false
		text(p, Enum.NormalId.Front, s, C3(120, 22, 20), 90)
	end
end

-- Pepper: cf = floor point, front = -Z
function M.dog(cf, parent)
	local m = Instance.new("Model"); m.Name = "Pepper"; m.Parent = parent or workspace.FX
	local BR, MUD, BLK = C3(168, 112, 66), C3(84, 58, 40), C3(24, 20, 20)
	local parts = {}
	local function add(size, rel, color, kind) local p = P(m, "D", size, cf * rel, color); parts[#parts + 1] = {p, rel, kind} return p end
	add(V3(1.0, 0.8, 1.6), CF(0, 0.85, 0), BR)
	add(V3(0.95, 0.9, 0.85), CF(0, 1.45, -1.0), BR)
	add(V3(0.5, 0.42, 0.45), CF(0, 1.28, -1.55), C3(206, 160, 110))
	add(V3(0.24, 0.18, 0.1), CF(0, 1.4, -1.8), BLK)
	add(V3(0.3, 0.1, 0.12), CF(0, 1.02, -1.74), C3(230, 110, 130))
	for _, s in ipairs({-1, 1}) do
		add(V3(0.15, 0.17, 0.06), CF(s * 0.24, 1.62, -1.45), BLK)
		add(V3(0.25, 0.65, 0.35), CF(s * 0.58, 1.45, -0.85), MUD)
		for _, z in ipairs({-0.55, 0.55}) do add(V3(0.3, 0.55, 0.3), CF(s * 0.32, 0.27, z), BR) end
	end
	add(V3(0.5, 0.05, 0.6), CF(0.2, 1.27, 0.2), MUD); add(V3(0.05, 0.35, 0.5), CF(-0.51, 0.85, -0.2), MUD); add(V3(0.35, 0.25, 0.05), CF(-0.2, 1.75, -1.43), MUD)
	add(V3(0.18, 0.18, 0.9), CF(0, 1.35, 1.1), BR, "tail")
	local rig = {m = m, cf = cf, t = 0}
	function rig.apply()
		for _, q in ipairs(parts) do
			local rel = q[2]
			if q[3] == "tail" then rel = CF(0, 1.05, 0.8) * CFA(0.5, math.sin(rig.t * 14) * 0.6, 0) * CF(0, 0, 0.45) end
			q[1].CFrame = rig.cf * rel
		end
	end
	rig.apply()
	return rig
end

return M
