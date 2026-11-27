#!/usr/bin/env python3
"""Az Ellenőr ajtaját a fülke bal falába festi (SDXL-Turbo inpainting), hogy a fal
fényével, színével és perspektívájával egyezzen. Kimenet: art/env/interior_door_<seed>.png (1280x720)."""
import sys, torch
from PIL import Image, ImageDraw, ImageFilter
from diffusers import AutoPipelineForInpainting

src = Image.open("art/env/interior_source.png").convert("RGB")
bx, by = int(src.width * 0.025), int(src.height * 0.03)
full = src.crop((bx, by, src.width - bx, src.height - by)).resize((1280, 720), Image.LANCZOS)
# munkaterület: bal sáv, 384x576 → 512x768
box = (0, 40, 384, 616)
crop = full.crop(box).resize((512, 768), Image.LANCZOS)
sx, sy = 512 / 384, 768 / 576
# ajtó-maszk a falon (perspektivikus négyszög, a munkaterület koordinátáiban)
quad = [(40, 70), (180, 105), (180, 500), (40, 515)]
mask = Image.new("L", crop.size, 0)
ImageDraw.Draw(mask).polygon([(x * sx, (y) * sy) for x, y in quad], fill=255)
mask = mask.filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.GaussianBlur(6))
torch.set_num_threads(4)
pipe = AutoPipelineForInpainting.from_pretrained("stabilityai/sdxl-turbo", torch_dtype=torch.bfloat16, variant="fp16")
pipe.set_progress_bar_config(disable=True)
prompt = ("dark muted gouache painting, thick ink outlines, a closed dark padded leather door set into the green "
          "side wall, seen at an angle in perspective, brass studs, small peephole, dim light, folk horror 1970s")
for seed in map(int, sys.argv[1:] or ["3"]):
    g = torch.Generator().manual_seed(seed)
    out = pipe(prompt=prompt, image=crop, mask_image=mask, num_inference_steps=4, strength=0.95,
               guidance_scale=0.0, generator=g, width=512, height=768).images[0]
    res = full.copy()
    res.paste(out.resize((384, 576), Image.LANCZOS), (box[0], box[1]))
    res.save(f"art/env/interior_door_{seed}.png")
    print("ok", seed, flush=True)
