# Képgenerálás

Eszköz: `tools/sd_gen.py` – SDXL-Turbo, CPU-n, 4 lépés, guidance 0 (ingyenes, helyben fut; a modellt a Hugging Face-ről tölti le).

**Közös stílus-előtag:** `dark muted gouache painting, desaturated grey-green, dim, thick ink outlines, brush strokes, folk horror, 1970s`
**Negatív prompt:** `text, watermark, logo, signature, photo, 3d render, neon, saturated, bright colors, anime, blurry, close-up, border, frame, poster, signature`

| Kép | Prompt | Seed | Méret |
|---|---|---|---|
| Karakterek | `upper body of <a karakter "prompt" mezője a data/characters.json-ban> standing at night, plain dark background` | 7 vagy 13 (lásd lent) | 576×768 |
| `env/interior.png` | `first person view from a chair inside a small guard booth, one large window straight ahead in the middle of the wall, foggy night outside, walls with papers on both sides, desk edge at the bottom` → `tools/make_interior.py env/interior_source.png 292 58 1232 424 0.2` | 8 | 1024×576 |
| `env/outside.jpg` | `night view of a muddy border crossing in thick fog, red and white barrier pole, lonely street lamp, reeds, river, no people` | 5 | 1024×576 |
| `props/*` | `<tárgy>, isolated on plain white background`, majd `rembg` (u2net) háttér-eltávolítás | 4 / 17 | 640×512 |

Kiválasztott seedek: halász 7 (korábbi prompt), kardos 13, tücsök 7, varga 13, bárány 13, novák 7, rozi 13, kerekes 13, fehér 7, menyasszony 13, pap 7, szentes 7, vida 21 (sapka nélküli prompt), gyuri 7, postás 7, kórus 7, tóth 13, zöld kabátos 21 (arc nélküli prompt), lukács 7, anya 13.
