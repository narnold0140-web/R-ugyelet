#!/usr/bin/env python3
"""Az angol adat (data/en/*.json) szerkezete pontosan a magyaré (data/*.json):
ugyanazok a kulcsok, listahosszak, azonosítók, számok, dátumok és {helyőrzők}; csak a szövegek mások.
Egy elgépelt azonosító vagy kihagyott sor különben csak angolul törne el. Hiba esetén 1-gyel lép ki (CI).
Futtatás: python3 tools/check_translation.py [fájlnév ...]"""
import glob, json, os, re, sys

ROOT = os.path.join(os.path.dirname(__file__), "..")
FILES = ["characters.json", "nights.json", "village.json", "complications.json", "radio.json",
         "intro.json", "vida_naplo.json", "memories.json"]
IDENT = re.compile(r"^[a-z0-9_]+(:[a-z0-9_]+)?$")          # azonosító, döntés, depends:x
DATE = re.compile(r"^\d{4}\. \d\d\. \d\d\.( óta)?$")         # iratdátum: a kód számként olvassa
PH = re.compile(r"\{[^{}]*\}")
KEEP_KEYS = {"prompt"}
## csak ezeknek a kulcsoknak az értéke azonosító (a kód olvassa): ezek nem fordíthatók
ID_KEYS = {"id", "char", "decision", "decisions", "flag", "stat", "complication", "hasonmas", "effect", "anim",
           "human", "requires", "twins", "photo_of", "portrait", "genuine", "endings", "depends", "village_of",
           "breath", "shadow", "uv", "cat", "expected", "style", "hand", "by_hasonmas", "show_if"}
DATE_KEYS = {"born", "issued", "valid"}                                      # nem látszik a játékban: maradhat
TEXT_KEYS = {"telex_drop_if"}                               # kulcsai telexsorok: fordíthatók
MARKERS = {"RÁDIÓ:": "RADIO:", "ÁTIRAT:": "TRANSCRIPT:"}
SAFE = set("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 .,;:!?\"'()[]-–…„”“’‘/«»·•+%*=<>#&_\n\t"
           "áéíóöőúüűÁÉÍÓÖŐÚÜŰ")
errors = []


def err(path, msg):
    errors.append(f"{path}: {msg}")


def cmp(hu, en, path, key=""):
    if type(hu) is not type(en) and not (isinstance(hu, (int, float)) and isinstance(en, (int, float))):
        err(path, f"típus: {type(hu).__name__} ≠ {type(en).__name__}")
        return
    if isinstance(hu, dict):
        if key in TEXT_KEYS:
            if len(hu) != len(en):
                err(path, "elemszám eltér")
            for (hk, hv), (ek, ev) in zip(hu.items(), en.items()):
                cmp(hv, ev, f"{path}.{ek}")
            return
        if set(hu) != set(en):
            miss, extra = set(hu) - set(en), set(en) - set(hu)
            err(path, f"kulcsok eltérnek (hiányzik: {sorted(miss)[:5]}, fölös: {sorted(extra)[:5]})")
        for k in hu:
            if k.startswith("_"):
                continue  # _schema, _comment: fejlesztői megjegyzés
            if k in en and k not in KEEP_KEYS:
                cmp(hu[k], en[k], f"{path}.{k}", k)
    elif isinstance(hu, list):
        if len(hu) != len(en):
            err(path, f"lista hossza: {len(hu)} ≠ {len(en)}")
        for i, (a, b) in enumerate(zip(hu, en)):
            cmp(a, b, f"{path}[{i}]", key)
    elif isinstance(hu, str):
        if (key in ID_KEYS and IDENT.match(hu)) or (key in DATE_KEYS and DATE.match(hu)):
            if hu != en:
                err(path, f"azonosító/dátum megváltozott: {hu!r} → {en!r}")
            return
        if DATE.match(hu):  # dátum a mezőkben (pl. Bevonult): a számjegyek maradjanak
            if re.sub(r"\D", "", hu) != re.sub(r"\D", "", en):
                err(path, f"dátum megváltozott: {hu!r} → {en!r}")
            return
        if sorted(PH.findall(hu)) != sorted(PH.findall(en)):
            err(path, f"helyőrzők eltérnek: {PH.findall(hu)} → {PH.findall(en)}")
        for m_hu, m_en in MARKERS.items():
            if hu.count(m_hu) != en.count(m_en):
                err(path, f"jelölő: {m_hu} → {m_en} ({hu.count(m_hu)} ≠ {en.count(m_en)})")
        bad = sorted({ch for ch in PH.sub("", en) if ch not in SAFE})
        if bad:
            err(path, "a betűkészletben nem szereplő jel: " + " ".join(repr(c) for c in bad))
        names_only = all(re.fullmatch(r"[A-ZÁÉÍÓÖŐÚÜŰ][\w.-]*( [A-ZÁÉÍÓÖŐÚÜŰ][\w.-]*)*", p.strip()) for p in hu.split(","))
        if len(hu) > 30 and " " in hu and hu == en and not names_only:
            err(path, "lefordítatlan: " + hu[:50])
    elif hu != en:
        err(path, f"érték: {hu!r} ≠ {en!r}")


files = sys.argv[1:] or FILES
# részfájl: characters.json:0:11=data/en/_parts/characters_1.json (a szereplők 0–10. eleme)
for f in [x for x in files if "=" in x]:
    spec, ep = f.split("=")
    name, a, b = spec.split(":")
    hu = json.load(open(os.path.join(ROOT, "data", name), encoding="utf-8"))["characters"][int(a):int(b)]
    en = json.load(open(os.path.join(ROOT, ep), encoding="utf-8"))["characters"]
    cmp(hu, en, spec)
files = [x for x in files if "=" not in x]
for f in files:
    hp, ep = os.path.join(ROOT, "data", f), os.path.join(ROOT, "data", "en", f)
    if not os.path.exists(ep):
        err(f, "hiányzik az angol fájl")
        continue
    cmp(json.load(open(hp, encoding="utf-8")), json.load(open(ep, encoding="utf-8")), f)

# Felületi szövegek: minden tr("…") kulcsnak legyen angol párja a data/en/ui.json-ban.
if not sys.argv[1:]:
    import glob
    ui = json.load(open(os.path.join(ROOT, "data", "en", "ui.json"), encoding="utf-8"))
    lit = r'"((?:[^"\\]|\\.)*)"'
    for p in sorted(glob.glob(os.path.join(ROOT, "scripts", "*.gd"))):
        src = open(p, encoding="utf-8").read()
        found = re.findall(r"\btr\(" + lit + r"\)", src) + re.findall(r"TranslationServer\.translate\(" + lit, src)
        for blk in re.findall(r"const (?:REASONS|TWIN_VERB|REPEAT_2|REPEAT_3) := [\[{](.*?)[\]}]\n", src, re.S):
            found += [x for x in re.findall(lit, blk) if not re.fullmatch(r"[A-Za-z_]+", x)]
        for k in found:
            k = k.encode().decode("unicode_escape").encode("latin-1").decode("utf-8")
            if k not in ui:
                err(os.path.basename(p), f"nincs angol párja (data/en/ui.json): {k!r}")
            elif sorted(re.findall(r"%[sd]", k)) != sorted(re.findall(r"%[sd]", ui[k])):
                err("ui.json", f"a %s/%d helyőrzők eltérnek: {k!r}")

# Egynyelvűség: a kódban ne maradjon fordítás nélküli magyar (ékezetes) szöveg, mert az angol
# játékban magyarul jelenne meg. Kivétel: tr()/translate() hívás, konstans (használatkor fordítjuk),
# megjegyzés, {helyőrző}, nevek, és az első nyelvválasztó kétnyelvű kérdése.
if not sys.argv[1:]:
    ALLOW = {"Bakó Imre", "Szabó B.-né", "K. Tóthné", "Röszke", "Magyar",
             "Válassz nyelvet  ·  Choose your language", "Kovács Kálmán"}
    HUCH = re.compile(r"[áéíóöőúüűÁÉÍÓÖŐÚÜŰ]")
    LIT = re.compile(r'"((?:[^"\\]|\\.)*)"')
    for p in sorted(glob.glob(os.path.join(ROOT, "scripts", "*.gd"))):
        depth = 0
        for i, line in enumerate(open(p, encoding="utf-8"), 1):
            code = line.split("##")[0]
            code = re.sub(r"(^|\s)#\s.*$", "", code) if not code.lstrip().startswith("#") else ""
            in_const = depth > 0 or code.lstrip().startswith("const ")
            depth = max(0, depth + code.count("[") + code.count("{") - code.count("]") - code.count("}")) if in_const else 0
            if in_const or not code.strip():
                continue
            for m in LIT.finditer(code):
                t = m.group(1)
                pre = code[max(0, m.start() - 26):m.start()]
                if re.search(r"(\btr|translate)\($", pre) or t in ALLOW or not HUCH.search(PH.sub("", t)):
                    continue
                if t.startswith(("res://", "user://")) or code[m.end():m.end() + 1] == "]" and "[" in pre:
                    continue
                err(f"{os.path.basename(p)}:{i}", f"fordítás nélküli magyar szöveg: {t[:60]!r}")

if errors:
    print("FORDÍTÁSI HIBA (%d):" % len(errors))
    for e in errors[:80]:
        print("  - " + e)
    sys.exit(1)
print("Fordítás rendben (%s)." % ", ".join(files))
