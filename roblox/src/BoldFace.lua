-- BoldFace (CHAR upgrade, 2026-12-02): thick, exaggerated faces drawn in a SurfaceGui on the classic head.
-- BoldFace.apply(classicHead, preset, open)  preset = key of PRESETS, open = 0..1 extra mouth opening (talking).
-- Canvas is 400 x 280. Shapes are Frames with UICorner; no images, no uploads.
local M = {}
M.FIT = {w = 0.66, dy = 0.04, fwd = 1.265, sc = 1.02}   -- 2026-12-04: face inside the head, almost on its surface (it hung past the cheeks and brows)   -- plate width = share of the part's Size.X (the visible head is about 1.2 studs wide at scale 1)
-- FIT.sc: the whole face is drawn this much bigger than the 400x200 layout, around its centre (200, 100)
local YOFF = 40   -- the canvas is 400x280; the face layout (drawn for 200 rows) sits YOFF lower

local INK = Color3.fromRGB(20, 14, 12)
local WHITE = Color3.fromRGB(252, 250, 246)
local TEETH = Color3.fromRGB(246, 244, 236)
local TEAR = Color3.fromRGB(120, 190, 250)

-- eye: w,h = eye white size; pupil = pupil diameter (0 = none); lid = share of the eye covered from the top (0..1);
-- brow: ang = degrees (positive tilts the inner end down = angry), y = brow centre y, len;
-- mouth: kind O (oval), D (smile half-disc), N (frown half-disc), G (gritted teeth), L (line); w,h; teeth = show a teeth band
M.PRESETS = {
	neutral   = {eye = {w = 62, h = 70, pupil = 28, lid = 0},    brow = {ang = 0, y = 34, len = 70},  mouth = {kind = "L", w = 70, h = 10}},
	scared    = {eye = {w = 84, h = 96, pupil = 18, lid = 0},    brow = {ang = -22, y = 20, len = 80}, mouth = {kind = "O", w = 54, h = 74}},
	shocked   = {eye = {w = 92, h = 104, pupil = 14, lid = 0},   brow = {ang = -12, y = 14, len = 84}, mouth = {kind = "O", w = 80, h = 96}},
	angry     = {eye = {w = 66, h = 56, pupil = 30, lid = 0.38}, brow = {ang = 26, y = 40, len = 92},  mouth = {kind = "G", w = 120, h = 44}},
	sly       = {eye = {w = 64, h = 62, pupil = 30, lid = 0.45}, brow = {ang = 10, y = 34, len = 80, one = true}, mouth = {kind = "D", w = 150, h = 78, teeth = true}},
	grin      = {eye = {w = 62, h = 66, pupil = 28, lid = 0.2},  brow = {ang = -10, y = 28, len = 76}, mouth = {kind = "D", w = 160, h = 86, teeth = true}},
	sad       = {eye = {w = 62, h = 76, pupil = 30, lid = 0.25}, brow = {ang = -26, y = 32, len = 78}, mouth = {kind = "N", w = 90, h = 46}},
	cry       = {eye = {w = 66, h = 70, pupil = 30, lid = 0.3, tears = true}, brow = {ang = -30, y = 30, len = 82}, mouth = {kind = "N", w = 110, h = 62}},
	blank     = {eye = {w = 58, h = 62, pupil = 12, lid = 0.2},  brow = {ang = 0, y = 36, len = 64},  mouth = {kind = "L", w = 56, h = 8}},
	worried   = {eye = {w = 70, h = 82, pupil = 22, lid = 0},    brow = {ang = -24, y = 26, len = 76}, mouth = {kind = "N", w = 70, h = 30}},
	suspicious = {eye = {w = 64, h = 60, pupil = 30, lid = 0.5}, brow = {ang = 14, y = 34, len = 84, one = true}, mouth = {kind = "L", w = 80, h = 12}},
	creepy    = {eye = {w = 70, h = 70, pupil = 10, lid = 0},    brow = {ang = 14, y = 30, len = 84}, mouth = {kind = "D", w = 190, h = 100, teeth = true, gaps = 9}},
}

local function box(parent, name, x, y, w, h, color, rot, corner)
	local f = Instance.new("Frame"); f.Name = name; f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromOffset(200 + (x - 200) * M.FIT.sc, 100 + (y - 100) * M.FIT.sc + YOFF); f.Size = UDim2.fromOffset(w * M.FIT.sc, h * M.FIT.sc); f.BackgroundColor3 = color
	f.BorderSizePixel = 0; f.Rotation = rot or 0
	if corner then local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(corner, 0); c.Parent = f end
	f.Parent = parent
	return f
end

local function drawMouth(g, m, open)
	local MOUTH = {Mouth = true, Teeth = true, TeethGap = true, Cover = true}   -- Cover: faces saved before 2026-12-04
	for _, x in ipairs(g:GetChildren()) do if MOUTH[x.Name] then x:Destroy() end end   -- all of them: the server's copy and the client's can both be there
	local mh = m.h + (open or 0) * 50
	local cy = 158
	if m.kind == "O" then
		local o = box(g, "Mouth", 200, cy, m.w, mh, INK, 0, 0.5)
	elseif m.kind == "L" then
		box(g, "Mouth", 200, cy, m.w, math.max(10, m.h + (open or 0) * 40), INK, 0, 0.5)
	elseif m.kind == "G" then
		local o = box(g, "Mouth", 200, cy, m.w, mh, INK, 0, 0.25)
		box(g, "Teeth", 200, cy - 2, m.w - 14, mh - 20, TEETH, 0, 0.18)
		box(g, "TeethGap", 200, cy - 2, 5, mh - 20, INK, 0, nil)
	elseif m.kind == "D" or m.kind == "N" then
		-- half an ellipse inside a clipping frame: a skin-coloured cover never matched the lit head (a rectangle across the Guest's face, 2026-12-04)
		local up = m.kind == "D"
		local y0 = up and (cy - 12) or (cy + 12)   -- ellipse centre
		local half = box(g, "Mouth", 200, up and (y0 + mh / 2) or (y0 - mh / 2), m.w, mh, INK, 0, nil)
		half.BackgroundTransparency = 1; half.ClipsDescendants = true
		local e = Instance.new("Frame"); e.BorderSizePixel = 0; e.BackgroundColor3 = INK; e.Size = UDim2.fromScale(1, 2); e.Position = UDim2.fromScale(0, up and -1 or 0)
		local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0.5, 0); c.Parent = e; e.Parent = half
		if m.teeth then
			local ty = up and (y0 + mh * 0.16) or (y0 - mh * 0.16)
			box(g, "Teeth", 200, ty, m.w * 0.8, mh * 0.24, TEETH, 0, 0.3).ZIndex = 1
			for i = 1, (m.gaps or 0) do box(g, "TeethGap", 200 - m.w * 0.4 + i * m.w * 0.8 / (m.gaps + 1), ty, 4, mh * 0.24, INK, 0, nil).ZIndex = 2 end
		end
	end
	for _, x in ipairs(g:GetChildren()) do if x.Name == "Mouth" then x.ZIndex = 0 end end   -- mouth under its teeth (equal ZIndex siblings have no fixed order)
end

function M.apply(head, preset, open)
	local p = M.PRESETS[preset] or M.PRESETS.neutral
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
		local white
		if e.lid > 0 then   -- the eye is clipped from the top (a skin-coloured lid showed as a patch on the head, 2026-12-04)
			local clip = box(g, "Eye" .. i, cx, 92 + lh / 2, e.w + 14, e.h - lh + 7, WHITE, 0, nil)
			clip.BackgroundTransparency = 1; clip.ClipsDescendants = true
			white = Instance.new("Frame"); white.BorderSizePixel = 0; white.BackgroundColor3 = WHITE; white.AnchorPoint = Vector2.new(0.5, 1)
			white.Position = UDim2.new(0.5, 0, 1, -7 * M.FIT.sc); white.Size = UDim2.fromOffset(e.w * M.FIT.sc, e.h * M.FIT.sc); white.Parent = clip
			local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0.5, 0); c.Parent = white
		else
			white = box(g, "Eye" .. i, cx, 92, e.w, e.h, WHITE, 0, 0.5)
		end
		local stroke = Instance.new("UIStroke"); stroke.Thickness = 6; stroke.Color = INK; stroke.Parent = white
		if e.pupil > 0 then box(g, "Pupil" .. i, cx, 96 + (e.lid > 0 and e.h * e.lid * 0.15 or 0), e.pupil, e.pupil, INK, 0, 0.5) end
		if e.lid > 0 then box(g, "LidLine" .. i, cx, 92 - e.h / 2 + lh, e.w + 10, 7, INK, 0, 0.5) end
		if e.tears then box(g, "Tear" .. i, cx + sx * 8, 92 + e.h / 2 + 12, 14, 26, TEAR, 0, 0.5) end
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

-- talking flap: redraw only the mouth (cheap; called on the client when the mouth opens or closes)
function M.setOpen(head, open)
	local pl = head:FindFirstChild("BoldPlate"); local g = pl and pl:FindFirstChild("Bold")
	if not g then return end
	local p = M.PRESETS[g:GetAttribute("Preset")] or M.PRESETS.neutral
	drawMouth(g, p.mouth, open)
end

-- the kit's old face names -> bold presets
M.MAP = {neutral = "neutral", smile = "grin", laugh = "grin", glee = "grin", scared = "scared", shocked = "shocked", worried = "worried",
	uhoh = "worried", sad = "sad", cry = "cry", stare = "blank", suspicious = "suspicious", smirk = "sly", awkward = "worried",
	grimace = "angry", angry = "angry", sleepy = "blank", creepy = "creepy", hypno = "blank"}

return M
