#!/usr/bin/env python3
"""A fülke újrafestése vázlatból (SDXL-Turbo img2img): egységes perspektíva.
A geometriát (bal fal az enyészpont felé, rajta az ajtó, előttünk egy nagy asztal a tárgyakkal)
ez a szkript rajzolja meg; a festő csak befesti, kis erősséggel. Az ablakfal érintetlen marad.

Használat:
  paint_booth.py sketch <ki.png>                  – csak a vázlat
  paint_booth.py paint <ki_előtag> <erősség> seed…  – vázlat + festés, seedenként egy kép
A koordináták (ajtó, tárgyak) a GEOM szótárban: a játék (booth_env.gd, desk.gd) ugyanezeket használja,
a data/booth_layout.json-ba is kiírja őket."""
import json, sys, random
from PIL import Image, ImageDraw, ImageFilter, ImageChops

W, H = 1280, 720
VP = (700.0, 300.0)            # enyészpont (az ablak közepe táján)
CORNER_X = 232.0               # a bal fal és a hátsó (ablakos) fal sarka
CORNER_FLOOR, CORNER_CEIL = 500.0, 18.0


def toward_vp(x0, y0, x):
    """Az (x0, y0) pontból az enyészpont felé futó egyenes y-ja x-nél."""
    return y0 + (VP[1] - y0) * (x - x0) / (VP[0] - x0)


def floor_y(x):   # padló–bal fal vonal
    return CORNER_FLOOR + (CORNER_FLOOR - VP[1]) * (CORNER_X - x) / (VP[0] - CORNER_X)


def ceil_y(x):    # mennyezet–bal fal vonal
    return CORNER_CEIL - (VP[1] - CORNER_CEIL) * (CORNER_X - x) / (VP[0] - CORNER_X)


def door_quad(x0=44.0, x1=188.0, frac=0.70):
    """Ajtó a bal falon: a falmagasság `frac` részéig ér, az alja a padló vonalán."""
    def top(x):
        return floor_y(x) - frac * (floor_y(x) - ceil_y(x))
    return [(x0, top(x0)), (x1, top(x1)), (x1, floor_y(x1)), (x0, floor_y(x0))]


DESK = {  # az asztallap: hátsó él a párkány alatt, első él lent; az első lap (frontlap) alatta
    "back_y": 446.0, "front_y": 652.0, "back_x0": 300.0, "front_x0": 236.0,
}

# a tárgyak az asztalon (koppintási terület = a téglalap): x, y, w, h
PROPS = {
    "kartotek":   (318, 452, 104, 60),
    "radio":      (846, 432, 118, 92),
    "envelope":   (986, 470, 96, 44),
    "documents":  (300, 540, 150, 92),
    "uv":         (470, 506, 70, 86),
    "flashlight": (452, 600, 118, 40),
    "diary":      (596, 534, 108, 82),
    "questions":  (720, 548, 132, 90),
    "stamp_let_in":  (1002, 524, 50, 96),
    "stamp_return":  (1060, 524, 50, 96),
    "stamp_isolate": (1118, 524, 50, 96),
    "inkpad":     (1000, 612, 172, 34),
}
HEATER = (126, 520, 96, 110)   # a kályha a padlón, az ajtó és az asztal között


def geom():
    return {"vp": VP, "door_quad": door_quad(), "keyhole": _keyhole(), "desk": DESK,
            "props": PROPS, "heater": HEATER}


def _keyhole():
    q = door_quad()
    # a kilincs a távoli (jobb) él közelében, kb. a magasság 55%-án
    x = q[1][0] - 18
    y = q[1][1] + (q[2][1] - q[1][1]) * 0.55
    return (x, y)


def shade(img, poly, col, grad=0.0, vertical=True, noise=6):
    """Kitöltés enyhe színátmenettel és zajjal (hogy a festőnek legyen anyaga)."""
    xs = [p[0] for p in poly]; ys = [p[1] for p in poly]
    bx0, by0, bx1, by1 = int(min(xs)), int(min(ys)), int(max(xs)) + 1, int(max(ys)) + 1
    w, h = max(bx1 - bx0, 1), max(by1 - by0, 1)
    tile = Image.new("RGB", (w, h))
    px = tile.load()
    rnd = random.Random(int(bx0 * 7 + by0))
    for yy in range(h):
        for xx in range(w):
            t = (yy / h) if vertical else (xx / w)
            k = 1.0 + grad * (t - 0.5)
            n = rnd.randint(-noise, noise)
            px[xx, yy] = tuple(max(0, min(255, int(c * k) + n)) for c in col)
    m = Image.new("L", img.size, 0)
    ImageDraw.Draw(m).polygon(poly, fill=255)
    layer = Image.new("RGB", img.size)
    layer.paste(tile, (bx0, by0))
    img.paste(layer, (0, 0), m)
    return m


def sketch(base):
    img = base.copy()
    d = ImageDraw.Draw(img)
    changed = Image.new("L", (W, H), 0)
    INK = (22, 24, 18)

    # bal fal (az enyészpont felé fut), padló, mennyezet-csík
    wall = [(0, ceil_y(0)), (CORNER_X, CORNER_CEIL), (CORNER_X, CORNER_FLOOR), (0, floor_y(0))]
    changed = ImageChops.lighter(changed, shade(img, wall, (92, 116, 62), grad=-0.35))
    floor = [(0, floor_y(0)), (CORNER_X, CORNER_FLOOR), (W, CORNER_FLOOR), (W, H), (0, H)]
    changed = ImageChops.lighter(changed, shade(img, floor, (70, 48, 32), grad=0.4))
    # padlódeszkák az enyészpontba
    for i in range(-6, 14):
        x_near = i * 110.0
        d.line([(x_near, H), (VP[0] + (x_near - VP[0]) * (CORNER_FLOOR - VP[1]) / (H - VP[1]), CORNER_FLOOR)], fill=(48, 32, 22), width=2)
    d.line([(CORNER_X, CORNER_CEIL), (CORNER_X, CORNER_FLOOR)], fill=INK, width=4)
    d.line([(0, floor_y(0)), (CORNER_X, CORNER_FLOOR)], fill=INK, width=4)
    # lábazat a fal alján
    d.polygon([(0, floor_y(0)), (CORNER_X, CORNER_FLOOR), (CORNER_X, CORNER_FLOOR - 12), (0, floor_y(0) - 18)], fill=(52, 64, 36))

    # az ajtó: tok (vastag, a belső élén árnyék), lap, küszöb, kilincs, kémlelőnyílás
    q = door_quad()
    frame = [(q[0][0] - 12, q[0][1] - 14), (q[1][0] + 9, q[1][1] - 11), (q[2][0] + 9, q[2][1] + 2), (q[3][0] - 12, q[3][1] + 3)]
    shade(img, frame, (58, 44, 30), grad=-0.2)
    shade(img, q, (40, 62, 34), grad=-0.3, vertical=False)
    # a tok belső mélysége: keskeny sötét csík a közeli (bal) oldalon és felül
    d.polygon([q[0], (q[0][0] + 10, q[0][1] + 6), (q[3][0] + 10, q[3][1] - 4), q[3]], fill=(18, 20, 14))
    d.polygon([q[0], q[1], (q[1][0] - 2, q[1][1] + 7), (q[0][0] + 10, q[0][1] + 8)], fill=(20, 22, 16))
    # betétmezők a lapon (perspektivikusan)
    def lerp(a, b, t):
        return (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t)
    for (t0, t1) in [(0.08, 0.45), (0.53, 0.92)]:
        tl = lerp(lerp(q[0], q[3], t0), lerp(q[1], q[2], t0), 0.18)
        tr = lerp(lerp(q[0], q[3], t0), lerp(q[1], q[2], t0), 0.82)
        br = lerp(lerp(q[0], q[3], t1), lerp(q[1], q[2], t1), 0.82)
        bl = lerp(lerp(q[0], q[3], t1), lerp(q[1], q[2], t1), 0.18)
        d.polygon([tl, tr, br, bl], outline=(26, 38, 22), width=3)
    d.line(frame + [frame[0]], fill=INK, width=4)
    d.line(q + [q[0]], fill=INK, width=3)
    kx, ky = _keyhole()
    d.ellipse([kx - 7, ky - 7, kx + 7, ky + 7], fill=(150, 120, 50), outline=INK, width=2)
    d.rectangle([kx - 2, ky + 12, kx + 2, ky + 22], fill=(15, 15, 12))
    px_, py_ = lerp(lerp(q[0], q[3], 0.3), lerp(q[1], q[2], 0.3), 0.5)
    d.ellipse([px_ - 5, py_ - 5, px_ + 5, py_ + 5], fill=(120, 100, 50), outline=INK, width=2)
    changed = ImageChops.lighter(changed, _poly_mask(frame, 6))

    # fogas az ajtó mellett (a menü cédulája ide kerül)
    d.line([(204, 240), (224, 236)], fill=INK, width=5)
    d.ellipse([214, 230, 226, 242], fill=(140, 110, 50))

    # a kályha a padlón
    hx, hy, hw, hh = HEATER
    shade(img, [(hx, hy + 12), (hx + hw, hy + 8), (hx + hw, hy + hh), (hx, hy + hh + 4)], (78, 60, 38), grad=-0.3, vertical=False)
    d.ellipse([hx + 4, hy, hx + hw - 4, hy + 24], fill=(60, 46, 30), outline=INK, width=3)
    d.rectangle([hx + 26, hy + 46, hx + hw - 26, hy + 76], fill=(210, 130, 40), outline=INK, width=3)
    d.line([(hx, hy + 12), (hx, hy + hh + 4), (hx + hw, hy + hh), (hx + hw, hy + 8)], fill=INK, width=3)

    # az asztal: lap (mélybe fut), első lap, bal oldallap
    by, fy, bx0, fx0 = DESK["back_y"], DESK["front_y"], DESK["back_x0"], DESK["front_x0"]
    top = [(bx0, by), (W, by), (W, fy), (fx0, fy)]
    changed = ImageChops.lighter(changed, shade(img, top, (112, 82, 50), grad=0.35))
    front = [(fx0, fy), (W, fy), (W, H), (fx0, H)]
    changed = ImageChops.lighter(changed, shade(img, front, (66, 46, 28), grad=-0.2))
    side = [(bx0, by), (fx0, fy), (fx0, H), (bx0 + 4, by + 150)]
    changed = ImageChops.lighter(changed, shade(img, side, (52, 36, 22)))
    for i in range(1, 7):   # deszkaerezet a lapon
        y = by + (fy - by) * (i / 7.0) ** 1.3
        x0 = bx0 + (fx0 - bx0) * (y - by) / (fy - by)
        d.line([(x0, y), (W, y)], fill=(92, 66, 40), width=2)
    d.line(top + [top[0]], fill=INK, width=4)
    d.line([(fx0, fy), (fx0, H)], fill=INK, width=4)
    for x in (480, 760, 1040):  # fiókok az első lapon
        d.rectangle([x, fy + 16, x + 200, H - 8], outline=(36, 24, 14), width=3)
        d.rectangle([x + 88, fy + 34, x + 112, fy + 42], fill=(140, 110, 50))

    # tárgyak az asztalon (egyszerű, de árnyékolt formák; balról jön a fény)
    def shadow(r, dx=10, dy=6):
        x, y, w, h = r
        d.polygon([(x + dx, y + h), (x + w + dx, y + h), (x + w + dx * 1.6, y + h + dy), (x + dx * 1.6, y + h + dy)], fill=(58, 40, 24))

    def box(r, col, top_col=None, depth=10):
        x, y, w, h = r
        shadow(r)
        d.polygon([(x, y + depth), (x + w, y + depth), (x + w, y + h), (x, y + h)], fill=col, outline=INK, width=3)
        d.polygon([(x + 6, y), (x + w - 6, y), (x + w, y + depth), (x, y + depth)], fill=top_col or tuple(min(255, c + 30) for c in col), outline=INK, width=3)

    x, y, w, h = PROPS["documents"]   # barna dosszié, rajta madzag és egy kilógó lap
    shadow(PROPS["documents"])
    d.polygon([(x + 14, y), (x + w, y + 6), (x + w - 12, y + h), (x, y + h - 6)], fill=(176, 146, 92), outline=INK, width=3)
    d.polygon([(x + 30, y - 6), (x + w - 20, y - 2), (x + w - 26, y + 12), (x + 26, y + 8)], fill=(222, 214, 186), outline=INK, width=2)
    d.line([(x + w * 0.5, y + 3), (x + w * 0.45, y + h - 3)], fill=(60, 40, 20), width=3)
    x, y, w, h = PROPS["uv"]          # UV-lámpa: talp, nyak, lila búra
    shadow(PROPS["uv"])
    d.rectangle([x + 8, y + h - 18, x + w - 8, y + h], fill=(40, 40, 38), outline=INK, width=3)
    d.rectangle([x + w / 2 - 6, y + 34, x + w / 2 + 6, y + h - 18], fill=(70, 70, 66), outline=INK, width=2)
    d.ellipse([x + 10, y, x + w - 10, y + 44], fill=(120, 70, 160), outline=INK, width=3)
    x, y, w, h = PROPS["diary"]       # Vida kopott notesze (fekete, gumiszalaggal)
    shadow(PROPS["diary"])
    d.polygon([(x + 10, y), (x + w, y + 8), (x + w - 8, y + h), (x, y + h - 8)], fill=(34, 32, 28), outline=INK, width=3)
    d.line([(x + w * 0.75, y + 6), (x + w * 0.70, y + h - 2)], fill=(120, 40, 30), width=4)
    x, y, w, h = PROPS["questions"]   # jegyzettömb ceruzával
    shadow(PROPS["questions"])
    d.polygon([(x + 8, y), (x + w, y + 4), (x + w - 6, y + h), (x, y + h - 4)], fill=(226, 220, 194), outline=INK, width=3)
    for i in range(1, 7):
        yy = y + 10 + i * 11
        d.line([(x + 12, yy), (x + w - 12, yy + 2)], fill=(120, 140, 170), width=1)
    d.line([(x + 20, y + h + 6), (x + w + 10, y + 30)], fill=(200, 160, 50), width=7)
    x, y, w, h = PROPS["radio"]       # rádió a hátsó élen
    box(PROPS["radio"], (96, 70, 44))
    d.ellipse([x + 12, y + 24, x + 56, y + 68], fill=(200, 180, 120), outline=INK, width=3)
    d.rectangle([x + 64, y + 26, x + w - 12, y + 66], fill=(50, 40, 30), outline=INK, width=2)
    x, y, w, h = PROPS["envelope"]    # boríték
    d.polygon([(x, y + 6), (x + w, y), (x + w + 4, y + h - 4), (x + 4, y + h)], fill=(214, 200, 166), outline=INK, width=2)
    d.line([(x, y + 6), (x + w / 2, y + h / 2 + 2), (x + w, y)], fill=INK, width=2)
    x, y, w, h = PROPS["inkpad"]      # tintapárna és a bélyegzőtartó
    d.polygon([(x, y), (x + w, y), (x + w + 6, y + h), (x - 4, y + h)], fill=(40, 30, 26), outline=INK, width=3)
    d.rectangle([x + 10, y + 6, x + w - 10, y + h - 6], fill=(70, 30, 30))
    rack = (996, 600, 180, 16)
    d.rectangle([rack[0], rack[1], rack[0] + rack[2], rack[1] + rack[3]], fill=(90, 64, 40), outline=INK, width=3)
    for k, col in (("stamp_let_in", (60, 110, 50)), ("stamp_return", (150, 40, 32)), ("stamp_isolate", (30, 30, 30))):
        x, y, w, h = PROPS[k]
        d.ellipse([x + 9, y, x + w - 9, y + 30], fill=col, outline=INK, width=3)          # gomb
        d.rectangle([x + w / 2 - 7, y + 26, x + w / 2 + 7, y + h - 26], fill=col, outline=INK, width=2)  # nyél
        d.rectangle([x + 4, y + h - 28, x + w - 4, y + h - 8], fill=(60, 44, 30), outline=INK, width=3)  # talp
    return img, changed


def _poly_mask(poly, grow):
    m = Image.new("L", (W, H), 0)
    ImageDraw.Draw(m).polygon(poly, fill=255)
    return m.filter(ImageFilter.MaxFilter(grow * 2 + 1))


def base_image():
    # a régi (lapos ajtós) belső tér az alap: az ablakfalat és a palettát adja
    return Image.open("art/env/interior_v1.png").convert("RGB")


def paint(sk, changed, strength, seed):
    import torch
    from diffusers import AutoPipelineForImage2Image
    torch.set_num_threads(4)
    pipe = AutoPipelineForImage2Image.from_pretrained("stabilityai/sdxl-turbo", torch_dtype=torch.bfloat16, variant="fp16")
    pipe.set_progress_bar_config(disable=True)
    prompt = ("dark muted gouache painting, thick ink outlines, interior of a small 1970s border guard booth at night, "
              "green painted side wall with a padded dark green door, wooden plank floor, a large worn wooden desk in the "
              "foreground with a cardboard folder, a black notebook, a notepad and pencil, rubber stamps on a rack, an ink "
              "pad, an old radio, folk horror, flat perspective drawing, consistent lighting from the left")
    g = torch.Generator().manual_seed(seed)
    small = sk.resize((1024, 576), Image.LANCZOS)
    steps = max(2, int(round(2 / strength)))  # turbo: steps*strength >= 1
    out = pipe(prompt=prompt, image=small, num_inference_steps=steps, strength=strength, guidance_scale=0.0,
               generator=g).images[0].resize((W, H), Image.LANCZOS)
    # csak a megváltozott részeket vesszük át (puha maszkkal); az ablakfal az eredeti marad
    m = changed.filter(ImageFilter.GaussianBlur(10))
    res = sk.copy()
    res.paste(out, (0, 0), m)
    return res


if __name__ == "__main__":
    json.dump(geom(), open("data/booth_layout.json", "w"), indent=1)
    base = base_image()
    sk, changed = sketch(base)
    if sys.argv[1] == "unlock":
        pass
    elif sys.argv[1] == "sketch":
        sk.save(sys.argv[2])
        changed.save(sys.argv[2].replace(".png", "_mask.png"))
    else:
        prefix, strength = sys.argv[2], float(sys.argv[3])
        for s in map(int, sys.argv[4:]):
            paint(sk, changed, strength, s).save("%s_%d.png" % (prefix, s))
            print("ok", s, flush=True)


def _shape_masks():
    """A feloldható tárgyak vázlata és alakmaszkja (a festett asztalon)."""
    INK = (22, 24, 18)
    out = {}
    m = Image.new("L", (W, H), 0)
    x, y, w, h = PROPS["kartotek"]
    out["kartotek"] = ([(x, y + 14), (x + w, y + 14), (x + w, y + h), (x, y + h)], [(x + 8, y), (x + w - 8, y), (x + w, y + 14), (x, y + 14)])
    x, y, w, h = PROPS["flashlight"]
    out["flashlight"] = ([(x, y + 8), (x + w - 30, y + 4), (x + w - 30, y + h - 6), (x, y + h - 10)], [(x + w - 30, y), (x + w, y - 2), (x + w, y + h), (x + w - 30, y + h - 2)])
    return out


def unlockables(base_path, seed):
    """A zseblámpát és a kartotékot ugyanabba a festésbe festi, és puha maszkkal kivágja."""
    base = Image.open(base_path).convert("RGB")
    img = base.copy()
    d = ImageDraw.Draw(img)
    INK = (22, 24, 18)
    sh = _shape_masks()
    body, top = sh["kartotek"]
    d.polygon([(p[0] + 10, p[1] + 6) for p in body], fill=(58, 40, 24))
    d.polygon(body, fill=(88, 96, 70), outline=INK, width=3)
    d.polygon(top, fill=(214, 206, 176), outline=INK, width=3)
    for i in range(1, 6):
        xx = top[0][0] + i * 15
        d.line([(xx, top[0][1] + 2), (xx - 2, top[2][1] - 2)], fill=(150, 140, 110), width=2)
    x, y, w, h = PROPS["kartotek"]
    d.rectangle([x + w / 2 - 10, y + 30, x + w / 2 + 10, y + 38], fill=(150, 120, 50), outline=INK, width=1)
    body, head = sh["flashlight"]
    d.polygon([(p[0] + 8, p[1] + 6) for p in body + head], fill=(58, 40, 24))
    d.polygon(body, fill=(60, 80, 56), outline=INK, width=3)
    d.polygon(head, fill=(150, 140, 110), outline=INK, width=3)
    d.ellipse([head[1][0] - 6, head[1][1] + 4, head[1][0] + 6, head[2][1] - 4], fill=(230, 220, 160), outline=INK, width=2)
    mask = Image.new("L", (W, H), 0)
    md = ImageDraw.Draw(mask)
    for n in ("kartotek", "flashlight"):
        for poly in sh[n]:
            md.polygon(poly, fill=255)
    mask = mask.filter(ImageFilter.MaxFilter(13)).filter(ImageFilter.GaussianBlur(4))
    painted = paint(img, mask, 0.45, seed)
    for n in ("kartotek", "flashlight"):
        x, y, w, h = PROPS[n]
        box = (x - 12, y - 12, x + w + 12, y + h + 12)
        crop = painted.crop(box).convert("RGBA")
        crop.putalpha(mask.crop(box))
        crop.save("art/props/desk_%s.png" % n)


def stamp_crops(painted_path):
    """A festett bélyegzők kivágva (a kézben lévő bélyegző képe)."""
    painted = Image.open(painted_path).convert("RGB")
    for k in ("stamp_let_in", "stamp_return", "stamp_isolate"):
        x, y, w, h = PROPS[k]
        m = Image.new("L", (W, H), 0)
        md = ImageDraw.Draw(m)
        md.ellipse([x + 9, y, x + w - 9, y + 30], fill=255)
        md.rectangle([x + w / 2 - 8, y + 24, x + w / 2 + 8, y + h - 26], fill=255)
        md.rectangle([x + 3, y + h - 29, x + w - 3, y + h - 7], fill=255)
        m = m.filter(ImageFilter.MaxFilter(5)).filter(ImageFilter.GaussianBlur(1.2))
        box = (x - 4, y - 4, x + w + 4, y + h)
        crop = painted.crop(box).convert("RGBA")
        crop.putalpha(m.crop(box))
        crop.save("art/props/desk_%s.png" % k)


if __name__ == "__main__" and sys.argv[1] == "unlock":
    unlockables(sys.argv[2], int(sys.argv[3]))
    stamp_crops(sys.argv[2])
    print("ok")
