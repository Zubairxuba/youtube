-- "I Believe You" set additions, props and effects (ReplicatedStorage.BY, 2026-11-28). Build once in Edit: require(BY).build() -> workspace.Set.BY
-- Sets used: YD school yard (+ Leo's desk and chair, LEO carving here), MN Birch Street (+ a porch here), RC kitchen (+ stove and pot, the letter here).
-- Clouds: the server only sets the Clouds attribute (0-3) and Rain; BY.client() draws the puffs above every actor. BY.pop = a visible puff-out.
local RunService = game:GetService("RunService")
local V3, C3, CF = Vector3.new, Color3.fromRGB, CFrame.new
local BY = {}
local FLOOR = 0.9
function BY.Y(x, y, z) return V3(x, FLOOR + (y or 0), -120 + z) end
function BY.St(x, y, z) return V3(x, FLOOR + (y or 0), -250 + z) end
function BY.Kt(x, y, z) return V3(80 + x, FLOOR + (y or 0), 100 + z) end
local Y, St, Kt = BY.Y, BY.St, BY.Kt

local function part(parent, name, size, cf, color, mat, shape)
	local p = Instance.new("Part")
	p.Name = name; p.Anchored = true; p.CanCollide = false; p.CastShadow = true
	if shape then p.Shape = shape end
	p.Size = size; p.CFrame = typeof(cf) == "Vector3" and CF(cf) or cf; p.Color = color; p.Material = mat or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth; p.Parent = parent
	return p
end
local function model(parent, name) local m = Instance.new("Model"); m.Name = name; m.Parent = parent; return m end
local function text(p, face, str, color, font, ppu)
	local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = ppu or 60; sg.LightInfluence = 0.3; sg.Parent = p
	local t = Instance.new("TextLabel"); t.Name = "T"; t.Size = UDim2.fromScale(1, 1); t.BackgroundTransparency = 1; t.TextScaled = true
	t.Font = font or Enum.Font.GothamBlack; t.TextColor3 = color; t.Text = str; t.Parent = sg
	return t
end
local function mark(parent, name, cf)   -- hidden insert focus
	local m = model(parent, name)
	local p = part(m, "P", V3(0.2, 0.2, 0.2), cf, C3(255, 255, 255)); p.Transparency = 1; p.CanQuery = false; p.CastShadow = false
	m.PrimaryPart = p
	return m
end

------------------------------------------------------------------ build
function BY.build()
	local set = workspace:FindFirstChild("Set")
	local old = set:FindFirstChild("BY"); if old then old:Destroy() end
	local m = model(nil, "BY")
	-- Leo's school desk and chair in the yard, facing the school (camera side +z, so the desk faces -z)
	local dx, dz = 0, -2.0   -- yard local
	local d = model(m, "Desk")
	local top = part(d, "Top", V3(5.2, 0.3, 3.4), CF(Y(dx, 3.0, dz)), C3(196, 150, 96), Enum.Material.Wood); top.CanCollide = true
	for _, sx in ipairs({-2.3, 2.3}) do for _, sz in ipairs({-1.4, 1.4}) do part(d, "Leg", V3(0.25, 3.0, 0.25), CF(Y(dx + sx, 1.5, dz + sz)), C3(70, 76, 88), Enum.Material.Metal) end end
	part(d, "Shelf", V3(4.6, 0.15, 2.8), CF(Y(dx, 1.5, dz)), C3(150, 112, 70), Enum.Material.Wood)
	local carve = part(d, "Carve", V3(4.4, 0.02, 2.0), CF(Y(dx, 3.17, dz - 0.2)), C3(255, 255, 255)); carve.Transparency = 1; carve.CastShadow = false
	local ct = text(carve, Enum.NormalId.Top, "", C3(92, 60, 36), Enum.Font.GothamBlack, 80); ct.Name = "T"; ct.Rotation = 90
	local ch = model(m, "Chair")
	part(ch, "Seat", V3(2.6, 0.3, 2.4), CF(Y(dx, 2.0, dz + 3.8)), C3(86, 120, 190), Enum.Material.SmoothPlastic)
	part(ch, "Back", V3(2.6, 2.6, 0.25), CF(Y(dx, 3.5, dz + 2.7)), C3(86, 120, 190))
	for _, sx in ipairs({-1.1, 1.1}) do for _, sz in ipairs({2.8, 4.8}) do part(ch, "Leg", V3(0.2, 2.0, 0.2), CF(Y(dx + sx, 1.0, dz + sz)), C3(70, 76, 88), Enum.Material.Metal) end end
	for _, q in ipairs(d:GetDescendants()) do if q:IsA("BasePart") then q.CanQuery = false end end
	mark(m, "FM_Desk", CF(Y(dx, 3.4, dz)))
	mark(m, "FM_Chair", CF(Y(dx, 2.6, dz + 3.8)))
	-- the porch on Birch Street: deck, two steps, post, rail
	local p = model(m, "Porch")
	local px, pz = -6, 22.5
	part(p, "Deck", V3(12, 0.8, 6), CF(St(px, 1.2, pz)), C3(168, 126, 84), Enum.Material.WoodPlanks).CanCollide = true
	part(p, "Step1", V3(6, 0.7, 1.6), CF(St(px, 0.55, pz - 3.8)), C3(176, 134, 92), Enum.Material.WoodPlanks).CanCollide = true
	part(p, "Step2", V3(6, 0.7, 1.6), CF(St(px, 0.0, pz - 5.2)), C3(176, 134, 92), Enum.Material.WoodPlanks)
	for _, sx in ipairs({-5.6, 5.6}) do part(p, "Post", V3(0.5, 4, 0.5), CF(St(px + sx, 3.4, pz + 2.6)), C3(244, 240, 230), Enum.Material.Wood) end
	part(p, "Rail", V3(11.7, 0.35, 0.35), CF(St(px, 4.4, pz + 2.6)), C3(244, 240, 230), Enum.Material.Wood)
	for _, q in ipairs(p:GetDescendants()) do if q:IsA("BasePart") then q.CanQuery = false end end
	mark(m, "FM_Porch", CF(St(px, 3, pz)))
	-- the kitchen: a stove with a pot (Mom stirs) just in front of her spot
	local s = model(m, "Stove")
	part(s, "Body", V3(5.5, 2.4, 3.2), CF(Kt(-5.4, 1.2, 2.8)), C3(222, 224, 228), Enum.Material.Metal).CanCollide = true
	part(s, "Top", V3(5.5, 0.2, 3.2), CF(Kt(-5.4, 2.5, 2.8)), C3(60, 62, 68), Enum.Material.Metal)
	local pot = part(s, "Pot", V3(2.0, 1.6, 2.0), CF(Kt(-5.4, 3.5, 2.8)), C3(176, 60, 56), Enum.Material.Metal, Enum.PartType.Cylinder)
	pot.CFrame = CF(Kt(-5.4, 3.5, 2.8)) * CFrame.Angles(0, 0, math.rad(90))
	for _, q in ipairs(s:GetDescendants()) do if q:IsA("BasePart") then q.CanQuery = false end end
	-- the letter: a big flat paper standing on the counter for the insert
	local L = model(m, "FM_Letter")
	local paper = part(L, "Paper", V3(3.2, 4.2, 0.12), CF(Kt(2.0, 4.6, 2.0)), C3(250, 246, 232), Enum.Material.SmoothPlastic)
	local lt = text(paper, Enum.NormalId.Front, "", C3(190, 30, 36), Enum.Font.GothamBlack, 90)
	lt.Text = "FINAL\nNOTICE"; lt.Name = "T"
	L.PrimaryPart = paper
	m.Parent = set
end

------------------------------------------------------------------ show / hide
local function S() return workspace.Set.BY end
local function show(root, on)
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("BasePart") then
			if d:GetAttribute("T0") == nil then d:SetAttribute("T0", d.Transparency) end
			d.Transparency = on and d:GetAttribute("T0") or 1
		elseif d:IsA("SurfaceGui") then d.Enabled = on end
	end
end
function BY.desk(on) show(S().Desk, on); show(S().Chair, on) end
function BY.porch(on) show(S().Porch, on) end
function BY.stove(on) show(S().Stove, on) end
function BY.letter(on) show(S().FM_Letter, on) end
function BY.carve(str) local sg = S().Desk.Carve.SurfaceGui; sg.Enabled = (str or "") ~= ""; sg.T.Text = str or "" end

------------------------------------------------------------------ props in hands / on the body
local function weldTo(limb, item)
	for _, d in ipairs(item:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = false; d.CanCollide = false; d.CanQuery = false; d.Massless = true end end
	local root = item:IsA("BasePart") and item or item.PrimaryPart
	for _, d in ipairs(item:GetDescendants()) do
		if d:IsA("BasePart") and d ~= root then local w = Instance.new("WeldConstraint"); w.Part0 = root; w.Part1 = d; w.Parent = d end
	end
	local w = Instance.new("WeldConstraint"); w.Part0 = limb; w.Part1 = root; w.Parent = root
end
function BY.clearProps()
	for _, m in ipairs(workspace.Cast:GetChildren()) do
		for _, d in ipairs(m:GetChildren()) do if d.Name:match("^BY_") then d:Destroy() end end
	end
end
local function pencil(cf)
	local item = model(nil, "pencil")
	local body = part(item, "Body", V3(0.16, 1.5, 0.16), cf, C3(250, 200, 40))
	part(item, "Tip", V3(0.16, 0.3, 0.16), cf * CF(0, -0.9, 0), C3(60, 50, 44))
	part(item, "Eraser", V3(0.18, 0.22, 0.18), cf * CF(0, 0.85, 0), C3(236, 120, 130))
	item.PrimaryPart = body
	return item
end
function BY.hold(name, kind)
	local m = workspace.Cast[name]; local hand = m.RightHand; local root = m.HumanoidRootPart
	local old = m:FindFirstChild("BY_" .. kind); if old then old:Destroy() end
	local item, limb = nil, hand
	if kind == "pencil" then
		item = pencil(hand.CFrame * CF(0, -0.4, -0.35) * CFrame.Angles(math.rad(70), 0, 0))
	elseif kind == "pocket" then   -- pencil sticking up out of the front pocket
		limb = root
		item = pencil(root.CFrame * CF(-0.75, 0.2, -0.62) * CFrame.Angles(math.rad(-6), 0, math.rad(8)))
	elseif kind == "letter" then   -- an envelope in the hand
		item = model(nil, "letter")
		item.PrimaryPart = part(item, "Env", V3(0.9, 0.08, 1.3), hand.CFrame * CF(0, -0.35, -0.55), C3(250, 246, 232))
		part(item, "Seal", V3(0.5, 0.1, 0.12), hand.CFrame * CF(0, -0.35, -0.9), C3(190, 30, 36))
	elseif kind == "apron" then   -- paper edge sticking out of the apron
		limb = root
		item = model(nil, "apronletter")
		item.PrimaryPart = part(item, "Env", V3(0.8, 0.1, 0.9), root.CFrame * CF(0.55, -0.15, -0.68) * CFrame.Angles(math.rad(-20), 0, 0), C3(250, 246, 232))
	elseif kind == "spoon" then
		item = model(nil, "spoon")
		local h = part(item, "Handle", V3(0.14, 1.9, 0.14), hand.CFrame * CF(0, -0.2, -0.55) * CFrame.Angles(math.rad(80), 0, 0), C3(196, 150, 96), Enum.Material.Wood)
		part(item, "Bowl", V3(0.5, 0.2, 0.4), hand.CFrame * CF(0, -0.2, -1.5) * CFrame.Angles(math.rad(80), 0, 0), C3(196, 150, 96), Enum.Material.Wood)
		item.PrimaryPart = h
	end
	item.Name = "BY_" .. kind; weldTo(limb, item); item.Parent = m
end
function BY.drop(name, kind) local d = workspace.Cast[name]:FindFirstChild("BY_" .. kind); if d then d:Destroy() end end

------------------------------------------------------------------ clouds (server side: attributes only)
function BY.clouds(name, n) workspace.Cast[name]:SetAttribute("Clouds", n) end
function BY.rain(name, on) workspace.Cast[name]:SetAttribute("Rain", on and true or nil) end
function BY.pop(name, n)
	local m = workspace.Cast[name]
	m:SetAttribute("PopStamp", (m:GetAttribute("PopStamp") or 0) + 1)
	m:SetAttribute("Clouds", n)
end
-- an actor melts away (Leo gone): every part fades over dur
function BY.vanish(name, dur)
	local m = workspace.Cast[name]; m:SetAttribute("Vanish", os.clock()); m:SetAttribute("VanishDur", dur or 0.5)
	local TS = game:GetService("TweenService")
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") or d:IsA("Decal") then
			if d:GetAttribute("BYT0") == nil then d:SetAttribute("BYT0", d.Transparency) end
			TS:Create(d, TweenInfo.new(dur or 0.5), {Transparency = 1}):Play()
		end
	end
end
function BY.unvanish(name)
	local m = workspace.Cast:FindFirstChild(name); if not m then return end
	for _, d in ipairs(m:GetDescendants()) do
		if (d:IsA("BasePart") or d:IsA("Decal")) and d:GetAttribute("BYT0") ~= nil then d.Transparency = d:GetAttribute("BYT0") end
	end
	m:SetAttribute("Vanish", nil)
end

-- every line starts from the same state; o = what this line shows
function BY.reset(o)
	o = o or {}
	BY.clearProps()
	for _, c in ipairs(workspace.FX:GetChildren()) do c:Destroy() end
	for _, m in ipairs(workspace.Cast:GetChildren()) do
		BY.unvanish(m.Name)
		local want = o.clouds and o.clouds[m.Name] or 0
		if (m:GetAttribute("Clouds") or 0) ~= want then m:SetAttribute("Clouds", want) end
		local rain = o.rain and o.rain[m.Name] or nil
		if m:GetAttribute("Rain") ~= rain then m:SetAttribute("Rain", rain) end
	end
	BY.desk(o.desk == true); BY.porch(o.porch == true); BY.stove(o.stove == true)
	BY.letter(o.letter == true); BY.carve(o.carve or "")
end

------------------------------------------------------------------ client: cloud puffs above every actor with the Clouds attribute
function BY.client()
	local fx = workspace:WaitForChild("FX")
	local rng = Random.new(5)
	local PUFFS = {{0, 0, 0, 2.4}, {-1.1, -0.15, 0.2, 1.7}, {1.1, -0.1, -0.1, 1.8}, {-0.4, 0.45, 0, 1.6}, {0.55, 0.4, 0.15, 1.5}}
	local function sphere(name, size, color, tr)
		local p = Instance.new("Part"); p.Name = name; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false
		p.Shape = Enum.PartType.Ball; p.Size = size; p.Color = color; p.Material = Enum.Material.SmoothPlastic; p.Transparency = tr or 0; p.Parent = fx
		return p
	end
	local function make()
		local c = {puffs = {}, drops = {}}
		for i, d in ipairs(PUFFS) do c.puffs[i] = sphere("Puff", V3(d[4], d[4] * 0.8, d[4] * 0.9), C3(214, 218, 226)) end
		return c
	end
	local function destroy(c) for _, p in ipairs(c.puffs) do p:Destroy() end for _, d in ipairs(c.drops) do d:Destroy() end end
	local mist = {}
	local function burst(at)
		for _ = 1, 14 do
			local p = sphere("Mist", V3(0.7, 0.6, 0.7), C3(226, 230, 236), 0.2)
			mist[#mist + 1] = {p, at, V3(rng:NextNumber(-4, 4), rng:NextNumber(-1, 4), rng:NextNumber(-4, 4)), 0}
		end
	end
	local sets, stamps = {}, {}
	RunService.RenderStepped:Connect(function(dt)
		local t = workspace:GetServerTimeNow()
		for _, m in ipairs(workspace.Cast:GetChildren()) do
			local root = m:FindFirstChild("HumanoidRootPart")
			if root then
				local n = (root.Position.Y > -10 and m:GetAttribute("Vanish") == nil) and (m:GetAttribute("Clouds") or 0) or 0
				local list = sets[m]; if not list then list = {}; sets[m] = list end
				local popped = (m:GetAttribute("PopStamp") or 0) ~= (stamps[m] or 0)
				stamps[m] = m:GetAttribute("PopStamp") or 0
				while #list > n do
					local c = table.remove(list)
					if popped then burst(c.puffs[1].Position) end
					destroy(c)
				end
				while #list < n do list[#list + 1] = make() end
				local storm = n >= 3
				local rain = m:GetAttribute("Rain") == true
				for i, c in ipairs(list) do
					local slot = (i - (n + 1) / 2) * 2.1
					local base = root.Position + root.CFrame.RightVector * slot + V3(0, 5.6 + ((i == 2 and n == 3) and 0.7 or 0) + math.sin(t * 1.2 + i * 2) * 0.12, 0)
					local col = (storm or rain) and C3(78, 82, 96) or C3(214, 218, 226)
					for k, p in ipairs(c.puffs) do
						local d = PUFFS[k]
						p.Position = base + V3(d[1] + math.sin(t * 0.8 + k) * 0.08, d[2], d[3]); p.Color = col
					end
					if rain then   -- streaks falling from the cloud onto the head
						if #c.drops == 0 then for k = 1, 9 do c.drops[k] = sphere("Drop", V3(0.07, 0.7, 0.07), C3(170, 196, 230), 0.15); c.drops[k].Shape = Enum.PartType.Block end end
						for k, dr in ipairs(c.drops) do
							local ph = ((t * 2.6 + k * 0.37) % 1)
							dr.Position = base + V3(((k * 0.618) % 1 - 0.5) * 2.2, -0.7 - ph * 4.0, ((k * 0.381) % 1 - 0.5) * 1.0)
							dr.Transparency = 0.15 + ph * 0.6
						end
					elseif #c.drops > 0 then for _, dr in ipairs(c.drops) do dr:Destroy() end c.drops = {} end
				end
			end
		end
		for k = #mist, 1, -1 do
			local s = mist[k]; s[4] += dt
			s[1].Position = s[2] + s[3] * s[4]; s[1].Transparency = math.min(1, 0.2 + s[4] * 1.6); s[1].Size = V3(0.7, 0.6, 0.7) * (1 + s[4] * 2.2)
			if s[4] > 0.5 then s[1]:Destroy(); table.remove(mist, k) end
		end
	end)
end

return BY
