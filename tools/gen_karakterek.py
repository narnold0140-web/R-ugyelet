#!/usr/bin/env python3
"""docs/KARAKTEREK.md előállítása a data/characters.json-ból (hogy az összefoglaló ne avuljon el).
Futtatás: python3 tools/gen_karakterek.py"""
import json, os

ROOT = os.path.join(os.path.dirname(__file__), "..")
chars = json.load(open(os.path.join(ROOT, "data", "characters.json"), encoding="utf-8"))["characters"]
by_id = {c["id"]: c for c in chars}
DEC = {"let_in": "beengedted", "return": "visszaküldted", "isolate": "elkülönítetted"}
BREATH = {True: "van", False: "nincs"}
SHADOW = {"late": "késik"}
UV = {"dry": "száraz", "runs": "fut", "smear": "elkenődik"}
CAT = {"purr": "dorombol", "hiss": "fúj", "ignore": "nem érdekli"}


def tells_line(t):
    return "lehelet: %s · árnyék: %s · UV: %s · Dagi: %s" % (
        BREATH.get(t.get("breath", True), "van"), SHADOW.get(t.get("shadow"), "rendben"),
        UV.get(t.get("uv", "dry"), t.get("uv")), CAT.get(t.get("cat", "ignore"), t.get("cat")))


def label(c):
    h = c.get("human")
    if c.get("twins") and c.get("seed_group"):
        return "Sorsolt: egyikük Hasonmás."
    if c.get("twins"):
        return "Kétértelmű."
    if c.get("human_seeded"):
        return "Sorsolt: játékonként más, ember vagy Hasonmás."
    if isinstance(h, str) and h.startswith("depends:"):
        return "Egy korábbi döntésedtől függ (%s)." % by_id[h[8:]]["name"]
    if isinstance(h, str) and h.startswith("same_as:"):
        return "Ugyanaz a kilét, mint %s." % by_id[h[8:]]["name"]
    return {True: "Ember.", False: "Hasonmás."}.get(h, "Kétértelmű.")


def requires_line(c):
    rq = c.get("requires")
    if not rq:
        return ""
    if isinstance(rq, str):
        return "*Csak akkor jön, ha %s esetében ezt döntötted: beengedted.*" % by_id[rq]["name"]
    return "*Csak akkor jön, ha %s esetében ezt döntötted: %s.*" % (
        by_id[rq["char"]]["name"], ", ".join(DEC[d] for d in rq["decisions"]))


out = ["# Karakterek – R2", "",
       "Minden utazó egyedi. A pontos adatok (iratok, válaszok, jelek, következmények) a `data/characters.json`-ban "
       "vannak; ez az összefoglaló, és a `tools/gen_karakterek.py` állítja elő belőle (kézzel ne szerkeszd).", "",
       "Minden utazónak van egy egyedi próbája (★ gomb) és részletesen kitöltött irata. Jelölés: **Ember** / "
       "**Hasonmás** / **Kétértelmű** / **Sorsolt** (játékonként más) / döntésfüggő. Jelek: lehelet · árnyék · UV · Dagi.", ""]
night = 0
for c in chars:
    if not c.get("visit", True):
        continue
    if c["night"] != night:
        night = c["night"]
        out += ["", "## %d. éjszaka" % night, ""]
    portrait = c.get("photo_of", c["id"])
    out += ["### %s – %s" % (c["name"], c["title"]), "![%s](../art/characters/%s.png)" % (c["name"], portrait), ""]
    rl = requires_line(c)
    if rl:
        out += [rl, ""]
    hint = c.get("hint", "")
    lab = label(c)
    if hint.startswith(lab.split(".")[0] + "."):
        hint = hint[len(lab.split(".")[0]) + 1:].strip()
    out += [("**%s** %s" % (lab, hint)).strip(), ""]
    out += ["> „%s”" % c["greeting"], ""]
    if "greeting_hasonmas" in c:
        out += ["> Hasonmásként: „%s”" % c["greeting_hasonmas"], ""]
    if "tells" in c and not (c.get("twins") and not c.get("seed_group")):  # ikrek: tagonként
        out += ["*Jelek:* " + tells_line(c["tells"]), ""]
    elif "tells_if_human" in c:
        out += ["*Jelek, ha ember:* " + tells_line(c["tells_if_human"]), "",
                "*Jelek, ha Hasonmás:* " + tells_line(c["tells_if_hasonmas"]), ""]
    for t in c.get("twins", []):
        m = by_id[t]
        if "tells" in m:
            out += ["*%s jelei:* %s" % (m["name"], tells_line(m["tells"])), ""]
    sp = c.get("special", {})
    if sp:
        out += ["*Egyedi próba – ★ %s:* %s" % (sp.get("button", ""), sp.get("text", "")), ""]
        if "text_hasonmas" in sp:
            out += ["*Ha Hasonmás:* " + sp["text_hasonmas"], ""]
open(os.path.join(ROOT, "docs", "KARAKTEREK.md"), "w", encoding="utf-8").write("\n".join(out).rstrip() + "\n")
print("docs/KARAKTEREK.md kész (%d szereplő)" % sum(1 for c in chars if c.get("visit", True)))
