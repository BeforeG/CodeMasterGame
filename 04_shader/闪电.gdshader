shader_type canvas_item;
render_mode blend_add;

// 闪电颜色：冷白偏蓝
uniform vec4 flash_color : source_color = vec4(0.60, 0.72, 0.95, 1.0);
// 上亮下暗的强度：0 = 全屏均匀（完全没有横带）
uniform float vertical_falloff : hint_range(0.0, 1.0) = 0.55;
// 右侧略暗，制造方向感
uniform float horizontal_falloff : hint_range(0.0, 0.5) = 0.18;
// 抖动强度：专门用来消除渐变色带
uniform float dither_strength : hint_range(0.0, 3.0) = 1.0;

// 4x4 Bayer 有序抖动
float bayer2(vec2 a) {
	a = floor(a);
	return fract(a.x / 2.0 + a.y * a.y * 0.75);
}

float bayer4(vec2 a) {
	return bayer2(0.5 * a) * 0.25 + bayer2(a);
}

void fragment() {
	// 由脚本 tween 的 ColorRect.color.a
	float pulse = COLOR.a;

	float v = clamp(1.0 - UV.y * vertical_falloff, 0.0, 1.0);
	float h = mix(1.0, 1.0 - horizontal_falloff, UV.x);
	float light = pulse * v * h;

	vec3 col = flash_color.rgb * light;

	// 关键：发光量在量化前加 ±0.5/255 的抖动，横带会被打散成细噪点
	col += (bayer4(FRAGCOORD.xy) - 0.5) * dither_strength / 255.0;

	COLOR = vec4(max(col, 0.0), 1.0);
}