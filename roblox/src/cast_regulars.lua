-- LEGACY (2026-11-24): superseded by the AI cast (roblox/src/cast_ai.lua, WORKFLOW "AI CAST + ACTING KIT"). Do not run for new videos.
-- REGULAR CAST (backlot, WORKFLOW.md 3h/3i, 2026-11-22). Run in Edit:
--   loadstring is off, so execute_luau fetches this file and runs it via a temp ModuleScript (see the backlot notes).
-- Classic textured Shirt/Pants (no puffy layered jackets), natural-colour items (no texture stripping),
-- classic head + drawn face (K.classicHead). Rebuilds each named actor in workspace.Cast, keeping its old pivot.
local P = game:GetService("Players")
local MS = game:GetService("MarketplaceService")
local K = require(game.ReplicatedStorage.Kit:Clone())
local A = Enum.AccessoryType
local C = workspace.Cast

local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local KID, ADULT = 0.9, 1.05
-- slim body (user 2026-11-24: "the chest is too wide"): width = 0.76 of the old rule, depth 0.86. Idempotent (from HeightScale).
local function slim(d) d.WidthScale = math.min(1, d.HeightScale + 0.05) * 0.76; d.DepthScale = 0.86 end

-- name = {hair, hat?, shirt, pants, skin, height, offstage spot}
-- Outfits (user picked 2026-11-24 from a catalog board): styled layered tops, light pants, never black bottoms.
local CAST = {
	Sam    = {hair = 376548738, hat = 14550482915, shirt = 6658484399, pants = 1004955978, skin = rgb(234, 184, 146), h = KID},  -- HERO: red/black letterman (brand red) + light-blue chinos, white sneakers
	Juno   = {hair = 7193454569, shirt = 261804219, pants = 18311075902, skin = rgb(226, 186, 152), h = KID},                    -- friend: braids, denim jacket
	Leo    = {hair = 7193405096, shirt = 398633584, pants = 1004854035, skin = rgb(92, 60, 42), h = KID},                       -- friend: denim jacket over white hoodie + khaki chinos
	Ava    = {hair = 48474294, shirt = 2640467817, pants = 7748153652, skin = rgb(214, 164, 124), h = KID},                     -- girl: yellow raincoat
	Mom    = {hair = 1772336109, shirt = 6250522728, pants = 200181263, skin = rgb(160, 110, 80), h = ADULT},                     -- purple cardigan
	Dad    = {hair = 20573078, shirt = 398635081, pants = 6328367174, skin = rgb(141, 95, 69), h = ADULT},                      -- blue plaid over teal tee + khaki
	Okafor = {hair = 62724852, shirt = 4821648761, pants = 18311075902, skin = rgb(120, 80, 60), h = ADULT},                     -- old neighbour: orange sweater
	Hale   = {hair = 62234425, shirt = 88934615725810, pants = 1126824284, skin = rgb(245, 205, 170), h = ADULT},               -- gruff adult: beige/black windbreaker + grey chinos
}
-- other actors: rebuilt from their own description with the slim body (+ new outfit where listed). Skipped: Tall (monster), Mia (toddler),
-- Wren/Brody/Dunn (welded props would be lost).
local OTHERS = {
	Kid1 = {shirt = 6991208078, pants = 1004955978}, Kid2 = {shirt = 9179904300, pants = 1126824284}, Kid3 = {shirt = 6188084922, pants = 1004854035},
	Kid4 = {shirt = 6959669630, pants = 1004955978}, Kid5 = {shirt = 6905879940, pants = 1004854035}, Kid6 = {shirt = 109723746787655, pants = 1126824284},
	NeighborKid = {}, Milo = {}, June = {}, Pell = {}, Extra = {}, PaleKid = {}, Copy = {},
}

local function exists(id) return pcall(MS.GetProductInfo, MS, id) end

local out = {}
for name, c in pairs(CAST) do
	local missing = {}
	for _, k in ipairs({"hair", "hat", "shirt", "pants"}) do if c[k] and not exists(c[k]) then table.insert(missing, k .. "=" .. c[k]); c[k] = nil end end
	local d = Instance.new("HumanoidDescription")
	d.Shirt = c.shirt or 0; d.Pants = c.pants or 0
	local acc = {}
	if c.hair then table.insert(acc, {AssetId = c.hair, AccessoryType = A.Hair}) end
	if c.hat then table.insert(acc, {AssetId = c.hat, AccessoryType = A.Hat}) end
	d:SetAccessories(acc, true)
	for _, k in ipairs({"HeadColor", "TorsoColor", "LeftArmColor", "RightArmColor", "LeftLegColor", "RightLegColor"}) do d[k] = c.skin end
	d.HeightScale = c.h; slim(d)
	local m = P:CreateHumanoidModelFromDescription(d, Enum.HumanoidRigType.R15)
	m.Name = name; m.Humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	local old = C:FindFirstChild(name)
	m:PivotTo(old and old:GetPivot() or CFrame.new(300, 4.5, 300))
	if old then old:Destroy() end
	m.Parent = C
	K.classicHead(m, "neutral")
	table.insert(out, name .. (#missing > 0 and (" MISSING " .. table.concat(missing, ",")) or " ok"))
end
for name, o in pairs(OTHERS) do
	local old = C:FindFirstChild(name)
	local src = old and old:FindFirstChild("Humanoid") and old.Humanoid:FindFirstChildOfClass("HumanoidDescription")
	if src then
		local d = src:Clone(); slim(d)
		if o.shirt and exists(o.shirt) then d.Shirt = o.shirt end
		if o.pants and exists(o.pants) then d.Pants = o.pants end
		local m = P:CreateHumanoidModelFromDescription(d, Enum.HumanoidRigType.R15)
		m.Name = name; m.Humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		for k, v in pairs(old:GetAttributes()) do m:SetAttribute(k, v) end
		local face = old:FindFirstChild("ClassicHead") and old.ClassicHead.face.Texture
		m:PivotTo(old:GetPivot()); old:Destroy(); m.Parent = C
		if face then K.classicHead(m, "neutral").face.Texture = face end
		table.insert(out, name .. " slim")
	end
end
return table.concat(out, "\n")
