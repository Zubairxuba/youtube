-- B3S: motion for the Keep Climbing stair (set B3C). CLIENT ONLY. A pure function of story time (stills and retakes match).
-- Rigs, key lists and the clock come from B3A. Story data: projects/keep-climbing/part1/Part.lua.
-- Stair coordinate q = steps up from the foot. The stair has travelled off(t) steps down; step k sits at q = k - off.
local RS = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local A3 = require(RS:WaitForChild("B3A"))
local C = require(RS:WaitForChild("B3C"))
local T = require(RS:WaitForChild("Timeline"))
local V3, CF, C3, rad, sin = Vector3.new, CFrame.new, Color3.fromRGB, math.rad, math.sin
local function ang(x, y, z) return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0)) end
local RUN, RISE, N = C.RUN, C.RISE, C.N
local SL = math.atan(RISE / RUN)
local B = {t = 0}
local story, root

-- feet point of stair coordinate q
function B.at(q, x, h) return C.at(x or 0, q * RISE + (h or 0), (q + 0.5) * RUN) end

---------------------------------------------------------------- how far the stair has travelled
local speed -- story.speed = {{t, v}} in steps a second, linear between keys
local function off(t)
	local d, a = 0, speed[1]
	for i = 2, #speed do
		local b = speed[i]
		if t <= a[1] then return d end
		local e = math.min(t, b[1])
		if b[1] > a[1] then
			local ve = a[2] + (b[2] - a[2]) * (e - a[1]) / (b[1] - a[1])
			d += (a[2] + ve) / 2 * (e - a[1])
		end
		a = b
	end
	return d + math.max(0, t - a[1]) * a[2]
end
local function vel(t) return (off(t + 0.02) - off(t - 0.02)) / 0.04 end
B.off, B.vel = off, vel
function B.setSpeed(keys) speed = keys end
-- a climber rides its step down, then hops up to the next; h0 = when in the cycle this one hops
local function hop(u, h0)
	local k = math.clamp((u - h0) / (1 - h0), 0, 1)
	return k * k * (3 - 2 * k)
end

---------------------------------------------------------------- the stair, wheels and roller
local steps, spin = {}, {}
local function setupMachine()
	for _, m in ipairs(root.Steps:GetChildren()) do
		local i = m:GetAttribute("I")
		local bits = {}
		for _, p in ipairs(m:GetChildren()) do bits[#bits + 1] = {p, p.CFrame - V3(0, i * RISE, i * RUN)} end
		steps[#steps + 1] = {i = i, bits = bits}
	end
	local function turner(model, rate, axis)
		local centre = model.PrimaryPart.Position
		local bits = {}
		for _, p in ipairs(model:GetDescendants()) do if p:IsA("BasePart") then bits[#bits + 1] = {p, p.CFrame - centre} end end
		spin[#spin + 1] = {centre = centre, bits = bits, rate = rate, axis = axis}
	end
	turner(root.Machine.WheelL, 0.55, "z"); turner(root.Machine.WheelR, -0.55, "z"); turner(root.Machine.Roller, -1.5, "x")
end
local function machine(o)
	for _, s in ipairs(steps) do
		local p = ((s.i - o + 1) % (N + 1)) - 1
		local d = V3(0, p * RISE, p * RUN)
		for _, b in ipairs(s.bits) do A3.put(b[1], b[2] + d) end
	end
	for _, s in ipairs(spin) do
		local a = o * s.rate
		local R = s.axis == "z" and CFrame.Angles(0, 0, a) or CFrame.Angles(a, 0, 0)
		for _, b in ipairs(s.bits) do A3.put(b[1], CF(s.centre) * R * b[2]) end
	end
end

---------------------------------------------------------------- heroes (B3A rigs, placed on the stair)
-- keys: i (step), x, yaw (0 = facing up), lie (1 = on the back, -1 = face down), h,
-- from: >= 0 riding the stair since then; -1 climbing or standing on a step; -2 held in place
local function place(f, step, key)
	local t = B.t
	local o = off(t)
	local q = f("i")
	local from = key.from or -1
	local lift = f("h") or 0
	if from >= 0 then
		local o0 = off(from)
		q = key.i - (o0 % 1) - (o - o0) -- the sitting step itself, never a blend toward the next key
	elseif from > -2 then
		local u = o % 1
		local run = f("walk") or 0
		if run > 0 then -- a third of a step, so a close face does not bob out of frame
			q = q - 0.35 * (u - hop(u, 0.55))
			lift += math.abs(step) * 0.12
		else
			q -= u
		end
	end
	q = math.max(q, f("min") or 0.2)
	local yaw, lie = f("yaw") or 0, f("lie") or 0
	local feet = B.at(q, f("x"), lift + 1.1 * math.abs(lie))
	local tip = rad(90) * lie + SL * math.cos(rad(yaw)) * math.abs(lie)
	return CFrame.lookAt(feet, feet + V3(0, 0, 1)) * ang(0, yaw) * CFrame.Angles(tip, 0, 0)
end

---------------------------------------------------------------- the crowd
local crowd = {}
local function member(m)
	local row = m:GetAttribute("Row")
	local list, minY = {}, 1e9
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then list[#list + 1] = d; minY = math.min(minY, d.Position.Y - d.Size.Y / 2) end
	end
	local hrp = m:FindFirstChild("HumanoidRootPart")
	local at = hrp and hrp.Position or m:GetBoundingBox().Position
	local feet = V3(at.X, minY, at.Z)
	local F = CFrame.lookAt(feet, feet + V3(0, 0, 1))
	local r = Random.new(row * 131 + math.floor(at.X * 7))
	local c = {row = row, x = at.X - C.O.X, h0 = r:NextNumber(0.45, 0.75), side = r:NextInteger(0, 1) * 2 - 1, delay = r:NextNumber(0, 0.25), bits = {}}
	local hips = {}
	for _, side in ipairs({"Left", "Right"}) do
		local up = m:FindFirstChild(side .. "UpperLeg")
		if up then hips[side] = up.Position + V3(0, up.Size.Y / 2, 0) end
	end
	local legs = 0
	for _, d in ipairs(list) do
		local side
		if d.Name:match("^Left.*Leg$") or d.Name == "LeftFoot" then side = 1
		elseif d.Name:match("^Right.*Leg$") or d.Name == "RightFoot" then side = -1
		elseif not hrp and math.abs(d.Size.X - 0.95) < 0.01 then legs += 1; side = legs == 1 and 1 or -1 end
		if side then
			local hip = hips[side == 1 and "Left" or "Right"] or (d.Position + d.CFrame.UpVector * d.Size.Y / 2)
			local H = F.Rotation + hip
			c.bits[#c.bits + 1] = {d, H:ToObjectSpace(d.CFrame), F:ToObjectSpace(H), side}
		else
			c.bits[#c.bits + 1] = {d, F:ToObjectSpace(d.CFrame)}
		end
	end
	return c
end
local function march(t, o)
	local wave = story.wave -- {time the first row sits, seconds per row}
	local u = o % 1
	local v = math.min(vel(t), 3.5)
	local run = math.clamp((v - 1.3) / 1.5, 0, 1)
	for _, c in ipairs(crowd) do
		local sitAt = wave[1] + (c.row - 3) * wave[2] + c.delay
		local sit = math.clamp((t - sitAt) / 0.35, 0, 1)
		local q, up = c.row - u, 0
		if sit > 0 then
			local o0 = off(sitAt)
			q = c.row - (o0 % 1) - (o - o0)
		else
			up = hop(u, c.h0)
			q += up
		end
		q = math.max(q, 1.2)
		local feet = B.at(q, c.x, -1.55 * sit)
		local moving = math.min(v, 1)
		local lean = rad(-4 - 12 * run) * (1 - sit) + rad(8) * sit
		local body = CFrame.lookAt(feet, feet + V3(0, 0, 1)) * ang(0, 180 * sit) * CFrame.Angles(lean, 0, 0)
		local lift = sin(math.pi * up) * moving * (1 - sit)
		local away = story.clearEdge
		if t >= away and c.x > -1 and c.row < 17 then body += V3(0, -300, 0) end -- room for the meadow shots
		for _, b in ipairs(c.bits) do
			if b[4] then
				local a = rad(55) * lift * (b[4] == c.side and 1 or -0.15) + rad(86) * sit
				A3.put(b[1], body * b[3] * CFrame.Angles(a, 0, 0) * b[2])
			else
				A3.put(b[1], body * b[2])
			end
		end
	end
end

---------------------------------------------------------------- Grandpa's big shoes and the lace
local shoes, lace, loose = {}, nil, nil
local function block(name, size, color, mat)
	local p = Instance.new("Part"); p.Name = name; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Size = size; p.Color = color; p.Material = mat or Enum.Material.SmoothPlastic; p.Parent = workspace
	return p
end
local function setupShoes()
	for _, side in ipairs({"Left", "Right"}) do
		shoes[side] = {block("Shoe", V3(1.5, 0.75, 2.2), C3(128, 74, 36), Enum.Material.Fabric), block("Sole", V3(1.65, 0.28, 2.35), C3(40, 28, 22))}
	end
	lace = block("Lace", V3(0.3, 0.3, 1), C3(250, 250, 244), Enum.Material.Neon)
	loose = block("LaceEnd", V3(0.3, 0.3, 1), C3(250, 250, 244), Enum.Material.Neon)
end
local function cord(p, a, b)
	local d = (b - a).Magnitude
	p.Size = V3(0.3, 0.3, math.max(d, 0.05))
	A3.put(p, CFrame.lookAt((a + b) / 2, b))
end
local function shoe(t)
	local r = A3.rigs.Grandpa
	local feet = {}
	for side, parts in pairs(shoes) do
		local foot = r.world[r.m[side .. "Foot"]]
		A3.put(parts[1], foot * CF(0, 0.12, -0.45))
		A3.put(parts[2], foot * CF(0, -0.28, -0.45))
		feet[side] = foot * CF(0, 0.45, -1.2)
	end
	local from = feet.Right.Position
	local teeth = C.at(from.X - C.O.X - 1, 1.6, -1.2)
	local tie, bite = story.lace[1], story.lace[2]
	if t >= tie and t < bite then
		local reach = math.clamp((t - tie) / 0.8, 0, 1)
		cord(lace, from, from:Lerp(teeth, reach))
		cord(loose, from, from + V3(0.8, -0.3, -0.4))
	elseif t >= bite then
		local reel = math.clamp((t - bite) / 0.45, 0, 1)
		cord(loose, from, from + V3(0.3, -1.1 + sin(t * 30) * 0.3 * (1 - reel), -0.5)) -- the stub left on his shoe
		local tail = teeth + V3(0, 0, 0)
		local head = from:Lerp(tail, 0.2 + 0.8 * reel) + V3(0, 3 * sin(math.pi * reel), 0)
		if reel < 1 then cord(lace, head, tail) else A3.put(lace, CF(0, -500, 0)) end
	else
		A3.put(lace, CF(0, -500, 0))
		cord(loose, from, from + V3(0.5, -0.2, -0.4))
	end
end

---------------------------------------------------------------- the crate that shows the rule, and sparks at the roller
local crate, planks, sparks = nil, {}, nil
local function setupCrate()
	crate = block("Crate", V3(3.4, 3.4, 3.4), C3(176, 122, 66), Enum.Material.WoodPlanks)
	for i = 1, 10 do planks[i] = block("Plank", V3(0.5, 3, 0.9), C3(190, 136, 76), Enum.Material.Wood) end
	local a = block("Sparks", V3(30, 0.5, 1), C3(0, 0, 0)); a.Transparency = 1; a.CFrame = CF(C.at(0, 2.2, -1.5))
	sparks = Instance.new("ParticleEmitter")
	sparks.Color = ColorSequence.new(C3(255, 220, 90), C3(255, 90, 20)); sparks.LightEmission = 1; sparks.LightInfluence = 0
	sparks.Size = NumberSequence.new(0.45, 0.1); sparks.Lifetime = NumberRange.new(0.25, 0.6); sparks.Speed = NumberRange.new(14, 30)
	sparks.SpreadAngle = Vector2.new(60, 60); sparks.Acceleration = V3(0, -50, 0); sparks.Rate = 0; sparks.Parent = a
end
local function props(t, o)
	local k = story.crate -- {x, burst time}
	local dt = t - k[2]
	if dt < 0 then
		local q = 0.35 + off(k[2]) - o
		A3.put(crate, CF(B.at(q, k[1], 1.7)) * CFrame.Angles(0, rad(20), 0))
	else
		A3.put(crate, CF(0, -500, 0))
	end
	for i, p in ipairs(planks) do
		if dt >= 0 and dt < 1.2 then
			local d = V3((i - 5.5) * 1.7, 11 + (i % 3) * 4, 3 + (i % 4) * 2.5)
			A3.put(p, CF(B.at(0.35, k[1], 2) + d * dt + V3(0, -22 * dt * dt, 0)) * CFrame.Angles(dt * (4 + i), dt * i, i))
		else
			A3.put(p, CF(0, -500 - i * 5, 0))
		end
	end
	local rate = vel(t) > 2.4 and 45 or 0
	for _, w in ipairs(story.sparks) do if t >= w[1] and t < w[1] + w[2] then rate = 260 end end
	sparks.Rate = rate
end

---------------------------------------------------------------- smoke, light, meadow, sign
local smokers, sign, swaps = {}, nil, {}
local shownClear, shownMeadow = -1, nil
local function scenery(t)
	local c = A3.val(story.clear, t, "c")
	local v = vel(t)
	for _, e in ipairs(smokers) do e[1].Rate = e[2] * math.clamp(0.6 + 0.35 * v, 0.4, 1.8) * (1 - c) end
	if math.abs(c - shownClear) > 0.01 or (c == 0 or c == 1) and c ~= shownClear then
		shownClear = c
		C.mix(c)
		Lighting:SetAttribute("Fill", 0.6 - 0.35 * c)
		for _, e in ipairs(smokers) do
			local keys = {}
			for _, k in ipairs(e[3].Keypoints) do keys[#keys + 1] = NumberSequenceKeypoint.new(k.Time, k.Value + (1 - k.Value) * math.min(1, c * 1.3)) end
			e[1].Transparency = NumberSequence.new(keys)
		end
	end
	local show = false
	for _, w in ipairs(story.meadow) do if t >= w[1] and t < w[2] then show = true end end
	if show ~= shownMeadow then -- parked far below until the smoke clears
		shownMeadow = show
		for _, s in ipairs(swaps) do
			local m, home, away, inClear = s[1], s[2], s[3], s[4]
			m:PivotTo(show == inClear and home or away)
		end
	end
	if sign then sign.Parent = t < story.signUntil and root or nil end
end

---------------------------------------------------------------- run
local function step()
	local raw = A3.now()
	workspace:SetAttribute("ClockT", raw) -- DirectorCam cuts on this same value
	local real = math.max(0, raw)
	local t = real
	-- the memory beat replays an earlier moment, greyed
	local m = story.memory
	local remember = real >= m[1] and real < m[2]
	if remember then t = m[3] + (real - m[1]) end
	if remember ~= B.remember then B.remember = remember; shownClear = -1 end
	B.t = t; A3.t = t
	local o = off(t)
	A3.begin()
	machine(o)
	local marks = {}
	for i, r in ipairs(A3.rigs.list) do
		local from = A3.mark()
		A3.drive(r, story.actors[r.m.Name], t, i * 2.1)
		marks[r.m.Name] = {from, A3.mark()}
	end
	-- a grip: move one whole figure so its hand is in the other's
	for _, g in ipairs(story.grips) do
		if t >= g[1] and t < g[2] then
			local a, b = A3.rigs[g[3]], A3.rigs[g[5]]
			local d = b.world[b.m[g[6]]].Position - a.world[a.m[g[4]]].Position
			A3.shift(marks[g[3]][1], marks[g[3]][2], d)
			for p, cf in pairs(a.world) do a.world[p] = cf + d end
		end
	end
	march(t, o)
	shoe(t)
	props(t, o)
	A3.flush()
	scenery(t)
	if remember then local cc = Lighting.ColorCorrection; cc.Saturation = -0.85; cc.Contrast = 0.05 end
	local a = 0.02
	for _, k in ipairs(story.shakes) do
		if real >= k[1] and real < k[1] + k[3] then a += k[2] * (1 - (real - k[1]) / k[3]) end
	end
	B.shake = V3(math.noise(t * 11, 1.5), math.noise(t * 11, 7.5), math.noise(t * 11, 3.5)) * a
end
function B.head(name) return A3.head(name) end
function B.hand(name, side) return A3.hand(name, side) end

function B.start(s)
	story = s
	speed = s.speed
	root = workspace:WaitForChild("Set"):WaitForChild("B3C", 30)
	assert(root, "B3S: workspace.Set.B3C is missing (build it in Edit)")
	task.wait(1)
	A3.setStory(s)
	A3.place = place
	A3.stepOf = function(t, phase) return sin(off(t) * math.pi + phase) end
	A3.prepare(s.clear)
	for name, keys in pairs(s.actors) do A3.prepare(keys); A3.snap(keys, T.beats) end
	for _, m in ipairs(root.Crew:GetChildren()) do
		if s.actors[m.Name] then A3.add(m)
		elseif m:GetAttribute("Row") then crowd[#crowd + 1] = member(m) end
	end
	for name in pairs(s.actors) do assert(A3.rigs[name], "B3S: no figure " .. name) end
	setupMachine(); setupShoes(); setupCrate()
	for _, d in ipairs(root.Smoke:GetDescendants()) do
		if d:IsA("ParticleEmitter") then smokers[#smokers + 1] = {d, d.Rate, d.Transparency} end
	end
	-- Smoke and Guard leave when the Meadow and Far arrive (B3C parks 3000 studs down)
	for _, v in ipairs({{"Meadow", true}, {"Far", true}, {"Guard", false}}) do
		local m = root[v[1]]
		local pivot = m:GetPivot()
		local parked = m:GetAttribute("Away") == true
		local home = parked and pivot + V3(0, 3000, 0) or pivot
		swaps[#swaps + 1] = {m, home, home + V3(0, -3000, 0), v[2]}
	end
	sign = root:FindFirstChild("Sign")
	for _, d in ipairs(root:GetDescendants()) do if d:IsA("BasePart") then d.CanQuery = false end end
	step()
	B.ready = true
	Run:BindToRenderStep("B3S", Enum.RenderPriority.Camera.Value, step)
	Run:BindToRenderStep("B3SFaces", Enum.RenderPriority.Camera.Value + 3, A3.edges)
	print(string.format("[B3S] ready: %d acted, %d crowd", #A3.rigs.list, #crowd))
end
return B
