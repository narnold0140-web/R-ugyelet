extends RefCounted
class_name RpWeapon
## Lőfegyver-logika (PA-63, AMD-65). A döntés tiszta függvényekben (check_fire, resolve_outcome),
## az állapotot csak fire() változtatja a Duty-n keresztül. A megjelenítés visszafogott:
## csak jeleket ad (villanás, vágás, csend, füst); vér és test közelről nincs.

signal shot_fired(weapon_id: String, location: String)  ## 1 villanó képkocka, kemény vágás, 3 mp csend
signal target_dissolved(target_id: String)              ## hasonmás: köddé foszlik, nincs holttest
signal body_down(target_id: String)                     ## ember: holttest, vizsgálat (a jelenet csak a vágást mutatja)
signal no_effect(target_id: String)                     ## Köd-lény, amire a lövés nem hatott
signal fire_refused(reason: String)

const DATA_PATH := "res://data/rp/weapons.json"
const SILENCE_AFTER_SHOT := 3.0

static var _data: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		var f := FileAccess.open(DATA_PATH, FileAccess.READ)
		if f:
			var parsed: Variant = JSON.parse_string(f.get_as_text())
			if parsed is Dictionary:
				_data = parsed
	return _data


static func weapon_info(weapon_id: String) -> Dictionary:
	return data().get("weapons", {}).get(weapon_id, {})


## Tiszta döntés: lőhet-e. Visszaad: {ok: bool, reason: String}.
## reason: "" | "not_issued" | "empty" | "location" | "unlawful" | "withheld" | "unknown_weapon"
static func check_fire(weapon_id: String, location: String, situation: String, issued: bool,
		rounds: int, withheld: bool) -> Dictionary:
	var info := weapon_info(weapon_id)
	if info.is_empty():
		return {"ok": false, "reason": "unknown_weapon"}
	if withheld:
		return {"ok": false, "reason": "withheld"}
	if not issued:
		return {"ok": false, "reason": "not_issued"}
	if rounds <= 0:
		return {"ok": false, "reason": "empty"}
	if not (location in info.get("fire_locations", [])):
		return {"ok": false, "reason": "location"}
	if not data().get("lawful_situations", {}).has(situation):
		return {"ok": false, "reason": "unlawful"}
	return {"ok": true, "reason": ""}


## Tiszta kimenet egy célpontra. target: {id, kind: "human"|"double"|"fog_creature"}
## (a "is_double": true is elfogadott). A játékos előre nem tudhatja, melyik.
static func resolve_outcome(target: Dictionary, situation: String) -> Dictionary:
	var kind := String(target.get("kind", "double" if target.get("is_double", false) else "human"))
	match kind:
		"double":
			return {"outcome": "fog", "body": false, "investigation": false}
		"fog_creature":
			var hits: bool = situation in data().get("fog_creature_effective_situations", [])
			return {"outcome": "fog" if hits else "no_effect", "body": false, "investigation": false}
		_:
			return {"outcome": "body", "body": true, "investigation": true}


## Az aktuális állapot szerint (Duty). Az AMD-65 az I. felvonásban csak hivatkozás, nem adják ki.
func can_fire(location: String, situation: String, weapon_id := "pa63") -> bool:
	return _check(location, situation, weapon_id).ok


func _check(location: String, situation: String, weapon_id: String) -> Dictionary:
	var issued := Duty.ammo_issued > 0
	var rounds := Duty.ammo_in_mag
	if weapon_id != "pa63":
		var info := weapon_info(weapon_id)
		issued = GameState.night >= int(info.get("issued_from_night", 99))
		rounds = int(info.get("rounds", 0)) if issued else 0
	return check_fire(weapon_id, location, situation, issued, rounds,
		RpInspection.weapon_withheld(GameState.night))


## Lövés: a tár csökken, a Duty-ba jelentésköteles "shot" kerül; ember esetén "investigation" is.
## Visszaad: a kimenet ({outcome, body, investigation}) vagy {} ha nem lehetett lőni.
func fire(target: Dictionary, location: String, situation: String, weapon_id := "pa63") -> Dictionary:
	var chk := _check(location, situation, weapon_id)
	if not chk.ok:
		fire_refused.emit(chk.reason)
		return {}
	if weapon_id == "pa63":
		Duty.ammo_in_mag -= 1
	var out := resolve_outcome(target, situation)
	var tid := String(target.get("id", ""))
	Duty.log_incident("shot", {"weapon": weapon_id, "location": location, "situation": situation,
		"target": tid, "outcome": out.outcome}, true)
	if out.investigation:
		Duty.log_incident("investigation", {"target": tid, "location": location}, false)
	shot_fired.emit(weapon_id, location)
	match String(out.outcome):
		"fog":
			target_dissolved.emit(tid)
		"body":
			body_down.emit(tid)
		_:
			no_effect.emit(tid)
	return out
