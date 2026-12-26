shader_type canvas_item;
// Lò Rèn Dung Nham — Volcanic Forge with living molten FBM fissures & reactive heat surge.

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
		p *= 2.05;
		a *= 0.5;
	}
	return v;
}

void fragment() {
	vec2 uv = UV;
	vec2 p = uv * vec2(5.2, 3.4);
	// Swirling molten magma beneath cooled basalt crust
	float n1 = fbm(p + vec2(u_time * 0.06, -u_time * 0.10));
	float n2 = fbm(p * 1.4 - vec2(u_time * 0.08, u_time * 0.07) + n1 * 1.8);
	float ridge = 1.0 - abs(n2 * 2.0 - 1.0);
	float crack = pow(clamp(ridge, 0.0, 1.0), 5.0);

	// Darker basalt base so digits pop razor sharp
	vec3 basalt = vec3(0.065, 0.048, 0.052);
	vec3 magma_deep = vec3(0.72, 0.14, 0.04);
	vec3 magma_hot = vec3(1.0, 0.62, 0.14);

	float edge_heat = smoothstep(0.18, 0.72, abs(uv.x - 0.5) * 1.8 + (uv.y * 0.35));
	float breathe = 0.78 + 0.22 * sin(u_time * 1.3 + n1 * 4.0);
	vec3 lava = mix(magma_deep, magma_hot, smoothstep(0.35, 0.92, crack));
	vec3 col = basalt + lava * crack * (0.55 + 0.65 * edge_heat) * (breathe + u_pulse * 0.85);

	// Warm volcanic bottom glow
	float bottom_glow = pow(smoothstep(0.25, 1.0, uv.y), 2.2);
	col += vec3(0.45, 0.11, 0.02) * bottom_glow * (0.45 + u_pulse * 0.45);

	// Reactive forge shockwave
	float ring = exp(-abs(length((uv - vec2(0.38, 0.50)) * vec2(1.4, 1.0)) - (1.0 - u_pulse) * 0.9) * 12.0);
	col += vec3(1.0, 0.52, 0.12) * ring * u_pulse * 0.38;

	COLOR = vec4(col, 1.0);
}
