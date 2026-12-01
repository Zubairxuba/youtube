-- "I'm Fine" sets + props (ReplicatedStorage.IF, 2026-11-27). Build once in Edit: require(IF).build() -> workspace.Set.IF
-- Bedroom (IF.B) and Mom's doorway (IF.H) are open rooms with a high invisible-to-camera ceiling; the kitchen is RC's (clock + plates added here);
-- the night street is MN's (porch lights, post clock, pajama crowd, gumball flood, branch, rain added here).
-- Every runtime function is called by the server (Part file) except IF.client() (gumball flood + crowd breathing).
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SS = game:GetService("ServerStorage")
local V3, C3, CF = Vector3.new, Color3.fromRGB, CFrame.new
local IF = {}
local FLOOR = 0.9
IF.B = V3(420, 0.5, 300)      -- bedroom centre
IF.H = V3(480, 0.5, 300)      -- hall + Mom's room centre
local KO = V3(80, 0.5, 100)   -- RC kitchen centre
local MNO = V3(0, 0.5, -250)  -- Birch Street centre

local function W(o, x, y, z) return V3(o.X + x, FLOOR + y, o.Z + z) end    -- y = studs above the floor
function IF.Bd(x, y, z) return W(IF.B, x, y or 0, z) end
function IF.Hl(x, y, z) return W(IF.H, x, y or 0, z) end
function IF.Kt(x, y, z) return W(KO, x, y or 0, z) end
function IF.St(x, y, z) return W(MNO, x, y or 0, z) end
function IF.S() return workspace.Set.IF end

local function part(parent, name, size, cf, color, mat, shape)
	local p = Instance.new("Part")
	p.Name = name; p.Anchored = true; p.CanCollide = false; p.CastShadow = true; p.Size = size
	if shape then p.Shape = shape end
	p.CFrame = typeof(cf) == "Vector3" and CF(cf) or cf; p.Color = color; p.Material = mat or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth; p.Parent = parent
	return p
end
local function model(parent, name) local m = Instance.new("Model"); m.Name = name; m.Parent = parent; return m end
local function text(p, face, str, color, font, pps)
	local g = Instance.new("SurfaceGui"); g.Face = face or Enum.NormalId.Front; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = pps or 80; g.LightInfluence = 0.6; g.Parent = p
	local t = Instance.new("TextLabel"); t.Name = "T"; t.Size = UDim2.fromScale(0.92, 0.9); t.Position = UDim2.fromScale(0.04, 0.05); t.BackgroundTransparency = 1
	t.TextScaled = true; t.TextWrapped = true; t.Text = str; t.Font = font or Enum.Font.GothamBlack; t.TextColor3 = color or C3(30, 30, 40); t.Parent = g
	return t
end
local function glow(p, color, bright, range)
	local l = Instance.new("PointLight"); l.Color = color; l.Brightness = bright; l.Range = range; l.Shadows = false; l.Parent = p; return l
end
-- hidden focus mark for inserts (FM_ names are unique across workspace.Set)
local function mark(parent, name, cf, size)
	local m = model(parent, name)
	local p = part(m, "P", size, cf, C3(255, 255, 255)); p.Transparency = 1; p.CanQuery = false; p.CastShadow = false
	m.PrimaryPart = p
	return m
end
local function room(parent, name, o, w, d, wall, floor)
	local m = model(parent, name)
	part(m, "Floor", V3(w, 0.4, d), W(o, 0, -0.2, 0), floor, Enum.Material.WoodPlanks).CanCollide = true
	local h = 34
	local c = part(m, "Ceiling", V3(w, 0.4, d), W(o, 0, h, 0), wall); c.CanQuery = false; c.CastShadow = false
	for _, s in ipairs({{"Back", w, 0.6, 0, d / 2}, {"Front", w, 0.6, 0, -d / 2}, {"Left", 0.6, d, -w / 2, 0}, {"Right", 0.6, d, w / 2, 0}}) do
		local p = part(m, "Wall" .. s[1], V3(s[2], h, s[3]), W(o, s[4], h / 2, s[5]), wall, Enum.Material.Fabric); p.CastShadow = false
	end
	return m
end
local function clockFace(parent, name, cf, w, h, str)
	local m = model(parent, name)
	part(m, "Body", V3(w + 0.4, h + 0.4, 0.3), cf, C3(40, 42, 56))
	local f = part(m, "Face", V3(w, h, 0.1), cf * CF(0, 0, -0.2), C3(250, 246, 232))
	local t = text(f, Enum.NormalId.Front, str, C3(190, 30, 40), Enum.Font.Code)
	t.Parent.LightInfluence = 0.2
	mark(m, "FM_" .. name, cf * CF(0, 0, -0.3), V3(w + 0.6, h + 0.6, 0.1))
	return m
end

local GUM = {C3(236, 70, 80), C3(255, 196, 40), C3(60, 170, 240), C3(90, 200, 90), C3(250, 120, 190), C3(250, 140, 40), C3(160, 110, 230)}
local function gumball(parent, pos, r, i)
	local p = part(parent, "G", V3(r * 2, r * 2, r * 2), pos, GUM[(i % #GUM) + 1], Enum.Material.SmoothPlastic, Enum.PartType.Ball)
	p.Reflectance = 0.08; p.CanQuery = false; p.CastShadow = false
	return p
end

------------------------------------------------------------------ bedroom
local function bedroom(set)
	local o = IF.B
	local m = room(set, "Bedroom", o, 30, 30, C3(120, 150, 196), C3(172, 130, 96))
	local WOOD = C3(150, 100, 66)
	-- bed along the back wall, high enough to see under it
	for _, x in ipairs({-9.6, -0.4}) do for _, z in ipairs({7.4, 12.2}) do part(m, "BedLeg", V3(0.5, 2.0, 0.5), W(o, x, 1.0, z), WOOD, Enum.Material.Wood) end end
	part(m, "BedFrame", V3(10, 0.4, 5.4), W(o, -5, 2.2, 9.8), WOOD, Enum.Material.Wood)
	part(m, "Mattress", V3(9.8, 0.8, 5.2), W(o, -5, 2.8, 9.8), C3(240, 240, 244), Enum.Material.Fabric)
	part(m, "Blanket", V3(6.6, 0.3, 5.4), W(o, -3.3, 3.3, 9.7), C3(214, 74, 66), Enum.Material.Fabric)
	part(m, "Pillow", V3(2.2, 0.6, 3.6), W(o, -8.4, 3.45, 10), C3(255, 252, 240), Enum.Material.Fabric)
	part(m, "Headboard", V3(0.5, 4.4, 5.6), W(o, -10.2, 2.6, 9.8), WOOD, Enum.Material.Wood)
	-- bedside table + lamp (the visible light source)
	part(m, "Table", V3(2.6, 2.6, 2.6), W(o, 2.4, 1.3, 11.4), WOOD, Enum.Material.Wood)
	part(m, "LampStem", V3(0.25, 1.2, 0.25), W(o, 2.9, 3.2, 12), C3(60, 60, 70), Enum.Material.Metal)
	local shade = part(m, "LampShade", V3(1.5, 1.1, 1.5), W(o, 2.9, 4.2, 12), C3(255, 214, 150), Enum.Material.Neon); shade.Transparency = 0.15
	glow(shade, C3(255, 206, 150), 0.9, 20)
	-- window with a night sky and a moon (back wall, right of the table)
	local win = model(m, "Window")
	part(win, "Glass", V3(6, 6, 0.2), W(o, 8.4, 6.6, 14.6), C3(26, 38, 84), Enum.Material.SmoothPlastic)
	part(win, "Moon", V3(0.1, 1.5, 1.5), CF(W(o, 9.8, 8.2, 14.45)) * CFrame.Angles(0, math.rad(90), 0), C3(246, 240, 210), Enum.Material.Neon, Enum.PartType.Cylinder)
	for _, b in ipairs({{6.5, 0.4, 0, 3.1}, {6.5, 0.4, 0, -3.1}, {0.4, 6.5, 3.1, 0}, {0.4, 6.5, -3.1, 0}, {0.2, 6, 0, 0}}) do
		part(win, "Frame", V3(b[1], b[2], 0.35), W(o, 8.4 + b[3], 6.6 + b[4], 14.4), C3(250, 250, 246))
	end
	for _, sx in ipairs({-4.2, 4.2}) do part(m, "Curtain", V3(1.8, 8.4, 0.5), W(o, 8.4 + sx, 6.2, 14.0), C3(240, 186, 80), Enum.Material.Fabric) end
	mark(m, "FM_BedWindow", CF(W(o, 8.4, 6.6, 14.2)), V3(6, 6, 0.2))
	-- wall clock, poster, shelf with toys, rug, desk by the front-left
	clockFace(m, "BedClock", CF(W(o, 1.6, 8.6, 14.4)), 3.4, 1.6, "9:00")
	local poster = part(m, "Poster", V3(3.2, 4.0, 0.15), W(o, -6.5, 7.6, 14.6), C3(40, 50, 90)); text(poster, Enum.NormalId.Front, "SPACE\nCADET", C3(250, 220, 90))
	part(m, "Shelf", V3(6, 0.3, 1.2), W(o, -12, 6.4, 14), WOOD, Enum.Material.Wood)
	for i = 1, 5 do part(m, "Toy", V3(0.8, 0.7 + (i % 3) * 0.35, 0.8), W(o, -14.4 + i * 0.95, 6.9 + (i % 3) * 0.17, 14), GUM[i + 1]) end
	local rug = part(m, "Rug", V3(0.12, 10, 10), CF(W(o, -1, 0.08, 1.5)) * CFrame.Angles(0, 0, math.rad(90)), C3(76, 150, 150), Enum.Material.Fabric, Enum.PartType.Cylinder); rug.CastShadow = false
	part(m, "Dresser", V3(2.4, 3.6, 5), W(o, 13.2, 1.8, 5), C3(236, 228, 210), Enum.Material.Wood)
	-- gumballs under the bed: ordered pool (the first ones sit front and centre)
	local pool = model(m, "Gums")
	local rng = Random.new(7)
	local first = {{-4.2, 6.4}, {-5.2, 6.7}, {-3.3, 6.9}, {-4.6, 7.5}}
	for i = 1, 260 do
		local x, z, y, r = 0, 0, 0.36, 0.36
		if i <= 4 then x, z, r = first[i][1], first[i][2], 0.45; y = 0.45
		elseif i <= 200 then x = rng:NextNumber(-9.2, -0.9); z = rng:NextNumber(6.6, 11.8); y = 0.34 + (rng:NextNumber() ^ 2) * 1.3
		else x = rng:NextNumber(-10, 0.5); z = rng:NextNumber(4.4, 7.0); y = 0.36 end
		local p = gumball(pool, W(o, x, y, z), r, i); p:SetAttribute("N", i)
	end
	-- the 32,768 mountain
	local pile = model(m, "Mountain")
	for i = 1, 520 do
		local a, d = rng:NextNumber(0, 6.283), math.sqrt(rng:NextNumber()) * 6.2
		local x, z = 6.5 + math.cos(a) * d, 8.0 + math.sin(a) * d * 0.75
		local top = math.max(0, 1 - d / 6.4) * 5.2
		gumball(pile, W(o, math.min(x, 12.4), 0.5 + rng:NextNumber() * top, math.min(z, 13.6)), 0.5, i)
	end
	mark(m, "FM_Under", CF(W(o, -4.6, 0.9, 6.5)), V3(5.6, 2.2, 0.2))
	-- count tag hanging on the bed frame
	local tag = model(m, "FM_Tag")
	local tp = part(tag, "P", V3(2.6, 1.1, 0.1), CF(W(o, -3.0, 2.35, 6.9)), C3(255, 246, 190)); text(tp, Enum.NormalId.Front, "1", C3(30, 30, 40)); tag.PrimaryPart = tp
	-- dollar bills on the blanket
	for i = 1, 2 do
		local bill = part(m, "Bill" .. i, V3(2.0, 1.1, 0.08), CF(W(o, -3.4 + (i - 1) * 2.4, 4.0, 8.2)) * CFrame.Angles(math.rad(14), math.rad(i * 10 - 15), 0), C3(130, 188, 128))
		text(bill, Enum.NormalId.Front, "$1", C3(20, 70, 30))
	end
	mark(m, "FM_Bills", CF(W(o, -2.2, 4.0, 8.1)), V3(4.6, 1.5, 0.2))
	-- Sam's maths notebook, standing on the dresser end facing the room
	local note = model(m, "FM_Note")
	local np = part(note, "P", V3(4.2, 3.2, 0.15), CF(W(o, -12.2, 3.0, 4.0)), C3(252, 250, 238)); text(np, Enum.NormalId.Front, "", C3(30, 60, 150), Enum.Font.IndieFlower); note.PrimaryPart = np
	part(m, "NoteStand", V3(3, 1.4, 1.6), W(o, -12.2, 0.7, 4.4), WOOD, Enum.Material.Wood)
	return m
end

------------------------------------------------------------------ hall + Mom's room (peek through the open door)
local function hall(set)
	local o = IF.H
	local m = room(set, "MomHall", o, 30, 32, C3(196, 170, 150), C3(150, 108, 80))
	local WALL = C3(110, 96, 128)
	for _, s in ipairs({{-9.0, 12}, {9.0, 12}}) do part(m, "Divider", V3(s[2], 14, 0.6), W(o, s[1], 7, 2), WALL, Enum.Material.Fabric) end
	part(m, "Lintel", V3(6.2, 5.8, 0.6), W(o, 0, 11.1, 2), WALL, Enum.Material.Fabric)
	for _, sx in ipairs({-3.2, 3.2}) do part(m, "Jamb", V3(0.4, 8.4, 0.9), W(o, sx, 4.2, 2), C3(246, 242, 234)) end
	local hinge = CF(W(o, -3.0, 4.0, 2.2))
	part(m, "Door", V3(4.6, 8.0, 0.35), hinge * CFrame.Angles(0, math.rad(-100), 0) * CF(2.3, 0, 0), C3(170, 120, 82), Enum.Material.Wood)
	part(m, "MomBed", V3(6, 2.2, 6), W(o, 8, 1.1, 11), C3(150, 190, 220), Enum.Material.Fabric)
	part(m, "MomTable", V3(2.2, 2.8, 2.2), W(o, -4.6, 1.4, 12.5), C3(150, 100, 66), Enum.Material.Wood)
	local shade = part(m, "MomLamp", V3(1.5, 1.2, 1.5), W(o, -4.6, 3.5, 12.5), C3(255, 196, 140), Enum.Material.Neon); shade.Transparency = 0.15
	glow(shade, C3(255, 190, 140), 1.1, 22)
	local hlamp = part(m, "HallSconce", V3(0.8, 1.0, 0.5), W(o, -7.5, 8, 1.5), C3(255, 220, 160), Enum.Material.Neon); glow(hlamp, C3(255, 214, 170), 0.5, 16)
	part(m, "Mirror", V3(3, 4.5, 0.2), W(o, 2.4, 5.4, 17.6), C3(150, 170, 190), Enum.Material.Glass).Reflectance = 0.3
	mark(m, "FM_Gap", CF(W(o, 0.2, 4.4, 2.0)), V3(4.4, 6.0, 0.2))
	return m
end

------------------------------------------------------------------ kitchen extras (the room itself is RC's)
local function kitchenExtras(set)
	local m = model(set, "KitchenIF")
	clockFace(m, "KitClock", CF(IF.Kt(2.0, 9.6, 8.5)), 3.4, 1.6, "6:00")
	for i, s in ipairs({{-1.5, 0.2}, {1.4, 0.9}}) do
		local pl = part(m, "Plate" .. i, V3(0.12, 1.6, 1.6), CF(IF.Kt(s[1], 3.28, s[2])) * CFrame.Angles(0, 0, math.rad(90)), C3(248, 248, 252), nil, Enum.PartType.Cylinder)
		pl.CanQuery = false
		part(m, "Food" .. i, V3(0.9, 0.25, 0.9), IF.Kt(s[1], 3.46, s[2]), C3(196, 128, 64), Enum.Material.Fabric).CanQuery = false
	end
	local lamp = part(m, "KitLamp", V3(1.8, 0.6, 1.8), IF.Kt(0, 12.4, 0), C3(255, 226, 170), Enum.Material.Neon); lamp.CanQuery = false
	glow(lamp, C3(255, 220, 170), 0.8, 24)
	-- wall day card (TUE / WED / FRI)
	local day = model(m, "FM_Day")
	local dp = part(day, "P", V3(3.2, 2.2, 0.15), CF(IF.Kt(-5.2, 8.4, 8.5)), C3(255, 248, 224)); text(dp, Enum.NormalId.Front, "MON", C3(190, 30, 40)); day.PrimaryPart = dp
	-- the secret gumball, held low behind Sam's chair leg
	local g = model(m, "FM_Secret")
	local b = gumball(g, IF.Kt(1.9, 2.75, 2.35), 0.4, 1); g.PrimaryPart = b
	local b2 = gumball(g, IF.Kt(1.9, 2.75, 3.2), 0.4, 2); b2.Name = "G2"; b2.Transparency = 1
	return m
end

------------------------------------------------------------------ street extras
local function streetExtras(set)
	local m = model(set, "StreetIF")
	-- the post clock beside Sam's porch
	part(m, "ClockPole", V3(0.5, 7, 0.5), IF.St(13.2, 3.5, 27.6), C3(46, 46, 56), Enum.Material.Metal)
	clockFace(m, "PostClock", CF(IF.St(13.2, 7.8, 27.4)), 3.6, 1.8, "11:58")
	-- the branch Sam falls from (TreeB stands at x 35, z 31)
	part(m, "Branch", V3(7, 0.8, 0.8), IF.St(31.6, 7.0, 29.2), C3(112, 82, 58), Enum.Material.Wood).CanQuery = false
	for i = 1, 7 do
		local l = part(m, "Leaves", V3(1.6, 1.3, 1.6), IF.St(28.4 + (i % 4) * 1.5, 8.4 + (i % 3) * 0.5, 30.4 + (i % 2)), C3(84, 140, 70), Enum.Material.Grass, Enum.PartType.Ball)
		l.CanQuery = false
	end
	mark(m, "FM_PorchGlow", CF(IF.St(25.2, 5.6, 33.0)), V3(2.4, 2.4, 0.2))
	-- the gumball flood (hidden below the ground until IF_Flood is set; IF.client moves them)
	local flood = model(m, "Flood")
	local rng = Random.new(11)
	for i = 1, 460 do
		local sx = (i % 2 == 0) and 16.2 or 27.8                                   -- Sam's two front windows
		local from = IF.St(sx + rng:NextNumber(-1.4, 1.4), 7.8 + rng:NextNumber(0, 1.6), 33.2)
		local tx, tz = rng:NextNumber(-8, 52), 24 - (rng:NextNumber() ^ 0.8) * 34
		if tx > 17 and tx < 27 and tz > 20 then tx = tx < 22 and tx - 7 or tx + 7 end   -- keep the porch path clear for the actors
		local r = rng:NextNumber(0.36, 0.55)
		local p = gumball(flood, IF.St(sx, -30, 33), r, i)
		p:SetAttribute("From", from); p:SetAttribute("To", IF.St(tx, r + 0.1, tz)); p:SetAttribute("Delay", (i / 460) * 2.2 + rng:NextNumber(0, 0.25))
	end
	-- rain: thin streaks parked under the ground until IF_Rain; IF.client drops them in a loop
	local rain = model(m, "Rain")
	for i = 1, 420 do
		local x, z = rng:NextNumber(4, 40), rng:NextNumber(-4, 30)
		local p = part(rain, "R", V3(0.05, rng:NextNumber(1.1, 2.0), 0.07), IF.St(x, -40, z), C3(214, 228, 255), Enum.Material.Neon)
		p.Transparency = 0.62; p.CanQuery = false; p.CastShadow = false
		p:SetAttribute("At", IF.St(x, 0, z)); p:SetAttribute("Phase", rng:NextNumber(0, 1))
	end
	-- pajama crowd: clones of the classic cast, anchored, in two blocks either side of the centre aisle, all facing the porch
	local ps = game:GetService("PhysicsService"); ps:RegisterCollisionGroup("CALCrowd"); ps:CollisionGroupSetCollidable("CALCrowd", "Default", false)
	local crowd = model(m, "Crowd")
	local sources = {}
	for _, n in ipairs({"Kid1", "Kid2", "Kid3", "Kid4", "Kid5", "Kid6", "Kid7", "Kid8", "Kid9", "Kid10", "Kid11", "Kid12", "Kid13", "Kid14", "Pell", "Otto", "Rosie", "Frost", "Baker", "Axer1", "Axer2", "Dottie"}) do
		local c = workspace.Cast:FindFirstChild(n); if c then sources[#sources + 1] = c end
	end
	local k = 0
	for row = 0, 5 do
		for col = 0, 9 do
			local x = -2 + col * 4.4 + (row % 2) * 1.6 + rng:NextNumber(-0.5, 0.5)
			local z = 17.5 - row * 4.2 + rng:NextNumber(-0.7, 0.7)
			if math.abs(x - 22) > 5.4 then   -- the aisle stays clear
				k += 1
				local d = sources[(k * 7) % #sources + 1]:Clone(); d.Name = "N" .. k
				local root = d:FindFirstChild("HumanoidRootPart")
				for _, q in ipairs(d:GetDescendants()) do
					if q:IsA("BasePart") then q.Anchored = true; q.CanCollide = false; q.CanQuery = false; q.CollisionGroup = "CALCrowd" end
				end
				local hum = d:FindFirstChildOfClass("Humanoid"); hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
				local hip = hum.HipHeight + root.Size.Y / 2
				local at = IF.St(x, hip, z)
				d:PivotTo(CFrame.lookAt(at, V3(IF.St(22, 0, 31).X, at.Y, IF.St(22, 0, 31).Z)) * root.CFrame:ToObjectSpace(d:GetPivot()))
				d:SetAttribute("Feet", IF.St(x, 0, z))
				local ch = d:FindFirstChild("ClassicHead")
				if ch and ch:FindFirstChild("face") then ch:SetAttribute("F0", ch.face.Texture) end
				-- pajama signals (catalog pajama textures did not load): striped nightcaps and hugged pillows over the normal outfits
				local head = d:FindFirstChild("Head")
				if head and k % 5 > 1 then
					local cap = Instance.new("Accessory"); cap.Name = "Nightcap"; cap.Parent = d
					local col = ({C3(70, 110, 220), C3(220, 70, 90), C3(60, 170, 120), C3(240, 180, 50)})[k % 4 + 1]
					local base = head.CFrame * CF(0, head.Size.Y * 0.72, 0)
					for j = 0, 3 do
						local seg = part(cap, "Cap" .. j, V3(1.5 - j * 0.32, 0.36, 1.5 - j * 0.32), base * CF(j * j * 0.09, j * 0.32, 0) * CFrame.Angles(0, 0, math.rad(-j * 14)), j % 2 == 0 and col or C3(250, 248, 240), Enum.Material.Fabric)
						seg.CanQuery = false; seg.CollisionGroup = "CALCrowd"
					end
					local pom = part(cap, "Pom", V3(0.45, 0.45, 0.45), base * CF(1.05, 1.15, 0), C3(250, 248, 240), Enum.Material.Fabric, Enum.PartType.Ball); pom.CanQuery = false; pom.CollisionGroup = "CALCrowd"
				end
				if k % 4 == 1 then
					local torso = d:FindFirstChild("UpperTorso")
					local pil = part(d, "Pillow", V3(1.7, 1.2, 0.6), torso.CFrame * CF(0.2, -0.3, -0.85) * CFrame.Angles(0, 0, math.rad(8)), C3(252, 250, 244), Enum.Material.Fabric); pil.CanQuery = false; pil.CollisionGroup = "CALCrowd"
				end
				d.Parent = crowd
			end
		end
	end
	return m
end

function IF.build()
	local set = workspace.Set
	local old = set:FindFirstChild("IF"); if old then old:Destroy() end
	local m = Instance.new("Model"); m.Name = "IF"
	bedroom(m); hall(m); kitchenExtras(m); streetExtras(m)
	m.Parent = set
	return m
end

------------------------------------------------------------------ runtime (server)
local function vis(root, on)
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("BasePart") then
			if d:GetAttribute("T0") == nil then d:SetAttribute("T0", d.Transparency) end
			d.Transparency = on and d:GetAttribute("T0") or 1
		elseif d:IsA("SurfaceGui") then d.Enabled = on
		elseif d:IsA("Decal") then d.Transparency = on and 0 or 1 end
	end
end
IF.vis = vis
-- n gumballs under the bed (1..260 shown one for one, anything above fills the pool)
function IF.gums(n, label)
	local b = IF.S().Bedroom
	for _, p in ipairs(b.Gums:GetChildren()) do p.Transparency = (p:GetAttribute("N") <= n) and 0 or 1 end
	local tag = b.FM_Tag
	vis(tag, label ~= false)
	tag.P.SurfaceGui.T.Text = tostring(label or n)
end
function IF.mountain(on) vis(IF.S().Bedroom.Mountain, on) end
function IF.bills(n)
	for i = 1, 2 do local p = IF.S().Bedroom["Bill" .. i]; p.Transparency = (i <= n) and 0 or 1; p.SurfaceGui.Enabled = i <= n end
end
function IF.note(str) local n = IF.S().Bedroom.FM_Note; n.P.SurfaceGui.T.Text = str or "" end
function IF.clock(str)
	for _, d in ipairs(IF.S():GetDescendants()) do
		if d.Name == "Face" and d:FindFirstChild("SurfaceGui") then d.SurfaceGui.T.Text = str end
	end
end
function IF.rain(on) workspace:SetAttribute("IF_Rain", on == true) end
function IF.day(str) IF.S().KitchenIF.FM_Day.P.SurfaceGui.T.Text = str end
function IF.secret(n) local g = IF.S().KitchenIF.FM_Secret; g.PrimaryPart.Transparency = n >= 1 and 0 or 1; g.G2.Transparency = n >= 2 and 0 or 1 end
-- the bedroom window slides up
function IF.windowOpen(dur)
	local w = IF.S().Bedroom.Window
	for _, d in ipairs(w:GetChildren()) do
		if d.Name == "Glass" or d.Name == "Moon" then
			if d:GetAttribute("Home") == nil then d:SetAttribute("Home", d.CFrame) end
			if dur then game:GetService("TweenService"):Create(d, TweenInfo.new(dur), {CFrame = d:GetAttribute("Home") + V3(0, 5.6, 0.3)}):Play()
			else d.CFrame = d:GetAttribute("Home") end
		end
	end
end
-- an actor drops from the branch: anchored, tumbling, lands on its feet-spot (the next K.place frees it)
function IF.fall(name, from, to, dur)
	local K = require(RS.Kit)
	local m = K.actor(name); local r = m.HumanoidRootPart
	for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = d == r end end
	local rel = r.CFrame:ToObjectSpace(m:GetPivot())
	local face = CFrame.Angles(0, 0, 0)
	local t0 = os.clock()
	local c; c = RunService.Heartbeat:Connect(function()
		local u = math.clamp((os.clock() - t0) / dur, 0, 1)
		local pos = from:Lerp(to, u); pos = V3(pos.X, from.Y + (to.Y - from.Y) * u * u, pos.Z)
		m:PivotTo(CFrame.lookAt(pos, pos + V3(0, 0, -1)) * CFrame.Angles(0, 0, math.sin(u * math.pi) * 1.5 + (u >= 1 and 0 or 0)) * face * rel)
		if u >= 1 then c:Disconnect() end
	end)
end
-- Mom's plate slips and smashes at `at`
function IF.plate(at, from)
	local f = workspace.FX
	local p = part(f, "DropPlate", V3(0.14, 1.8, 1.8), CF(from) * CFrame.Angles(0, 0, math.rad(90)), C3(248, 248, 252), nil, Enum.PartType.Cylinder); p.CanQuery = false
	task.spawn(function()
		local t0 = os.clock()
		while os.clock() - t0 < 0.4 do local u = (os.clock() - t0) / 0.4; p.CFrame = CF(from:Lerp(at, u * u)) * CFrame.Angles(u * 2, 0, math.rad(90)); task.wait() end
		p:Destroy()
		local rng = Random.new(3)
		for i = 1, 14 do
			local s = part(f, "Shard", V3(rng:NextNumber(0.25, 0.7), 0.1, rng:NextNumber(0.2, 0.5)), CF(at + V3(rng:NextNumber(-1.6, 1.6), 0, rng:NextNumber(-1.2, 1.2))) * CFrame.Angles(0, rng:NextNumber(0, 6), 0), C3(248, 248, 252))
			s.CanQuery = false
		end
	end)
	mark(f, "FM_Shards", CF(at + V3(0, 0.1, 0)), V3(3.4, 0.4, 2.4))
end
-- Sam's hidden fear: a dark cloud behind `pos` that doubles (0 removes it)
function IF.fear(pos, size)
	local old = workspace.FX:FindFirstChild("Fear"); if old then old:Destroy() end
	if not size or size <= 0 then return end
	local m = model(workspace.FX, "Fear")
	local rng = Random.new(5)
	for i = 1, 9 do
		local r = size * rng:NextNumber(0.5, 1.0)
		local p = part(m, "Puff", V3(r, r, r), pos + V3(rng:NextNumber(-0.7, 0.7) * size, rng:NextNumber(-0.2, 0.9) * size, rng:NextNumber(0, 0.4) * size), C3(34, 14, 52), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
		p.CanQuery = false; p.CastShadow = false; p.Transparency = 0.2
	end
	for _, sx in ipairs({-0.35, 0.35}) do
		local e = part(m, "Eye", V3(0.22, 0.34, 0.1) * math.max(size * 0.5, 0.6), pos + V3(sx * size * 0.7, size * 0.75, -size * 0.55), C3(255, 80, 120), Enum.Material.Neon); e.CanQuery = false
	end
end
-- the whole crowd flinches at once
function IF.crowdHop()
	for _, d in ipairs(IF.S().StreetIF.Crowd:GetChildren()) do d:SetAttribute("Hop", workspace:GetServerTimeNow()) end
end

-- porch lights + lit windows on Birch Street (they "snap on" with the flood)
function IF.porch(on)
	for _, d in ipairs(workspace.Set.Street:GetDescendants()) do
		if d:IsA("BasePart") and (d.Name:match("PorchLight$") or d.Name:match("^House%aWin$")) then
			local porch = d.Name:match("PorchLight$") ~= nil
			if d:GetAttribute("C0") == nil then d:SetAttribute("C0", d.Color) end
			d.Material = on and Enum.Material.Neon or Enum.Material.Glass
			d.Color = on and (porch and C3(255, 214, 140) or C3(196, 152, 92)) or d:GetAttribute("C0")
			local l = d:FindFirstChild("IFLight")
			if porch then
				if not l then l = glow(d, C3(255, 206, 140), 1.2, 18); l.Name = "IFLight" end
				l.Enabled = on
			end
		end
	end
end

-- crowd: show/hide, one drawn face for everybody (nil = their own), and a little hop for "Ow!"
function IF.crowd(on, face)
	local K = require(RS.Kit)
	for _, d in ipairs(IF.S().StreetIF.Crowd:GetChildren()) do
		vis(d, on); d:SetAttribute("Off", not on)
		local ch = d:FindFirstChild("ClassicHead")
		if ch and ch:FindFirstChild("face") then
			ch.face.Texture = face and ("rbxassetid://" .. K.FACE_IMG[face]) or ch:GetAttribute("F0")
			ch.face.Transparency = on and 0 or 1
		end
		local h = d:FindFirstChild("Head"); if h then h.Transparency = 1 end
	end
end
function IF.flood(state)   -- "off" | "pour" | "settled" | "keep" (leave a running flood alone; start one if there is none)
	if state == "keep" then if (workspace:GetAttribute("IF_Flood") or 0) ~= 0 then return end state = "pour" end
	workspace:SetAttribute("IF_Flood", state == "pour" and workspace:GetServerTimeNow() or state == "settled" and -1 or 0)
end

-- Mom's darkening left arm: three slightly oversized shells welded to the limb. level 0 none, 1 black, 2 purple, 3 pink
local ARM_COL = {C3(26, 12, 38), C3(122, 40, 170), C3(255, 92, 140)}
local LIMBS = {"LeftHand", "LeftLowerArm", "LeftUpperArm"}
function IF.arm(name, level, count, dur)
	local m = workspace.Cast[name]
	for i, ln in ipairs(LIMBS) do
		local limb = m:FindFirstChild(ln)
		local s = m:FindFirstChild("Bruise_" .. ln)
		if not s then
			s = Instance.new("Part"); s.Name = "Bruise_" .. ln; s.Size = limb.Size + V3(0.09, 0.05, 0.09); s.CanCollide = false; s.CanQuery = false; s.CanTouch = false; s.Massless = true
			s.Material = Enum.Material.SmoothPlastic; s.Anchored = false; s.CFrame = limb.CFrame; s.Transparency = 1
			local w = Instance.new("WeldConstraint"); w.Part0 = limb; w.Part1 = s; w.Parent = s
			for k = 1, 6 do   -- glowing cracks (front and back) so the black arm never reads as a sleeve
				local c = Instance.new("Part"); c.Name = "Crack"; c.Size = V3(0.055, limb.Size.Y * 0.8, 0.04); c.CanCollide = false; c.CanQuery = false; c.Massless = true
				c.Material = Enum.Material.Neon; c.Color = C3(112, 34, 146); c.Transparency = 1
				c.CFrame = limb.CFrame * CF((((k - 1) % 3) - 1) * limb.Size.X * 0.28, 0, (k <= 3 and -1 or 1) * (limb.Size.Z / 2 + 0.07)) * CFrame.Angles(0, 0, math.rad((((k - 1) % 3) - 1) * 24 + 8))
				local cw = Instance.new("WeldConstraint"); cw.Part0 = s; cw.Part1 = c; cw.Parent = c; c.Parent = s
			end
			s.Parent = m
		end
		local on = level > 0 and i <= (count or 3)
		local goal = {Transparency = on and 0 or 1, Color = ARM_COL[math.max(level, 1)]}
		if dur and dur > 0 then game:GetService("TweenService"):Create(s, TweenInfo.new(dur), goal):Play()
		else s.Transparency = goal.Transparency; s.Color = goal.Color end
		for _, c in ipairs(s:GetChildren()) do if c:IsA("BasePart") then c.Transparency = (on and level == 1) and 0.25 or 1 end end
	end
end
-- Sam's broken left arm: a white sling (on = false removes it)
function IF.sling(on)
	local m = workspace.Cast.Sam
	for _, d in ipairs(m:GetChildren()) do if d.Name:match("^Sling") then d:Destroy() end end
	if not on then return end
	for _, s in ipairs({{"LeftLowerArm", V3(0.14, 0.2, 0.14)}, {"LeftHand", V3(0.06, 0.02, 0.06)}}) do
		local limb = m[s[1]]
		local p = Instance.new("Part"); p.Name = "Sling_" .. s[1]; p.Size = limb.Size + s[2]; p.CanCollide = false; p.CanQuery = false; p.Massless = true
		p.Color = s[1] == "LeftHand" and C3(200, 60, 80) or C3(248, 248, 244); p.Material = Enum.Material.Fabric; p.CFrame = limb.CFrame
		local w = Instance.new("WeldConstraint"); w.Part0 = limb; w.Part1 = p; w.Parent = p; p.Parent = m
	end
end
-- the toothache: a red swelling on Sam's cheek that doubles (size 0 removes it)
function IF.cheek(size, name)
	local m = workspace.Cast[name or "Sam"]; local head = m:FindFirstChild("ClassicHead")
	local p = m:FindFirstChild("Cheek")
	if p then p:Destroy() end
	if size <= 0 then return end
	p = Instance.new("Part"); p.Name = "Cheek"; p.Shape = Enum.PartType.Ball; p.Size = V3(size, size, size); p.Color = C3(240, 96, 96)
	p.CanCollide = false; p.CanQuery = false; p.Massless = true; p.CFrame = head.CFrame * CF(0.62, -0.28, -0.4)
	local w = Instance.new("WeldConstraint"); w.Part0 = head; w.Part1 = p; w.Parent = p; p.Parent = m
end

-- wardrobe (Play only; the saved cast is untouched): the outfits in the approved cast table
function IF.dress()
	local function wear(n, shirt, pants)
		local c = workspace.Cast[n]
		local s = c:FindFirstChildOfClass("Shirt") or Instance.new("Shirt", c); s.ShirtTemplate = "rbxassetid://" .. shirt
		if pants then local p = c:FindFirstChildOfClass("Pants") or Instance.new("Pants", c); p.PantsTemplate = "rbxassetid://" .. pants end
	end
	wear("Leo", 398633582); wear("Juno", 8779566814, 11344241864)
	local st = workspace.Set:FindFirstChild("Street")
	if st then for _, d in ipairs(st:GetChildren()) do if d.Name:match("^Truck") or d.Name == "Stand" or d.Name == "LaneDash" then d.Parent = nil end end end
end

-- every line starts from the same state; o = what this line shows
function IF.reset(o)
	o = o or {}
	IF.gums(o.gums or 0, o.tag or false); IF.mountain(o.mountain == true); IF.bills(o.bills or 0); IF.note(o.note); IF.clock(o.clock or "9:00")
	IF.rain(o.rain == true); IF.porch(o.porch == true); IF.crowd(o.crowd ~= nil, o.crowd ~= "own" and o.crowd or nil); IF.flood(o.flood or "off")
	IF.arm("Mom", o.arm or 0, o.armCount); IF.sling(o.sling == true); vis(IF.S().KitchenIF.FM_Day, o.day ~= nil)
	IF.cheek(o.cheek or 0); for _, n in ipairs({"Leo", "Juno"}) do IF.cheek(0, n) end
	IF.windowOpen(nil); IF.day(o.day or "MON"); IF.secret(o.secret or 1)
end

------------------------------------------------------------------ client: the flood (a pure function of server time) and a breathing crowd
function IF.client()
	local K = require(RS.Kit)
	local m = workspace:WaitForChild("Set"):WaitForChild("IF"):WaitForChild("StreetIF")
	K.clientCrowd(m:WaitForChild("Crowd"))
	local balls = m:WaitForChild("Flood"):GetChildren()
	local home = {}
	for i, p in ipairs(balls) do home[i] = p.CFrame end
	local drops = m:WaitForChild("Rain"):GetChildren()
	local dropHome = {}
	for i, p in ipairs(drops) do dropHome[i] = p.CFrame end
	local raining = false
	RunService.RenderStepped:Connect(function()
		local on = workspace:GetAttribute("IF_Rain") == true
		if not on and not raining then return end
		raining = on
		local now = workspace:GetServerTimeNow()
		local ps, cs = table.create(#drops), table.create(#drops)
		for i, p in ipairs(drops) do
			local at = p:GetAttribute("At")
			local u = (p:GetAttribute("Phase") + now * 1.5) % 1
			ps[i] = p; cs[i] = on and CF(at + V3(0, (1 - u) * 22, 0)) or dropHome[i]
		end
		workspace:BulkMoveTo(ps, cs, Enum.BulkMoveMode.FireCFrameChanged)
	end)
	local parts, cfs, last = {}, {}, nil
	RunService.RenderStepped:Connect(function()
		local v = workspace:GetAttribute("IF_Flood") or 0
		if v == 0 and last == 0 then return end
		if v == -1 and last == -1 then return end
		last = v
		table.clear(parts); table.clear(cfs)
		local now = workspace:GetServerTimeNow()
		for i, p in ipairs(balls) do
			local c = home[i]
			if v ~= 0 then
				local from, to = p:GetAttribute("From"), p:GetAttribute("To")
				local t = v == -1 and 99 or (now - v - p:GetAttribute("Delay"))
				if t > 0 then
					local u = math.min(t / 1.5, 1)
					local pos = from:Lerp(to, u)
					local y = from.Y + (to.Y - from.Y) * u * u                                  -- falls out of the window
					if u >= 1 then
						local b = t - 1.5
						y = to.Y + math.abs(math.sin(b * 7 + i)) * 1.1 * math.exp(-b * 2.2)       -- bounces, then rests
					end
					c = CF(pos.X, y, pos.Z)
				end
			end
			parts[#parts + 1] = p; cfs[#cfs + 1] = c
		end
		workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
	end)
end

return IF
