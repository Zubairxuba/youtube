"""Loophole avatar + banner (2026-11-29): studio/venv/bin/python channel/compose_loophole.py <sam_smirk.png> <card_left.png> <card_right.png>
Frames are full 1440x2560 stills from a delivered video. Old Candle art is kept as avatar_candle.png / banner_candle.png."""
import math, sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageEnhance, ImageFilter, ImageFont

HERE = Path(__file__).resolve().parent
BLACK = "/System/Library/Fonts/Supplemental/Arial Black.ttf"
BOLD = "/System/Library/Fonts/Supplemental/Arial Bold.ttf"
INK = (14, 10, 24, 255)
GOLD_TOP, GOLD_BOT = (255, 226, 110), (230, 140, 20)
smirk, left, right = (Image.open(p).convert("RGB") for p in sys.argv[1:4])
AX, AY, AS = (float(v) for v in (sys.argv[4:7] if len(sys.argv) > 6 else (0.25, 0.47, 0.78)))


def gradient(w, h, inner=(62, 40, 110), outer=(12, 8, 28)):
    im = Image.new("RGB", (w, h))
    px = im.load()
    cx, cy, r = w / 2, h / 2, math.hypot(w / 2, h / 2)
    for y in range(h):
        for x in range(w):
            t = min(1, math.hypot(x - cx, y - cy) / r) ** 1.2
            px[x, y] = tuple(int(a + (b - a) * t) for a, b in zip(inner, outer))
    return im.convert("RGBA")


def gold_fill(size, box):
    """vertical gold gradient covering box (x0, y0, x1, y1)"""
    g = Image.new("RGBA", size, (0, 0, 0, 0))
    d = ImageDraw.Draw(g)
    for y in range(box[1], box[3] + 1):
        t = (y - box[1]) / max(1, box[3] - box[1])
        d.line((box[0], y, box[2], y), fill=tuple(int(a + (b - a) * t) for a, b in zip(GOLD_TOP, GOLD_BOT)) + (255,))
    return g


def key_mask(size, x, y, s, angle=0):
    """a simple old-style key: ring bow + shaft + two teeth, in a mask; (x, y) = bow centre, s = bow radius"""
    m = Image.new("L", (int(s * 6), int(s * 3)), 0)
    d = ImageDraw.Draw(m)
    cx, cy = s * 1.1, s * 1.5
    d.ellipse((cx - s, cy - s, cx + s, cy + s), fill=255)
    d.ellipse((cx - s * 0.45, cy - s * 0.45, cx + s * 0.45, cy + s * 0.45), fill=0)
    d.rectangle((cx + s * 0.9, cy - s * 0.22, cx + s * 4.6, cy + s * 0.22), fill=255)
    for tx in (s * 3.6, s * 4.25):
        d.rectangle((cx + tx, cy + s * 0.1, cx + tx + s * 0.38, cy + s * 0.95), fill=255)
    m = m.rotate(angle, resample=Image.BICUBIC, expand=True)
    full = Image.new("L", size, 0)
    full.paste(m, (int(x - m.width / 2), int(y - m.height / 2)))
    return full


def paint(base, mask, outline=10, shadow=True):
    """gold object from a mask: dark outline + drop shadow + gold gradient face"""
    if shadow:
        sh = Image.new("RGBA", base.size, (0, 0, 0, 0))
        sh.putalpha(mask.filter(ImageFilter.MaxFilter(outline * 2 + 1)).filter(ImageFilter.GaussianBlur(14)).point(lambda v: v * 0.6))
        base.alpha_composite(sh, (8, 14))
    ink = Image.new("RGBA", base.size, INK)
    ink.putalpha(mask.filter(ImageFilter.MaxFilter(outline * 2 + 1)))
    base.alpha_composite(ink)
    bb = mask.getbbox()
    g = gold_fill(base.size, bb)
    g.putalpha(mask)
    base.alpha_composite(g)


def glow(base, mask, col=(255, 190, 70), radius=40, strength=0.55):
    gl = Image.new("RGBA", base.size, col + (0,))
    gl.putalpha(mask.filter(ImageFilter.GaussianBlur(radius)).point(lambda v: int(v * strength)))
    base.alpha_composite(gl)


# ---------------- avatar 1024x1024 (shown as a circle) ----------------
W0, H0 = smirk.size
side = int(W0 * AS)                          # head + shoulders
cx, cy = int(W0 * AX), int(H0 * AY)
x0 = max(0, min(W0 - side, cx - side // 2))
y0 = max(0, min(H0 - side, cy - side // 2))
av = smirk.crop((x0, y0, x0 + side, y0 + side)).resize((1024, 1024), Image.LANCZOS)
av = ImageEnhance.Color(av).enhance(1.15)
av = ImageEnhance.Contrast(av).enhance(1.06).convert("RGBA")
vig = Image.new("L", (1024, 1024), 0)
ImageDraw.Draw(vig).ellipse((-140, -140, 1164, 1164), fill=255)
dark = Image.new("RGBA", (1024, 1024), (12, 8, 28, 255))
dark.putalpha(Image.eval(vig.filter(ImageFilter.GaussianBlur(120)), lambda v: int((255 - v) * 0.75)))
av.alpha_composite(dark)
ring = Image.new("L", (1024, 1024), 0)                       # gold ring just inside the circle crop
ImageDraw.Draw(ring).ellipse((18, 18, 1006, 1006), outline=255, width=34)
paint(av, ring, outline=4, shadow=False)
av.convert("RGB").save(HERE / "avatar.png")

# ---------------- banner 2560x1440 (safe area every device shows: centre 1546x423, y 508..931) ----------------
W, H = 2560, 1440
bn = gradient(W, H)
d = ImageDraw.Draw(bn)
for x, y, s, a in ((240, 300, 60, -25), (2330, 260, 55, 30), (380, 1160, 45, 15), (2200, 1180, 50, -20)):   # faint keys, desktop-only area
    km = key_mask(bn.size, x, y, s, a).point(lambda v: v * 0.18)
    tint = Image.new("RGBA", bn.size, (255, 205, 90, 255)); tint.putalpha(km); bn.alpha_composite(tint)


def card(img, h):
    w = int(h * 9 / 16)
    c = img.resize((w, h), Image.LANCZOS).convert("RGBA")
    m = Image.new("L", (w, h), 0)
    ImageDraw.Draw(m).rounded_rectangle((0, 0, w - 1, h - 1), radius=28, fill=255)
    c.putalpha(m)
    return c, m


CH = 410
for img, x, ang in ((left, 640, 5), (right, 1920, -5)):
    c, m = card(img, CH)
    frame = Image.new("RGBA", (c.width + 20, c.height + 20), (0, 0, 0, 0))
    ImageDraw.Draw(frame).rounded_rectangle((0, 0, frame.width - 1, frame.height - 1), radius=36, fill=(255, 205, 80, 255))
    frame.alpha_composite(c, (10, 10))
    frame = frame.rotate(ang, resample=Image.BICUBIC, expand=True)
    sh = Image.new("RGBA", frame.size, (0, 0, 0, 0)); sh.putalpha(frame.getchannel("A").filter(ImageFilter.GaussianBlur(16)).point(lambda v: v * 0.55))
    bn.alpha_composite(sh, (x - frame.width // 2 + 10, 720 - frame.height // 2 + 16))
    bn.alpha_composite(frame, (x - frame.width // 2, 720 - frame.height // 2))

font = ImageFont.truetype(BLACK, 160)
text = "LOOPHOLE"
tw = d.textlength(text, font=font)
tx, ty = int(W / 2 - tw / 2), 580
tmask = Image.new("L", bn.size, 0)
ImageDraw.Draw(tmask).text((tx, ty), text, font=font, fill=255)
glow(bn, tmask, radius=60, strength=0.45)
ext = Image.new("RGBA", bn.size, (0, 0, 0, 0))                  # 3D extrusion
ed = ImageDraw.Draw(ext)
for k in range(14, 0, -1):
    ed.text((tx + k * 0.6, ty + k), text, font=font, fill=(110, 50, 8, 255), stroke_width=12, stroke_fill=INK)
bn.alpha_composite(ext)
paint(bn, tmask, outline=12, shadow=False)

sub = ImageFont.truetype(BLACK, 44)
line = "ONE STRANGE RULE.  ONE WAY OUT."
sw = d.textlength(line, font=sub)
d = ImageDraw.Draw(bn)
d.text((W / 2 - sw / 2, 800), line, font=sub, fill=(255, 255, 255, 255), stroke_width=8, stroke_fill=INK)
bn.convert("RGB").save(HERE / "banner.png")
print("composed avatar.png + banner.png")
