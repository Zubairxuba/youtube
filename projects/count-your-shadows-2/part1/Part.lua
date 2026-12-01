-- Count Your Shadows 2, Part 1 (script lines 1-19: world-building + Milo intro)
local function V(x, y, z) return Vector3.new(x, y, z) end

------------------------------------------------------------------ helpers
local function fx() return workspace:FindFirstChild("FX") or workspace end

-- ground height under (x, z); the ray starts at startY so indoor scenes do not land on the roof
local function groundY(x, z, startY)
	local skip = {workspace.Cast}
	if workspace:FindFirstChild("FX") then table.insert(skip, workspace.FX) end
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = skip
	local hit = workspace:Raycast(V(x, startY or 30, z), V(0, -90, 0), rp)
	return hit and hit.Position.Y or 1
end

-- head tilt (rad, + = look down) through the neck joint's C0; always reset to 0 at the line's end
local function headTilt(K, name, rad)
	pcall(function()
		local n = K.actor(name):FindFirstChild("Neck", true)
		if not (n and n:IsA("Motor6D")) then return end
		local c0 = n:GetAttribute("C0orig")
		if not c0 then c0 = n.C0; n:SetAttribute("C0orig", c0) end
		n.C0 = c0 * CFrame.Angles(-rad, 0, 0)
	end)
end

-- clean slate: no old props/shadows, lamps off, only these actors on set, all idle / neutral / head level
local function stage(K, ...)
	K.clearFX()
	K.lights(false, "Lamp")
	K.only(...)
	for _, n in ipairs({...}) do
		K.anim(n, "idle", 0.1); K.face(n, "neutral", 0); headTilt(K, n, 0)
	end
end

-- K.walk does not wait for arrival, but the brief says to spawn it
local function go(K, name, pos, speed) task.spawn(K.walk, name, pos, speed) end

-- one-shot gesture that freezes on its pose after `hold` seconds (anims are not looped); the next K.anim(...,"idle") releases it
local function gesture(K, name, which, hold)
	local t = K.anim(name, which, 0.2)
	t:AdjustSpeed(1)
	task.delay(hold or 0.7, function() if t.IsPlaying then t:AdjustSpeed(0) end end)
end

-- mouth flap for a fraction a..b of the spoken part of the line
local function talkPart(K, S, name, a, b)
	local L = S.say1 - S.say0
	S.at(S.say0 + L * a, function() K.talk(name, L * (b - a)) end)
end

-- a fake sun shadow lying east (+X) from the actor's feet
local function sunShadow(K, name, opacity, stretch, dir)
	local sh = K.shadow(name, opacity)
	sh:lie(dir or V(1, 0, 0.12), stretch or 3)
	return sh
end

local function fade(sh, from, to, secs)
	local n = math.max(1, math.floor(secs / 0.05))
	for i = 1, n do sh:opacity(from + (to - from) * i / n); task.wait(0.05) end
end

-- Sam and Milo on the near sidewalk (x ~ -51), both 3/4 toward the lens (east) and a little toward each other
local function pair(K)
	K.place("Sam", V(-51, 1, 3.5), V(-43, 1, 0.5))
	K.place("Milo", V(-51, 1, 0), V(-43, 1, 3))
end
local PAIR_SIDE = V(1, 0, 0)

-- Milo alone on the sidewalk facing east, sun at his back
local function milo_alone(K)
	K.place("Milo", V(-51, 1, 1.75), V(-30, 1, 1.75))
end

-- sprinkler: a small Part with a spraying, spinning ParticleEmitter
local function sprinkler(pos)
	local p = Instance.new("Part")
	p.Name = "Sprinkler"; p.Anchored = true; p.CanCollide = false; p.Size = V(0.5, 0.5, 0.5)
	p.Color = Color3.fromRGB(70, 70, 75); p.Material = Enum.Material.Metal; p.Parent = fx()
	local e = Instance.new("ParticleEmitter")
	e.Rate = 140; e.Lifetime = NumberRange.new(0.7, 1.1); e.Speed = NumberRange.new(9, 12)
	e.SpreadAngle = Vector2.new(6, 6); e.Acceleration = V(0, -30, 0)
	e.Size = NumberSequence.new(0.22, 0.12); e.Transparency = NumberSequence.new(0.25, 1)
	e.Color = ColorSequence.new(Color3.fromRGB(215, 235, 255)); e.LightEmission = 0.5; e.Parent = p
	task.spawn(function()
		local a = 0
		while p.Parent do
			a += 0.22
			p.CFrame = CFrame.new(pos) * CFrame.Angles(0, a, 0) * CFrame.Angles(math.rad(28), 0, 0)
			task.wait(0.03)
		end
	end)
	return p
end

-- centre of the names panel's front face on the water tower (falls back to a guess)
local function towerFace()
	local p = workspace.Set:FindFirstChild("TowerNames")
	if not (p and p:IsA("BasePart")) then return V(-164.4, 91, 15) end
	local cf, s = p.CFrame, p.Size
	local axes = {{s.X, cf.RightVector}, {s.Y, cf.UpVector}, {s.Z, cf.LookVector}}
	table.sort(axes, function(a, b) return a[1] < b[1] end)
	local n = axes[1][2]
	if n.X < 0 then n = -n end
	return p.Position + n * (axes[1][1] / 2 + 0.05)
end

-- yellow warning board at the end of Birch Street (+ a post), facing north-east
local SIGN_POS = V(-58, 4.5, -40)
local SIGN_DIR = V(0.6, 0, 0.8)
local function birchSign(K)
	K.sign("COUNT TO ONE.\nTHEN GO INSIDE.", CFrame.lookAt(SIGN_POS, SIGN_POS + SIGN_DIR), V(3.2, 3.2, 0.2),
		{bg = Color3.fromRGB(250, 205, 35), fg = Color3.fromRGB(25, 25, 25)})
	local post = Instance.new("Part")
	post.Anchored = true; post.CanCollide = false; post.Size = V(0.35, 6, 0.35)
	post.CFrame = CFrame.new(V(SIGN_POS.X, 3.1, SIGN_POS.Z) - SIGN_DIR * 0.25)
	post.Color = Color3.fromRGB(60, 45, 35); post.Material = Enum.Material.Wood; post.Parent = fx()
end

------------------------------------------------------------------ the part
local FY = groundY(162, -220, 6) -- classroom floor height (camera keys below are built from it)
local OKY = groundY(-23, 88.5, 20) -- Mrs. Okafor's lawn height at the sprinkler

return {
	-- 1: sunset over the street and the water tower, Sam, his long shadow
	[1] = {
		clock = 17.0,
		setup = function(K, S)
			stage(K, "Sam")
			K.place("Sam", V(-52, 1, 0.5), V(-30, 1, 0.5))
			sunShadow(K, "Sam", 0.9, 3, V(1, 0, 0))
		end,
		beats = {
			{ {0, V(-36, 30, 6), V(-150, 50, 10), 70}, {1, V(-40, 26, 6), V(-150, 47, 10), 64} }, -- high establishing: street + tower
			{frame = "medium", actor = "Sam", angle = 8},
			{frame = "insert", at = V(-46, 1.1, 0.5), from = V(1, 0, 0.2), dist = 1.7, height = 4},
		},
	},

	-- 2: one shadow is fine; a second one fades in behind him
	[2] = {
		clock = 17.1,
		setup = function(K, S)
			stage(K, "Sam")
			K.place("Sam", V(-52, 1, 0.5), V(-30, 1, 0.5))
			sunShadow(K, "Sam", 0.9, 2.5, V(1, 0, 0))
			-- the intruder points the other way: behind him, toward the setting sun
			S.sh2 = sunShadow(K, "Sam", 0, 2.5, V(-1, 0, 0.3))
		end,
		run = function(K, S)
			S.at(S.ev("two1"), function() task.spawn(fade, S.sh2, 0, 0.85, 0.5) end)
			S.at(S.ev("two1") + 0.5, function() K.face("Sam", "worried", 0.5) end)
		end,
		beats = {
			-- high, in front of Sam along the shadow: his face + feet at the top, the long shadow running down the lit lawn
			{frame = "insert", at = V(-49, 1, 0.5), from = V(1, 0, 0.15), dist = 3.4, height = 9, fov = 52},
			{frame = "medium", actor = "Sam", height = "high", dist = 1.7},
			-- near top-down: Sam in the middle, his shadow below him, the second one stretching away behind him
			{frame = "insert", at = V(-54, 1, 1.2), from = V(1, 0, 0.1), dist = 2.3, height = 14, fov = 60},
			{frame = "close", actor = "Sam", angle = -12},
		},
	},

	-- 3: 7:42 on a clock; the street freezes
	[3] = {
		clock = 17.2,
		setup = function(K, S)
			stage(K, "Kid1", "Kid2", "Kid3", "NeighborKid")
			local pos = V(-35, 5.3, 6.5)
			local post = Instance.new("Part")
			post.Anchored = true; post.CanCollide = false; post.Size = V(0.4, 6, 0.4)
			post.CFrame = CFrame.new(V(pos.X + 0.4, 3.1, pos.Z)); post.Color = Color3.fromRGB(70, 52, 38)
			post.Material = Enum.Material.Wood; post.Parent = fx()
			K.sign("7:42", CFrame.lookAt(pos, pos + V(-1, 0, 0)), V(2.6, 2, 0.25),
				{bg = Color3.new(0, 0, 0), fg = Color3.fromRGB(255, 70, 30), font = Enum.Font.Code, glow = true})
			-- everybody walks north toward the lens and halts at "stops": start = target - speed * time
			local t = math.max(S.ev("stop"), 1)
			S.walkers = {
				{"Kid1", -54, -4, 4}, {"Kid2", -60, -8, 3.6}, {"Kid3", -66, -6, 4.2}, {"NeighborKid", -70, -10, 3.8},
			}
			for _, w in ipairs(S.walkers) do
				K.place(w[1], V(w[2], 1, w[3] - w[4] * t), V(w[2], 1, 60))
			end
		end,
		run = function(K, S)
			for _, w in ipairs(S.walkers) do go(K, w[1], V(w[2], 1, w[3]), w[4]) end
			S.at(S.ev("stop"), function()
				for _, w in ipairs(S.walkers) do
					K.anim(w[1], "idle", 0.2); K.face(w[1], "worried", 0.3)
				end
			end)
		end,
		beats = {
			{frame = "insert", at = V(-35, 5.3, 6.5), from = V(-1, 0, 0), dist = 2.6, push = 0.05},
			{frame = "wide", at = V(-62, 1, -8), from = V(0, 0, 1), dist = 1.4, push = 0.05},
			{frame = "full", actors = {"Kid1", "Kid2"}, side = V(0, 0, 1)},
		},
	},

	-- 4: bikes, lawnmowers, sprinklers; everybody looks down
	[4] = {
		clock = 17.25,
		setup = function(K, S)
			stage(K, "NeighborKid", "Okafor")
			K.place("NeighborKid", V(-52, 1, 28), V(-30, 1, 28))
			K.place("Okafor", V(-19, 1, 88.5), V(-60, 1, 88.5))
			-- the sprinkler sits 4 studs in front of her, so the sprinkler insert has her standing behind it
			sprinkler(V(-23, OKY + 0.3, 88.5))
			S.who = {"NeighborKid", "Okafor"}
		end,
		run = function(K, S)
			-- heads go down as beat 3 ("everybody looks down") starts, so its frame shows it
			S.at(math.min(S.ev("look_down"), 2.6), function()
				for _, n in ipairs(S.who) do K.face(n, "worried", 0.3); headTilt(K, n, 0.55) end
			end)
			S.at(S.dur - 0.03, function() for _, n in ipairs(S.who) do headTilt(K, n, 0) end end)
		end,
		beats = {
			{frame = "medium", actor = "NeighborKid"},
			-- sprinkler in the foreground, Mrs. Okafor full-length behind it, facing the lens
			{frame = "insert", at = V(-23, OKY + 0.5, 88.5), from = V(-1, 0, 0.08), dist = 2, height = 2, aim = 2, fov = 40},
			{frame = "medium", actor = "Okafor", height = "high", angle = -20, push = 0.1},
		},
	},

	-- 5: the sign at the end of Birch Street
	[5] = {
		clock = 17.3,
		setup = function(K, S)
			stage(K, "Kid1", "Kid2")
			birchSign(K)
			-- kids start just north of the sign camera (-51.7, -31.6) and walk away from it, toward the beat-2 camera
			K.place("Kid1", V(-56.5, 1, -28), V(-56.5, 1, 40))
			K.place("Kid2", V(-54.5, 1, -29.5), V(-54.5, 1, 40))
		end,
		run = function(K, S)
			go(K, "Kid1", V(-56.5, 1, -21), 2.4)
			go(K, "Kid2", V(-54.5, 1, -23), 2.2)
		end,
		beats = {
			{frame = "insert", at = SIGN_POS, from = SIGN_DIR, dist = 3, push = 0.06},
			{ {0, V(-50, 5, -8), V(-58, 3, -38), 42}, {1, V(-52, 4.5, -14), V(-58, 3.5, -38), 40} },
			{frame = "insert", at = SIGN_POS, from = SIGN_DIR, dist = 2.4, angle = -25, push = 0.1},
			{frame = "medium", actor = "Kid1", angle = 15},
		},
	},

	-- 6: since 1971 ... 31 people: slow push on the tower
	[6] = {
		clock = 17.35,
		setup = function(K, S)
			stage(K)
			K.towerNames({})
		end,
		beats = {
			{frame = "wide", at = V(-165, 91, 15), from = V(1, -0.15, 0), dist = 3, push = 0.25},
			{frame = "insert", at = V(-165, 91, 15), from = V(1, -0.15, 0), dist = 7, push = 0.15},
			{frame = "insert", at = V(-165, 90.5, 15), from = V(1, 0, 0.1), dist = 4, angle = 14, push = 0.12},
		},
	},

	-- 7: the names; the paint never dries
	[7] = {
		clock = 17.4,
		setup = function(K, S)
			stage(K)
			K.towerNames({})
		end,
		run = function(K, S)
			local face = towerFace()
			for i, zoff in ipairs({-0.9, 0.5, 1.8}) do
				S.at(S.ev("dries") - 0.9 + i * 0.35, function()
					local p = Instance.new("Part")
					p.Name = "Drip"; p.Anchored = true; p.CanCollide = false; p.CastShadow = false
					p.Color = Color3.fromRGB(190, 15, 15); p.Reflectance = 0.2; p.Parent = fx()
					task.spawn(function()
						local t0, y0 = os.clock(), face.Y - 0.6
						while p.Parent do
							local u = (os.clock() - t0) / 2.5
							if u > 1 then break end
							local len = 0.15 + 2.2 * u
							p.Size = V(0.1, len, 0.1)
							p.Position = V(face.X, y0 - len / 2, face.Z + zoff)
							task.wait()
						end
					end)
				end)
			end
		end,
		beats = {
			{frame = "insert", at = V(-165, 91, 15), from = V(1, -0.15, 0), dist = 6, push = 0.1},
			{frame = "insert", at = V(-165, 90, 15), from = V(1, 0, 0), dist = 2.4, push = 0.1},
			{frame = "insert", at = V(-165, 87.5, 15.5), from = V(1, 0, 0), dist = 2, push = 0.06},
		},
	},

	-- 8: kids count shadows before they read; Sam smiles
	[8] = {
		clock = 17.3,
		setup = function(K, S)
			stage(K, "Kid1", "Kid2", "Sam")
			K.place("Kid1", V(-52, 1, -9), V(-30, 1, -9))
			K.place("Kid2", V(-52, 1, -6), V(-30, 1, -6))
			K.place("Sam", V(-52, 1, -1), V(-30, 1, -1))
			K.face("Kid1", "smile", 0); K.face("Kid2", "smile", 0); K.face("Sam", "smile", 0)
			sunShadow(K, "Kid1", 0.8, 3, V(1, 0, 0)); sunShadow(K, "Kid2", 0.8, 3, V(1, 0, 0))
		end,
		run = function(K, S)
			S.at(0.3, function() gesture(K, "Kid1", "point", 0.6) end)
			S.at(1.1, function() gesture(K, "Kid2", "point", 0.6) end)
			S.at(2.35, function() gesture(K, "Sam", "point", 0.6) end) -- "my first word was one"
		end,
		beats = {
			{frame = "medium", actors = {"Kid1", "Kid2"}, side = V(1, 0, 0), height = "high"},
			{frame = "close", actor = "Sam", angle = -10, push = 0.1},
		},
	},

	-- 9: Friday shadow drill, the classroom
	[9] = {
		clock = 17.3,
		setup = function(K, S)
			local names = {"Kid1", "Kid2", "Kid3", "Sam", "Kid4", "Kid5", "Kid6"}
			stage(K, table.unpack(names))
			-- y = -14 so K.place's ray starts at y = 6, under the classroom roof
			for i, n in ipairs(names) do
				local z = -229 + (i - 1) * 3
				K.place(n, V(162, -14, z), V(140, -14, z))
				K.face(n, "worried", 0); headTilt(K, n, 0.5)
				sunShadow(K, n, 0.8, 2, V(1, 0, 0))
			end
			S.names = names
		end,
		run = function(K, S)
			S.at(S.ev("drill"), function() for _, n in ipairs(S.names) do K.face(n, "stare", 0.2) end end)
			S.at(S.dur - 0.03, function() for _, n in ipairs(S.names) do headTilt(K, n, 0) end end)
		end,
		beats = {
			{ {0, V(166, FY + 5.5, -207.5), V(160, FY + 2.5, -222), 52}, {1, V(165, FY + 4.8, -209), V(160, FY + 2.3, -222), 48} },
			{frame = "close", actor = "Sam", push = 0.06},
			-- "face the window": from the window side, the row of kids facing the lens, heads down, receding diagonally
			{ {0, V(151, FY + 4.6, -212), V(162, FY + 2.6, -221), 50}, {1, V(151.6, FY + 4.4, -212.8), V(162, FY + 2.6, -221), 47} },
			{frame = "extreme", actor = "Sam", push = 0.15},
		},
	},

	-- 10: Milo checked mine, I checked his
	[10] = {
		clock = 17.4,
		setup = function(K, S)
			stage(K, "Sam", "Milo")
			pair(K)
			K.face("Sam", "smile", 0); K.face("Milo", "smile", 0)
			sunShadow(K, "Sam", 0.85, 3, V(1, 0, 0.1))
		end,
		run = function(K, S)
			local L = S.say1 - S.say0
			S.at(S.say0 + L * 0.1, function() gesture(K, "Milo", "point", 0.6) end)
			S.at(S.say0 + L * 0.6, function() K.anim("Milo", "idle", 0.2); gesture(K, "Sam", "point", 0.6) end)
		end,
		beats = {
			{frame = "medium", actors = {"Sam", "Milo"}, side = PAIR_SIDE},
			{frame = "close", actor = "Sam", angle = -12},
			{frame = "close", actor = "Milo", angle = 12},
		},
	},

	-- 11: "Just one?"
	[11] = {
		clock = 17.45,
		setup = function(K, S)
			stage(K, "Sam", "Milo")
			pair(K)
			K.face("Milo", "smile", 0.2); K.face("Sam", "neutral", 0)
			sunShadow(K, "Sam", 0.85, 3, V(1, 0, 0.1))
		end,
		run = function(K, S) talkPart(K, S, "Milo", 0, 1) end,
		beats = {
			{frame = "close", actor = "Milo", angle = 5},
			{frame = "close", actor = "Milo", angle = -20, push = 0.12},
		},
	},

	-- 12: "Just one."
	[12] = {
		clock = 17.5,
		setup = function(K, S)
			stage(K, "Sam", "Milo")
			pair(K)
			K.face("Sam", "smile", 0.2); K.face("Milo", "smile", 0)
			sunShadow(K, "Sam", 0.85, 3, V(1, 0, 0.1))
		end,
		run = function(K, S) talkPart(K, S, "Sam", 0, 1) end,
		beats = {
			{frame = "close", actor = "Sam", angle = -5},
			{frame = "close", actor = "Sam", angle = 22, push = 0.12},
		},
	},

	-- 13: 2,000 times: a montage, the light changes on every beat
	[13] = {
		clock = 17.0,
		setup = function(K, S)
			stage(K, "Sam", "Milo")
			pair(K)
			K.face("Sam", "smile", 0); K.face("Milo", "smile", 0)
			sunShadow(K, "Sam", 0.85, 3, V(1, 0, 0.1))
		end,
		run = function(K, S)
			S.at(1.2, function() K.setTime(17.5) end)
			S.at(2.4, function() K.setTime(17.9) end)
		end,
		beats = {
			{frame = "medium", actors = {"Sam", "Milo"}, side = PAIR_SIDE, angle = 25},
			{frame = "full", actors = {"Sam", "Milo"}, side = PAIR_SIDE, angle = -30, height = "low"},
		},
	},

	-- 14: the orange beanie
	[14] = {
		clock = 17.5,
		setup = function(K, S)
			stage(K, "Sam", "Milo")
			pair(K)
			K.face("Sam", "smile", 0); K.face("Milo", "smile", 0)
			sunShadow(K, "Sam", 0.85, 3, V(1, 0, 0.1))
		end,
		run = function(K, S)
			S.at(0.4, function() gesture(K, "Milo", "point", 0.7) end)
			talkPart(K, S, "Milo", 0.58, 0.95)
			S.at(S.say0 + (S.say1 - S.say0) * 0.58, function() K.anim("Milo", "idle", 0.3); K.face("Milo", "smile", 0.2) end)
		end,
		beats = {
			{frame = "medium", actor = "Milo", angle = 8},
			{frame = "insert", at = V(-51, 5.6, 3.5), from = V(0.94, 0, -0.35), dist = 1.1, height = 1, push = 0.08}, -- Sam's head
			{frame = "medium", actors = {"Sam", "Milo"}, side = PAIR_SIDE, angle = -20},
			{frame = "close", actor = "Milo", angle = -8},
			{frame = "close", actor = "Sam", angle = 12},
		},
	},

	-- 15: Milo was weird about sunsets
	[15] = {
		clock = 17.6,
		setup = function(K, S)
			stage(K, "Milo")
			milo_alone(K)
			K.face("Milo", "stare", 0.4)
		end,
		beats = {
			{frame = "close", actor = "Milo", angle = 0},
			{frame = "extreme", actor = "Milo", angle = 10, push = 0.14},
		},
	},

	-- 16: always the sun at his back (camera east, looking west, low)
	[16] = {
		clock = 17.8,
		setup = function(K, S)
			stage(K, "Milo")
			milo_alone(K)
			K.face("Milo", "stare", 0)
		end,
		beats = {
			-- closer than a plain medium so the camera fill light reaches his backlit face
			{frame = "medium", actor = "Milo", height = "low", dist = 0.75, angle = -15},
			-- "always": high full shot, the sun behind him and no shadow on the lit ground in front of him
			{frame = "full", actor = "Milo", height = "high", angle = 10},
		},
	},

	-- 17: his shadow moves a second late
	[17] = {
		clock = 17.6,
		setup = function(K, S)
			stage(K, "Milo")
			K.place("Milo", V(-52, 1, -9), V(-52, 1, 60))
			K.face("Milo", "neutral", 0)
		end,
		run = function(K, S)
			local ls = K.lateShadow("Milo", 1.0)
			S.at(0.3, function() go(K, "Milo", V(-52, 1, 22), 4.5) end)
			S.at(S.dur - 0.05, function() ls:stop() end)
		end,
		beats = {
			{frame = "full", actor = "Milo", height = "high"}, -- high: the lagging shadow on the ground behind him is in frame
			{ {0, {actor = "Milo", off = V(-8, 3.5, -1)}, {actor = "Milo_Shadow", off = V(0, 0, 0)}, 46},
			  {1, {actor = "Milo", off = V(-7, 3.2, -0.5)}, {actor = "Milo_Shadow", off = V(0, 0, 0)}, 42} },
			{frame = "medium", actor = "Milo", push = 0},
		},
	},

	-- 18: never under a streetlight: Sam walks through the lamp light, Milo steps around it on the lawn
	[18] = {
		clock = 17.9,
		setup = function(K, S)
			stage(K, "Sam", "Milo")
			K.lights(true, "Lamp")
			K.place("Sam", V(-52, 1, -22), V(-52, 1, 60))
			K.place("Milo", V(-49, 1, -22), V(-49, 1, 60))
		end,
		run = function(K, S)
			go(K, "Sam", V(-52, 1, -3), 4.5)
			go(K, "Milo", V(-43, 1, -14), 4.5)
			S.at(2.3, function() go(K, "Milo", V(-47, 1, -3), 4.5) end)
		end,
		beats = {
			{frame = "full", actors = {"Sam", "Milo"}, side = V(0, 0, 1)},
			{frame = "medium", actor = "Milo", push = 0},
			{frame = "medium", actor = "Sam", push = 0},
		},
	},

	-- 19: no sleepovers, "my mom's strict", I never met his mom
	[19] = {
		clock = 17.85,
		setup = function(K, S)
			stage(K, "Sam", "Milo")
			pair(K)
			K.face("Milo", "smile", 0); K.face("Sam", "neutral", 0)
			sunShadow(K, "Sam", 0.85, 3, V(1, 0, 0.1))
		end,
		run = function(K, S)
			talkPart(K, S, "Milo", 0.36, 0.64)
			S.at(S.say0 + (S.say1 - S.say0) * 0.7, function() K.face("Sam", "suspicious", 0.6); K.face("Milo", "stare", 0.5) end)
		end,
		beats = {
			{frame = "close", actor = "Milo", angle = 6},
			{frame = "close", actor = "Milo", angle = -18, push = 0.12},
			{frame = "close", actor = "Sam", angle = -8},
			{frame = "extreme", actor = "Sam", angle = 6, push = 0.14},
		},
	},
}
