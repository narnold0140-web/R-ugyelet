shader_type canvas_item;
// Rautópálya – ködréteg-kártya („fiók”). Egy vízszintes ködsáv egy festett lapon.
// A Köd nem gomolyog: rétegekben áll, mint az egymásra rakott iratok; a rétegek
// fiókszerűen elcsúsznak egymáson (slide), megállnak, pihennek. Lásd docs/MOTION.md.
//
// plate (festett lap): R = sűrűség (festett köd-tónus), G = erózió-maszk
//   (a G a sáv belseje felé nő: a coverage ezen a lépcsőn eszi vissza / adja hozzá a ködöt).
// flow_map: RG = folyásirány (0.5 = nyugalom), lassú belső kúszás két fázissal.
// coverage: 0 = nincs köd, 1 = teljes sáv. A Köd-szint és a jelenet állítja.
// slide: vízszintes eltolás lap-szélességben; a Motion.drawer_progress() hajtja, nem a TIME.
//
// mode 0 = SZÍN:    közvetlen rajz (köd-szín + alfa), kompozit nélküli, egyszerű jelenethez.
// mode 1 = SŰRŰSÉG: a negyed felbontású sűrűség-viewportba. RGB = mely mélységi slotok fényét
//                   takarja (covers), A = takarás. Hátulról előre kell rajzolni (Parallax2D sorrend),
//                   átlátszó, fekete hátterű viewportba: így a csatornák helyesen halmozódnak.
// mode 2 = TAKARÓ:  a szoba festett lapjának másolata a sűrűség-viewportban: ahol a szoba
//                   tömör, ott a mögötte lévő köd és fény nem látszik (RGBA = 0, alfa = lap alfa).

uniform int mode : hint_range(0, 2) = 0;
uniform sampler2D plate : repeat_enable, filter_linear_mipmap, hint_default_white;
uniform sampler2D flow_map : repeat_enable, filter_linear, hint_normal;
uniform vec4 fog_color : source_color = vec4(0.46, 0.52, 0.49, 1.0); // hideg zöldesszürke
uniform float coverage : hint_range(0.0, 1.0) = 0.6;
uniform float coverage_soft : hint_range(0.001, 0.5) = 0.08;
uniform float opacity : hint_range(0.0, 1.0) = 0.85;
uniform float slide = 0.0;                    // lap-szélességben; fiók-csúszás
uniform vec2 plate_scale = vec2(1.0, 1.0);    // hány lap fér a kártyára
uniform float flow_strength : hint_range(0.0, 0.2) = 0.035;
uniform float flow_speed : hint_range(0.0, 1.0) = 0.05; // csökkentett mozgásnál a script lassítja
uniform float time_scale = 1.0;
uniform float edge_top : hint_range(0.0, 0.5) = 0.04;    // a sáv teteje élesebb (papír éle)
uniform float edge_bottom : hint_range(0.0, 0.5) = 0.22; // az alja lágyan oldódik
uniform float edge_light : hint_range(0.0, 1.0) = 0.12;  // halvány fény a sáv felső élén
uniform vec3 covers = vec3(1.0, 1.0, 0.0);               // mode 1: takart mélységi slotok (távol, közép, közel)

float band(float y) {
	// y: 0 = a kártya teteje. Felül éles, alul lágy perem.
	// (a fordított smoothstep a GLSL-ben definiálatlan, ezért 1 - smoothstep)
	return smoothstep(0.0, max(edge_top, 0.001), y) * (1.0 - smoothstep(1.0 - max(edge_bottom, 0.001), 1.0, y));
}

vec2 sample_plate(vec2 uv) {
	vec4 p = texture(plate, uv);
	return p.rg;
}

void fragment() {
	if (mode == 2) {
		float a = texture(TEXTURE, UV).a;
		COLOR = vec4(0.0, 0.0, 0.0, a);
	} else {
		vec2 uv = UV * plate_scale + vec2(slide, 0.0);
		// Folyástérkép, két fázis: a nyúlás nem halmozódik, a mozgás nem ismétlődik láthatóan.
		vec2 f = (texture(flow_map, uv * 0.5).rg - 0.5) * 2.0 * flow_strength;
		float t = TIME * flow_speed * time_scale;
		float ph0 = fract(t);
		float ph1 = fract(t + 0.5);
		float w = abs(ph0 * 2.0 - 1.0);
		vec2 s0 = sample_plate(uv - f * ph0);
		vec2 s1 = sample_plate(uv - f * ph1 + vec2(0.37, 0.0));
		vec2 s = mix(s0, s1, w);
		// Erózió: a coverage küszöb a G-maszkon. 1 = minden látszik, 0 = semmi.
		float thr = 1.0 - coverage;
		float keep = smoothstep(thr - coverage_soft, thr + coverage_soft, s.g);
		if (coverage <= 0.0) {
			keep = 0.0;
		}
		float b = band(UV.y);
		float d = clamp(s.r * keep * b * opacity, 0.0, 1.0);
		if (mode == 1) {
			COLOR = vec4(covers, d);
		} else {
			float lit = edge_light * (1.0 - smoothstep(0.0, edge_top * 3.0 + 0.001, UV.y)) * keep;
			COLOR = vec4(fog_color.rgb + lit, d * fog_color.a);
		}
	}
}
