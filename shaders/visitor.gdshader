shader_type canvas_item;
// Látogató-portré: lágy kifutás a ködbe (a kép széle beleolvad),
// köd-tónus, és a Hasonmás-hullámzás (csak ritkán, alig észrevehetően).

uniform float fade_in : hint_range(0.0, 1.0) = 1.0;
uniform float fog_tint : hint_range(0.0, 1.0) = 0.12;
uniform float shadow_mode : hint_range(0.0, 1.0) = 0.0;  // 1 = árnyékként rajzolva
uniform float glitch : hint_range(0.0, 1.0) = 0.0;
uniform float uv_light : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 uv = UV;
	uv.x += sin(uv.y * 60.0 + TIME * 30.0) * 0.004 * glitch;
	vec4 c = texture(TEXTURE, uv);
	// lágy maszk: oldalt és felül elhalványul, alul kemény (a párkány takarja)
	float mx = smoothstep(0.0, 0.22, uv.x) * smoothstep(1.0, 0.78, uv.x);
	float my = smoothstep(0.0, 0.18, uv.y);
	// a sötét háttér is átlátszóbb legyen
	float lum = dot(c.rgb, vec3(0.299, 0.587, 0.114));
	float bg = smoothstep(0.04, 0.16, lum);
	float a = mx * my * mix(0.55, 1.0, bg) * fade_in;
	vec3 col = mix(c.rgb, vec3(0.55, 0.6, 0.6), fog_tint * (1.0 - my * 0.5));
	col = mix(col, col * vec3(0.7, 0.45, 1.2) + vec3(0.08, 0.0, 0.15), uv_light);
	if (shadow_mode > 0.5) {
		col = vec3(0.02, 0.03, 0.03);
		a *= 0.55 * bg;
	}
	COLOR = vec4(col, a * c.a);
}
