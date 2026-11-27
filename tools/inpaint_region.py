#!/usr/bin/env python3
"""A belső tér egy részletének átfestése (SDXL-Turbo inpainting).
Használat: inpaint_region.py <be.png> <ki_előtag> "<prompt>" x0 y0 x1 y1 seed...
A munkaterület a téglalapot körülvevő 384x384-es (vagy nagyobb) négyzet."""
import sys, torch
from PIL import Image, ImageDraw, ImageFilter
from diffusers import AutoPipelineForInpainting

src, prefix, prompt = sys.argv[1], sys.argv[2], sys.argv[3]
x0, y0, x1, y1 = map(int, sys.argv[4:8])
seeds = list(map(int, sys.argv[8:])) or [1]
full = Image.open(src).convert("RGB")
size = max(384, x1 - x0 + 64, y1 - y0 + 64)
cx, cy = (x0 + x1) // 2, (y0 + y1) // 2
bx0 = min(max(cx - size // 2, 0), full.width - size)
by0 = min(max(cy - size // 2, 0), full.height - size)
box = (bx0, by0, bx0 + size, by0 + size)
crop = full.crop(box).resize((512, 512), Image.LANCZOS)
k = 512 / size
mask = Image.new("L", (512, 512), 0)
ImageDraw.Draw(mask).rectangle([(x0 - bx0) * k, (y0 - by0) * k, (x1 - bx0) * k, (y1 - by0) * k], fill=255)
mask = mask.filter(ImageFilter.GaussianBlur(8))
torch.set_num_threads(4)
pipe = AutoPipelineForInpainting.from_pretrained("stabilityai/sdxl-turbo", torch_dtype=torch.bfloat16, variant="fp16")
pipe.set_progress_bar_config(disable=True)
style = "dark muted gouache painting, thick ink outlines, dim, folk horror 1970s, "
for s in seeds:
    out = pipe(prompt=style + prompt, image=crop, mask_image=mask, num_inference_steps=4, strength=0.95,
               guidance_scale=0.0, generator=torch.Generator().manual_seed(s), width=512, height=512).images[0]
    res = full.copy()
    res.paste(out.resize((size, size), Image.LANCZOS), box[:2])
    res.save(f"{prefix}_{s}.png")
    print("ok", s, flush=True)
