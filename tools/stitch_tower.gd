extends SceneTree
## A torony bal/közép/jobb paneljeit egy széles panorámává fűzi Köd-állapotonként.
## godot --headless --path . -s res://tools/stitch_tower.gd
## (a promptcsomag 3 panelt kér, az RpTower egy széles képet vár: art/rp/tower/default_<állapot>.png)

const MAP := {"tiszta": "deeszkalacio", "alap": "semleges", "eszkalalt": "eszkalacio"}


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://art/rp/tower"))
	for src in MAP:
		var parts: Array[Image] = []
		for side in ["bal", "kozep", "jobb"]:
			var img := Image.load_from_file(ProjectSettings.globalize_path("res://art/rp/env/torony/torony_%s_%s.png" % [src, side]))
			img.convert(Image.FORMAT_RGB8)
			parts.append(img)
		var h := parts[0].get_height()
		var w := 0
		for p in parts:
			if p.get_height() != h:
				p.resize(int(p.get_width() * float(h) / p.get_height()), h, Image.INTERPOLATE_LANCZOS)
			w += p.get_width()
		var out := Image.create(w, h, false, Image.FORMAT_RGB8)
		var x := 0
		for p in parts:
			out.blit_rect(p, Rect2i(Vector2i.ZERO, p.get_size()), Vector2i(x, 0))
			x += p.get_width()
		var dst := "res://art/rp/tower/default_%s.png" % MAP[src]
		out.save_png(ProjectSettings.globalize_path(dst))
		print(dst, " ", out.get_size())
	quit(0)
