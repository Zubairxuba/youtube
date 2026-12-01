-- Part 2 (lines 20-37): Mr. Hale, second shadows, Ava, Milo clues, the plan. See ../BRIEF.md for the K/S API.
local V3 = Vector3.new
local G = 1.0 -- assumed sidewalk/lawn height; K.place snaps feet, groundY() reads the real one

local function fx()
	local f = workspace:FindFirstChild("FX")
	if not f then f = Instance.new("Folder"); f.Name = "FX"; f.Parent = workspace end
	return f
end

-- ground height under (x, z), ignoring actors and FX props
local function groundY(x, z)
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = { fx(), workspace:FindFirstChild("Cast") }
	local hit = workspace:Raycast(V3(x, 20, z), V3(0, -60, 0), rp)
	return hit and hit.Position.Y or G
end

-- stand an actor: place + face + idle pose. Everyone but Milo casts a sun shadow.
local function put(K, name, x, z, look, face, anim)
	K.place(name, V3(x, G, z), look)
	K.face(name, face or "neutral", 0)
	K.anim(name, anim or "idle", 0.1)
	K.castShadow(name, name ~= "Milo")
end

-- a time-relative talk: mouth moves from frac of the line for len seconds
local function talkAt(K, S, who, frac, len)
	S.at(S.say0 + (S.say1 - S.say0) * frac, function() K.talk(who, len or (S.say1 - S.say0) * (1 - frac)) end)
end

-- where a flashlight sits in a model's right hand (pointing-arm pose)
local function handOf(m)
	local cf = m:GetPivot()
	return cf.Position + cf.RightVector * 0.9 + cf.LookVector * 1.7 + V3(0, 0.3, 0)
end

-- flat glowing circle on the ground (a flashlight pool)
local function disc(pos, diam, transp)
	local p = Instance.new("Part")
	p.Name = "LightCircle"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CastShadow = false
	p.Shape = Enum.PartType.Cylinder; p.Material = Enum.Material.Neon
	p.Color = Color3.fromRGB(255, 244, 205); p.Transparency = transp or 0.35
	p.Size = V3(0.08, diam, diam)
	p.CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.pi / 2)
	p.Parent = fx()
	return p
end

-- invisible part carrying a SpotLight from `from` to `to`
local function spot(from, to, bright, angle)
	local p = Instance.new("Part")
	p.Name = "Beam"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.Transparency = 1
	p.Size = V3(0.3, 0.3, 0.3); p.CFrame = CFrame.lookAt(from, to)
	local l = Instance.new("SpotLight")
	l.Face = Enum.NormalId.Front; l.Angle = angle or 40; l.Range = 40; l.Brightness = bright or 8
	l.Color = Color3.fromRGB(255, 240, 200); l.Shadows = false; l.Parent = p
	p.Parent = fx()
	return p, l
end

-- soft bounce light in front of a STANDING actor's face (Milo's dark skin goes black in backlit shots); cleared with FX
local function faceLight(K, name)
	local m = K.actor(name)
	local cf = m:GetPivot()
	local head = m:FindFirstChild("Head")
	local p = Instance.new("Part")
	p.Name = "FaceFill"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CastShadow = false
	p.Transparency = 1; p.Size = V3(0.2, 0.2, 0.2)
	p.Position = (head and head.Position or cf.Position + V3(0, 1.5, 0)) + cf.LookVector * 2.5 + V3(0, 0.4, 0)
	local l = Instance.new("PointLight")
	l.Range = 7; l.Brightness = 1.4; l.Color = Color3.fromRGB(255, 222, 195); l.Shadows = false; l.Parent = p
	p.Parent = fx()
end

-- a flashlight prop at `pos` aimed at `to`
local function torch(K, pos, to)
	return K.prop("Flashlight", CFrame.lookAt(pos, to))
end

-- Hale's stall: table + 3 flashlights + price sign. Returns the table-top y.
local STALL = V3(-98.5, G, -8)
local function stall(K)
	local gy = groundY(STALL.X, STALL.Z)
	local t = Instance.new("Part")
	t.Name = "StallTable"; t.Anchored = true; t.Size = V3(3, 2, 5.5)
	t.Color = Color3.fromRGB(110, 78, 50); t.Material = Enum.Material.Wood
	t.CFrame = CFrame.new(STALL.X, gy + 1, STALL.Z); t.Parent = fx()
	local top = gy + 2
	for i = -1, 1 do
		K.prop("Flashlight", CFrame.new(STALL.X + 0.3, top + 0.3, STALL.Z + i * 1.5) * CFrame.Angles(0, math.rad(90), 0))
	end
	K.sign("FLASHLIGHTS\n3 FOR $1", CFrame.lookAt(V3(STALL.X - 1.1, top + 0.9, STALL.Z), V3(STALL.X + 10, top + 0.9, STALL.Z)),
		V3(3.6, 1.4, 0.2), { bg = Color3.fromRGB(245, 220, 90) })
	return top
end

local HALE = V3(-95, G, -14)
local WEST = V3(-100, G, 0)
local st = {} -- handles passed from a line's setup to its run

return {
	---------------------------------------------------------------- 20: Old Mr. Hale, hardware store, flashlights 3 for a dollar
	[20] = {
		clock = 17.3,
		setup = function(K, S)
			K.clearFX()
			K.only("Hale")
			put(K, "Hale", HALE.X, HALE.Z, V3(-60, G, -14), "smile")
			stall(K)
		end,
		run = function(K, S)
			S.at(1.0, function() K.anim("Hale", "wave", 0.2) end)
		end,
		beats = {
			{ frame = "wide", at = V3(-104, 8, -15), from = V3(1, 0.12, 0.25), dist = 1.4 },
			{ frame = "medium", actor = "Hale", angle = -12 },
			{ frame = "insert", at = V3(STALL.X, 2.9, STALL.Z), from = V3(1, 0.25, 0.05), dist = 2.0 },
		},
	},

	---------------------------------------------------------------- 21: every evening he shines one at kids walking home
	[21] = {
		clock = 17.4,
		setup = function(K, S)
			K.clearFX()
			K.only("Hale", "Kid1", "Kid2", "Kid3")
			local gyS = groundY(-96, -17.5)
			K.prop("Chair", CFrame.lookAt(V3(-96.5, gyS, -17.5), V3(-60, gyS, -17.5)))
			put(K, "Hale", HALE.X, HALE.Z, V3(-80, G, -8), "stare", "point")
			-- kids pass the far sidewalk (x -88) walking +Z; Kid2 reaches z -8 right at "hale_light"
			local speed, p = 4, V3(-88, G, -8)
			local z0 = math.max(p.Z - speed * S.ev("hale_light"), -34)
			st.speed, st.z0 = speed, z0
			put(K, "Kid1", -88.4, z0 + 2.2, V3(-88, G, 40))
			put(K, "Kid2", -88.0, z0, V3(-88, G, 40))
			put(K, "Kid3", -87.6, z0 - 2.2, V3(-88, G, 40))
			for _, k in ipairs({ "Kid1", "Kid2", "Kid3" }) do K.face(k, "neutral", 0) end
		end,
		run = function(K, S)
			local hale = K.actor("Hale")
			local hand = handOf(hale)
			local gy = groundY(-88, -8)
			local fl = torch(K, hand, V3(-88, gy, -14))
			local sp, light = spot(hand, V3(-88, gy, -14), 10, 35)
			light.Enabled = false
			local d = disc(V3(-88, gy + 0.06, -14), 4.5, 1)
			for i, k in ipairs({ "Kid1", "Kid2", "Kid3" }) do
				task.spawn(function() K.walk(k, V3(-88 + (i - 2) * 0.4, G, st.z0 + st.speed * (S.dur + 1) + (2 - i) * 2.2), st.speed) end)
			end
			local t0, on = os.clock(), math.max(0, S.ev("hale_light") - 0.3)
			task.spawn(function()
				while d.Parent and os.clock() - t0 < S.dur + 0.5 do
					local kp = K.actor("Kid2"):GetPivot().Position
					local feet = V3(kp.X, gy + 0.06, kp.Z)
					sp.CFrame = CFrame.lookAt(hand, feet)
					d.CFrame = CFrame.new(feet) * CFrame.Angles(0, 0, math.pi / 2)
					if fl then fl:PivotTo(CFrame.lookAt(hand, feet)) end
					if os.clock() - t0 >= on then light.Enabled = true; d.Transparency = 0.35 end
					task.wait(0.03)
				end
			end)
		end,
		beats = {
			{ frame = "wide", at = V3(-92, 3, -14), from = V3(1, 0.12, 0.3) },
			-- close (not medium): a medium camera sat on the kids' path (x -88) and they walked through it
			{ frame = "close", actor = "Hale", angle = 20 },
			-- "right at our feet": follows Kid2 from ahead/east, looking down at the lit circle on her feet
			{ {0, { actor = "Kid2", off = V3(4.5, 2, 5) }, { actor = "Kid2", off = V3(0, -2.4, 0) }, 45},
			  {1, { actor = "Kid2", off = V3(4, 1.8, 4.5) }, { actor = "Kid2", off = V3(0, -2.4, 0) }, 43} },
		},
	},

	---------------------------------------------------------------- 22: everybody said he was creepy
	[22] = {
		clock = 17.4,
		setup = function(K, S)
			K.clearFX()
			K.only("Hale", "Kid1", "Kid2")
			-- side by side on one x, both turned toward the +X camera (was: one seen from behind)
			put(K, "Kid1", -88.5, -5.2, V3(-75, G, -4), "worried")
			put(K, "Kid2", -88.5, -2.6, V3(-75, G, -4), "suspicious")
			put(K, "Hale", HALE.X, HALE.Z, V3(-80, G, -6), "suspicious")
		end,
		run = function(K, S)
			K.talk("Kid1", S.dur * 0.5)
			S.at(S.dur * 0.5, function() K.talk("Kid2", S.dur * 0.4) end)
		end,
		beats = {
			{ frame = "close", actors = { "Kid1", "Kid2" }, side = V3(1, 0, 0), push = 0.06 },
			{ frame = "close", actor = "Hale", height = "low", push = 0.06 },
		},
	},

	---------------------------------------------------------------- 23: "Watch the kid who never needs a flashlight."
	[23] = {
		clock = 17.4,
		setup = function(K, S)
			K.clearFX()
			K.only("Hale", "Sam", "Milo")
			put(K, "Hale", HALE.X, HALE.Z, V3(-86, G, -9), "stare")
			put(K, "Sam", -88, -9, V3(-60, G, -9), "worried")
			put(K, "Milo", -53, -24, V3(-104, G, -24), "neutral")
		end,
		run = function(K, S)
			talkAt(K, S, "Hale", 0.5)
			S.at(S.say0 + (S.say1 - S.say0) * 0.75, function() K.face("Hale", "suspicious", 0.3) end)
		end,
		beats = {
			{ frame = "medium", actor = "Hale", angle = -12, push = 0.05 },
			{ frame = "close", actor = "Hale", angle = 22, height = "low", push = 0.08 },
			{ frame = "close", actor = "Sam", angle = 15 },
			{ frame = "medium", actor = "Milo", angle = 10, push = 0.1 },
		},
	},

	---------------------------------------------------------------- 24: the second shadows got closer (montage)
	[24] = {
		clock = 17.45,
		setup = function(K, S)
			K.clearFX()
			K.only("Kid4", "Kid5", "Okafor", "Kid6")
			put(K, "Kid4", -52, -8, V3(-80, G, -8), "worried")
			put(K, "Kid5", -52, -3, V3(-80, G, -3), "neutral")
			put(K, "Okafor", -88, 22, V3(-60, G, 22), "neutral")
			put(K, "Kid6", -88, 26, V3(-60, G, 26), "scared")
			-- each second shadow lies toward the houses, a little off the real one, and creeps in
			st.sh = {}
			for i, n in ipairs({ "Kid4", "Kid5", "Okafor", "Kid6" }) do
				local sh = K.shadow(n, 0.8)
				local ang = (i % 2 == 0) and -28 or 28
				sh:lie(CFrame.Angles(0, math.rad(ang), 0):VectorToWorldSpace(V3(1, 0, 0)), 2.6)
				st.sh[i] = { sh = sh, f0 = sh.feet, side = (i % 2 == 0) and 1 or -1 }
			end
		end,
		run = function(K, S)
			local t0 = os.clock()
			task.spawn(function()
				while os.clock() - t0 < S.dur do
					local a = math.clamp((os.clock() - t0) / S.dur, 0, 1)
					local off = 3.6 - 2.4 * a -- 3.6 studs away -> 1.2 studs
					for _, e in ipairs(st.sh) do e.sh:moveTo(e.f0 + V3(0, 0, e.side * off)) end
					task.wait(0.03)
				end
			end)
		end,
		beats = {
			{ frame = "wide", at = V3(-52, 3, -5.5), from = V3(-1, 0.45, 0.15), height = "high" },
			-- high, in front of Kid4 + Kid5 (sun behind the lens): both kids and their creeping second shadows on the sidewalk
			-- (the Okafor/Kid6 two-shot looked straight into the sun and washed out)
			{ frame = "insert", at = V3(-48.5, G, -5.5), from = V3(-1, 0, -0.45), dist = 3, height = 9, fov = 55 },
		},
	},

	---------------------------------------------------------------- 25: Ava laughed at the park: "It's just a story"
	[25] = {
		clock = 17.0,
		setup = function(K, S)
			K.clearFX()
			K.only("Ava", "NeighborKid", "Sam")
			put(K, "Ava", -44, -72, V3(-10, G, -72), "laugh", "laugh")
			put(K, "NeighborKid", -42, -66, V3(-44, G, -72), "smile")
			put(K, "Sam", -42, -78, V3(-44, G, -72), "worried")
		end,
		run = function(K, S)
			for t = 1.3, S.dur, 1.3 do S.at(t, function() K.anim("Ava", "laugh", 0.1) end) end
			talkAt(K, S, "Ava", 0.62, (S.say1 - S.say0) * 0.28)
		end,
		beats = {
			{ frame = "wide", at = V3(-36, 4, -73), from = V3(0.2, 0.25, -1) },
			{ frame = "medium", actor = "Ava", angle = -15 },
			{ frame = "close", actor = "Ava", angle = 20, push = 0.06 },
			{ frame = "medium", actors = { "Sam", "NeighborKid" }, side = V3(1, 0, 0) },
		},
	},

	---------------------------------------------------------------- 26: at 7:42 her shadow stood up
	[26] = {
		clock = 17.6,
		setup = function(K, S)
			K.clearFX()
			K.only("Ava")
			put(K, "Ava", -44, -72, V3(-10, G, -72), "neutral")
			K.castShadow("Ava", false) -- the sun shadow is replaced by the fake one
			local sh = K.shadow("Ava", 0.85)
			sh:lie(V3(1, 0, 0), 2.5)
			sh:moveTo(sh.feet + V3(0, 0, -2)) -- 2 studs off her side
			st.sh26 = sh
		end,
		run = function(K, S)
			local t = S.ev("stand_up")
			S.at(t, function() st.sh26:rise(1.1) end)
			S.at(t + 0.4, function() K.face("Ava", "scared", 0.3) end)
		end,
		beats = {
			{ frame = "medium", at = V3(-44, 3.2, -73), from = V3(1, 0.05, 0.3), dist = 1.3, push = 0.05 },
			{ frame = "medium", at = V3(-44, 3.4, -73), from = V3(1, 0.05, -0.3), dist = 1.3, height = "low", push = 0.06 },
			{ frame = "close", actor = "Ava", angle = -15, push = 0.05 },
		},
	},

	---------------------------------------------------------------- 27: it took her hand ... walked her into the trees
	[27] = {
		clock = 17.8,
		setup = function(K, S)
			K.clearFX()
			K.only("Ava")
			put(K, "Ava", -44, -96, V3(-44, G, -130), "stare")
			K.castShadow("Ava", false)
			local sh = K.shadow("Ava", 0.9)
			sh:lie(V3(0, 0, -1), 1)
			sh:moveTo(sh.feet + V3(1.8, 0, 0))
			sh:rise(0.01)
			st.sh27 = sh
		end,
		run = function(K, S)
			local dist = 28
			local secs = math.max(S.dur - 0.5, 3)
			local speed = dist / secs
			local feet = st.sh27.feet
			task.spawn(function() K.walk("Ava", V3(-44, G, -96 - dist), speed) end)
			task.spawn(function() st.sh27:glide(V3(feet.X, feet.Y, feet.Z - dist), secs) end)
			S.at(S.dur * 0.5, function() K.face("Ava", "scared", 0.4) end)
		end,
		beats = {
			-- "took her hand like a friend": follows them from ahead-west (sun behind the lens), Ava + the black figure side by side
			{ {0, { actor = "Ava", off = V3(-3, 1.2, -8) }, { actor = "Ava", off = V3(0.9, 0, 0) }, 45},
			  {1, { actor = "Ava", off = V3(-2.6, 1.1, -7.2) }, { actor = "Ava", off = V3(0.9, 0, 0) }, 43} },
			-- "walked her into the trees": from behind, both walking away into the pines (a back view on purpose)
			{ {0, { actor = "Ava", off = V3(0.9, 3.5, 10) }, { actor = "Ava", off = V3(0.9, 1.2, -4) }, 45},
			  {1, { actor = "Ava", off = V3(0.9, 3.3, 9) }, { actor = "Ava", off = V3(0.9, 1.2, -4) }, 43} },
		},
	},

	---------------------------------------------------------------- 28: her bike, the back wheel still spinning
	[28] = {
		clock = 17.75, -- 17.9 left the bike in near-black under the pines
		setup = function(K, S)
			K.clearFX()
			K.only()
			local bike = workspace.Set:FindFirstChild("Bike")
			if bike then bike:PivotTo(CFrame.new(-38, 1.2, -118) * CFrame.Angles(0, 0.6, math.rad(85))) end
		end,
		run = function(K, S)
			S.at(S.ev("wheel"), function() end) -- the wheel tick sound plays on this event; the camera push sells the spin
		end,
		beats = {
			-- the bike big in frame from above (the wide made it a speck in the dark)
			{ frame = "insert", at = V3(-38, 1.6, -118), from = V3(0.35, 0, 1), dist = 2.6, height = 3.5, fov = 40 },
			{ frame = "insert", at = V3(-38.5, 1.6, -117.5), from = V3(-0.63, 0.22, 0.77), dist = 1.9, push = 0.12 },
			{ frame = "insert", at = V3(-38.5, 1.6, -117.5), from = V3(-0.63, 0.22, 0.77), dist = 1.1, push = 0.18, shake = 0.01 },
		},
	},

	---------------------------------------------------------------- 29: next morning, her name on the water tower
	[29] = {
		clock = 16.8,
		setup = function(K, S)
			K.clearFX()
			K.only()
			K.towerNames({ "A. REED" })
		end,
		run = function(K, S) end,
		beats = {
			-- the whole names panel, camera a little above it so the low sun stays out of frame (the wide was a white sky)
			{ frame = "insert", at = V3(-165, 91, 15), from = V3(1, 0, 0.12), dist = 8.5, height = 4, push = 0.06 },
			{ frame = "insert", at = V3(-165, 90, 13.5), from = V3(1, 0, -0.1), dist = 5, height = 2.5, push = 0.06 },
			-- the new red name: last row, third column (measured on take 1: ~y 87.8, z 12.2 -> 10)
			{ frame = "insert", at = V3(-165, 88.3, 11.2), from = V3(1, 0, 0), dist = 2.6, push = 0.08 },
		},
	},

	---------------------------------------------------------------- 30: I started watching Milo
	[30] = {
		clock = 17.2,
		setup = function(K, S)
			K.clearFX()
			K.only("Sam", "Milo")
			put(K, "Sam", -52, 4, V3(-42, G, 10), "suspicious")
			put(K, "Milo", -42, 10, V3(-52, G, 4), "smile")
		end,
		run = function(K, S) end,
		beats = {
			{ frame = "close", actor = "Sam", angle = -12, push = 0.07 },
			{ frame = "medium", actor = "Milo", angle = 15, push = 0.05 }, -- from Sam's side of the lawn
		},
	},

	---------------------------------------------------------------- 31: no footprints in the sprinkler puddles
	[31] = {
		clock = 17.2,
		setup = function(K, S)
			K.clearFX()
			K.only("Sam", "Milo")
			local gy = groundY(-52, 1.5)
			K.prop("Puddle", CFrame.new(-52, gy + 0.03, 1.5))
			-- Sam's wet prints run beside Milo's path (x -52), 1.7 studs east, so prints vs. no prints sit side by side
			for i = 0, 5 do
				local f = Instance.new("Part")
				f.Name = "Footprint"; f.Anchored = true; f.CanCollide = false; f.CanQuery = false; f.CastShadow = false
				f.Material = Enum.Material.SmoothPlastic; f.Color = Color3.fromRGB(35, 38, 45); f.Transparency = 0.15
				f.Size = V3(0.5, 0.05, 0.95)
				f.CFrame = CFrame.new(-50.3 + ((i % 2 == 0) and -0.35 or 0.35), gy + 0.04, 3.2 + i * 0.75)
				f.Parent = fx()
			end
			put(K, "Sam", -49.5, 8, V3(-70, G, 6), "suspicious")
			put(K, "Milo", -52, -3, V3(-52, G, 40), "smile")
		end,
		run = function(K, S)
			-- crosses the puddle (z 1.5) at ~1.1 s and is past it for the "puddles" beat
			task.spawn(function() K.walk("Milo", V3(-52, G, 14), 4) end)
			S.at(S.dur * 0.6, function() K.anim("Sam", "point", 0.2) end)
		end,
		beats = {
			-- follows Milo (camera rides ahead of him, so he never walks into it): his sneakers splash through the puddle
			{ {0, { actor = "Milo", off = V3(-3.5, 0.5, 6) }, { actor = "Milo", off = V3(0, -1.2, 0) }, 55},
			  {1, { actor = "Milo", off = V3(-3.2, 0.4, 5.4) }, { actor = "Milo", off = V3(0, -1.2, 0) }, 52} },
			-- high from behind the puddle (off his path): the puddle, Sam's prints beside it, Milo's clean steps walking away
			{ frame = "insert", at = V3(-51.5, G, 4), from = V3(-0.25, 0, -1), dist = 2.2, height = 5, fov = 50 },
		},
	},

	---------------------------------------------------------------- 32: Biscuit barked at him, only at him
	[32] = {
		clock = 17.3,
		setup = function(K, S)
			K.clearFX()
			K.only("Milo")
			put(K, "Milo", -46, 9, V3(-40, G, 14), "worried")
			faceLight(K, "Milo")
			local b = workspace.Set:FindFirstChild("Biscuit")
			if b then
				local p = b:GetPivot().Position
				b:PivotTo(CFrame.lookAt(p, V3(-46, p.Y, 9)))
				st.b, st.bcf = b, b:GetPivot()
			end
		end,
		run = function(K, S)
			if not st.b then return end
			task.spawn(function() -- bark hops
				for _ = 1, math.floor(S.dur / 0.3) do
					st.b:PivotTo(st.bcf * CFrame.new(0, 0.35, 0)); task.wait(0.08)
					st.b:PivotTo(st.bcf); task.wait(0.22)
				end
				st.b:PivotTo(st.bcf)
			end)
		end,
		beats = {
			{ frame = "insert", at = V3(-40, 2, 14), from = V3(-0.62, 0.3, -0.78), dist = 1.4, shake = 0.008 },
			-- Milo facing the barking dog (the old point-aimed medium framed only the mailbox and the street)
			{ frame = "medium", actor = "Milo", angle = 25, push = 0.05 },
			{ frame = "close", actor = "Milo", angle = -15, push = 0.06 },
		},
	},

	---------------------------------------------------------------- 33: every photo, Milo is just dark
	[33] = {
		clock = 17.5,
		setup = function(K, S)
			K.clearFX()
			K.only("Sam", "Milo")
			put(K, "Sam", -46.8, 5.2, V3(-70, G, 5.2), "suspicious")
			put(K, "Milo", -44.8, 5.2, V3(-70, G, 5.2), "smile")
			K.darken("Milo", true)
		end,
		run = function(K, S)
			S.at(S.dur - 0.05, function() K.darken("Milo", false) end)
		end,
		beats = {
			{ frame = "medium", actors = { "Sam", "Milo" }, side = V3(-1, 0, 0), angle = 0, polaroid = true, push = 0.02 },
			{ frame = "medium", actors = { "Sam", "Milo" }, side = V3(-1, 0, 0), angle = 12, polaroid = true, push = 0.02 },
			{ frame = "close", actors = { "Sam", "Milo" }, side = V3(-1, 0, 0), angle = -10, polaroid = true, push = 0.02 },
			{ frame = "close", actor = "Milo", angle = 8, push = 0.05 },
		},
	},

	---------------------------------------------------------------- 34: the plan for the longest day
	[34] = {
		clock = 17.9,
		setup = function(K, S)
			K.clearFX()
			K.only("Sam")
			K.darken("Milo", false)
			put(K, "Sam", -46, 4, V3(-70, G, 4), "worried")
		end,
		run = function(K, S)
			S.at(S.dur * 0.35, function() K.face("Sam", "stare", 0.4) end)
		end,
		beats = {
			{ frame = "close", actor = "Sam", angle = 10, push = 0.06 },
			{ frame = "close", actor = "Sam", angle = -15, height = "low", push = 0.08 },
			{ frame = "wide", at = V3(-112, 12, 0), from = V3(1, 0.04, 0), height = "low" },
			{ frame = "medium", actor = "Sam", angle = 20, height = "low", push = 0.06 },
		},
	},

	---------------------------------------------------------------- 35: bought three of Hale's flashlights
	[35] = {
		clock = 17.3,
		setup = function(K, S)
			K.clearFX()
			K.only("Hale", "Sam")
			-- side by side by the stall, both turned toward the street (+X) so the two-shot sees both faces
			put(K, "Hale", -96, -11, V3(-80, G, -13), "smile", "point")
			put(K, "Sam", -95, -14, V3(-80, G, -11), "smile")
			stall(K)
		end,
		run = function(K, S)
			S.at(S.dur * 0.5, function() K.face("Sam", "smile", 0.2) end)
		end,
		beats = {
			{ frame = "medium", actors = { "Hale", "Sam" }, side = V3(1, 0, 0.3), push = 0.05 },
			{ frame = "insert", at = V3(STALL.X, 2.5, STALL.Z), from = V3(1, 0.5, 0), dist = 1.5, push = 0.1 },
			{ frame = "close", actor = "Sam", angle = 12 },
		},
	},

	---------------------------------------------------------------- 36: practiced on Biscuit, the mailbox, own feet in the garage
	[36] = {
		clock = 17.7,
		setup = function(K, S)
			K.clearFX()
			K.only("Sam")
			put(K, "Sam", -44, 9, V3(-40, G, 14), "stare", "point")
			local b = workspace.Set:FindFirstChild("Biscuit")
			if b then local p = b:GetPivot().Position; b:PivotTo(CFrame.lookAt(p, V3(-44, p.Y, 9))) end
			st.cur, st.fl = {}, nil
		end,
		run = function(K, S)
			local sam = K.actor("Sam")
			local function clear() for _, o in ipairs(st.cur) do o:Destroy() end; st.cur = {} end
			-- beam from Sam's hand onto `tgt` (the thing) with a circle at `ground`
			local function beam(tgt, ground, diam)
				clear()
				local hand = handOf(sam)
				local sp = spot(hand, tgt, 12, 35)
				local d = disc(ground, diam)
				st.cur = { sp, d }
				if st.fl then st.fl:PivotTo(CFrame.lookAt(hand, tgt)) end
			end
			st.fl = torch(K, handOf(sam), V3(-40, 2, 14))
			local b = workspace.Set:FindFirstChild("Biscuit")
			local bp = b and b:GetPivot().Position or V3(-40, 2, 14)
			S.at(S.ev("p1"), function() beam(bp, V3(bp.X, groundY(bp.X, bp.Z) + 0.06, bp.Z), 5) end)
			S.at(S.ev("p2"), function()
				local m = workspace.Set:FindFirstChild("Mailbox")
				local mp = m and m:GetPivot().Position or V3(-47.5, 3.5, 12.5)
				K.turn("Sam", mp)
				beam(mp, V3(mp.X, groundY(mp.X, mp.Z) + 0.06, mp.Z), 4)
			end)
			-- "own feet ... garage": dusk, Sam alone on the open lawn (the carport spot put the camera behind the car/wall)
			-- switched at beat 3's start (rel 2.494) instead of p3 (2.929) so the whole beat shows the feet
			S.at(math.min(S.ev("p3"), 2.5), function()
				clear()
				if st.fl then st.fl:Destroy(); st.fl = nil end
				K.setTime(18.05); K.lights(true)
				K.place("Sam", V3(-40, G, 2), V3(-60, G, 2))
				local gy = groundY(-40, 2)
				local hand = handOf(sam)
				local feet = V3(-41.2, gy + 0.06, 2)
				local sp = spot(hand, feet, 4, 40) -- 12 washed the frame out white
				st.cur = { sp, disc(feet, 2.6, 0.6) }
				st.fl = torch(K, hand, feet)
			end)
		end,
		beats = {
			{ frame = "medium", actor = "Sam", angle = 25, push = 0.05 },
			{ frame = "insert", at = V3(-40, 2, 14), from = V3(-0.62, 0.3, -0.78), dist = 1.5, shake = 0.004 },
			-- Sam's sneakers in the flashlight circle, seen from in front and above
			{ frame = "insert", at = V3(-41, G + 0.4, 2), from = V3(-1, 0, 0.35), dist = 1.6, height = 3, fov = 40, push = 0.06 },
			-- his face over the flashlight in the dark
			{ frame = "close", actor = "Sam", angle = 12, height = "low", push = 0.05 },
		},
	},

	---------------------------------------------------------------- 37: point all three at Milo's feet
	[37] = {
		clock = 17.95,
		setup = function(K, S)
			K.clearFX()
			K.only("Sam", "Milo")
			put(K, "Sam", -52, 6, V3(-44, G, 6), "stare", "point")
			put(K, "Milo", -44, 6, V3(-52, G, 6), "smile")
			local gy = groundY(-44.3, 6)
			local feet = V3(-44.3, gy + 0.06, 6)
			for i = -1, 1 do
				local src = V3(-50.2, gy + 3.3, 6 + i * 1.4)
				torch(K, src, feet)
				spot(src, feet, 5, 30)
				disc(feet + V3(0.25 * i, 0, 0.3 * i), 2.2, 0.6)
			end
			faceLight(K, "Milo")
		end,
		run = function(K, S) end,
		beats = {
			{ frame = "close", actor = "Sam", angle = 12, push = 0.06 },
			-- "count his shadow": high over Sam's shoulder, Milo standing in the three light circles (no shadow)
			{ frame = "insert", at = V3(-44.3, G + 0.2, 6), from = V3(-1, 0, -0.6), dist = 2.2, height = 5, aim = 1.5, fov = 50, push = 0.06 },
		},
	},
}
