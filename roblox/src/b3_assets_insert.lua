-- Run once in Edit (execute_luau) when ServerStorage.B3Assets is missing, then require(B3P).build().
-- The ten approved free store models for Keep Pushing; every script, sound and package link is removed.
local SS = game:GetService("ServerStorage")
local f = SS:FindFirstChild("B3Assets") or Instance.new("Folder"); f.Name = "B3Assets"; f.Parent = SS
local ids = {R27 = 106106174990204, R1 = 6954402445, R14 = 2128776869, G16 = 430367848, T12 = 2210545308,
	N2 = 4893246329, N3 = 3287226226, N25 = 12427458484, T13 = 14212653287, N5 = 79689531752352}
local out = {}
for code, id in pairs(ids) do
	if not f:FindFirstChild(code) then
		local m = Instance.new("Model"); m.Name = code
		for _, x in ipairs(game:GetObjects("rbxassetid://" .. id)) do x.Parent = m end
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("LuaSourceContainer") or d:IsA("Sound") or d.ClassName:find("Audio") or d:IsA("SoundGroup") or d:IsA("PackageLink") or d:IsA("Camera")
				or (code == "N5" and d:IsA("SurfaceGui")) then -- N5 carries a display pack's text labels
				d:Destroy()
			elseif d:IsA("BasePart") then
				d.Anchored = true
			end
		end
		m.Parent = f
	end
	table.insert(out, code .. "=" .. #f[code]:GetDescendants())
end
for _, d in ipairs(f:GetDescendants()) do assert(not d:IsA("LuaSourceContainer") and not d:IsA("Sound"), "unsafe item left: " .. d:GetFullName()) end
return table.concat(out, " ")
