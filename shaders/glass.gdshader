shader_type canvas_item;
// Ablaküveg: lefolyó esőcseppek, enyhe pára a széleken, karcok.
// rain: 0 = nincs, 1 = szakad. snow: hópelyhek. fog_edge: pára a peremen.

uniform float rain : hint_range(0.0, 1.0) = 0.4;
uniform float snow : hint_range(0.0, 1.0) = 0.0;
uniform float fog_edge : hint_range(0.0, 1.0) = 0.35;

float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

void fragment() {
	vec2 uv = UV;
	float a = 0.0;
	vec3 col = vec3(0.8, 0.85, 0.85);
	// esőcsíkok: oszloponként egy-egy csepp, eltérő sebességgel
	float cols = 90.0;
	float cx = floor(uv.x * cols);
	float r = hash(vec2(cx, 3.1));
	if (r < rain) {
		float sp = 0.15 + hash(vec2(cx, 7.7)) * 0.35;
		float y = fract(TIME * sp + hash(vec2(cx, 1.3)));
		float d = uv.y - y;
		float x = fract(uv.x * cols) - 0.5;
		float drop = smoothstep(0.08, 0.0, abs(x)) * smoothstep(0.0, -0.12, d) * smoothstep(-0.25, -0.12, d);
		float head = smoothstep(0.18, 0.0, length(vec2(x * 0.6, d * 40.0)));
		a += drop * 0.25 + head * 0.35;
	}
	// hó: lassan hulló pelyhek
	if (snow > 0.0) {
		vec2 g = uv * vec2(40.0, 24.0) + vec2(sin(TIME * 0.5 + uv.y * 6.0) * 0.6, -TIME * 1.5);
		vec2 id = floor(g);
		vec2 f = fract(g) - 0.5;
		float s = step(1.0 - snow * 0.35, hash(id)) * smoothstep(0.18, 0.0, length(f));
		a += s * 0.8;
		col = mix(col, vec3(1.0), s);
	}
	// pára a peremen
	vec2 c = abs(uv - 0.5) * 2.0;
	float e = max(c.x, c.y);
	a += smoothstep(0.65, 1.0, e) * fog_edge * 0.6;
	COLOR = vec4(col, clamp(a, 0.0, 0.85));
}
