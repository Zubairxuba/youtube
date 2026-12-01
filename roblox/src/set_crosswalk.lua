-- "The Crosswalk Button" set: Pedestrian Signal, Button Box, Liquid Asphalt, and Shoes.
-- Run in Edit via roblox_mcp. Idempotent.
local Set = workspace.Set
local GY = 0.73
local V3 = Vector3.new
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end

local M = Set:FindFirstChild("PedSignal") or Instance.new("Model")
M.Name = "PedSignal"
M.Parent = Set
for _, c in ipairs(M:GetChildren()) do c:Destroy() end

local function part(name, size, cf, color, mat, parent)
	local p = Instance.new("Part")
	p.Name = name; p.Anchored = true; p.Size = size; p.CFrame = cf
	p.Color = color; p.Material = mat or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent or M
	return p
end

-- Pole on near sidewalk curb: x = -53.5, z = -45
local pole = part("Pole", V3(0.7, 13, 0.7), CFrame.new(-53.5, GY + 6.5, -45), rgb(40, 42, 45), Enum.Material.Metal)
pole.Shape = Enum.PartType.Cylinder
pole.CFrame = CFrame.new(-53.5, GY + 6.5, -45) * CFrame.Angles(0, 0, math.rad(90))

-- Signal Head at the top: x = -53.5, y = 11, z = -45, facing -X (toward street)
local head = part("SignalHead", V3(1.4, 3.4, 1.4), CFrame.new(-53.5, GY + 11, -45), rgb(30, 32, 35), Enum.Material.Metal)
local visor = part("Visor", V3(0.6, 0.2, 1.5), CFrame.new(-54.3, GY + 12.6, -45), rgb(20, 20, 22), Enum.Material.Metal)

-- Signal Screen Face (facing -X)
local screen = part("SignalScreen", V3(0.1, 3.0, 1.2), CFrame.new(-54.21, GY + 11, -45), rgb(10, 10, 12), Enum.Material.SmoothPlastic)
local sg = Instance.new("SurfaceGui")
sg.Name = "Display"
sg.Face = Enum.NormalId.Left -- -X is Left
sg.CanvasSize = Vector2.new(120, 300)
sg.Adornee = screen
sg.Parent = screen

local frame = Instance.new("Frame")
frame.Size = UDim2.new(1, 0, 1, 0)
frame.BackgroundColor3 = rgb(15, 15, 20)
frame.BorderSizePixel = 0
frame.Parent = sg

local walkLabel = Instance.new("TextLabel")
walkLabel.Name = "WalkIcon"
walkLabel.Size = UDim2.new(1, 0, 0.5, 0)
walkLabel.Position = UDim2.new(0, 0, 0, 0)
walkLabel.BackgroundTransparency = 1
walkLabel.Text = "🚶"
walkLabel.TextColor3 = rgb(240, 245, 255)
walkLabel.TextScaled = true
walkLabel.Parent = frame

local countLabel = Instance.new("TextLabel")
countLabel.Name = "Countdown"
countLabel.Size = UDim2.new(1, 0, 0.5, 0)
countLabel.Position = UDim2.new(0, 0, 0.5, 0)
countLabel.BackgroundTransparency = 1
countLabel.Text = "WAIT"
countLabel.TextColor3 = rgb(255, 140, 0)
countLabel.TextScaled = true
countLabel.Font = Enum.Font.GothamBold
countLabel.Parent = frame

-- Button Box at chest height: y = 4.2
local box = part("ButtonBox", V3(0.9, 2.2, 1.1), CFrame.new(-53.5, GY + 4.2, -45), rgb(245, 195, 20), Enum.Material.SmoothPlastic)

-- Plaque Sign above button
local plaque = part("SignPlaque", V3(0.08, 1.1, 0.95), CFrame.new(-53.96, GY + 4.7, -45), rgb(20, 20, 22), Enum.Material.SmoothPlastic)
local psg = Instance.new("SurfaceGui")
psg.Name = "SignGui"
psg.Face = Enum.NormalId.Left
psg.CanvasSize = Vector2.new(200, 220)
psg.Adornee = plaque
psg.Parent = plaque

local pframe = Instance.new("Frame")
pframe.Size = UDim2.new(1, 0, 1, 0)
pframe.BackgroundColor3 = rgb(245, 195, 20)
pframe.BorderSizePixel = 0
pframe.Parent = psg

local pinner = Instance.new("Frame")
pinner.Size = UDim2.new(0.92, 0, 0.92, 0)
pinner.Position = UDim2.new(0.04, 0, 0.04, 0)
pinner.BackgroundColor3 = rgb(15, 15, 18)
pinner.BorderSizePixel = 0
pinner.Parent = pframe

local stext = Instance.new("TextLabel")
stext.Size = UDim2.new(0.9, 0, 0.9, 0)
stext.Position = UDim2.new(0.05, 0, 0.05, 0)
stext.BackgroundTransparency = 1
stext.Text = "WAIT FOR\nAUDIBLE CHIRP\n\nNEVER CROSS\nON ZERO"
stext.TextColor3 = rgb(255, 255, 255)
stext.TextScaled = true
stext.Font = Enum.Font.GothamBold
stext.Parent = pinner

-- The Yellow Mechanical Button (can animate punch in)
local btnBacking = part("ButtonBacking", V3(0.1, 0.7, 0.7), CFrame.new(-53.96, GY + 3.4, -45), rgb(50, 50, 55), Enum.Material.Metal)
local btn = part("ButtonPart", V3(0.25, 0.5, 0.5), CFrame.new(-54.08, GY + 3.4, -45), rgb(255, 205, 25), Enum.Material.SmoothPlastic)
btn.Shape = Enum.PartType.Cylinder
btn.CFrame = CFrame.new(-54.08, GY + 3.4, -45) * CFrame.Angles(0, 0, math.rad(90))

-- Liquid Asphalt pool over the crosswalk (starts hidden)
local liquid = part("LiquidAsphalt", V3(26, 0.05, 14), CFrame.new(-70, GY + 0.04, -48), rgb(5, 5, 8), Enum.Material.Glass)
liquid.Transparency = 1
liquid.CanCollide = false
liquid.CanQuery = false
liquid.CastShadow = false

-- Empty Red Sneakers left on the white stripe at x = -70
local shoes = Instance.new("Model")
shoes.Name = "LeoShoes"
shoes.Parent = M

local s1 = part("ShoeL", V3(0.6, 0.45, 1.1), CFrame.new(-70.4, GY + 0.23, -48), rgb(215, 35, 35), Enum.Material.SmoothPlastic, shoes)
local s2 = part("ShoeR", V3(0.6, 0.45, 1.1), CFrame.new(-69.6, GY + 0.23, -48), rgb(215, 35, 35), Enum.Material.SmoothPlastic, shoes)
s1.Transparency = 1; s2.Transparency = 1
s1.CanCollide = false; s2.CanCollide = false
s1.CanQuery = false; s2.CanQuery = false

return "PedSignal set built successfully"
