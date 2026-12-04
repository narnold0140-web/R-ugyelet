extends Node2D
class_name Visitor
## Az ablak mögött álló utazó. AI-portréból (art/characters/<id>.png),
## shaderes beolvadással a ködbe, mozgás-típus szerinti idle-animációval,
## és egy árnyékkal, amely a zseblámpa-próbánál késhet.

signal arrived
signal left

const DISPLAY_H := 330.0  # néhány méterre az ablaktól: derékig látszik
const RP_DISPLAY_H := 390.0  # Rautópálya: nagyobb ablak, az átkelő közvetlenül az üveg előtt áll
var display_h := DISPLAY_H
const SHADOW_FAST := 14.0
const SHADOW_LATE := 1.2

var data: Dictionary
var anim := "still"
var late_shadow := false

var sprite: Sprite2D
var shadow: Sprite2D
var mat: ShaderMaterial
var shadow_mat: ShaderMaterial
var drips: CPUParticles2D

var _t := 0.0
var _speaking := 0.0
var _twitch_cd := 2.0
var _shadow_target := Vector2(18, 6)
var _light_on := false
var members := 1                 ## csoportnál a tagok száma (a közös portré függőleges sávjai)
var slices_x := []               ## a sávok határai a kép szélességének arányában (0 … 1)
var slots := []                  ## twins-index -> a tag helye a képen balról (member_slots)
var _slices := []                ## szeletelés után: [{node, mat, gone}]


func setup(ch: Dictionary, t: Dictionary) -> void:
	data = ch
	anim = String(ch.get("anim", "still"))
	late_shadow = t.get("shadow", "normal") == "late"
	members = maxi(ch.get("twins", []).size(), 1)
	slots = ch.get("member_slots", [])
	if slots.size() != members:
		slots = range(members)
	slices_x = ch.get("member_slices", [])
	if slices_x.size() != members + 1:
		slices_x = []
		for i in members + 1:
			slices_x.append(float(i) / members)


func _ready() -> void:
	var tex := load_portrait(String(data.id))
	var shader := load("res://shaders/visitor.gdshader")

	shadow = Sprite2D.new()
	shadow.texture = tex
	shadow_mat = ShaderMaterial.new()
	shadow_mat.shader = shader
	shadow_mat.set_shader_parameter("shadow_mode", 1.0)
	shadow_mat.set_shader_parameter("fade_in", 0.0)
	shadow.material = shadow_mat
	add_child(shadow)

	sprite = Sprite2D.new()
	sprite.texture = tex
	mat = ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter("fade_in", 0.0)
	sprite.material = mat
	add_child(sprite)

	display_h = RP_DISPLAY_H if GameState.rp_mode else DISPLAY_H
	var s := display_h / float(tex.get_height())
	for sp in [sprite, shadow]:
		sp.scale = Vector2(s, s)
		sp.offset = Vector2(0, -tex.get_height() / 2.0)  # talppont = node pozíció
	shadow.position = _shadow_target
	shadow.modulate.a = 0.0

	if anim == "drip":
		drips = CPUParticles2D.new()
		drips.amount = 14
		drips.lifetime = 1.2
		drips.direction = Vector2.DOWN
		drips.spread = 5.0
		drips.gravity = Vector2(0, 420)
		drips.initial_velocity_min = 10.0
		drips.initial_velocity_max = 30.0
		drips.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		drips.emission_rect_extents = Vector2(110, 120)
		drips.position = Vector2(0, -230)
		drips.scale_amount_min = 1.5
		drips.scale_amount_max = 3.0
		drips.color = Color(0.7, 0.8, 0.85, 0.7)
		add_child(drips)
	if anim == "shiver":
		pass

	# Érkezés: a ködből közelebb jön
	scale = Vector2(0.82, 0.82)
	modulate = Color(0.8, 0.85, 0.85)
	var tw := create_tween().set_parallel()
	tw.tween_method(func(v): mat.set_shader_parameter("fade_in", v), 0.0, 1.0, 2.2)
	tw.tween_property(self, "scale", Vector2.ONE, 2.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "modulate", Color.WHITE, 2.4)
	tw.chain().tween_callback(func(): arrived.emit())


static func load_portrait(id: String) -> Texture2D:
	var alias := String(GameState.characters.get(id, {}).get("portrait", id))  # pl. mirko_n2 -> mirko
	for p in ["res://art/characters/%s.png" % id,
			"res://art/characters/%s_7.png" % id]:
		if ResourceLoader.exists(p):
			return load(p)
	var rp := "res://art/rp/characters/%s.png" % alias
	if ResourceLoader.exists(rp):
		return _trimmed(rp)
	return _placeholder(id)


static var _trim_cache := {}

## A ChatGPT-portrék körül nagy az átlátszó ráhagyás (zöld háttérről kivágva); a játék az egész képet
## illeszti az ablakba, így az alak kicsi lenne. Az alak befoglaló téglalapjára vágjuk, kis fejtérrel.
## Önálló textúra (nem régió), hogy a shader UV-ja 0..1 maradjon; gyorsítótárazva.
static func _trimmed(path: String) -> Texture2D:
	if _trim_cache.has(path):
		return _trim_cache[path]
	var tex: Texture2D = load(path)
	var img := tex.get_image()
	var r := img.get_used_rect()
	var out: Texture2D = tex
	if r.size.x > 0 and r.size.y > 0:
		var head := mini(int(r.size.y * 0.06), r.position.y)
		var side := mini(int(r.size.x * 0.04), mini(r.position.x, img.get_width() - r.end.x))
		r = Rect2i(r.position.x - side, r.position.y - head, r.size.x + side * 2, r.size.y + head)
		out = ImageTexture.create_from_image(img.get_region(r))
	_trim_cache[path] = out
	return out


static func _placeholder(id: String) -> Texture2D:
	## Ha még nincs AI-kép: sötét sziluett, a név hash-éből színezve.
	var img := Image.create(288, 384, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.05, 0.06, 0.06))
	var h := float(abs(id.hash()) % 1000) / 1000.0
	var coat := Color.from_hsv(h, 0.25, 0.32)
	for y in 384:
		for x in 288:
			var dx := float(x - 144)
			var head := Vector2(dx / 42.0, float(y - 110) / 52.0).length() < 1.0
			var body := y > 160 and absf(dx) < 60.0 + float(y - 160) * 0.45
			if head:
				img.set_pixel(x, y, Color(0.62, 0.6, 0.55))
			elif body:
				img.set_pixel(x, y, coat)
	return ImageTexture.create_from_image(img)


func _process(delta: float) -> void:
	_t += delta
	var breath := sin(_t * 1.6) * 0.008
	sprite.scale.y = sprite.scale.x * (1.0 + breath)
	sprite.position = Vector2.ZERO
	sprite.rotation = 0.0
	match anim:
		"sway":
			sprite.rotation = sin(_t * 0.7) * 0.012
		"shiver":
			sprite.position = Vector2(randf_range(-1.2, 1.2), randf_range(-0.6, 0.6))
		"twitch":
			_twitch_cd -= delta
			if _twitch_cd < 0.0:
				_twitch_cd = randf_range(2.5, 6.0)
				var tw := create_tween()
				tw.tween_property(sprite, "rotation", randf_range(-0.05, 0.05), 0.04)
				tw.tween_property(sprite, "rotation", 0.0, 0.25)
		"mirror":
			sprite.position.x = sin(_t * 0.5) * 1.5
		"drip":
			sprite.rotation = sin(_t * 0.4) * 0.006
	if _speaking > 0.0:
		_speaking -= delta
		sprite.position.y += absf(sin(_t * 14.0)) * -2.0

	# Árnyék: a zseblámpa irányából vetül. A Hasonmásé késik.
	var k := SHADOW_LATE if late_shadow else SHADOW_FAST
	var target := _shadow_target + (sprite.position * 3.0 if not late_shadow else Vector2.ZERO)
	shadow.position = shadow.position.lerp(target, clampf(delta * k, 0.0, 1.0))
	shadow.rotation = lerp_angle(shadow.rotation, sprite.rotation, clampf(delta * k, 0.0, 1.0))
	shadow.modulate.a = move_toward(shadow.modulate.a, 1.0 if _light_on else 0.0, delta * 3.0)
	shadow_mat.set_shader_parameter("fade_in", mat.get_shader_parameter("fade_in"))


func speak(duration: float) -> void:
	_speaking = duration


## Zseblámpa: a fény helye (globális). null = kikapcsolva.
func set_light(light_global: Variant) -> void:
	if light_global == null:
		_light_on = false
		return
	_light_on = true
	var from_light: Vector2 = global_position + Vector2(0, -display_h * 0.5) - (light_global as Vector2)
	_shadow_target = from_light.normalized() * clampf(from_light.length() * 0.25, 20.0, 90.0)
	# A „rándulás”: a fény mozgatásakor a test is picit elmozdul – az árnyéknak követnie kell.


func mouth_global_position() -> Vector2:
	return global_position + Vector2(0, -display_h * 0.74)


func set_glitch(v: float) -> void:
	mat.set_shader_parameter("glitch", v)


## A három távozás: beléptetve jobbra (a falu felé), visszairányítva egyenesen a ködbe,
## elkülönítve balra (az ajtó, az elkülönítés helye felé).
func _leave_tween(node: Node2D, m: ShaderMaterial, kind: String) -> Tween:
	var tw := create_tween().set_parallel()
	match kind:
		"let_in":
			tw.tween_property(node, "position:x", node.position.x + 520.0, 2.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			tw.tween_method(func(v): m.set_shader_parameter("fade_in", v), 1.0, 0.0, 2.2)
		"return":
			tw.tween_property(node, "scale", node.scale * 0.7, 2.8)
			tw.tween_property(node, "position:y", node.position.y - 24.0, 2.8)
			tw.tween_property(node, "modulate", Color(0.6, 0.65, 0.65), 2.8)
			tw.tween_method(func(v): m.set_shader_parameter("fade_in", v), 1.0, 0.0, 2.8)
		_:
			tw.tween_property(node, "position:x", node.position.x - 380.0, 1.8)
			tw.tween_method(func(v): m.set_shader_parameter("fade_in", v), 1.0, 0.0, 1.6)
	return tw


func leave(kind: String) -> void:
	_light_on = false
	if not _slices.is_empty():  # csoport: a még ott állók mind így mennek el
		for i in _slices.size():
			if not _slices[i].gone:
				leave_member(slots.find(i), kind)
		return
	var tw := _leave_tween(self, mat, kind)
	tw.chain().tween_callback(func():
		left.emit()
		queue_free())


## Csoport: a twins-lista i-edik tagja a saját döntése szerint megy el (a képen a member_slots
## szerinti helyén áll). Ha mind elment, jön a left jel.
func leave_member(ti: int, kind: String) -> void:
	_light_on = false
	if _slices.is_empty():
		_make_slices()
	var i: int = int(slots[ti]) if ti >= 0 and ti < slots.size() else ti
	if i < 0 or i >= _slices.size() or _slices[i].gone:
		return
	_slices[i].gone = true
	var tw := _leave_tween(_slices[i].node, _slices[i].mat, kind)
	tw.chain().tween_callback(func():
		_slices[i].node.visible = false
		if _slices.all(func(sl): return sl.gone and not sl.node.visible):
			left.emit()
			queue_free())


## A twins-lista ti-edik tagjának vízszintes helye a képernyőn (globális x): a tag képének súlypontja
## (a tagonkénti maszkolt képből), ennek híján a sávja közepe. A lehelet-pára ide kerül.
func member_global_x(ti: int) -> float:
	var slot: int = int(slots[ti]) if ti >= 0 and ti < slots.size() else ti
	var tex: Texture2D = sprite.texture
	var w := float(tex.get_width())
	var frac := (float(slices_x[slot]) + float(slices_x[slot + 1])) / 2.0 if slot + 1 < slices_x.size() else 0.5
	var mp := "res://art/characters/%s_m%d.png" % [String(data.id), slot]
	if ResourceLoader.exists(mp):
		var img: Image = (load(mp) as Texture2D).get_image()
		if img:
			if img.is_compressed():
				img.decompress()
			var sum := 0.0
			var cnt := 0.0
			for y in range(0, img.get_height(), 8):
				for x in range(0, img.get_width(), 4):
					if img.get_pixel(x, y).a > 0.5:
						sum += x
						cnt += 1.0
			if cnt > 0.0:
				frac = sum / cnt / float(img.get_width())
	return global_position.x + (frac - 0.5) * w * sprite.scale.x * scale.x


func slices_ready() -> bool:
	return not _slices.is_empty()


## A közös portré szétvágása tagonként (függőleges sávok), a mostani helyzettel és mérettel.
func _make_slices() -> void:
	var tex: Texture2D = sprite.texture
	var w := float(tex.get_width())
	var h := float(tex.get_height())
	# ha van tagonkénti, alakot követő maszkolt kép (tools/split_group.py), az a szelet
	var masked := true
	for i in members:
		masked = masked and ResourceLoader.exists("res://art/characters/%s_m%d.png" % [String(data.id), i])
	if masked:
		for i in members:
			var sp := Sprite2D.new()
			sp.texture = load("res://art/characters/%s_m%d.png" % [String(data.id), i])
			sp.scale = sprite.scale
			sp.offset = sprite.offset
			var m: ShaderMaterial = mat.duplicate()
			sp.material = m
			add_child(sp)
			_slices.append({"node": sp, "mat": m, "gone": false})
		sprite.visible = false
		shadow.visible = false
		return
	for i in members:
		var x0: float = slices_x[i] * w
		var x1: float = slices_x[i + 1] * w
		var sp := Sprite2D.new()
		sp.texture = tex
		sp.region_enabled = true
		sp.region_rect = Rect2(x0, 0, x1 - x0, h)
		sp.scale = sprite.scale
		sp.offset = sprite.offset
		sp.position = Vector2(((x0 + x1) / 2.0 - w / 2.0) * sprite.scale.x, 0)
		var m: ShaderMaterial = mat.duplicate()
		sp.material = m
		add_child(sp)
		_slices.append({"node": sp, "mat": m, "gone": false})
	sprite.visible = false
	shadow.visible = false
