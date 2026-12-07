class_name RpMonologue
## Szabó belső monológja (data/rp/monologue.json). Fáradt irónia; a feszültséggel erősödik:
## 0–3 „calm” (fáradt), 4–6 „nervous” (erőltetett, félbehagyott), 7–10 „black” (fekete humor).
## Egy sor csak egyszer hangzik el (Duty.thoughts_seen), amíg a csoportban van még új; ha elfogy, a csoport
## elölről kezdődik. A sávban elfogyott sor helyett a szomszédos sávból választ. Soha nem súgja a választ.

const DATA := "res://data/rp/monologue.json"
const BAND_ORDER := {"calm": ["calm", "nervous", "black"], "nervous": ["nervous", "black", "calm"],
	"black": ["black", "nervous", "calm"]}

static var _pools := {}


static func pools() -> Dictionary:
	if _pools.is_empty() and FileAccess.file_exists(DATA):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA))
		_pools = d.get("pools", {}) if d is Dictionary else {}
	return _pools


static func band_for(dread: int) -> String:
	return "calm" if dread <= 3 else ("nervous" if dread <= 6 else "black")


## Egy sor a csoportból (üres, ha nincs megfelelő). ctx: {"ch_id": aktuális átkelő}.
static func pick(pool: String, ctx := {}) -> String:
	var ok: Array = (pools().get(pool, []) as Array).filter(func(l): return _eligible(l, ctx))
	if ok.is_empty():
		return ""
	if ok.all(func(l): return Duty.thoughts_seen.has(_key(pool, l))):
		for l in ok:  # minden elhangzott: a csoport elölről kezdődik
			Duty.thoughts_seen.erase(_key(pool, l))
	var fresh := ok.filter(func(l): return not Duty.thoughts_seen.has(_key(pool, l)))
	var own := fresh.filter(func(l): return String(l.get("for", "")) != "")  # az átkelőhöz kötött sor előbb
	if not own.is_empty():
		fresh = own
	for b in BAND_ORDER[band_for(Duty.dread)]:
		var cand := fresh.filter(func(l): return String(l.get("band", b)) == b)
		if not cand.is_empty():
			var l: Dictionary = cand[GameState.rng.randi() % cand.size()]
			Duty.thoughts_seen[_key(pool, l)] = true
			return TranslationServer.translate(String(l.t))
	return ""


## Belépés a toronyba: előbb arra reagál, ami az előző toronyéjszakához képest változott, aztán a
## panoráma Köd-állapotára, végül egy általános belépő sorra. Elmenti, mit látott ma (Duty.tower_seen).
static func tower_enter(night: int, state_id: String, features: Array) -> String:
	var now := {"state": state_id, "features": features}
	var prev := {}
	for n in range(night - 1, 0, -1):
		if Duty.tower_seen.has(str(n)):
			prev = Duty.tower_seen[str(n)]
			break
	Duty.tower_seen[str(night)] = now
	var tries: Array = []
	if not prev.is_empty():
		var had: Array = prev.get("features", [])
		if "bodone" in features:
			tries.append("tower.changed.bodone_closer" if "bodone" in had else "tower.changed.bodone_new")
		if String(prev.get("state", "")) != state_id:
			tries.append("tower.changed.state")
		if features.any(func(f): return not f in had and f != "bodone"):
			tries.append("tower.changed.new_feature")
	tries.append("tower.state." + state_id)
	tries.append("enter.torony")
	for p in tries:
		var t := pick(p)
		if t != "":
			return t
	return ""


## Távcsővel: az első olyan látható dologra, amelyre ezen a látogatáson még nem reagált.
static func tower_zoom(visible: Array, said: Dictionary) -> String:
	for f in visible:
		if said.has(f):
			continue
		said[f] = true
		var t := pick("tower.zoom." + String(f).trim_suffix("_2"))  # a második azonos alak ugyanaz a csoport
		if t != "":
			return t
	return ""


static func _key(pool: String, l: Dictionary) -> String:
	return pool + "|" + String(l.t)


static func _eligible(l: Dictionary, ctx: Dictionary) -> bool:
	if GameState.night < int(l.get("night_min", 1)) or GameState.night > int(l.get("night_max", 99)):
		return false
	var trust := Duty.meter("kovacs_trust")
	if trust < int(l.get("trust_min", 0)) or trust > int(l.get("trust_max", 99)):
		return false
	if l.has("for") and String(l.for) != String(ctx.get("ch_id", "")):
		return false
	return not l.has("if") or GameState._cond_ok(l.if)
