-- "Last Picked" set (ReplicatedStorage.LP) on the YD school yard. Build once in Edit: require(LP).build() -> workspace.Set.LP
-- Local coords = YD local (LP.R(x, z) on the ground). Camera side -z; screen-right = -x.
-- Pieces: wooden fence along x at z 22 (x -14..24) with the rule sign on the boards, the bench (12 seats, 2.3 apart) at z 14,
-- ball bag, tally board, pudding cup, whistle, stopwatch dials for Coach (LP.dials), FM_LP_* focus marks.
local YD = require(script.Parent:WaitForChild("YD"))
local V3, C3 = Vector3.new, Color3.fromRGB
local LP = {}
local FLOOR = 0.9
local function W(x, y, z) return V3(YD.O.X + x, y, YD.O.Z + z) end
LP.W = W
function LP.R(x, z) return W(x, FLOOR, z) end
LP.SEAT_X0, LP.SEAT_DX, LP.SEAT_Z = 8, 2.3, 14
function LP.seat(i) return W(LP.SEAT_X0 + (i - 1) * LP.SEAT_DX, FLOOR, LP.SEAT_Z) end   -- seat i = 1..12, kids face -z (the court)

local function part(parent, name, size, cf, color, mat, shape)
	local p = Instance.new("Part")
	p.Name = name; p.Anchored = true; p.CanCollide = false; p.CastShadow = true; p.Size = size; p.CFrame = cf
	p.Color = color; p.Material = mat or Enum.Material.Wood; p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = parent
	return p
end
local function box(parent, name, w, h, d, x, y, z, color, mat) return part(parent, name, V3(w, h, d), CFrame.new(W(x, y + h / 2, z)), color, mat) end
local function mark(parent, name, x, y, z)   -- hidden focus mark (Model + transparent CanQuery=false part)
	local m = Instance.new("Model"); m.Name = name; m.Parent = parent
	local p = part(m, "Mark", V3(0.4, 0.4, 0.4), CFrame.new(W(x, y, z)), C3(255, 255, 255)); p.Transparency = 1; p.CanQuery = false; p.CastShadow = false
	m.PrimaryPart = p
	return m
end
local function label(p, text, size, color, bg)
	local sg = Instance.new("SurfaceGui"); sg.Name = "Gui"; sg.Face = Enum.NormalId.Front; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 60; sg.Parent = p
	local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = bg or C3(0, 0, 0); t.BackgroundTransparency = bg and 0 or 1
	t.Text = text; t.TextColor3 = color or C3(250, 240, 220); t.Font = Enum.Font.GothamBlack; t.TextScaled = true; t.Parent = sg
	return t
end

function LP.build()
	local set = workspace:FindFirstChild("Set") or Instance.new("Folder", workspace)
	local old = set:FindFirstChild("LP"); if old then old:Destroy() end
	local m = Instance.new("Model"); m.Name = "LP"; m.Parent = set
	local WOOD, PAINT, DARK = C3(176, 128, 82), C3(238, 228, 205), C3(120, 40, 36)
	-- fence along x at z 22: 16 boards, two rails, posts
	for i = 0, 18 do
		local x = -14 + i * 2
		box(m, "Board" .. i, 1.7, 3.4, 0.3, x, FLOOR, 22, i % 2 == 0 and WOOD or C3(166, 118, 76))
	end
	box(m, "RailLow", 38.6, 0.3, 0.3, 5, FLOOR + 0.7, 21.7, C3(110, 78, 50)); box(m, "RailHigh", 38.6, 0.3, 0.3, 5, FLOOR + 2.4, 21.7, C3(110, 78, 50))
	for i = 0, 5 do box(m, "Post" .. i, 0.5, 4, 0.5, -14 + i * 7.6, FLOOR, 22.3, C3(92, 64, 40)) end
	-- the rule sign on the boards behind Juno's head (y 4.3-7.3, faces -z)
	local sign = box(m, "Sign", 13, 3, 0.4, 5, 4.3, 21.6, DARK)
	label(sign, "WHOEVER IS PICKED\nLAST GETS KEPT", nil, C3(250, 238, 210))
	box(m, "SignPostL", 0.4, 1.2, 0.4, -0.5, 3.2, 21.9, C3(92, 64, 40)); box(m, "SignPostR", 0.4, 1.2, 0.4, 10.5, 3.2, 21.9, C3(92, 64, 40))
	mark(m, "FM_LP_SIGN", 5, 5.8, 21)
	-- tally board (30 crossed to 19) on the fence at x -10
	local tally = box(m, "Tally", 5, 2.6, 0.3, -9, 4.4, 21.6, C3(50, 70, 60))
	label(tally, "KIDS\n30  19", nil, C3(240, 240, 235)); mark(m, "FM_LP_TALLY", -9, 5.7, 21)
	-- bench: 12 seats, 2.3 apart, kids face -z; long plank seat + back + legs
	local bx0, bx1 = LP.SEAT_X0 - 1.5, LP.SEAT_X0 + 11 * LP.SEAT_DX + 1.5
	local bw, bc = bx1 - bx0, (bx0 + bx1) / 2
	box(m, "BenchSeat", bw, 0.4, 2, bc, FLOOR + 1.6, 14.5, WOOD); box(m, "BenchBack", bw, 1.8, 0.3, bc, FLOOR + 2.0, 15.6, C3(150, 106, 68))
	for i = 0, 6 do box(m, "BenchLeg" .. i, 0.4, 1.6, 1.6, bx0 + 0.5 + i * (bw - 1) / 6, FLOOR, 14.5, C3(70, 70, 76), Enum.Material.Metal) end
	mark(m, "FM_LP_BENCH", LP.SEAT_X0 + 5 * LP.SEAT_DX, 3.4, 13)
	-- court line, ball bag (net sack + 3 balls), pudding cup, whistle
	box(m, "TeamLine", 30, 0.05, 0.3, 4, FLOOR + 0.02, 6, C3(240, 240, 235), Enum.Material.SmoothPlastic)
	local bag = Instance.new("Model"); bag.Name = "LP_Bag"; bag.Parent = m
	local bp = part(bag, "Sack", V3(1.6, 1.4, 1.6), CFrame.new(W(-4, FLOOR + 0.8, 0)), C3(200, 160, 90), Enum.Material.Fabric, Enum.PartType and Enum.PartType.Ball and nil)
	bag.PrimaryPart = bp
	for i = 1, 3 do local b = part(bag, "Ball" .. i, V3(0.9, 0.9, 0.9), CFrame.new(W(-4 + (i - 2) * 0.5, FLOOR + 1.6, 0)), C3(230, 70, 50), Enum.Material.SmoothPlastic, Enum.PartType.Ball); b.CastShadow = true end
	mark(m, "FM_LP_BAG", -4, 2.2, 0)
	local cup = part(m, "LP_Pudding", V3(0.6, 0.6, 0.6), CFrame.new(W(0, -40, 0)), C3(92, 52, 36), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)   -- parked below, shown by the Part
	mark(m, "FM_LP_PUDDING", 0, 3, 18)
	mark(m, "FM_LP_SHOELACE", 0, 1.2, 12)
	mark(m, "FM_LP_WHISTLE", 0, 4, 8)
	return m
end

-- two physical stopwatch dials welded to Coach's face (cylinders with a SurfaceGui dial and a rotating hand).
-- LP.dials(coachModel) -> {setState = function(state) end}; states: "calm", "fast" (red), "cracked", "dark", "ticking"
function LP.dials(coach)
	local head = coach:FindFirstChild("Head")
	for _, n in ipairs({"LP_DialL", "LP_DialR"}) do local o = coach:FindFirstChild(n); if o then o:Destroy() end end
	local dials = {}
	for i, side in ipairs({"L", "R"}) do
		local d = Instance.new("Part"); d.Name = "LP_Dial" .. side; d.Shape = Enum.PartType.Cylinder; d.Size = V3(0.45, 1.1, 1.1)
		d.Color = C3(245, 245, 240); d.Material = Enum.Material.SmoothPlastic; d.CanCollide = false; d.CanQuery = false; d.Massless = true; d.Anchored = false
		d.CFrame = head.CFrame * CFrame.new((i == 1 and -0.38 or 0.38), 0.18, -0.55) * CFrame.Angles(0, math.rad(90), 0)
		local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Right; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 120; sg.Name = "Dial"; sg.Parent = d
		local f = Instance.new("Frame"); f.Size = UDim2.fromScale(1, 1); f.BackgroundColor3 = C3(250, 250, 245); f.Parent = sg
		Instance.new("UICorner", f).CornerRadius = UDim.new(0.5, 0)
		local rim = Instance.new("UIStroke", f); rim.Thickness = 8; rim.Color = C3(40, 40, 46)
		local hand = Instance.new("Frame"); hand.Name = "Hand"; hand.AnchorPoint = Vector2.new(0.5, 1); hand.Position = UDim2.fromScale(0.5, 0.5); hand.Size = UDim2.fromScale(0.07, 0.4)
		hand.BackgroundColor3 = C3(200, 30, 30); hand.BorderSizePixel = 0; hand.Parent = f
		local w = Instance.new("WeldConstraint"); w.Part0 = head; w.Part1 = d; w.Parent = d
		d.Parent = coach
		dials[i] = {part = d, frame = f, hand = hand}
	end
	local api = {}
	function api.setState(s)
		for _, dl in ipairs(dials) do
			dl.frame.BackgroundColor3 = s == "dark" and C3(30, 30, 34) or s == "fast" and C3(255, 210, 200) or C3(250, 250, 245)
			dl.hand.BackgroundColor3 = s == "dark" and C3(60, 60, 64) or C3(200, 30, 30)
			local c = dl.frame:FindFirstChild("Crack"); if c then c:Destroy() end
			if s == "cracked" then
				local t = Instance.new("TextLabel"); t.Name = "Crack"; t.Size = UDim2.fromScale(1, 1); t.BackgroundTransparency = 1; t.Text = "╳"; t.TextScaled = true; t.TextColor3 = C3(20, 20, 20); t.Parent = dl.frame
			end
		end
	end
	function api.tick(angle) for _, dl in ipairs(dials) do dl.hand.Rotation = angle end end
	return api
end

return LP
