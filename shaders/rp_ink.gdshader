shader_type canvas_item;
// Rautópálya – pecsétlenyomatok adatból, egy irat (papír) sprite-ján.
// A lenyomat adat (helyzet, szög, nyomás, seed): menthető és determinisztikus. Minden lenyomat más:
// a nyomás egy irányba billen (pressure tilt), a gyenge nyomású részen száraz foltok maradnak,
// a tinta kissé beivódik a papírba. Legfeljebb 4 lenyomat; a feltöltést Motion.apply_stamps() végzi.
//
// stamp_N     = (u, v, szög [rad], méret [papír-UV szélesség])
// stamp_N_ink = (nyomás 0..1, seed 0..1, billenés iránya [rad], atlasz-cella 0..3)
// stamp_atlas: 2×2 atlasz, R csatorna = a pecsét rajzolata (1 = tinta). Fehér rajz fekete alapon.
//
// A közeledő pecsétből CSAK az árnyék látszik (shadow_*): elmosott, nagyobb folt, ami élesedik és
// zsugorodik, ahogy közeledik (Motion.stamp_state() adja az értékeket). Ütéskor eltűnik, megjelenik a tinta.

uniform sampler2D stamp_atlas : filter_linear_mipmap, hint_default_black;
uniform vec4 ink_color : source_color = vec4(0.36, 0.22, 0.48, 1.0); // hivatali lila
uniform int stamp_count : hint_range(0, 4) = 0;
uniform vec4 stamp_0 = vec4(0.5, 0.5, 0.0, 0.28);
uniform vec4 stamp_0_ink = vec4(0.8, 0.1, 0.0, 0.0);
uniform vec4 stamp_1 = vec4(0.5, 0.5, 0.0, 0.28);
uniform vec4 stamp_1_ink = vec4(0.8, 0.2, 0.0, 0.0);
uniform vec4 stamp_2 = vec4(0.5, 0.5, 0.0, 0.28);
uniform vec4 stamp_2_ink = vec4(0.8, 0.3, 0.0, 0.0);
uniform vec4 stamp_3 = vec4(0.5, 0.5, 0.0, 0.28);
uniform vec4 stamp_3_ink = vec4(0.8, 0.4, 0.0, 0.0);
uniform float paper_aspect = 0.7071; // papír szélesség / magasság (A4 álló)
uniform float tilt_amount : hint_range(0.0, 1.0) = 0.55;
uniform float dryness : hint_range(0.0, 1.0) = 0.5;
uniform float bleed : hint_range(0.0, 0.02) = 0.004;

uniform float shadow_amount : hint_range(0.0, 1.0) = 0.0;
uniform vec4 shadow_xform = vec4(0.5, 0.5, 0.0, 0.28); // mint a stamp_N
uniform float shadow_blur : hint_range(0.0, 1.0) = 1.0;  // 1 = nagyon elmosott (messze), 0 = éles
uniform float shadow_scale = 1.3;
uniform float shadow_cell = 0.0;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash12(i);
	float b = hash12(i + vec2(1.0, 0.0));
	float c = hash12(i + vec2(0.0, 1.0));
	float d = hash12(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

// Papír-UV → a pecsét saját koordinátái (-0.5..0.5); a papír képarányát kiegyenlíti.
vec2 to_local(vec2 uv, vec4 xf) {
	vec2 d = (uv - xf.xy) * vec2(1.0, 1.0 / paper_aspect);
	float c = cos(-xf.z);
	float s = sin(-xf.z);
	d = vec2(c * d.x - s * d.y, s * d.x + c * d.y);
	return d / max(xf.w, 0.0001);
}

vec2 atlas_uv(vec2 local, float cell) {
	float ci = floor(cell + 0.5);
	vec2 cell_origin = vec2(mod(ci, 2.0), floor(ci / 2.0)) * 0.5;
	return cell_origin + (clamp(local, vec2(-0.5), vec2(0.5)) + 0.5) * 0.5;
}

float design(vec2 local, float cell, float lod) {
	if (abs(local.x) > 0.5 || abs(local.y) > 0.5) {
		return 0.0;
	}
	return textureLod(stamp_atlas, atlas_uv(local, cell), lod).r;
}

float imprint(vec2 uv, vec4 xf, vec4 ink) {
	vec2 p = to_local(uv, xf);
	if (abs(p.x) > 0.56 || abs(p.y) > 0.56) {
		return 0.0;
	}
	// beivódás: kissé elkent, a nyomással nő
	float spread = bleed / max(xf.w, 0.0001) * (0.5 + ink.x);
	float m = design(p, ink.w, 0.0) * 0.5;
	m += design(p + vec2(spread, 0.0), ink.w, 0.0) * 0.125;
	m += design(p - vec2(spread, 0.0), ink.w, 0.0) * 0.125;
	m += design(p + vec2(0.0, spread), ink.w, 0.0) * 0.125;
	m += design(p - vec2(0.0, spread), ink.w, 0.0) * 0.125;
	// billenés: a pecsét egyik oldala erősebben nyomódott
	vec2 dir = vec2(cos(ink.z), sin(ink.z));
	float local_pressure = clamp(ink.x + dot(p, dir) * tilt_amount * 2.0, 0.0, 1.0);
	// száraz foltok: ahol a nyomás gyenge, a papír szemcséje kilátszik
	vec2 np = p * 9.0 + ink.y * 113.0;
	float grain = vnoise(np) * 0.65 + vnoise(np * 3.7) * 0.35;
	float dry = smoothstep(local_pressure - 0.15, local_pressure + 0.05, grain * (0.6 + dryness * 0.8));
	return clamp(m * (1.0 - dry) * mix(0.55, 1.0, local_pressure), 0.0, 1.0);
}

void fragment() {
	vec4 paper = texture(TEXTURE, UV);
	float ink = 0.0;
	if (stamp_count > 0) { ink = max(ink, imprint(UV, stamp_0, stamp_0_ink)); }
	if (stamp_count > 1) { ink = max(ink, imprint(UV, stamp_1, stamp_1_ink)); }
	if (stamp_count > 2) { ink = max(ink, imprint(UV, stamp_2, stamp_2_ink)); }
	if (stamp_count > 3) { ink = max(ink, imprint(UV, stamp_3, stamp_3_ink)); }

	vec3 col = paper.rgb;
	// a tinta szorzódik a papírral (a papír rostja átlátszik)
	col = mix(col, col * ink_color.rgb * 1.6, ink * ink_color.a);

	if (shadow_amount > 0.0) {
		vec4 sx = vec4(shadow_xform.xy, shadow_xform.z, shadow_xform.w * shadow_scale);
		vec2 sp = to_local(UV, sx);
		float lod = shadow_blur * 5.0;
		// a pecsét talpának tömör árnyéka: a rajzolat elmosva + egy lekerekített test
		vec2 q = abs(sp);
		float se = pow(pow(q.x, 4.0) + pow(q.y, 4.0), 0.25); // lekerekített talp (szuperellipszis)
		float body = 1.0 - smoothstep(0.36, 0.5 + shadow_blur * 0.25, se);
		float sh = max(body * 0.85, design(sp, shadow_cell, lod));
		col *= 1.0 - sh * shadow_amount * 0.55;
	}
	COLOR = vec4(col, paper.a);
}
