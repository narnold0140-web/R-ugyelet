#!/usr/bin/env python3
"""A kiválasztott fülke-képből 1280x720-as belső teret készít (a papírkeretet
levágja, teljes képernyőre méretez), és az ablaktáblák helyét átlátszóvá vágja
a megadott ablak-téglalapon belül. A befoglaló téglalapot a data/environment.json-ba írja.
Használat: make_interior.py <forrás> <x0> <y0> <x1> <y1> <küszöb> [nyílás: ox0 oy0 ox1 oy1]
A nyílás téglalapja keretestül átlátszó lesz: oda kerül a csúszó üvegtábla."""
import json, sys
import numpy as np
from PIL import Image, ImageFilter

src = Image.open(sys.argv[1]).convert("RGB")
W, H = 1280, 720
if src.size != (W, H):  # nyers generált kép: papírkeret le, teljes képernyőre
    bx, by = int(src.width * 0.025), int(src.height * 0.03)
    src = src.crop((bx, by, src.width - bx, src.height - by))
canvas = src.resize((W, H), Image.LANCZOS)
x0, y0, x1, y1 = map(int, sys.argv[2:6])
thr = float(sys.argv[6]) if len(sys.argv) > 6 else 0.4

a = np.asarray(canvas).astype(np.float32) / 255.0
lum = a @ np.array([0.299, 0.587, 0.114])
sat = a.max(axis=2) - a.min(axis=2)
mask = (lum > thr) & (sat < 0.4)
roi = np.zeros_like(mask)
roi[y0:y1, x0:x1] = True
mask &= roi
opening = None
if len(sys.argv) > 10:
    ox0, oy0, ox1, oy1 = map(int, sys.argv[7:11])
    mask[oy0:oy1, ox0:ox1] = True
    opening = [ox0, oy0, ox1 - ox0, oy1 - oy0]
m = Image.fromarray((mask * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.MinFilter(3))
m = m.filter(ImageFilter.GaussianBlur(1.0))
alpha = 255 - np.asarray(m)
rgba = np.dstack([np.asarray(canvas), alpha]).astype(np.uint8)
Image.fromarray(rgba, "RGBA").save("art/env/interior.png")
ys, xs = np.where(np.asarray(m) > 128)
cfg = json.load(open("data/environment.json"))
cfg["window"] = [int(xs.min()), int(ys.min()), int(xs.max() - xs.min()), int(ys.max() - ys.min())]
if opening:
    cfg["opening"] = opening
json.dump(cfg, open("data/environment.json", "w"), ensure_ascii=False, indent=2)
print("ablak:", cfg["window"])
