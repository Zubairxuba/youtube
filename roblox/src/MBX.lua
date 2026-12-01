-- "The Mailbox Flag" set + helpers (ReplicatedStorage.MBX). Mailboxes are anchored models in Workspace.Set.Mailboxes; flag, door and stamp are animated by CFrame.
-- Build once in Edit:  require(MBX:Clone()).buildAll()   (idempotent: rebuilds Workspace.Set.Mailboxes)
local RunService = game:GetService("RunService")
local V3, C3 = Vector3.new, Color3.fromRGB
local MBX = {}

-- positions (studs). Birch Street near sidewalk x -56..-48 (top y 1.0), far sidewalk x ~ -88..-92. Boxes face the road.
MBX.SAM = V3(-49.0, 1.0, 12.5)      -- Sam's box (the old static Set.Mailbox is removed)
MBX.LEO = V3(-49.0, 1.0, -8.5)      -- Leo's box, 21 studs north = "ten steps"
MBX.OKA = V3(-49.0, 1.0, 86.0)      -- Mrs. Okafor checks her flag twice a day
MBX.ROW = {}                        -- stamped RETURN TO SENDER boxes, far sidewalk in front of the empty For-Sale house
for i, z in ipairs({52, 57, 62, 67, 72, 77}) do MBX.ROW[i] = V3(-91.0, 1.0, z) end

local function part(m, name, size, cf, color, mat, shape)
	local p = Instance.new("Part"); p.Name = name; p.Anchored = true; p.CanCollide = false; p.CanTouch = false; p.CastShadow = false
	p.Size = size; p.CFrame = cf; p.Color = color; p.Material = mat or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = m; return p
end

-- local frame of a mailbox: origin on the ground, front (the door) = -Z, flag side = +X
local DOORH = 3.4 + 0.1    -- body bottom y
local function doorCF(base, ang) return base * CFrame.new(0, DOORH, -1.5) * CFrame.Angles(-ang, 0, 0) * CFrame.new(0, 0.75, -0.06) end
local function flagCF(base, a) return base * CFrame.new(0.95, DOORH + 1.05, -0.7) * CFrame.Angles(a, 0, 0) end   -- a: 0 = up, pi/2 = down along the side

function MBX.build(name, pos, faceDir, color, o)
	o = o or {}
	local base = CFrame.lookAt(pos, pos + faceDir)
	local m = Instance.new("Model"); m.Name = "MB_" .. name
	part(m, "Post", V3(0.55, 3.5, 0.55), base * CFrame.new(0, 1.75, 0.3), C3(150, 108, 70), Enum.Material.Wood)
	local body = part(m, "Body", V3(1.7, 1.5, 3.0), base * CFrame.new(0, DOORH + 0.75, 0), color)
	part(m, "Roof", V3(3.0, 1.7, 1.7), base * CFrame.new(0, DOORH + 1.5, 0) * CFrame.Angles(0, math.pi / 2, 0), color, nil, Enum.PartType.Cylinder)
	local door = part(m, "Door", V3(1.7, 1.5, 0.12), doorCF(base, 0), color:Lerp(C3(255, 255, 255), 0.12))
	local dark = part(m, "Inside", V3(1.5, 1.3, 0.05), base * CFrame.new(0, DOORH + 0.75, -1.46), C3(18, 18, 24))   -- the dark hole when the door is open
	local arm = part(m, "FlagArm", V3(0.16, 1.5, 0.16), flagCF(base, 0) * CFrame.new(0, 0.75, 0), C3(235, 40, 40))
	local plate = part(m, "FlagPlate", V3(0.14, 0.6, 0.85), flagCF(base, 0) * CFrame.new(0, 1.35, -0.35), C3(235, 40, 40))
	-- red stamp on the door (RETURN TO SENDER): a SurfaceGui text, hidden until MBX.stamp(name, true)
	local g = Instance.new("SurfaceGui"); g.Name = "StampGui"; g.Face = Enum.NormalId.Front; g.CanvasSize = Vector2.new(340, 300); g.LightInfluence = 0; g.Parent = door
	local t = Instance.new("TextLabel"); t.Name = "Stamp"; t.Size = UDim2.fromScale(1, 1); t.BackgroundTransparency = 1; t.Font = Enum.Font.GothamBlack
	t.Text = "RETURN\nTO\nSENDER"; t.TextColor3 = C3(214, 24, 24); t.TextScaled = true; t.Rotation = -8; t.TextTransparency = o.stamped and 0 or 1; t.Parent = g
	local s = Instance.new("UIStroke"); s.Color = C3(214, 24, 24); s.Thickness = 3; s.Transparency = o.stamped and 0 or 1; s.Parent = t
	local bv = Instance.new("CFrameValue"); bv.Name = "Base"; bv.Value = base; bv.Parent = m
	m:SetAttribute("Door", 0); m:SetAttribute("Flag", o.flagUp and 0 or math.pi / 2); MBX.applyDoor(m, 0); MBX.applyFlag(m, o.flagUp and 0 or math.pi / 2)
	m.PrimaryPart = body
	m.Parent = workspace.Set:FindFirstChild("Mailboxes") or (function() local f = Instance.new("Folder"); f.Name = "Mailboxes"; f.Parent = workspace.Set; return f end)()
	return m
end

function MBX.applyDoor(m, ang)
	local base = m.Base.Value
	m.Door.CFrame = doorCF(base, ang)
	m.Inside.Transparency = ang > 0.05 and 0 or 1
	m:SetAttribute("Door", ang)
end
function MBX.applyFlag(m, a)
	local base = m.Base.Value
	m.FlagArm.CFrame = flagCF(base, a) * CFrame.new(0, 0.75, 0)
	m.FlagPlate.CFrame = flagCF(base, a) * CFrame.new(0, 1.35, -0.35)
	m:SetAttribute("Flag", a)
end

function MBX.buildAll()
	local sw = workspace.Set
	local old = sw:FindFirstChild("Mailboxes"); if old then old:Destroy() end
	local oldBox = sw:FindFirstChild("Mailbox"); if oldBox then oldBox:Destroy() end   -- the static blue one
	MBX.build("Sam", MBX.SAM, V3(-1, 0, 0), C3(52, 104, 190))
	MBX.build("Leo", MBX.LEO, V3(-1, 0, 0), C3(70, 160, 90))
	MBX.build("Okafor", MBX.OKA, V3(-1, 0, 0), C3(236, 190, 60))
	local cols = {C3(120, 130, 150), C3(150, 120, 110), C3(110, 140, 130), C3(140, 135, 110), C3(125, 125, 150), C3(145, 125, 135)}
	for i, p in ipairs(MBX.ROW) do MBX.build("Row" .. i, p, V3(1, 0, 0), cols[i], {stamped = true}) end
end

-- ---------------------------------------------------------------- animation (call from a Server part; anchored CFrame tweens)
local function tween(dur, fn)
	if not dur or dur <= 0 then fn(1); return end
	task.spawn(function()
		local t0 = os.clock()
		while true do
			local u = math.clamp((os.clock() - t0) / dur, 0, 1); fn(u * u * (3 - 2 * u))
			if u >= 1 then break end
			RunService.Heartbeat:Wait()
		end
	end)
end
local function box(name) return workspace.Set.Mailboxes:FindFirstChild("MB_" .. name) end
MBX.box = box

function MBX.flag(name, up, dur)   -- up = true: flag snaps up
	local m = box(name); if not m then return end
	local a0, a1 = m:GetAttribute("Flag"), up and 0 or math.pi / 2
	tween(dur or 0.25, function(u) MBX.applyFlag(m, a0 + (a1 - a0) * u) end)
end
function MBX.door(name, open, dur)   -- open = true: the little door swings down (~100 degrees)
	local m = box(name); if not m then return end
	local a0, a1 = m:GetAttribute("Door"), open and math.rad(100) or 0
	tween(dur or 0.3, function(u) MBX.applyDoor(m, a0 + (a1 - a0) * u) end)
end
function MBX.stamp(name, on, dur)   -- the red stamp blooms on the lid
	local m = box(name); if not m then return end
	local t = m.Door.StampGui.Stamp
	tween(dur or 0.2, function(u) local v = on and (1 - u) or u; t.TextTransparency = v; t.UIStroke.Transparency = v end)
end
function MBX.reset()   -- every line starts clean: doors shut, flags down, only the row stamped
	for _, m in ipairs(workspace.Set.Mailboxes:GetChildren()) do
		MBX.applyDoor(m, 0); MBX.applyFlag(m, math.pi / 2)
		local stamped = m.Name:sub(1, 6) == "MB_Row"
		m.Door.StampGui.Stamp.TextTransparency = stamped and 0 or 1; m.Door.StampGui.Stamp.UIStroke.Transparency = stamped and 0 or 1
	end
end

-- the pale arm: a long thin limb from the open box to a target (a function returning a world position), with a hand. Pass dur to grow; call :pull() to tighten.
function MBX.arm(name, targetFn, dur)
	local m = box(name); if not m then return end
	local FX = workspace:FindFirstChild("FX") or workspace
	local skin = C3(244, 234, 224)
	local a = part(FX, "PaleArm", V3(0.5, 0.5, 1), CFrame.new(), skin); a.Name = "PaleArm"
	local h = part(FX, "PaleHand", V3(0.9, 0.9, 0.9), CFrame.new(), skin, nil, Enum.PartType.Ball); h.Name = "PaleHand"
	local base = m.Base.Value
	local mouth = base * CFrame.new(0, DOORH + 0.75, -1.4)
	local R = {alive = true}
	local grow = 0
	tween(dur or 0.5, function(u) grow = u end)
	local con; con = RunService.Heartbeat:Connect(function()
		if not R.alive or not a.Parent then con:Disconnect(); return end
		local tgt = targetFn()
		local p0 = mouth.Position
		local th = workspace:GetAttribute("PaleArmPull") and 1.0 or 0.65   -- squeezing: the arm thickens
		local p1 = p0 + (tgt - p0) * grow
		local len = math.max(0.3, (p1 - p0).Magnitude)
		a.Size = V3(th, th, len); a.CFrame = CFrame.lookAt((p0 + p1) / 2, p1)
		h.Size = V3(th + 0.4, th + 0.4, th + 0.4); h.CFrame = CFrame.new(p1)
	end)
	function R.stop() R.alive = false; a:Destroy(); h:Destroy() end
	return R
end

-- small helpers shared by the part files
function MBX.cue(K, S, who, t, anim, face, say)
	S.at(math.max(0, t), function()
		if anim then K.anim(who, anim, 0.15) end
		if face then K.face(who, face, 0.25) end
		if say then K.talk(who, say) end
	end)
end
-- Mr. Hale's tongs: two thin grey bars welded to his right hand
function MBX.tongs(on)
	local hale = workspace.Cast:FindFirstChild("Hale"); if not hale then return end
	local old = hale:FindFirstChild("Tongs"); if old then old:Destroy() end
	if not on then return end
	local hand = hale:FindFirstChild("RightHand"); if not hand then return end
	local t = Instance.new("Model"); t.Name = "Tongs"
	for i, dx in ipairs({-0.12, 0.12}) do
		local b = Instance.new("Part"); b.Name = "Bar" .. i; b.Size = V3(0.1, 0.1, 2.8); b.Color = C3(190, 190, 200); b.Material = Enum.Material.Metal
		b.CanCollide = false; b.CanTouch = false; b.CanQuery = false; b.Massless = true; b.CastShadow = false
		b.CFrame = hand.CFrame * CFrame.new(dx, -0.2, -1.4); b.Parent = t
		local w = Instance.new("WeldConstraint"); w.Part0 = hand; w.Part1 = b; w.Parent = b
	end
	t.Parent = hale
end

return MBX
