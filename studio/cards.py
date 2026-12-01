"""Draw a word card (1920x1080): off-white paper, handwritten Patrick Hand text, *word* in orange, optional doodle icon.

usage (test): studio/venv/bin/python cards.py "REWIND *14,000* YEARS" [icon.jpg] out.png
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).parent
W, H = 1920, 1080
PAPER, INK, ACCENT = (250, 247, 240), (43, 43, 43), (232, 118, 43)
FONT = ImageFont.truetype(str(HERE / "fonts/PatrickHand-Regular.ttf"), 170)


def words(text):
    """'THE *OFFICIAL* STORY' -> [('THE', INK), ('OFFICIAL', ACCENT), ('STORY', INK)]"""
    return [(w.replace("*", ""), ACCENT if "*" in w else INK) for w in text.split()]  # '*PET*?' -> ('PET?', orange)


def lines(ws, draw, max_w=1600):
    out, cur = [], []
    for w in ws:
        if cur and draw.textlength(" ".join(x for x, _ in cur + [w]), font=FONT) > max_w:
            out.append(cur)
            cur = []
        cur.append(w)
    return out + [cur]


def icon_rgba(path, height=330):
    """Doodle icon on white -> transparent background, so it sits on the paper colour."""
    im = Image.open(path).convert("RGBA")
    px = [(r, g, b, 0 if min(r, g, b) > 235 else a) for r, g, b, a in im.getdata()]
    im.putdata(px)
    im = im.crop(im.getbbox() or (0, 0, *im.size))
    return im.resize((max(1, int(im.width * height / im.height)), height))


def make_card(text, icon, out):
    img = Image.new("RGB", (W, H), PAPER)
    draw = ImageDraw.Draw(img)
    rows = lines(words(text), draw)
    line_h = 190
    block = len(rows) * line_h + (380 if icon else 0)
    y = (H - block) // 2
    if icon:
        ic = icon_rgba(icon)
        img.paste(ic, ((W - ic.width) // 2, y), ic)
        y += 380
    space = draw.textlength(" ", font=FONT)
    for row in rows:
        x = (W - draw.textlength(" ".join(w for w, _ in row), font=FONT)) / 2
        for w, colour in row:
            draw.text((x, y), w, font=FONT, fill=colour)
            x += draw.textlength(w, font=FONT) + space
        y += line_h
    img.save(out)


if __name__ == "__main__":
    make_card(sys.argv[1], sys.argv[2] if len(sys.argv) > 3 else None, sys.argv[-1])
