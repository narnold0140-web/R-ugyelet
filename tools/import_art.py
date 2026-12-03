#!/usr/bin/env python3
"""ChatGPT-ben generált képek beemelése a játékba.

A felhasználó a képeket az art/inbox/ mappába menti (vagy feltölti, és oda kerülnek), PONTOSAN a
promptcsomag (art/PROMPTS_PACK.md) fájlnevén. Ez a szkript:
  1. fájlnév alapján párosítja őket a csomag tételeivel (tools/prompt_pack.py ITEMS);
  2. ellenőrzi: méretarány, felbontás, levágott szél, világos perem (halo), sakktábla-hamis
     átlátszóság, keretcsík, üres kép;
  3. feldolgozza: tiszta zöld (#00FF00) háttér / ablak kulcsolása alfa-csatornába (despill-lel),
     ahol pedig sem alfa, sem zöld nincs, a tools/cutout.py (rembg alfa-matting) fut, ha telepítve van;
  4. a helyére teszi (art/rp/...), a nyers eredetit az art/inbox/_feldolgozva/ alá menti;
  5. frissíti az art/manifest.json-t (status: ok | missing | invalid | pending_cutout), és kiírja,
     mi hiányzik vagy javítandó. Amíg egy kép nincs meg, a játék helyőrzőt mutat.

Csak a standard könyvtárra épül (PNG-olvasás/-írás saját kóddal); ha a Pillow telepítve van,
azzal gyorsabb, és JPG/WebP is feldolgozható.

Használat:
  python tools/import_art.py            # beemelés + manifest + jelentés
  python tools/import_art.py --dry-run  # csak jelentés, semmit nem mozgat
  python tools/import_art.py --check    # önteszt (ideiglenes mappában, szintetikus képekkel)
Kilépési kód: 0 = minden rendben (a hiányzó képek nem hibák), 1 = van javítandó kép az inboxban.
"""
from __future__ import annotations

import datetime
import hashlib
import importlib.util
import json
import os
import re
import shutil
import struct
import subprocess
import sys
import tempfile
import unicodedata
import zlib

TOOLS = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(TOOLS, ".."))
sys.path.insert(0, TOOLS)
import prompt_pack  # noqa: E402  (a közös adattábla)

ASPECT_TOL = 0.02          # 2% eltérés még elfogadható
MIN_SHORT_SIDE = 900       # ennél kisebb rövid oldal: figyelmeztetés
EDGE_MARGIN = 2            # ennyi px-es sávban nem lehet tömör pixel a tiltott széleken
EDGE_ALPHA = 40
EXTS = (".png", ".jpg", ".jpeg", ".webp")


# =============================================================================================
# Kép: RGBA 8 bit, sorfolytonos bytearray
# =============================================================================================
class Img:
    def __init__(self, w: int, h: int, px: bytearray | None = None):
        self.w, self.h = w, h
        self.px = px if px is not None else bytearray(w * h * 4)

    def get(self, x: int, y: int) -> tuple:
        i = (y * self.w + x) * 4
        return self.px[i], self.px[i + 1], self.px[i + 2], self.px[i + 3]

    def set(self, x: int, y: int, c: tuple) -> None:
        i = (y * self.w + x) * 4
        self.px[i:i + 4] = bytes(c)

    def alpha(self) -> bytes:
        return bytes(self.px[3::4])


def _have(mod: str) -> bool:
    return importlib.util.find_spec(mod) is not None


HAVE_PIL = _have("PIL")


# --- PNG olvasás (stdlib) ---------------------------------------------------------------------
def _paeth(a: int, b: int, c: int) -> int:
    p = a + b - c
    pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
    if pa <= pb and pa <= pc:
        return a
    return b if pb <= pc else c


def _unfilter(raw: bytes, w: int, h: int, bpp: int, stride: int) -> bytearray:
    out = bytearray(h * stride)
    prev = bytearray(stride)
    pos = 0
    for y in range(h):
        ft = raw[pos]
        row = bytearray(raw[pos + 1:pos + 1 + stride])
        pos += 1 + stride
        if ft == 1:
            for i in range(bpp, stride):
                row[i] = (row[i] + row[i - bpp]) & 255
        elif ft == 2:
            row = bytearray((a + b) & 255 for a, b in zip(row, prev))
        elif ft == 3:
            for i in range(stride):
                left = row[i - bpp] if i >= bpp else 0
                row[i] = (row[i] + ((left + prev[i]) >> 1)) & 255
        elif ft == 4:
            for i in range(stride):
                left = row[i - bpp] if i >= bpp else 0
                ul = prev[i - bpp] if i >= bpp else 0
                row[i] = (row[i] + _paeth(left, prev[i], ul)) & 255
        elif ft != 0:
            raise ValueError(f"ismeretlen PNG-szűrő: {ft}")
        out[y * stride:(y + 1) * stride] = row
        prev = row
    return out


def read_png(path: str) -> Img:
    with open(path, "rb") as f:
        data = f.read()
    if data[:8] != b"\x89PNG\r\n\x1a\n":
        raise ValueError("nem PNG")
    pos, idat, plte, trns = 8, [], b"", b""
    w = h = depth = ctype = interlace = 0
    while pos < len(data):
        n = struct.unpack(">I", data[pos:pos + 4])[0]
        typ = data[pos + 4:pos + 8]
        body = data[pos + 8:pos + 8 + n]
        pos += 12 + n
        if typ == b"IHDR":
            w, h, depth, ctype, _, _, interlace = struct.unpack(">IIBBBBB", body)
        elif typ == b"PLTE":
            plte = body
        elif typ == b"tRNS":
            trns = body
        elif typ == b"IDAT":
            idat.append(body)
        elif typ == b"IEND":
            break
    if interlace:
        raise ValueError("váltottsoros (interlaced) PNG – mentsd újra normál PNG-ként")
    if depth not in (8, 16) and not (ctype == 3 and depth == 8):
        raise ValueError(f"nem támogatott bitmélység: {depth}")
    ch = {0: 1, 2: 3, 3: 1, 4: 2, 6: 4}[ctype]
    bps = depth // 8
    bpp = ch * bps
    flat = _unfilter(zlib.decompress(b"".join(idat)), w, h, bpp, w * bpp)
    if bps == 2:
        flat = flat[0::2]  # 16 bit → a felső bájt
    img = Img(w, h)
    px = img.px
    n = w * h
    if ctype == 6:
        px[:] = flat
    elif ctype == 2:
        px[0::4], px[1::4], px[2::4] = flat[0::3], flat[1::3], flat[2::3]
        px[3::4] = b"\xff" * n
    elif ctype == 0:
        px[0::4] = px[1::4] = px[2::4] = flat
        px[3::4] = b"\xff" * n
    elif ctype == 4:
        px[0::4] = px[1::4] = px[2::4] = flat[0::2]
        px[3::4] = flat[1::2]
    else:  # paletta
        pal = [tuple(plte[i:i + 3]) + ((trns[i // 3] if i // 3 < len(trns) else 255),) for i in range(0, len(plte), 3)]
        for i, k in enumerate(flat):
            px[i * 4:i * 4 + 4] = bytes(pal[k])
    return img


def write_png(path: str, img: Img, filters: str = "none") -> None:
    """RGBA 8 bites PNG. filters='cycle': a sorokra váltakozva 0–4 szűrő (a dekóder teszteléséhez)."""
    stride = img.w * 4
    raw = bytearray()
    prev = bytearray(stride)
    for y in range(img.h):
        row = img.px[y * stride:(y + 1) * stride]
        ft = (y % 5) if filters == "cycle" else 0
        enc = bytearray(stride)
        for i in range(stride):
            left = row[i - 4] if i >= 4 else 0
            ul = prev[i - 4] if i >= 4 else 0
            pred = (0, left, prev[i], (left + prev[i]) >> 1, _paeth(left, prev[i], ul))[ft]
            enc[i] = (row[i] - pred) & 255
        raw.append(ft)
        raw += enc
        prev = bytearray(row)

    def chunk(t: bytes, b: bytes) -> bytes:
        return struct.pack(">I", len(b)) + t + b + struct.pack(">I", zlib.crc32(t + b) & 0xFFFFFFFF)

    with open(path, "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n")
        f.write(chunk(b"IHDR", struct.pack(">IIBBBBB", img.w, img.h, 8, 6, 0, 0, 0)))
        f.write(chunk(b"IDAT", zlib.compress(bytes(raw), 6)))
        f.write(chunk(b"IEND", b""))


def image_size(path: str) -> tuple[int, int]:
    """Méret a fejlécből (PNG, JPEG, WebP), dekódolás nélkül."""
    with open(path, "rb") as f:
        head = f.read(64)
        if head[:8] == b"\x89PNG\r\n\x1a\n":
            return struct.unpack(">II", head[16:24])
        if head[:4] == b"RIFF" and head[8:12] == b"WEBP":
            kind = head[12:16]
            if kind == b"VP8X":
                return 1 + int.from_bytes(head[24:27], "little"), 1 + int.from_bytes(head[27:30], "little")
            if kind == b"VP8L":
                b = int.from_bytes(head[21:25], "little")
                return (b & 0x3FFF) + 1, ((b >> 14) & 0x3FFF) + 1
            if kind == b"VP8 ":
                return (struct.unpack("<H", head[26:28])[0] & 0x3FFF, struct.unpack("<H", head[28:30])[0] & 0x3FFF)
        if head[:2] == b"\xff\xd8":
            f.seek(2)
            while True:
                m = f.read(2)
                if len(m) < 2 or m[0] != 0xFF:
                    break
                ln = struct.unpack(">H", f.read(2))[0]
                if m[1] in (0xC0, 0xC1, 0xC2, 0xC3, 0xC5, 0xC6, 0xC7, 0xC9, 0xCA, 0xCB, 0xCD, 0xCE, 0xCF):
                    hh, ww = struct.unpack(">xHH", f.read(5))
                    return ww, hh
                f.seek(ln - 2, 1)
    raise ValueError("ismeretlen képformátum")


def load(path: str) -> Img:
    if HAVE_PIL:
        from PIL import Image
        im = Image.open(path).convert("RGBA")
        return Img(im.width, im.height, bytearray(im.tobytes()))
    if not path.lower().endswith(".png"):
        raise ValueError("JPG/WebP feldolgozásához Pillow kell (pip install pillow), vagy mentsd PNG-ként")
    return read_png(path)


def save(path: str, img: Img) -> None:
    os.makedirs(os.path.dirname(path), exist_ok=True)
    if HAVE_PIL:
        from PIL import Image
        Image.frombytes("RGBA", (img.w, img.h), bytes(img.px)).save(path, optimize=True)
    else:
        write_png(path, img)


# =============================================================================================
# Ellenőrzések
# =============================================================================================
def _ratio(aspect: str) -> float:
    a, b = aspect.split(":")
    return float(a) / float(b)


def check_aspect(w: int, h: int, aspect: str) -> list[str]:
    want, got = _ratio(aspect), w / h
    if abs(got - want) / want > ASPECT_TOL:
        return [f"rossz méretarány: {w}×{h} ({got:.3f}), elvárt {aspect} ({want:.3f}) – generáld újra {aspect} formátumban"]
    return []


def check_resolution(w: int, h: int) -> list[str]:
    return [f"kis felbontás: {w}×{h} (rövid oldal < {MIN_SHORT_SIDE})"] if min(w, h) < MIN_SHORT_SIDE else []


def _border(img: Img, step: int = 1):
    for x in range(0, img.w, step):
        yield img.get(x, 0)
        yield img.get(x, img.h - 1)
    for y in range(0, img.h, step):
        yield img.get(0, y)
        yield img.get(img.w - 1, y)


def _greenness(r: int, g: int, b: int) -> int:
    return g - max(r, b)


def is_green(c: tuple) -> bool:
    return c[1] > 150 and _greenness(c[0], c[1], c[2]) > 90


def has_real_alpha(img: Img) -> bool:
    a = img.alpha()
    return sum(1 for v in a[::7] if v < 250) > len(a[::7]) * 0.01


def green_fraction(img: Img, border_only: bool) -> float:
    if border_only:
        pts = list(_border(img, max(1, min(img.w, img.h) // 200)))
    else:
        step = max(1, (img.w * img.h) // 40000)
        pts = [tuple(img.px[i:i + 4]) for i in range(0, len(img.px), 4 * step)]
    return sum(1 for c in pts if is_green(c)) / max(1, len(pts))


def looks_like_fake_checker(img: Img) -> bool:
    """A generátor néha szürke-fehér sakktáblát FEST átlátszóság helyett."""
    row = [img.get(x, min(3, img.h - 1)) for x in range(img.w)]
    col = [img.get(min(3, img.w - 1), y) for y in range(img.h)]
    for line in (row, col):
        lum = [(c[0] * 3 + c[1] * 6 + c[2]) // 10 for c in line]
        sat = [max(c[:3]) - min(c[:3]) for c in line]
        if sum(1 for s in sat if s < 14) < len(line) * 0.9:
            return False
        lo, hi = min(lum), max(lum)
        if hi - lo < 15 or lo < 60:
            return False
        mid = (lo + hi) / 2
        bits = [v > mid for v in lum]
        flips = [i for i in range(1, len(bits)) if bits[i] != bits[i - 1]]
        if len(flips) < 6:
            return False
        gaps = [b - a for a, b in zip(flips, flips[1:])]
        g0 = sorted(gaps)[len(gaps) // 2]
        if g0 < 3 or sum(1 for g in gaps if abs(g - g0) <= 2) < len(gaps) * 0.8:
            return False
    return True


def key_green(img: Img, strict: bool = False) -> Img:
    """Tiszta zöld → átlátszó, lágy átmenettel; az átmeneti pixelekről leveszi a zöld szóródást.
    strict: ablaküveghez – csak a szinte tiszta #00FF00 tűnik el, a zöld növény vagy tárgy az ablak előtt marad."""
    out = Img(img.w, img.h, bytearray(img.px))
    px = out.px
    lo, hi, gmin = 30, 90, 90
    for i in range(0, len(px), 4):
        r, g, b = px[i], px[i + 1], px[i + 2]
        if strict:  # távolság a tiszta #00FF00-tól: az üveg ~5, a zöld levél 50 fölött
            d = max(255 - g, r, b)
            if d < 45:
                px[i + 3] = min(px[i + 3], 0 if d <= 20 else int(255 * (d - 20) / 25.0))
                px[i + 1] = r if r > b else b
            continue
        gr = g - (r if r > b else b)
        if gr <= lo or g < gmin:
            continue
        a = 0 if gr >= hi else int(255 * (1.0 - (gr - lo) / float(hi - lo)))
        px[i + 3] = min(px[i + 3], a)
        px[i + 1] = r if r > b else b  # despill
    _despill_fringe(out)
    return out


def _despill_fringe(img: Img, radius: int = 4) -> None:
    """A kivágás szélén (haj, szőrme) maradt zöld szóródás levétele.
    Csak az átlátszó rész közelében dolgozik, hogy a zöld ruha (például az ellenőr kabátja) érintetlen maradjon."""
    w, h, px = img.w, img.h, img.px
    clear = bytearray(w * h)
    for j in range(w * h):
        if px[j * 4 + 3] < 250:
            clear[j] = 1
    for y in range(h):
        row = y * w
        for x in range(w):
            j = row + x
            i = j * 4
            if px[i + 3] == 0:
                continue
            r, g, b = px[i], px[i + 1], px[i + 2]
            m = (r + b) // 2  # a max(r, b) sárgán hagyná a hajszálakat
            if g <= m:
                continue
            if clear[j]:  # félig átlátszó szélpixel: mindig levesszük
                px[i + 1] = m
                continue
            near = False
            for dy in range(-radius, radius + 1):
                yy = y + dy
                if yy < 0 or yy >= h:
                    continue
                base = yy * w
                for dx in (-radius, 0, radius):
                    xx = x + dx
                    if 0 <= xx < w and clear[base + xx]:
                        near = True
                        break
                if near:
                    break
            if near:
                px[i + 1] = m


def check_edges(img: Img, allowed: str) -> list[str]:
    names = {"t": "felső", "b": "alsó", "l": "bal", "r": "jobb"}
    issues = []
    for side in "tblr":
        if side in allowed:
            continue
        hits = run = best = 0
        length = img.w if side in "tb" else img.h
        for k in range(length):
            solid = False
            for m in range(EDGE_MARGIN):
                x, y = {"t": (k, m), "b": (k, img.h - 1 - m), "l": (m, k), "r": (img.w - 1 - m, k)}[side]
                if img.px[(y * img.w + x) * 4 + 3] > EDGE_ALPHA:
                    solid = True
                    break
            run = run + 1 if solid else 0
            best = max(best, run)
            hits += solid
        if best >= 3:
            issues.append(f"levágott szél: a figura eléri a {names[side]} szélet ({hits} px) – kérj több helyet körülötte")
    return issues


def check_halo(img: Img) -> list[str]:
    semi = bright = 0
    px = img.px
    for i in range(0, len(px), 4 * 3):
        a = px[i + 3]
        if 16 < a < 200:
            semi += 1
            r, g, b = px[i], px[i + 1], px[i + 2]
            if r + g + b > 600 and max(r, g, b) - min(r, g, b) < 30:
                bright += 1
    if semi > 50 and bright > semi * 0.15:
        return [f"világos perem (halo) a kivágás szélén ({bright}/{semi}) – szélszín-korrekció kell"]
    return []


def coverage(img: Img) -> float:
    a = img.alpha()[::5]
    return sum(1 for v in a if v > 128) / max(1, len(a))


def check_letterbox(img: Img) -> list[str]:
    band = max(2, img.h // 33)
    for y0 in (0, img.h - band):
        vals = [sum(img.get(x, y)[:3]) for y in range(y0, y0 + band) for x in range(0, img.w, max(1, img.w // 64))]
        if max(vals) - min(vals) < 12 and (max(vals) < 40 or min(vals) > 720):
            return ["egyszínű keretcsík a kép tetején/alján – a jelenetet a szélekig kell festeni"]
    return []


def region_16_9(w: int, h: int) -> list[int] | None:
    ch = round(w * 9 / 16)
    if ch <= h:
        return [0, (h - ch) // 2, w, ch]
    cw = round(h * 16 / 9)
    return [(w - cw) // 2, 0, cw, h]


# =============================================================================================
# Kivágás (cutout.py, rembg) – csak ha telepítve van
# =============================================================================================
def cutout_available() -> bool:
    return HAVE_PIL and _have("rembg") and _have("numpy")


def run_cutout(src: str) -> Img | None:
    if not cutout_available():
        return None
    from PIL import Image
    stem = os.path.splitext(os.path.basename(src))[0]
    with tempfile.TemporaryDirectory() as tmp:
        a, b = os.path.join(tmp, "be"), os.path.join(tmp, "ki")
        os.makedirs(a)
        os.makedirs(b)
        Image.open(src).convert("RGB").save(os.path.join(a, stem + ".jpg"), quality=95)
        r = subprocess.run([sys.executable, os.path.join(TOOLS, "cutout.py"), a, b], capture_output=True, text=True)
        out = os.path.join(b, stem + ".png")
        if r.returncode != 0 or not os.path.exists(out):
            return None
        return load(out)


# =============================================================================================
# Párosítás, feldolgozás, manifest
# =============================================================================================
def normalize(name: str) -> str:
    stem, ext = os.path.splitext(name)
    s = unicodedata.normalize("NFKD", stem).encode("ascii", "ignore").decode().lower().strip()
    s = re.sub(r"\s*\(\d+\)$", "", s)            # „kovacs_szaraz (1)”
    s = re.sub(r"[_ -]+(copy|masolat)$", "", s)
    s = re.sub(r"[\s\-]+", "_", s)
    return s


def match(name: str, its: list[dict]) -> dict | None:
    s = normalize(name)
    by_stem = {os.path.splitext(it["file"])[0]: it for it in its}
    by_id = {it["id"].lower(): it for it in its}
    if s in by_stem:
        return by_stem[s]
    if s in by_id:
        return by_id[s]
    m = re.match(r"^([abc]\d\d)_(.+)$", s)
    if m and m.group(2) in by_stem:
        return by_stem[m.group(2)]
    return None


def process(src: str, it: dict, use_cutout: bool = True) -> dict:
    """Egy inbox-kép ellenőrzése és feldolgozása. Visszaad: {status, issues, warnings, img|None, w, h}."""
    res = {"status": "ok", "issues": [], "warnings": [], "img": None, "copy": False}
    try:
        w, h = image_size(src)
    except (ValueError, OSError, struct.error) as e:
        res.update(status="invalid", issues=[f"nem olvasható kép: {e}"])
        return res
    res["w"], res["h"] = w, h
    if it.get("bg") != "sheet":  # a referencialap nem kerül a játékba, az aránya mindegy
        res["issues"] += check_aspect(w, h, it["aspect"])
    res["warnings"] += check_resolution(w, h)
    if res["issues"]:
        res["status"] = "invalid"
        return res
    bg = it["bg"]
    if bg in ("scene", "sheet"):
        try:
            img = load(src)
        except ValueError:
            res["copy"] = True  # JPG/WebP Pillow nélkül: változatlanul a helyére
            return res
        if has_real_alpha(img):
            res["issues"].append("a teljes jelenetnek nem lehet átlátszó része")
        res["warnings"] += check_letterbox(img)
        res["copy"] = src.lower().endswith(".png")
        res["img"] = None if res["copy"] else img
    else:
        try:
            img = load(src)
        except ValueError as e:
            res.update(status="invalid", issues=[str(e)])
            return res
        if bg == "key":
            if green_fraction(img, border_only=False) < 0.005:
                res["issues"].append("nincs tiszta zöld (#00FF00) ablakfelület – kérd újra a zöld ablaküveggel")
            else:
                img = key_green(img, strict=True)
                if coverage(img) < 0.4:
                    res["issues"].append("a kulcsolás után a kép nagy része átlátszó – túl sok a zöld")
        else:  # transparent
            if has_real_alpha(img):
                pass
            elif green_fraction(img, border_only=True) > 0.6:
                img = key_green(img)
                res["warnings"].append("zöld háttér kulcsolva")
            elif looks_like_fake_checker(img):
                res["issues"].append("festett sakktábla a valódi átlátszóság helyett – kérd újra tiszta zöld (#00FF00) háttérrel")
            else:
                cut = run_cutout(src) if use_cutout else None
                if cut is None:
                    res["status"] = "pending_cutout"
                    res["warnings"].append("kivágás kell (rembg/Pillow nincs telepítve: pip install rembg pillow), "
                                           "vagy kérd újra tiszta zöld háttérrel")
                    return res
                img = cut
                res["warnings"].append("háttér kivágva (cutout.py)")
            if not res["issues"]:
                if coverage(img) < 0.02:
                    res["issues"].append("üres kép: a kivágás után szinte semmi nem maradt")
                res["issues"] += check_edges(img, it["edges"])
                res["warnings"] += check_halo(img)
        res["img"] = img
    if res["issues"]:
        res["status"] = "invalid"
    return res


def sha1(path: str) -> str:
    with open(path, "rb") as f:
        return hashlib.sha1(f.read()).hexdigest()


def existing_target(root: str, it: dict) -> str | None:
    base = os.path.splitext(os.path.join(root, it["target"]))[0]
    for ext in EXTS:
        if os.path.exists(base + ext):
            return base + ext
    return None


def ensure_inbox(root: str) -> str:
    inbox = os.path.join(root, "art", "inbox")
    os.makedirs(inbox, exist_ok=True)
    # A Godot ne importálja a nyers képeket és a referencialapokat (nem kerülnek a játékba).
    for d in (inbox, os.path.join(root, prompt_pack.DEST["ref"])):
        os.makedirs(d, exist_ok=True)
        gd = os.path.join(d, ".gdignore")
        if not os.path.exists(gd):
            open(gd, "w").close()
    return inbox


def run(root: str, dry: bool = False, use_cutout: bool = True, quiet: bool = False) -> dict:
    its = prompt_pack.items()
    inbox = ensure_inbox(root)
    manifest_path = os.path.join(root, "art", "manifest.json")
    old = {}
    if os.path.exists(manifest_path):
        with open(manifest_path, encoding="utf-8") as f:
            old = json.load(f).get("items", {})
    report = {"imported": [], "invalid": {}, "pending": {}, "unknown": [], "warnings": {}}
    inbox_state = {}

    for name in sorted(os.listdir(inbox)):
        src = os.path.join(inbox, name)
        if not os.path.isfile(src) or name.startswith(".") or not name.lower().endswith(EXTS):
            continue
        it = match(name, its)
        if it is None:
            report["unknown"].append(name)
            continue
        res = process(src, it, use_cutout)
        key = os.path.splitext(it["file"])[0]
        if res["warnings"]:
            report["warnings"][name] = res["warnings"]
        if res["status"] == "invalid":
            report["invalid"][name] = res["issues"]
            inbox_state[key] = ("invalid", res["issues"])
            continue
        if res["status"] == "pending_cutout":
            report["pending"][name] = res["warnings"]
            inbox_state[key] = ("pending_cutout", res["warnings"])
            continue
        if dry:
            report["imported"].append(f"{name} → {it['target']} (próba)")
            continue
        dest = os.path.join(root, it["target"])
        os.makedirs(os.path.dirname(dest), exist_ok=True)
        prev = existing_target(root, it)
        if res["copy"]:
            ext = os.path.splitext(name)[1].lower().replace(".jpeg", ".jpg")
            dest = os.path.splitext(dest)[0] + ext
            if prev and prev != dest:
                os.remove(prev)
            shutil.copyfile(src, dest)
        else:
            if prev and prev != dest:
                os.remove(prev)
            save(dest, res["img"])
        done = os.path.join(inbox, "_feldolgozva")
        os.makedirs(done, exist_ok=True)
        shutil.move(src, os.path.join(done, name))
        report["imported"].append(f"{name} → {os.path.relpath(dest, root).replace(os.sep, '/')}")

    items_out, counts = {}, {"ok": 0, "missing": 0, "invalid": 0, "pending_cutout": 0}
    today = datetime.date.today().isoformat()
    for it in its:
        key = os.path.splitext(it["file"])[0]
        path = existing_target(root, it)
        entry = {"id": it["id"], "path": "res://" + it["target"], "aspect": it["aspect"], "bg": it["bg"],
                 "group": it["dest"], "status": "missing", "size": None, "region": None, "issues": []}
        if path:
            rel = os.path.relpath(path, root).replace(os.sep, "/")
            w, h = image_size(path)
            digest = sha1(path)
            prev = old.get(key, {})
            entry.update(path="res://" + rel, status="ok", size=[w, h], sha1=digest,
                         imported=prev.get("imported", today) if prev.get("sha1") == digest else today)
            entry["issues"] = [] if it.get("bg") == "sheet" else check_aspect(w, h, it["aspect"])
            if entry["issues"]:
                entry["status"] = "invalid"
            if it["crop"] == "16:9":
                entry["region"] = region_16_9(w, h)
        if key in inbox_state and entry["status"] != "ok":
            entry["status"], entry["issues"] = inbox_state[key][0], list(inbox_state[key][1])
        elif key in inbox_state:
            entry["pending_replacement"] = inbox_state[key][1]
        counts[entry["status"]] += 1
        items_out[key] = entry
    manifest = {"version": 1, "generated_by": "tools/import_art.py", "act": 1, "counts": counts, "items": items_out}
    if not dry:
        with open(manifest_path, "w", encoding="utf-8", newline="\n") as f:
            json.dump(manifest, f, ensure_ascii=False, indent=1)
            f.write("\n")
    report["manifest"] = manifest
    if not quiet:
        print_report(report, its)
    return report


def print_report(rep: dict, its: list[dict]) -> None:
    for line in rep["imported"]:
        print("  BEEMELVE   ", line)
    for name, w in rep["warnings"].items():
        print("  MEGJEGYZÉS ", name + ":", "; ".join(w))
    for name, iss in rep["invalid"].items():
        print("  JAVÍTANDÓ  ", name + ":", "; ".join(iss))
    for name, w in rep["pending"].items():
        print("  KIVÁGÁSRA VÁR", name + ":", "; ".join(w))
    for name in rep["unknown"]:
        print("  ISMERETLEN ", name, "– nincs ilyen fájlnév a promptcsomagban (art/PROMPTS_PACK.md)")
    items = rep["manifest"]["items"]
    missing = [it for it in its if items[os.path.splitext(it["file"])[0]]["status"] == "missing"]
    c = rep["manifest"]["counts"]
    print(f"\nÖsszesen {len(its)} kép: {c['ok']} kész, {c['missing']} hiányzik, {c['invalid']} javítandó, "
          f"{c['pending_cutout']} kivágásra vár.")
    if missing:
        nxt = missing[0]
        print(f"Következő a sorban: {nxt['id']} {nxt['file']} ({nxt['title']})")
        by_group = {}
        for it in missing:
            by_group.setdefault(it["id"][0], []).append(it["id"])
        print("Hiányzik: " + "; ".join(f"{g}: {', '.join(v)}" for g, v in by_group.items()))


# =============================================================================================
# Önteszt
# =============================================================================================
def _synthetic(w: int, h: int, bg: tuple, figure: tuple | None = None, box=None) -> Img:
    img = Img(w, h)
    img.px[:] = bytes(bg) * (w * h)
    if figure and box:
        x0, y0, x1, y1 = box
        cx, cy, rx, ry = (x0 + x1) / 2, (y0 + y1) / 2, (x1 - x0) / 2, (y1 - y0) / 2
        for y in range(max(0, y0), min(h, y1)):
            for x in range(max(0, x0), min(w, x1)):
                if ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1.0:
                    img.set(x, y, figure)
    return img


def _checker(w: int, h: int, cell: int = 8) -> Img:
    img = Img(w, h)
    for y in range(h):
        for x in range(w):
            v = 255 if ((x // cell) + (y // cell)) % 2 == 0 else 204
            img.set(x, y, (v, v, v, 255))
    return img


def self_test() -> int:
    failed = []

    def ok(cond: bool, what: str) -> None:
        print(("  OK   " if cond else "  HIBA ") + what)
        if not cond:
            failed.append(what)

    errs = prompt_pack.validate()
    ok(not errs, "a promptcsomag adattáblája érvényes" + (f": {errs}" if errs else ""))
    ok(prompt_pack.main(["--check"]) == 0, "az art/PROMPTS_PACK.md naprakész")
    its = prompt_pack.items()
    ok(its[0]["id"] == "A01" and all(i["id"].startswith("A") for i in its[:8]), "elöl a karakter-referencialapok")
    ok(not any("erika" in i["file"] for i in its), "Erikáról nem készül portré (csak hang)")

    with tempfile.TemporaryDirectory() as tmp:
        # PNG kódoló/dekódoló: mind az 5 szűrő oda-vissza.
        ref = _synthetic(37, 23, (10, 200, 30, 255), (250, 120, 5, 128), (3, 2, 30, 20))
        p = os.path.join(tmp, "f.png")
        write_png(p, ref, filters="cycle")
        ok(read_png(p).px == ref.px, "PNG oda-vissza mind az 5 sorszűrővel")
        ok(image_size(p) == (37, 23), "méret a PNG-fejlécből")

        inbox = ensure_inbox(tmp)
        W, H = 64, 96  # 2:3, kicsi (gyors) – kis felbontás csak figyelmeztetés
        T = (0, 0, 0, 0)
        skin = (180, 140, 110, 255)
        green = (0, 255, 0, 255)
        cases = {
            "kovacs_szaraz.png": _synthetic(W, H, T, skin, (12, 10, 52, 86)),          # jó, átlátszó
            "kovacs_faradt.png": _synthetic(W, H, T, skin, (-10, 10, 40, 86)),         # bal szélen levágva
            "Kovács Nevet (1).png": _synthetic(W, H, T, skin, (12, 10, 52, 86)),       # névnormalizálás
            "mirko.png": _synthetic(64, 64, T, skin, (12, 10, 52, 50)),                # rossz arány
            "ellenor.png": _checker(W, H),                                             # festett sakktábla
            "kez_toll.png": _synthetic(96, 64, green, skin, (20, 20, 76, 80)),         # zöld háttér, alul kifut (szabad)
            "fulke_l1_belso.png": _synthetic(96, 64, (60, 50, 40, 255), green, (30, 10, 66, 40)),  # zöld ablak
            "fulke_l0_kint.png": _synthetic(96, 64, (200, 120, 40, 255)),              # jelenet
            "bodone_alak.png": _synthetic(64, 96, (90, 80, 70, 255), (30, 30, 30, 255), (10, 20, 54, 70)),
            "veletlen.png": _synthetic(10, 10, T),
        }
        for name, img in cases.items():
            write_png(os.path.join(inbox, name), img)
        rep = run(tmp, use_cutout=False, quiet=True)
        items = rep["manifest"]["items"]
        st = {k: v["status"] for k, v in items.items()}

        ok(st["kovacs_szaraz"] == "ok", "jó átlátszó portré beemelve")
        ok(os.path.exists(os.path.join(tmp, "art/rp/characters/kovacs_szaraz.png")), "a kép a helyére került")
        ok(os.path.exists(os.path.join(inbox, "_feldolgozva", "kovacs_szaraz.png")), "a nyers eredeti megmaradt")
        ok(st["kovacs_faradt"] == "invalid" and any("levágott szél" in s for s in items["kovacs_faradt"]["issues"]),
           "levágott szél felismerve")
        ok(st["kovacs_nevet"] == "ok", "„Kovács Nevet (1).png” → kovacs_nevet")
        ok(st["mirko"] == "invalid" and "méretarány" in items["mirko"]["issues"][0], "rossz méretarány felismerve")
        ok(st["ellenor"] == "invalid" and "sakktábla" in items["ellenor"]["issues"][0], "festett sakktábla felismerve")
        ok(st["kez_toll"] == "ok", "zöld háttér kulcsolva, az alsó szél kifuthat")
        k = read_png(os.path.join(tmp, "art/rp/hands/kez_toll.png"))
        ok(k.get(0, 0)[3] == 0 and k.get(48, 50)[3] == 255, "a kulcsolt háttér átlátszó, a figura tömör")
        # Zöld szegély a hajon: a szélen levesszük, a távoli zöld ruhához nem nyúlunk.
        fr = Img(20, 1, bytearray([0, 255, 0, 255] * 20))
        fr.px[4 * 4:4 * 4 + 3] = bytes([170, 200, 60])   # sárgászöld hajszál a háttér mellett
        for x in range(10, 20):
            fr.px[x * 4:x * 4 + 3] = bytes([40, 75, 45])  # sötétzöld kabát, messze a széltől
        kf = key_green(fr)
        ok(kf.px[4 * 4 + 1] <= (170 + 60) // 2, "a hajszál zöld szegélye eltűnik")
        ok(kf.px[16 * 4 + 1] == 75, "a széltől távoli zöld ruha érintetlen marad")
        # Ablaküveg (szigorú): a tiszta zöld üveg eltűnik, az előtte álló zöld levél megmarad.
        win = Img(2, 1, bytearray([5, 253, 3, 255, 59, 208, 32, 255]))
        kw = key_green(win, strict=True)
        ok(kw.px[3] == 0 and kw.px[7] == 255, "ablak: az üveg átlátszó, a zöld levél tömör marad")
        ok(st["fulke_l1_belso"] == "ok", "zöld ablak kulcsolva")
        b = read_png(os.path.join(tmp, "art/rp/env/fulke/fulke_l1_belso.png"))
        ok(b.get(48, 25)[3] == 0 and b.get(2, 2)[3] == 255, "az ablak átlátszó, a fal tömör")
        ok(st["fulke_l0_kint"] == "ok" and items["fulke_l0_kint"]["region"] == [0, 5, 96, 54], "16:9 kivágási régió a manifestben")
        ok(st["bodone_alak"] == "pending_cutout", "alfa és zöld nélkül: kivágásra vár")
        ok(rep["unknown"] == ["veletlen.png"], "ismeretlen fájlnév jelezve")
        ok(os.path.exists(os.path.join(inbox, "veletlen.png")) and os.path.exists(os.path.join(inbox, "mirko.png")),
           "a hibás és az ismeretlen kép az inboxban marad")
        ok(st["kovacs_lap"] == "missing", "hiányzó kép: missing")
        ok(rep["manifest"]["counts"]["ok"] == 5, "a manifest számlálói (5 kész)")
        ok(os.path.exists(os.path.join(inbox, ".gdignore")), "az inbox .gdignore-t kap")
        # Másodszori futás: a kész kép megmarad, az imported dátum stabil.
        rep2 = run(tmp, use_cutout=False, quiet=True)
        ok(rep2["manifest"]["items"]["kovacs_szaraz"]["status"] == "ok", "újrafuttatás után is kész")
        ok(normalize("B06_Kovács_Száraz.PNG") == "b06_kovacs_szaraz" and match("B06_kovacs_szaraz.png", its)["id"] == "B06",
           "azonosító-előtag és ékezet kezelése")

    print("\n" + ("MINDEN RENDBEN" if not failed else f"{len(failed)} HIBA"))
    return 0 if not failed else 1


def main(argv: list[str]) -> int:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(errors="replace")
    if "--check" in argv:
        return self_test()
    rep = run(ROOT, dry="--dry-run" in argv)
    return 1 if rep["invalid"] else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
