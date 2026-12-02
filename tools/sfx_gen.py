#!/usr/bin/env python3
"""Hangeffektek szintézissel (numpy), licencgond nélkül: audio/sfx/<név>.ogg
Futtatás: python3 tools/sfx_gen.py   (ffmpeg kell az .ogg-hoz)"""
import os, subprocess, wave
import numpy as np

SR = 44100
OUT = os.path.join(os.path.dirname(__file__), "..", "audio", "sfx")
rng = np.random.default_rng(1978)


def t(sec):
    return np.arange(int(SR * sec)) / SR


def env(n, attack, decay_tau):
    """Gyors felfutás, exponenciális lecsengés."""
    x = np.arange(n) / SR
    a = np.clip(x / max(attack, 1e-4), 0, 1)
    return a * np.exp(-np.maximum(x - attack, 0) / decay_tau)


def lowpass(x, cutoff):
    """Egyszerű egypólusú aluláteresztő szűrő."""
    k = np.exp(-2 * np.pi * cutoff / SR)
    y = np.empty_like(x)
    acc = 0.0
    for i, v in enumerate(x):
        acc = (1 - k) * v + k * acc
        y[i] = acc
    return y


def highpass(x, cutoff):
    return x - lowpass(x, cutoff)


def norm(x, peak=0.8):
    m = np.max(np.abs(x)) or 1.0
    return x / m * peak


def lighter_click():
    # fémes kattanás: két rövid, csillapított rezonancia + zajcsomag, utána a kőkerék surranása
    n = int(SR * 0.18)
    x = np.zeros(n)
    for f, a, tau in ((3200, 1.0, 0.012), (5100, 0.6, 0.008), (1450, 0.5, 0.02)):
        x += a * np.sin(2 * np.pi * f * t(0.18)) * env(n, 0.0005, tau)
    noise = highpass(rng.standard_normal(n), 2500) * env(n, 0.001, 0.01) * 0.7
    grind = highpass(rng.standard_normal(n), 4000) * env(n, 0.02, 0.05) * 0.25
    return norm(x + noise + grind, 0.85)


def flame_hiss():
    # a láng: szűrt zaj, lassan lecsengő, enyhe lüktetéssel
    n = int(SR * 0.7)
    z = lowpass(highpass(rng.standard_normal(n), 900), 5000)
    flick = 1.0 + 0.25 * np.sin(2 * np.pi * 11 * t(0.7))
    return norm(z * env(n, 0.03, 0.22) * flick, 0.5)


def exhale():
    # kifújás: mélyre szűrt, lassan lecsengő levegőzaj
    n = int(SR * 1.4)
    z = lowpass(highpass(rng.standard_normal(n), 200), 1400)
    shape = np.sin(np.pi * np.clip(t(1.4) / 1.4, 0, 1)) ** 1.5
    return norm(z * shape, 0.45)


def paper_rustle():
    # lapzörgés: rövid zajcsomagok sorozata (gyűrődés)
    n = int(SR * 0.45)
    x = np.zeros(n)
    for _ in range(14):
        st = rng.integers(0, n - 1500)
        ln = rng.integers(300, 1500)
        x[st:st + ln] += highpass(rng.standard_normal(ln), 1800) * np.hanning(ln) * rng.uniform(0.3, 1.0)
    return norm(lowpass(x, 7000) * env(n, 0.01, 0.25), 0.55)


def stamp_thud():
    # bélyegzőcsapás: tompa ütés (lecsengő mély hang) + papír/fa koppanás
    n = int(SR * 0.35)
    f = 95 * np.exp(-t(0.35) * 6) + 55
    body = np.sin(2 * np.pi * np.cumsum(f) / SR) * env(n, 0.001, 0.07)
    knock = lowpass(rng.standard_normal(n), 1800) * env(n, 0.0005, 0.015) * 0.8
    return norm(body + knock, 0.9)


def ui_click():
    # halk bakelit-kattanás: rövid, tompa koppanás (a fülke gombjai)
    n = int(SR * 0.06)
    body = np.sin(2 * np.pi * 1150 * t(0.06)) * env(n, 0.0003, 0.006)
    tick = lowpass(highpass(rng.standard_normal(n), 1500), 6000) * env(n, 0.0002, 0.003) * 0.6
    return norm(body + tick, 0.5)


def save(name, x):
    os.makedirs(OUT, exist_ok=True)
    wav = os.path.join(OUT, name + ".wav")
    pcm = (np.clip(x, -1, 1) * 32767).astype(np.int16)
    with wave.open(wav, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(pcm.tobytes())
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", wav, "-c:a", "libvorbis", "-q:a", "4",
                    os.path.join(OUT, name + ".ogg")], check=True)
    os.remove(wav)
    print("ok", name)


if __name__ == "__main__":
    for nm, fn in (("lighter_click", lighter_click), ("flame_hiss", flame_hiss), ("exhale", exhale),
                   ("paper_rustle", paper_rustle), ("stamp_thud", stamp_thud), ("ui_click", ui_click)):
        save(nm, fn())
