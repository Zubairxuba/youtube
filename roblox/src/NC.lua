-- "Nine Candles" props (ReplicatedStorage.NC). Everything is built at runtime in workspace.FX.NC by the server (no new light objects:
-- candle flames are Neon parts, the window is a pale panel). Overcast, so nothing here glows except the nine flames.
--   NC.reset()                      remove every prop
--   NC.cake(pos, lit, opts)         round birthday cake on a small table standing on pos (ground point); lit = candles still burning (0-9)
--   NC.snuff(i)                     blow candle i out (flame off, smoke puff)
--   NC.tag(actor, text, on)         the floating year counter at an actor's left wrist
--   NC.fridge(pos, lookAt) / NC.photo(pos, lookAt, text)  kitchen props with text
--   NC.window(pos, lookAt)          pale grey window panel on a wall
--   NC.chair(pos, lookAt, color)    plain chair (Mr. Grey's chair, Grandpa's chair)
local V3, C3 = Vector3.new, Color3.fromRGB
local NC = {}
local RS = game:GetService("ReplicatedStorage")

local function folder()
	local fx = workspace:FindFirstChild("FX") or Instance.new("Folder", workspace)
	local f = fx:FindFirstChild("NC")
	if not f then f = Instance.new("Folder"); f.Name = "NC"; f.Parent = fx end
	return f
end
local function part(parent, name, size, cf, color, mat, shape)
	local p = Instance.new("Part"); p.Name = name; p.Anchored = true; p.CanCollide = false; p.Size = size; p.CFrame = cf; p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic; p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = parent; return p
end
local function cyl(parent, name, d, h, cf, color, mat) return part(parent, name, V3(h, d, d), cf * CFrame.Angles(0, 0, math.pi / 2), color, mat, Enum.PartType.Cylinder) end
local function mark(parent, name, pos, size)   -- hidden focus mark (Model + transparent part, optional size) for insert shots
	-- marks PERSIST across lines (the camera plans a line's first insert before the server stages it; DirectorCam only re-plans a plan that exists)
	local old = parent:FindFirstChild(name)
	if old then old:PivotTo(CFrame.new(pos)); return old end
	local m = Instance.new("Model"); m.Name = name; m.Parent = parent
	local p = part(m, "P", size or V3(0.2, 0.2, 0.2), CFrame.new(pos), C3(255, 255, 255)); p.Transparency = 1; p.CanQuery = false; p.CastShadow = false
	m.PrimaryPart = p; return m
end
local function gui(p, face, ppu)
	local sg = Instance.new("SurfaceGui"); sg.Name = "Gui"; sg.Face = face or Enum.NormalId.Front; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = ppu or 60; sg.LightInfluence = 0.6; sg.Parent = p; return sg
end
local function label(sg, text, color, font, y, h)
	local t = Instance.new("TextLabel"); t.Name = "T"; t.Size = UDim2.fromScale(0.94, h or 1); t.Position = UDim2.fromScale(0.03, y or 0)
	t.BackgroundTransparency = 1; t.TextScaled = true; t.Font = font or Enum.Font.GothamBold; t.TextColor3 = color or C3(40, 40, 48); t.Text = text; t.Parent = sg
	return t
end
local function face(cf, lookAt)   -- cframe at p looking toward lookAt, flat on the ground plane
	local p = cf.Position; return CFrame.lookAt(p, V3(lookAt.X, p.Y, lookAt.Z))
end

function NC.reset()
	local f = workspace:FindFirstChild("FX") and workspace.FX:FindFirstChild("NC")
	if f then for _, d in ipairs(f:GetChildren()) do if not d.Name:match("^FM_NC_") then d:Destroy() end end end
	for _, m in ipairs(workspace.Cast:GetChildren()) do
		for _, d in ipairs(m:GetDescendants()) do if d.Name == "NC_Tag" then d:Destroy() end end
	end
end

-- table 4.6 wide, 2.7 tall; cake 1.1 tall in three layers; nine candles in a ring on the top layer
local CAKE_Y = 2.7
function NC.cake(pos, lit, opts)
	opts = opts or {}
	local f = folder()
	local m = Instance.new("Model"); m.Name = "NC_Cake"; m.Parent = f
	local cf = CFrame.new(pos)
	if not opts.noTable then
		part(m, "TableTop", V3(4.6, 0.3, 3.6), cf * CFrame.new(0, 2.55, 0), C3(150, 112, 78), Enum.Material.WoodPlanks)
		for _, sx in ipairs({-1, 1}) do for _, sz in ipairs({-1, 1}) do part(m, "Leg", V3(0.3, 2.4, 0.3), cf * CFrame.new(sx * 2.0, 1.2, sz * 1.5), C3(112, 82, 58), Enum.Material.Wood) end end
		part(m, "Cloth", V3(4.7, 0.06, 3.7), cf * CFrame.new(0, 2.72, 0), C3(236, 232, 224), Enum.Material.Fabric)
	end
	local y0 = opts.noTable and 0 or CAKE_Y + 0.05
	cyl(m, "Plate", 3.3, 0.12, cf * CFrame.new(0, y0 + 0.06, 0), C3(232, 232, 238), Enum.Material.Marble)
	cyl(m, "Tier1", 2.9, 0.55, cf * CFrame.new(0, y0 + 0.4, 0), C3(244, 214, 180), Enum.Material.SmoothPlastic)
	cyl(m, "Icing1", 3.0, 0.14, cf * CFrame.new(0, y0 + 0.74, 0), C3(250, 246, 240), Enum.Material.SmoothPlastic)
	cyl(m, "Tier2", 2.1, 0.5, cf * CFrame.new(0, y0 + 1.06, 0), C3(236, 150, 164), Enum.Material.SmoothPlastic)
	cyl(m, "Icing2", 2.2, 0.12, cf * CFrame.new(0, y0 + 1.36, 0), C3(250, 246, 240), Enum.Material.SmoothPlastic)
	for i = 1, 9 do   -- candles on a ring, numbered left to right as the camera sees them (the camera sits on -z)
		local a = math.rad(200 - (i - 1) * 17.5)   -- an arc across the front of the top layer
		local x, z = math.cos(a) * 0.82, -math.sin(a) * 0.45
		local base = y0 + 1.42
		local colors = {C3(236, 88, 88), C3(88, 150, 236), C3(240, 200, 70), C3(110, 200, 130), C3(200, 120, 220)}
		local c = part(m, "Candle" .. i, V3(0.14, 0.62, 0.14), cf * CFrame.new(x, base + 0.31, z), colors[(i - 1) % 5 + 1])
		local fl = part(m, "Flame" .. i, V3(0.2, 0.34, 0.2), cf * CFrame.new(x, base + 0.78, z), C3(255, 170, 60), Enum.Material.Neon, Enum.PartType.Ball)
		fl.Name = "Flame" .. i; fl.Transparency = (i <= lit) and 0 or 1
		fl:SetAttribute("Lit", i <= lit)
		local pe = Instance.new("ParticleEmitter"); pe.Name = "Smoke"; pe.Enabled = false; pe.Rate = 0; pe.Lifetime = NumberRange.new(0.9, 1.6)
		pe.Speed = NumberRange.new(1.2, 2.2); pe.SpreadAngle = Vector2.new(14, 14); pe.Acceleration = V3(0, 1.2, 0); pe.Color = ColorSequence.new(C3(190, 190, 196))
		pe.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.18), NumberSequenceKeypoint.new(1, 0.7)})
		pe.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 1)}); pe.LightEmission = 0; pe.Parent = fl
	end
	mark(f, "FM_NC_Cake", pos + V3(0, y0 + 1.7, 0))
	mark(f, "FM_NC_Candles", pos + V3(0, y0 + 1.7, -0.35))
	return m
end

function NC.snuff(i)
	local f = folder(); local m = f:FindFirstChild("NC_Cake"); if not m then return end
	local fl = m:FindFirstChild("Flame" .. i); if not fl then return end
	fl.Transparency = 1; fl:SetAttribute("Lit", false)
	local pe = fl:FindFirstChild("Smoke"); if pe then pe:Emit(7) end
end
function NC.flames(on)   -- all nine on or off at once (smoke only when going out)
	local m = folder():FindFirstChild("NC_Cake"); if not m then return end
	for i = 1, 9 do
		local fl = m:FindFirstChild("Flame" .. i)
		if fl then fl.Transparency = on and 0 or 1; fl:SetAttribute("Lit", on) end
	end
end

-- the year counter on an actor's left wrist: a dark band + a floating pill with the number
function NC.tag(name, text, color)
	local m = workspace.Cast:FindFirstChild(name); if not m then return end
	local hand = m:FindFirstChild("LeftLowerArm") or m:FindFirstChild("LeftHand"); if not hand then return end
	local old = hand:FindFirstChild("NC_Tag"); if old then old:Destroy() end
	if not text then return end
	mark(folder(), "FM_NC_" .. name, hand.Position + V3(0, 1.9, 0), V3(3.2, 2.2, 0.2))   -- a wide mark: the insert shows the tag AND the chest, not a close block of forearm
	local bb = Instance.new("BillboardGui"); bb.Name = "NC_Tag"; bb.Size = UDim2.fromOffset(150, 70); bb.StudsOffset = V3(0, 1.7, 0)
	bb.AlwaysOnTop = false; bb.LightInfluence = 0; bb.MaxDistance = 90; bb.Adornee = hand; bb.Parent = hand
	local f = Instance.new("Frame"); f.Size = UDim2.fromScale(1, 1); f.BackgroundColor3 = C3(34, 36, 44); f.BackgroundTransparency = 0.05; f.Parent = bb
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0.3, 0); c.Parent = f
	local s = Instance.new("UIStroke"); s.Thickness = 3; s.Color = color or C3(255, 214, 120); s.Parent = f
	local t = Instance.new("TextLabel"); t.Name = "T"; t.Size = UDim2.fromScale(0.92, 0.8); t.Position = UDim2.fromScale(0.04, 0.1); t.BackgroundTransparency = 1
	t.TextScaled = true; t.Font = Enum.Font.GothamBlack; t.TextColor3 = color or C3(255, 214, 120); t.Text = text; t.Parent = f
end
function NC.tagText(name, text)
	local m = workspace.Cast:FindFirstChild(name); if not m then return end
	for _, d in ipairs(m:GetDescendants()) do if d.Name == "NC_Tag" then local t = d:FindFirstChild("T", true); if t then t.Text = text end end end
end

function NC.window(pos, lookAt, w, h)
	local f = folder(); local cf = face(CFrame.new(pos), lookAt)
	part(f, "Frame", V3((w or 5) + 0.5, (h or 4.5) + 0.5, 0.3), cf, C3(240, 238, 232))
	local g = part(f, "Pane", V3(w or 5, h or 4.5, 0.2), cf * CFrame.new(0, 0, -0.06), C3(214, 220, 228), Enum.Material.SmoothPlastic)
	g.CastShadow = false
	for _, s in ipairs({-1, 1}) do part(f, "Bar", V3(0.18, h or 4.5, 0.22), cf * CFrame.new(0, 0, -0.1), C3(240, 238, 232)); break end
	part(f, "BarH", V3(w or 5, 0.18, 0.22), cf * CFrame.new(0, 0, -0.1), C3(240, 238, 232))
end

function NC.fridge(pos, lookAt, text)   -- pos = floor point; 3.2 wide, 7 tall; the rule poster is on its door
	local f = folder(); local cf = face(CFrame.new(pos), lookAt)
	part(f, "Fridge", V3(3.4, 7.2, 2.8), cf * CFrame.new(0, 3.6, 0), C3(226, 230, 234), Enum.Material.Metal)
	part(f, "Handle", V3(0.2, 2.2, 0.3), cf * CFrame.new(1.3, 4.6, -1.5), C3(120, 124, 130), Enum.Material.Metal)
	local p = part(f, "Poster", V3(2.4, 3.0, 0.08), cf * CFrame.new(-0.1, 4.2, -1.43), C3(252, 248, 236), Enum.Material.SmoothPlastic)
	local sg = gui(p, Enum.NormalId.Front, 70)
	label(sg, "THE RULE", C3(168, 40, 52), Enum.Font.GothamBlack, 0.04, 0.2)
	label(sg, text or "Splits evenly between everyone in the room.", C3(36, 36, 44), Enum.Font.GothamBold, 0.28, 0.66)
	mark(f, "FM_NC_Poster", (cf * CFrame.new(-0.1, 4.2, -1.43)).Position)
	return p
end

function NC.photo(pos, lookAt, text)   -- a framed photo standing on a table: caption + Grandpa's wrist number
	local f = folder(); local cf = face(CFrame.new(pos), lookAt)
	part(f, "Frame", V3(2.2, 1.7, 0.18), cf * CFrame.new(0, 0.95, 0) * CFrame.Angles(math.rad(-12), 0, 0), C3(120, 84, 56), Enum.Material.Wood)
	local p = part(f, "Pic", V3(1.9, 1.4, 0.1), cf * CFrame.new(0, 0.95, -0.07) * CFrame.Angles(math.rad(-12), 0, 0), C3(236, 232, 222))
	local sg = gui(p, Enum.NormalId.Front, 80)
	label(sg, "LAST YEAR", C3(80, 80, 90), Enum.Font.GothamBold, 0.06, 0.24)
	label(sg, text or "15", C3(168, 40, 52), Enum.Font.GothamBlack, 0.3, 0.64)
	mark(f, "FM_NC_Photo", (cf * CFrame.new(0, 0.95, -0.2)).Position)
end

function NC.chair(pos, lookAt, color)   -- seat top 1.9, back behind (toward the opposite of lookAt)
	local f = folder(); local cf = face(CFrame.new(pos), lookAt); color = color or C3(112, 150, 190)
	part(f, "Seat", V3(1.8, 0.22, 1.8), cf * CFrame.new(0, 1.9, 0), color)
	part(f, "Back", V3(1.8, 1.8, 0.2), cf * CFrame.new(0, 2.9, 0.9), color)
	for _, sx in ipairs({-1, 1}) do for _, sz in ipairs({-1, 1}) do part(f, "Leg", V3(0.18, 1.8, 0.18), cf * CFrame.new(sx * 0.7, 0.9, sz * 0.7), C3(70, 60, 56)) end end
end

function NC.clock(pos, text)   -- a freestanding street clock: post + round face; text on the face
	local f = folder(); local old = f:FindFirstChild("NC_Clock"); if old then old:Destroy() end
	local m = Instance.new("Model"); m.Name = "NC_Clock"; m.Parent = f
	local cf = CFrame.lookAt(pos, pos + V3(0, 0, 10))   -- Front (-Z) toward +z: the square's camera side
	part(m, "Post", V3(0.5, 9, 0.5), cf * CFrame.new(0, 4.5, 0), C3(54, 56, 64), Enum.Material.Metal)
	local face = part(m, "Face", V3(3.6, 3.6, 0.5), cf * CFrame.new(0, 10.4, 0), C3(246, 244, 236), Enum.Material.SmoothPlastic)
	local sg = gui(face, Enum.NormalId.Front, 60); label(sg, text or "11:50", C3(30, 30, 38), Enum.Font.GothamBlack, 0.2, 0.6)
	part(m, "Rim", V3(3.9, 3.9, 0.4), cf * CFrame.new(0, 10.4, 0.05), C3(54, 56, 64), Enum.Material.Metal)
	mark(f, "FM_NC_Clock", pos + V3(0, 10.4, 0), V3(5.6, 5.6, 0.2)); return m
end
function NC.clockText(text) local m = folder():FindFirstChild("NC_Clock"); if m then local t = m:FindFirstChild("T", true); if t then t.Text = text end end end

function NC.tub(name)   -- an ice cream tub carried at the belly (pose "carry"), welded to the actor's root
	local m = workspace.Cast:FindFirstChild(name); local r = m and m:FindFirstChild("HumanoidRootPart"); if not r then return end
	local f = folder()
	local b = part(f, "NC_Tub", V3(2.0, 1.1, 1.4), r.CFrame * CFrame.new(0, -0.3, -1.6), C3(246, 246, 250), Enum.Material.SmoothPlastic)
	b.CanCollide = false; b.Massless = true
	local sg = gui(b, Enum.NormalId.Front, 70); label(sg, "ICE CREAM", C3(200, 60, 100), Enum.Font.GothamBlack, 0.1, 0.8)
	local w = Instance.new("WeldConstraint"); w.Part0 = r; w.Part1 = b; b.Anchored = false; w.Parent = b
end

return NC
