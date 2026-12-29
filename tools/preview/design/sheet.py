"""Puts gallery cells on one labelled sheet.
Usage: python3 tools/preview/design/sheet.py <out.png> <title> <columns> <cell.png=Label> ...
"""

import sys
from PIL import Image, ImageDraw, ImageFont

out, title, cols = sys.argv[1], sys.argv[2], int(sys.argv[3])
cells = [a.split("=", 1) for a in sys.argv[4:]]
W, H, TOP, LABEL = 400, 400, 96 if title else 12, 56
rows = -(-len(cells) // cols)
sheet = Image.new("RGB", (cols * W + 24, TOP + rows * (H + LABEL) + 12), "#3FA7E8")
draw = ImageDraw.Draw(sheet)


def font(size):
    f = ImageFont.truetype("tools/mockups/fonts/Fredoka-VF.ttf", size)
    f.set_variation_by_axes([600, 100])
    return f


if title:
    draw.text((sheet.width / 2, TOP / 2 + 4), title, font=font(52), fill="white", anchor="mm", stroke_width=5, stroke_fill="#10203A")
for i, (path, label) in enumerate(cells):
    x, y = 12 + (i % cols) * W, TOP + (i // cols) * (H + LABEL)
    draw.rounded_rectangle((x + 6, y + 4, x + W - 6, y + H + LABEL - 8), 22, fill="#2C86C6")
    im = Image.open(path).convert("RGBA").resize((W - 24, W - 24), Image.LANCZOS)
    sheet.paste(im, (x + 12, y + 8), im)
    size = 32
    while font(size).getlength(label) > W - 40:
        size -= 1
    draw.text((x + W / 2, y + H + 14), label, font=font(size), fill="white", anchor="mm", stroke_width=4, stroke_fill="#10203A")
sheet.save(out)
