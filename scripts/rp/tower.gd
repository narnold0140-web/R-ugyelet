extends Scene25D
class_name RpTower
## Őrtorony (4. ágens): ujjal húzható 2.5D panoráma, távcső-nagyítás, éjszakánként saját
## panoráma, amelynek állapotát (eszkaláció / semleges / deeszkaláció) a Köd-szint választja ki.
## Bodóné éjről éjre közelebb áll; a visszaintegetés jelzőt ír. A riasztás megerősítése vagy
## téves riasztásnak minősítése Duty "alarm" eseményt naplóz. Nincs időnyomás: a döntés kivárható.
##
## ctx (a router adja): night, kod, alarm {sector, source}, camera (bool), visit (bool, alapból igaz).

signal alarm_decided(verdict: String, entry: Dictionary)
signal photo_requested(info: Dictionary)
signal waved_back(night: int)
signal zoom_changed(on: bool)

const THOUGHT_SLOT := Rect2(140, 84, 1000, 64)   ## Szabó gondolata: fent, a fejléc alatt (a linksor lent)
const VERDICT_CONFIRMED := "megerositett"
const VERDICT_FALSE := "teves"
const FLAG_VISIT := "torony_n%d"
const FLAG_WAVE := "bodone_integetes_n%d"
const BODONE_ART := "res://art/rp/characters/bodone_alak.png"
const BODONE_REGION := Rect2(285, 250, 445, 1060)   ## az alak befoglaló téglalapja a képen (1024×1536)

var night := 1
var kod := 0
var state_id := ""
var panorama: Dictionary = {}       ## az éjszaka panorámája (title, art, states)
var state: Dictionary = {}          ## a kiválasztott állapot (tint, fog, features)
var bodone: Dictionary = {}         ## {pos, scale} vagy üres, ha ma nincs ott
var alarm: Dictionary = {}          ## {sector, source}; üres, ha csak telex-ellenőrzés
var decided := false
var bodone_seen := false            ## a látogatás alatt Bodóné valaha a látott képrészen volt-e
var camera_enabled := false
var fog_amount := 0.0
var fog_material: ShaderMaterial    ## az 5. ágens köd-shadere: "density" paramétert kap

var zoomed := false
var zoom_level := 2.5
var center := Vector2.ZERO          ## a nézet közepe panoráma-pixelben
var pano_size := Vector2.ZERO

var _features_view: Control
var _bodone_btn: Button
var _mask: Control
var _bar: HBoxContainer
var _header: Label
var _btn_zoom: Button
var _btn_photo: Button
var _btn_confirm: Button
var _btn_false: Button
var _dragging := false
var _bodone_tex: Texture2D
var _painted := false


func setup(id: String, data: Dictionary, context := {}) -> void:
	super.setup(id, data, context)
	var tw: Dictionary = data.get("tower", {})
	night = int(context.get("night", GameState.night))
	kod = int(context.get("kod", Duty.meter("kod")))
	alarm = context.get("alarm", {})
	camera_enabled = bool(context.get("camera", false))
	zoom_level = float(tw.get("zoom", 2.5))
	panorama = panorama_for_night(tw, night)
	state_id = state_for_kod(kod, tw.get("kod_states", []))
	state = panorama.get("states", {}).get(state_id, {})
	bodone = bodone_for_night(tw, night)
	fog_amount = float(state.get("fog", 0.0))
	if bool(context.get("visit", true)):
		GameState.flags[FLAG_VISIT % night] = true


# --- Adatválasztás (statikus, tesztelhető) ------------------------------

## A Köd-szint alapján az állapot: az első, amelynek max-a eléri a kod értéket.
static func state_for_kod(kod_level: int, states: Array) -> String:
	for s in states:
		if kod_level <= int(s.get("max", 10)):
			return String(s.id)
	return String(states[-1].id) if not states.is_empty() else "semleges"


## Az éjszaka saját panorámája; ha nincs megírva, a "default".
static func panorama_for_night(tw: Dictionary, n: int) -> Dictionary:
	var p: Dictionary = tw.get("panoramas", {})
	return p.get(str(n), p.get("default", {}))


## Bodóné helye: az éjszakáé, vagy a legutóbbi korábbi éjszakáé (ott marad, ahová eljutott).
static func bodone_for_night(tw: Dictionary, n: int) -> Dictionary:
	var b: Dictionary = tw.get("bodone", {})
	var best := -1
	for k in b:
		var kn := int(k)
		if kn <= n and kn > best:
			best = kn
	return b.get(str(best), {}) if best >= 0 else {}


## Minden toronyéjszakán visszaintegetett-e (a befejezés-feltételhez).
static func waved_every_tower_night() -> bool:
	var any := false
	for k in GameState.flags:
		var key := String(k)
		if key.begins_with("torony_n") and GameState.flags[k] == true:
			any = true
			if GameState.flags.get(FLAG_WAVE % int(key.trim_prefix("torony_n")), false) != true:
				return false
	return any


# --- Felépítés ----------------------------------------------------------

func _build() -> void:
	var tw: Dictionary = loc.get("tower", {})
	layer_root = Control.new()
	layer_root.name = "Panorama"
	layer_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(layer_root)
	var art := String(panorama.get("art", "")).replace("{state}", state_id)
	_painted = art != "" and ResourceLoader.exists(art)
	if _painted:
		_add_layer({"id": "festett", "depth": 0.5, "art": art})
	else:
		for l in loc.get("layers", []):
			_add_layer(l)
	if state.has("tint"):
		layer_root.modulate = to_color(state.tint)
	_features_view = Control.new()
	_features_view.name = "Features"
	_features_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_features_view.draw.connect(_draw_features)
	layer_root.add_child(_features_view)
	var fl := String(tw.get("feature_layer", ""))
	for i in _layers.size():
		if _layers[i].name == "L_" + fl:
			layer_root.move_child(_features_view, _layers[i].get_index() + 1)
	fog_slot = Control.new()
	fog_slot.name = "FogSlot"
	fog_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fog_slot)
	fog_slot.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if fog_material:
		fog_material.set_shader_parameter("density", fog_amount)
	if not bodone.is_empty():
		_bodone_btn = Button.new()
		_bodone_btn.name = "Bodone"
		_bodone_btn.flat = true
		_bodone_btn.focus_mode = Control.FOCUS_NONE
		_bodone_btn.tooltip_text = "Az integető alak"
		for s in ["normal", "hover", "pressed", "focus", "disabled"]:  # csak érintési terület, a képen semmi
			_bodone_btn.add_theme_stylebox_override(s, StyleBoxEmpty.new())
		_bodone_btn.pressed.connect(wave_back)
		layer_root.add_child(_bodone_btn)
	_mask = Control.new()
	_mask.name = "Binocular"
	_mask.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mask.draw.connect(_draw_mask)
	add_child(_mask)
	_mask.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	_relayout()


func _build_ui() -> void:
	RpThought.push_slot(self, THOUGHT_SLOT)
	_header = Label.new()
	_header.add_theme_color_override("font_color", Color(1.0, 0.72, 0.4))
	_header.add_theme_font_size_override("font_size", 20)
	_header.add_theme_constant_override("outline_size", 6)
	_header.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	_header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_header)
	_header.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_header.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_header.offset_top = 14
	_bar = HBoxContainer.new()
	_bar.add_theme_constant_override("separation", 30)
	add_child(_bar)
	_bar.anchor_left = 0.5
	_bar.anchor_right = 0.5
	_bar.anchor_top = 1.0
	_bar.anchor_bottom = 1.0
	_bar.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_bar.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_bar.offset_bottom = -18
	_btn_zoom = _ui_btn("Távcső", func(): set_zoom(not zoomed))
	_btn_photo = _ui_btn("Fénykép", take_photo)
	_btn_confirm = _ui_btn("Riasztás megerősítése", func(): decide_alarm(true))
	_btn_false = _ui_btn("Téves riasztás", func(): decide_alarm(false))
	_refresh_ui()


func _ui_btn(text: String, cb: Callable) -> Button:
	var b := RpUi.link(text, cb)  # keret nélküli szöveglink: a panoráma szabad marad
	_bar.add_child(b)
	return b


func _refresh_ui() -> void:
	if _bar == null:
		return
	_btn_zoom.text = "Távcső le" if zoomed else "Távcső"
	_btn_photo.visible = camera_enabled
	var open := not alarm.is_empty() and not decided
	_btn_confirm.visible = open
	_btn_false.visible = open
	if alarm.is_empty():
		_header.text = String(panorama.get("title", "Őrtorony"))
	elif decided:
		_header.text = "Riasztás – %s. szektor: elbírálva" % String(alarm.get("sector", "?"))
	else:
		_header.text = "Riasztás – %s. szektor" % String(alarm.get("sector", "?"))


func _relayout() -> void:
	var vs := view_size()
	var tw: Dictionary = loc.get("tower", {})
	pano_size = Vector2(vs.x * float(tw.get("pano_width", 3.0)), vs.y)
	if center == Vector2.ZERO:
		center = pano_size * 0.5
	layer_root.size = pano_size
	var layer_defs: Array = [] if _painted else loc.get("layers", [])
	for i in _layers.size():
		var r := to_rect(layer_defs[i].get("rect", [0, 0, 1, 1]) if i < layer_defs.size() else [0, 0, 1, 1])
		var holder := _layers[i]
		holder.position = r.position * pano_size
		holder.size = r.size * pano_size
	_features_view.position = Vector2.ZERO
	_features_view.size = pano_size
	_features_view.queue_redraw()
	if _bodone_btn:
		var bs := _bodone_size()
		_bodone_btn.size = Vector2(maxf(bs.x * 1.6, 28), maxf(bs.y * 1.1, 40))
		_bodone_btn.position = _pano_pos(bodone.pos) - Vector2(_bodone_btn.size.x * 0.5, _bodone_btn.size.y)
	_clamp_center()
	_apply_sway()
	_mask.queue_redraw()


func _pano_pos(p: Variant) -> Vector2:
	var a: Array = p
	return Vector2(float(a[0]), float(a[1])) * pano_size


func _bodone_size() -> Vector2:
	var h := 80.0 * float(bodone.get("scale", 0.4)) * (pano_size.y / DESIGN.y)
	return Vector2(h * 0.4, h)


# --- Kamera: húzás, távcső ----------------------------------------------

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_dragging = event.pressed
		if event.double_click:
			set_zoom(not zoomed, event.position)
		accept_event()
	elif event is InputEventMouseMotion and _dragging:
		pan_by(-event.relative)
		accept_event()


## Húzás nézet-pixelben (az ujj mozgásával ellentétes irányba néz a kamera).
func pan_by(delta_view: Vector2) -> void:
	center += delta_view / current_zoom()
	_clamp_center()
	_apply_sway()


func set_zoom(on: bool, focus_view: Variant = null) -> void:
	if focus_view != null and on:
		center = view_to_pano(focus_view)
	zoomed = on
	_clamp_center()
	_apply_sway()
	_mask.queue_redraw()
	_refresh_ui()
	zoom_changed.emit(on)


func current_zoom() -> float:
	return zoom_level if zoomed else 1.0


func view_to_pano(p: Vector2) -> Vector2:
	return center + (p - view_size() * 0.5) / current_zoom()


## A panoráma látható része panoráma-pixelben.
func view_rect_pano() -> Rect2:
	var half := view_size() * 0.5 / current_zoom()
	return Rect2(center - half, half * 2.0)


func _clamp_center() -> void:
	var half := view_size() * 0.5 / current_zoom()
	center.x = clampf(center.x, half.x, maxf(half.x, pano_size.x - half.x))
	center.y = clampf(center.y, half.y, maxf(half.y, pano_size.y - half.y))


func _apply_sway() -> void:
	if layer_root == null:
		return
	var z := current_zoom()
	layer_root.scale = Vector2(z, z)
	layer_root.position = view_size() * 0.5 - center * z - _sway * 0.5
	if not bodone_seen and not bodone.is_empty() and pano_size != Vector2.ZERO:
		bodone_seen = view_rect_pano().has_point(_pano_pos(bodone.pos))


# --- Feladatok ----------------------------------------------------------

func visible_features() -> Array:
	var r := view_rect_pano()
	var out := []
	for f in state.get("features", []):
		if r.has_point(_pano_pos(f.pos)):
			out.append(String(f.id))
	if not bodone.is_empty() and r.has_point(_pano_pos(bodone.pos)):
		out.append("bodone")
	return out


## Visszaintegetés Bodónénak: éjszakánként egyszer, jelzőt ír (bodone_integetes_n<éj>).
func wave_back() -> bool:
	if bodone.is_empty():
		return false
	var key := FLAG_WAVE % night
	if GameState.flags.get(key, false) == true:
		return false
	GameState.flags[key] = true
	waved_back.emit(night)
	return true


## Fénykép: a fényképező (3. éjtől) horgonya. A kép tartalmát a bizonyítékfal / fotó-rendszer dolgozza fel.
func take_photo() -> Dictionary:
	if not camera_enabled:
		return {}
	var info := {"night": night, "location": "torony", "state": state_id, "zoomed": zoomed,
		"center": center / pano_size, "features": visible_features(),
		"bodone": "bodone" in visible_features()}
	photo_requested.emit(info)
	return info


## Riasztás megerősítése (true) vagy téves riasztásnak minősítése (false). Jelentésköteles
## Duty "alarm" eseményt naplóz; riasztásonként egyszer.
func decide_alarm(confirmed: bool) -> Dictionary:
	if alarm.is_empty() or decided:
		return {}
	decided = true
	var verdict := VERDICT_CONFIRMED if confirmed else VERDICT_FALSE
	var data := {"sector": String(alarm.get("sector", "")), "source": String(alarm.get("source", "jelzopult")),
		"verdict": verdict, "panorama": state_id, "features_seen": visible_features(), "zoomed": zoomed}
	var entry: Dictionary = Duty.log_incident("alarm", data, true)
	_refresh_ui()
	alarm_decided.emit(verdict, entry)
	return entry


# --- Rajz (helyőrző, amíg nincs festett panoráma) -----------------------

func _draw_features() -> void:
	var k := pano_size.y / DESIGN.y
	for f in state.get("features", []):
		var p := _pano_pos(f.pos)
		var s := float(f.get("scale", 1.0)) * k
		match String(f.get("kind", "")):
			"light":
				var c := to_color(f.get("color", [1.0, 0.62, 0.28]))
				for i in 5:
					var lp := p + Vector2(i * 46.0 * k, 0)
					_features_view.draw_circle(lp, 10.0 * s, Color(c, 0.18))
					_features_view.draw_circle(lp, 3.0 * s, c)
			"window":
				var wc := to_color(f.get("color", [0.95, 0.8, 0.45]))
				for i in int(f.get("count", 3)):
					_features_view.draw_rect(Rect2(p + Vector2(i * 14.0 * k, (i % 2) * 6.0 * k), Vector2(6, 5) * k), wc)
			"figure":
				_draw_figure(p, 60.0 * s, Color(0.02, 0.03, 0.03), false)
			"truck":
				_features_view.draw_rect(Rect2(p - Vector2(34, 14) * k, Vector2(68, 14) * k), Color(0.05, 0.05, 0.05))
				if f.get("lights", false):
					_features_view.draw_circle(p + Vector2(34, -4) * k, 3.0 * k, Color(1.0, 0.75, 0.4))
					_features_view.draw_circle(p + Vector2(34, -10) * k, 3.0 * k, Color(1.0, 0.75, 0.4))
	if not bodone.is_empty():
		var bs := _bodone_size()
		var feet := _pano_pos(bodone.pos)
		if ResourceLoader.exists(BODONE_ART):  # a festett integető alak, a panoráma fényéhez sötétítve
			if _bodone_tex == null:  # tartott hivatkozás: különben a rajzolás után felszabadul, és fehér marad
				_bodone_tex = load(BODONE_ART)
			var sz := Vector2(bs.y * BODONE_REGION.size.x / BODONE_REGION.size.y, bs.y)
			_features_view.draw_texture_rect_region(_bodone_tex, Rect2(feet - Vector2(sz.x * 0.5, sz.y), sz),
				BODONE_REGION, Color(0.55, 0.58, 0.56))
		else:
			_draw_figure(feet, bs.y, Color(0.06, 0.07, 0.07), true)


## Egyszerű sziluett; Bodóné felemelt karral integet.
func _draw_figure(feet: Vector2, h: float, c: Color, waving: bool) -> void:
	var w := h * 0.28
	_features_view.draw_rect(Rect2(feet + Vector2(-w * 0.5, -h * 0.8), Vector2(w, h * 0.8)), c)
	_features_view.draw_circle(feet + Vector2(0, -h * 0.9), h * 0.1, c)
	if waving:
		_features_view.draw_line(feet + Vector2(w * 0.4, -h * 0.72), feet + Vector2(w * 1.2, -h * 1.05), c, maxf(2.0, h * 0.06))


func _draw_mask() -> void:
	if not zoomed:
		return
	var vs := view_size()
	var r := vs.y * 0.36
	var c := vs * 0.5
	var left := _circle(c - Vector2(r * 0.72, 0), r)
	var right := _circle(c + Vector2(r * 0.72, 0), r)
	var merged := Geometry2D.merge_polygons(left, right)
	if merged.is_empty():
		return
	var lens: PackedVector2Array = merged[0]
	var black := Color(0.0, 0.0, 0.0, 0.96)
	var halves := [PackedVector2Array([Vector2.ZERO, Vector2(vs.x, 0), Vector2(vs.x, c.y), Vector2(0, c.y)]),
		PackedVector2Array([Vector2(0, c.y), Vector2(vs.x, c.y), vs, Vector2(0, vs.y)])]
	for half in halves:
		for poly in Geometry2D.clip_polygons(half, lens):
			_mask.draw_colored_polygon(poly, black)
	var outline := lens.duplicate()
	outline.append(lens[0])
	_mask.draw_polyline(outline, Color(0.02, 0.02, 0.02), 6.0)


static func _circle(c: Vector2, r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 64:
		var a := TAU * i / 64.0
		pts.append(c + Vector2(cos(a), sin(a)) * r)
	return pts
