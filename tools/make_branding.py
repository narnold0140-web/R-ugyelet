#!/usr/bin/env python3
"""Ikon (icon.png, 512x512) és betöltőkép (art/boot_splash.png, 1280x720) az „R2” címmel,
a játék palettájával: sötét ködzöld, krém betű, piros-fehér sorompócsík."""
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageEnhance

FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf"
CREAM, RED, WHITE, DARK = (226, 214, 186), (190, 34, 28), (236, 232, 220), (14, 18, 16)


def barrier(d, x0, y, x1, h):
    seg = (x1 - x0) / 8
    for i in range(8):
        d.rectangle([x0 + i * seg, y, x0 + (i + 1) * seg, y + h], fill=RED if i % 2 == 0 else WHITE)


def text_center(d, cx, cy, txt, font, fill):
    l, t, r, b = d.textbbox((0, 0), txt, font=font)
    d.text((cx - (r - l) / 2 - l, cy - (b - t) / 2 - t), txt, font=font, fill=fill)


# --- Ikon: a ködös táj sötétítve, rajta R2 és a sorompó ---
bg = Image.open("art/env/outside.jpg").convert("RGB")
side = min(bg.size)
icon = bg.crop(((bg.width - side) // 2, 0, (bg.width + side) // 2, side)).resize((512, 512), Image.LANCZOS)
icon = ImageEnhance.Brightness(icon).enhance(0.35).filter(ImageFilter.GaussianBlur(2))
d = ImageDraw.Draw(icon)
text_center(d, 256, 220, "R2", ImageFont.truetype(FONT, 250), CREAM)
barrier(d, 70, 382, 442, 34)
icon.save("icon.png")

# --- Betöltőkép ---
sp = ImageEnhance.Brightness(bg.resize((1280, 720), Image.LANCZOS)).enhance(0.3)
d = ImageDraw.Draw(sp)
text_center(d, 640, 300, "R2", ImageFont.truetype(FONT, 230), CREAM)
barrier(d, 440, 440, 840, 22)
text_center(d, 640, 520, "Hét éjszaka a 2-es átkelőn", ImageFont.truetype(FONT, 40), (170, 166, 150))
sp.save("art/boot_splash.png")
print("ok")
