shader_type spatial;
render_mode unshaded, shadows_disabled;
// One tile of a lost photo. The white frame around the whole photo helps to find the edges.

uniform int photo = 0;
uniform vec2 cell = vec2(0.0);
uniform vec2 cells = vec2(4.0, 3.0);

#include "res://scripts/repair/scene.gdshaderinc"

float disc(vec2 q, vec2 at, vec2 r) {
	return 1.0 - smoothstep(0.97, 1.03, length((q - at) / r));
}

vec3 dog(vec2 q) {
	vec3 c = mix(vec3(0.55, 0.83, 0.95), vec3(0.3, 0.6, 0.9), clamp(q.x + 0.5, 0.0, 1.0));
	c = mix(c, vec3(1.0, 0.85, 0.35), disc(q, vec2(0.5, -0.33), vec2(0.1)));
	c = mix(c, vec3(1.0), max(disc(q, vec2(-0.47, -0.3), vec2(0.12, 0.05)), disc(q, vec2(-0.4, -0.33), vec2(0.08, 0.06))));
	c = mix(c, vec3(0.36, 0.7, 0.36), step(0.22 + 0.03 * sin(q.x * 9.0), q.y));
	c = mix(c, vec3(0.75, 0.47, 0.25), disc(q, vec2(0.0, 0.42), vec2(0.26, 0.24)));
	c = mix(c, vec3(0.86, 0.6, 0.34), disc(q, vec2(0.0, 0.0), vec2(0.24, 0.26)));
	c = mix(c, vec3(0.5, 0.29, 0.15), max(disc(q, vec2(-0.25, -0.02), vec2(0.08, 0.2)), disc(q, vec2(0.25, -0.08), vec2(0.08, 0.17))));
	c = mix(c, vec3(0.98, 0.93, 0.85), disc(q, vec2(0.0, 0.1), vec2(0.13, 0.11)));
	c = mix(c, vec3(0.1), max(disc(q, vec2(0.0, 0.05), vec2(0.045, 0.032)), max(disc(q, vec2(-0.09, -0.06), vec2(0.025, 0.032)), disc(q, vec2(0.09, -0.06), vec2(0.025, 0.032)))));
	c = mix(c, vec3(1.0, 0.45, 0.5), disc(q, vec2(0.02, 0.18), vec2(0.035, 0.055)));
	c = mix(c, vec3(0.85, 0.2, 0.25), step(abs(q.y - 0.27 - q.x * q.x), 0.022) * step(abs(q.x), 0.2));
	c = mix(c, vec3(1.0, 0.35, 0.25), disc(q, vec2(-0.48, 0.34), vec2(0.075)));
	return mix(c, vec3(0.85, 0.3, 0.6), disc(q, vec2(0.47, 0.33), vec2(0.035)));
}

vec3 boat(vec2 q) {
	vec3 c = mix(vec3(1.0, 0.7, 0.55), vec3(0.45, 0.55, 0.9), clamp(-q.y * 2.0 + q.x * 0.5, 0.0, 1.0));
	c = mix(c, vec3(1.0, 0.95, 0.7), disc(q, vec2(-0.42, -0.24), vec2(0.11)));
	c = mix(c, mix(vec3(0.12, 0.45, 0.65), vec3(0.2, 0.7, 0.72), clamp(q.x + 0.5, 0.0, 1.0)), step(0.06, q.y));
	c = mix(c, vec3(0.96, 0.84, 0.58), step(0.33 - 0.12 * q.x, q.y));
	c = mix(c, vec3(1.0), step(-0.36, q.y) * step(q.y, 0.05) * step(0.02, q.x) * step(q.x, 0.02 + (q.y + 0.36) * 0.62));
	c = mix(c, vec3(0.95, 0.3, 0.28), step(-0.28, q.y) * step(q.y, 0.05) * step(q.x, 0.0) * step(-(q.y + 0.28) * 0.6, q.x));
	c = mix(c, vec3(0.42, 0.24, 0.14), step(0.07, q.y) * step(q.y, 0.15) * step(abs(q.x - 0.02), 0.3 - (q.y - 0.07) * 0.9));
	c = mix(c, vec3(0.3, 0.55, 0.3), disc(q, vec2(0.56, 0.04), vec2(0.16, 0.12)) * step(q.y, 0.07));
	c = mix(c, vec3(0.95, 0.35, 0.3), disc(q, vec2(-0.4, 0.38), vec2(0.08, 0.045)));
	return mix(c, vec3(1.0, 0.8, 0.3), disc(q, vec2(0.42, 0.4), vec2(0.05)));
}

void fragment() {
	vec2 p = (cell + UV) / cells - 0.5;
	vec2 q = p * vec2(1.32, 1.0);
	vec3 c = photo == 0 ? dog(q) : (photo == 1 ? boat(q) : tree(p, vec2(1.32, 1.0)));
	c = mix(vec3(0.97), c, step(abs(q.x), 0.625) * step(abs(p.y), 0.465));
	ALBEDO = c;
}
