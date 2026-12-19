#!/usr/bin/env python3
"""Rautópálya adat-validátor: a data/rp/*.json fájlokat ellenőrzi (ami éppen megvan; a hiányzót
csak jelzi, mert az ágensek párhuzamosan dolgoznak).

Ellenőrzések:
  - minden fájl érvényes JSON;
  - nincs időnyomás: sehol nincs időzítő / határidő / visszaszámlálás mező;
  - éjszakánként legfeljebb 5 aktív szabály (nights.json, procedures.json, bármely "rules" lista);
  - párbeszéd-gráfok (bármely "nodes" objektum): minden "next" létezik, nincs zsákutca
    (kimenő él nélküli csomópont "end": true jelölés nélkül), nincs elérhetetlen csomópont;
  - minden thread_id-nek van lezárása (closure), ha ilyen mező előfordul;
  - dread.json: kötelező kulcsok, minden enyhítőnek ára, minden anomália csendes és van felirata,
    minden hangjelnek felirata;
  - csak a játék betűkészletében meglévő karakterek;
  - egy listán belül nincs ismétlődő "id".
Kilépési kód: 0 = rendben, 1 = hiba (CI). Futtatás: python tools/validate_rp.py"""
import glob
import json
import os
import re
import sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
RP = os.path.join(ROOT, "data", "rp")
EXPECTED = ["nights.json", "characters.json", "dialogues.json", "telex.json", "procedures.json",
            "report_schema.json", "weapons.json", "inspections.json", "locations.json", "dread.json"]
MAX_RULES = 5
MAX_NIGHT = 14
END_TARGETS = {None, "", "end", "END", "vege", "@end", "exit"}
TIME_KEY = re.compile(r"(timer|time_?limit|time_?out|countdown|count_down|deadline|time_?left|"
                      r"expire|hatarid|idokorlat|visszaszaml)", re.I)
SAFE = set("aábcdeéfghiíjklmnoóöőpqrstuúüűvwxyzAÁBCDEÉFGHIÍJKLMNOÓÖŐPQRSTUÚÜŰVWXYZ"
           "0123456789 .,;:!?\"'()[]-–—…„”“’‘/«»·•+%*=<>#&_\n\t")

errors = []
notes = []


def err(where, msg):
    errors.append(f"{where}: {msg}")


def walk(v, where="", parent_key=""):
    """(hely, kulcs, érték, szülő-kulcs) bejárás minden szótáron; a _ kezdetű kulcsok fejlesztői megjegyzések."""
    if isinstance(v, dict):
        yield where, v, parent_key
        for k, x in v.items():
            if not str(k).startswith("_"):
                yield from walk(x, f"{where}.{k}", k)
    elif isinstance(v, list):
        for i, x in enumerate(v):
            yield from walk(x, f"{where}[{i}]", parent_key)


# --- általános ellenőrzések --------------------------------------------------------

def check_no_time_pressure(name, doc):
    for where, d, _ in walk(doc, name):
        for k in d:
            if not str(k).startswith("_") and TIME_KEY.search(str(k)):
                err(f"{where}.{k}", "időnyomást jelző mező (a játékban sehol nincs időkorlát)")


def check_font(where, v):
    if isinstance(v, str):
        shown = re.sub(r"\{[^{}]*\}", "", v)
        bad = sorted({ch for ch in shown if ch not in SAFE})
        if bad:
            err(where, "a betűkészletben nem szereplő jel: " + " ".join(f"{ch!r} (U+{ord(ch):04X})" for ch in bad))
    elif isinstance(v, list):
        for i, x in enumerate(v):
            check_font(f"{where}[{i}]", x)
    elif isinstance(v, dict):
        for k, x in v.items():
            if not str(k).startswith("_"):
                check_font(f"{where}.{k}", x)


def check_unique_ids(name, doc):
    def lists(v, where):
        if isinstance(v, list):
            ids = [x["id"] for x in v if isinstance(x, dict) and "id" in x]
            dup = sorted({str(i) for i in ids if ids.count(i) > 1})
            if dup:
                err(where, "ismétlődő id: " + ", ".join(dup))
            for i, x in enumerate(v):
                lists(x, f"{where}[{i}]")
        elif isinstance(v, dict):
            for k, x in v.items():
                if not str(k).startswith("_"):
                    lists(x, f"{where}.{k}")
    lists(doc, name)


def check_threads(all_docs):
    opened, closed = {}, set()
    for name, doc in all_docs.items():
        for where, d, parent in walk(doc, name):
            tid = d.get("thread_id")
            if isinstance(tid, str):
                opened.setdefault(tid, where)
                if d.get("closure"):
                    closed.add(tid)
            for k in ("closes", "closes_thread", "closes_threads", "closure_of"):
                v = d.get(k)
                for t in (v if isinstance(v, list) else [v]):
                    if isinstance(t, str):
                        closed.add(t)
            c = d.get("closure")
            if isinstance(c, dict) and isinstance(c.get("thread_id"), str):
                closed.add(c["thread_id"])
            if parent == "threads":  # "threads": {tid: {closure: ...}}
                for k, v in d.items():
                    if isinstance(v, dict) and v.get("closure"):
                        closed.add(k)
    for tid, where in sorted(opened.items()):
        if tid not in closed:
            err(where, f"a(z) „{tid}” szálnak nincs lezárása (closure)")
    return len(opened)


# --- szabályok: legfeljebb 5 aktív éjszakánként ------------------------------------

def rule_id(r):
    return r.get("id") if isinstance(r, dict) else r


def nights_list(doc):
    """A nights.json éjszakái (lista, {"nights": [...]}, vagy {"1": {...}}) -> [(éjszaka, szótár)]."""
    src = doc.get("nights", doc) if isinstance(doc, dict) else doc
    if isinstance(src, list):
        return [(int(n.get("night", i + 1)) if isinstance(n, dict) else i + 1, n) for i, n in enumerate(src)]
    if isinstance(src, dict):
        return [(int(k), v) for k, v in src.items() if str(k).isdigit()]
    return []


def check_rules_nights(name, doc):
    active = set()
    for n, nd in sorted(nights_list(doc), key=lambda x: x[0]):
        if not isinstance(nd, dict):
            continue
        explicit = next((nd[k] for k in ("rules", "active_rules", "rules_active") if isinstance(nd.get(k), list)), None)
        if explicit is not None:
            active = {str(rule_id(r)) for r in explicit}
        for k in ("rules_add", "new_rules", "add_rules"):
            active |= {str(rule_id(r)) for r in nd.get(k, []) or []}
        for k in ("rules_remove", "retired_rules", "remove_rules"):
            active -= {str(rule_id(r)) for r in nd.get(k, []) or []}
        if len(active) > MAX_RULES:
            err(f"{name}.{n}. éjszaka", f"{len(active)} aktív szabály (legfeljebb {MAX_RULES})")


def check_rules_spans(name, doc):
    """Bármely "rules" lista, amelynek elemei éjszaka-tartományt adnak (from_night/until_night, night, nights)."""
    for where, d, _ in walk(doc, name):
        rules = d.get("rules")
        if not isinstance(rules, list) or not all(isinstance(r, dict) for r in rules):
            continue
        per = {}
        for r in rules:
            if isinstance(r.get("nights"), list):
                ns = [int(x) for x in r["nights"]]
            elif any(k in r for k in ("from_night", "night", "until_night", "to_night")):
                lo = int(r.get("from_night", r.get("night", 1)))
                hi = int(r.get("until_night", r.get("to_night", MAX_NIGHT if "from_night" in r else lo)))
                ns = range(lo, hi + 1)
            else:
                continue
            for n in ns:
                per[n] = per.get(n, 0) + 1
        over = [f"{n}. ({c})" for n, c in sorted(per.items()) if c > MAX_RULES]
        if over:
            err(f"{where}.rules", f"túl sok aktív szabály (legfeljebb {MAX_RULES}) ezeken az éjszakákon: " + ", ".join(over))


# --- párbeszéd-gráfok ---------------------------------------------------------------

def node_map(nodes):
    if isinstance(nodes, dict):
        return {str(k): v for k, v in nodes.items() if not str(k).startswith("_") and isinstance(v, dict)}
    if isinstance(nodes, list):
        return {str(n["id"]): n for n in nodes if isinstance(n, dict) and "id" in n}
    return {}


def outgoing(node):
    """(célok, van-e kimenő él-mező). A next lehet szöveg, lista, vagy választások/ágak next-je."""
    targets, has = [], False
    if "next" in node:
        has = True
        nx = node["next"]
        targets += nx if isinstance(nx, list) else [nx]
    for k in ("choices", "options", "answers", "replies", "branches"):
        for c in node.get(k, []) or []:
            if isinstance(c, dict) and "next" in c:
                has = True
                nx = c["next"]
                targets += nx if isinstance(nx, list) else [nx]
    return [t for t in targets if not isinstance(t, dict)], has


MOODS = {"szaraz", "faradt", "duhos", "nevet", "gyaszol"}  # Kovács festett arcai (art/rp/characters/kovacs_*.png)


def check_dialogue_graphs(all_docs):
    graphs = {}  # név -> (hely, csomópontok, kezdő)
    for name, doc in all_docs.items():
        for where, d, parent in walk(doc, name):
            if "nodes" in d:
                nm = node_map(d["nodes"])
                if nm:
                    gid = str(d.get("id", parent or where))
                    start = d.get("start") or d.get("entry") or d.get("root") or next(iter(nm))
                    graphs[f"{where}"] = (gid, nm, str(start))
    by_gid = {g[0]: g[1] for g in graphs.values()}
    for where, (gid, nm, start) in graphs.items():
        if start not in nm:
            err(where, f"a kezdő csomópont („{start}”) nem létezik")
            continue
        for nid, node in nm.items():
            for i, ln in enumerate(node.get("lines", []) if isinstance(node, dict) else []):
                if isinstance(ln, dict) and "mood" in ln and ln["mood"] not in MOODS:
                    err(f"{where}.{nid}.lines[{i}]", "ismeretlen hangulat: %s" % ln["mood"])
            targets, has = outgoing(node)
            terminal = bool(node.get("end") or node.get("terminal") or node.get("exit"))
            if not has and not terminal:
                err(f"{where}.{nid}", "zsákutca: nincs next / választás, és nincs \"end\": true jelölés")
            for t in targets:
                if t in END_TARGETS or str(t) in nm:
                    continue
                ts = str(t)
                if ":" in ts:  # másik párbeszéd csomópontja: "dialogus:csomopont"
                    g, _, n = ts.partition(":")
                    if g in by_gid and n in by_gid[g]:
                        continue
                if ts in by_gid:  # ugrás egy másik párbeszéd elejére
                    continue
                err(f"{where}.{nid}", f"a next („{ts}”) nem létező csomópontra mutat")
        seen, stack = set(), [start]
        while stack:
            cur = stack.pop()
            if cur in seen or cur not in nm:
                continue
            seen.add(cur)
            stack += [str(t) for t in outgoing(nm[cur])[0] if t not in END_TARGETS]
        for nid in nm:
            if nid not in seen and not nm[nid].get("orphan_ok"):
                err(f"{where}.{nid}", f"elérhetetlen csomópont (a(z) „{start}” felől nem vezet ide út)")
    return len(graphs)


# --- dread.json ----------------------------------------------------------------------

PENALTY_KEYS = {"fegyelmi", "violation", "penalty", "damage", "fegyelmi_pont", "lies"}


def check_dread(doc):
    w = "dread.json"
    missing = [k for k in ("dread_max", "lowpass", "anomaly_chance", "sources", "relievers", "anomalies", "cues")
               if k not in doc]
    for k in missing:
        err(w, f"hiányzó kulcs: {k}")
    if missing:
        return
    dmax = doc["dread_max"]
    cues = {k: v for k, v in doc["cues"].items() if not k.startswith("_")}
    for cid, c in cues.items():
        if not isinstance(c, dict) or not str(c.get("subtitle", "")).strip():
            err(f"{w}.cues.{cid}", "nincs felirata (minden hangjel feliratként is megjelenik)")
    lp = doc["lowpass"]
    if not (0 < lp.get("min_hz", 0) < lp.get("max_hz", 0)):
        err(f"{w}.lowpass", "0 < min_hz < max_hz kell")

    def cue_ok(where, cue):
        if cue and cue not in cues:
            err(where, f"ismeretlen hangjel: {cue}")

    for i, s in enumerate(doc["sources"]):
        sw = f"{w}.sources[{s.get('id', i)}]"
        if not isinstance(s.get("delta"), int) or s["delta"] <= 0:
            err(sw, "a forrás delta pozitív egész legyen")
        cue_ok(sw, s.get("cue"))
    src_ids = {s.get("id") for s in doc["sources"]}
    for i, r in enumerate(doc["relievers"]):
        rw = f"{w}.relievers[{r.get('id', i)}]"
        for k in ("id", "label", "relief", "cost", "cost_text", "cue"):
            if k not in r:
                err(rw, f"hiányzó mező: {k}")
        if not isinstance(r.get("relief"), int) or not 0 < r["relief"] <= dmax:
            err(rw, f"a relief 1..{dmax} közötti egész legyen")
        if not str(r.get("cost_text", "")).strip():
            err(rw, "minden enyhítőnek ára van: üres cost_text")
        cue_ok(rw, r.get("cue"))
        if r.get("special") == "kettes":
            cue_ok(rw + ".kettes", r.get("kettes", {}).get("cue"))
        if r.get("special") == "kolyok":
            cue_ok(rw + ".refuses", r.get("refuses", {}).get("cue"))
            if r.get("refuses", {}).get("source") not in src_ids:
                err(rw + ".refuses", "ismeretlen forrás")
        for k in r.get("requires", {}):
            if k not in r.get("fail_text", {}) and k != "cigs_min":
                err(rw, f"a(z) {k} feltételhez nincs fail_text (a játékos tudja meg, miért nem lehet)")
    for i, a in enumerate(doc["anomalies"]):
        aw = f"{w}.anomalies[{a.get('id', i)}]"
        for k in ("id", "min_dread", "min_kod", "text", "cue", "intensity"):
            if k not in a:
                err(aw, f"hiányzó mező: {k}")
        if a.get("intensity") != "csendes":
            err(aw, "az anomália csak csendes lehet (nem ijesztő, nem agresszív)")
        if not 0 <= a.get("min_dread", -1) <= dmax:
            err(aw, f"a min_dread 0..{dmax} közé essen")
        if not str(a.get("text", "")).strip():
            err(aw, "üres szöveg")
        if a.get("cue") not in cues:
            err(aw, f"a hangjelnek ({a.get('cue')}) nincs felirata a cues között")
        bad = PENALTY_KEYS & set(a)
        if bad:
            err(aw, "az anomália nem büntethet (méltányossági szabály): " + ", ".join(sorted(bad)))
    if len(doc["anomalies"]) < 2:
        err(w, "legalább 2 anomália kell (egymás után ugyanaz nem jöhet)")


# --- monologue.json ------------------------------------------------------------------

MONO_PREFIX = ("idle.", "enter.", "turn.", "tower.", "kovacs")
MONO_BANDS = {"calm", "nervous", "black"}
MONO_KEYS = {"t", "band", "if", "for", "night_min", "night_max", "trust_min", "trust_max"}


def check_monologue(doc, chars):
    """Szabó belső monológja: ismert csoport-előtag, minden sornak szövege, ismert sáv és mező, a „for”
    létező átkelőre mutat, és egy csoportban nincs két azonos sor (az ismétlés-szűrő a szövegre kulcsol)."""
    w = "monologue.json"
    pools = doc.get("pools")
    if not isinstance(pools, dict):
        err(w, "hiányzik a pools szótár")
        return 0
    n = 0
    for name, lines in pools.items():
        if not str(name).startswith(MONO_PREFIX):
            err(f"{w}.{name}", "ismeretlen csoport-előtag")
        seen = set()
        for i, l in enumerate(lines):
            where = f"{w}.{name}[{i}]"
            if not isinstance(l, dict) or not str(l.get("t", "")).strip():
                err(where, "üres sor")
                continue
            n += 1
            if l.get("band", "calm") not in MONO_BANDS:
                err(where, "ismeretlen sáv: %s" % l.get("band"))
            for k in l:
                if k not in MONO_KEYS:
                    err(where, "ismeretlen mező: " + k)
            if "for" in l and chars is not None and l["for"] not in chars:
                err(where, "nem létező átkelő: " + str(l["for"]))
            if l["t"] in seen:
                err(where, "ismétlődő sor")
            seen.add(l["t"])
    return n


# --- futtatás ----------------------------------------------------------------------

def main():
    docs = {}
    for path in sorted(glob.glob(os.path.join(RP, "*.json"))):
        name = os.path.basename(path)
        try:
            with open(path, encoding="utf-8") as f:
                docs[name] = json.load(f)
        except (json.JSONDecodeError, UnicodeDecodeError) as e:
            err(name, f"érvénytelen JSON: {e}")
    missing = [n for n in EXPECTED if not os.path.exists(os.path.join(RP, n))]
    if missing:
        notes.append("még nincs (kihagyva): " + ", ".join(missing))

    for name, doc in docs.items():
        check_no_time_pressure(name, doc)
        check_font(name, doc)
        check_unique_ids(name, doc)
        check_rules_spans(name, doc)
    if "nights.json" in docs:
        check_rules_nights("nights.json", docs["nights.json"])
    if "dread.json" in docs:
        check_dread(docs["dread.json"])
    if "monologue.json" in docs:
        ch = docs.get("characters.json")
        cs = ch.get("characters") if isinstance(ch, dict) else None
        ids = set(cs.keys()) if isinstance(cs, dict) else ({c["id"] for c in cs if "id" in c} if isinstance(cs, list) else None)
        notes.append("monológ: %d sor" % check_monologue(docs["monologue.json"], ids))
    n_graphs = check_dialogue_graphs(docs)
    n_threads = check_threads(docs)

    for n in notes:
        print("Megjegyzés: " + n)
    if errors:
        print("RP-ADATHIBA (%d):" % len(errors))
        for e in errors:
            print("  - " + e)
        return 1
    print("RP-adatok rendben (%d fájl, %d párbeszéd-gráf, %d szál)." % (len(docs), n_graphs, n_threads))
    return 0


if __name__ == "__main__":
    sys.exit(main())
