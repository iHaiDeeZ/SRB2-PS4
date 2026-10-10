# Builds sce_sys/icon0.png (512x512, the PS4 app icon): SRB2's Sonic head (srb2.png from the
# SRB2 source tree) on a sky gradient with the game's name. Drawn at 2x and scaled down.
# Needs Pillow (Windows python on this machine).
#   python scripts/make-icon.py <path to SRB2's srb2.png>
import sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

here = Path(__file__).resolve().parent.parent / "sce_sys"
S = 1024
icon = Image.new("RGB", (S, S))
draw = ImageDraw.Draw(icon)


def mix(a, b, t):
    return tuple(round(x + (y - x) * t) for x, y in zip(a, b))


# background: sky blue at the top, deep blue at the bottom
for y in range(S):
    draw.line((0, y, S, y), fill=mix((96, 170, 255), (16, 40, 140), y / S))

# a checkered ground strip behind the name (Green Hill style)
ground = 770
for x in range(0, S, 64):
    for row, y in enumerate(range(ground, S, 64)):
        c = (176, 104, 40) if (x // 64 + row) % 2 else (124, 64, 24)
        draw.rectangle((x, y, x + 63, y + 63), fill=c)
draw.rectangle((0, ground - 28, S, ground), fill=(60, 180, 60))

head = Image.open(sys.argv[1]).convert("RGBA").resize((620, 620), Image.LANCZOS)
icon.paste(head, ((S - 620) // 2 + 20, 90), head)

font = None
for name in ("arialbd.ttf", "Arial Bold.ttf", "DejaVuSans-Bold.ttf"):
    try:
        font = ImageFont.truetype(name, 150)
        break
    except OSError:
        pass
text = "SRB2"
w = draw.textlength(text, font=font)
x, y = (S - w) / 2, 800
for dx, dy in ((-6, 0), (6, 0), (0, -6), (0, 6), (-5, -5), (5, 5), (-5, 5), (5, -5)):
    draw.text((x + dx, y + dy), text, font=font, fill=(10, 20, 60))
draw.text((x, y), text, font=font, fill=(255, 214, 40))

here.mkdir(exist_ok=True)
icon.resize((512, 512), Image.LANCZOS).save(here / "icon0.png")
print(here / "icon0.png")
