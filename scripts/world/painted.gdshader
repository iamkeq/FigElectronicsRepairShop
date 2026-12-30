shader_type spatial;
// Hand-painted look: brushed wood, floor planks and leafy wallpaper, all drawn in code.
uniform int kind = 1;  // 0 paint, 1 wood, 2 floor planks, 3 wallpaper
uniform vec3 colour : source_color = vec3(0.5);
uniform vec3 accent : source_color = vec3(0.6);
uniform float gloss = 0.65;
instance uniform int grain = 0;  // which local axis the wood grain follows

varying vec3 local;
varying vec3 world;
varying vec3 facing;
varying vec3 world_facing;
varying float edge;
varying float seed;

float hash(vec2 p) {
	p = fract(p * vec2(0.1031, 0.1130) + 0.071);
	p += dot(p, p.yx + 33.33);
	return fract((p.x + p.y) * p.x * 17.0);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

// Brush strokes that run along x.
float strokes(vec2 p) {
	p.y += 0.012 * noise(vec2(p.x * 2.3, p.y * 5.0));
	return noise(vec2(p.x * 1.5, p.y * 16.0)) * 0.55 + noise(vec2(p.x * 3.4 + 7.0, p.y * 43.0)) * 0.45;
}

vec3 wood(vec3 c, vec2 p, float keep) {
	float s = strokes(p);
	c *= mix(1.0, mix(0.87, 1.09, smoothstep(0.2, 0.8, s)), keep);
	c *= 1.0 - 0.15 * keep * smoothstep(0.66, 0.74, noise(vec2(p.x * 0.9 + 3.0, p.y * 38.0)));
	return c * (0.88 + 0.24 * noise(p * vec2(1.7, 4.0)));
}

// A little sprig: a curved stem with pairs of rounded leaves and one at the tip.
float sprig(vec2 p) {
	p.x += 0.9 * p.y * p.y - 0.01;
	float m = smoothstep(0.0032, 0.0012, abs(p.x)) * step(-0.115, p.y) * step(p.y, 0.09);
	for (int i = 0; i < 7; i++) {
		float side = i == 6 ? 0.0 : (i % 2 == 0 ? 1.0 : -1.0);
		float up = i == 6 ? 0.075 : -0.065 + 0.047 * float(i / 2) + 0.012 * float(i % 2);
		float a = side * 0.95;
		vec2 o = p - vec2(0.0, up);
		vec2 q = vec2(o.x * cos(a) - o.y * sin(a), o.x * sin(a) + o.y * cos(a));
		float len = i == 6 ? 0.055 : 0.066 - 0.007 * float(i / 2);
		float t = q.y / len;
		float wide = 0.0135 * sin(3.1416 * pow(clamp(t, 0.0, 1.0), 0.85));
		m = max(m, smoothstep(0.002, -0.002, abs(q.x) - wide) * step(0.0, t) * step(t, 1.0) * (0.75 + 0.25 * step(0.0, q.x)));
	}
	return m;
}

void vertex() {
	local = VERTEX;
	facing = NORMAL;
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_facing = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	edge = COLOR.r;
	seed = floor(dot(MODEL_MATRIX[3].xyz, vec3(31.0, 57.0, 73.0)));
}

void fragment() {
	vec3 c = colour;
	float rough = gloss;
	if (kind == 2) {
		vec2 q = world.xz;
		float row = floor(q.y / 0.165);
		float x = q.x + hash(vec2(row, 4.0)) * 5.0;
		float col = floor(x / 1.45);
		float id = hash(vec2(row + 50.0, col + 9.0));
		vec2 at = vec2(x - col * 1.45, q.y - row * 0.165);
		c = mix(c, accent, id * 0.55) * (0.82 + 0.3 * hash(vec2(col, row + 80.0)));
		c = wood(c, vec2(x, at.y + id * 9.0), 1.0);
		float side = min(at.y, 0.165 - at.y);
		float end = min(at.x, 1.45 - at.x);
		float gap = min(side, end);
		c *= 1.0 + 0.22 * smoothstep(0.012, 0.006, gap);
		c *= mix(0.28, 1.0, smoothstep(0.002, 0.0045, gap));
		vec2 nail = vec2(end - 0.045, abs(at.y - 0.0825) - 0.045);
		c *= mix(0.35, 1.0, smoothstep(0.004, 0.0065, length(nail)));
		rough = 0.36 + 0.3 * noise(q * vec2(3.0, 9.0));
	} else if (kind == 3) {
		vec2 p = vec2(abs(world_facing.x) > 0.5 ? world.z : world.x, world.y);
		float row = floor(p.y / 0.36);
		float shift = mod(row, 2.0) * 0.24;
		vec2 cell = vec2(floor((p.x + shift) / 0.48), row);
		vec2 at = vec2(p.x + shift - (cell.x + 0.5) * 0.48, p.y - (row + 0.36) * 0.36);
		float turn = (hash(cell) - 0.5) * 0.7;
		at = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))) * at;
		c *= 0.84 + 0.3 * noise(p * 1.7) + 0.08 * noise(p * vec2(60.0, 9.0));
		c = mix(c, accent, 0.42 * sprig(at) * (0.7 + 0.3 * noise(p * 14.0)));
		c *= mix(0.72, 1.0, smoothstep(3.0, 2.45, world.y)) * mix(0.8, 1.0, smoothstep(0.9, 1.35, world.y));
	} else {
		vec3 n = abs(facing);
		vec2 p = grain == 0 ? vec2(local.x, n.y > 0.7 ? local.z : local.y) : (grain == 1 ? vec2(local.y, n.x > 0.7 ? local.z : local.x) : vec2(local.z, n.y > 0.7 ? local.x : local.y));
		float keep = clamp(1.25 - fwidth(p.y) * 45.0, 0.0, 1.0);
		p += vec2(hash(vec2(seed, 1.0)), hash(vec2(seed, 2.0))) * 10.0;
		if (kind == 1) {
			c = wood(c, p, keep);
		} else {
			c *= 0.86 + 0.28 * noise(p * vec2(3.0, 5.0)) + 0.06 * keep * noise(p * vec2(12.0, 70.0));
		}
		// Worn, lighter edges and darker feet, the way a painter would do it.
		c = mix(c, c * 1.5 + 0.02, 0.75 * smoothstep(0.93, 0.99, edge));
		c *= mix(vec3(0.62, 0.55, 0.68), vec3(1.0), smoothstep(-0.05, 0.95, world.y));
	}
	ALBEDO = c;
	ROUGHNESS = rough;
	SPECULAR = 0.45;
}
