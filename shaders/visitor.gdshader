shader_type canvas_item;
// Látogató: kivágott (átlátszó hátterű) portré. Alul beleolvad a ködbe,
// enyhe köd-tónus; árnyék-módban sötét sziluett. A köd a látogató MÖGÖTT van.

uniform float fade_in : hint_range(0.0, 1.0) = 1.0;
uniform float fog_tint : hint_range(0.0, 1.0) = 0.08;
uniform float shadow_mode : hint_range(0.0, 1.0) = 0.0;
uniform float glitch : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 uv = UV;
	uv.x += sin(uv.y * 60.0 + TIME * 30.0) * 0.004 * glitch;
	vec4 c = texture(TEXTURE, uv);
	// a kép oldalsó széle (ahol a portré levágódott) is beleolvad
	float a = c.a * fade_in * smoothstep(1.0, 0.82, uv.y) * smoothstep(0.0, 0.06, uv.x) * smoothstep(1.0, 0.94, uv.x);
	vec3 col = mix(c.rgb, vec3(0.55, 0.6, 0.6), fog_tint);
	if (shadow_mode > 0.5) {
		col = vec3(0.02, 0.03, 0.03);
		a *= 0.5;
	}
	COLOR = vec4(col, a);
}
