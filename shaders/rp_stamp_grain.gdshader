shader_type canvas_item;
// A gumibélyegző lenyomatának egyenetlen tintája: száraz foltok és szemcse, a nyomás szerint.
// Képernyő-koordinátás zajból (a lenyomat vonalai rajzolt primitívek, nincs saját UV-juk).

uniform float pressure : hint_range(0.0, 1.0) = 0.8; // 1 = erős, teli lenyomat
uniform vec2 seed = vec2(0.0);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

void fragment() {
	vec2 p = FRAGCOORD.xy + seed;
	float blot = noise(p * 0.045) * 0.65 + noise(p * 0.21) * 0.35;  // nagyobb száraz foltok + szemcse
	float dry = 1.0 - pressure;
	float ink = smoothstep(dry * 0.85, dry * 0.85 + 0.25, blot);
	COLOR.a *= mix(0.25, 0.92, ink) * (0.75 + 0.25 * pressure);
}
