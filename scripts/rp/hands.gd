class_name RpHands
extends Control
## Szabó keze. Minden kézzel végzett cselekvés: pislogás → a pult közelképe → a kéz elvégzi a mozdulatot →
## pislogás vissza. A közelképen fent az ablak: mögötte, életlenül, ott áll az aktuális átkelő.
## Két külön kéz: a bal a pult szélén nyugszik (csak a lap kilökésénél mozdul), a jobb pecsétel:
## tintapárna → a lap fölé → gyorsuló lecsapás → 400 ms nyugalom → fel és ki. A lap a pult szélén
## a kupacra csúszik (az éjszaka korábbi lapjai alatta). Mozgásnyelv: docs/MOTION.md (nincs rugózás).
## Egy koppintás a végére ugrik; csökkentett mozgásnál minden azonnali. A kéz a feszültséggel remeg.

signal finished

const DESK := "res://art/rp/env/fulke/pult_kozeli.png"
const HAND_OLD := "res://art/rp/hands/kez_pecset.png"        ## mindkét kéz egy képen (a bal kéz innen)
const HAND_RIGHT := "res://art/rp/hands/kez_pecset_jobb.png"  ## csak a jobb kéz, kerek talpú pecséttel
const BLINK := 0.12
const WINDOW_CUT := Rect2(556, 0, 724, 128)   ## az ablaküveg a közelképen (1280×720-ban)
const SHEET_AT := Vector2(720, 466)           ## a lap közepe a zöld alátéten
const SHEET_SCALE := 0.72
const PILE_AT := Vector2(1150, 612)           ## a lapkupac a pult jobb alsó szélén (a képszélbe lóg)
const PILE_MAX := 6
const INKPAD := Vector2(989, 322)             ## a nyitott tintapárna közepe
const HAND_SCALE := 0.68                      ## a két kéz egyforma léptékben
const LEFT_SPLIT := 790.0                     ## a régi képen eddig tart a bal kéz (x, képpixel)
const LEFT_AT := Vector2(14, 20)            ## a régi kép bal felének helye (a bal kéz a pult szélén)
const OLD_GRIP := Vector2(935, 760)           ## a régi képen a pecsét talpa
const RIGHT_GRIP := Vector2(318, 604)         ## az új képen a gumilap alsó pereme (itt ér a papírhoz)
const OFF := Vector2(1240, 1000)              ## innen jön be és ide megy ki a jobb kéz (képen kívül)

var busy := false
var _skip := false
var _t := 0.0
## A jobb kéz állapota: a talp helye a képernyőn, magassága a pult fölött, billenése (fok).
var _grip_at := OFF
var _lift := 0.0
var _tilt := 0.0
var _left_nudge := 0.0
var _jolt := 0.0
var _stage: Control
var _visitor: TextureRect
var _pile: Control
var _sheet: RpCrossingSheet
var _left: TextureRect
var _right: TextureRect
var _shadow: Control
var _lid_top: ColorRect
var _lid_bot: ColorRect


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage = Control.new()
	_stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_stage.visible = false
	add_child(_stage)
	RpThought.push_slot(_stage, Rect2())  # a pult közelképe alatt nincs gondolat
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
	_pile = Control.new()                                      # az éjszaka korábbi lapjai
	_pile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_pile)
	_sheet = RpCrossingSheet.new()
	_stage.add_child(_sheet)
	_left = _hand_rect()
	_stage.add_child(_left)
	_shadow = Control.new()                                    # a pecsét árnyéka a pulton / a lapon
	_shadow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shadow.draw.connect(_draw_shadow)
	_stage.add_child(_shadow)
	_right = _hand_rect()
	_stage.add_child(_right)
	_setup_hands()
	_lid_top = _lid()
	_lid_bot = _lid()


## A bal kéz mindig a régi kép bal fele; a jobb az új kép, ha megvan, különben a régi kép jobb fele.
func _setup_hands() -> void:
	var old: Texture2D = load(HAND_OLD) if ResourceLoader.exists(HAND_OLD) else null
	if old:
		var lt := AtlasTexture.new()
		lt.atlas = old
		lt.region = Rect2(0, 0, LEFT_SPLIT, old.get_height())
		_left.texture = lt
		_left.size = lt.region.size * HAND_SCALE
	var grip := RIGHT_GRIP
	if ResourceLoader.exists(HAND_RIGHT):
		_right.texture = load(HAND_RIGHT)
	elif old:
		var rt := AtlasTexture.new()
		rt.atlas = old
		rt.region = Rect2(LEFT_SPLIT, 0, old.get_width() - LEFT_SPLIT, old.get_height())
		_right.texture = rt
		grip = OLD_GRIP - Vector2(LEFT_SPLIT, 0)
	if _right.texture:
		_right.size = _right.texture.get_size() * HAND_SCALE
	_right.pivot_offset = grip * HAND_SCALE


func _hand_rect() -> TextureRect:
	var r := TextureRect.new()
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.visible = false
	return r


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
	if _stage.visible:
		_apply_hands()


## A kezek rajzolása az állapotból: a jobb kéz a fogáspont körül nagyobb, ha magasabban van
## (közelebb a szemhez); a remegés csak látvány, a talp helye (_grip_at) nem mozdul tőle.
func _apply_hands() -> void:
	var tremor := Vector2.ZERO
	if not _reduced():
		tremor = Motion.tremor_offset(_t, clampf(float(Duty.dread) / 10.0, 0.0, 1.0))
	_left.position = LEFT_AT + Vector2(_left_nudge, -_left_nudge * 0.25) + tremor * 0.6
	_right.position = _grip_at - Vector2(0, _lift - _jolt) - _right.pivot_offset + tremor
	var depth := clampf((_grip_at.y - INKPAD.y) / (SHEET_AT.y + 140.0 - INKPAD.y), 0.0, 1.0)  # fentebb = messzebb
	_right.scale = Vector2.ONE * (1.0 + _lift * 0.0006) * lerpf(0.76, 1.0, depth)
	_right.rotation = deg_to_rad(_tilt)
	_shadow.queue_redraw()


static func _reduced() -> bool:
	return Scene25D._reduced_motion()


# --- Pislogás --------------------------------------------------------------------

func blink(close: bool) -> void:
	var h := 360.0 if close else 0.0
	if _reduced() or _skip:
		_set_lids(h)
		return
	var tw := create_tween()
	tw.tween_method(_set_lids, 360.0 - h, h, BLINK).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw.finished


func _set_lids(h: float) -> void:
	_lid_top.position = Vector2(0, 0)
	_lid_top.size = Vector2(1280, h)
	_lid_bot.position = Vector2(0, 720 - h)
	_lid_bot.size = Vector2(1280, h)


# --- Pecsételés ------------------------------------------------------------------

## Az átkelési lap lepecsételése. Visszatér, amikor a fülke újra látszik. A lap az ütéskor
## kerül a Duty.crossings-ba.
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
	await _go(_sheet, {"position": SHEET_AT - RpCrossingSheet.SHEET * 0.5}, Motion.PAPER_SLIDE, Tween.EASE_OUT)
	Sfx.play("paper_rustle", -6.0)
	# a jobb kéz a pecséttel a tintapárnához: le, kétszer megringatja, fel
	_right.visible = true
	await _go(self, {"_grip_at": INKPAD, "_lift": 50.0}, 0.55, Tween.EASE_OUT)
	await _go(self, {"_lift": 0.0}, 0.16, Tween.EASE_IN)
	await _go(self, {"_tilt": 2.0}, 0.08, Tween.EASE_IN_OUT)
	await _go(self, {"_tilt": -2.0}, 0.12, Tween.EASE_IN_OUT)
	await _go(self, {"_tilt": 0.0}, 0.08, Tween.EASE_IN_OUT)
	await _go(self, {"_lift": 90.0}, 0.2, Tween.EASE_OUT)
	# a lap fölé, magasan; rövid célzás, aztán gyorsuló lecsapás
	var target := _stamp_point()
	await _go(self, {"_grip_at": target, "_lift": 130.0}, 0.45, Tween.EASE_IN_OUT, Tween.TRANS_SINE)
	await _hold(0.15)
	await _go(self, {"_lift": 0.0}, 0.26, Tween.EASE_IN)
	# ütés: hang, egy képkockás lökés (a kéz és a lap is); a lenyomat a talp alatt van, csak felemeléskor látszik
	Sfx.play("stamp_thud", -2.0)
	Duty.crossings.append(entry)
	Duty.changed.emit()
	if not _reduced() and not _skip:
		_jolt = Motion.DROP_PX
		_sheet.position.y += Motion.DROP_PX
		await get_tree().process_frame
		_jolt = 0.0
		_sheet.position.y -= Motion.DROP_PX
	await _hold(Motion.SETTLE)
	# fel, kicsit felbillenve (alóla előtűnik a lenyomat), majd ki jobbra le
	_sheet.show_stamp(true)
	await _go(self, {"_tilt": -3.0, "_lift": 40.0}, 0.18, Tween.EASE_OUT)
	await _go(self, {"_grip_at": OFF, "_lift": 60.0, "_tilt": 0.0}, 0.4, Tween.EASE_IN)
	_right.visible = false
	# a bal kéz meglöki, a lap súrlódva a kupacra csúszik (méret marad, csak eltolás és fordulat)
	await _go(self, {"_left_nudge": 36.0}, 0.18, Tween.EASE_OUT)
	var slot := _pile_slot(int(entry.no))
	var tw := create_tween().set_parallel()
	tw.tween_property(_sheet, "position", slot.pos - RpCrossingSheet.SHEET * 0.5, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(_sheet, "rotation", slot.rot, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "_left_nudge", 0.0, 0.3).set_delay(0.15)
	await _finish(tw)
	Sfx.play("paper_rustle", -8.0)
	await _hold(0.25)
	await blink(true)
	_stage.visible = false
	await blink(false)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	busy = false
	finished.emit()
	return entry


func _open_stage(ch: Dictionary, entry: Dictionary) -> void:
	_stage.visible = true
	_grip_at = OFF
	_lift = 0.0
	_tilt = 0.0
	_left_nudge = 0.0
	_left.visible = _left.texture != null
	_right.visible = false
	_sheet.setup(entry, false)
	_sheet.scale = Vector2.ONE * SHEET_SCALE
	_sheet.rotation = deg_to_rad(-1.5)
	_fill_pile(entry)
	var tex := Visitor.load_portrait(String(ch.get("id", "")))
	_visitor.texture = tex
	var h := 300.0  # az átkelő az üveg mögött: csak a feje és a válla látszik az ablakban
	var w := h * tex.get_width() / float(tex.get_height()) if tex else h * 0.66
	_visitor.size = Vector2(w, h)
	_visitor.position = Vector2(905 - w * 0.5, WINDOW_CUT.end.y + 40 - h)
	_apply_hands()


## A kupac: az éjszaka korábbi lapjai (legfeljebb PILE_MAX), mindegyik a saját helyén és szögében.
func _fill_pile(entry: Dictionary) -> void:
	for c in _pile.get_children():
		c.queue_free()
	var prev: Array = Duty.crossings.filter(func(e): return int(e.get("night", 0)) == int(entry.night) and int(e.get("no", 0)) < int(entry.no))
	for e in prev.slice(maxi(prev.size() - PILE_MAX, 0)):
		var s := RpCrossingSheet.new()
		_pile.add_child(s)
		s.setup(e, true)
		var slot := _pile_slot(int(e.no))
		s.scale = Vector2.ONE * SHEET_SCALE
		s.position = slot.pos - RpCrossingSheet.SHEET * 0.5
		s.rotation = slot.rot


## Egy lap helye a kupacon: kis, determinisztikus eltolás és szög a sorszámból.
static func _pile_slot(no: int) -> Dictionary:
	var a := float((no * 37) % 7) - 3.0
	var dx := float((no * 53) % 9) - 4.0
	var dy := float((no * 29) % 7) - 3.0
	return {"pos": PILE_AT + Vector2(dx, dy) * 2.0, "rot": deg_to_rad(7.0 + a)}


## A lenyomat helye a képernyőn (a lap STAMP_AT pontja, a lap méretezésével és forgatásával).
func _stamp_point() -> Vector2:
	var local := (RpCrossingSheet.STAMP_AT - _sheet.pivot_offset) * SHEET_SCALE
	return _sheet.position + _sheet.pivot_offset + local.rotated(_sheet.rotation)


## Az árnyék a talp alatt. Érintkezéskor lapos, sötét ellipszis szorosan a perem alatt (a pecsét a papíron
## ül); emelkedéskor nagyobb, kerekebb, halványabb és lágyabb, kissé jobbra le csúszik (a lámpa balról fentről).
func _draw_shadow() -> void:
	if not _right.visible:
		return
	var rx := RIGHT_GRIP.x * 0.0 + 152.0 * HAND_SCALE * _right.scale.x  # a gumilap fél szélessége a képen
	var h := clampf(_lift / 140.0, 0.0, 1.0)
	var a := 0.55 * (1.0 - 0.75 * h)
	var flat := lerpf(0.22, 0.6, h)
	var c := _grip_at + Vector2(14, 6) * h + Vector2(4, -rx * flat * 0.35)
	_shadow.draw_set_transform(c, 0.0, Vector2(1.0, flat))
	for i in 5:
		_shadow.draw_circle(Vector2.ZERO, rx * (1.0 + 0.2 * h) * (1.0 + 0.05 * i * (1.0 + 3.0 * h)), Color(0, 0, 0, a / (1.8 + i * 1.3)))
	_shadow.draw_set_transform(Vector2.ZERO)


# --- Segédek (a koppintás mindegyiket a végére ugratja) -----------------------------

func _go(node: Object, props: Dictionary, d: float, ease_type: int, trans := Tween.TRANS_CUBIC) -> void:
	var tw := create_tween().set_parallel()
	for k in props:
		tw.tween_property(node, k, props[k], d).set_trans(trans).set_ease(ease_type)
	await _finish(tw)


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
