shader_type canvas_item;
// Điện Thờ Cực Quang — Glacial Sanctum with flowing Northern Lights ribbons & arctic twilight.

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

void fragment() {
	vec2 uv = UV;
	// Arctic polar night gradient
	vec3 col = mix(vec3(0.02, 0.05, 0.11), vec3(0.04, 0.12, 0.22), smoothstep(0.0, 0.85, uv.y));
	col = mix(col, vec3(0.07, 0.18, 0.28), smoothstep(0.65, 1.0, uv.y));

	// Two undulating Northern Lights curtains
	for (int i = 0; i < 2; i++) {
		float fi = float(i);
		float wave_x = uv.x * (3.2 + fi * 1.4) + u_time * (0.14 + fi * 0.07);
		float curtain_y = 0.26 + fi * 0.16 + sin(wave_x) * 0.08 + sin(wave_x * 2.1 + 1.4) * 0.04;
		float d = uv.y - curtain_y;
		float band = exp(-abs(d) * (7.5 - fi * 1.5)) * smoothstep(-0.22, 0.06, d + 0.12);
		float shimmer = 0.65 + 0.35 * noise(vec2(uv.x * 14.0 + u_time * 0.35, fi * 5.0));
		vec3 a_col = mix(vec3(0.16, 0.92, 0.72), vec3(0.54, 0.38, 0.98), clamp(uv.x * 0.7 + fi * 0.4, 0.0, 1.0));
		col += a_col * band * shimmer * (0.48 + u_pulse * 0.38);
	}

	// Crisp soft circular polar starlight specks (jittered, zero squares!)
	vec2 star_grid = uv * vec2(72.0, 40.5);
	vec2 s_id = floor(star_grid);
	vec2 s_f = fract(star_grid) - 0.5;
	float st = hash(s_id);
	if (st > 0.965 && uv.y < 0.78) {
		vec2 jitter = (vec2(hash(s_id + 13.7), hash(s_id + 41.3)) - 0.5) * 0.62;
		float d_star = length(s_f - jitter);
		float star_core = smoothstep(0.14, 0.0, d_star);
		float star_halo = exp(-d_star * 18.0) * 0.35;
		float tw = 0.45 + 0.55 * sin(u_time * 2.1 + st * 90.0);
		col += vec3(0.84, 0.95, 1.0) * (star_core + star_halo) * tw * 0.55;
	}

	// Reactive glacial shimmer wave
	float ring = exp(-abs(length((uv - vec2(0.38, 0.50)) * vec2(1.4, 1.0)) - (1.0 - u_pulse) * 0.85) * 14.0);
	col += vec3(0.45, 0.95, 1.0) * ring * u_pulse * 0.30;

	COLOR = vec4(col, 1.0);
}
