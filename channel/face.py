"""Draw the mascot face decal: studio/venv/bin/python face.py"""
from pathlib import Path
from PIL import Image, ImageDraw
OUT = Path(__file__).resolve().parent


def face_png():
    """Big goofy face: huge shiny eyes, raised brows, wide open grin with teeth and tongue."""
    im = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    for x in (170, 342):
        d.ellipse((x - 62, 120, x + 62, 270), fill=(255, 255, 255, 255), outline=(20, 15, 15, 255), width=10)
        d.ellipse((x - 30, 160, x + 26, 236), fill=(25, 20, 20, 255))
        d.ellipse((x - 16, 168, x + 4, 190), fill=(255, 255, 255, 255))
        d.line((x - 60, 92, x + 50, 70 if x < 256 else 100), fill=(30, 20, 15, 255), width=14)
    d.chord((130, 260, 382, 470), 0, 180, fill=(120, 25, 30, 255), outline=(20, 15, 15, 255), width=10)
    d.rectangle((175, 362, 337, 392), fill=(255, 255, 255, 255))  # teeth
    d.ellipse((215, 400, 300, 462), fill=(240, 110, 120, 255))  # tongue
    p = OUT / "face_mascot.png"
    im.save(p)
    return p



face_png()
