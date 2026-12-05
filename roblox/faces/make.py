"""Mouth atlases for BoldFace (user picked curved drawn mouths, 2026-12-05).
One PNG per shape, 2x2 cells = talk steps 0, 1/3, 2/3, 1. A cell is 200x125 face units; every mouth hangs from y = TOP.
Run: studio/venv/bin/python roblox/faces/make.py   (writes mouth_*.png and preview.jpg next to this file)"""
import pathlib
from PIL import Image, ImageDraw, ImageFilter, ImageChops

HERE = pathlib.Path(__file__).parent
CW, CH, TOP, U = 512, 320, 10, 2.56 * 4          # cell pixels, mouth top (units), supersampled pixels per unit
INK, IN, TONGUE, TEETH = (38, 20, 16), (92, 26, 30), (214, 92, 98), (250, 247, 238)
EDGE = 6                                         # outline, units


def P(x, y):                                     # x from the centre line, y from the mouth top
    return ((100 + x) * U, (TOP + y) * U)


def bez(a, b, c, n=48):
    return [P(*((1 - t) ** 2 * a[i] + 2 * (1 - t) * t * b[i] + t * t * c[i] for i in (0, 1))) for t in (k / n for k in range(n + 1))]


def blank():
    return Image.new("L", (CW * 4, CH * 4), 0)


def stroke(im, pts, w):
    d = ImageDraw.Draw(im); w *= U
    d.line(pts, fill=INK, width=int(w), joint="curve")
    for x, y in (pts[0], pts[-1]):
        d.ellipse((x - w / 2, y - w / 2, x + w / 2, y + w / 2), fill=INK)


def cavity(im, outline, top_teeth=0, bottom_teeth=0, tongue=True):
    """An open mouth: ink rim, dark inside, tongue and teeth clipped to the opening."""
    m = blank(); ImageDraw.Draw(m).polygon(outline, fill=255)
    ys = [p[1] for p in outline]; y0, y1 = min(ys), max(ys)
    g = Image.new("RGBA", im.size, IN + (255,)); d = ImageDraw.Draw(g)
    if tongue:
        cx = 100 * U; d.ellipse((cx - 30 * U, y1 - 22 * U, cx + 30 * U, y1 + 22 * U), fill=TONGUE)
    if top_teeth:
        d.rectangle((0, 0, CW * 4, y0 + top_teeth * U), fill=TEETH)
    if bottom_teeth:
        d.rectangle((0, y1 - bottom_teeth * U, CW * 4, CH * 4), fill=TEETH)
    rim = m.resize((CW, CH)).filter(ImageFilter.MaxFilter(int(EDGE * 2.56) * 2 + 1)).resize(m.size, Image.BICUBIC)
    im.paste(Image.new("RGBA", im.size, INK + (255,)), (0, 0), rim)
    im.paste(g, (0, 0), m)
    return m


def O(im, k):
    w, h = 31 + 4 * k, 58 + 26 * k
    pts = bez((-w, h * .62), (-w * .8, 0), (0, 0)) + bez((0, 0), (w * .8, 0), (w, h * .62)) + bez((w, h * .62), (w * .9, h), (0, h)) + bez((0, h), (-w * .9, h), (-w, h * .62))
    cavity(im, pts, top_teeth=11)


def D(im, k):
    h = 56 + 30 * k
    cavity(im, bez((-78, 0), (0, 24), (78, 0)) + bez((78, 0), (62, h), (0, h)) + bez((0, h), (-62, h), (-78, 0)), top_teeth=26)


def N(im, k):
    if k == 0:                                   # closed: a plain frown line
        stroke(im, bez((-42, 36), (0, 6), (42, 36)), 11); return
    h = 40 + 30 * k
    cavity(im, bez((-52, h * .8), (-44, 0), (0, 0)) + bez((0, 0), (44, 0), (52, h * .8)) + bez((52, h * .8), (0, h * .8 + h * .35 * k), (-52, h * .8)), top_teeth=8)


def G(im, k):                                    # clenched teeth: two rows, the gap opens with the voice
    h = 44 + 26 * k
    pts = bez((-64, 6), (0, -8), (64, 6)) + bez((64, 6), (72, h), (46, h)) + bez((46, h), (0, h - 12), (-46, h)) + bez((-46, h), (-72, h), (-64, 6))
    mid = 20 if k == 0 else 15
    m = cavity(im, pts, top_teeth=mid, bottom_teeth=mid, tongue=False)
    if k == 0:                                   # shut: one bite line, no vertical gaps
        line = blank(); ImageDraw.Draw(line).line(bez((-70, h * .5), (0, h * .36), (70, h * .5)), fill=255, width=int(5 * U), joint="curve")
        big = blank(); ImageDraw.Draw(big).polygon(pts, fill=255)
        im.paste(Image.new("RGBA", im.size, TEETH + (255,)), (0, 0), m)
        im.paste(Image.new("RGBA", im.size, INK + (255,)), (0, 0), ImageChops.multiply(line, big))


def L(im, k):                                    # closed line; talking opens it into a small round mouth
    if k == 0:
        stroke(im, bez((-34, 20), (0, 16), (34, 20)), 10)
    else:
        w, h = 30, 14 + 40 * k
        cavity(im, bez((-w, 14), (0, 4), (w, 14)) + bez((w, 14), (w * .7, 14 + h), (0, 14 + h)) + bez((0, 14 + h), (-w * .7, 14 + h), (-w, 14)), tongue=k > .5)


def S(im, k):                                    # determined: closed, one corner up
    if k == 0:
        stroke(im, bez((-44, 26), (6, 40), (48, 8)), 11)
    else:
        h = 18 + 34 * k
        cavity(im, bez((-42, 22), (4, 26), (46, 6)) + bez((46, 6), (30, 18 + h), (-2, 18 + h)) + bez((-2, 18 + h), (-30, 18 + h), (-42, 22)), top_teeth=10, tongue=k > .5)


def X(im, k):                                    # the Guest: too many teeth, pointed, top and bottom
    h = 70 + 20 * k
    pts = bez((-88, 0), (0, 30), (88, 0)) + bez((88, 0), (68, h), (0, h)) + bez((0, h), (-68, h), (-88, 0))
    m = blank(); ImageDraw.Draw(m).polygon(pts, fill=255)
    rim = m.resize((CW, CH)).filter(ImageFilter.MaxFilter(31)).resize(m.size, Image.BICUBIC)
    im.paste(Image.new("RGBA", im.size, INK + (255,)), (0, 0), rim)
    g = Image.new("RGBA", im.size, IN + (255,)); d = ImageDraw.Draw(g)
    def upper(x):                                # y of the top lip and of the bottom lip at x
        t = (x + 88) / 176; return 60 * t * (1 - t)
    def lower(x):
        return h * (1 - (abs(x) / 88) ** 2.2)
    n = 11; step = 160 / n
    for i in range(n):
        a = -80 + i * step; b = a + step; c = (a + b) / 2
        d.polygon([P(a, upper(a) - 12), P(b, upper(b) - 12), P(b - 1, upper(b) + 5), P(c, upper(c) + 23), P(a + 1, upper(a) + 5)], fill=TEETH)
        d.polygon([P(a, h + 12), P(b, h + 12), P(b - 1, lower(b) - 3), P(c, lower(c) - 18), P(a + 1, lower(a) - 3)], fill=TEETH)
    im.paste(g, (0, 0), m)


SHAPES = dict(O=O, D=D, N=N, G=G, L=L, S=S, X=X)

if __name__ == "__main__":
    sheet = Image.new("RGB", (CW * 4, CH * len(SHAPES)), (178, 122, 84))
    for row, (name, draw) in enumerate(SHAPES.items()):
        atlas = Image.new("RGBA", (CW * 2, CH * 2), INK + (0,))
        for i in range(4):
            cell = Image.new("RGBA", (CW * 4, CH * 4), INK + (0,))
            draw(cell, i / 3)
            cell = cell.resize((CW, CH), Image.LANCZOS)
            box = cell.getbbox()
            assert box and box[0] > 0 and box[1] > 0 and box[2] < CW and box[3] < CH, f"{name} step {i} touches its cell edge {box}"
            atlas.paste(cell, ((i % 2) * CW, (i // 2) * CH))
            sheet.paste(cell, (i * CW, row * CH), cell)
        atlas.save(HERE / f"mouth_{name}.png")
    sheet.resize((sheet.width // 2, sheet.height // 2), Image.LANCZOS).save(HERE / "preview.jpg", quality=90)
    print("ok", ", ".join(SHAPES))
