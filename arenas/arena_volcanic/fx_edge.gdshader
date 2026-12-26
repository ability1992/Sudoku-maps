shader_type canvas_item;
render_mode blend_add;
// Continuous one-way persistent border fire for completed Sudoku regions (row/col/box/jigsaw/victory).
// Runs STRICTLY along the outer border edge — zero fire inside the cells so digits stay razor-sharp.

uniform float u_time = 0.0;
uniform float u_seed = 0.0;
uniform float u_seg_len = 200.0;
uniform float u_thickness = 72.0;
uniform float u_edge_uv = 0.72;     // Where the exact border line sits inside the padded cross-section
uniform float u_is_vertical = 0.0;  // 0.0 = horizontal edge, 1.0 = vertical edge
uniform float u_out_sign = -1.0;    // -1.0 = outward is -Y (top) / -X (left), +1.0 = +Y (bottom) / +X (right)
uniform vec2 u_seg_start = vec2(0.0);
uniform vec2 u_seg_end = vec2(0.0);
uniform vec2 u_origin = vec2(0.0);
uniform float u_max_dist = 400.0;
uniform float u_wave_front = 0.0;   // Advances monotonically 0 -> 1.25 (NO return pass!)
uniform float u_fade = 1.0;         // Stays 1.0 while roaring, cools down near end of duration
uniform float u_intensity = 1.85;
uniform float u_cap_pad = 16.0;     // Extra corner overlap in pixels so corners blaze seamlessly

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
		p *= 2.06;
		a *= 0.5;
	}
	return v;
}

void fragment() {
	float along_uv = mix(UV.x, UV.y, u_is_vertical);
	float cross_uv = mix(UV.y, UV.x, u_is_vertical);

	float total_len = u_seg_len + u_cap_pad * 2.0;
	float along_px = along_uv * total_len - u_cap_pad;
	float along_t = clamp(along_px / max(1.0, u_seg_len), 0.0, 1.0);

	// Softly taper only inside the corner overlap pad (avoids clipped box ends & dark corner seams)
	float end_fade = smoothstep(-u_cap_pad, 2.0, along_px) * smoothstep(u_seg_len + u_cap_pad, u_seg_len - 2.0, along_px);

	// Exact border world position -> monotonic distance from ignition origin cell
	vec2 world_p = mix(u_seg_start, u_seg_end, along_t);
	float pixel_dist = length(world_p - u_origin) / max(1.0, u_max_dist);

	// PERSISTENT ONE-WAY IGNITION:
	// Once u_wave_front passes pixel_dist, ignite stays 1.0 until u_fade cools everything at the end!
	float ignite = smoothstep(pixel_dist - 0.04, pixel_dist + 0.09, u_wave_front);
	if (ignite <= 0.002) {
		discard;
	}
	// Extra white-hot surge right on the advancing fire front
	float front_surge = exp(-abs(u_wave_front - pixel_dist) * 14.0) * 0.95;

	// Signed distance from exact border line in pixels (+ = outward away from region, - = inward toward digits)
	float d_cross_px = (cross_uv - u_edge_uv) * u_thickness;
	float out_px = d_cross_px * u_out_sign;
	float max_out_px = max(12.0, (u_out_sign > 0.0 ? (1.0 - u_edge_uv) : u_edge_uv) * u_thickness);
	float out_norm = clamp(out_px / max_out_px, -1.0, 1.0);

	// Domain-warped turbulent fire scrolling OUTWARD from the border
	float t = u_time * 4.4 + u_seed * 13.7;
	vec2 fuv = vec2(along_px * 0.036, out_px * 0.045);
	float warp = fbm(fuv + vec2(u_seed, -t * 0.72));
	float n = fbm(fuv * 1.55 + vec2((warp - 0.5) * 1.5, -t * 1.85));

	// Tight glowing core hugging the exact border line (almost zero bleed inside cells!)
	float inner_mask = exp(-max(0.0, -out_px) * 0.24);
	float rim_core = exp(-abs(out_px) * 0.16) * (0.85 + n * 0.95);

	// Roaring flame tongues licking strictly OUTWARD away from the completed region
	float lick = (n * 1.48 - max(0.0, out_norm) * 1.28) * smoothstep(-0.08, 0.06, out_norm);
	float outer_fade = 1.0 - smoothstep(0.62, 1.0, out_norm);
	float flame_tongues = clamp(lick * 1.55, 0.0, 1.0) * outer_fade;

	float env = ignite * u_fade * end_fade * (1.0 + front_surge);
	float heat = clamp((rim_core * inner_mask + flame_tongues * 1.38) * env * u_intensity, 0.0, 2.5);

	// Blackbody fire ramp: deep crimson -> blazing orange -> bright yellow -> white-hot core
	vec3 c_red = vec3(0.90, 0.14, 0.02);
	vec3 c_org = vec3(1.00, 0.44, 0.04);
	vec3 c_yel = vec3(1.00, 0.88, 0.24);
	vec3 c_wht = vec3(1.00, 0.99, 0.88);
	vec3 col = mix(c_red, c_org, smoothstep(0.06, 0.38, heat));
	col = mix(col, c_yel, smoothstep(0.38, 0.78, heat));
	col = mix(col, c_wht, smoothstep(0.78, 1.45, heat));

	float alpha = clamp(heat * 1.25, 0.0, 1.0);
	COLOR = vec4(col * alpha * min(u_intensity, 1.85), alpha);
}
