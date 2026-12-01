"""Candle Animations avatar + banner: studio/venv/bin/python compose.py  (needs mascot_avatar.png / mascot_banner.png)"""
import math, random
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

HERE = Path(__file__).resolve().parent
BLACK = "/System/Library/Fonts/Supplemental/Arial Black.ttf"
INK = (14, 12, 18, 255)


def gradient(w, h, inner=(36, 128, 138), outer=(8, 34, 46)):
    im = Image.new("RGB", (w, h))
    px = im.load()
    cx, cy, r = w / 2, h / 2, math.hypot(w / 2, h / 2)
    for y in range(h):
        for x in range(0, w):
            t = min(1, math.hypot(x - cx, y - cy) / r) ** 1.3
            px[x, y] = tuple(int(a + (b - a) * t) for a, b in zip(inner, outer))
    return im.convert("RGBA")


def sparkle(d, x, y, r, col=(255, 190, 60, 255)):
    pts = []
    for k in range(8):
        a = k * math.pi / 4
        rr = r if k % 2 == 0 else r * 0.28
        pts.append((x + rr * math.cos(a), y + rr * math.sin(a)))
    d.polygon(pts, fill=col)


def bat(d, x, y, s):
    pts = [(-1, 0), (-0.7, -0.35), (-0.45, -0.1), (-0.2, -0.3), (0, -0.15), (0.2, -0.3), (0.45, -0.1), (0.7, -0.35), (1, 0),
           (0.7, -0.05), (0.5, 0.15), (0.3, 0.05), (0.12, 0.25), (0, 0.15), (-0.12, 0.25), (-0.3, 0.05), (-0.5, 0.15), (-0.7, -0.05)]
    d.polygon([(x + px * s, y + py * s) for px, py in pts], fill=(10, 10, 14, 255))
    d.ellipse((x - 0.12 * s, y - 0.32 * s, x + 0.12 * s, y - 0.05 * s), fill=(10, 10, 14, 255))


def ghost(d, x, y, s):
    body = [(x - s, y)]
    d.pieslice((x - s, y - s * 1.1, x + s, y + s * 0.9), 180, 360, fill=(240, 244, 250, 255), outline=INK, width=max(3, int(s * 0.09)))
    d.rectangle((x - s, y - s * 0.1, x + s, y + s * 0.9), fill=(240, 244, 250, 255))
    for k in range(4):  # wavy hem
        cx = x - s + s * 0.25 + k * s * 0.5
        d.ellipse((cx - s * 0.25, y + s * 0.7, cx + s * 0.25, y + s * 1.1), fill=(240, 244, 250, 255))
    w = max(3, int(s * 0.09))
    d.line((x - s, y - s * 0.1, x - s, y + s * 0.9), fill=INK, width=w)
    d.line((x + s, y - s * 0.1, x + s, y + s * 0.9), fill=INK, width=w)
    for ex in (-0.35, 0.35):
        d.ellipse((x + ex * s - s * 0.13, y - s * 0.35, x + ex * s + s * 0.13, y), fill=INK)
    d.ellipse((x - s * 0.12, y + s * 0.1, x + s * 0.12, y + s * 0.38), fill=INK)
    del body


def small_candle(d, x, y, s):
    d.rounded_rectangle((x - s * 0.3, y - s, x + s * 0.3, y), radius=s * 0.08, fill=(255, 238, 210, 255), outline=INK, width=max(3, int(s * 0.08)))
    d.line((x, y - s, x, y - s * 1.15), fill=INK, width=max(2, int(s * 0.06)))
    d.ellipse((x - s * 0.16, y - s * 1.55, x + s * 0.16, y - s * 1.1), fill=(255, 140, 20, 255), outline=INK, width=max(2, int(s * 0.05)))
    d.ellipse((x - s * 0.07, y - s * 1.35, x + s * 0.07, y - s * 1.15), fill=(255, 225, 90, 255))


def web(d, cx, cy, r, quadrant, col=(220, 235, 240, 150)):
    a0 = {"tl": 0, "tr": 90, "br": 180, "bl": 270}[quadrant]
    angles = [math.radians(a0 + k * 15) for k in range(7)]
    for a in angles:
        d.line((cx, cy, cx + r * math.cos(a), cy + r * math.sin(a)), fill=col, width=3)
    for ring in range(1, 6):
        rr = r * ring / 5.5
        pts = [(cx + rr * math.cos(a), cy + rr * math.sin(a)) for a in angles]
        for p, q in zip(pts, pts[1:]):
            mx, my = (p[0] + q[0]) / 2, (p[1] + q[1]) / 2
            sag = 0.12 * rr * 0.3
            d.line((p, (mx + (cx - mx) * 0.06, my + (cy - my) * 0.06), q), fill=col, width=2)
            del sag


def glow(layer, radius=22):
    return layer.filter(ImageFilter.GaussianBlur(radius))


def mascot(path, height):
    m = Image.open(path).convert("RGBA")
    m = m.crop(m.getbbox())
    return m.resize((int(m.width * height / m.height), height), Image.LANCZOS)


# ---------------- avatar 1024x1024 (YouTube shows it as a circle) ----------------
rnd = random.Random(3)
av = gradient(1024, 1024)
d = ImageDraw.Draw(av)
web(d, 1024, 0, 380, "tr")  # top-right corner web
web(d, 0, 0, 300, "tl")
for x, y, s in ((170, 300, 70), (860, 640, 55), (230, 780, 40)):
    bat(d, x, y, s)
ghost(d, 175, 560, 75)
small_candle(d, 215, 880, 80)
for _ in range(9):
    sparkle(d, rnd.randint(80, 950), rnd.randint(80, 950), rnd.randint(12, 24))
m = mascot(HERE / "mascot_avatar.png", 900)
halo = Image.new("RGBA", av.size, (0, 0, 0, 0))
ImageDraw.Draw(halo).ellipse((330, 40, 700, 420), fill=(255, 150, 40, 140))  # warm glow behind the flame/head
av = Image.alpha_composite(av, glow(halo, 60))
av.alpha_composite(m, ((1024 - m.width) // 2 + 20, 1024 - m.height + 40))
av.convert("RGB").save(HERE / "avatar.png")

# ---------------- banner 2560x1440 (safe area: centre 1546x423, y 508..931) ----------------
W, H = 2560, 1440
bn = gradient(W, H)
d = ImageDraw.Draw(bn)
web(d, 0, 508, 420, "tl")
web(d, W, 508, 420, "tr")
rnd = random.Random(7)
for x, y, s in ((300, 650, 70), (2250, 610, 60), (900, 560, 40), (1700, 880, 45), (2420, 860, 55), (140, 880, 50)):
    bat(d, x, y, s)
for x, y, s in ((560, 760, 70), (2080, 800, 65)):
    ghost(d, x, y, s)
for x, y, s in ((420, 930, 90), (2330, 930, 80), (1180, 925, 50)):
    small_candle(d, x, y, s)
for _ in range(22):
    sparkle(d, rnd.randint(60, W - 60), rnd.randint(470, 970), rnd.randint(12, 26))
# SUBSCRIBE: chunky 3D letters (dark extrusion + ink outline + warm gradient face)
font = ImageFont.truetype(BLACK, 190)
text = "SUBSCRIBE"
tw = d.textlength(text, font=font)
tx, ty = 820 - tw / 2 + 300, 600
for k in range(14, 0, -1):  # extrusion
    d.text((tx + k * 0.8, ty + k), text, font=font, fill=(120, 45, 10, 255), stroke_width=12, stroke_fill=INK)
face = Image.new("RGBA", bn.size, (0, 0, 0, 0))
fd = ImageDraw.Draw(face)
fd.text((tx, ty), text, font=font, fill=(255, 255, 255, 255), stroke_width=12, stroke_fill=INK)
grad = Image.new("RGBA", bn.size)
gp = ImageDraw.Draw(grad)
for y in range(ty, ty + 240):
    t = (y - ty) / 240
    gp.line((0, y, W, y), fill=(255, int(230 - 120 * t), int(80 - 70 * t), 255))
mask = Image.new("L", bn.size, 0)
ImageDraw.Draw(mask).text((tx, ty), text, font=font, fill=255)
ink = Image.new("RGBA", bn.size, (0, 0, 0, 0))
ImageDraw.Draw(ink).text((tx, ty), text, font=font, fill=(0, 0, 0, 0), stroke_width=12, stroke_fill=INK)
bn.alpha_composite(ink)
bn.paste(grad, (0, 0), mask)
m = mascot(HERE / "mascot_banner.png", 405)  # fits the 423 px strip every device shows
bn.alpha_composite(m, (int(tx + tw + 70), 928 - m.height))
bn.convert("RGB").save(HERE / "banner.png")
print("composed avatar.png + banner.png")
