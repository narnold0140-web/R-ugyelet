#!/usr/bin/env python3
"""Karakterportré hátterének kivágása tömör, lyukmentes maszkkal.
Használat: cutout.py <forrás_mappa> <cél_mappa>
- u2net_human_seg (emberalakra tanított) + általános u2net maszk uniója
- zárás + lyukkitöltés: a test belseje sosem lesz átlátszó"""
import sys, glob, os
import numpy as np
from PIL import Image, ImageFilter, ImageDraw
from rembg import remove, new_session

src, dst = sys.argv[1], sys.argv[2]
human, general = new_session("u2net_human_seg"), new_session("u2net")
for f in sorted(glob.glob(os.path.join(src, "*.jpg"))):
    im = Image.open(f).convert("RGB")
    m1 = np.asarray(remove(im, session=human, only_mask=True), dtype=np.float32) / 255
    m2 = np.asarray(remove(im, session=general, only_mask=True), dtype=np.float32) / 255
    m = (np.maximum(m1, m2) > 0.35).astype(np.uint8) * 255
    mi = Image.fromarray(m).filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.MinFilter(9))  # zárás
    # lyukkitöltés: a szélekről elárasztott háttéren kívül minden a figura része
    flood = mi.copy()
    w, h = flood.size
    for seed in [(0, 0), (w - 1, 0), (0, h // 2), (w - 1, h // 2)]:
        if flood.getpixel(seed) == 0:
            ImageDraw.floodfill(flood, seed, 128)
    solid = np.where(np.asarray(flood) == 128, 0, 255).astype(np.uint8)
    # a figurák közé zárt VILÁGOS háttér (pl. hó a gyerekek között) nem lyuk
    lum = np.asarray(im.convert("L"), dtype=np.float32) / 255
    solid[(np.asarray(mi) == 0) & (lum > 0.55)] = 0
    alpha = Image.fromarray(solid).filter(ImageFilter.GaussianBlur(1.5))
    out = im.convert("RGBA")
    out.putalpha(alpha)
    out.save(os.path.join(dst, os.path.basename(f)[:-4] + ".png"), optimize=True)
    print("ok", os.path.basename(f), flush=True)
