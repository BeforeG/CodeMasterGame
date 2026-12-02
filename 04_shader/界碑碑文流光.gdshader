shader_type canvas_item;
render_mode unshaded, blend_add;

// 界碑.png 里碑文是 alpha=0 的镂空；外圈也是透明的，
// 所以用 5x5 邻域判断「这个透明像素在碑体内部（碑文）还是碑外」。

uniform vec4 color_low : source_color = vec4(0.70, 0.15, 0.03, 1.0);
uniform vec4 color_mid : source_color = vec4(1.00, 0.22, 0.03, 1.0);
uniform vec4 color_high : source_color = vec4(1.00, 0.32, 0.05, 1.0);

uniform float intensity : hint_range(0.0, 3.0) = 1.2;
uniform float breath_alpha : hint_range(0.0, 1.0) = 1.0;

uniform vec2 flow_scale = vec2(2.6, 5.0);
uniform float flow_speed : hint_range(-3.0, 3.0) = -0.30;
uniform float warp_strength : hint_range(0.0, 1.5) = 0.55;
uniform float noise_speed : hint_range(0.0, 2.0) = 0.18;

uniform float pulse_speed : hint_range(0.0, 2.0) = 0.28;
uniform float pulse_width : hint_range(0.02, 0.6) = 0.14;
uniform float pulse_strength : hint_range(0.0, 2.0) = 0.15;

// 呼吸：和 界碑辉光 用同一个 speed
uniform float breath_speed : hint_range(0.05, 3.0) = 0.35;
uniform float breath_amount : hint_range(0.0, 1.0) = 0.25;

uniform float bleed_radius : hint_range(0.0, 6.0) = 1.8;
uniform float bleed_strength : hint_range(0.0, 2.0) = 0.8;
uniform float bleed_gate : hint_range(0.0, 1.0) = 0.62;

uniform float inside_spacing : hint_range(1.0, 8.0) = 4.0;
uniform vec2 inside_range = vec2(0.50, 0.74);

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float amp = 0.5;
	for (int i = 0; i < 3; i++) {
		v += value_noise(p) * amp;
		p = p * 2.03 + vec2(17.3, 9.1);
		amp *= 0.5;
	}
	return v / 0.875;
}

void fragment() {
	vec2 uv = UV;
	vec2 texel = TEXTURE_PIXEL_SIZE;

	float glyph = 1.0 - texture(TEXTURE, uv).a;

	float around = 0.0;
	for (int i = -2; i <= 2; i++) {
		for (int j = -2; j <= 2; j++) {
			around += texture(TEXTURE, uv + vec2(float(i), float(j)) * texel * inside_spacing).a;
		}
	}
	around /= 25.0;
	float inside = smoothstep(inside_range.x, inside_range.y, around);
	inside = inside * inside;
	float inside_deep = smoothstep(bleed_gate, bleed_gate + 0.22, around);

	float hole = glyph * inside;

	vec2 br = texel * max(bleed_radius, 0.75);
	float blur = glyph;
	blur += 1.0 - texture(TEXTURE, uv + vec2(br.x, 0.0)).a;
	blur += 1.0 - texture(TEXTURE, uv - vec2(br.x, 0.0)).a;
	blur += 1.0 - texture(TEXTURE, uv + vec2(0.0, br.y)).a;
	blur += 1.0 - texture(TEXTURE, uv - vec2(0.0, br.y)).a;
	blur += 1.0 - texture(TEXTURE, uv + br).a;
	blur += 1.0 - texture(TEXTURE, uv - br).a;
	blur += 1.0 - texture(TEXTURE, uv + vec2(br.x, -br.y)).a;
	blur += 1.0 - texture(TEXTURE, uv + vec2(-br.x, br.y)).a;
	blur /= 9.0;

	vec2 p = uv * flow_scale;
	float warp = fbm(p * vec2(1.0, 0.8) + vec2(0.0, TIME * noise_speed)) - 0.5;
	float t = p.y + TIME * flow_speed + warp * warp_strength * 4.0;

	float band = 0.5 + 0.5 * sin(t * 6.2831853);
	band = smoothstep(0.1, 0.9, band);
	float blob = fbm(uv * vec2(1.4, 2.2) - vec2(0.0, TIME * noise_speed * 0.6));
	band = clamp(band * 0.80 + blob * 0.35, 0.0, 1.0);

	vec3 energy = mix(color_low.rgb, color_mid.rgb, smoothstep(0.0, 0.5, band));
	energy = mix(energy, color_high.rgb, smoothstep(0.55, 1.0, band));

	float py = fract(uv.y - TIME * pulse_speed);
	float pd = min(py, 1.0 - py);
	float pulse = exp(-(pd * pd) / max(pulse_width * pulse_width, 0.0001));

	float bright = mix(0.90, 1.0, band) + pulse * pulse_strength;
	float bleed = max(blur - glyph, 0.0) * inside_deep * bleed_strength;

	float breath = 1.0 + breath_amount * sin(TIME * TAU * breath_speed);
	bright *= breath;

	float vis = clamp(hole * bright + bleed, 0.0, 1.0) * breath_alpha;

	COLOR = vec4(energy * intensity, vis);
}