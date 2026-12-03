shader_type canvas_item;
// Rautópálya – a kép egyetlen kompozit lépése (teljes képernyős ColorRect a jelenet fölött).
//
// Bemenetek:
//   scene_tex – a festett lapok köd nélkül (SubViewport), vagy a képernyő (use_screen = true).
//   fog_tex   – negyed felbontású sűrűség-viewport (rp_fog_card mode 1/2):
//               R/G/B = takarás a 0/1/2 mélységi slot ELŐTT, A = a látszó köd összesen.
//   light_tex – fél felbontású fényréteg: R/G/B = a 0/1/2 slot fényének intenzitása (szürke maszkok):
//               0 = távoli nátriumlámpák, 1 = a nedves aszfalt tükröződése, 2 = az asztali lámpa.
//               A színt a slot_tint_* adja. A festett lapokon a lámpák fénye NINCS beleégetve.
//
// A Köd elnyeli a fényt: a fény nem halványul, hanem kivágott foltként tűnik el, ahol a takarás
// eléri a küszöböt (swallow_at). Sorrend a Köd-szint emelkedésével: lámpák → aszfalt → asztal.
// Utána: ACES tónus, emelt (hideg) feketék, 24 fps-es szemcse, enyhe vignetta.
// Kromatikus aberráció szándékosan NINCS (a mozgásnyelv tiltja a „lencsés” trükköket).

uniform bool use_screen = false;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform sampler2D scene_tex : filter_linear, hint_default_black;
uniform sampler2D fog_tex : filter_linear, hint_default_transparent;
uniform sampler2D light_tex : filter_linear, hint_default_black;

uniform vec4 fog_color : source_color = vec4(0.30, 0.35, 0.33, 1.0); // a köd nem világít: tompa, hideg
uniform float fog_amount : hint_range(0.0, 1.0) = 1.0;
uniform float swallow_at : hint_range(0.05, 1.0) = 0.55;   // ennyi takarásnál tűnik el a fény
uniform float swallow_soft : hint_range(0.005, 0.3) = 0.04; // kicsi = kivágott folt, nem halványulás

uniform vec4 slot_tint_0 : source_color = vec4(1.00, 0.55, 0.18, 1.0); // nátrium
uniform vec4 slot_tint_1 : source_color = vec4(0.95, 0.50, 0.20, 1.0); // nátrium a vizes aszfalton
uniform vec4 slot_tint_2 : source_color = vec4(1.00, 0.80, 0.55, 1.0); // izzós asztali lámpa
uniform float light_gain : hint_range(0.0, 4.0) = 0.8; // magasabbnál az ACES sárgába viszi a nátriumot

uniform float exposure : hint_range(0.1, 4.0) = 1.0;
uniform vec3 black_lift = vec3(0.035, 0.045, 0.042);   // emelt, kissé zöldes feketék (filmkocka)
uniform float grain_amount : hint_range(0.0, 0.2) = 0.045; // 0 = kikapcsolva (akadálymentesség)
uniform float grain_fps = 24.0;
uniform float vignette : hint_range(0.0, 1.0) = 0.22;
uniform float flash : hint_range(0.0, 1.0) = 0.0;      // lövés: 1 kockára 1, utána vágás (script)

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

vec3 to_linear(vec3 c) { return pow(max(c, vec3(0.0)), vec3(2.2)); }
vec3 to_srgb(vec3 c) { return pow(max(c, vec3(0.0)), vec3(1.0 / 2.2)); }

// ACES filmic közelítés (Narkowicz 2015).
vec3 aces(vec3 x) {
	return clamp((x * (2.51 * x + 0.03)) / (x * (2.43 * x + 0.59) + 0.14), 0.0, 1.0);
}

float visible(float cover) {
	// 1 = a fény látszik, 0 = elnyelte a köd. Meredek átmenet: kivágott folt.
	return 1.0 - smoothstep(swallow_at - swallow_soft, swallow_at + swallow_soft, cover * fog_amount);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec3 base = use_screen ? texture(screen_tex, uv).rgb : texture(scene_tex, UV).rgb;
	vec4 fog = texture(fog_tex, UV);
	vec3 lights = texture(light_tex, UV).rgb;

	vec3 col = to_linear(base) * exposure;
	vec3 add = lights.r * visible(fog.r) * to_linear(slot_tint_0.rgb)
		+ lights.g * visible(fog.g) * to_linear(slot_tint_1.rgb)
		+ lights.b * visible(fog.b) * to_linear(slot_tint_2.rgb);
	col += add * light_gain;

	// A köd maga: tompa szín, nem ragyog. Mindent eltakar, ami mögötte van.
	col = mix(col, to_linear(fog_color.rgb), clamp(fog.a * fog_amount, 0.0, 1.0) * fog_color.a);

	col = aces(col);
	col = to_srgb(col);
	col = black_lift + col * (vec3(1.0) - black_lift);

	// 24 fps-es szemcse: kockánként változik, a középtónusokban a legerősebb.
	float frame = floor(TIME * grain_fps);
	float n = hash12(floor(FRAGCOORD.xy) + vec2(frame * 17.0, frame * 31.0)) - 0.5;
	float l = dot(col, vec3(0.299, 0.587, 0.114));
	col += n * grain_amount * (1.0 - abs(l * 2.0 - 1.0) * 0.6);

	vec2 c = UV - 0.5;
	float vig = 1.0 - smoothstep(0.25, 0.85, length(c * vec2(1.0, 1.25)));
	col *= mix(1.0, vig, vignette);

	col = mix(col, vec3(1.0, 0.97, 0.9), flash);
	COLOR = vec4(clamp(col, 0.0, 1.0), 1.0);
}
