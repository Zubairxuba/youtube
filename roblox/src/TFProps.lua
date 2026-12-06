-- Ten Fingers props (approved as stills 2026-12-06, reference/ten_fingers/): the Counter (villain) and Mrs. Hale's smashed greenhouse.
-- Built from anchored parts at a world CFrame `o` (feet on the ground at o's position, front = -Z). Call in Edit: require(mod).counter(o) / .greenhouse(o).
local M = {}

local function P(parent, name, size, cf, color, mat, tr)
	local p = Instance.new("Part"); p.Name = name; p.Size = size; p.CFrame = cf; p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Transparency = tr or 0; p.Parent = parent
	return p
end

-- THE COUNTER: ~13 studs, black suit and top hat (dark red band), pale blank face (no eyes, a thin seam mouth),
-- a short left arm and a right arm twice as long, ending in one long finger with a red tip (points along -Z).
function M.counter(o, parent)
	local C = Instance.new("Model"); C.Name = "Counter"
	local black, pale = Color3.fromRGB(14, 14, 18), Color3.fromRGB(205, 200, 190)
	local function at(x, y, z) return o * CFrame.new(x, y, z) end
	P(C, "LegL", Vector3.new(0.5, 5.2, 0.5), at(-0.5, 2.6, 0), black)
	P(C, "LegR", Vector3.new(0.5, 5.2, 0.5), at(0.5, 2.6, 0), black)
	P(C, "ShoeL", Vector3.new(0.6, 0.3, 1.1), at(-0.5, 0.15, -0.25), black)
	P(C, "ShoeR", Vector3.new(0.6, 0.3, 1.1), at(0.5, 0.15, -0.25), black)
	P(C, "Torso", Vector3.new(1.5, 4.2, 0.8), at(0, 7.3, 0), black)
	P(C, "Neck", Vector3.new(0.5, 0.9, 0.5), at(0, 9.8, 0), pale)
	P(C, "Head", Vector3.new(1.8, 2.2, 1.6), at(0, 11.0, 0), pale)
	P(C, "Mouth", Vector3.new(0.7, 0.08, 0.06), at(0, 10.4, -0.82), black)
	P(C, "HatBrim", Vector3.new(3.0, 0.18, 3.0), at(0, 12.15, 0), black)
	P(C, "HatTop", Vector3.new(1.9, 1.9, 1.9), at(0, 13.15, 0), black)
	P(C, "HatBand", Vector3.new(1.95, 0.25, 1.95), at(0, 12.45, 0), Color3.fromRGB(120, 20, 20))
	P(C, "ArmShort", Vector3.new(0.4, 3.6, 0.4), at(-0.95, 7.8, 0), black)
	P(C, "HandShort", Vector3.new(0.5, 0.6, 0.5), at(-0.95, 5.8, 0), pale)
	P(C, "ArmLong", Vector3.new(0.4, 0.4, 8.5), at(1.0, 9.3, -4.5), black)
	P(C, "HandLong", Vector3.new(0.7, 0.5, 0.9), at(1.0, 9.3, -9.2), pale)
	P(C, "Finger", Vector3.new(0.14, 0.14, 3.2), at(1.0, 9.3, -11.2), pale)
	P(C, "FingerTip", Vector3.new(0.2, 0.2, 0.35), at(1.0, 9.3, -12.9), Color3.fromRGB(150, 20, 20))
	P(C, "CoatL", Vector3.new(0.6, 2.6, 0.9), at(-0.45, 4.4, 0), black)
	P(C, "CoatR", Vector3.new(0.6, 2.6, 0.9), at(0.45, 4.4, 0), black)
	C.PrimaryPart = C.Torso
	C.Parent = parent or workspace
	return C
end

-- MRS. HALE'S GREENHOUSE: brick base, white posts, glass panes, the middle of the front smashed, shards and the soccer ball in front.
function M.greenhouse(o, parent)
	local G = Instance.new("Model"); G.Name = "Greenhouse"
	local frame, glass = Color3.fromRGB(235, 235, 225), Color3.fromRGB(190, 225, 215)
	local W, D, H = 12, 8, 6
	local function Q(name, size, cf, color, mat, tr) return P(G, name, size, o * cf, color, mat, tr) end
	Q("Base", Vector3.new(W, 1.2, D), CFrame.new(0, 0.6, 0), Color3.fromRGB(110, 90, 75), Enum.Material.Brick)
	for _, x in ipairs({-W / 2, -W / 6, W / 6, W / 2}) do for _, z in ipairs({-D / 2, D / 2}) do Q("Post", Vector3.new(0.3, H, 0.3), CFrame.new(x, H / 2 + 0.6, z), frame) end end
	Q("Ridge", Vector3.new(W, 0.3, 0.3), CFrame.new(0, H + 1.5, 0), frame)
	local function pane(name, size, cf) Q(name, size, cf, glass, Enum.Material.Glass, 0.55).Reflectance = 0.1 end
	pane("Back", Vector3.new(W, H, 0.1), CFrame.new(0, H / 2 + 0.6, D / 2))
	pane("SideL", Vector3.new(0.1, H, D), CFrame.new(-W / 2, H / 2 + 0.6, 0))
	pane("SideR", Vector3.new(0.1, H, D), CFrame.new(W / 2, H / 2 + 0.6, 0))
	for i, x in ipairs({-W * 3 / 8, -W / 8, W / 8, W * 3 / 8}) do
		if i == 1 or i == 4 then pane("Front" .. i, Vector3.new(W / 4, H, 0.1), CFrame.new(x, H / 2 + 0.6, -D / 2))
		else for k = 1, 4 do   -- smashed: only jagged lower shards left standing
			local w, h = W / 16 * (1 + k % 2), 1 + ((k * 7) % 3)
			Q("Jag" .. i .. k, Vector3.new(w, h, 0.08), CFrame.new(x - W / 8 + k * W / 16 - W / 32, 1.2 + h / 2, -D / 2) * CFrame.Angles(0, 0, math.rad(k % 2 == 0 and 7 or -9)), glass, Enum.Material.Glass, 0.45)
		end end
	end
	for _, s in ipairs({-1, 1}) do   -- roof panes slope down from the ridge
		Q("Roof", Vector3.new(W, 0.1, D / 2 + 0.9), CFrame.new(0, H + 0.4, s * D / 4) * CFrame.Angles(math.rad(25 * s), 0, 0), glass, Enum.Material.Glass, 0.55)
	end
	local rng = Random.new(4)
	for _ = 1, 40 do
		Q("Shard", Vector3.new(0.3 + rng:NextNumber() * 0.6, 0.06, 0.3 + rng:NextNumber() * 0.6), CFrame.new(rng:NextNumber(-5, 5), 0.6, -D / 2 - rng:NextNumber(0.2, 4)) * CFrame.Angles(0, rng:NextNumber() * 6, rng:NextNumber() * 0.3), Color3.fromRGB(200, 235, 225), Enum.Material.Glass, 0.35)
	end
	for i = 1, 5 do
		Q("Pot", Vector3.new(0.9, 0.9, 0.9), CFrame.new(-4.5 + i * 1.9, 1.65, 2.5), Color3.fromRGB(176, 92, 60), Enum.Material.Concrete)
		Q("Leaf", Vector3.new(1.4, 1.2, 1.4), CFrame.new(-4.5 + i * 1.9, 2.7, 2.5), Color3.fromRGB(60, 130, 70), Enum.Material.Grass)
	end
	local ball = Instance.new("Part"); ball.Name = "Ball"; ball.Shape = Enum.PartType.Ball; ball.Size = Vector3.one * 1.6
	ball.CFrame = o * CFrame.new(0.5, 1.4, -D / 2 - 1.8); ball.Color = Color3.fromRGB(245, 245, 245); ball.Anchored = true; ball.CanCollide = false; ball.Parent = G
	-- ball patches: dark pentagon-ish blobs placed on the sphere surface (the lab's floating blobs read wrong)
	for _, d in ipairs({Vector3.new(0, 1, 0), Vector3.new(0.94, 0.33, 0), Vector3.new(-0.47, 0.33, 0.82), Vector3.new(-0.47, 0.33, -0.82), Vector3.new(0, -1, 0)}) do
		local b = Instance.new("Part"); b.Shape = Enum.PartType.Ball; b.Size = Vector3.one * 0.5; b.Color = Color3.fromRGB(20, 20, 20); b.Anchored = true; b.CanCollide = false
		b.CFrame = ball.CFrame * CFrame.new(d * 0.7); b.Parent = G
	end
	G.Parent = parent or workspace
	return G
end

return M
