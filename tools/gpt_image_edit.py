#!/usr/bin/env python3
"""Képszerkesztés OpenAI gpt-image-1-gyel (images/edits).
A 16:9-es képet 3:2-re pótolja (a modell 1536x1024-et ad), szerkeszti, majd visszavágja 1280x720-ra.
Kulcs: OPENAI_API_KEY környezeti változó, vagy a környezet hálózati titka (api.openai.com, Authorization).

Használat: gpt_image_edit.py <be.png> <ki.png> "<utasítás>" [maszk.png]
A maszk (opcionális): ugyanakkora kép, ahol az átlátszó rész szerkeszthető."""
import base64, io, json, os, sys, urllib.request, uuid
from PIL import Image

src, out, prompt = sys.argv[1], sys.argv[2], sys.argv[3]
mask_path = sys.argv[4] if len(sys.argv) > 4 else None
W, H = 1280, 720
PW, PH = 1536, 1024
scale = PW / W                       # 1.2 → 1536x864, fent-lent 80 px pótlás
pad_top = (PH - int(H * scale)) // 2


def to_canvas(im, fill):
    im = im.resize((PW, int(H * scale)), Image.LANCZOS)
    c = Image.new(im.mode, (PW, PH), fill)
    c.paste(im, (0, pad_top))
    return c


def png_bytes(im):
    b = io.BytesIO()
    im.save(b, "PNG")
    return b.getvalue()


img = to_canvas(Image.open(src).convert("RGBA"), (20, 24, 18, 255))
parts = [("image[]", "booth.png", png_bytes(img))]
if mask_path:
    m = to_canvas(Image.open(mask_path).convert("RGBA"), (0, 0, 0, 255))
    parts.append(("mask", "mask.png", png_bytes(m)))
fields = {"model": "gpt-image-1", "prompt": prompt, "size": f"{PW}x{PH}", "quality": "high", "n": "1"}

boundary = uuid.uuid4().hex
body = io.BytesIO()
for k, v in fields.items():
    body.write(f"--{boundary}\r\nContent-Disposition: form-data; name=\"{k}\"\r\n\r\n{v}\r\n".encode())
for name, fn, data in parts:
    body.write(f"--{boundary}\r\nContent-Disposition: form-data; name=\"{name}\"; filename=\"{fn}\"\r\n"
               f"Content-Type: image/png\r\n\r\n".encode())
    body.write(data)
    body.write(b"\r\n")
body.write(f"--{boundary}--\r\n".encode())

req = urllib.request.Request("https://api.openai.com/v1/images/edits", data=body.getvalue(), method="POST")
req.add_header("Content-Type", f"multipart/form-data; boundary={boundary}")
if os.environ.get("OPENAI_API_KEY"):
    req.add_header("Authorization", "Bearer " + os.environ["OPENAI_API_KEY"])
try:
    with urllib.request.urlopen(req, timeout=600) as r:
        res = json.load(r)
except urllib.error.HTTPError as e:
    print("HTTP", e.code, e.read().decode()[:500])
    sys.exit(1)
raw = Image.open(io.BytesIO(base64.b64decode(res["data"][0]["b64_json"]))).convert("RGB")
raw.save(out.replace(".png", "_raw.png"))
crop = raw.crop((0, pad_top, PW, pad_top + int(H * scale))).resize((W, H), Image.LANCZOS)
crop.save(out)
print("ok", out, res.get("usage", ""))
