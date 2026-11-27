#!/usr/bin/env python3
"""Hangulati zene (OST) generálása helyben, ingyenesen: Meta MusicGen (small), CPU.
FIGYELEM: a MusicGen modellsúlyok licence CC-BY-NC 4.0 (nem kereskedelmi).
Használat: music_gen.py [csak_ezt_az_id-t]"""
import sys, time, numpy as np, soundfile as sf, torch
from transformers import AutoProcessor, MusicgenForConditionalGeneration

BASE = "slow dark ambient, eastern european folk horror, no drums, foggy night, "
TRACKS = {
    "menu": "lonely distant accordion melody over a low drone, melancholic, cold wind",
    "night_1": "soft drizzle, sparse cimbalom notes, uneasy low strings, quiet",
    "night_2": "dull hum of a lamp, sparse plucked zither, uneasy, slow pulse",
    "night_3": "heavy rain, deep cello drone, distant metallic creaks, dread",
    "night_4": "rain, dissonant strings, slow heartbeat bass, tense, suspense",
    "night_5": "falling snow, fragile music box melody, cold glassy pads, sad",
    "night_6": "oppressive silence, sub bass drone, faint radio static, unsettling",
    "night_7": "almost silent, very low drone, ticking stopped, dread, minimal",
    "letter": "gentle sad folk lullaby on solo violin, warm but lonely, mother",
    "end_hajnal": "dawn, slow hopeful but uncertain strings, birds, fragile",
    "end_kicserelt_falu": "warped cheerful village folk song played too slowly, wrong, eerie",
    "end_kod": "swelling choir of whispers, deep drone, fog, overwhelming",
    "end_uj_ellenor": "cold mechanical teleprinter rhythm, low organ drone, bureaucratic dread",
    "end_anya": "tender solo violin and accordion, bittersweet, warm, quiet relief",
}
only = sys.argv[1] if len(sys.argv) > 1 else None
torch.set_num_threads(4)
proc = AutoProcessor.from_pretrained("facebook/musicgen-small")
model = MusicgenForConditionalGeneration.from_pretrained("facebook/musicgen-small")
sr = model.config.audio_encoder.sampling_rate
for tid, desc in TRACKS.items():
    if only and tid != only:
        continue
    t = time.time()
    torch.manual_seed(1978)
    inp = proc(text=[BASE + desc], padding=True, return_tensors="pt")
    audio = model.generate(**inp, do_sample=True, guidance_scale=3.0, max_new_tokens=1500)[0, 0].numpy()
    # lágy be- és kiúsztatás, hogy hurokban se kattanjon
    n = int(sr * 1.5)
    audio[:n] *= np.linspace(0, 1, n)
    audio[-n:] *= np.linspace(1, 0, n)
    audio = audio / max(1e-6, np.abs(audio).max()) * 0.8
    sf.write(f"audio/music/{tid}.ogg", audio, sr, format="OGG", subtype="VORBIS")
    print(f"ok {tid} {len(audio)/sr:.0f}s {time.time()-t:.0f}s", flush=True)
