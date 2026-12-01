-- SPOT TESTER (backlot 3i). Run in the CLIENT datamodel during Play (Sam's root anchored on the server).
-- Moves Sam locally to each candidate, asks Framer.plan for close/medium/full/wide (eye_level + three_quarter),
-- and reports which spots plan with no block. Returns a text table; the caller records passing spots in Spots.lua.
local F = require(game.ReplicatedStorage.Framer)
local CAND = _G.SPOT_CANDIDATES
local sam = workspace.Cast.Sam
local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = {workspace.Cast}
local hip = sam:GetPivot().Position.Y - (workspace:Raycast(sam:GetPivot().Position, Vector3.new(0, -20, 0), rp) or {Position = sam:GetPivot().Position - Vector3.new(0, 3, 0)}).Position.Y
local out = {}
for _, c in ipairs(CAND) do
	local hit = workspace:Raycast(c.pos + Vector3.new(0, 6, 0), Vector3.new(0, -30, 0), rp)
	local y = hit and hit.Position.Y or c.pos.Y
	local p = Vector3.new(c.pos.X, y + hip, c.pos.Z)
	sam:PivotTo(CFrame.lookAt(p, Vector3.new(c.look.X, p.Y, c.look.Z)))
	task.wait(0.05)
	local res, pass = {}, true
	for _, size in ipairs({"close", "medium", "full", "wide"}) do
		for _, ang in ipairs({"eye_level", "three_quarter"}) do
			local ok, plan = pcall(F.plan, {frame = size, actor = "Sam"}, {angle = ang, dur = 1.5})
			local tag
			if not ok then tag = "ERR"
			elseif not plan then tag = "nil"
			elseif plan.blocked then tag = "X"
			elseif plan.legs then tag = "legs"
			elseif plan.shifted then tag = "shift"
			else tag = "ok" end
			if tag ~= "ok" and tag ~= "legs" then pass = false end
			table.insert(res, size:sub(1, 1) .. (ang == "eye_level" and "E" or "3") .. "=" .. tag)
		end
	end
	table.insert(out, string.format("%s %-4s %s.%s floor=%s %s", pass and "PASS" or "fail", "", c.loc, c.name, hit and hit.Instance.Name or "none", table.concat(res, " ")))
end
return table.concat(out, "\n")
