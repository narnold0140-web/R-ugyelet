shader_type canvas_item;
// Gomolygó köd az ablakon túl. Két rétegnyi zaj, lassan sodródik.

uniform sampler2D noise_tex : repeat_enable, filter_linear;
uniform vec4 fog_color : source_color = vec4(0.62, 0.66, 0.64, 1.0);
uniform float density : hint_range(0.0, 1.0) = 0.6;
uniform float speed = 0.02;

void fragment() {
	vec2 uv = UV;
	float a = texture(noise_tex, uv * vec2(1.2, 0.8) + vec2(TIME * speed, 0.0)).r;
	float b = texture(noise_tex, uv * vec2(2.3, 1.4) - vec2(TIME * speed * 1.7, TIME * 0.004)).r;
	float f = smoothstep(0.25, 0.85, a * 0.6 + b * 0.5);
	// alul sűrűbb (a talaj felett ül)
	f *= mix(0.55, 1.15, uv.y);
	COLOR = vec4(fog_color.rgb, clamp(f * density, 0.0, 0.95));
}
