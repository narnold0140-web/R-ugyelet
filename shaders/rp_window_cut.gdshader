shader_type canvas_item;
// A pult-közelkép elülső rétege: az ablaküveg helyén átlátszó (lágy széllel), hogy mögötte látsszon
// a kinti festett kép és az átkelő. A téglalap a Control saját koordinátáiban (pixel).

uniform vec4 cut_rect = vec4(567.0, 0.0, 713.0, 126.0); // x, y, szélesség, magasság
uniform float feather = 3.0;

varying vec2 local;

void vertex() {
	local = VERTEX;
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float dx = min(local.x - cut_rect.x, cut_rect.x + cut_rect.z - local.x);
	float dy = min(local.y - cut_rect.y, cut_rect.y + cut_rect.w - local.y);
	float inside = smoothstep(-feather, feather, min(dx, dy));
	COLOR = vec4(c.rgb, c.a * (1.0 - inside));
}
