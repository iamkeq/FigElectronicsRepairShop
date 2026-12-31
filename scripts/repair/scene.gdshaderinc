// A fig tree on a hill at sunset. Shared by everything in the shop that shows a picture.
vec3 tree(vec2 p, vec2 size) {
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
