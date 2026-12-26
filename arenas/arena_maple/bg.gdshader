shader_type canvas_item;
// Võ Đường Lá Phong — Autumn Sunset Sanctuary with god rays, warm lantern glows & gentle wind shimmer.

uniform float u_time = 0.0;
uniform float u_pulse = 0.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),
	           mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		v += a * noise(p);
		p *= 2.02;
		a *= 0.5;
	}
	return v;
}

void fragment() {
	vec2 uv = UV;
	// Twilight autumn sky gradient: deep plum-brown -> warm crimson -> sunset amber
	vec3 top = vec3(0.10, 0.04, 0.06);
	vec3 mid = vec3(0.24, 0.08, 0.07);
	vec3 low = vec3(0.36, 0.14, 0.06);
	vec3 col = mix(top, mid, smoothstep(0.0, 0.58, uv.y));
	col = mix(col, low, smoothstep(0.45, 1.0, uv.y));

	// Soft drifting autumn mist / canopy clouds
	float n = fbm(vec2(uv.x * 3.5 + u_time * 0.04, uv.y * 2.5 - u_time * 0.02));
	col += vec3(0.38, 0.12, 0.04) * smoothstep(0.42, 0.85, n) * 0.28;

	// Diagonal golden-hour god rays from top-left
	float ray_d = (uv.x * 0.72 + uv.y * 0.45);
	float rays = pow(0.5 + 0.5 * sin(ray_d * 18.0 + u_time * 0.18 + n * 2.2), 4.0);
	float ray_mask = smoothstep(0.95, 0.0, uv.y) * smoothstep(1.0, 0.1, uv.x);
	col += vec3(1.0, 0.68, 0.26) * rays * ray_mask * (0.14 + u_pulse * 0.18);

	// Warm lantern halos flanking both outer sides of the screen
	float l1 = exp(-length((uv - vec2(0.07, 0.30 + sin(u_time * 0.9) * 0.012)) * vec2(1.7, 1.0)) * 5.2);
	float l2 = exp(-length((uv - vec2(0.93, 0.32 + cos(u_time * 0.85) * 0.012)) * vec2(1.7, 1.0)) * 5.2);
	float l3 = exp(-length((uv - vec2(0.08, 0.74)) * vec2(1.8, 1.0)) * 5.8);
	float l4 = exp(-length((uv - vec2(0.92, 0.72)) * vec2(1.8, 1.0)) * 5.8);
	col += vec3(1.0, 0.48, 0.14) * (l1 + l2 + l3 * 0.7 + l4 * 0.7) * (0.42 + u_pulse * 0.30);

	// Gentle dark center vignette keeps the Sudoku board effortlessly readable
	float vig = smoothstep(0.28, 0.92, length((uv - 0.5) * vec2(1.1, 1.0)));
	col *= mix(0.76, 1.05, vig * 0.65);

	// Reactive pulse flare
	float ring = exp(-abs(length((uv - vec2(0.38, 0.50)) * vec2(1.4, 1.0)) - (1.0 - u_pulse) * 0.85) * 14.0);
	col += vec3(1.0, 0.58, 0.20) * ring * u_pulse * 0.28;

	COLOR = vec4(col, 1.0);
}
