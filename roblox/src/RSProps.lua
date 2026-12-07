-- "Every Kid In This Town Has A Receipt" (projects/receipt): the Store set (built once at runtime into workspace.Set.Store),
-- the Clerk rig (same API as IAProps.eraser), receipt, shreds, coins, stickers, price gun flash.
local TS = game:GetService("TweenService")
local RS = game:GetService("ReplicatedStorage")
local IA = require(RS:WaitForChild("IAProps"))
local P, text = IA.P, IA.text
local M = {}
local V3, C3, CF, CFA = Vector3.new, Color3.fromRGB, CFrame.new, CFrame.Angles
M.ORG = V3(700, 0, 0)    -- store origin: floor top is y 0.9; aisle runs along +z (door at z -30, counter/back wall at +z)
local FL = 0.9
local RED, DARK, WHITE, SKIN = C3(176, 30, 36), C3(24, 22, 28), C3(246, 244, 238), C3(226, 214, 200)
local rng = Random.new(21)

function M.w(x, h, z) return V3(M.ORG.X + x, FL + h, M.ORG.Z + z) end

---------------------------------------------------------------- the store
function M.build()
	local set = workspace:WaitForChild("Set")
	local old = set:FindFirstChild("Store"); if old then return old end
	local m = Instance.new("Model"); m.Name = "Store"
	local O = M.ORG
	local function Q(name, size, rel, color, mat, shape) return P(m, name, size, CF(O) * rel, color, mat, shape) end
	local wallC, floorC = C3(206, 196, 178), C3(150, 146, 136)
	local f = Q("Floor", V3(26, 0.4, 62), CF(0, FL - 0.2, 0), floorC, Enum.Material.Concrete); f.CanCollide = true; f.CanQuery = true
	for i = -6, 6 do Q("Tile", V3(0.12, 0.05, 62), CF(i * 2, FL + 0.01, 0), C3(122, 118, 110)).CastShadow = false end
	Q("Ceiling", V3(26, 0.4, 62), CF(0, 34, 0), C3(228, 224, 212))
	Q("Back", V3(26, 34, 0.6), CF(0, 17, 31), wallC).CanQuery = true
	Q("Left", V3(0.6, 34, 62), CF(-13, 17, 0), wallC).CanQuery = true
	Q("Right", V3(0.6, 34, 62), CF(13, 17, 0), wallC).CanQuery = true
	Q("FrontL", V3(9, 34, 0.6), CF(-8.5, 17, -31), wallC)
	Q("FrontR", V3(9, 34, 0.6), CF(8.5, 17, -31), wallC)
	Q("FrontTop", V3(8, 24, 0.6), CF(0, 22, -31), wallC)
	for _, s in ipairs({-1, 1}) do Q("DoorGlass", V3(3.8, 9.6, 0.2), CF(s * 2, 5.7, -30.9), C3(96, 126, 150), Enum.Material.Glass).Transparency = 0.45 end
	Q("DoorBar", V3(8, 0.4, 0.4), CF(0, 10.6, -30.8), DARK)
	Q("Night", V3(8, 10, 0.2), CF(0, 5.9, -33), C3(8, 10, 22), Enum.Material.Neon)
	-- red stripe along both walls + ceiling lamps
	for _, s in ipairs({-1, 1}) do Q("Stripe", V3(0.2, 1.4, 62), CF(s * 12.6, 13, 0), RED) end
	for i = 0, 5 do
		local z = -24 + i * 10
		local lamp = Q("Lamp", V3(7, 0.3, 1.6), CF(0, 33.6, z), C3(255, 246, 226), Enum.Material.Neon)
		local L = Instance.new("PointLight"); L.Range = 34; L.Brightness = 1.15; L.Color = C3(255, 238, 214); L.Parent = lamp
	end
	-- gondola shelving along both walls (bays of 6 studs), planks at 1.4 / 4.4 / 7.4 / 10.4, boxes and cans on them
	local cols = {C3(210, 60, 52), C3(236, 196, 62), C3(70, 130, 190), C3(90, 160, 90), C3(226, 226, 220), C3(230, 130, 50), C3(150, 90, 160)}
	local steel = C3(120, 124, 130)
	for _, s in ipairs({-1, 1}) do
		for bay = 0, 8 do
			local z0 = -24 + bay * 6.2
			if not (s == -1 and bay == 6) then   -- bay 5 on the left is the paint-can end cap
				for _, dz in ipairs({-3, 3}) do Q("Post", V3(0.3, 12.6, 0.3), CF(s * 10.2, 7.2, z0 + dz), steel, Enum.Material.Metal) end
				Q("BackPanel", V3(0.2, 12.6, 6), CF(s * 12.6, 7.2, z0), C3(176, 168, 150))
				for _, y in ipairs({1.4, 4.4, 7.4, 10.4}) do
					Q("Plank", V3(3.2, 0.25, 6), CF(s * 11, y, z0), steel, Enum.Material.Metal)
					local z = z0 - 2.8
					while z < z0 + 2.6 do
						local w, h = rng:NextNumber(0.7, 1.3), rng:NextNumber(1.1, 2.3)
						Q("Box", V3(1.8, h, w), CF(s * 11.2, y + 0.12 + h / 2, z + w / 2), cols[rng:NextInteger(1, #cols)])
						z += w + 0.12
					end
				end
			end
		end
	end
	-- paint cans: a stepped display on the left, about 6 studs high (Sam hides behind it)
	for row = 0, 2 do
		for i = 0, 5 - row do
			Q("Can", V3(2.2, 1.6, 1.6), CF(-8.2, FL + 0.9 + row * 1.8, 13.2 + (i - (5 - row) / 2) * 1.8) * CFA(0, 0, math.pi / 2), cols[(i + row) % #cols + 1], Enum.Material.Metal, Enum.PartType.Cylinder)
		end
	end
	Q("PaintSign", V3(4, 1.2, 0.2), CF(-8.2, 7.4, 13.2) * CFA(0, math.pi / 2, 0), DARK)
	-- counter at the back, register, sign stand, clock
	Q("Counter", V3(14, 3.4, 3), CF(-2, FL + 1.7, 24), C3(110, 74, 52), Enum.Material.Wood).CanCollide = true
	Q("CounterTop", V3(14.4, 0.3, 3.4), CF(-2, FL + 3.5, 24), C3(210, 206, 196), Enum.Material.Marble)
	Q("Register", V3(2.8, 1.5, 2), CF(-5.5, FL + 4.4, 24.2), C3(70, 74, 82))
	local scr = Q("RegScreen", V3(2.2, 0.9, 0.1), CF(-5.5, FL + 5.4, 23.4) * CFA(0.35, 0, 0), C3(60, 240, 120), Enum.Material.Neon)
	text(scr, Enum.NormalId.Back, "$ 0.00", DARK, 40)
	local stand = Q("SignStand", V3(3.6, 2.4, 0.2), CF(1, FL + 4.9, 22.8) * CFA(0.12, 0, 0), WHITE)
	text(stand, Enum.NormalId.Front, "FINAL SALE STAMP\n$10\nNO RETURNS, EVER\nBring your receipt before 9", RED, 40)
	Q("SignFoot", V3(0.4, 0.8, 0.4), CF(1, FL + 3.8, 22.8), DARK)
	Q("ClockBox", V3(7, 3.2, 0.4), CF(-6, 24, 30.6), DARK)
	local clk = Q("ClockFace", V3(6.4, 2.8, 0.1), CF(-6, 24, 30.3), C3(30, 12, 12), Enum.Material.Neon)
	M.clockLabel = text(clk, Enum.NormalId.Front, "8:15", C3(255, 70, 60), 40)
	clk.Name = "ClockFace"
	-- back shelf with the boy: left of centre-right
	Q("BackShelfPost", V3(0.3, 11, 0.3), CF(2.5, 6.4, 29.4), steel, Enum.Material.Metal)
	Q("BackShelfPost", V3(0.3, 11, 0.3), CF(11.5, 6.4, 29.4), steel, Enum.Material.Metal)
	for _, y in ipairs({5.2, 10.4}) do Q("BackPlank", V3(9.4, 0.3, 2.6), CF(7, y, 29.4), steel, Enum.Material.Metal) end
	for i = 0, 3 do Q("Box", V3(1.4, 1.8, 1.4), CF(3.6 + i * 2.2, 11.4, 29.4), cols[(i * 2) % #cols + 1]) end
	-- "PRICE: SOLD" tags on the lower plank (the shelf is where kids go)
	for i = 0, 2 do local t = Q("Tag", V3(0.9, 0.5, 0.1), CF(3.6 + i * 3, 4.6, 28.1), C3(255, 236, 120)); text(t, Enum.NormalId.Back, "$", DARK, 40) end
	m.Parent = set
	return m
end

---------------------------------------------------------------- the Clerk: ~11 studs, front = -Z of its base CFrame (feet on the floor)
function M.clerk(base, parent)
	local m = Instance.new("Model"); m.Name = "Clerk"
	local parts = {}
	local function add(kind, name, size, rel, color, mat, shape)
		local p = P(m, name, size, rel, color, mat, shape); parts[#parts + 1] = {p, rel, kind}; return p
	end
	local up = CFA(0, 0, math.pi / 2)
	for s, k in pairs({[-1] = "legL", [1] = "legR"}) do
		add(k, "Leg", V3(4.6, 1.1, 1.1), CF(s * 0.8, 2.4, 0) * up, C3(40, 40, 54), nil, Enum.PartType.Cylinder)
		add(k, "Shoe", V3(1.4, 0.6, 2.0), CF(s * 0.8, 0.3, -0.35), DARK)
	end
	add(nil, "Torso", V3(3.6, 4.2, 2.2), CF(0, 6.8, 0), C3(60, 60, 78))
	add(nil, "Apron", V3(3.0, 3.6, 0.2), CF(0, 6.6, -1.16), RED)
	add(nil, "ApronTop", V3(2.2, 1.4, 0.2), CF(0, 8.6, -1.16), RED)
	add(nil, "Pocket", V3(1.5, 0.9, 0.25), CF(0, 5.7, -1.3), C3(140, 24, 30))
	add(nil, "Strap", V3(0.3, 2.2, 0.15), CF(-1.0, 9.0, -1.1), RED)
	add(nil, "Strap", V3(0.3, 2.2, 0.15), CF(1.0, 9.0, -1.1), RED)
	local tag = add(nil, "NameTag", V3(1.0, 0.5, 0.1), CF(0.9, 7.6, -1.3), WHITE); text(tag, Enum.NormalId.Front, "CLERK", DARK, 40)
	add(nil, "Neck", V3(0.9, 0.7, 0.9), CF(0, 9.2, 0), SKIN)
	add("head", "Head", V3(2.8, 3.0, 2.6), CF(0, 10.8, 0), SKIN)
	local plate = add("head", "BarcodePlate", V3(2.5, 2.8, 0.15), CF(0, 10.8, -1.35), WHITE)
	local bx = -1.0
	local k = 0
	while bx < 1.0 do
		local w = (k % 3 == 0) and 0.22 or ((k % 3 == 1) and 0.1 or 0.16)
		add("head", "Bar", V3(w, 2.0, 0.05), CF(bx + w / 2, 11.1, -1.46), DARK)
		bx += w + (k % 2 == 0 and 0.1 or 0.16); k += 1
	end
	local num = add("head", "Digits", V3(2.0, 0.4, 0.05), CF(0, 9.85, -1.46), WHITE); text(num, Enum.NormalId.Front, "0 41507 22816 9", DARK, 50)
	add("head", "Cap", V3(3.0, 0.7, 2.8), CF(0, 12.5, -0.1), RED)
	add("head", "Brim", V3(2.8, 0.2, 1.2), CF(0, 12.25, -1.7), C3(140, 24, 30))
	for s, kk in pairs({[-1] = "armL", [1] = "armR"}) do
		add(kk, "Arm", V3(4.8, 0.7, 0.7), CF(s * 2.3, 6.9, 0) * up, C3(60, 60, 78), nil, Enum.PartType.Cylinder)
		add(kk, "Glove", V3(1.3, 1.5, 1.0), CF(s * 2.3, 3.9, 0), WHITE)
		for i = -1, 1 do add(kk, "Finger", V3(0.34, 1.1, 0.36), CF(s * 2.3 + i * 0.4, 2.85, 0), WHITE) end
	end
	-- price gun in the right hand
	add("armR", "GunBody", V3(0.8, 0.9, 1.8), CF(2.3, 3.4, -1.2), C3(230, 190, 40))
	add("armR", "GunGrip", V3(0.7, 1.4, 0.7), CF(2.3, 2.7, -0.7), C3(230, 190, 40))
	add("armR", "GunBarrel", V3(0.5, 0.5, 1.0), CF(2.3, 3.6, -2.4), DARK)
	add("armR", "StampHandle", V3(0.5, 1.2, 0.5), CF(2.3, 2.2, 0), C3(120, 70, 40)).Transparency = 1
	add("armR", "StampHead", V3(1.4, 0.4, 1.2), CF(2.3, 1.4, 0), RED).Transparency = 1
	m.Parent = parent or workspace.FX
	local rig = {m = m, base = base, yaw = 0, armL = 0.12, armR = 0.12, ph = 0, bob = 0, lean = 0}
	function rig.apply()
		local root = CF(0, rig.bob, 0) * rig.base * CFA(-rig.lean, 0, 0)
		for _, q in ipairs(parts) do
			local p, rel, k2 = q[1], q[2], q[3]
			if k2 == "head" then rel = CF(0, 10.8, 0) * CFA(0, rig.yaw, 0) * CF(0, -10.8, 0) * rel
			elseif k2 == "armL" or k2 == "armR" then
				local H = V3(k2 == "armL" and -2.3 or 2.3, 8.9, 0)
				rel = CF(H) * CFA(rig[k2], 0, 0) * CF(-H) * rel   -- + = arm swings forward (toward -Z)
			elseif k2 == "legL" or k2 == "legR" then
				local H = V3(k2 == "legL" and -0.8 or 0.8, 4.7, 0)
				rel = CF(H) * CFA(math.sin(rig.ph) * 0.4 * (k2 == "legL" and 1 or -1), 0, 0) * CF(-H) * rel
			end
			p.CFrame = root * rel
		end
	end
	function rig.prop(which)   -- "gun" or "stamp" in the right hand
		for _, q in ipairs(parts) do
			local n = q[1].Name
			if n:sub(1, 3) == "Gun" then q[1].Transparency = which == "gun" and 0 or 1 elseif n:sub(1, 5) == "Stamp" then q[1].Transparency = which == "stamp" and 0 or 1 end
		end
	end
	function rig.hand(side) -- world position of the glove (side = "armL"/"armR")
		for _, q in ipairs(parts) do if q[3] == side and q[1].Name == "Glove" then return q[1].Position end end
	end
	rig.apply()
	return rig
end

---------------------------------------------------------------- receipt: a long white slip with the rule on it; cf = centre, text on its Front (-Z face of cf looks along LookVector)
function M.receipt(cf, parent)
	local p = P(parent or workspace.FX, "Receipt", V3(2.4, 5.4, 0.08), cf, C3(250, 248, 240))
	for _, face in ipairs({Enum.NormalId.Front, Enum.NormalId.Back}) do text(p, face, "EVERY KID\nIN THIS TOWN\nHAS A\nRECEIPT", C3(20, 20, 30), 90, Enum.Font.Code) end
	return p
end

-- a purse (box + strap) at cf (bottom centre), opening up
function M.purse(cf, parent)
	local m = Instance.new("Model"); m.Name = "Purse"
	local c = C3(120, 70, 50)
	P(m, "Body", V3(3.6, 2.8, 1.6), cf * CF(0, 1.4, 0), c)
	P(m, "Flap", V3(3.7, 0.4, 1.7), cf * CF(0, 2.9, 0), C3(96, 54, 38))
	P(m, "Clasp", V3(0.5, 0.5, 0.15), cf * CF(0, 2.5, -0.85), C3(230, 190, 60), Enum.Material.Metal)
	P(m, "Strap", V3(0.3, 2.6, 0.3), cf * CF(-1.3, 4.0, 0), C3(96, 54, 38))
	P(m, "Strap", V3(0.3, 2.6, 0.3), cf * CF(1.3, 4.0, 0), C3(96, 54, 38))
	P(m, "StrapTop", V3(2.9, 0.3, 0.3), cf * CF(0, 5.3, 0), C3(96, 54, 38))
	m.Parent = parent or workspace.FX
	return m
end

-- 13 receipt shreds at a point (flat white flakes), returns the list
function M.shreds(pos, n, parent)
	local out = {}
	for i = 1, n do
		local s = P(parent or workspace.FX, "Shred", V3(0.5 + rng:NextNumber() * 0.3, 0.04, 0.35 + rng:NextNumber() * 0.4), CF(pos) * CFA(rng:NextNumber() * 2, rng:NextNumber() * 6, rng:NextNumber() * 2), C3(250, 248, 240))
		s.CastShadow = false; out[i] = s
	end
	return out
end

function M.coin(pos, parent)
	return P(parent or workspace.FX, "Coin", V3(0.12, 0.6, 0.6), CF(pos), C3(236, 196, 60), Enum.Material.Metal, Enum.PartType.Cylinder)
end

-- blank price sticker welded to a head's front (cf of the head)
function M.sticker(head)
	local p = P(head.Parent, "Sticker", V3(1.3, 1.0, 0.08), head.CFrame * CF(0, head.Size.Y * 0.12, -head.Size.Z / 2 - 0.14), C3(250, 250, 244))
	p.Anchored = false; p.Massless = true
	local wc = Instance.new("WeldConstraint"); wc.Part0 = head; wc.Part1 = p; wc.Parent = p
	return p
end

-- a bright white flash ring (the BEEP) at pos, 0.25 s
function M.beep(pos)
	local f = P(workspace.FX, "Beep", V3(0.2, 0.2, 0.2), CF(pos), C3(255, 240, 160), Enum.Material.Neon, Enum.PartType.Ball)
	TS:Create(f, TweenInfo.new(0.25), {Size = V3(1.8, 1.8, 1.8), Transparency = 1}):Play()
	task.delay(0.3, function() f:Destroy() end)
end

return M
