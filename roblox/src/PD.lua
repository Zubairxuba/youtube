-- "Picture Day" helpers shared by the Part files (ReplicatedStorage.PD; NOT in the Parts folder).
local RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local SP = require(RS:WaitForChild("Spots"))
local PD = {}
local V3 = Vector3.new
PD.PIC, PD.HALL = SP.PICTURE, SP.HALL

-- who stands where for the class photo (Sam m3, Leo b3, Ava f3 and Hale at the tripod are fixed)
PD.CROWD = {f1 = "Kid1", f5 = "Kid4", m1 = "Kid5", m4 = "Kid6", b1 = "Mia", b5 = "Brody"}   -- thin: the centre stays open so the camera sees Sam, Leo, Ava and the pale kid

-- fixed timeline cue: act/face/talk for one actor at `t` seconds after the line starts
function PD.cue(K, S, who, t, anim, face, say)
	S.at(math.max(0, t), function()
		if anim then K.anim(who, anim, 0.15) end
		if face then K.face(who, face, 0.25) end
		if say then K.talk(who, say) end
	end)
end

-- ----- picture-day state helpers (every line sets its own state, a line never relies on the previous one) -----
local function bodyParts(m)
	local out = {}
	for _, d in ipairs(m:GetDescendants()) do
		if (d:IsA("BasePart") and d.Name ~= "HumanoidRootPart") or d:IsA("Decal") then out[#out + 1] = d end
	end
	return out
end

-- Leo fades like ink in water (alpha 0 = solid .. 1 = gone) over `dur` s
function PD.fade(name, alpha, dur)
	local m = workspace.Cast:FindFirstChild(name); if not m then return end
	for _, d in ipairs(bodyParts(m)) do
		if dur and dur > 0 then TweenService:Create(d, TweenInfo.new(dur, Enum.EasingStyle.Sine), {Transparency = alpha}):Play() else d.Transparency = alpha end
	end
end
PD.unfade = function(name) PD.fade(name, 0, 0)
	local m = workspace.Cast:FindFirstChild(name); if not m then return end
	for _, d in ipairs(m:GetDescendants()) do if d:IsA("Decal") then d.Transparency = 0 end end
end

-- the pale kid burns white and disappears
function PD.burn(name, dur)
	local m = workspace.Cast:FindFirstChild(name); if not m then return end
	for _, d in ipairs(bodyParts(m)) do
		if d:IsA("BasePart") then
			if d:GetAttribute("C0") == nil then d:SetAttribute("C0", d.Color); d:SetAttribute("M0", d.Material.Name) end
			d.Material = Enum.Material.Neon
			TweenService:Create(d, TweenInfo.new(dur, Enum.EasingStyle.Sine), {Color = Color3.new(1, 1, 1), Transparency = 1}):Play()
		else
			TweenService:Create(d, TweenInfo.new(dur), {Transparency = 1}):Play()
		end
	end
end
function PD.unburn(name)
	local m = workspace.Cast:FindFirstChild(name); if not m then return end
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") and d:GetAttribute("C0") ~= nil then d.Color = d:GetAttribute("C0"); d.Material = Enum.Material[d:GetAttribute("M0")] end
		if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then d.Transparency = 0 end
		if d:IsA("Decal") then d.Transparency = 0 end
	end
end

-- the pale kid wears Leo's striped shirt (on) or his own mustard vest (off)
function PD.stripes(on)
	local pk, leo = workspace.Cast:FindFirstChild("PaleKid"), workspace.Cast:FindFirstChild("Leo")
	local ps, ls = pk and pk:FindFirstChildOfClass("Shirt"), leo and leo:FindFirstChildOfClass("Shirt")
	if not (ps and ls) then return end
	if ps:GetAttribute("Own") == nil then ps:SetAttribute("Own", ps.ShirtTemplate) end
	ps.ShirtTemplate = on and ls.ShirtTemplate or ps:GetAttribute("Own")
end

-- camera flash: white-out + bulb light. Fires once; call at the flash event.
function PD.flash()
	local cc = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
	local bulb = workspace.Set.PictureDay.BigCamera:FindFirstChild("FlashBulb")
	local pl = bulb and bulb:FindFirstChild("Flash")
	local base = cc and cc.Brightness or 0
	if cc then cc.Brightness = 1.2 end
	if pl then pl.Brightness = 12 end
	task.spawn(function()
		for i = 1, 14 do
			task.wait(0.03)
			if cc then cc.Brightness = base + (1.2 - base) * (1 - i / 14) ^ 2 end
		end
		if cc then cc.Brightness = base end
		if pl then pl.Brightness = 0 end
	end)
end

-- the camera body shudders (about 1 s)
function PD.shudder(dur)
	local cam = workspace.Set.PictureDay.BigCamera
	local body, base = cam:FindFirstChild("Body"), nil
	if not body then return end
	local parts = {}
	for _, d in ipairs(cam:GetChildren()) do if d:IsA("BasePart") and d.Name ~= "Leg" then parts[d] = d.CFrame end end
	local t0 = os.clock()
	task.spawn(function()
		while os.clock() - t0 < (dur or 1) do
			local j = CFrame.new((math.random() - 0.5) * 0.16, (math.random() - 0.5) * 0.1, (math.random() - 0.5) * 0.16)
			for p, cf in pairs(parts) do p.CFrame = cf * j end
			task.wait(0.03)
		end
		for p, cf in pairs(parts) do p.CFrame = cf end
	end)
end

-- the A-frame sign by the photographer
function PD.signText(text)
	local b = workspace.Set.PictureDay.AFrame:FindFirstChild("Board")
	local l = b and b:FindFirstChildWhichIsA("TextLabel", true)
	if l then l.Text = text end
end

-- hallway photo wall: o = {y26 = bool, leo = bool, sam = bool, pale = bool (default true)}
function PD.hall(o)
	o = o or {}
	local h = workspace.Set.PictureDay.Hallway
	local p = h:FindFirstChild("Photo2026")
	for _, d in ipairs(p:GetDescendants()) do
		if d:IsA("BasePart") then d.Transparency = o.y26 and 0 or 1 elseif d:IsA("SurfaceGui") then d.Enabled = o.y26 and true or false end
	end
	local pic = p.Frame.Gui.Mat.Pic
	local function vis(folder, v) local f = pic:FindFirstChild(folder); if f then for _, c in ipairs(f:GetChildren()) do c.Visible = v and true or false end end end
	vis("LeoGhost", o.leo); vis("SamGhost", o.sam); vis("PaleKid", o.pale ~= false)
end

-- stage the class photo on the school steps. o: pale = "b4"|"b3"|nil, leo = bool(default true), sam = "m3"(default)|"b1"|spot|false, gather = bool
-- (gather: the kids start on the path and K.walk into the rows), ending = true (Sam alone in the back corner, Leo in front)
function PD.stage(K, o)
	o = o or {}
	local P = PD.PIC
	local hale = (o.hale ~= false) and not o.ending
	local names = {"Ava"}
	if hale then names[#names + 1] = "Hale" end
	for spot, n in pairs(PD.CROWD) do if not (o.ending and (spot == "f1" or spot == "m1")) then names[#names + 1] = n end end
	if o.sam ~= false then names[#names + 1] = "Sam" end
	if o.leo ~= false then names[#names + 1] = "Leo" end
	if o.pale then names[#names + 1] = "PaleKid" end
	if o.okafor then names[#names + 1] = "Okafor" end
	K.only(table.unpack(names))
	PD.unfade("Leo"); PD.unburn("PaleKid"); PD.stripes(o.stripes and true or false)
	local function put(n, spot, face, anim, from)
		local s = P[spot] or spot
		K.place(n, from or s.pos, s.look)
		K.face(n, face or "glee", 0)
		K.anim(n, anim or "idle", 0.1)
		if from then task.defer(function() K.walk(n, s.pos, 8) end) end
	end
	local samSpot = (o.sam ~= false) and (o.sam or "m3") or nil   -- a string spot name, or a custom {pos, look} table
	local paleSpot = o.pale
	for spot, n in pairs(PD.CROWD) do
		local skip = o.ending and (spot == "f1" or spot == "m1")   -- the ending wide must show Sam in his corner: nobody in front of him
		if spot ~= samSpot and spot ~= paleSpot and not skip then put(n, spot, "glee", "idle", o.gather and V3(P[spot].pos.X - 12, 0, P[spot].pos.Z + (math.random() - 0.5) * 3)) end
	end
	put("Ava", "f3", "glee")
	if hale then K.place("Hale", P.tripod.pos, P.tripod.look); K.face("Hale", "glee", 0); K.anim("Hale", "idle", 0.1) end
	if samSpot then put("Sam", samSpot, o.ending and "sad" or "neutral") end
	if o.leo ~= false then put("Leo", o.ending and "m3" or "b3", "glee") end
	if o.okafor then put("Okafor", "teacher", "worried") end
	if o.pale then put("PaleKid", o.pale, "glee"); K.noFidget("PaleKid") end
	PD.signText(o.sign or "SMILE!")
end

return PD
