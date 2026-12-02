#!/usr/bin/env python3
"""Adat-validátor: a data/*.json kereszthivatkozásait és kötelező mezőit ellenőrzi.
Egy elgépelt azonosító (if.char, requires, depends, show_if, töredék-feltétel, twins,
photo_of, village-kulcs) különben csendben sosem teljesül. Hiba esetén 1-gyel lép ki (CI).
Futtatás: python3 tools/validate_data.py"""
import json, os, sys

ROOT = os.path.join(os.path.dirname(__file__), "..")
DEC = {"let_in", "return", "isolate"}
errors = []


def load(name):
    with open(os.path.join(ROOT, "data", name), encoding="utf-8") as f:
        return json.load(f)


def err(where, msg):
    errors.append(f"{where}: {msg}")


chars = {c["id"]: c for c in load("characters.json")["characters"]}
nights = load("nights.json")
village = load("village.json")["places"]
radio = load("radio.json")
comps = load("complications.json")["types"]


def check_cond(where, c, allow_flag=True):
    """Egy feltétel: {char, decision}, {stat}, {complication}, {flag}, {hasonmas, is}."""
    if "all" in c:
        for x in c["all"]:
            check_cond(where + ".all", x, allow_flag)
    elif "char" in c:
        if c["char"] not in chars:
            err(where, f"ismeretlen szereplő: {c['char']}")
        ds = c.get("decision")
        ds = ds if isinstance(ds, list) else [ds]
        for d in ds:
            if d not in DEC:
                err(where, f"ismeretlen döntés: {d}")
    elif "stat" in c:
        if c["stat"] not in {"guilt", "replaced", "isolated", "violations", "comfort"}:
            err(where, f"ismeretlen számláló: {c['stat']}")
    elif "complication" in c:
        if c["complication"] not in comps:
            err(where, f"ismeretlen körülmény: {c['complication']}")
    elif "hasonmas" in c:
        if c["hasonmas"] not in chars:
            err(where, f"ismeretlen szereplő: {c['hasonmas']}")
    elif "flag" in c:
        if not allow_flag:
            err(where, "itt nem lehet flag")
    else:
        err(where, f"értelmezhetetlen feltétel: {c}")


def conds(x):
    return x if isinstance(x, list) else [x]


for cid, c in chars.items():
    w = f"characters.{cid}"
    for k in ("name", "night", "greeting", "questions", "outcomes", "special"):
        if k not in c:
            err(w, f"hiányzó mező: {k}")
    if not isinstance(c.get("night"), int) or not 1 <= c.get("night", 0) <= 7:
        err(w, "a night 1–7 közé essen")
    for k in DEC:
        if k not in c.get("outcomes", {}):
            err(w, f"hiányzó kimenet: {k}")
    h = c.get("human")
    if isinstance(h, str):
        if not (h.startswith("depends:") or h.startswith("same_as:")) or h[8:] not in chars:
            err(w, f"hibás human: {h}")
    if c.get("visit", True) and "tells" not in c and not ("tells_if_human" in c and "tells_if_hasonmas" in c):
        err(w, "nincs tells (vagy tells_if_human + tells_if_hasonmas)")
    rq = c.get("requires")
    if isinstance(rq, str) and rq not in chars:
        err(w, f"requires: ismeretlen {rq}")
    if isinstance(rq, dict):
        check_cond(w + ".requires", {"char": rq["char"], "decision": rq["decisions"]})
    for t in c.get("twins", []):
        if t not in chars:
            err(w, f"twins: ismeretlen {t}")
    if "photo_of" in c and c["photo_of"] not in chars:
        err(w, f"photo_of: ismeretlen {c['photo_of']}")
    for i, q in enumerate(c.get("questions", [])):
        qw = f"{w}.questions[{i}]"
        if "q" not in q or "a" not in q:
            err(qw, "hiányzó q vagy a")
        if "if" in q:
            for cd in conds(q["if"]):
                check_cond(qw + ".if", cd)
                if "a" not in cd:
                    err(qw + ".if", "hiányzó a")
        if "show_if" in q:
            check_cond(qw + ".show_if", q["show_if"])
    sp = c.get("special", {})
    if "depends" in sp:
        if sp["depends"] not in chars:
            err(w + ".special", f"depends: ismeretlen {sp['depends']}")
        for k in sp.get("texts", {}):
            if k not in DEC | {"reszben"}:  # reszben: a csoport egy része ment haza
                err(w + ".special.texts", f"ismeretlen döntés: {k}")
    for i, ov in enumerate(c.get("outcome_variants", [])):
        if ov.get("decision") not in DEC or "text" not in ov:
            err(f"{w}.outcome_variants[{i}]", "decision + text kell")
        for cd in conds(ov["if"]):
            check_cond(f"{w}.outcome_variants[{i}]", cd)
    for alt in ("outcomes_if_hasonmas", "outcomes_if_human"):
        for k in c.get(alt, {}):
            if k not in DEC:
                err(f"{w}.{alt}", f"ismeretlen döntés: {k}")
    mem_ids = set(json.load(open(os.path.join(ROOT, "data", "memories.json"), encoding="utf-8"))["memories"])
    if "asks" in c:
        for k in ("memory", "line", "thanks", "refused"):
            if k not in c["asks"]:
                err(w + ".asks", f"hiányzó mező: {k}")
        if c["asks"].get("memory") not in mem_ids:
            err(w + ".asks", f"ismeretlen emlék: {c['asks'].get('memory')}")
    for fld, lst in (("greeting_variants", c.get("greeting_variants", [])), ("special.variants", c.get("special", {}).get("variants", []))):
        for i, gv in enumerate(lst):
            if "text" not in gv:
                err(f"{w}.{fld}[{i}]", "hiányzó text")
            for cd in conds(gv["if"]):
                check_cond(f"{w}.{fld}[{i}]", cd)
    sl = c.get("member_slots")
    if sl is not None and sorted(sl) != list(range(len(c.get("twins", [])))):
        err(w, "member_slots: a tagok helyeinek permutációja kell")
    ms = c.get("member_slices")
    if ms is not None:
        if len(ms) != len(c.get("twins", [])) + 1 or ms[0] != 0 or ms[-1] != 1 or any(b <= a for a, b in zip(ms, ms[1:])):
            err(w, "member_slices: növekvő, 0-tól 1-ig, tagok száma + 1 elem")
    for t in sp.get("by_hasonmas", {}):
        if t not in c.get("twins", []):
            err(w + ".special.by_hasonmas", f"nem csoporttag: {t}")
    if c.get("visit", True) and cid != "novak_ikrek" and len(c.get("behind_door", [])) < 2:
        err(w, "legalább 2 behind_door sor kell")

for pid, p in village.items():
    if pid not in chars:
        err(f"village.{pid}", "ismeretlen szereplő")
    for vi, var_ in enumerate(p.get("variants", [])):
        if var_.get("decision") not in DEC:
            err(f"village.{pid}.variants[{vi}]", "ismeretlen döntés")
        for cd in conds(var_["if"]):
            check_cond(f"village.{pid}.variants[{vi}]", cd)
    for k in p:
        base = k[8:] if k.startswith("morning_") else k
        if base not in DEC | {"place", "complication", "variants"}:
            err(f"village.{pid}", f"ismeretlen kulcs: {k}")

ending_ids = set(nights["endings"])
for eid, e in nights["endings"].items():
    for v in e.get("variants", []):
        for cd in conds(v["if"]):
            check_cond(f"endings.{eid}.variants", cd)
    for x in e.get("echo_in", []):
        if x not in ending_ids:
            err(f"endings.{eid}.echo_in", f"ismeretlen befejezés: {x}")
for i, f in enumerate(nights.get("ending_fragments", [])):
    for cd in conds(f["if"]):
        check_cond(f"ending_fragments[{i}]", cd)
    for x in f.get("endings", []):
        if x not in ending_ids:
            err(f"ending_fragments[{i}]", f"ismeretlen befejezés: {x}")
for n, nd in enumerate(nights["nights"], 1):
    for ln, cs in nd.get("telex_drop_if", {}).items():
        if ln not in nd.get("telex", "").split("\n"):
            err(f"nights[{n}].telex_drop_if", f"nincs ilyen telexsor: {ln}")
        for cd in cs:
            check_cond(f"nights[{n}].telex_drop_if", cd)
    l = nd.get("letter")
    if l:
        if isinstance(l.get("genuine"), str) and l["genuine"][8:] not in chars:
            err(f"nights[{n}].letter", "hibás genuine")
        if "if" in l:
            for cd in conds(l["if"]):
                check_cond(f"nights[{n}].letter.if", cd)
        for ap in l.get("append_if", []):
            for cd in (conds(ap["if"]) if "if" in ap else [ap]):
                check_cond(f"nights[{n}].letter.append_if", cd)
for sc in nights.get("scenes", []):
    for cd in sc.get("requires", []):
        check_cond(f"scenes.{sc['id']}", cd)
    if "by" in sc and sc["by"]["char"] not in chars:
        err(f"scenes.{sc['id']}", "by: ismeretlen szereplő")

ids = [s["id"] for s in radio["specials"]]
if len(ids) != len(set(ids)):
    err("radio.specials", "ismétlődő id")
for sign in radio["callsigns"]:
    if sign not in radio.get("forms", {}):
        err("radio.forms", f"hiányzik a ragozás: {sign}")

# Csak a játék betűkészletében biztosan meglévő karakterek: egy nyíl, pipa, csillag vagy emoji
# a képernyőn üres négyzetként jelenne meg.
import glob, re
SAFE = set("aábcdeéfghiíjklmnoóöőpqrstuúüűvwxyzAÁBCDEÉFGHIÍJKLMNOÓÖŐPQRSTUÚÜŰVWXYZ"
           "0123456789 .,;:!?\"'()[]-–—…„”“’‘/«»·•+%*=<>#&_\n\t")


def scan_text(where, v):
    if isinstance(v, str):
        shown = re.sub(r"\{[^{}]*\}", "", v)  # {név} helyőrzők: a játék kicseréli, nem jelennek meg
        bad = sorted({ch for ch in shown if ch not in SAFE})
        if bad:
            err(where, "a betűkészletben nem szereplő jel: " + " ".join(f"{ch!r} (U+{ord(ch):04X})" for ch in bad))
    elif isinstance(v, list):
        for i, x in enumerate(v):
            scan_text(f"{where}[{i}]", x)
    elif isinstance(v, dict):
        for k, x in v.items():
            if not str(k).startswith("_"):  # _schema, _comment: fejlesztői megjegyzés, nem jelenik meg
                scan_text(f"{where}.{k}", x)


for path in sorted(glob.glob(os.path.join(ROOT, "data", "*.json"))):
    with open(path, encoding="utf-8") as f:
        scan_text(os.path.basename(path), json.load(f))

if errors:
    print("ADATHIBA (%d):" % len(errors))
    for e in errors:
        print("  - " + e)
    sys.exit(1)
print("Adatok rendben (%d szereplő, %d falu-sor, %d töredék)." % (len(chars), len(village), len(nights.get("ending_fragments", []))))
