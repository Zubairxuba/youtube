-- SW "Keep Sweeping" world: one living room + the Dust bunny (Biscuit). Edit mode: require(mod:Clone()).build() -> workspace.Set.SW
-- Room frame: x = right, z = toward the camera (cameras sit at +z and look toward -z), y = up from the floor top (floor top = 0).
-- Back wall z=-12 (sofa, rule sign, wall shelf), left wall x=-14 (window onto a snowy yard), right wall x=14, dining table right-front.
-- Everything moving (bunny, props, chandelier, rug bulge, sofa) is placed per frame by SWM; the set only holds rest poses.
local V3, C3, CF, rad = Vector3.new, Color3.fromRGB, CFrame.new, math.rad
local RS = game:GetService("RunService")
local RSt = game:GetService("ReplicatedStorage")
local P = require(RSt.B3P:Clone())
local K = P.kit
local S = {O = V3(-6000, 300, -6000)}
local O = S.O
local function A(x, y, z) return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0)) end
local Wd, Pl, Fb, Sm, Mt, Sl = Enum.Material.Wood, Enum.Material.Plastic, Enum.Material.Fabric, Enum.Material.SmoothPlastic, Enum.Material.Metal, Enum.Material.Slate

local function put(parent, size, x, y, z, color, mat, name, rot)
	local p = K.part(parent, size, CF(O + V3(x, y, z)) * (rot or CF()), color, mat, name)
	return p
end
local function ball(parent, size, x, y, z, color, mat, name, rot)
	return K.blob(parent, size, CF(O + V3(x, y, z)) * (rot or CF()), color, mat, name)
end
local function quiet(m) for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then d.CanQuery = false end end end
local function glow(p, color, range, bright)
	local l = Instance.new("PointLight"); l.Color = color; l.Range = range; l.Brightness = bright; l.Shadows = false; l.Parent = p
end

---------------------------------------------------------------- room
local CREAM, WOOD, DARKWOOD = C3(232, 214, 182), C3(176, 124, 78), C3(104, 70, 44)
local function room(root)
	local g = K.group(root, "Room")
	-- floor: boards along x
	put(g, V3(28, 1, 28), 0, -0.5, 0, C3(150, 102, 62), Wd, "Floor")
	for i = 0, 13 do
		local sh = (i % 3) * 7
		put(g, V3(28, 0.04, 1.9), 0, 0.01, -12 + i * 2 + 1, C3(172 + sh, 122 + sh, 78 + sh), Wd, "Board")
		put(g, V3(28, 0.05, 0.05), 0, 0.03, -12 + i * 2, C3(96, 64, 38), Sm, "Seam")
	end
	-- walls: cream paper above a dark wainscot
	local H = 24
	put(g, V3(28, H, 1), 0, H / 2, -12.5, CREAM, Sm, "WallBack")
	put(g, V3(1, H, 28), 14.5, H / 2, 0, CREAM, Sm, "WallRight")
	put(g, V3(28, H, 1), 0, H / 2, 12.5, CREAM, Sm, "WallFront")
	put(g, V3(28, 1, 28), 0, H + 0.5, 0, C3(244, 236, 220), Sm, "Ceiling")
	-- left wall with a window: z -3.5..2.5, y 3.5..11.5
	put(g, V3(1, H, 8.5), -14.5, H / 2, -8.25, CREAM, Sm, "WallLeftA")
	put(g, V3(1, H, 9.5), -14.5, H / 2, 7.75, CREAM, Sm, "WallLeftB")
	put(g, V3(1, 3.5, 6), -14.5, 1.75, -0.5, CREAM, Sm, "WallLeftBelow")
	put(g, V3(1, H - 11.5, 6), -14.5, 11.5 + (H - 11.5) / 2, -0.5, CREAM, Sm, "WallLeftAbove")
	for _, w in ipairs({{V3(28, 3.4, 0.3), 0, 1.7, -11.85}, {V3(0.3, 3.4, 24), -13.85, 1.7, 0}, {V3(0.3, 3.4, 24), 13.85, 1.7, 0}}) do
		put(g, w[1], w[2], w[3], w[4], DARKWOOD, Wd, "Wainscot")
	end
	put(g, V3(28, 0.5, 0.5), 0, 3.5, -11.8, WOOD, Wd, "Rail")
	put(g, V3(28, 0.8, 0.5), 0, 0.4, -11.75, DARKWOOD, Wd, "Skirting")
	-- window frame, sill, curtains
	local function fr(sz, y, z) put(g, sz, -13.7, y, z, C3(244, 238, 226), Wd, "WinFrame") end
	fr(V3(0.8, 0.5, 6.6), 3.5, -0.5); fr(V3(0.8, 0.5, 6.6), 11.5, -0.5)
	fr(V3(0.8, 8.2, 0.5), 7.5, -3.5); fr(V3(0.8, 8.2, 0.5), 7.5, 2.5); fr(V3(0.5, 0.4, 6), 7.5, -0.5)
	put(g, V3(1.4, 0.4, 7.2), -13.5, 3.2, -0.5, C3(244, 238, 226), Wd, "Sill")
	for _, z in ipairs({-4.6, 3.6}) do put(g, V3(0.6, 9.4, 1.8), -13.5, 8.3, z, C3(150, 54, 54), Fb, "Curtain") end
	put(g, V3(0.4, 0.4, 9.6), -13.4, 13.1, -0.5, C3(70, 50, 34), Wd, "CurtainRod")
	-- the snowy yard outside the window
	local snow = C3(238, 242, 248)
	put(g, V3(120, 1, 90), -80, -0.6, 0, snow, Sm, "Snow")
	put(g, V3(2, 60, 120), -140, 25, 0, C3(172, 190, 212), Sm, "Sky")
	for i, p in ipairs({{-24, -9}, {-32, 7}, {-40, -3}, {-28, 14}}) do
		for k = 0, 2 do ball(g, V3(9 - k * 2.2, 5, 9 - k * 2.2), p[1], 3 + k * 3.2, p[2], k == 2 and C3(210, 226, 214) or C3(40, 90, 62), Sm, "Spruce") end
		put(g, V3(1, 3, 1), p[1], 1.5, p[2], DARKWOOD, Wd, "Trunk")
	end
	for z = -10, 10, 2.5 do put(g, V3(0.5, 3, 0.5), -19, 1, z, C3(250, 250, 250), Wd, "FencePost") end
	put(g, V3(0.3, 0.4, 26), -19, 2, 0, C3(250, 250, 250), Wd, "FenceRail")
	-- picture frames and a lamp on the right wall
	for i, z in ipairs({-8, -2.5, 3.5}) do
		put(g, V3(0.4, 3.4 + (i % 2), 2.6), 13.7, 8.4, z, DARKWOOD, Wd, "Frame")
		put(g, V3(0.2, 2.8 + (i % 2), 2.0), 13.5, 8.4, z, C3(200 - i * 14, 190, 160 + i * 14), Sm, "Picture")
	end
	return g
end

---------------------------------------------------------------- furniture
local GREEN = C3(58, 100, 80)
local function sofa(root)
	local m = K.group(root, "Sofa") -- origin: first part (SWM moves the whole model); seat top y = 3.55
	local d = 0.5
	put(m, V3(9, 2.2, 3.2), -2.5, 1.5 + d, -8.6, GREEN, Fb, "SofaBase")
	put(m, V3(9, 3.4, 1), -2.5, 3.6 + d, -9.9, GREEN, Fb, "SofaBack")
	for _, s in ipairs({-1, 1}) do put(m, V3(1, 2.6, 3.2), -2.5 + s * 4.5, 2.7 + d, -8.6, C3(50, 90, 72), Fb, "SofaArm") end
	for i = -1, 1 do put(m, V3(2.8, 0.9, 2.5), -2.5 + i * 2.9, 2.85 + d, -8.3, C3(70, 118, 94), Fb, "Cushion") end
	for i = -1, 1 do put(m, V3(2.8, 2, 0.8), -2.5 + i * 2.9, 4.1 + d, -9.2, C3(70, 118, 94), Fb, "BackCushion") end
	put(m, V3(1.3, 1.3, 0.4), -6.0, 3.9 + d, -8.8, C3(232, 176, 52), Fb, "Pillow", A(0, 0, 20))
	for _, x in ipairs({-6.6, 1.6}) do for _, z in ipairs({-7.3, -9.9}) do put(m, V3(0.5, 0.9, 0.5), x, 0.45, z, DARKWOOD, Wd, "SofaLeg") end end
	return m
end
local function sign(root)
	local at = CF(O + V3(-1.2, 8.4, -11.7)) * A(0, 180, 0)
	local sg = K.board(root, at, "NEVER STOP\nSWEEPING")
	sg:ScaleTo(sg:GetScale() * 1.4); sg.Name = "RuleSign"
	for _, d in ipairs(sg:GetDescendants()) do if d.Name == "Post" then d:Destroy() end end
	local mark = put(root, V3(0.2, 0.2, 0.2), -1.2, 8.4, -11.6, C3(255, 255, 255), Sm, "FM_SIGN"); mark.Transparency = 1; mark.CanQuery = false
	return sg
end
local function shelves(root)
	local g = K.group(root, "Shelves")
	put(g, V3(3.4, 0.35, 1.4), 1.5, 3.7, -11.1, WOOD, Wd, "WallShelf")
	for i, c in ipairs({C3(168, 52, 48), C3(60, 94, 150), C3(220, 180, 70)}) do put(g, V3(0.35, 1.3 - i * 0.1, 0.9), 2.6 + i * 0.45, 4.5 - i * 0.05, -11.1, c, Pl, "Book") end
	-- tall bookcase on the back wall right
	put(g, V3(5, 12, 1.6), 9, 6, -11.1, DARKWOOD, Wd, "Bookcase")
	for k = 0, 3 do
		put(g, V3(4.6, 0.3, 1.5), 9, 1.4 + k * 3, -10.9, WOOD, Wd, "Plank")
		for b = 0, 7 do
			local c = ({C3(168, 52, 48), C3(60, 94, 150), C3(220, 180, 70), C3(86, 120, 70), C3(120, 70, 130)})[(b + k) % 5 + 1]
			put(g, V3(0.38, 1.9 - (b % 3) * 0.2, 1.0), 7.2 + b * 0.5, 2.55 + k * 3 - (b % 3) * 0.1, -10.95, c, Pl, "Book")
		end
	end
	-- floor lamp (a visible light source) and a plant
	put(g, V3(0.3, 7.5, 0.3), 12.4, 3.75, -9, C3(60, 50, 44), Mt, "LampPole")
	local shade = put(g, V3(2.6, 1.8, 2.6), 12.4, 8.1, -9, C3(246, 220, 160), Sm, "LampShade"); shade.Shape = Enum.PartType.Cylinder; shade.CFrame = CF(shade.Position) * A(0, 0, 90)
	shade.Transparency = 0.15; glow(shade, C3(255, 214, 150), 36, 1.4)
	put(g, V3(1.8, 1.8, 1.8), -12, 0.9, -10, C3(160, 96, 64), Sm, "Pot")
	ball(g, V3(3.2, 3.6, 3.2), -12, 3.2, -10, C3(60, 130, 70), Fb, "Plant")
	return g
end
local function dining(root)
	local g = K.group(root, "Dining")
	local TX, TZ = 9.5, 2.5
	put(g, V3(7, 0.4, 3.8), TX, 3.6, TZ, C3(140, 94, 56), Wd, "TableTop")
	for _, sx in ipairs({-3.1, 3.1}) do for _, sz in ipairs({-1.5, 1.5}) do put(g, V3(0.5, 3.4, 0.5), TX + sx, 1.7, TZ + sz, DARKWOOD, Wd, "TableLeg") end end
	put(g, V3(4.6, 0.04, 2.0), TX, 3.83, TZ, C3(244, 238, 226), Fb, "Cloth")
	-- the tureen (soup) in front of Grandpa's place
	local tu = put(g, V3(1.7, 2.6, 2.6), TX, 4.7, TZ, C3(236, 232, 222), Sm, "Tureen"); tu.Shape = Enum.PartType.Cylinder; tu.CFrame = CF(tu.Position) * A(0, 0, 90)
	local soup = put(g, V3(0.1, 2.3, 2.3), TX, 5.55, TZ, C3(226, 108, 38), Sm, "Soup"); soup.Shape = Enum.PartType.Cylinder; soup.CFrame = CF(soup.Position) * A(0, 0, 90)
	for _, s in ipairs({-1, 1}) do put(g, V3(0.5, 0.5, 0.5), TX + s * 1.5, 4.9, TZ, C3(200, 160, 70), Mt, "Handle") end
	for _, dz in ipairs({-1.4, 1.2}) do
		local bowl = put(g, V3(0.3, 1.5, 1.5), TX - 2.2, 3.95, TZ + dz, C3(240, 238, 232), Sm, "Bowl"); bowl.Shape = Enum.PartType.Cylinder; bowl.CFrame = CF(bowl.Position) * A(0, 0, 90)
	end
	-- Grandpa's chair, back to the camera's far side
	put(g, V3(2.4, 0.4, 2.4), TX, 2.0, TZ - 3.2, C3(120, 78, 46), Wd, "Seat")
	put(g, V3(2.4, 3.6, 0.4), TX, 3.9, TZ - 4.4, C3(120, 78, 46), Wd, "ChairBack")
	for _, sx in ipairs({-1, 1}) do for _, sz in ipairs({-1, 1}) do put(g, V3(0.3, 2, 0.3), TX + sx * 1.0, 1, TZ - 3.2 + sz * 1.0, DARKWOOD, Wd, "ChairLeg") end end
	return g
end
local function rug(root)
	local g = K.group(root, "Rug")
	local c = C3(150, 44, 44)
	put(g, V3(12, 0.16, 8), -0.5, 0.1, -1.5, c, Fb, "Rug")
	put(g, V3(10.4, 0.18, 6.4), -0.5, 0.11, -1.5, C3(226, 196, 120), Fb, "RugBand")
	put(g, V3(9.6, 0.2, 5.6), -0.5, 0.12, -1.5, c, Fb, "RugInner")
	put(g, V3(5, 0.22, 2.4), -0.5, 0.13, -1.5, C3(226, 196, 120), Fb, "RugDiamond", A(0, 45, 0))
	for i = -5, 5 do for _, s in ipairs({-1, 1}) do put(g, V3(0.2, 0.06, 0.6), -0.5 + i * 1.1, 0.07, -1.5 + s * 4.3, C3(240, 232, 214), Fb, "Tassel") end end
	local mark = put(g, V3(0.2, 0.2, 0.2), -0.5, 0.5, -1.5, C3(255, 255, 255), Sm, "FM_RUG"); mark.Transparency = 1; mark.CanQuery = false
	return g
end

---------------------------------------------------------------- props that move: each is a Model in Props, first child = primary
local function prop(root, name) local m = K.group(root, name); return m end
local function broom(parent, name)
	local m = prop(parent, name)
	put(m, V3(0.34, 3.2, 0.34), 0, 0, 0, C3(150, 104, 60), Wd, "Handle")                -- primary
	put(m, V3(1.5, 1.4, 0.6), 0, -2.1, 0, C3(226, 190, 90), Fb, "Bristles")
	put(m, V3(0.5, 0.5, 0.5), 0, -1.5, 0, C3(60, 50, 44), Sm, "Binding")
	put(m, V3(0.5, 0.5, 0.5), 0, 1.6, 0, C3(150, 104, 60), Sm, "Knob")
	return m
end
local function props(root)
	local g = K.group(root, "Props")
	for _, n in ipairs({"BroomSam", "BroomDad", "BroomMom"}) do broom(g, n) end
	-- rule photo (Grandpa): young Grandpa with a small gray bunny; front = -Z
	local ph = prop(g, "Photo")
	put(ph, V3(3.5, 4.4, 0.2), 0, 0, 0, C3(96, 64, 38), Wd, "Frame")
	put(ph, V3(2.9, 3.8, 0.1), 0, 0, -0.1, C3(240, 224, 190), Sm, "Back")
	put(ph, V3(1.0, 1.3, 0.1), -0.5, -0.55, -0.16, C3(220, 180, 60), Sm, "Body")
	put(ph, V3(0.8, 0.8, 0.1), -0.5, 0.5, -0.16, C3(250, 210, 160), Sm, "Head")
	put(ph, V3(0.9, 0.3, 0.1), -0.5, 0.95, -0.17, C3(180, 180, 186), Sm, "Hair")
	ball(ph, V3(1.0, 0.9, 0.1), 0.75, -1.3, -0.16, C3(150, 150, 156), Fb, "Bun")
	ball(ph, V3(0.3, 0.8, 0.05), 0.65, -0.55, -0.16, C3(150, 150, 156), Fb, "Ear")
	ball(ph, V3(0.3, 0.8, 0.05), 0.9, -0.55, -0.16, C3(150, 150, 156), Fb, "Ear")
	-- carrot
	local ca = prop(g, "Carrot")
	local c1 = put(ca, V3(2.4, 0.5, 0.5), 0, 0, 0, C3(244, 130, 30), Sm, "Carrot"); c1.Shape = Enum.PartType.Cylinder
	local c2 = put(ca, V3(1.0, 0.24, 0.24), 1.6, 0, 0, C3(230, 110, 24), Sm, "Tip"); c2.Shape = Enum.PartType.Cylinder
	for i = -1, 1 do put(ca, V3(0.6, 0.12, 0.2), -1.4, i * 0.1, 0.0, C3(70, 160, 70), Fb, "Leaf", A(0, i * 20, 0)) end
	-- the dust clump that grows teeth (opening): small, then a bigger one
	for _, v in ipairs({{"ClumpA", 1.4}, {"ClumpB", 1.9}}) do
		local cl = prop(g, v[1]); local s = v[2]
		ball(cl, V3(1.6, 1.3, 1.4) * s, 0, 0, 0, C3(140, 138, 140), Fb, "Fuzz")
		ball(cl, V3(0.5, 0.5, 0.5) * s, -0.35 * s, 0.1 * s, -0.55 * s, C3(255, 40, 30), Enum.Material.Neon, "Eye")
		ball(cl, V3(0.5, 0.5, 0.5) * s, 0.35 * s, 0.1 * s, -0.55 * s, C3(255, 40, 30), Enum.Material.Neon, "Eye")
		for i = -2, 2 do put(cl, V3(0.14, 0.4, 0.1) * s * (v[1] == "ClumpB" and 1.5 or 0.7), i * 0.22 * s, -0.4 * s, -0.66 * s, C3(250, 246, 230), Sm, "Tooth") end
	end
	local st = prop(g, "SideTable") -- holds the dust clump in the opening only
	put(st, V3(2.4, 0.3, 2.4), 1.7, 3.0, -5.4, WOOD, Wd, "SideTop")
	for _, dx in ipairs({-0.9, 0.9}) do for _, dz in ipairs({-0.9, 0.9}) do put(st, V3(0.3, 2.9, 0.3), 1.7 + dx, 1.45, -5.4 + dz, DARKWOOD, Wd, "SideLeg") end end
	local ey = prop(g, "Eyes") -- two red eyes glinting under the sofa
	for _, sx in ipairs({-0.55, 0.55}) do local e = ball(ey, V3(0.55, 0.45, 0.3), sx, 0, 0, C3(255, 30, 24), Enum.Material.Neon, "Eye"); glow(e, C3(255, 40, 30), 7, 1.5) end
	-- chandelier over the table (drops into the soup)
	local ch = prop(g, "Chandelier")
	put(ch, V3(0.6, 1.2, 0.6), 0, 0, 0, C3(190, 150, 70), Mt, "Hub")
	local cord = put(ch, V3(0.16, 11, 0.16), 0, 6.2, 0, C3(70, 60, 50), Sm, "Cord")
	local ring = put(ch, V3(0.3, 4.2, 4.2), 0, -0.4, 0, C3(190, 150, 70), Mt, "Ring"); ring.Shape = Enum.PartType.Cylinder; ring.CFrame = CF(ring.Position) * A(0, 0, 90)
	for i = 0, 5 do
		local a = rad(i * 60)
		local x, z = math.cos(a) * 2.1, math.sin(a) * 2.1
		put(ch, V3(0.2, 0.9, 0.2), x, 0.2, z, C3(246, 240, 224), Sm, "Candle")
		local b = ball(ch, V3(0.42, 0.55, 0.42), x, 0.85, z, C3(255, 226, 150), Enum.Material.Neon, "Bulb")
		if i % 2 == 0 then glow(b, C3(255, 218, 150), 40, 0.9) end
	end
	-- rug bulge ("the floor rises like bread") and the stuck-out sofa jolt use SWM; the bulge is a rug-red ball under the rug
	local bu = prop(g, "Bulge")
	ball(bu, V3(9, 4, 6), 0, 0, 0, C3(150, 44, 44), Fb, "Bulge")
	return g
end

---------------------------------------------------------------- Biscuit, the Dust bunny. Origin part = ground centre; front = -Z; unit scale = hip-high
local function bunny(root)
	local m = K.group(root, "Bunny")
	local o = put(m, V3(0.2, 0.2, 0.2), 0, 0, 0, C3(255, 255, 255), Sm, "BunnyRoot"); o.Transparency = 1
	local GRAY, LIGHT = C3(150, 150, 158), C3(190, 188, 192)
	local function bit(kind, size, x, y, z, color, mat, rot)
		local p = ball(m, size, x, y, z, color, mat, kind, rot)
		p:SetAttribute("k", kind)
		return p
	end
	bit("Body", V3(2.3, 2.1, 2.4), 0, 1.05, 0, GRAY, Fb)
	bit("Belly", V3(1.6, 1.4, 1.6), 0, 0.75, -0.55, LIGHT, Fb)
	bit("Head", V3(1.7, 1.5, 1.4), 0, 2.05, -0.7, GRAY, Fb)
	bit("Cheek", V3(0.7, 0.6, 0.6), -0.55, 1.8, -1.0, LIGHT, Fb); bit("Cheek", V3(0.7, 0.6, 0.6), 0.55, 1.8, -1.0, LIGHT, Fb)
	bit("Eye", V3(0.34, 0.4, 0.2), -0.4, 2.2, -1.3, C3(255, 30, 24), Enum.Material.Neon); bit("Eye", V3(0.34, 0.4, 0.2), 0.4, 2.2, -1.3, C3(255, 30, 24), Enum.Material.Neon)
	bit("Nose", V3(0.26, 0.2, 0.2), 0, 1.98, -1.4, C3(230, 140, 150), Sm)
	bit("Mouth", V3(0.7, 0.3, 0.12), 0, 1.7, -1.36, C3(60, 14, 18), Sm)
	for _, s in ipairs({-1, 1}) do
		bit("Tooth", V3(0.2, 0.42, 0.1), s * 0.14, 1.55, -1.42, C3(252, 248, 236), Sm)
		bit("Tooth2", V3(0.17, 0.34, 0.1), s * 0.3, 1.86, -1.42, C3(252, 248, 236), Sm)
		bit("Ear", V3(0.55, 2.1, 0.38), s * 0.5, 3.25, -0.55, GRAY, Fb, A(0, 0, -s * 12))
		bit("EarIn", V3(0.3, 1.6, 0.2), s * 0.5, 3.2, -0.76, C3(214, 150, 160), Sm, A(0, 0, -s * 12))
		bit("Foot", V3(0.75, 0.4, 1.1), s * 0.62, 0.2, -0.75, LIGHT, Fb)
	end
	bit("Tail", V3(0.9, 0.9, 0.9), 0, 0.9, 1.25, C3(236, 234, 238), Fb)
	for i = 1, 7 do -- dust tufts
		local a = i * 2.4
		bit("Tuft", V3(0.5, 0.4, 0.5), math.cos(a) * 0.9, 0.7 + (i % 4) * 0.3, math.sin(a) * 0.9, C3(120, 120, 126), Fb)
	end
	return m
end

function S.build()
	local set = workspace.Set
	local old = set:FindFirstChild("SW"); if old then old:Destroy() end
	local root = K.group(set, "SW")
	room(root); sofa(root); sign(root); shelves(root); dining(root); rug(root); props(root); bunny(root)
	local hg = K.group(root, "Heroes")
	local face = {}
	local function who(name, pos, yaw)
		local m = K.person(hg, name, O + pos, 1, {}, nil, name)
		return m
	end
	who("Sam", V3(-1, 0, -4)); who("Dad", V3(-4, 0, -2)); who("Mom", V3(3, 0, -2)); who("Grandpa", V3(-3, 0, 1))
	quiet(root)
	for _, d in ipairs(root.Heroes:GetDescendants()) do if d:IsA("BasePart") then d.CanQuery = true end end
	return #root:GetDescendants()
end
return S
