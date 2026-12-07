shader_type canvas_item;
// Életlen, sötétebb kép (az ablakon túli átkelő, amíg Szabó a pultot nézi): mipmap-szint szerinti elmosás.

uniform sampler2D tex : filter_linear_mipmap;
uniform float lod = 2.5;
uniform float dim = 0.6;

void fragment() {
	vec4 c = textureLod(TEXTURE, UV, lod);
	COLOR = vec4(c.rgb * dim, c.a) * COLOR;
}
