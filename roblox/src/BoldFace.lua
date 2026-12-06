-- BoldFace (CHAR upgrade, 2026-12-02): thick, exaggerated faces drawn in a SurfaceGui on the classic head.
-- BoldFace.apply(classicHead, preset, open)  preset = key of PRESETS, open = 0..1 extra mouth opening (talking).
-- Canvas is 400 x 280. Eyes and brows are Frames with UICorner; mouths are uploaded atlases (2026-12-05).
local M = {}
M.FIT = {w = 0.66, dy = 0.04, fwd = 1.265, sc = 1.02}   -- 2026-12-04: face inside the head, almost on its surface (it hung past the cheeks and brows)   -- plate width = share of the part's Size.X (the visible head is about 1.2 studs wide at scale 1)
-- FIT.sc: the whole face is drawn this much bigger than the 400x200 layout, around its centre (200, 100)
local YOFF = 40   -- the canvas is 400x280; the face layout (drawn for 200 rows) sits YOFF lower

local INK = Color3.fromRGB(20, 14, 12)
local WHITE = Color3.fromRGB(252, 250, 246)
local TEAR = Color3.fromRGB(120, 190, 250)

-- eye: w,h = eye white size; pupil = pupil diameter (0 = none); lid = share of the eye covered from the top (0..1);
-- brow: ang = degrees (positive tilts the inner end down = angry), y = brow centre y, len;
-- mouth: {shape, scale}; shape = atlas in M.MOUTHS (O round, D smile, N frown, G gritted, L line, S one corner up, X too many teeth)
M.PRESETS = {
	neutral    = {eye = {w = 62, h = 70, pupil = 34, lid = 0},    brow = {ang = 0, y = 34, len = 70},  mouth = {"L", 1}},
	scared     = {eye = {w = 80, h = 90, pupil = 32, lid = 0},    brow = {ang = -22, y = 22, len = 80}, mouth = {"O", 0.95}},
	shocked    = {eye = {w = 86, h = 96, pupil = 28, lid = 0},    brow = {ang = -12, y = 18, len = 84}, mouth = {"O", 1}},
	angry      = {eye = {w = 66, h = 56, pupil = 34, lid = 0.38}, brow = {ang = 26, y = 40, len = 92},  mouth = {"G", 1}},
	sly        = {eye = {w = 64, h = 62, pupil = 34, lid = 0.45}, brow = {ang = 10, y = 34, len = 80, one = true}, mouth = {"D", 0.9}},
	grin       = {eye = {w = 62, h = 66, pupil = 36, lid = 0.2},  brow = {ang = -10, y = 28, len = 76}, mouth = {"D", 1}},
	sad        = {eye = {w = 62, h = 76, pupil = 38, lid = 0.25}, brow = {ang = -26, y = 32, len = 78}, mouth = {"N", 0.9}},
	cry        = {eye = {w = 66, h = 70, pupil = 38, lid = 0.3, tears = true}, brow = {ang = -30, y = 30, len = 82}, mouth = {"N", 1.05}},
	blank      = {eye = {w = 58, h = 62, pupil = 12, lid = 0.2},  brow = {ang = 0, y = 36, len = 64},  mouth = {"L", 0.75}},
	worried    = {eye = {w = 70, h = 82, pupil = 34, lid = 0},    brow = {ang = -24, y = 26, len = 76}, mouth = {"N", 0.7}},
	suspicious = {eye = {w = 64, h = 60, pupil = 34, lid = 0.5},  brow = {ang = 14, y = 34, len = 84, one = true}, mouth = {"L", 1.05}},
	determined = {eye = {w = 66, h = 66, pupil = 42, lid = 0},    brow = {ang = 18, y = 46, len = 82},  mouth = {"S", 1}},
	creepy     = {eye = {w = 70, h = 70, pupil = 10, lid = 0},    brow = {ang = 14, y = 30, len = 84}, mouth = {"X", 1}},
}
-- HERO faces (user 2026-12-06: "too innocent, some attitude, a gentleman"): a blend of the A attitude / B gentleman / C cool mockups
-- (reference/char_upgrade/12_hero_face_options.jpg): half-lidded eyes, one raised brow, a small confident smirk. Used for heads of models named Sam*.
-- Big reactions (scared, shocked, cry) stay wide-eyed so the story still reads; the calm and angry faces get the attitude.
M.HERO = {
	determined = {eye = {w = 64, h = 58, pupil = 38, lid = 0.28}, brow = {ang = 8, y = 36, len = 82, one = true}, mouth = {"S", 0.95}},
	neutral    = {eye = {w = 62, h = 60, pupil = 36, lid = 0.25}, brow = {ang = 5, y = 35, len = 76, one = true}, mouth = {"S", 0.8}},
	stare      = {eye = {w = 62, h = 60, pupil = 36, lid = 0.3},  brow = {ang = 6, y = 35, len = 78, one = true}, mouth = {"L", 1}},
	angry      = {eye = {w = 64, h = 52, pupil = 36, lid = 0.42}, brow = {ang = 18, y = 40, len = 90, one = true}, mouth = {"G", 1}},
	worried    = {eye = {w = 64, h = 68, pupil = 36, lid = 0.12}, brow = {ang = -14, y = 30, len = 74, one = true}, mouth = {"N", 0.7}},
	sad        = {eye = {w = 62, h = 66, pupil = 38, lid = 0.3},  brow = {ang = -20, y = 33, len = 76, one = true}, mouth = {"N", 0.85}},
	grin       = {eye = {w = 62, h = 60, pupil = 36, lid = 0.3},  brow = {ang = 4, y = 34, len = 76, one = true}, mouth = {"S", 1.05}},
}
-- One face style for Sam (user 2026-12-07: the hero flipped between the old round innocent eyes/brows and the gentleman face): every PRESET without a
-- hand-made HERO face gets a derived one (half lids, one raised brow, eyes a little smaller; the mood and the mouth stay), so no mood falls back to the old look.
for k, p in pairs(M.PRESETS) do
	if not M.HERO[k] then
		local e, b = {}, {}
		for kk, v in pairs(p.eye) do e[kk] = v end
		for kk, v in pairs(p.brow) do b[kk] = v end
		e.w, e.h, e.lid = e.w * 0.92, e.h * 0.9, math.max(e.lid, 0.14)
		b.one, b.ang = true, b.ang * 0.7
		M.HERO[k] = {eye = e, brow = b, mouth = p.mouth}
	end
end
-- uploaded atlases (roblox/faces/make.py): 2x2 cells of 512x320 = talk steps 0, 1/3, 2/3, 1
M.MOUTHS = {O = 111059688123345, D = 80077003910115, N = 97242307123161, G = 132505437413897, L = 101919294642119, S = 85039773150494, X = 87595702161067}
local MOUTH_TOP = 142   -- layout y every mouth hangs from

local function box(parent, name, x, y, w, h, color, rot, corner)
	local f = Instance.new("Frame"); f.Name = name; f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromOffset(200 + (x - 200) * M.FIT.sc, 100 + (y - 100) * M.FIT.sc + YOFF); f.Size = UDim2.fromOffset(w * M.FIT.sc, h * M.FIT.sc); f.BackgroundColor3 = color
	f.BorderSizePixel = 0; f.Rotation = rot or 0
	if corner then local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(corner, 0); c.Parent = f end
	f.Parent = parent
	return f
end

local function mouthStep(img, open)
	local i = math.clamp(math.floor((open or 0) * 3 + 0.5), 0, 3)
	img.ImageRectOffset = Vector2.new((i % 2) * 512, math.floor(i / 2) * 320)
end

local function drawMouth(g, m, open)
	local s = m[2] * M.FIT.sc
	local img = Instance.new("ImageLabel"); img.Name = "Mouth"; img.BackgroundTransparency = 1
	img.Image = "rbxassetid://" .. M.MOUTHS[m[1]]; img.ImageRectSize = Vector2.new(512, 320)
	img.AnchorPoint = Vector2.new(0.5, 0)
	img.Position = UDim2.fromOffset(200, 100 + (MOUTH_TOP - 100) * M.FIT.sc - 10 * s + YOFF)   -- 10 = the margin above the mouth in a cell
	img.Size = UDim2.fromOffset(200 * s, 125 * s)
	mouthStep(img, open); img.Parent = g
end

function M.apply(head, preset, open)
	local model = head:FindFirstAncestorOfClass("Model")
	local hero = model and model.Name:sub(1, 3) == "Sam" and M.HERO[preset]
	local p = hero or M.PRESETS[preset] or M.PRESETS.neutral
	-- the Head mesh is drawn 1.25x its part, so a SurfaceGui on the part sits inside the mesh: use a plate in front of it
	-- the plate and SurfaceGui are made once and reused: a NEW SurfaceGui can take seconds to draw, so a face change only redraws the frames
	local plate = head:FindFirstChild("BoldPlate")
	local g = plate and plate:FindFirstChild("Bold")
	if g then g:ClearAllChildren() else
		if plate then plate:Destroy() end
		local K = M.FIT   -- fit numbers measured on the lab (width share of Size.X, forward offset share of Size.Z)
		plate = Instance.new("Part"); plate.Name = "BoldPlate"; plate.Transparency = 0.95   -- 1 and 0.98 hide the SurfaceGui; 0.95 draws it and the plate is invisible
		plate.Color = head.Color; plate.CanCollide = false; plate.CanQuery = false
		plate.CanTouch = false; plate.Massless = true; plate.CastShadow = false
		plate.Size = Vector3.new(head.Size.X * K.w, head.Size.X * K.w * 0.7, 0.05)
		plate.CFrame = head.CFrame * CFrame.new(0, K.dy * head.Size.Y, -(head.Size.Z * 0.5 * K.fwd))   -- position BEFORE the weld: a welded part drags the whole rig
		plate.Parent = head
		local w = Instance.new("WeldConstraint"); w.Part0 = head; w.Part1 = plate; w.Parent = plate
		g = Instance.new("SurfaceGui"); g.Name = "Bold"; g.Face = Enum.NormalId.Front; g.Adornee = plate
		g.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize; g.CanvasSize = Vector2.new(400, 280)
		g.LightInfluence = 1;   -- lit like the head, else the face glows in dim rooms
		 g.Brightness = 1; g.ClipsDescendants = true; g.Parent = plate
	end
	local face = head:FindFirstChild("face"); if face then face.Transparency = 1 end
	local e = p.eye
	for i, sx in ipairs({-1, 1}) do
		local cx = 200 + sx * 62
		local lh = e.h * e.lid
		local white, clip
		if e.lid > 0 then   -- the eye is clipped from the top (a skin-coloured lid showed as a patch on the head, 2026-12-04)
			clip = box(g, "Eye" .. i, cx, 92 + lh / 2, e.w + 14, e.h - lh + 7, WHITE, 0, nil)
			clip.BackgroundTransparency = 1; clip.ClipsDescendants = true
			white = Instance.new("Frame"); white.BorderSizePixel = 0; white.BackgroundColor3 = WHITE; white.AnchorPoint = Vector2.new(0.5, 1)
			white.Position = UDim2.new(0.5, 0, 1, -7 * M.FIT.sc); white.Size = UDim2.fromOffset(e.w * M.FIT.sc, e.h * M.FIT.sc); white.Parent = clip
			local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0.5, 0); c.Parent = white
		else
			white = box(g, "Eye" .. i, cx, 92, e.w, e.h, WHITE, 0, 0.5)
		end
		local stroke = Instance.new("UIStroke"); stroke.Thickness = 8; stroke.Color = INK; stroke.Parent = white
		if e.pupil > 0 then
			local py = 96 + (e.lid > 0 and e.h * e.lid * 0.15 or 0)
			local dots = {box(g, "Pupil" .. i, cx, py, e.pupil, e.pupil, INK, 0, 0.5)}
			if e.pupil >= 24 then dots[2] = box(g, "Glint" .. i, cx + e.pupil * 0.2, py - e.pupil * 0.22, e.pupil * 0.3, e.pupil * 0.3, WHITE, 0, 0.5) end   -- catch light; pin pupils stay dead
			for n, d in ipairs(dots) do
				d.ZIndex = n + 1
				if clip then   -- inside the lid clip, else pupil and glint poke out over the eyelid
					d.Position -= clip.Position - UDim2.fromOffset(clip.Size.X.Offset / 2, clip.Size.Y.Offset / 2); d.Parent = clip
				end
			end
		end
		if e.lid > 0 then box(g, "LidLine" .. i, cx, 92 - e.h / 2 + lh, e.w + 10, 7, INK, 0, 0.5).ZIndex = 4 end
		if e.tears then box(g, "Tear" .. i, cx + sx * 8, 92 + e.h / 2 + 12, 14, 26, TEAR, 0, 0.5) end
		-- BLINK (kit idea E, 2026-12-05): a closed-eye line, hidden until M.setBlink hides the eye frames
		-- (a skin-coloured lid frame read as a darker disc on the head: the SurfaceGui is lit differently)
		local lineF = box(g, "BlinkLine" .. i, cx, 98, e.w + 4, 9, INK, sx * -4, 0.5); lineF.ZIndex = 9; lineF.Visible = false
		local b = p.brow
		local rot = b.ang * -sx   -- positive ang: inner ends go down (angry V)
		if not (b.one and sx > 0) then
			box(g, "Brow" .. i, cx - sx * 4, b.y, b.len, 14, INK, rot, 0.5)
		else
			box(g, "Brow" .. i, cx - sx * 4, b.y - 16, b.len, 14, INK, -rot * 0.4, 0.5)
		end
	end
	drawMouth(g, p.mouth, open)
	g:SetAttribute("Preset", preset)
	return g
end

-- talking flap: move to another cell of the same image (nothing reloads, so no blank frame)
function M.setOpen(head, open)
	local pl = head:FindFirstChild("BoldPlate"); local g = pl and pl:FindFirstChild("Bold")
	if not g then return end
	for _, x in ipairs(g:GetChildren()) do if x.Name == "Mouth" then mouthStep(x, open) end end   -- server and client copies
end

-- eyes shut (true) or open: toggles the BlinkLid/BlinkLine frames drawn by apply; nothing is rebuilt
function M.setBlink(head, shut)
	local pl = head:FindFirstChild("BoldPlate"); local g = pl and pl:FindFirstChild("Bold")
	if not g then return end
	for _, x in ipairs(g:GetChildren()) do
		local n = x.Name
		if n:sub(1, 5) == "Blink" then x.Visible = shut
		elseif n:match("^Eye%d") or n:match("^Pupil%d") or n:match("^Glint%d") or n:match("^LidLine%d") then x.Visible = not shut end
	end
end

function M.preload()
	local list = {}
	for _, id in pairs(M.MOUTHS) do local i = Instance.new("ImageLabel"); i.Image = "rbxassetid://" .. id; table.insert(list, i) end
	game:GetService("ContentProvider"):PreloadAsync(list)
end

-- the kit's old face names -> bold presets
M.MAP = {neutral = "neutral", smile = "grin", laugh = "grin", glee = "grin", scared = "scared", shocked = "shocked", worried = "worried",
	uhoh = "worried", sad = "sad", cry = "cry", stare = "blank", suspicious = "suspicious", smirk = "sly", awkward = "worried",
	grimace = "angry", angry = "angry", sleepy = "blank", creepy = "creepy", hypno = "blank", determined = "determined"}

return M
