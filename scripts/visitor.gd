extends Node2D
class_name Visitor
## Az ablak mögött álló utazó. AI-portréból (art/characters/<id>.png),
## shaderes beolvadással a ködbe, mozgás-típus szerinti idle-animációval,
## és egy árnyékkal, amely a zseblámpa-próbánál késhet.

signal arrived
signal left

const DISPLAY_H := 330.0  # néhány méterre az ablaktól: derékig látszik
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


func setup(ch: Dictionary, t: Dictionary) -> void:
	data = ch
	anim = String(ch.get("anim", "still"))
	late_shadow = t.get("shadow", "normal") == "late"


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

	var s := DISPLAY_H / float(tex.get_height())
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
	for p in ["res://art/characters/%s.jpg" % id, "res://art/characters/%s.png" % id,
			"res://art/characters/%s_7.png" % id]:
		if ResourceLoader.exists(p):
			return load(p)
	return _placeholder(id)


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
	var from_light: Vector2 = global_position + Vector2(0, -DISPLAY_H * 0.5) - (light_global as Vector2)
	_shadow_target = from_light.normalized() * clampf(from_light.length() * 0.25, 20.0, 90.0)
	# A „rándulás”: a fény mozgatásakor a test is picit elmozdul – az árnyéknak követnie kell.


func mouth_global_position() -> Vector2:
	return global_position + Vector2(0, -DISPLAY_H * 0.74)


func set_glitch(v: float) -> void:
	mat.set_shader_parameter("glitch", v)


func leave(kind: String) -> void:
	_light_on = false
	var tw := create_tween().set_parallel()
	match kind:
		"let_in":
			tw.tween_property(self, "position:x", position.x + 520.0, 2.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			tw.tween_method(func(v): mat.set_shader_parameter("fade_in", v), 1.0, 0.0, 2.2)
		"return":
			tw.tween_property(self, "scale", Vector2(0.7, 0.7), 2.8)
			tw.tween_property(self, "modulate", Color(0.6, 0.65, 0.65), 2.8)
			tw.tween_method(func(v): mat.set_shader_parameter("fade_in", v), 1.0, 0.0, 2.8)
		_:
			tw.tween_property(self, "position:x", position.x - 380.0, 1.8)
			tw.tween_method(func(v): mat.set_shader_parameter("fade_in", v), 1.0, 0.0, 1.6)
	tw.chain().tween_callback(func():
		left.emit()
		queue_free())
