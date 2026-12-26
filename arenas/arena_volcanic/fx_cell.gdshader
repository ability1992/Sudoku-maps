shader_type canvas_item;
render_mode blend_add;
// Realistic turbulent FBM ring-fire wrapping around a Sudoku cell & licking upward!
// Stays hollow in the center so the Sudoku digit remains razor-sharp and readable.

uniform float u_time = 0.0;
uniform float u_progress = 0.0; // 0 -> 1 lifecycle (bursts fast, licks, cools out)
uniform float u_seed = 0.0;
uniform float u_intensity = 1.0;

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
	vec2 uv = UV;
	// Map cell box inside padded rect (extra room on top for flames licking upward!)
	// Left/Right padding = 0.16, Bottom = 0.10, Top = 0.34
	vec2 c_min = vec2(0.16, 0.34);
	vec2 c_max = vec2(0.84, 0.90);
	vec2 c_center = (c_min + c_max) * 0.5;
	vec2 c_half = (c_max - c_min) * 0.5;

	// Signed distance to cell rectangle border (0 = right on the border!)
	vec2 q = abs(uv - c_center) - c_half;
	float sd_box = length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0);

	// Domain-warped upward-scrolling turbulent fire noise
	float t = u_time * 3.8 + u_seed * 17.3;
	vec2 fuv = vec2(uv.x * 5.2, uv.y * 3.8);
	float warp = fbm(fuv + vec2(u_seed, t * 0.85));
	float n = fbm(fuv * 1.45 + vec2((warp - 0.5) * 1.6, t * 1.55));

	// Fast ignition (0..0.15), fierce sustain (0.15..0.55), natural cool-out (0.55..1.0)
	float life_env = smoothstep(0.0, 0.14, u_progress) * (1.0 - smoothstep(0.45, 1.0, u_progress));
	life_env *= u_intensity;

	// 1. Blazing border fire hugging all 4 sides of the cell
	float rim_band = exp(-abs(sd_box) * 20.0);
	float outer_flick = smoothstep(0.02, 0.16, sd_box) * (1.0 - smoothstep(0.16, 0.32, sd_box));
	float border_fire = rim_band * (0.70 + n * 1.05) + outer_flick * max(0.0, n - 0.38) * 1.2;

	// 2. Real flames licking UPWARD above the top border & curling from the left/right edges!
	float above = smoothstep(c_min.y + 0.06, 0.0, uv.y);
	float x_span = smoothstep(c_min.x - 0.12, c_min.x + 0.08, uv.x) * smoothstep(c_max.x + 0.12, c_max.x - 0.08, uv.x);
	float lick = (n * 1.35 - (c_min.y - uv.y) * 2.15) * x_span * above;
	float flame_top = clamp(lick * 1.45, 0.0, 1.0) * smoothstep(0.0, 0.12, uv.y);

	// Keep the inner center of the cell softly transparent so the Sudoku digit stays crisp!
	float inner_mask = 1.0 - smoothstep(-0.04, -0.14, sd_box);
	float heat = clamp((border_fire * inner_mask + flame_top * 1.35) * life_env, 0.0, 2.4);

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
