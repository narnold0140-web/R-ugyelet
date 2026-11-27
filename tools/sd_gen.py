#!/usr/bin/env python3
"""Helyi, ingyenes AI-kép generálás (SDXL-Turbo, CPU).
Használat: sd_gen.py <jobs.json>   – jobs: [{"out":..., "prompt":..., "w":..,"h":..,"seed":..}]
A közös stílus-előtagot automatikusan hozzáfűzi."""
import json, sys, time, torch
from diffusers import AutoPipelineForText2Image

STYLE = ("dark muted gouache painting, desaturated grey-green, dim, thick ink outlines, "
         "brush strokes, folk horror, 1970s")
NEG = "text, watermark, logo, signature, photo, 3d render, neon, saturated, bright colors, anime, blurry, close-up, border, frame, poster, signature"

torch.set_num_threads(4)
pipe = AutoPipelineForText2Image.from_pretrained("stabilityai/sdxl-turbo", torch_dtype=torch.bfloat16, variant="fp16")
pipe.set_progress_bar_config(disable=True)
jobs = json.load(open(sys.argv[1]))
for j in jobs:
    t = time.time()
    g = torch.Generator().manual_seed(j.get("seed", 1))
    img = pipe(prompt=f"{STYLE}, {j['prompt']}", negative_prompt=NEG, num_inference_steps=j.get("steps", 4),
               guidance_scale=0.0, width=j.get("w", 512), height=j.get("h", 512), generator=g).images[0]
    img.save(j["out"])
    print(f"ok {j['out']} {time.time()-t:.0f}s", flush=True)
