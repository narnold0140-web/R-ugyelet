extends Control
## A Rautópálya betöltőképernyője (boot splash) a meglévő festett képből, nem headless:
## godot --path . --resolution 1280x720 res://tools/make_splash.tscn
## Kimenet: res://art/boot_splash_rp.png (1280×720). A project.godot boot_splash/image erre mutat.

const BG := "res://art/rp/env/fulke/fulke_l0_kint.png"
const OUT := "res://art/boot_splash_rp.png"
const CREAM := Color(0.89, 0.85, 0.75)
const RED := Color(0.75, 0.13, 0.11)
const WHITE := Color(0.93, 0.91, 0.86)


func _ready() -> void:
	size = Vector2(1280, 720)
	var dark := ColorRect.new()
	dark.color = Color(0.055, 0.07, 0.063)
	dark.size = size
	add_child(dark)
	var bg := TextureRect.new()
	bg.texture = BoothEnv._crop_16_9(load(BG))
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.size = size
	bg.modulate = Color(0.42, 0.45, 0.42)
	add_child(bg)
	var font := ReportForm.typewriter_font()
	_label("Rautópálya", font, 120, CREAM, 205)
	var stripe := Control.new()  # az R2 sorompócsíkja: a folytatás jele
	stripe.position = Vector2(440, 382)
	stripe.size = Vector2(400, 22)
	stripe.draw.connect(func():
		for i in 8:
			stripe.draw_rect(Rect2(i * 50.0, 0, 50, 22), RED if i % 2 == 0 else WHITE))
	add_child(stripe)
	_label("Ügyelet a röszkei autópálya-átkelőn, 1986", font, 30, Color(CREAM, 0.85), 432)
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path(OUT))
	print("kész: ", OUT)
	get_tree().quit()


func _label(t: String, font: Font, fs: int, col: Color, y: float) -> void:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	l.add_theme_constant_override("outline_size", 10)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.6))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.position = Vector2(0, y)
	l.size = Vector2(1280, fs * 1.4)
	add_child(l)
