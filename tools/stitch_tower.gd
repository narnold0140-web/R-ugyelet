extends SceneTree
## A torony bal/közép/jobb paneljeit egy széles panorámává fűzi Köd-állapotonként.
## godot --headless --path . -s res://tools/stitch_tower.gd
## (a promptcsomag 3 panelt kér, az RpTower egy széles képet vár: art/rp/tower/default_<állapot>.png)
## A panelek külön készültek, ezért a találkozásnál OVERLAP pixelen át egymásba úsznak (nincs varrat).

const MAP := {"tiszta": "deeszkalacio", "alap": "semleges", "eszkalalt": "eszkalacio"}
const OVERLAP := 160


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
		w -= OVERLAP * (parts.size() - 1)
		var out := Image.create(w, h, false, Image.FORMAT_RGB8)
		var x := 0
		for i in parts.size():
			var p := parts[i]
			out.blit_rect(p, Rect2i(Vector2i.ZERO, p.get_size()), Vector2i(x, 0))
			if i > 0:  # átúszás: az előző panel vége és ennek az eleje
				var prev := parts[i - 1]
				for dx in OVERLAP:
					var t := float(dx) / OVERLAP
					for y in h:
						out.set_pixel(x + dx, y, prev.get_pixel(prev.get_width() - OVERLAP + dx, y).lerp(p.get_pixel(dx, y), t))
			x += p.get_width() - OVERLAP
		var dst := "res://art/rp/tower/default_%s.png" % MAP[src]
		out.save_png(ProjectSettings.globalize_path(dst))
		print(dst, " ", out.get_size())
	quit(0)
