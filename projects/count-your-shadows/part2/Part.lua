-- Part 2: shots 10-17 (31.3 - 56.9 s). Server-side ModuleScript, uses only K / S from BRIEF.md.
local RunService = game:GetService("RunService")
local V3 = Vector3.new

local BIKE_UPRIGHT = CFrame.new(-38, 2, -95)
local spinConn -- shot 14 Heartbeat; kept so a re-run never leaves a stale one

local function fxFolder()
	local f = workspace:FindFirstChild("FX")
	if not f then
		f = Instance.new("Folder")
		f.Name = "FX"
		f.Parent = workspace
	end
	return f
end

-- Ground height under (x, z); skips characters. Fallback 1 (sidewalk top).
local function groundY(x, z)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore = { fxFolder() }
	params.FilterDescendantsInstances = ignore
	for _ = 1, 6 do
		local hit = workspace:Raycast(V3(x, 10, z), V3(0, -40, 0), params)
		if not hit then
			break
		end
		local m = hit.Instance:FindFirstAncestorOfClass("Model")
		if m and m:FindFirstChildOfClass("Humanoid") then
			table.insert(ignore, m)
			params.FilterDescendantsInstances = ignore
		else
			return hit.Position.Y
		end
	end
	return 1
end

local function resetBike()
	local set = workspace:FindFirstChild("Set")
	local bike = set and set:FindFirstChild("Bike")
	if bike then
		bike:PivotTo(BIKE_UPRIGHT)
	end
end

local sh12, sh13, sh10 -- shadows handed from setup to run

return {
	---------------------------------------------------------------- 10
	[10] = {
		clock = 17.45,
		setup = function(K, S)
			K.clearFX()
			K.only("Sam")
			K.place("Sam", V3(-32.6, 2, 8.6), V3(-60, 3, 10))
			K.face("Sam", "worried", 0.4)
			K.anim("Sam", "idle", 0.2)
			local gy = groundY(-51, 10.8)
			sh10 = K.shadow("Sam", 0.85) -- born at Sam's feet on the porch
			sh10:moveTo(V3(-51, gy, 10.8)) -- ...then relocated to the lawn edge
			sh10:lie(K.shadowDir(), 2.2) -- ~13 studs toward the house: its head stops short of Sam
		end,
		run = function(K, S)
			local gy = groundY(-47, 10.8)
			sh10:glide(V3(-47, gy, 10.8), S.dur) -- head creeps up to Sam's feet
		end,
		cam = { -- low from the west, along the shadow, down the path between the porch posts
			{ 0, V3(-57, 5.5, 10.2), V3(-38, 2.2, 9.6), 40 },
			{ 1, V3(-54, 5.0, 10.2), V3(-38, 2.4, 9.6), 36 },
		},
		shake = 0.003,
	},

	---------------------------------------------------------------- 11
	[11] = {
		clock = 17.4,
		setup = function(K, S)
			K.clearFX()
			resetBike()
			K.only("Ava", "NeighborKid", "Sam")
			K.castShadow("Ava", true)
			local cam = V3(-17, 3.4, -75)
			K.place("Ava", V3(-34, 3, -75), cam)
			K.place("NeighborKid", V3(-34.5, 3, -72.6), cam)
			K.place("Sam", V3(-33.5, 3, -77.6), cam)
			K.face("Ava", "smile", 0.2)
			K.face("NeighborKid", "smile", 0.2)
			K.face("Sam", "neutral", 0.2)
		end,
		run = function(K, S)
			K.anim("Ava", "point", 0.2)
			S.at(S.ev("laugh"), function()
				K.anim("Ava", "laugh", 0.2)
				K.face("Ava", "laugh", 0.2)
				K.face("NeighborKid", "laugh", 0.4)
				K.face("Sam", "smile", 0.4)
			end)
		end,
		cam = {
			{ 0, V3(-17, 3.4, -75), V3(-34, 3.4, -75), 42 },
			{ 1, V3(-19.5, 3.4, -75), V3(-34, 3.5, -75), 36 },
		},
		shake = 0.003,
	},

	---------------------------------------------------------------- 12
	[12] = {
		clock = 17.65,
		setup = function(K, S)
			K.clearFX()
			resetBike()
			K.only("Ava")
			K.place("Ava", V3(-35, 3, -90), V3(-33, 3, -74))
			K.face("Ava", "smile", 0.2)
			K.anim("Ava", "idle", 0.2)
			sh12 = K.shadow("Ava", 0.85)
			sh12:lie(K.shadowDir(), 1.4) -- short, so the flat shadow sits in frame (frame right)
			K.castShadow("Ava", false) -- fake replaces the real one
		end,
		run = function(K, S)
			local t = S.ev("stand_up")
			S.at(t - 0.45, function() -- it slides 2.5 studs off her feet...
				sh12:glide(V3(-32.5, groundY(-32.5, -90), -90), 0.4)
			end)
			S.at(t, function() -- ...then stands up beside her
				sh12:rise(1.0)
			end)
			S.at(S.ev("stand_up") + 0.3, function()
				K.face("Ava", "scared", 0.25)
			end)
		end,
		cam = {
			{ 0, V3(-33, 5.2, -74), V3(-33, 2.6, -90), 48 },
			{ 1, V3(-33, 5.0, -76), V3(-33, 2.8, -90), 46 },
		},
		shake = 0.003,
	},

	---------------------------------------------------------------- 13
	[13] = {
		clock = 17.7,
		setup = function(K, S)
			K.clearFX()
			resetBike()
			K.only("Ava")
			K.place("Ava", V3(-36, 3, -105), V3(-36, 3, -130))
			K.face("Ava", "stare", 0.2)
			K.castShadow("Ava", false)
			sh13 = K.shadow("Ava", 0.9)
			sh13:lie()
			sh13:rise(0.01) -- already a standing black figure
			local gy = groundY(-34, -105)
			sh13:moveTo(V3(-34, gy, -105)) -- beside her, hand-in-hand
		end,
		run = function(K, S)
			local to = V3(-36, 1, -130)
			local secs = (V3(-36, 0, -105) - V3(-36, 0, -130)).Magnitude / 4
			task.spawn(function()
				sh13:glide(V3(-34, groundY(-34, -130), -130), secs)
			end)
			task.spawn(function()
				K.walk("Ava", to, 4)
			end)
		end,
		cam = {
			{ 0, V3(-35, 4.2, -93), { actor = "Ava", off = V3(1, 1.2, 0) }, 40 },
			{ 1, V3(-35, 4.6, -99), { actor = "Ava", off = V3(1, 1.2, 0) }, 38 },
		},
		shake = 0.003,
	},

	---------------------------------------------------------------- 14
	[14] = {
		clock = 17.75,
		setup = function(K, S)
			K.clearFX()
			K.only()
			if spinConn then
				spinConn:Disconnect()
				spinConn = nil
			end
			local set = workspace:FindFirstChild("Set")
			local bike = set and set:FindFirstChild("Bike")
			if not bike then
				return
			end
			bike:PivotTo(CFrame.new(-38, 1.2, -118) * CFrame.Angles(0, 0.6, math.rad(85)))

			-- bike box: longest axis = wheel to wheel, shortest = axle (assumes the mesh is longer than tall)
			local cf, size
			if bike:IsA("Model") then
				cf, size = bike:GetBoundingBox()
			else
				cf, size = bike.CFrame, bike.Size
			end
			local axes = { { cf.RightVector, size.X }, { cf.UpVector, size.Y }, { cf.LookVector, size.Z } }
			table.sort(axes, function(a, b)
				return a[2] > b[2]
			end)
			local lenAxis, len, axle = axes[1][1], axes[1][2], axes[3][1]
			local reach = math.max(len / 2 - 1.3, 0)
			local c1 = cf.Position + lenAxis * reach
			local c2 = cf.Position - lenAxis * reach
			local camPos = V3(-43, 3.2, -112)
			local pos = ((c1 - camPos).Magnitude < (c2 - camPos).Magnitude) and c1 or c2 -- rear wheel = end nearer the camera

			local b = axle:Cross(V3(0, 1, 0))
			if b.Magnitude < 0.01 then
				b = axle:Cross(V3(1, 0, 0))
			end
			b = b.Unit
			local base = CFrame.fromMatrix(pos, axle, b, axle:Cross(b))

			local fx = fxFolder()
			local function mk(sz, color, transp)
				local p = Instance.new("Part")
				p.Anchored, p.CanCollide, p.CanQuery, p.CastShadow = true, false, false, false
				p.Material = Enum.Material.SmoothPlastic
				p.Color = color
				p.Transparency = transp
				p.Size = sz
				p.CFrame = base
				p.Parent = fx
				return p
			end
			local disc = mk(V3(0.15, 2.6, 2.6), Color3.new(0, 0, 0), 0.3)
			disc.Shape = Enum.PartType.Cylinder
			local spokes = {}
			for k = 0, 3 do -- 4 diameter bars = 8 spokes; lighter so they read against the black disc
				spokes[k] = mk(V3(0.22, 2.5, 0.1), Color3.fromRGB(190, 190, 190), 0)
			end

			local t0, angle, last = os.clock(), 0, os.clock()
			spinConn = RunService.Heartbeat:Connect(function()
				if not disc.Parent then
					spinConn:Disconnect()
					spinConn = nil
					return
				end
				local now = os.clock()
				local t = now - t0
				local speed = 3 + 35 * math.max(0, 1 - t / S.dur) ^ 2 -- rad/s, slowing
				angle += speed * (now - last)
				last = now
				for k = 0, 3 do
					spokes[k].CFrame = base * CFrame.Angles(angle + k * math.pi / 4, 0, 0)
				end
			end)
		end,
		run = function(K, S)
			S.waitUntil(S.dur)
			if spinConn then
				spinConn:Disconnect()
				spinConn = nil
			end
			K.clearFX() -- removes the wheel parts (they live in workspace.FX)
		end,
		cam = {
			{ 0, V3(-43, 3.2, -112), V3(-38.5, 1.6, -117.5), 30 },
			{ 1, V3(-41.5, 2.6, -114), V3(-38.5, 1.5, -117.5), 30 },
		},
		shake = 0.002,
	},

	---------------------------------------------------------------- 15
	[15] = {
		clock = 16.9,
		setup = function(K, S)
			K.clearFX()
			K.only()
		end,
		run = function(K, S)
			K.tweenTime(16.9, 17.5, S.dur) -- time-lapse: shadows sweep
		end,
		cam = { -- slow crane up, looking west down the street
			{ 0, V3(-50, 2.2, 0), V3(-140, 11, 0), 52 },
			{ 1, V3(-50, 9.5, 0), V3(-140, 12, 0), 50 },
		},
		shake = 0.002,
	},

	---------------------------------------------------------------- 16
	[16] = {
		clock = 17.6,
		setup = function(K, S)
			K.clearFX()
			K.only("Milo", "Sam")
			K.place("Sam", V3(-40, 2, 8.6), V3(-50, 3, 8.6))
			K.face("Sam", "neutral", 0.2)
			K.anim("Sam", "idle", 0.2)
			K.place("Milo", V3(-47.5, 2, 8.6), V3(-30, 3, 8.6))
			K.face("Milo", "neutral", 0.2)
		end,
		run = function(K, S)
			task.spawn(function()
				K.walk("Milo", V3(-44, 2, 8.6), 3.5) -- up the front path to Sam
			end)
			S.at(1.2, function()
				K.turn("Milo", V3(-40, 0.5, 8.6)) -- eyes on Sam's feet
				K.face("Milo", "worried", 0.4)
			end)
		end,
		cam = { -- from the lawn, north-east of Milo: his face 3/4, Sam's back/feet frame right
			{ 0, V3(-37, 5.6, 15.5), V3(-43.4, 3.2, 8.6), 44 },
			{ 1, V3(-37.5, 5.4, 14.2), V3(-43.4, 3.2, 8.6), 40 },
		},
		shake = 0.003,
	},

	---------------------------------------------------------------- 17
	[17] = {
		clock = 17.85,
		setup = function(K, S)
			K.clearFX()
			K.only("Milo")
			-- Milo stands on the line from the porch camera to the roof across the road
			K.place("Milo", V3(-39.9, 2, 13), V3(-33, 3, 9))
			K.face("Milo", "worried", 0.3)
			K.anim("Milo", "idle", 0.2)
		end,
		run = function(K, S) end,
		cam = { -- low angle from the porch, west; roof at (-118, 17, ~58) meets the sun
			{ 0, V3(-33, 2.8, 9), V3(-118, 16, 58), 48 },
			{ 1, V3(-34.3, 2.8, 9.8), V3(-118, 16.5, 58), 42 },
		},
		shake = 0.003,
	},
}
