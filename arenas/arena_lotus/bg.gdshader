shader_type canvas_item;
// Đầm Sen Thủy Mặc — Serene Jade Pond with animated water caustics & gentle expanding ripples.

uniform float u_time = 0.0;
uniform float u_pulse = 0.0;

float caustic(vec2 uv, float t) {
	vec2 p = uv * 6.5;
	float c = 0.0;
	for (int i = 0; i < 3; i++) {
		float fi = float(i) + 1.0;
		p += vec2(sin(p.y * 1.1 + t * 0.45 * fi), cos(p.x * 1.1 - t * 0.38 * fi)) * 0.35;
		c += 1.0 / max(0.25, abs(sin(p.x) + cos(p.y)));
	}
	return clamp((c - 2.0) * 0.09, 0.0, 1.0);
}

void fragment() {
	vec2 uv = UV;
	// Deep tranquil celadon jade water gradient
	vec3 col = mix(vec3(0.035, 0.11, 0.12), vec3(0.06, 0.19, 0.18), smoothstep(0.0, 0.8, uv.y));
	float caust = caustic(uv, u_time);
	col += vec3(0.28, 0.82, 0.72) * caust * (0.28 + u_pulse * 0.32);

	// Concentric tranquil water ripples flanking the board
	float r1 = length((uv - vec2(0.11, 0.25)) * vec2(1.6, 1.0));
	float r2 = length((uv - vec2(0.90, 0.76)) * vec2(1.6, 1.0));
	float w1 = sin(r1 * 28.0 - u_time * 1.6) * exp(-r1 * 4.2);
	float w2 = sin(r2 * 26.0 - u_time * 1.4) * exp(-r2 * 4.0);
	col += vec3(0.55, 0.96, 0.88) * max(0.0, w1 + w2) * 0.18;

	// Soft lotus-pink ambient reflection in bottom corner
	float lot = exp(-length((uv - vec2(0.88, 0.22)) * vec2(1.5, 1.0)) * 4.5);
	col += vec3(0.95, 0.56, 0.72) * lot * 0.12;

	// Reactive water ripple wave
	float ring = exp(-abs(length((uv - vec2(0.38, 0.50)) * vec2(1.4, 1.0)) - (1.0 - u_pulse) * 0.9) * 14.0);
	col += vec3(0.45, 0.96, 0.84) * ring * u_pulse * 0.32;

	COLOR = vec4(col, 1.0);
}
