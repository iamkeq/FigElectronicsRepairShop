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

// What is on once it works: a fig tree on a hill at sunset.
vec3 tree(vec2 p) {
	vec2 q = p * vec2(size.x / size.y, 1.0);
	vec3 c = mix(vec3(1.0, 0.62, 0.32), vec3(0.32, 0.45, 0.88), clamp(0.35 - q.y * 1.6, 0.0, 1.0));
	c = mix(c, vec3(1.0, 0.92, 0.55), 1.0 - smoothstep(0.085, 0.092, length(q - vec2(0.33, 0.02))));
	c = mix(c, vec3(0.22, 0.56, 0.32), smoothstep(-0.005, 0.005, q.y - 0.2 + 0.12 * cos(q.x * 2.4)));
	c = mix(c, vec3(0.36, 0.22, 0.13), step(abs(q.x + 0.1), 0.022) * step(abs(q.y - 0.02), 0.1));
	float leaf = min(min(length(q - vec2(-0.1, -0.16)) - 0.13, length(q - vec2(-0.2, -0.09)) - 0.09), length(q - vec2(0.0, -0.09)) - 0.09);
	c = mix(c, vec3(0.16, 0.47, 0.27), 1.0 - smoothstep(-0.003, 0.003, leaf));
	float fig = min(min(length(q - vec2(-0.17, -0.1)), length(q - vec2(-0.04, -0.14))), length(q - vec2(-0.1, -0.2))) - 0.021;
	return mix(c, vec3(0.62, 0.26, 0.62), 1.0 - smoothstep(-0.003, 0.003, fig));
}

void fragment() {
	vec2 p = at;
	float pull = magnet * exp(-14.0 * dot(p - vec2(0.27, -0.25), p - vec2(0.27, -0.25)));
	p += normalize(p - vec2(0.27, -0.25) + 0.001) * pull * 0.09;
	vec3 c = vec3(card(p + red), card(p), card(p + blue)) + vec3(0.03, 0.05, 0.09);
	c = mix(c, tree(at), scenery);
	c = mix(c, vec3(0.75, 0.16, 0.85), pull * 0.8);
	c *= 0.9 + 0.1 * sin(at.y * size.y * 2600.0);
	c *= 1.0 - 0.55 * smoothstep(0.36, 0.52, max(abs(at.x), abs(at.y)));
	ALBEDO = c;
}
