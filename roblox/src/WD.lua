-- "Hundred Words" props (ReplicatedStorage.WD). Built at runtime in workspace.FX.WD by the server (no new light objects).
--   WD.reset()                      remove every prop (focus marks stay)
--   WD.tag(actor, text, color)      the word counter on an actor's chest (floating pill); WD.tagText(actor, text) changes the number
--   WD.well(pos, o)                 old stone well (ring 5.2 wide, 3.4 tall), broken cover, post + crossbeam; o.cover = "broken"|"none"
--   WD.hand(pos, on)                Leo's tiny hand on the rim; WD.knock(pos, n) knocks it up and down
--   WD.rope(a, b)                   a coil / line of rope on the ground (a to b); WD.ropeSlack(on)
--   WD.mill(pos, lookAt)            old mill facade backdrop (wood walls, a wheel, a door)
--   WD.board(pos, lookAt, text)     a plain sign board on a post (the chain count)
local V3, C3 = Vector3.new, Color3.fromRGB
local WD = {}

local function folder()
	local fx = workspace:FindFirstChild("FX") or Instance.new("Folder", workspace)
	local f = fx:FindFirstChild("WD")
	if not f then f = Instance.new("Folder"); f.Name = "WD"; f.Parent = fx end
	return f
end
local function part(parent, name, size, cf, color, mat, shape)
	local p = Instance.new("Part"); p.Name = name; p.Anchored = true; p.CanCollide = false; p.Size = size; p.CFrame = cf; p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic; p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = parent; return p
end
local function cyl(parent, name, d, h, cf, color, mat) return part(parent, name, V3(h, d, d), cf * CFrame.Angles(0, 0, math.pi / 2), color, mat, Enum.PartType.Cylinder) end
local function mark(parent, name, pos, size)   -- hidden focus mark; marks persist across lines
	local old = parent:FindFirstChild(name)
	if old then old:PivotTo(CFrame.new(pos)); return old end
	local m = Instance.new("Model"); m.Name = name; m.Parent = parent
	local p = part(m, "P", size or V3(0.2, 0.2, 0.2), CFrame.new(pos), C3(255, 255, 255)); p.Transparency = 1; p.CanQuery = false; p.CastShadow = false
	m.PrimaryPart = p; return m
end
local function face(cf, lookAt) local p = cf.Position; return CFrame.lookAt(p, V3(lookAt.X, p.Y, lookAt.Z)) end

function WD.reset()
	local f = workspace:FindFirstChild("FX") and workspace.FX:FindFirstChild("WD")
	if f then for _, d in ipairs(f:GetChildren()) do if not d.Name:match("^FM_WD_") then d:Destroy() end end end
	for _, m in ipairs(workspace.Cast:GetChildren()) do
		for _, d in ipairs(m:GetDescendants()) do if d.Name == "WD_Tag" then d:Destroy() end end
	end
end

-- the counter: a dark pill with a big number floating at the chest (never on a wrist: wrist tags overlapped in wide shots)
function WD.tag(name, text, color)
	local m = workspace.Cast:FindFirstChild(name); if not m then return end
	local torso = m:FindFirstChild("UpperTorso") or m:FindFirstChild("Torso"); if not torso then return end
	local old = torso:FindFirstChild("WD_Tag"); if old then old:Destroy() end
	if not text then return end
	mark(folder(), "FM_WD_" .. name, torso.Position + V3(0, 0.2, 0), V3(3.2, 3.0, 0.2))
	local bb = Instance.new("BillboardGui"); bb.Name = "WD_Tag"; bb.Size = UDim2.fromOffset(150, 70); bb.StudsOffset = V3(0, 0.3, 2.2)
	bb.AlwaysOnTop = false; bb.LightInfluence = 0; bb.MaxDistance = 90; bb.Adornee = torso; bb.Parent = torso
	local f = Instance.new("Frame"); f.Size = UDim2.fromScale(1, 1); f.BackgroundColor3 = C3(34, 36, 44); f.BackgroundTransparency = 0.05; f.Parent = bb
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0.3, 0); c.Parent = f
	local s = Instance.new("UIStroke"); s.Thickness = 3; s.Color = color or C3(120, 220, 255); s.Parent = f
	local t = Instance.new("TextLabel"); t.Name = "T"; t.Size = UDim2.fromScale(0.92, 0.8); t.Position = UDim2.fromScale(0.04, 0.1); t.BackgroundTransparency = 1
	t.TextScaled = true; t.Font = Enum.Font.GothamBlack; t.TextColor3 = color or C3(120, 220, 255); t.Text = text; t.Parent = f
end
function WD.tagText(name, text)
	local m = workspace.Cast:FindFirstChild(name); if not m then return end
	for _, d in ipairs(m:GetDescendants()) do if d.Name == "WD_Tag" then local t = d:FindFirstChild("T", true); if t then t.Text = text end end end
end

-- well: pos = ground point. Ring top 3.4. Inside is dark. The cover is two broken planks leaning in.
function WD.well(pos, o)
	o = o or {}
	local f = folder(); local m = Instance.new("Model"); m.Name = "WD_Well"; m.Parent = f
	local cf = CFrame.new(pos)
	local stone = C3(128, 124, 116)
	for i = 1, 14 do   -- a ring of stones
		local a = (i / 14) * math.pi * 2
		local st = part(m, "Stone" .. i, V3(1.35, 3.4, 1.15), cf * CFrame.new(math.cos(a) * 2.35, 1.7, math.sin(a) * 2.35) * CFrame.Angles(0, -a, 0),
			(i % 2 == 0) and stone or C3(110, 106, 100), Enum.Material.Cobblestone)
		st.CanCollide = true
	end
	cyl(m, "Hole", 3.9, 0.1, cf * CFrame.new(0, 3.2, 0), C3(8, 8, 10), Enum.Material.SmoothPlastic)   -- a dark disc just under the rim
	cyl(m, "Floor", 4.6, 0.3, cf * CFrame.new(0, 0.2, 0), C3(60, 56, 50), Enum.Material.Slate)
	-- post + crossbeam (the rope ties here)
	part(m, "PostR", V3(0.5, 6.4, 0.5), cf * CFrame.new(3.1, 3.2, 0), C3(98, 70, 46), Enum.Material.Wood)
	part(m, "Arm", V3(1.2, 0.4, 0.4), cf * CFrame.new(2.5, 6.0, 0), C3(98, 70, 46), Enum.Material.Wood)
	if o.cover ~= "none" then   -- broken planks
		part(m, "Plank1", V3(3.4, 0.22, 0.9), cf * CFrame.new(-1.4, 3.7, 1.4) * CFrame.Angles(math.rad(8), math.rad(22), math.rad(-14)), C3(150, 112, 78), Enum.Material.WoodPlanks)
		part(m, "Plank2", V3(3.0, 0.22, 0.9), cf * CFrame.new(1.2, 3.5, -1.5) * CFrame.Angles(math.rad(-6), math.rad(-30), math.rad(10)), C3(138, 100, 70), Enum.Material.WoodPlanks)
		part(m, "Plank3", V3(2.0, 0.22, 0.8), cf * CFrame.new(0.2, 3.62, 0.3) * CFrame.Angles(math.rad(14), math.rad(60), math.rad(-6)), C3(150, 112, 78), Enum.Material.WoodPlanks)
	end
	mark(f, "FM_WD_Well", pos + V3(0, 3.0, 0), V3(5.4, 5, 0.2))
	mark(f, "FM_WD_Hole", pos + V3(0, 3.4, 0), V3(3.6, 0.2, 3.6))
	mark(f, "FM_WD_Post", pos + V3(3.1, 5.4, 0))
	return m
end

-- a tiny hand + forearm on the rim (Leo), pos = rim point
function WD.hand(pos, on)
	local f = folder(); local old = f:FindFirstChild("WD_Hand"); if old then old:Destroy() end
	if not on then return end
	local m = Instance.new("Model"); m.Name = "WD_Hand"; m.Parent = f
	local skin = C3(234, 184, 146)
	part(m, "Arm", V3(0.45, 1.5, 0.45), CFrame.new(pos + V3(0, 0.55, 0)) * CFrame.Angles(math.rad(-20), 0, 0), skin)
	part(m, "Fist", V3(0.55, 0.5, 0.55), CFrame.new(pos + V3(0, 1.4, 0.3)), skin)
	m.PrimaryPart = m.Arm; return m
end
function WD.knock(pos, n)
	local m = folder():FindFirstChild("WD_Hand"); if not m then return end
	for i = 1, n or 3 do
		m:PivotTo(m:GetPivot() * CFrame.new(0, 0.35, 0)); task.wait(0.12); m:PivotTo(m:GetPivot() * CFrame.new(0, -0.35, 0)); task.wait(0.28)
	end
end

-- rope on the ground from a to b (a thin tan cylinder per segment, drooping slightly); WD.rope(a, b, true) lifts it taut at hand height
function WD.rope(a, b, taut)
	local f = folder(); local old = f:FindFirstChild("WD_Rope"); if old then old:Destroy() end
	local m = Instance.new("Model"); m.Name = "WD_Rope"; m.Parent = f
	local n = 14; local last = a
	for i = 1, n do
		local t = i / n
		local p = a:Lerp(b, t) + V3(0, taut and 3.2 - 2.6 * t or 0.35, 0) + V3(0, taut and -math.sin(t * math.pi) * 0.15 or 0, 0)
		local len = (p - last).Magnitude
		if len > 0.05 then
			part(m, "Seg" .. i, V3(0.22, 0.22, len + 0.05), CFrame.lookAt((last + p) / 2, p), C3(196, 160, 104), Enum.Material.Fabric)
		end
		last = p
	end
	mark(f, "FM_WD_Rope", (a + b) / 2 + V3(0, 1, 0)); return m
end

function WD.mill(pos, lookAt)   -- backdrop: wood building 26 wide, 18 tall, big door, a wheel on the side
	local f = folder(); local cf = face(CFrame.new(pos), lookAt)
	local m = Instance.new("Model"); m.Name = "WD_Mill"; m.Parent = f
	part(m, "Wall", V3(26, 18, 1.2), cf * CFrame.new(0, 9, 0), C3(142, 104, 72), Enum.Material.WoodPlanks)
	part(m, "Roof", V3(28, 1, 10), cf * CFrame.new(0, 18.4, 3) * CFrame.Angles(math.rad(-14), 0, 0), C3(86, 64, 52), Enum.Material.Wood)
	part(m, "Door", V3(5, 8, 0.3), cf * CFrame.new(-4, 4, -0.7), C3(84, 60, 44), Enum.Material.Wood)
	part(m, "WinFrame", V3(3.6, 3.6, 0.3), cf * CFrame.new(6, 10, -0.7), C3(70, 52, 40), Enum.Material.Wood)
	part(m, "WinGlass", V3(3.0, 3.0, 0.2), cf * CFrame.new(6, 10, -0.8), C3(40, 46, 54), Enum.Material.Glass)
	local wc = cf * CFrame.new(11.8, 7, -2.4)   -- the wheel, on the right end
	cyl(m, "Wheel", 9.5, 0.7, wc * CFrame.Angles(0, math.pi / 2, 0), C3(96, 70, 48), Enum.Material.Wood)
	for i = 0, 5 do part(m, "Spoke" .. i, V3(0.4, 9.2, 0.5), wc * CFrame.Angles(0, 0, math.rad(i * 30)) * CFrame.new(0, 0, -0.1), C3(70, 50, 36), Enum.Material.Wood) end
	m.PrimaryPart = m.Wall; return m
end

function WD.board(pos, lookAt, text, nm)   -- sign board on two legs; pos = ground point; nm = a second board's name (e.g. "Clock")
	nm = nm or "Board"
	local f = folder(); local old = f:FindFirstChild("WD_" .. nm); if old then old:Destroy() end
	local cf = face(CFrame.new(pos), lookAt)
	local m = Instance.new("Model"); m.Name = "WD_" .. nm; m.Parent = f
	part(m, "LegL", V3(0.4, 5, 0.4), cf * CFrame.new(-2.4, 2.5, 0), C3(98, 70, 46), Enum.Material.Wood)
	part(m, "LegR", V3(0.4, 5, 0.4), cf * CFrame.new(2.4, 2.5, 0), C3(98, 70, 46), Enum.Material.Wood)
	local b = part(m, "Face", V3(6.4, 3.2, 0.3), cf * CFrame.new(0, 5.4, 0), C3(244, 238, 222), Enum.Material.SmoothPlastic)
	local sg = Instance.new("SurfaceGui"); sg.Name = "Gui"; sg.Face = Enum.NormalId.Front; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 60; sg.LightInfluence = 0.6; sg.Parent = b
	local t = Instance.new("TextLabel"); t.Name = "T"; t.Size = UDim2.fromScale(0.94, 0.8); t.Position = UDim2.fromScale(0.03, 0.1); t.BackgroundTransparency = 1
	t.TextScaled = true; t.Font = Enum.Font.GothamBlack; t.TextColor3 = C3(30, 30, 40); t.Text = text or ""; t.Parent = sg
	mark(f, "FM_WD_" .. nm, (cf * CFrame.new(0, 5.4, -0.3)).Position, V3(6.6, 3.4, 0.2)); return m
end
function WD.boardText(text, nm) local m = folder():FindFirstChild("WD_" .. (nm or "Board")); if m then local t = m:FindFirstChild("T", true); if t then t.Text = text end end end

-- a coil of rope welded to an actor's shoulder (Mr. Grey), or hung on the well post (name = nil, pos = post point)
local function coil(parent, cf)
	for i = 0, 3 do cyl(parent, "Ring" .. i, 2.0 - i * 0.05, 0.28, cf * CFrame.new(0, i * 0.3, 0) * CFrame.Angles(0, 0, math.pi / 2), C3(196, 160, 104), Enum.Material.Fabric) end
end
function WD.shoulderRope(name, on)
	local m = workspace.Cast:FindFirstChild(name); local r = m and (m:FindFirstChild("UpperTorso") or m:FindFirstChild("HumanoidRootPart")); if not r then return end
	local f = folder(); local old = f:FindFirstChild("WD_Shoulder"); if old then old:Destroy() end
	if not on then return end
	local mm = Instance.new("Model"); mm.Name = "WD_Shoulder"; mm.Parent = f
	coil(mm, r.CFrame * CFrame.new(-1.15, 0.6, 0.1) * CFrame.Angles(math.rad(10), 0, math.rad(18)) * CFrame.new(0, -0.5, 0))
	for _, p in ipairs(mm:GetChildren()) do p.Anchored = false; p.Massless = true; local w = Instance.new("WeldConstraint"); w.Part0 = r; w.Part1 = p; w.Parent = p end
end
function WD.postRope(pos, on)   -- the rope hangs coiled on the well post
	local f = folder(); local old = f:FindFirstChild("WD_PostRope"); if old then old:Destroy() end
	if not on then return end
	local mm = Instance.new("Model"); mm.Name = "WD_PostRope"; mm.Parent = f
	coil(mm, CFrame.new(pos + V3(0, 3.0, -0.5)) * CFrame.Angles(math.pi / 2, 0, 0) * CFrame.new(0, -0.5, 0))
end

return WD
