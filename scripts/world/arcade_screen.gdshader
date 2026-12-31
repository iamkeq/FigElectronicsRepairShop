shader_type spatial;
render_mode unshaded;
// A tiny made-up arcade game, drawn in chunky pixels.
uniform int game = 0;
uniform vec3 tint : source_color = vec3(0.5, 1.0, 0.9);

float box(vec2 p, vec2 at, vec2 size) {
	vec2 d = abs(p - at);
	return step(d.x, size.x) * step(d.y, size.y);
}

void fragment() {
	vec2 p = floor(UV * vec2(48.0, 40.0));
	float t = floor(TIME * 6.0);
	vec3 c = vec3(0.02, 0.02, 0.07);
	if (game == 0) {
		c += vec3(0.6) * step(0.985, fract(sin(dot(vec2(p.x, mod(p.y - t, 40.0)), vec2(12.99, 78.23))) * 43758.5));
		float march = floor(4.0 * sin(TIME * 0.9));
		for (int i = 0; i < 18; i++) {
			vec2 at = vec2(9.0 + float(i % 6) * 6.0 + march, 8.0 + float(i / 6) * 6.0);
			float hit = step(mod(t * 0.35 + float(i * 7), 40.0), 34.0);
			float body = box(p, at, vec2(1.0, 1.0)) + box(p, at + vec2(0.0, 1.0), vec2(2.0, 0.0)) + box(p, at + vec2(mod(t, 2.0) * 2.0 - 1.0, 2.0), vec2(0.0, 0.0));
			c = mix(c, i < 6 ? vec3(1.0, 0.35, 0.6) : (i < 12 ? vec3(1.0, 0.8, 0.2) : tint), min(body, 1.0) * hit);
		}
		float ship = 24.0 + floor(14.0 * sin(TIME * 0.7));
		c = mix(c, vec3(0.6, 1.0, 0.6), min(box(p, vec2(ship, 35.0), vec2(3.0, 0.0)) + box(p, vec2(ship, 34.0), vec2(1.0, 1.0)), 1.0));
		c = mix(c, vec3(1.0), box(p, vec2(ship, 32.0 - mod(TIME * 34.0, 30.0)), vec2(0.0, 1.0)));
	} else if (game == 2) {
		// A road rushing towards you, with bends and a car to pass.
		float far = max(p.y - 15.0, 0.0) / 25.0;
		float bend = sin(TIME * 0.6) * 12.0 * (1.0 - far) * (1.0 - far);
		float mid = 24.0 + floor(bend);
		float z = fract(1.5 / (far + 0.12) * 0.5 + TIME * 1.6);
		vec3 land = mix(vec3(0.1, 0.55, 0.25), vec3(0.14, 0.66, 0.3), step(0.5, z));
		vec3 road = mix(vec3(0.28), vec3(0.33), step(0.5, z));
		float half_w = 3.0 + far * 19.0;
		vec3 ground = mix(land, mix(vec3(1.0), vec3(0.95, 0.25, 0.2), step(0.5, z)), step(abs(p.x - mid), half_w + 1.0 + far * 2.0));
		ground = mix(ground, road, step(abs(p.x - mid), half_w));
		ground = mix(ground, vec3(1.0), step(abs(p.x - mid), far * 1.2) * step(0.5, z));
		vec3 sky = mix(vec3(0.95, 0.45, 0.5), vec3(0.25, 0.15, 0.55), 1.0 - p.y / 15.0);
		sky = mix(sky, vec3(1.0, 0.85, 0.35), step(length(p - vec2(34.0, 11.0)), 5.0));
		c = p.y < 15.0 ? sky : ground;
		float other = fract(TIME * 0.22);
		vec2 o = p - vec2(24.0 + floor(bend * (1.0 - other)) + floor(9.0 * other * sin(floor(TIME * 0.22) * 2.4)), 16.0 + floor(other * 24.0));
		float grow = 1.0 + other * 4.0;
		c = mix(c, vec3(0.3, 0.6, 1.0), step(abs(o.x), grow) * step(abs(o.y), grow * 0.6));
		vec2 me = p - vec2(24.0 + floor(8.0 * sin(TIME * 0.8)), 35.0);
		c = mix(c, tint, step(abs(me.x), 4.0) * step(abs(me.y), 1.5));
		c = mix(c, vec3(0.1), step(abs(me.x), 2.0) * step(abs(me.y + 2.0), 0.6) + step(abs(abs(me.x) - 3.5), 0.6) * step(abs(me.y - 2.0), 0.6));
	} else if (game == 3) {
		// A ball knocking out a wall of bricks.
		vec2 brick = floor(p / vec2(6.0, 3.0));
		vec2 inside = mod(p, vec2(6.0, 3.0));
		float there = step(1.0, brick.y) * step(brick.y, 5.0) * step(0.5, inside.x) * step(0.5, inside.y);
		float gone = step(fract(sin(dot(brick, vec2(12.7, 4.1))) * 311.7), fract(TIME * 0.04));
		vec3 paint = brick.y < 2.0 ? vec3(1.0, 0.35, 0.35) : brick.y < 3.0 ? vec3(1.0, 0.65, 0.2) : brick.y < 4.0 ? vec3(1.0, 0.9, 0.3) : brick.y < 5.0 ? vec3(0.35, 0.9, 0.5) : vec3(0.35, 0.7, 1.0);
		c = mix(c, paint, there * (1.0 - gone));
		vec2 ball = floor(vec2(3.0 + abs(mod(TIME * 21.0, 84.0) - 42.0), 18.0 + abs(mod(TIME * 17.0, 36.0) - 18.0)));
		c = mix(c, vec3(1.0), box(p, ball, vec2(1.0)));
		c = mix(c, tint, box(p, vec2(clamp(ball.x, 6.0, 42.0), 37.0), vec2(5.0, 1.0)));
	} else {
		vec2 cell = mod(p, vec2(8.0));
		float wall = step(cell.x, 0.5) * step(cell.y, 5.0) * step(0.4, fract(sin(dot(floor(p / 8.0), vec2(3.1, 7.7))) * 91.3));
		wall = max(wall, step(cell.y, 0.5) * step(0.45, fract(sin(dot(floor(p / 8.0), vec2(5.3, 2.9))) * 47.1)));
		wall = max(wall, 1.0 - box(p, vec2(23.5, 19.5), vec2(22.5, 18.5)));
		c = mix(c, vec3(0.2, 0.35, 1.0), wall);
		float eaten = step(p.x, mod(TIME * 9.0, 48.0)) * box(vec2(0.0, p.y), vec2(0.0, 20.0), vec2(1.0, 3.0));
		c = mix(c, vec3(1.0, 0.85, 0.6), step(abs(cell.x - 4.0), 0.5) * step(abs(cell.y - 4.0), 0.5) * (1.0 - eaten));
		vec2 me = p - vec2(floor(mod(TIME * 9.0, 48.0)), 20.0);
		float open = mod(t, 2.0) * step(0.0, me.x) * step(abs(me.y), me.x);
		c = mix(c, vec3(1.0, 0.85, 0.1), step(length(me), 2.6) * (1.0 - open));
		for (int i = 0; i < 3; i++) {
			vec2 g = p - vec2(floor(mod(TIME * (6.0 + float(i)) + float(i) * 17.0, 48.0)), 12.0 + float(i) * 12.0 - 4.0);
			c = mix(c, i == 0 ? vec3(1.0, 0.3, 0.3) : (i == 1 ? vec3(1.0, 0.6, 0.9) : tint), step(abs(g.x), 2.0) * step(abs(g.y), 2.0));
			c = mix(c, vec3(1.0), step(abs(abs(g.x) - 1.0), 0.4) * step(abs(g.y + 1.0), 0.4));
		}
	}
	c *= 0.88 + 0.12 * sin(UV.y * 500.0);
	ALBEDO = c * 1.35;
}
