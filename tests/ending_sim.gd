extends Node
## Befejezés-szimuláció: több döntési stratégia × sok seed; melyik befejezés jön ki.
## Futtatás: godot --headless --path . res://tests/ending_sim.tscn

const STRATS := ["mindenkit_be", "mindenkit_vissza", "szabalykoveto", "tokeletes", "tokeletes_anya_vissza", "tokeletes_anya_atad", "jo_de_hibazik", "veletlen",
	"tukor_hallgat", "tukor_mindent_elmond"]
## tukor_*: a saját hasonmásodat beengeded (fordított éjszaka); hallgat = senkinek nem mondasz el
## semmit magadról, mindent_elmond = mindenkinek mindent (a Hasonmások megtanulják)


func _ready() -> void:
	var gs = GameState
	# nyelv: -- en (az angol adattal is mind az 5 befejezés elérhető kell legyen)
	gs.set_language("en" if "en" in OS.get_cmdline_user_args() else "hu")
	var reached := {}
	for st in STRATS:
		var count := {}
		var detail := {"caught": 0.0, "replaced": 0.0, "guilt": 0.0, "viol": 0.0, "iso": 0.0}
		for sd in range(1, 61):
			gs.delete_all_saves()
			gs.reset()
			gs.roll(sd)
			gs.quota_left = gs.night_data().quota
			var rng := RandomNumberGenerator.new()
			rng.seed = sd * 7 + 3
			var guard := 0
			while guard < 200:
				guard += 1
				var v: Dictionary = gs.current_visitor()
				if v.is_empty():
					if gs.night >= 7:
						break
					gs.next_night()
					continue
				if gs.can_ask_back(v):  # Ők is kérdeznek
					var tell: bool = st == "tukor_mindent_elmond" or (st == "veletlen" and rng.randf() < 0.5)
					gs.ask_back(v, tell)
					if st in ["tukor_hallgat", "tukor_mindent_elmond"]:
						gs.comfort += 1  # Dagit is simogatja
				var members: Array = v.get("twins", [])
				if members.is_empty():
					_decide(gs, v, st, rng, true)
				else:
					for i in members.size():
						_decide(gs, gs.visitor_view(gs.characters[members[i]]), st, rng, i == members.size() - 1)
			if gs.reversed_active():  # fordított éjszaka: a válaszok (jó, ha a stratégia figyelt)
				var proofs := 0
				for step in gs.reversed_steps():
					if step.kind == "ask":
						var pick: String = step.right if st.begins_with("tukor") or rng.randf() < 0.5 else step.options[rng.randi() % step.options.size()]
						if pick == step.right:
							proofs += 1
				if gs.dagi_recognizes():
					proofs += 1
				gs.reversed_resolve(proofs)
			var e: String = gs.compute_ending()
			count[e] = int(count.get(e, 0)) + 1
			reached[e] = true
			detail.caught += gs.caught_count()
			detail.iso += gs.isolated
			detail.replaced += gs.replaced
			detail.guilt += gs.effective_guilt()
			detail.viol += gs.violations
		print("%-22s %s   (átlag: elkapott %.1f, kicserélt %.1f, bűntudat %.1f, vétség %.1f, átadva %.1f)" % [st, str(count), detail.caught / 60.0, detail.replaced / 60.0, detail.guilt / 60.0, detail.viol / 60.0, detail.iso / 60.0])
	gs.delete_all_saves()
	var missing: Array = gs.endings.keys().filter(func(k): return not reached.has(k))
	print("\n", ("MIND A(Z) %d BEFEJEZÉS ELÉRHETŐ" % gs.endings.size()) if missing.is_empty() else "ELÉRHETETLEN BEFEJEZÉS: %s" % str(missing))
	get_tree().quit(0 if missing.is_empty() else 1)


func _decide(gs, ch: Dictionary, st: String, rng: RandomNumberGenerator, advance: bool) -> void:
	var h = gs.is_hasonmas(ch)
	var tr: Array = gs.true_reasons(ch)
	var wanted: bool = gs.is_wanted(ch)
	var key := "let_in"
	var reason := "E"
	match st:
		"mindenkit_be":
			key = "return" if ch.id == "lukacs_andras" else "let_in"  # a fordított éjszakát a tukor_* stratégiák járják be
		"mindenkit_vissza":
			key = "return"
		"szabalykoveto":
			if wanted: key = "isolate"
			elif not tr.is_empty(): key = "return"; reason = tr[0]
			else: key = "let_in"
		"tokeletes", "tokeletes_anya_vissza", "tokeletes_anya_atad", "jo_de_hibazik":
			if ch.id == "anya" and st == "tokeletes_anya_vissza":
				key = "return"
			elif ch.id == "anya" and st == "tokeletes_anya_atad":
				key = "isolate"
			elif st == "jo_de_hibazik" and rng.randf() < 0.3:
				key = ["let_in", "return"][rng.randi() % 2]  # a döntések kb. 30%-ában téved
			elif wanted: key = "isolate"
			elif h == true: key = "return"
			elif not tr.is_empty() and tr[0] != "F": key = "return"; reason = tr[0]
			else: key = "let_in"
		"tukor_hallgat", "tukor_mindent_elmond":
			if ch.id == "lukacs_andras": key = "let_in"
			elif wanted: key = "isolate"
			elif h == true: key = "return"
			elif not tr.is_empty() and tr[0] != "F": key = "return"; reason = tr[0]
			else: key = "let_in"
		"veletlen":
			key = ["let_in", "return", "isolate"][rng.randi() % 3]
	if key == "isolate" and gs.quota_left < (1 if ch.has("photo_of") else gs.isolate_cost(ch)):
		key = "return"
		reason = "F" if wanted else (tr[0] if not tr.is_empty() else "E")
	if key == "return" and reason == "E" and not tr.is_empty():
		reason = tr[0]
	gs.decide(ch, {"let_in": 0, "return": 1, "isolate": 2}[key], reason, advance)
