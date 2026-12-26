shader_type canvas_item;
render_mode blend_add;
// Legendary Obsidian Kintsugi shader: seamless world-space Voronoi cracks filled
// with glowing molten liquid gold + diagonal 24K metallic sheen sweep!

uniform float u_time = 0.0;
uniform float u_seed = 0.0;
uniform vec2 u_host_pos = vec2(0.0);
uniform vec2 u_host_size = vec2(200.0, 200.0);
uniform vec2 u_region_min = vec2(0.0);
uniform vec2 u_region_max = vec2(200.0, 200.0);
uniform vec2 u_origin = vec2(100.0, 100.0);
uniform float u_max_dist = 300.0;
uniform float u_pour_front = 0.0;   // 0 -> 1.35: molten gold pouring outward along cracks
uniform float u_sheen = -0.3;       // -0.3 -> 1.3: diagonal 24K metallic sheen sweep
uniform float u_fade = 1.0;         // 1 -> 0 smooth golden fade-out

vec2 hash2(vec2 p) {
	p = vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)));
	return fract(sin(p) * 43758.5453123);
}

// Smooth Voronoi edge distance (0 = right on crack seam!)
float voronoi_edge(vec2 x, float seed_off) {
	vec2 n = floor(x);
	vec2 f = fract(x);
	float md1 = 8.0;
	float md2 = 8.0;
	vec2 mg = vec2(0.0);
	vec2 mr = vec2(0.0);
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 g = vec2(float(i), float(j));
			vec2 o = hash2(n + g + seed_off);
			vec2 r = g + (0.15 + 0.70 * o) - f;
			float d = dot(r, r);
			if (d < md1) {
				md2 = md1;
				md1 = d;
				mr = r;
				mg = g;
			} else if (d < md2) {
				md2 = d;
			}
		}
	}
	return abs(sqrt(md2) - sqrt(md1));
}

void fragment() {
	vec2 world_p = u_host_pos + UV * u_host_size;

	// Signed distance to region rectangle
	vec2 reg_center = (u_region_min + u_region_max) * 0.5;
	vec2 reg_half = (u_region_max - u_region_min) * 0.5;
	vec2 q = abs(world_p - reg_center) - reg_half;
	float sd_px = length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0);

	float inside_mask = 1.0 - smoothstep(-1.0, 2.0, sd_px);
	float rim_line = exp(-abs(sd_px) * 0.22);
	float outer_bloom = exp(-max(0.0, sd_px) * 0.09);

	// Continuous outward pour wave from u_origin (zero cell seams!)
	float raw_dist = length(world_p - u_origin) / max(1.0, u_max_dist);
	float pour = smoothstep(raw_dist - 0.06, raw_dist + 0.09, u_pour_front);
	float pour_bead = exp(-abs(u_pour_front - raw_dist) * 16.0);

	// Seamless world-space Voronoi gold veins across the entire completed region!
	float v_edge = voronoi_edge(world_p * 0.017, u_seed * 0.13);
	float vein_core = smoothstep(0.085, 0.012, v_edge);
	float vein_glow = exp(-v_edge * 16.0) * 0.55;

	// Diagonal 24K metallic sheen sweeping across the repaired region
	vec2 reg_uv = (world_p - u_region_min) / max(vec2(1.0), u_region_max - u_region_min);
	float diag_coord = reg_uv.x * 0.72 + reg_uv.y * 0.28;
	float sheen_band = exp(-pow((diag_coord - u_sheen) * 5.8, 2.0));

	// Warm gold color ramp: deep burnished amber -> liquid 24K gold -> white-hot ivory glint
	vec3 c_bronze = vec3(0.76, 0.42, 0.06);
	vec3 c_gold = vec3(1.00, 0.76, 0.18);
	vec3 c_bright = vec3(1.00, 0.92, 0.56);
	vec3 c_white = vec3(1.00, 0.99, 0.88);

	float vein_heat = (vein_core * 1.15 + vein_glow * 0.65) * inside_mask * pour;
	float rim_heat = (rim_line * 0.98 + outer_bloom * 0.34) * pour;
	float sheen_boost = sheen_band * (0.28 * inside_mask + 1.15 * vein_core * inside_mask + 1.25 * rim_line);

	vec3 col = c_bronze * outer_bloom * 0.35 * pour;
	col += mix(c_gold, c_white, clamp(pour_bead * 0.75 + sheen_band * 0.65, 0.0, 1.0)) * (vein_heat + rim_heat);
	col += mix(c_bright, c_white, 0.55) * sheen_boost;
	col += c_white * pour_bead * (0.42 * vein_core * inside_mask + 0.72 * rim_line);

	col *= u_fade;
	float alpha = clamp(max(max(col.r, col.g), col.b), 0.0, 1.0);
	COLOR = vec4(col, alpha);
}
