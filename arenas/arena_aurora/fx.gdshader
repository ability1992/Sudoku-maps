shader_type canvas_item;
render_mode blend_add;
// Continuous movie-style Freeze -> Crack -> Shatter into Radiant Aurora shader.
// Uses world-space pixel coordinates so frost creeps SEAMLESSLY across cell boundaries
// with glowing leading frost edge, branching cracks, and luminous aurora bloom!

uniform float u_time = 0.0;
uniform float u_seed = 0.0;
uniform vec2 u_host_pos = vec2(0.0);
uniform vec2 u_host_size = vec2(200.0, 200.0);
uniform vec2 u_region_min = vec2(0.0);
uniform vec2 u_region_max = vec2(200.0, 200.0);
uniform vec2 u_origin = vec2(100.0, 100.0);
uniform float u_max_dist = 300.0;
uniform float u_freeze_front = 0.0; // Monotonic 0 -> 1.35 continuous wave front
uniform float u_crack = 0.0;        // 0 -> 1 branching crack network across whole region
uniform float u_shatter = 0.0;      // 0 -> 1 ice shatters into glowing aurora overflow bloom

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
		p *= 2.08;
		a *= 0.5;
	}
	return v;
}

void fragment() {
	vec2 world_p = u_host_pos + UV * u_host_size;

	// Signed distance to the true region rectangle (negative inside, positive in outer bloom pad)
	vec2 reg_center = (u_region_min + u_region_max) * 0.5;
	vec2 reg_half = (u_region_max - u_region_min) * 0.5;
	vec2 q = abs(world_p - reg_center) - reg_half;
	float sd_px = length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0);

	// Masks: crisp region interior + soft radiant outer glow halo!
	float inside_mask = 1.0 - smoothstep(-1.0, 2.5, sd_px);
	float outer_bloom = exp(-max(0.0, sd_px) * 0.085);
	float rim_glow = exp(-abs(sd_px) * 0.16);

	// Continuous organic frost front creeping outward from u_origin (zero cell seams!)
	vec2 wp_n = world_p * 0.016 + vec2(u_seed * 0.37, u_seed * 0.21);
	float frost_n = fbm(wp_n);
	float frost_detail = fbm(wp_n * 2.4 + vec2(4.1, -2.7));
	float raw_dist = length(world_p - u_origin) / max(1.0, u_max_dist);
	float organic_dist = raw_dist - (frost_n - 0.5) * 0.16;

	// Phase 1: Seamless glowing glacier freeze
	float frozen_mask = smoothstep(organic_dist - 0.02, organic_dist + 0.06, u_freeze_front);
	float ice_alive = frozen_mask * (1.0 - smoothstep(0.0, 0.26, u_shatter));
	// Bright luminous icy crest right on the creeping freeze front!
	float freeze_crest = exp(-abs(u_freeze_front - organic_dist) * 18.0) * (1.0 - smoothstep(0.0, 0.18, u_shatter));

	float frost_veins = smoothstep(0.56, 0.78, abs(frost_detail - 0.5) * 2.6);
	vec3 c_ice_deep = vec3(0.08, 0.52, 0.78);
	vec3 c_ice_bright = vec3(0.62, 0.94, 1.00);
	vec3 c_white_hot = vec3(0.95, 1.00, 1.00);

	vec3 ice_col = mix(c_ice_deep, c_ice_bright, frost_veins * 0.65 + rim_glow * 0.55) * ice_alive * (0.34 * inside_mask + 0.52 * rim_glow + 0.24 * outer_bloom);
	ice_col += c_white_hot * freeze_crest * (0.85 * inside_mask + 0.65 * rim_glow + 0.35 * outer_bloom);

	// Phase 2: Continuous glowing lightning-like fracture cracks across the whole region!
	float cn1 = abs(fbm(world_p * 0.032 + vec2(u_seed, -u_seed * 0.5)) - 0.5);
	float cn2 = abs(fbm(world_p * 0.044 + vec2(-u_seed * 0.8, u_seed)) - 0.5);
	float crack_line = smoothstep(0.045, 0.006, min(cn1, cn2));
	float crack_env = u_crack * (1.0 - smoothstep(0.08, 0.38, u_shatter));
	vec3 crack_col = mix(vec3(0.55, 0.95, 1.0), c_white_hot, crack_line) * crack_line * crack_env * (1.55 * inside_mask + 0.95 * rim_glow);

	// Phase 3: Radiant glowing Aurora burst overflowing past the region borders!
	float a_w1 = 0.5 + 0.5 * sin(world_p.x * 0.018 + world_p.y * 0.010 - u_time * 4.2 + u_seed);
	float a_w2 = 0.5 + 0.5 * sin(world_p.x * 0.013 - world_p.y * 0.016 + u_time * 3.4 - u_seed * 0.7);
	vec3 c_teal = vec3(0.14, 0.96, 0.80);
	vec3 c_cyan = vec3(0.32, 0.80, 1.00);
	vec3 c_lav = vec3(0.76, 0.54, 1.00);
	vec3 aurora_c = mix(c_teal, c_cyan, a_w1);
	aurora_c = mix(aurora_c, c_lav, a_w2 * 0.78);
	float shatter_flash = exp(-u_shatter * 9.0) * step(0.001, u_shatter);
	float aurora_env = smoothstep(0.0, 0.16, u_shatter) * (1.0 - smoothstep(0.32, 1.0, u_shatter));
	float aurora_shape = (0.48 * inside_mask + 0.95 * rim_glow + 0.72 * outer_bloom) * (0.72 + 0.38 * frost_n);
	vec3 aurora_col = aurora_c * aurora_env * aurora_shape * 1.15 + c_white_hot * shatter_flash * (0.55 * inside_mask + 0.85 * rim_glow + 0.45 * outer_bloom);

	vec3 final_col = ice_col + crack_col + aurora_col;
	float final_a = clamp(max(max(final_col.r, final_col.g), final_col.b), 0.0, 1.0);
	COLOR = vec4(final_col, final_a);
}
