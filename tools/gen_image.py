#!/usr/bin/env python3
"""Ingyenes AI-kép generálás (Pollinations.ai) újrapróbálással.
Használat: gen_image.py <kimenet.jpg> <szélesség> <magasság> <seed> "<prompt>"
A közös stílus-előtagot automatikusan hozzáfűzi."""
import sys, time, urllib.parse, urllib.request

STYLE = ("muted painted gouache illustration, desaturated green-grey palette, "
         "thick dark outlines, subtle paper texture, slightly unsettling proportions, "
         "1970s Eastern European rural border post, quiet horror atmosphere, no text, no watermark")

def main():
    out, w, h, seed, prompt = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4], sys.argv[5]
    q = urllib.parse.quote(f"{prompt}, {STYLE}")
    url = f"https://image.pollinations.ai/prompt/{q}?width={w}&height={h}&seed={seed}&nologo=true"
    for attempt in range(12):
        try:
            with urllib.request.urlopen(url, timeout=180) as r:
                data = r.read()
            if data[:3] == b"\xff\xd8\xff" or data[:4] == b"\x89PNG":
                open(out, "wb").write(data)
                print("ok", out, len(data))
                return
            print("nem kép:", data[:120])
        except Exception as e:
            print("hiba:", str(e)[:120])
        time.sleep(12 + attempt * 4)
    sys.exit(1)

main()
