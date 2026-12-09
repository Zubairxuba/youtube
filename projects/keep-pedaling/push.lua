local H = game:GetService("HttpService")
local RS = game.ReplicatedStorage
local function get(p) return H:GetAsync("http://127.0.0.1:8765/" .. p, true) end
RS.B3B.Source = get("roblox/src/B3B.lua")
RS.B3BM.Source = get("roblox/src/B3BM.lua")
RS.Timeline.Source = get("projects/keep-pedaling/Timeline.lua")
RS.Parts.KeepPedaling.Source = get("projects/keep-pedaling/Part.lua")
return "pushed"
