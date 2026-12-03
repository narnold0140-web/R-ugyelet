extends Control
class_name Scene25D
## Általános 2.5D helyszín (4. ágens): 3–5 parallax réteg a data/rp/locations.json-ból,
## karakter-horgonyok (talppont, méret, rétegsorrend), biztonsági zóna, enyhe fejmozgás-parallax
## és zseblámpa-maszk horgony. Amíg nincs festett kép, színátmenetes/tömbös helyőrző rajzolódik.
##
## Koordináták: a rétegek, horgonyok és ajtók az 1280×720-as tervméretre normalizáltak (0..1),
## és „cover” illesztéssel kerülnek a nézetre (a háttér kitölti a képernyőt, a felesleg levágódik).
## A safe_zone a látható nézetre normalizált: ide kell esnie minden alak arcának és felsőtestének.

signal flashlight_changed(pos: Variant)

const DESIGN := Vector2(1280, 720)
const CHAR_ASPECT := 0.36        ## a felsőtest-doboz szélessége az alak magasságához képest
const UPPER_BODY := 0.45         ## az alak felső hányada: arc + felsőtest
const SWAY_PX := 5.0             ## a fejmozgás legnagyobb kitérése a legközelebbi rétegen
const POINTER_PX := 7.0          ## a mutató felé dőlés legnagyobb kitérése

var loc_id := ""
var loc: Dictionary = {}
var ctx: Dictionary = {}
var layer_root: Control
var fog_slot: Control            ## ide teszi az 5. ágens a köd-shadert (a távoli rétegek fölött)
var flashlight_material: ShaderMaterial   ## ha be van állítva, a set_flashlight paraméterezi
var flashlight_pos: Variant = null
var debug_safe_zone := false
var sway_enabled := true

var _layers: Array[Control] = []         ## rétegek sorrendben
var _layer_depth: Array[float] = []
var _chars: Array[Dictionary] = []       ## {node, anchor_id}
var _t := 0.0
var _sway := Vector2.ZERO


func setup(id: String, data: Dictionary, context := {}) -> void:
	loc_id = id
	loc = data
	ctx = context


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_PASS
	_t = randf() * 30.0
	sway_enabled = not _reduced_motion()
	_build()
	resized.connect(_relayout)


func _build() -> void:
	layer_root = Control.new()
	layer_root.name = "Layers"
	layer_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(layer_root)
	for l in loc.get("layers", []):
		_add_layer(l)
	fog_slot = Control.new()
	fog_slot.name = "FogSlot"
	fog_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fog_slot.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer_root.add_child(fog_slot)
	layer_root.move_child(fog_slot, mini(1, layer_root.get_child_count() - 1))
	_relayout()


# --- Rétegek ------------------------------------------------------------

func _add_layer(l: Dictionary) -> void:
	var holder := Control.new()
	holder.name = "L_" + String(l.get("id", str(_layers.size())))
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer_root.add_child(holder)
	var art := String(l.get("art", ""))
	if art != "" and ResourceLoader.exists(art):
		var tex := TextureRect.new()
		tex.texture = load(art)
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_SCALE
		_fill(tex)
		holder.add_child(tex)
	else:
		_add_placeholder(holder, l)
	if l.has("modulate"):
		holder.modulate = to_color(l.modulate)
	_layers.append(holder)
	_layer_depth.append(float(l.get("depth", 0.5)))


func _add_placeholder(holder: Control, l: Dictionary) -> void:
	if l.has("gradient"):
		var g := Gradient.new()
		g.set_color(0, to_color(l.gradient[0]))
		g.set_color(1, to_color(l.gradient[1]))
		var gt := GradientTexture2D.new()
		gt.gradient = g
		gt.width = 4
		gt.height = 64
		gt.fill_from = Vector2(0, 0)
		gt.fill_to = Vector2(0, 1)
		var tex := TextureRect.new()
		tex.texture = gt
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_SCALE
		_fill(tex)
		holder.add_child(tex)
	elif l.has("color"):
		var cr := ColorRect.new()
		cr.color = to_color(l.color)
		_fill(cr)
		holder.add_child(cr)
	for b in l.get("blocks", []):
		var br := ColorRect.new()
		br.color = to_color(b.get("color", [0, 0, 0]))
		br.mouse_filter = Control.MOUSE_FILTER_IGNORE
		br.set_meta("rect", to_rect(b.get("rect", [0, 0, 1, 1])))
		holder.add_child(br)


func _fill(c: Control) -> void:
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


## A rétegek a tervméretben értelmezett téglalapjukat kapják, „cover” illesztéssel, a parallax
## kitérésnyi ráhagyással (így a széleik soha nem látszanak).
func _relayout() -> void:
	var vs := view_size()
	var margin := SWAY_PX + POINTER_PX + 2.0
	for i in _layers.size():
		var l: Dictionary = loc.layers[i]
		var r := design_to_view(to_rect(l.get("rect", [0, 0, 1, 1])), vs)
		r = r.grow(margin)
		var holder := _layers[i]
		holder.set_anchors_preset(Control.PRESET_TOP_LEFT)
		holder.position = r.position
		holder.size = r.size
		holder.set_meta("base", r.position)
		for c in holder.get_children():
			if c.has_meta("rect"):
				var br: Rect2 = design_to_view(c.get_meta("rect"), vs)
				c.position = br.position - r.position
				c.size = br.size
	for c in _chars:
		_apply_anchor(c)
	queue_redraw()


# --- Horgonyok ----------------------------------------------------------

## Karakter elhelyezése egy horgonyon. A node lehet Control (a méretét is megkapja) vagy Node2D
## (a talppontra kerül, a scale-t kapja). A karakter a horgony z rétege után áll.
func place_character(node: CanvasItem, anchor_id: String) -> bool:
	if not loc.get("anchors", {}).has(anchor_id):
		push_warning("Ismeretlen horgony: %s/%s" % [loc_id, anchor_id])
		return false
	if node.get_parent() != null:
		node.get_parent().remove_child(node)
	layer_root.add_child(node)
	var entry := {"node": node, "anchor_id": anchor_id}
	_chars.append(entry)
	_apply_anchor(entry)
	return true


func remove_character(node: CanvasItem) -> void:
	for i in range(_chars.size() - 1, -1, -1):
		if _chars[i].node == node:
			_chars.remove_at(i)
	if node.get_parent() == layer_root:
		layer_root.remove_child(node)


func anchor_info(anchor_id: String) -> Dictionary:
	return fit_anchor(loc.get("anchors", {}).get(anchor_id, {}), safe_zone(), view_size())


func _apply_anchor(entry: Dictionary) -> void:
	var node: CanvasItem = entry.node
	var a: Dictionary = loc.anchors[entry.anchor_id]
	var fit := fit_anchor(a, safe_zone(), view_size())
	var z := clampi(int(a.get("z", 0)), 0, maxi(_layers.size() - 1, 0))
	if _layers.size() > 0:
		layer_root.move_child(node, _layers[z].get_index() + 1)
	entry.depth = _layer_depth[z] if _layer_depth.size() > z else 0.5
	if node is Control:
		var c := node as Control
		c.set_anchors_preset(Control.PRESET_TOP_LEFT)
		c.size = fit.figure_rect.size
		c.position = fit.figure_rect.position
		entry.base = c.position
	elif node is Node2D:
		var n := node as Node2D
		n.position = fit.feet
		n.scale = Vector2.ONE * float(fit.scale)
		entry.base = n.position


func safe_zone() -> Rect2:
	return to_rect(loc.get("safe_zone", [0.1, 0.05, 0.8, 0.7]))


## A horgony illesztése egy adott nézetméretre. Visszaad: feet (talppont), scale (pixel-szorzó
## a tervmérethez), figure_rect (az egész alak), upper_rect (arc + felsőtest), shifted (igazítva lett-e).
## Ha a felsőtest kilógna a biztonsági zónából, a horgony eltolódik (és ha kell, kicsinyedik).
static func fit_anchor(a: Dictionary, zone_norm: Rect2, vs: Vector2) -> Dictionary:
	var pos: Array = a.get("pos", [0.5, 0.9])
	var s := cover_scale(vs)
	var off := cover_offset(vs)
	var feet := Vector2(float(pos[0]) * DESIGN.x, float(pos[1]) * DESIGN.y) * s + off
	var h := float(a.get("height", 0.6)) * DESIGN.y * s * float(a.get("scale", 1.0))
	var zone := Rect2(zone_norm.position * vs, zone_norm.size * vs)
	var k := 1.0
	var upper_size := Vector2(h * CHAR_ASPECT, h * UPPER_BODY)
	if upper_size.x > zone.size.x or upper_size.y > zone.size.y:
		k = minf(zone.size.x / upper_size.x, zone.size.y / upper_size.y)
		h *= k
		upper_size *= k
	var upper := Rect2(Vector2(feet.x - upper_size.x * 0.5, feet.y - h), upper_size)
	var shift := Vector2.ZERO
	if upper.position.x < zone.position.x:
		shift.x = zone.position.x - upper.position.x
	elif upper.end.x > zone.end.x:
		shift.x = zone.end.x - upper.end.x
	if upper.position.y < zone.position.y:
		shift.y = zone.position.y - upper.position.y
	elif upper.end.y > zone.end.y:
		shift.y = zone.end.y - upper.end.y
	feet += shift
	upper.position += shift
	var fig := Rect2(Vector2(feet.x - h * 0.5 * 0.6, feet.y - h), Vector2(h * 0.6, h))
	return {"feet": feet, "scale": s * float(a.get("scale", 1.0)) * k, "height": h,
		"figure_rect": fig, "upper_rect": upper, "zone": zone,
		"shifted": shift != Vector2.ZERO or k < 1.0}


static func cover_scale(vs: Vector2) -> float:
	return maxf(vs.x / DESIGN.x, vs.y / DESIGN.y)


static func cover_offset(vs: Vector2) -> Vector2:
	return (vs - DESIGN * cover_scale(vs)) * 0.5


## Tervméretre normalizált téglalap → nézet-pixel („cover”).
static func design_to_view(r_norm: Rect2, vs: Vector2) -> Rect2:
	var s := cover_scale(vs)
	return Rect2(r_norm.position * DESIGN * s + cover_offset(vs), r_norm.size * DESIGN * s)


static func to_rect(a: Variant) -> Rect2:
	if a is Rect2:
		return a
	var arr: Array = a
	return Rect2(float(arr[0]), float(arr[1]), float(arr[2]), float(arr[3]))


static func to_color(a: Variant) -> Color:
	if a is Color:
		return a
	var arr: Array = a
	return Color(float(arr[0]), float(arr[1]), float(arr[2]), float(arr[3]) if arr.size() > 3 else 1.0)


func view_size() -> Vector2:
	return size if size.x > 1.0 and size.y > 1.0 else DESIGN


# --- Fejmozgás és zseblámpa --------------------------------------------

func _process(delta: float) -> void:
	_t += delta
	var target := Vector2.ZERO
	if sway_enabled:
		# az ember sodródik: két egymáshoz nem illő lassú szinusz, plusz a mutató felé enyhe dőlés
		target = Vector2(sin(_t * 0.37) + 0.5 * sin(_t * 0.91 + 1.3), 0.6 * sin(_t * 0.29 + 0.7)) * (SWAY_PX / 1.5)
		var vs := view_size()
		var m := get_local_mouse_position()
		if Rect2(Vector2.ZERO, vs).has_point(m):
			target += ((m - vs * 0.5) / (vs * 0.5)).clamp(Vector2(-1, -1), Vector2(1, 1)) * POINTER_PX
	_sway = _sway.lerp(target, clampf(delta * 1.5, 0.0, 1.0))
	_apply_sway()


func _apply_sway() -> void:
	for i in _layers.size():
		var holder := _layers[i]
		if holder.has_meta("base"):
			holder.position = Vector2(holder.get_meta("base")) - _sway * _layer_depth[i]
	for c in _chars:
		if c.has("base") and is_instance_valid(c.node):
			c.node.position = Vector2(c.base) - _sway * float(c.get("depth", 0.5))


func current_sway() -> Vector2:
	return _sway


## Zseblámpa-maszk horgony: a pozíció nézet-pixelben, null = kikapcsolva. Az 5. ágens shadere a
## flashlight_material-on keresztül kapja (flashlight_on, flashlight_pos, flashlight_pos_norm).
func set_flashlight(pos: Variant) -> void:
	flashlight_pos = pos
	if flashlight_material:
		flashlight_material.set_shader_parameter("flashlight_on", pos != null)
		if pos != null:
			flashlight_material.set_shader_parameter("flashlight_pos", pos)
			flashlight_material.set_shader_parameter("flashlight_pos_norm", Vector2(pos) / view_size())
	flashlight_changed.emit(pos)


func _draw() -> void:
	if debug_safe_zone:
		var z := safe_zone()
		var vs := view_size()
		draw_rect(Rect2(z.position * vs, z.size * vs), Color(0.4, 1.0, 0.6, 0.6), false, 2.0)
		for id in loc.get("anchors", {}):
			var f := anchor_info(id)
			draw_rect(f.upper_rect, Color(1.0, 0.62, 0.28, 0.7), false, 2.0)


static func _reduced_motion() -> bool:
	var ml := Engine.get_main_loop() as SceneTree
	var m: Node = ml.root.get_node_or_null("Motion") if ml else null
	return m != null and m.get("reduced_motion") == true
