shader_type canvas_item;
render_mode blend_add;
// Luminous jade water ripple wave gliding one-way along the outer border
// of a completed region in Jade Lotus Pond (arena_lotus).

uniform float u_time = 0.0;
uniform float u_seed = 0.0;
uniform float u_seg_len = 200.0;
uniform float u_thickness = 64.0;
uniform float u_edge_uv = 0.70;
uniform float u_is_vertical = 0.0;
uniform float u_out_sign = -1.0;
uniform vec2 u_seg_start = vec2(0.0);
uniform vec2 u_seg_end = vec2(0.0);
uniform vec2 u_origin = vec2(0.0);
uniform float u_max_dist = 400.0;
uniform float u_wave_front = 0.0;
uniform float u_fade = 1.0;
uniform float u_intensity = 1.0;
uniform float u_cap_pad = 16.0;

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
	float along_uv = mix(UV.x, UV.y, u_is_vertical);
	float cross_uv = mix(UV.y, UV.x, u_is_vertical);

	float total_len = u_seg_len + u_cap_pad * 2.0;
	float along_px = along_uv * total_len - u_cap_pad;
	float along_t = clamp(along_px / max(1.0, u_seg_len), 0.0, 1.0);
	float end_fade = smoothstep(-u_cap_pad, 3.0, along_px) * smoothstep(u_seg_len + u_cap_pad, u_seg_len - 3.0, along_px);

	vec2 world_p = mix(u_seg_start, u_seg_end, along_t);
	float pixel_dist = length(world_p - u_origin) / max(1.0, u_max_dist);

	// Smooth one-way ripple ignition (stays serenely shimmering until u_fade dissolves it)
	float ignite = smoothstep(pixel_dist - 0.06, pixel_dist + 0.12, u_wave_front);
	if (ignite <= 0.002) {
		discard;
	}
	// Delicate pearl-pink lotus crest leading the ripple wave
	float crest = exp(-abs(u_wave_front - pixel_dist) * 12.0);

	float d_cross_px = (cross_uv - u_edge_uv) * u_thickness;
	float out_px = d_cross_px * u_out_sign;
	float max_out_px = max(12.0, (u_out_sign > 0.0 ? (1.0 - u_edge_uv) : u_edge_uv) * u_thickness);
	float out_norm = clamp(out_px / max_out_px, -1.0, 1.0);

	// Traveling parallel water ripple rings radiating outward from the border
	float n = noise(vec2(along_px * 0.032 + u_time * 0.9, u_seed + out_px * 0.05));
	float ripple_phase = out_px * 0.28 - u_time * 7.5 + n * 2.2;
	float ripple_rings = pow(0.5 + 0.5 * sin(ripple_phase), 2.4);

	float inner_mask = exp(-max(0.0, -out_px) * 0.22);
	float rim_line = exp(-abs(out_px) * 0.24) * (0.85 + 0.25 * n);
	float outer_ripples = ripple_rings * smoothstep(-0.04, 0.12, out_norm) * (1.0 - smoothstep(0.45, 1.0, out_norm)) * 0.78;

	float light = (rim_line * inner_mask + outer_ripples) * ignite * u_fade * end_fade * (1.0 + crest * 0.75) * u_intensity;

	// Jade-teal water -> luminous aqua -> whisper of lotus pink at the leading crest
	vec3 c_jade = vec3(0.10, 0.72, 0.68);
	vec3 c_aqua = vec3(0.38, 0.94, 0.88);
	vec3 c_pearl = vec3(0.86, 1.00, 0.97);
	vec3 c_lotus = vec3(0.98, 0.68, 0.85);
	vec3 col = mix(c_jade, c_aqua, smoothstep(0.06, 0.45, light));
	col = mix(col, c_pearl, smoothstep(0.45, 0.95, light));
	col = mix(col, c_lotus, clamp(crest * 0.52, 0.0, 0.55));

	float alpha = clamp(light * 0.84, 0.0, 0.95);
	COLOR = vec4(col * alpha, alpha);
}
