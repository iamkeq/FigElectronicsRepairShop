shader_type spatial;
render_mode unshaded, shadows_disabled;
// The test screen beside a camera: a picture that gets sharper as the focus gets closer.

uniform float blur = 0.0;
uniform float light = 1.0;

#include "res://scripts/repair/scene.gdshaderinc"

void fragment() {
	vec2 p = UV - 0.5;
	vec3 c = tree(p, vec2(0.18, 0.13));
	float n = 1.0;
	for (int i = 1; i < 28; i++) {
		float a = float(i) * 2.399963;
		c += tree(p + vec2(cos(a), sin(a)) * blur * sqrt(float(i) / 28.0), vec2(0.18, 0.13));
		n += 1.0;
	}
	ALBEDO = mix(vec3(0.33, 0.35, 0.4), c / n, light) * (0.45 + 0.55 * light);
}
