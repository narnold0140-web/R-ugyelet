#!/usr/bin/env python3
"""Csoportportré szétvágása tagokra alakot követő vonallal (seam carving).
Két szomszédos tag között soronként kanyargó függőleges vonalat keres a legkisebb költségű úton:
az átlátszó pixel ingyenes, az átlátszatlan drága, a képél (két kéz / két kabát határa) mentén olcsóbb.
A vonal mentén puha átmenet: a fogott kezet „elengedik”, mindenki a saját kezét viszi.

Használat: split_group.py <portré-id> <tagok száma> [ellenőrző_kép.png]
Kimenet: art/characters/<id>_m<i>.png (teljes méret, csak az i-edik tag pixelei, balról jobbra)."""
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

cid, n = sys.argv[1], int(sys.argv[2])
check_path = sys.argv[3] if len(sys.argv) > 3 else None
im = Image.open(f"art/characters/{cid}.png").convert("RGBA")
a = np.asarray(im).astype(np.float32)
h, w = a.shape[:2]
alpha = a[:, :, 3] / 255.0
lum = (a[:, :, :3] @ np.array([0.299, 0.587, 0.114])) / 255.0
gy, gx = np.gradient(lum)
edge = np.clip(np.hypot(gx, gy) * 6.0, 0.0, 1.0)

# költség: átlátszó ≈ 0, átlátszatlan 1, élen olcsóbb
cost = alpha * (1.0 - 0.5 * edge) + 0.002

occ = (alpha > 0.5).sum(axis=0).astype(np.float32)
occ_s = np.convolve(occ, np.ones(9) / 9, mode="same")


def seam(lo, hi, step=2):
    """Minimális költségű függőleges út az [lo, hi) oszlopsávban (soronként ±step)."""
    c = cost[:, lo:hi]
    hh, ww = c.shape
    acc = c.copy()
    back = np.zeros((hh, ww), dtype=np.int32)
    for y in range(1, hh):
        prev = acc[y - 1]
        best = np.full(ww, np.inf)
        arg = np.zeros(ww, dtype=np.int32)
        for d in range(-step, step + 1):
            sh = np.full(ww, np.inf)
            if d < 0:
                sh[-d:] = prev[:d]
            elif d > 0:
                sh[:-d] = prev[d:]
            else:
                sh = prev.copy()
            # oldalirányú lépés kicsit drágább: egyenesebb vonal
            sh = sh + abs(d) * 0.01
            better = sh < best
            best[better] = sh[better]
            arg[better] = d
        acc[y] = c[y] + best
        back[y] = np.arange(ww) - arg
    xs = np.zeros(hh, dtype=np.int32)
    xs[-1] = int(np.argmin(acc[-1]))
    for y in range(hh - 1, 0, -1):
        xs[y - 1] = np.clip(back[y, xs[y]], 0, ww - 1)
    return xs + lo


# vezetővonalak: a két alak közti határ (y, x) pontokban, a kép átlátszó réseiből lemérve;
# a vágás ±CORRIDOR px-en belül követi a tényleges kontúrt
GUIDES = {
    "novak_ikrek": [[(0, 315), (340, 315), (768, 312)]],
    "korus": [[(0, 218), (280, 218), (520, 215), (768, 220)],
              [(0, 400), (340, 400), (700, 417), (768, 420)]],
}
CORRIDOR = 26


def guided_seam(pts):
    ys = np.array([p[0] for p in pts], dtype=np.float32)
    xs = np.array([p[1] for p in pts], dtype=np.float32)
    center = np.interp(np.arange(h), ys, xs)
    lo = int(max(center.min() - CORRIDOR, 1))
    hi = int(min(center.max() + CORRIDOR, w - 1))
    c = cost[:, lo:hi].copy()
    for y in range(h):  # a folyosón kívül tilos
        cx = center[y] - lo
        xx = np.arange(hi - lo)
        c[y, np.abs(xx - cx) > CORRIDOR] = 1e6
    return _dp(c) + lo


def _dp(c, step=2):
    hh, ww = c.shape
    acc = c.copy()
    back = np.zeros((hh, ww), dtype=np.int32)
    for y in range(1, hh):
        prev = acc[y - 1]
        best = np.full(ww, np.inf)
        arg = np.zeros(ww, dtype=np.int32)
        for d in range(-step, step + 1):
            sh = np.full(ww, np.inf)
            if d < 0:
                sh[-d:] = prev[:d]
            elif d > 0:
                sh[:-d] = prev[d:]
            else:
                sh = prev.copy()
            sh = sh + abs(d) * 0.01
            better = sh < best
            best[better] = sh[better]
            arg[better] = d
        acc[y] = c[y] + best
        back[y] = np.arange(ww) - arg
    out = np.zeros(hh, dtype=np.int32)
    out[-1] = int(np.argmin(acc[-1]))
    for y in range(hh - 1, 0, -1):
        out[y - 1] = np.clip(back[y, out[y]], 0, ww - 1)
    return out


# --- Régiónövesztés (watershed): magok a tagok testének közepén, a régiók a tusvonalakig nőnek ---
# Tagonként egy vagy több mag-téglalap (x0, x1, y0, y1) a kép arányában; a sorrend balról jobbra = a twins sorrendje.
# Az ikreknél a bal nővér jobb karja (a két test között lóg le) külön magot kap.
SEEDS = {
    "novak_ikrek": [[(0.17, 0.35, 0.06, 0.99), (0.445, 0.50, 0.43, 0.96)], [(0.66, 0.84, 0.06, 0.99), (0.55, 0.595, 0.935, 0.99)]],
    "korus": [[(0.10, 0.26, 0.12, 0.99)], [(0.45, 0.62, 0.20, 0.99)], [(0.82, 0.97, 0.10, 0.99)]],
}
from skimage.filters import sobel
from skimage.segmentation import watershed

labels = None
if cid in SEEDS and len(SEEDS[cid]) == n:
    markers = np.zeros((h, w), dtype=np.int32)
    for i, rects in enumerate(SEEDS[cid]):
        for (x0, x1, y0, y1) in rects:
            sl = (slice(int(y0 * h), int(y1 * h)), slice(int(x0 * w), int(x1 * w)))
            markers[sl][alpha[sl] > 0.5] = i + 1
    grad = sobel(lum) + 0.02
    labels = watershed(grad, markers, mask=alpha > 0.02)
    # a maszkon kívüli (átlátszó) pixelek a legközelebbi taghoz – a puha szélhez
    from scipy import ndimage
    idx = ndimage.distance_transform_edt(labels == 0, return_distances=False, return_indices=True)
    labels = labels[idx[0], idx[1]]
    for i in range(n):
        # puha átmenet a vágás mentén (≈2 px): a fogott kéz „elenged”
        m = ndimage.gaussian_filter((labels == i + 1).astype(np.float32), 1.0)
        out = a.copy()
        out[:, :, 3] = a[:, :, 3] * np.clip(m, 0, 1)
        Image.fromarray(out.astype(np.uint8), "RGBA").save(f"art/characters/{cid}_m{i}.png")
    print("watershed kész")
elif cid in GUIDES:
    seams = [guided_seam(g) for g in GUIDES[cid]]
else:
    seams = []
    for i in range(1, n):
        guess = int(w * i / n)
        lo0, hi0 = max(guess - int(w * 0.14), 1), min(guess + int(w * 0.14), w - 1)
        valley = lo0 + int(np.argmin(occ_s[lo0:hi0]))
        lo, hi = max(valley - int(w * 0.10), 1), min(valley + int(w * 0.10), w - 1)
        seams.append(seam(lo, hi))

if labels is None:
    cols = np.arange(w)[None, :]
    bounds = [np.zeros(h, dtype=np.int32)] + seams + [np.full(h, w, dtype=np.int32)]
    for i in range(n):
        left = bounds[i][:, None]
        right = bounds[i + 1][:, None]
        m = np.clip((cols - left + 1.5) / 3.0, 0, 1) if i > 0 else np.ones((h, w))
        m = m * (np.clip((right - cols + 1.5) / 3.0, 0, 1) if i < n - 1 else 1.0)
        out = a.copy()
        out[:, :, 3] = a[:, :, 3] * m
        Image.fromarray(out.astype(np.uint8), "RGBA").save(f"art/characters/{cid}_m{i}.png")

if check_path:
    bg = Image.new("RGBA", (w, h), (40, 46, 40, 255))
    bg.alpha_composite(im)
    if labels is not None:  # tagonként színezve, félig áttetszően
        tint = np.zeros((h, w, 4), dtype=np.uint8)
        pal = [(255, 60, 60), (60, 200, 255), (255, 220, 40)]
        for i in range(n):
            sel = (labels == i + 1) & (alpha > 0.1)
            tint[sel] = (*pal[i], 90)
        bg.alpha_composite(Image.fromarray(tint, "RGBA"))
    else:
        d = ImageDraw.Draw(bg)
        for sm, col in zip(seams, [(255, 40, 40, 255), (40, 200, 255, 255)]):
            d.line([(int(sm[y]), y) for y in range(h)], fill=col, width=2)
    bg.convert("RGB").save(check_path)
print("ok", cid, n)
