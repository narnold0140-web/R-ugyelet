extends Node
## A Motion-segédek (scripts/rp/motion.gd) önellenőrzése: rugó képkocka-függetlensége és
## túllövés-mentessége, görbék, pecsét-idővonal, determinisztikus lenyomat, gépi ütem, remegés.

const M := preload("res://scripts/rp/motion.gd")

var failed := 0


func _check(ok: bool, what: String) -> void:
	print(("  OK   " if ok else "  HIBA ") + what)
	if not ok:
		failed += 1


func _run_spring(dt: float, total: float, omega: float) -> Vector2:
	var s := Vector2(0.0, 0.0)
	var t := 0.0
	while t < total - 1e-9:
		s = M.spring_step(s.x, s.y, 1.0, omega, dt)
		t += dt
	return s


func _ready() -> void:
	# Rugó: 30, 60, 144 fps ugyanoda visz (zárt alak).
	var a := _run_spring(1.0 / 30.0, 0.3, M.SPRING_PAPER)
	var b := _run_spring(1.0 / 60.0, 0.3, M.SPRING_PAPER)
	var c := _run_spring(1.0 / 120.0, 0.3, M.SPRING_PAPER)
	_check(absf(a.x - b.x) < 1e-4 and absf(b.x - c.x) < 1e-4, "a rugó képkocka-független (%.5f %.5f %.5f)" % [a.x, b.x, c.x])
	var s := Vector2.ZERO
	var peak := 0.0
	for i in 600:
		s = M.spring_step(s.x, s.y, 1.0, M.SPRING_FOG, 1.0 / 60.0)
		peak = maxf(peak, s.x)
	_check(peak <= 1.0 + 1e-6, "a rugó nem lő túl (nincs visszapattanás)")
	_check(absf(s.x - 1.0) < 1e-3, "a Köd-rugó 10 s alatt beül")
	var settle := _run_spring(1.0 / 60.0, 6.64 / M.SPRING_PAPER, M.SPRING_PAPER)
	_check(absf(settle.x - 1.0) < 0.012, "omega/beülési idő: 99%% a megadott időre (%.4f)" % settle.x)

	# Görbék: monoton, 0→0, 1→1, nem lőnek túl.
	for curve in [M.EASE_AIM, M.EASE_DRAWER, M.EASE_PAPER]:
		var prev := 0.0
		var mono := true
		for i in 101:
			var y := M.bezier_ease(i / 100.0, curve)
			if y < prev - 1e-4 or y > 1.0 + 1e-4:
				mono = false
			prev = y
		_check(mono and M.bezier_ease(0.0, curve) == 0.0 and M.bezier_ease(1.0, curve) == 1.0, "a görbe monoton, nincs túllövés: %s" % curve)

	# Pecsét: ütés 675 ms-nál, 1 kockás lökés, utána legalább 400 ms csend.
	var tl := M.stamp_timeline_for(false)
	_check(is_equal_approx(float(tl.impact), 0.675), "az ütés 675 ms-nál van")
	_check(float(tl.settle_end) - float(tl.drop_end) >= M.SETTLE - 1e-6, "az ütés után legalább 400 ms mozdulatlanság")
	_check(not M.stamp_state(0.3).inked and M.stamp_state(0.3).shadow > 0.0, "közeledéskor csak az árnyék látszik")
	_check(M.stamp_state(0.69).shove > 0.0 and M.stamp_state(0.75).shove == 0.0, "a lökés egyetlen 24 fps-es kocka")
	_check(M.stamp_state(0.0, true).inked, "csökkentett mozgásnál a pecsét azonnal megjelenik")
	_check(M.stamp_state(0.5).blur > M.stamp_state(0.6).blur, "az árnyék közeledve élesedik")

	# Lenyomat: determinisztikus, mindegyik más.
	var s1 := M.make_stamp(Vector2(0.5, 0.5), 42)
	var s2 := M.make_stamp(Vector2(0.5, 0.5), 42)
	var s3 := M.make_stamp(Vector2(0.5, 0.5), 43)
	_check(JSON.stringify(s1) == JSON.stringify(s2), "ugyanabból a seedből ugyanaz a lenyomat")
	_check(s1.angle != s3.angle and absf(rad_to_deg(s1.angle)) <= 6.0, "más seed más lenyomat, a ferdeség pár fok")
	_check(JSON.parse_string(JSON.stringify(s1)) is Dictionary, "a lenyomat JSON-ba menthető")
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/rp_ink.gdshader")
	var many := []
	for i in 6:
		many.append(M.make_stamp(Vector2(0.2, 0.2), i))
	M.apply_stamps(mat, many)
	_check(int(mat.get_shader_parameter("stamp_count")) == 4, "legfeljebb 4 lenyomat kerül az anyagba")

	# Gépek: telex pontosan 50 baud, léptetve.
	var tx := M.telex_delays("ATVEVE")
	_check(tx.size() == 6 and is_equal_approx(tx[0], 0.15) and is_equal_approx(tx[5], 0.15), "telex: 150 ms karakterenként")
	_check(M.mech_steps(0.149) == 0 and M.mech_steps(0.15) == 1 and M.mech_steps(0.31) == 2, "gépi léptetés: nincs köztes állapot")
	var td := M.type_delays("ab\ncd", 7)
	_check(td.size() == 5 and is_equal_approx(td[2], M.TYPE_CR), "írógép: kocsi-vissza a sor végén")
	_check(M.type_delays("abc", 7) == M.type_delays("abc", 7), "írógép-ütem determinisztikus")

	# Ember: remegés csak dread mellett, csökkentett mozgásnál nincs, korlátos.
	_check(M.tremor_offset(1.234, 0.0) == Vector2.ZERO, "dread nélkül nincs remegés")
	_check(M.tremor_offset(1.234, 1.0, true) == Vector2.ZERO, "csökkentett mozgásnál nincs remegés")
	var maxlen := 0.0
	for i in 500:
		maxlen = maxf(maxlen, M.tremor_offset(i * 0.0037, 1.0).length())
	_check(maxlen > 0.3 and maxlen <= M.TREMOR_MAX_PX * 1.2, "a remegés látható, de korlátos (%.2f px)" % maxlen)

	# Köd: fiók-menetrend determinisztikus, pihenőkkel, csökkentett módban lassabb.
	var sch := M.drawer_schedule(5, 3)
	_check(JSON.stringify(sch) == JSON.stringify(M.drawer_schedule(5, 3)), "a fiók-menetrend determinisztikus")
	var seg0: Vector2 = sch[0]
	var seg1: Vector2 = sch[1]
	_check(seg1.x - seg0.y >= M.DRAWER_REST_MIN - 1e-4, "két csúszás között pihen")
	_check(M.drawer_progress(seg0.y + 0.1, sch) == 1.0 and M.drawer_progress(seg0.x - 0.01, sch) == 0.0, "pihenő alatt a réteg áll")
	var slow: Vector2 = M.drawer_schedule(5, 1, true)[0]
	_check(slow.y - slow.x > seg0.y - seg0.x, "csökkentett mozgásnál a Köd lassabb")

	# Példány: reduced jel, átugrás a végállapotba.
	var inst: Node = M.new()
	add_child(inst)
	var got := [false]
	inst.reduced_changed.connect(func(on: bool) -> void: got[0] = on)
	inst.reduced = true
	_check(got[0] and is_equal_approx(inst.fog_speed_scale(), M.REDUCED_FOG_SCALE), "reduced kapcsoló jelez és lassítja a Ködöt")
	var box := Node2D.new()
	add_child(box)
	var tw := create_tween()
	tw.tween_property(box, "position:x", 100.0, 5.0)
	inst.bind_skip(tw)
	inst.request_skip()
	_check(is_equal_approx(box.position.x, 100.0), "átugrás: a tween a végállapotba lép")

	print("\n" + ("MINDEN RENDBEN" if failed == 0 else "%d HIBA" % failed))
	get_tree().quit(0 if failed == 0 else 1)
