extends Node
## Képernyőkép készítése: godot --path . res://tests/screenshot.tscn -- out.png [touch]

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var out := args[0] if args.size() > 0 else "user://shot.png"
	GameState.touch_enabled = args.has("touch")
	var main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(0.5).timeout
	main.player.global_position = Vector3(1.5, 0.1, 27)
	main.player.cam_yaw = deg_to_rad(-15)
	main.player.cam_pitch = -0.25
	await get_tree().create_timer(1.5).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out)
	get_tree().quit()
