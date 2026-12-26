shader_type canvas_item;
// Hắc Diện Kintsugi — Luxury Obsidian Stone with Voronoi Liquid-Gold Seams & Diagonal Gold Sweep!

uniform float u_time = 0.0;
uniform float u_pulse = 0.0;

vec2 hash2(vec2 p) {
	p = vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)));
	return fract(sin(p) * 43758.5453);
}

float voronoi_edge(vec2 x) {
	vec2 n = floor(x);
	vec2 f = fract(x);
	vec2 mg, mr;
	float md = 8.0;
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 g = vec2(float(i), float(j));
			vec2 o = hash2(n + g);
			vec2 r = g + o - f;
			float d = dot(r, r);
			if (d < md) { md = d; mr = r; mg = g; }
		}
	}
	md = 8.0;
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 g = mg + vec2(float(i), float(j));
			vec2 o = hash2(n + g);
			vec2 r = g + o - f;
			if (dot(mr - r, mr - r) > 0.0001) {
				md = min(md, dot(0.5 * (mr + r), normalize(r - mr)));
			}
		}
	}
	return md;
}

void fragment() {
	vec2 uv = UV;
	// Deep matte obsidian slate
	vec3 col = mix(vec3(0.035, 0.036, 0.052), vec3(0.070, 0.068, 0.086), uv.y);

	// Real crisp Voronoi Kintsugi gold lacquer cracks!
	float ed = voronoi_edge(uv * vec2(5.2, 3.0) + vec2(1.7, 0.9));
	float seam = smoothstep(0.055, 0.008, ed);
	float seam_glow = smoothstep(0.18, 0.01, ed) * 0.25;

	// Diagonal shimmering gold light sweeping across the whole arena every ~5.5s
	float sweep_pos = fract(u_time * 0.16) * 2.4 - 0.7;
	float sheen = exp(-pow((uv.x + uv.y * 0.55) - sweep_pos, 2.0) * 22.0);

	vec3 gold_base = vec3(0.86, 0.62, 0.16);
	vec3 gold_hi = vec3(1.0, 0.92, 0.58);
	vec3 gold = mix(gold_base, gold_hi, clamp(sheen + u_pulse, 0.0, 1.0));

	col += gold * (seam * (0.68 + sheen * 0.75 + u_pulse * 0.85) + seam_glow * (0.35 + sheen * 0.65));

	// Subtle outer warmth
	float vig = smoothstep(0.25, 0.95, length((uv - 0.5) * vec2(1.15, 1.0)));
	col *= mix(0.86, 1.08, vig * 0.5);

	// Reactive gold gleam wave
	float ring = exp(-abs(length((uv - vec2(0.38, 0.50)) * vec2(1.4, 1.0)) - (1.0 - u_pulse) * 0.92) * 16.0);
	col += gold_hi * ring * u_pulse * 0.34;

	COLOR = vec4(col, 1.0);
}
