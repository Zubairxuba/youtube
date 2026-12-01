"""Make thumbnails: a cast scene (same characters as the video) + 2-3 big words, white with black outline, *word* in orange.

usage: studio/venv/bin/python make_thumb.py <video_dir>
thumb.txt: one thumbnail per line  'A || {CAVEMAN} hugging {PUP}, close-up, bright sky-blue background || FIRST *PET*?'
writes: <video_dir>/thumbnail_A.jpg (1280x720) ...
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

from cards import words
from gen_images import image_path, make

FONT = ImageFont.truetype("/System/Library/Fonts/Supplemental/Impact.ttf", 170)
WHITE, ORANGE, BLACK = (255, 255, 255), (255, 140, 40), (0, 0, 0)


def main(d):
    (d / "images").mkdir(exist_ok=True)
    for n, line in enumerate(l for l in (d / "thumb.txt").read_text().splitlines() if l.strip()):
        name, scene, text = (p.strip() for p in line.split("||"))
        pic = image_path(d, scene)
        if not pic.exists():
            print(make(d, 900 + n, scene, pic))
        img = Image.open(pic).convert("RGB").resize((1280, 731)).crop((0, 5, 1280, 725))
        draw = ImageDraw.Draw(img)
        ws = [(w, ORANGE if c != (43, 43, 43) else WHITE) for w, c in words(text)]
        space = draw.textlength(" ", font=FONT)
        width = sum(draw.textlength(w, font=FONT) for w, _ in ws) + space * (len(ws) - 1)
        x = 1280 - 50 - width  # text on the right; scenes keep characters left/centre
        x = max(40, x)  # shortcut: long text just runs off the right edge; the format allows only 2-3 words
        for w, colour in ws:
            draw.text((x, 40), w, font=FONT, fill=colour, stroke_width=12, stroke_fill=BLACK)
            x += draw.textlength(w, font=FONT) + space
        img.save(d / f"thumbnail_{name}.jpg", quality=92)
        print(d / f"thumbnail_{name}.jpg")


if __name__ == "__main__":
    main(Path(sys.argv[1]).resolve())
