shader_type canvas_item;
render_mode unshaded;

// 光圈半径（世界像素）：大约到角色多远还保持原亮度
uniform float radius : hint_range(8.0, 600.0) = 110.0;
// 衰减形状：越大越收紧，1.0~1.5 比较柔和
uniform float falloff : hint_range(0.5, 4.0) = 1.3;
// 远处最暗的不透明度
uniform float darkness : hint_range(0.0, 1.0) = 0.62;
// 远处压成什么颜色（冷夜蓝）
uniform vec4 dark_color : source_color = vec4(0.02, 0.04, 0.08, 1.0);
// 抖动，打散低分辨率下的色带
uniform float dither : hint_range(0.0, 1.0) = 0.5;
// 必须和 ColorRect 的实际尺寸一致
uniform vec2 mask_size = vec2(1600.0, 1240.0);
uniform vec2 center = vec2(0.5, 0.5);

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void fragment() {
	vec2 p = (UV - center) * mask_size;
	float d = length(p) / max(radius, 0.001);

	// 中心完全透明，向外平滑趋近 darkness，没有硬边
	float a = darkness * (1.0 - exp(-pow(d, falloff)));

	float n = hash12(FRAGCOORD.xy) - 0.5;
	a = clamp(a + n * dither / 255.0, 0.0, 1.0);

	COLOR = vec4(dark_color.rgb, a);
}
