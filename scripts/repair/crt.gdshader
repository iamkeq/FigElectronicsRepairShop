shader_type spatial;
render_mode unshaded, shadows_disabled;
// The picture on a box television. The model has no texture map, so the shape itself says where each spot is.

uniform vec2 size = vec2(0.284, 0.222);
uniform float roll = 0.0;
uniform vec2 red = vec2(0.0);
uniform vec2 blue = vec2(0.0);
uniform float magnet = 0.0;
uniform float scenery = 0.0;
varying vec2 at;

void vertex() {
	at = VERTEX.xz / size;
}

float ring(vec2 p, float r, float w) {
	return 1.0 - smoothstep(w, w + 0.006, abs(length(p) - r));
}

float bar(float d, float w) {
	return 1.0 - smoothstep(w, w + 0.006, abs(d));
}

// White lines on a dark card: a grid, a big circle and a target in the middle.
float card(vec2 p) {
	p.y = fract(p.y + 0.5 + roll) - 0.5;
	vec2 q = p * vec2(size.x / size.y, 1.0);
	float v = 0.0;
	vec2 g = abs(fract(q / 0.2 + 0.5) - 0.5) * 0.2;
	v = max(v, 0.45 * max(bar(g.x, 0.003), bar(g.y, 0.003)));
	v = max(v, ring(q, 0.36, 0.011));
	v = max(v, ring(q, 0.12, 0.011));
	v = max(v, max(bar(q.x, 0.007), bar(q.y, 0.007)) * step(length(q), 0.12));
	v *= step(abs(p.y), 0.462);
	return v;
}

#include "res://scripts/repair/scene.gdshaderinc"

void fragment() {
	vec2 p = at;
	float pull = magnet * exp(-14.0 * dot(p - vec2(0.27, -0.25), p - vec2(0.27, -0.25)));
	p += normalize(p - vec2(0.27, -0.25) + 0.001) * pull * 0.09;
	vec3 c = vec3(card(p + red), card(p), card(p + blue)) + vec3(0.03, 0.05, 0.09);
	c = mix(c, tree(at, size), scenery);
	c = mix(c, vec3(0.75, 0.16, 0.85), pull * 0.8);
	c *= 0.9 + 0.1 * sin(at.y * size.y * 2600.0);
	c *= 1.0 - 0.55 * smoothstep(0.36, 0.52, max(abs(at.x), abs(at.y)));
	ALBEDO = c;
}
