extends Node
## A Röszke-bélyegzők előnézete: godot --path . res://tools/make_stamp_atlas.tscn
## Kimenet: res://art/rp/ui/stamp_preview.png (1600×420) – a négy bélyegző tintaszínnel, papíron.
## Rögzített méretű SubViewportba rajzol (az ablakmérettől független). A játék ugyanezt a rajzolatot
## (RpStampArt) futás közben készíti el az éjszaka dátumával.

func _ready() -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(1600, 420)
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(vp)
	var paper := ColorRect.new()
	paper.color = Color("#E8E2D0")
	paper.size = Vector2(1600, 420)
	vp.add_child(paper)
	var date := {"day": 10, "month": 2, "year": 1986}
	for i in RpStampArt.KINDS.size():
		var kind: String = RpStampArt.KINDS[i]
		var holder := Control.new()
		holder.position = Vector2(i * 400, 10) + Vector2(4, 0)
		holder.scale = Vector2(0.78, 0.78)
		holder.size = Vector2(512, 512)
		holder.modulate = RpStampArt.INK[kind]
		var lb := RpStampArt.labels(kind, date)
		holder.draw.connect(func(): RpStampArt.draw_stamp(holder, kind, lb))
		vp.add_child(holder)
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://art/rp/ui/stamp_preview.png"))
	print("kész")
	get_tree().quit()
