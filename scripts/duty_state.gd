extends Node
## Rautópálya: az R2 GameState mellé kerülő új állapot (autoload: Duty).
## Ez a közös interfész a rendszerek között: mérők, eseménynapló, készlet, bizonyítékok, kánon.
## A mentés a GameState mentésébe ágyazva ("duty" kulcs) történik, a GameState.save/load_save hívja.

signal changed
signal incident_logged(entry: Dictionary)

const METERS := ["kod", "osztaly", "fegyelmi", "kovacs_trust"]
const METER_MAX := 10
const DREAD_MAX := 10
const PA63_ROUNDS := 7
const CIGS_PER_PACK := 20

## Az R2 hat befejezése, a kánon-választás lehetséges értékei (data/nights.json endings kulcsai).
const CANONS := ["hajnal", "kicserelt_falu", "kod", "uj_ellenor", "anya", "visszateres"]

var canon := ""                 ## az intróban választott R2-befejezés
var meters := {}                ## kod, osztaly, fegyelmi, kovacs_trust: 0..METER_MAX
var dread := 0                  ## éjszakán belüli feszültség, 0..DREAD_MAX; reggel nullázódik
var incident_log: Array = []    ## [{night, type, data, reported}] – a jelentések és az ellenőrzés alapja
var ammo_issued := 0            ## a fegyverkönyv szerint kiadott PA-63 töltény
var ammo_in_mag := 0            ## ténylegesen a tárban lévő töltény
var cigs := CIGS_PER_PACK
var evidence := {}              ## evidence_id -> "wall" | "hidden" | "seized"
var deductions: Array = []      ## elért következtetések (evidence_links.json id-k)
var notebook: Array = []        ## Szabó jegyzetfüzete: [{night, text}]
var crossings: Array = []       ## átkelési lapok (RpCrossingSheet.make_entry): a tálcán gyűlnek, a szemle is látja
var thoughts_seen := {}         ## Szabó belső monológja: sor-szöveg -> true (egy sor csak egyszer hangzik el)
var tower_seen := {}            ## éjszaka (szöveg) -> {state, features}: a torony összevetéséhez
var discipline := {}            ## a fegyelmi skála állapota (scripts/rp/procedures.gd kezeli)
var lies := 0                   ## hamis jelentés-mezők és tagadások (rejtett)
var lies_caught := 0


func _ready() -> void:
	reset()


func reset() -> void:
	canon = ""
	meters = {"kod": 2, "osztaly": 0, "fegyelmi": 0, "kovacs_trust": 2}
	dread = 0
	incident_log = []
	ammo_issued = 0
	ammo_in_mag = 0
	cigs = CIGS_PER_PACK
	evidence = {}
	deductions = []
	notebook = []
	crossings = []
	thoughts_seen = {}
	tower_seen = {}
	discipline = {}
	lies = 0
	lies_caught = 0
	changed.emit()


## Mérő változtatása, mindig a 0..METER_MAX tartományban.
func add_meter(meter: String, delta: int) -> void:
	assert(meter in METERS, "Unknown meter: " + meter)  # fejlesztői hibaüzenet, nem a játékosnak szól
	meters[meter] = clampi(int(meters.get(meter, 0)) + delta, 0, METER_MAX)
	changed.emit()


func meter(meter_name: String) -> int:
	return int(meters.get(meter_name, 0))


func add_dread(delta: int) -> void:
	dread = clampi(dread + delta, 0, DREAD_MAX)
	changed.emit()


## Eseménynapló: minden jelentésköteles vagy ellenőrizhető tény ide kerül.
## type például: "alarm", "patrol", "shot", "isolate", "anomaly", "kovacs_decision", "sabotage".
func log_incident(type: String, data := {}, reportable := true) -> Dictionary:
	var entry := {"night": GameState.night, "type": type, "data": data,
		"reportable": reportable, "reported": false}
	incident_log.append(entry)
	incident_logged.emit(entry)
	changed.emit()
	return entry


## A még be nem adott, jelentésköteles események az adott éjszakán.
## Amíg ez nem üres, a szolgálat nem zárható le (nincs időnyomás, csak kötelező beadás).
func pending_reports(n := -1) -> Array:
	if n < 0:
		n = GameState.night
	return incident_log.filter(func(e): return e.night == n and e.reportable and not e.reported)


func can_close_shift() -> bool:
	return pending_reports().is_empty() and ammo_accounted()


## A fegyverkönyv és a tár egyezik-e (kiadás mínusz leadott lövések = tárban lévő).
func ammo_accounted() -> bool:
	var shots := incident_log.filter(func(e): return e.night == GameState.night and e.type == "shot").size()
	return ammo_issued == 0 or ammo_issued - shots == ammo_in_mag


func issue_weapon() -> void:
	ammo_issued = PA63_ROUNDS
	ammo_in_mag = PA63_ROUNDS
	changed.emit()


## Reggel: a feszültség nullázódik, a fegyver visszakerül.
func end_night() -> void:
	dread = 0
	ammo_issued = 0
	ammo_in_mag = 0
	changed.emit()


func note(text: String) -> void:
	notebook.append({"night": GameState.night, "text": text})
	changed.emit()


func to_dict() -> Dictionary:
	return {"canon": canon, "meters": meters, "dread": dread, "incident_log": incident_log,
		"ammo_issued": ammo_issued, "ammo_in_mag": ammo_in_mag, "cigs": cigs,
		"evidence": evidence, "deductions": deductions, "notebook": notebook, "crossings": crossings,
		"thoughts_seen": thoughts_seen, "tower_seen": tower_seen,
		"discipline": discipline, "lies": lies, "lies_caught": lies_caught}


func from_dict(d: Dictionary) -> void:
	reset()
	canon = String(d.get("canon", ""))
	for m in METERS:
		meters[m] = clampi(int(d.get("meters", {}).get(m, meters[m])), 0, METER_MAX)
	dread = int(d.get("dread", 0))
	incident_log = d.get("incident_log", [])
	for e in incident_log:  # a JSON a számokat floatként adja vissza
		e.night = int(e.get("night", 1))
	ammo_issued = int(d.get("ammo_issued", 0))
	ammo_in_mag = int(d.get("ammo_in_mag", 0))
	cigs = int(d.get("cigs", CIGS_PER_PACK))
	evidence = d.get("evidence", {})
	deductions = d.get("deductions", [])
	notebook = d.get("notebook", [])
	for n in notebook:
		n.night = int(n.get("night", 1))
	crossings = d.get("crossings", [])
	for c in crossings:  # a JSON a számokat floatként adja vissza
		c.night = int(c.get("night", 1))
		for k in ["day", "month", "year"]:
			c.date[k] = int(c.date.get(k, 1))
	thoughts_seen = d.get("thoughts_seen", {})
	tower_seen = d.get("tower_seen", {})
	discipline = d.get("discipline", {})
	lies = int(d.get("lies", 0))
	lies_caught = int(d.get("lies_caught", 0))
	changed.emit()
