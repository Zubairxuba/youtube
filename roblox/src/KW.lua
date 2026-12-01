-- "Keep Walking" set (ReplicatedStorage.KW). Built once in Edit: require(KW).build() -> workspace.Set.KW.
-- One street along x (walkers go +x, camera on -z). The Edge is FIXED at the left (-x) end; the crowd drifts toward it. Origin z -1300.
-- The road pieces (dashes, seams, grates, a crack) carry BeltX0/BeltMin/BeltL attributes: the client (K.clientBelt) slides them toward -x.
local V3, C3, CF = Vector3.new, Color3.fromRGB, CFrame.new
local RS = game:GetService("ReplicatedStorage")
local MN = require(RS:WaitForChild("MN"))
local KW = {}
local O = V3(0, 0, -1300)
local function W(x, y, z) return O + V3(x, y, z) end
KW.W = W
KW.ROAD = 0.9          -- road top
KW.EDGEX = -140        -- x of the fog wall
local function S() return workspace.Set:FindFirstChild("KW") end
local function model(parent, name) local m = Instance.new("Model"); m.Name = name; m.Parent = parent; return m end
local function part(parent, name, size, cf, color, mat)
	local p = Instance.new("Part"); p.Name = name; p.Anchored = true; p.CanCollide = false; p.Size = size; p.CFrame = cf; p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic; p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth; p.Parent = parent; return p
end
local function box(m, name, w, h, d, x, y, z, color, mat) return part(m, name, V3(w, h, d), CF(W(x, y, z)), color, mat) end
local function ghost(p) p.CanQuery = false; p.CastShadow = false; return p end
local function text(p, str, color, ppu, bg, face)
	local sg = Instance.new("SurfaceGui"); sg.Face = face or Enum.NormalId.Front; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = ppu or 60; sg.LightInfluence = 0; sg.Parent = p
	local t = Instance.new("TextLabel"); t.Name = "T"; t.Size = UDim2.fromScale(1, 1); t.BackgroundTransparency = bg and 0 or 1; if bg then t.BackgroundColor3 = bg end
	t.TextScaled = true; t.Font = Enum.Font.GothamBlack; t.TextColor3 = color; t.Text = str; t.Parent = sg
	local pad = Instance.new("UIPadding"); pad.PaddingLeft = UDim.new(0.04, 0); pad.PaddingRight = UDim.new(0.04, 0); pad.PaddingTop = UDim.new(0.05, 0); pad.PaddingBottom = UDim.new(0.05, 0); pad.Parent = t
	return t
end
local function mark(m, name, w, h, d, x, y, z)
	local mm = model(m, name); local p = box(mm, "P", w, h, d, x, y, z, C3(255, 0, 255)); p.Transparency = 1; ghost(p); p.CanCollide = false; mm.PrimaryPart = p; return mm
end
local function belt(p, x0) p:SetAttribute("BeltX0", x0); p:SetAttribute("BeltMin", -150); p:SetAttribute("BeltL", 300); ghost(p) end

function KW.build()
	local set = workspace:FindFirstChild("Set")
	local old = set:FindFirstChild("KW"); if old then old:Destroy() end
	local m = model(set, "KW")
	local R = KW.ROAD
	-- ground + road base (static) + sidewalks
	local g = model(m, "Ground")
	local gr = box(g, "Grass", 420, 1.4, 260, 0, R - 0.7 - 0.1, 0, C3(74, 112, 58), Enum.Material.Grass); gr.CanCollide = true
	local base = box(g, "RoadBase", 300, 0.3, 24, 0, R - 0.15, 0, C3(46, 48, 54), Enum.Material.Asphalt); base.CanCollide = true
	for _, s in ipairs({-1, 1}) do
		local sw = box(g, "Walk", 300, 0.5, 6, 0, R - 0.25 + 0.0, s * 15, C3(168, 166, 160), Enum.Material.Concrete); sw.CanCollide = true
		box(g, "Curb", 300, 0.6, 0.5, 0, R - 0.1, s * 12.2, C3(190, 188, 182), Enum.Material.Concrete)
	end
	-- moving road pieces (client slides them toward -x)
	local mv = model(m, "Moving")
	for i = 0, 24 do                                        -- centre dashes every 12 studs
		belt(box(mv, "Dash", 5, 0.06, 0.5, -150 + i * 12 + 2.5, R + 0.04, 0, C3(235, 205, 90), Enum.Material.SmoothPlastic), -150 + i * 12 + 2.5)
	end
	for i = 0, 36 do                                        -- seams across the road every 8 studs, darker bands and a grate
		belt(box(mv, "Seam", 0.35, 0.05, 24, -150 + i * 8 + 4, R + 0.035, 0, C3(24, 24, 28), Enum.Material.SmoothPlastic), -150 + i * 8 + 4)
	end
	for i = 0, 5 do                                         -- manholes and a hand-painted arrow so the motion reads against the static houses
		belt(box(mv, "Manhole", 3, 0.07, 3, -150 + i * 50 + 20, R + 0.05, 6.5 - (i % 2) * 13, C3(78, 80, 84), Enum.Material.Metal), -150 + i * 50 + 20)
		belt(box(mv, "Arrow", 7, 0.07, 1.6, -150 + i * 50 + 38, R + 0.05, -3 + (i % 3) * 3, C3(240, 240, 240), Enum.Material.SmoothPlastic), -150 + i * 50 + 38)
	end
	-- houses (+z side only: the -z camera lane stays clear) and lamps on the sidewalk edge
	local hs = model(m, "Houses")
	local oldO = MN.O; MN.O = V3(0, 0.5, -1300)
	local xs = {-120, -86, -52, -18, 16, 50, 84}
	for i, x in ipairs(xs) do pcall(function() MN.house(hs, "H" .. i, x, 30, 1, 26 + (i % 3) * 3, 13, 14) end) end
	for i, x in ipairs({-100, -50, 0, 50}) do pcall(function() MN.lamp(hs, "Lamp" .. i, x, 13.5) end) end
	MN.O = oldO
	for _, d in ipairs(hs:GetDescendants()) do if d:IsA("BasePart") and d.Position.Y > 40 then d.CanQuery = false end end
	-- the Edge: a fixed black wall at the left end, and the dead end behind it (hidden until line 19)
	local e = model(m, "Edge")
	local fog = box(e, "FogWall", 8, 46, 70, KW.EDGEX, 23, 0, C3(4, 4, 8), Enum.Material.Neon); fog.Name = "FogWall"; fog.Color = C3(6, 6, 12); fog.CanCollide = false; fog.CanQuery = false
	local dust = Instance.new("ParticleEmitter"); dust.Rate = 40; dust.Lifetime = NumberRange.new(2, 3); dust.Speed = NumberRange.new(2, 5); dust.Size = NumberSequence.new(6); dust.Transparency = NumberSequence.new(0.6, 1)
	dust.Color = ColorSequence.new(C3(20, 20, 28)); dust.EmissionDirection = Enum.NormalId.Right; dust.SpreadAngle = Vector2.new(30, 30); dust.Parent = fog
	local de = model(e, "DeadEnd")
	box(de, "Bank", 30, 2, 40, KW.EDGEX - 12, R - 0.1, 0, C3(80, 118, 62), Enum.Material.Grass)
	local post = box(de, "Post", 0.4, 6, 0.4, KW.EDGEX + 3, R + 3, -5, C3(120, 90, 60), Enum.Material.Wood)
	local sgn = box(de, "Sign", 7, 3, 0.3, KW.EDGEX + 3, R + 5.2, -5, C3(235, 235, 235)); sgn.CFrame = sgn.CFrame * CFrame.Angles(0, math.rad(-90), 0)
	text(sgn, "DEAD END", C3(200, 30, 30), 60, C3(245, 245, 245), Enum.NormalId.Front); text(sgn, "DEAD END", C3(200, 30, 30), 60, C3(245, 245, 245), Enum.NormalId.Back)
	local daisy = model(de, "Daisy"); box(daisy, "Stem", 0.12, 1.2, 0.12, KW.EDGEX + 3, R + 0.6, -5.8, C3(70, 150, 60)); local fl = box(daisy, "Bloom", 0.7, 0.7, 0.15, KW.EDGEX + 3, R + 1.3, -5.8, C3(255, 255, 255), Enum.Material.SmoothPlastic)
	fl.Shape = Enum.PartType.Ball; local ctr = box(daisy, "Eye", 0.28, 0.28, 0.2, KW.EDGEX + 3, R + 1.3, -5.9, C3(255, 200, 40)); ctr.Shape = Enum.PartType.Ball
	for _, p in ipairs(de:GetDescendants()) do if p:IsA("BasePart") then p.Transparency = 1; for _, c in ipairs(p:GetChildren()) do if c:IsA("SurfaceGui") then c.Enabled = false end end end end
	-- banner across the street (shot 1: the rule as text) and the speed pole (insert target)
	local bn = model(m, "Banner")
	ghost(box(bn, "PostL", 0.6, 22, 0.6, -75, 11, -14, C3(90, 90, 96), Enum.Material.Metal)); box(bn, "PostR", 0.6, 22, 0.6, -75, 11, 14, C3(90, 90, 96), Enum.Material.Metal)
	local face = box(bn, "Face", 0.4, 6, 28, -75, 19, 0, C3(240, 232, 200)); text(face, "THE STREET MOVES AS FAST AS YOU.  DON'T FALL BEHIND.", C3(30, 30, 40), 40, C3(240, 232, 200), Enum.NormalId.Left); text(face, "THE STREET MOVES AS FAST AS YOU.  DON'T FALL BEHIND.", C3(30, 30, 40), 40, C3(240, 232, 200), Enum.NormalId.Right)
	local pole = model(m, "Pole")
	box(pole, "Mast", 0.5, 11, 0.5, -72, 5.5 + R, 13.2, C3(70, 72, 78), Enum.Material.Metal)
	local pb = box(pole, "Board", 0.5, 3.2, 5.4, -72, 9.6 + R, 13.2, C3(46, 52, 74)); pb.Orientation = V3(0, 0, 0)
	local pt = text(pb, "4 MPH", C3(255, 190, 40), 60, C3(46, 52, 74), Enum.NormalId.Right); pt.Name = "Speed"; pt.TextXAlignment = Enum.TextXAlignment.Center
	local pt2 = text(pb, "4 MPH", C3(255, 190, 40), 60, C3(46, 52, 74), Enum.NormalId.Left); pt2.Name = "Speed"; pt2.TextXAlignment = Enum.TextXAlignment.Center
	mark(m, "FM_KW_POLE", 5, 3, 5, -72, 9.6 + R, 13.2); mark(m, "FM_KW_BANNER", 28, 6, 2, -75, 19, 0); mark(m, "FM_KW_FOG", 8, 20, 30, KW.EDGEX + 6, 10, 0)
	mark(m, "FM_KW_SIGN", 8, 4, 4, KW.EDGEX + 4, R + 4, -5); mark(m, "FM_KW_CRACK", 3, 1, 3, -60, R, 2)
	return m
end

-- speed pole text follows the belt (call after K.belt.set; mph may be a number)
function KW.pole(mph)
	local pole = S() and S():FindFirstChild("Pole"); if not pole then return end
	for _, d in ipairs(pole:GetDescendants()) do if d:IsA("TextLabel") and d.Name == "Speed" then d.Text = tostring(mph) .. " MPH" end end
end
-- dead end revealed (line 19): fog off, sign + daisy + bank visible
function KW.reveal(on)
	local e = S().Edge
	e.FogWall.Transparency = on and 1 or 0; e.FogWall.ParticleEmitter.Enabled = not on
	for _, p in ipairs(e.DeadEnd:GetDescendants()) do
		if p:IsA("BasePart") then p.Transparency = on and 0 or 1; for _, c in ipairs(p:GetChildren()) do if c:IsA("SurfaceGui") then c.Enabled = on end end end
	end
end
-- Edit only: the Mayor (Hale + top hat + sash) and 38 walker extras W1..W38 in workspace.Cast (anchored, out of physics; they walk in place on the belt)
function KW.cast()
	local cast = workspace.Cast
	for _, n in ipairs({"Mayor"}) do local o = cast:FindFirstChild(n); if o then o:Destroy() end end
	for i = 1, 60 do local o = cast:FindFirstChild("W" .. i); if o then o:Destroy() end end
	local hale = game.ServerStorage.OldCast:FindFirstChild("Hale") or game.ServerStorage.OldCast.Dad
	local mayor = hale:Clone(); mayor.Name = "Mayor"; mayor.Parent = cast
	local head = mayor:FindFirstChild("Head")
	local hat = Instance.new("Part"); hat.Name = "TopHat"; hat.Size = V3(1.6, 1.7, 1.6); hat.Color = C3(20, 20, 24); hat.Material = Enum.Material.Fabric; hat.CanCollide = false; hat.Massless = true
	hat.CFrame = head.CFrame * CF(0, head.Size.Y / 2 + 0.7, 0); hat.Parent = mayor
	local brim = Instance.new("Part"); brim.Name = "Brim"; brim.Size = V3(2.5, 0.2, 2.5); brim.Color = C3(20, 20, 24); brim.CanCollide = false; brim.Massless = true
	brim.CFrame = head.CFrame * CF(0, head.Size.Y / 2 + 0.05, 0); brim.Parent = mayor
	for _, p in ipairs({hat, brim}) do local w = Instance.new("WeldConstraint"); w.Part0 = head; w.Part1 = p; w.Parent = p end
	local torso = mayor:FindFirstChild("UpperTorso") or mayor:FindFirstChild("Torso")
	if torso then local sash = Instance.new("Part"); sash.Name = "Sash"; sash.Size = V3(torso.Size.X + 0.12, 0.5, torso.Size.Z + 0.12); sash.Color = C3(200, 40, 40); sash.CanCollide = false; sash.Massless = true
		sash.CFrame = torso.CFrame * CF(0, 0.2, 0); sash.Parent = mayor; local w = Instance.new("WeldConstraint"); w.Part0 = torso; w.Part1 = sash; w.Parent = sash end
	local main = {Sam = true, Mom = true, Leo = true, Juno = true, Pip = true, LilBro = true, Grandpa = true, Grey = true, Mayor = true}
	local pool = {}
	for _, c in ipairs(cast:GetChildren()) do
		if not main[c.Name] and c:FindFirstChildOfClass("Shirt") and not c.Name:match("^Leo%d") and not c.Name:match("^Sam%d") and not c.Name:match("^Juno") and not c.Name:match("^W%d") then pool[#pool + 1] = c end
	end
	local ps = game:GetService("PhysicsService"); pcall(function() ps:RegisterCollisionGroup("KWCrowd") end); ps:CollisionGroupSetCollidable("KWCrowd", "Default", false)
	for i = 1, 38 do
		local c = pool[(i * 7) % #pool + 1]:Clone(); c.Name = "W" .. i
		for _, d in ipairs(c:GetDescendants()) do if d:IsA("BaseScript") then d:Destroy() end end
		c:FindFirstChildOfClass("Humanoid").DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		c.Parent = cast
		for _, d in ipairs(c:GetDescendants()) do if d:IsA("BasePart") then d.CollisionGroup = "KWCrowd" end end
	end
	return #pool
end
return KW
