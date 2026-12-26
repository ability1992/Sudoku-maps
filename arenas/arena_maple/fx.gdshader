shader_type canvas_item;
render_mode blend_add;
// Gentle warm golden afternoon sunlight ribbon gliding along the outer border
// of a completed region in Autumn Sanctuary (arena_maple).

uniform float u_time = 0.0;
uniform float u_seed = 0.0;
uniform float u_seg_len = 200.0;
uniform float u_thickness = 58.0;
uniform float u_edge_uv = 0.65;
uniform float u_is_vertical = 0.0;
uniform float u_out_sign = -1.0;
uniform vec2 u_seg_start = vec2(0.0);
uniform vec2 u_seg_end = vec2(0.0);
uniform vec2 u_origin = vec2(0.0);
uniform float u_max_dist = 400.0;
uniform float u_wave_front = 0.0;
uniform float u_fade = 1.0;
uniform float u_intensity = 1.0;
uniform float u_cap_pad = 14.0;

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
	float end_fade = smoothstep(-u_cap_pad, 4.0, along_px) * smoothstep(u_seg_len + u_cap_pad, u_seg_len - 4.0, along_px);

	vec2 world_p = mix(u_seg_start, u_seg_end, along_t);
	float pixel_dist = length(world_p - u_origin) / max(1.0, u_max_dist);

	// Soft one-way sunlight wash (stays peacefully glowing until u_fade cools it out)
	float ignite = smoothstep(pixel_dist - 0.10, pixel_dist + 0.14, u_wave_front);
	if (ignite <= 0.002) {
		discard;
	}
	float gleam = exp(-abs(u_wave_front - pixel_dist) * 9.0) * 0.62;

	float d_cross_px = (cross_uv - u_edge_uv) * u_thickness;
	float out_px = d_cross_px * u_out_sign;
	float max_out_px = max(12.0, (u_out_sign > 0.0 ? (1.0 - u_edge_uv) : u_edge_uv) * u_thickness);
	float out_norm = clamp(out_px / max_out_px, -1.0, 1.0);

	// Delicate dappled afternoon sunlight shimmer
	float shimmer = 0.80 + 0.20 * noise(vec2(along_px * 0.025 + u_time * 0.8, u_seed + out_px * 0.04));
	float inner_mask = exp(-max(0.0, -out_px) * 0.18);
	float rim_line = exp(-abs(out_px) * 0.26) * 0.92;
	float sun_aura = exp(-max(0.0, out_px) * 0.085) * (1.0 - smoothstep(0.65, 1.0, out_norm)) * 0.56 * shimmer;

	float light = (rim_line * inner_mask + sun_aura) * ignite * u_fade * end_fade * (1.0 + gleam) * u_intensity;

	// Warm honey-amber -> golden sunlight -> soft ivory highlight
	vec3 c_amber = vec3(0.92, 0.52, 0.10);
	vec3 c_gold = vec3(1.00, 0.80, 0.30);
	vec3 c_ivory = vec3(1.00, 0.96, 0.78);
	vec3 col = mix(c_amber, c_gold, smoothstep(0.05, 0.45, light));
	col = mix(col, c_ivory, smoothstep(0.45, 0.95, light));

	float alpha = clamp(light * 0.78, 0.0, 0.92);
	COLOR = vec4(col * alpha, alpha);
}
