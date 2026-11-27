shader_type canvas_item;
// Festett utóeffekt: papírszemcse, vignetta, enyhe deszaturáció,
// és a bűntudat-torzítás (hullámzás + elsötétülés a szélek felé).

uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform float guilt : hint_range(0.0, 1.0) = 0.0;
uniform float darkness : hint_range(0.0, 1.0) = 0.0;
uniform float grain : hint_range(0.0, 0.3) = 0.07;
uniform float desat : hint_range(0.0, 1.0) = 0.25;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

void fragment() {
	vec2 uv = SCREEN_UV;
	float t = TIME;
	// bűntudat: lassú hullámzás a szélek felé
	vec2 c = uv - 0.5;
	float edge = dot(c, c) * 2.0;
	uv += vec2(sin(uv.y * 18.0 + t * 1.3), cos(uv.x * 14.0 + t * 1.1)) * 0.004 * guilt * edge;
	vec3 col = texture(screen_tex, uv).rgb;
	// deszaturáció
	float l = dot(col, vec3(0.299, 0.587, 0.114));
	col = mix(col, vec3(l), desat);
	// papírszemcse (lassan változik, mint a festett textúra)
	float n = hash(floor(uv * vec2(640.0, 360.0)) + floor(t * 8.0));
	col += (n - 0.5) * grain;
	// vignetta + sötétség
	float vig = smoothstep(0.85, 0.2, length(c * vec2(1.0, 1.3)));
	col *= mix(1.0, vig, 0.55 + 0.35 * darkness);
	col *= 1.0 - darkness * 0.35;
	COLOR = vec4(col, 1.0);
}
