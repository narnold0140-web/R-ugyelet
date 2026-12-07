class_name RpHands
extends Control
## Szabó keze. Minden kézzel végzett cselekvés: pislogás → a pult közelképe → a kéz elvégzi a mozdulatot →
## pislogás vissza. A közelképen fent az ablak: mögötte, életlenül, ott áll az aktuális átkelő.
## Mozgásnyelv (docs/MOTION.md): súlyos, lassú be- és kicsúszás, nincs rugózás; a pecsétnél az árnyék
## közeledik és élesedik, ütés 1 kockás lökéssel, utána csend. Egy koppintás a végére ugrik; csökkentett
## mozgásnál nincs pislogás-animáció. A kéz a feszültséggel finoman remeg (csak látvány).

signal finished

const DESK := "res://art/rp/env/fulke/pult_kozeli.png"
const HAND_STAMP := "res://art/rp/hands/kez_pecset.png"
const BLINK := 0.12
const WINDOW_CUT := Rect2(567, 0, 713, 126)          ## az ablaküveg a közelképen (1280×720-ban)
const SHEET_AT := Vector2(720, 466)                   ## a lap közepe a zöld alátéten
const SHEET_SCALE := 0.72
const TRAY_AT := Vector2(1146, 250)                   ## a papírtálca
const HAND_SCALE := 0.85                              ## a kézkép (1536×1024) jobb széle a képernyőn túl ér
const HAND_GRIP := Vector2(935, 760)                  ## a bélyegző talpa a kéz-képen

var busy := false
var _skip := false
var _t := 0.0
var _hand_base := Vector2.ZERO
var _stage: Control
var _visitor: TextureRect
var _sheet: RpCrossingSheet
var _hand: TextureRect
var _shadow: Control
var _shadow_state := {}
var _lid_top: ColorRect
var _lid_bot: ColorRect


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage = Control.new()
	_stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_stage.visible = false
	add_child(_stage)
	var black := ColorRect.new()
	black.color = Color.BLACK
	black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_stage.add_child(black)
	var desk_tex: Texture2D = BoothEnv._crop_16_9(load(DESK)) if ResourceLoader.exists(DESK) else null
	_stage.add_child(_full_rect(desk_tex))                     # hátul: a teljes festett kép (kint is)
	_visitor = TextureRect.new()                               # az átkelő az üveg mögött, életlenül
	_visitor.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_visitor.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	_visitor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var soft := ShaderMaterial.new()
	soft.shader = load("res://shaders/rp_soft_focus.gdshader")
	_visitor.material = soft
	_stage.add_child(_visitor)
	var front := _full_rect(desk_tex)                          # elöl: ugyanaz, az üveg helyén átlátszó
	var cut := ShaderMaterial.new()
	cut.shader = load("res://shaders/rp_window_cut.gdshader")
	cut.set_shader_parameter("cut_rect", Vector4(WINDOW_CUT.position.x, WINDOW_CUT.position.y,
		WINDOW_CUT.size.x, WINDOW_CUT.size.y))
	front.material = cut
	_stage.add_child(front)
	_sheet = RpCrossingSheet.new()
	_stage.add_child(_sheet)
	_shadow = Control.new()                                    # a közeledő pecsét árnyéka a lapon
	_shadow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shadow.draw.connect(_draw_shadow)
	_stage.add_child(_shadow)
	_hand = TextureRect.new()
	_hand.texture = load(HAND_STAMP) if ResourceLoader.exists(HAND_STAMP) else null
	_hand.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_hand.size = Vector2(1536, 1024) * HAND_SCALE
	_hand.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_hand)
	_lid_top = _lid()
	_lid_bot = _lid()


func _full_rect(tex: Texture2D) -> TextureRect:
	var r := TextureRect.new()
	r.texture = tex
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


func _lid() -> ColorRect:
	var r := ColorRect.new()
	r.color = Color.BLACK
	r.size = Vector2(1280, 0)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(r)
	return r


func _gui_input(event: InputEvent) -> void:
	if busy and event is InputEventMouseButton and event.pressed:
		_skip = true
		accept_event()


func _process(delta: float) -> void:
	_t += delta
	if _hand and _hand.visible and not _reduced():  # finom kézremegés a feszültséggel (csak látvány)
		var dread01 := clampf(float(Duty.dread) / 10.0, 0.0, 1.0)
		_hand.position = _hand_base + Motion.tremor_offset(_t, dread01)


static func _reduced() -> bool:
	return Scene25D._reduced_motion()


# --- Pislogás --------------------------------------------------------------------

func blink(close: bool) -> void:
	var h := 360.0 if close else 0.0
	if _reduced() or _skip:
		_set_lids(h)
		return
	var tw := create_tween().set_parallel()
	tw.tween_method(_set_lids, 360.0 - h, h, BLINK).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw.finished


func _set_lids(h: float) -> void:
	_lid_top.position = Vector2(0, 0)
	_lid_top.size = Vector2(1280, h)
	_lid_bot.position = Vector2(0, 720 - h)
	_lid_bot.size = Vector2(1280, h)


# --- Pecsételés ------------------------------------------------------------------

## Az átkelési lap lepecsételése. Visszatér, amikor a fülke újra látszik. Az átkelési lap a pecsét
## ütésekor kerül a Duty.crossings-ba.
func stamp(ch: Dictionary, kind: String, reason: String, time_text := "") -> Dictionary:
	busy = true
	_skip = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	var entry := RpCrossingSheet.make_entry(ch, kind, reason, time_text)
	await blink(true)
	_open_stage(ch, entry)
	await blink(false)
	# a lap becsúszik az alátétre
	_sheet.position = Vector2(-500, 520) - RpCrossingSheet.SHEET * 0.5
	await _move(_sheet, "position", SHEET_AT - RpCrossingSheet.SHEET * 0.5, 0.45, Tween.EASE_OUT)
	Sfx.play("paper_rustle", -6.0)
	# a kéz a pecséttel felemelkedik a lap fölé
	var target := _stamp_point()
	_hand_base = target - HAND_GRIP * HAND_SCALE + Vector2(0, 30)
	_hand.position = _hand_base + Vector2(0, 520)
	_hand.visible = true
	await _move_hand(_hand_base, 0.5)
	# célzás: az árnyék közeledik és élesedik, majd ütés
	var tl := Motion.stamp_timeline_for(_reduced())
	var t0 := _t
	while not _skip and _t - t0 < float(tl.impact):
		_shadow_state = Motion.stamp_state(_t - t0, _reduced())
		_hand_base = target - HAND_GRIP * HAND_SCALE + Vector2(0, 30.0 * (1.0 - (_t - t0) / maxf(float(tl.impact), 0.01)))
		_shadow.queue_redraw()
		await get_tree().process_frame
	_shadow_state = {}
	_shadow.queue_redraw()
	_hand_base = target - HAND_GRIP * HAND_SCALE
	Sfx.play("stamp_thud", -2.0)
	_sheet.show_stamp(true)
	Duty.crossings.append(entry)
	Duty.changed.emit()
	if not _reduced() and not _skip:  # 1 kockás lökés: a lap megrándul
		_sheet.position.y += Motion.DROP_PX
		await get_tree().process_frame
		_sheet.position.y -= Motion.DROP_PX
	await _hold(0.45)
	await _move_hand(_hand_base + Vector2(0, 520), 0.4)
	_hand.visible = false
	# a lap a tálcára
	var tw := _tween()
	tw.tween_property(_sheet, "position", TRAY_AT - RpCrossingSheet.SHEET * 0.5, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.parallel().tween_property(_sheet, "scale", Vector2.ONE * 0.32, 0.45)
	await _finish(tw)
	Sfx.play("paper_rustle", -8.0)
	await blink(true)
	_stage.visible = false
	await blink(false)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	busy = false
	finished.emit()
	return entry


func _open_stage(ch: Dictionary, entry: Dictionary) -> void:
	_stage.visible = true
	_hand.visible = false
	_sheet.setup(entry, false)
	_sheet.scale = Vector2.ONE * SHEET_SCALE
	_sheet.rotation = deg_to_rad(-1.5)
	var tex := Visitor.load_portrait(String(ch.get("id", "")))
	_visitor.texture = tex
	var h := 300.0  # az átkelő az üveg mögött: csak a feje és a válla látszik az ablakban
	var w := h * tex.get_width() / float(tex.get_height()) if tex else h * 0.66
	_visitor.size = Vector2(w, h)
	_visitor.position = Vector2(905 - w * 0.5, WINDOW_CUT.end.y + 40 - h)


## A lenyomat helye a képernyőn (a lap STAMP_AT pontja, a lap méretezésével és forgatásával).
func _stamp_point() -> Vector2:
	var local := (RpCrossingSheet.STAMP_AT - _sheet.pivot_offset) * SHEET_SCALE
	return _sheet.position + _sheet.pivot_offset + local.rotated(_sheet.rotation)


func _draw_shadow() -> void:
	if _shadow_state.is_empty() or float(_shadow_state.get("shadow", 0.0)) <= 0.0:
		return
	var c := _stamp_point()
	var r := RpStampArt.SIZE * 0.5 * RpCrossingSheet.STAMP_SCALE * SHEET_SCALE * float(_shadow_state.scale)
	var a := float(_shadow_state.shadow) * 0.5
	var blur := float(_shadow_state.blur)
	for i in 4:  # elmosott, sötét folt: minél messzebb a pecsét, annál nagyobb és lágyabb
		_shadow.draw_circle(c + Vector2(6, 8) * blur, r * (1.0 + blur * 0.25 * i), Color(0, 0, 0, a / (1.0 + i * (1.0 + blur * 2.0))))


# --- Segédek (a koppintás mindegyiket a végére ugratja) -----------------------------

func _tween() -> Tween:
	return create_tween()


func _move(node: Node, prop: String, to: Variant, d: float, ease_type: int) -> void:
	var tw := _tween()
	tw.tween_property(node, prop, to, d).set_trans(Tween.TRANS_CUBIC).set_ease(ease_type)
	await _finish(tw)


func _move_hand(to: Vector2, d: float) -> void:
	var tw := _tween()
	tw.tween_property(self, "_hand_base", to, d).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await _finish(tw)
	_hand.position = _hand_base


func _finish(tw: Tween) -> void:
	if _skip or _reduced():
		tw.custom_step(99.0)
		return
	while tw.is_valid() and tw.is_running():
		if _skip:
			tw.custom_step(99.0)
			return
		await get_tree().process_frame


func _hold(s: float) -> void:
	var t0 := _t
	while not _skip and not _reduced() and _t - t0 < s:
		await get_tree().process_frame
