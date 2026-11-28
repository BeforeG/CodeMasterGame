shader_type canvas_item;

uniform vec2 center = vec2(0.5, 0.5);
// 光晕影响半径（屏幕高度比例）。1.0 左右时过渡会超出屏幕，看不到"圆"
uniform float radius : hint_range(0.05, 2.5) = 0.95;
// 衰减指数：越大越聚拢，1.6 左右过渡非常长
uniform float falloff : hint_range(0.2, 6.0) = 1.6;
// 最暗处压暗程度，别超过 0.6，否则又会像探照灯
uniform float darkness : hint_range(0.0, 1.0) = 0.50;
uniform vec4 dark_color : source_color = vec4(0.015, 0.028, 0.06, 1.0);
uniform float screen_aspect = 1.7777;
// 抖动：低分辨率下打散渐变色带
uniform float dither : hint_range(0.0, 1.0) = 0.35;
uniform float fade : hint_range(0.0, 1.0) = 0.0;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void fragment() {
	vec2 p = (UV - center) * vec2(screen_aspect, 1.0);
	float d = length(p) / max(radius, 0.0001);

	// 高斯衰减：中心 1，向外无限平滑趋近 0，永远没有"边界"
	float light = exp(-d * d * falloff);

	float a = darkness * (1.0 - light);

	// 抖动打破 8bit 色带
	float n = hash12(FRAGCOORD.xy) - 0.5;
	a += n * dither * 0.02;

	COLOR = vec4(dark_color.rgb, clamp(a, 0.0, 1.0) * fade);
}