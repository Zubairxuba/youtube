-- "Ready or Not" new cast (run in Edit): Mia (pink raincoat, little sister) and Extra (the extra hider, grey hoodie).
local P = game:GetService("Players")
local MS = game:GetService("MarketplaceService")
local K = require(game.ReplicatedStorage.Kit:Clone())
local C = workspace.Cast
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local function exists(id) return pcall(MS.GetProductInfo, MS, id) end
local function hairFrom(srcName, accName)
	local src = C:FindFirstChild(srcName)
	local a = src and (accName and src:FindFirstChild(accName) or src:FindFirstChildOfClass("Accessory"))
	return a and a:Clone()
end
local CAST = {
	Mia   = {shirt = 6988334613, pants = 18311075902, skin = rgb(238, 205, 178), h = 0.62, hairSrc = "Juno", spot = Vector3.new(350, 4.5, 300)},
	Extra = {shirt = 10198816558, pants = 18311075902, skin = rgb(224, 218, 214), h = 0.92, hairSrc = "Milo", hairAcc = "Sideswept Bangs Brown", spot = Vector3.new(360, 4.5, 300)},
}
local out = {}
for name, c in pairs(CAST) do
	if not exists(c.shirt) then out[#out + 1] = name .. " shirt missing"; c.shirt = 0 end
	local d = Instance.new("HumanoidDescription")
	d.Shirt = c.shirt; d.Pants = c.pants
	for _, k in ipairs({"HeadColor", "TorsoColor", "LeftArmColor", "RightArmColor", "LeftLegColor", "RightLegColor"}) do d[k] = c.skin end
	d.HeightScale = c.h; d.WidthScale = math.min(1, c.h + 0.05)
	local m = P:CreateHumanoidModelFromDescription(d, Enum.HumanoidRigType.R15)
	m.Name = name; m.Humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	local old = C:FindFirstChild(name); if old then old:Destroy() end
	local hair = hairFrom(c.hairSrc, c.hairAcc)
	if hair then m.Humanoid:AddAccessory(hair) end
	m:PivotTo(CFrame.new(c.spot)); m.Parent = C
	K.classicHead(m, "neutral")
	out[#out + 1] = name .. " ok hair=" .. tostring(hair and hair.Name)
end
return table.concat(out, "\n")
