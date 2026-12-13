shader_type canvas_item;
render_mode blend_mix, unshaded;
// 像素风落点涟漪：整圈椭圆环从落点向四周扩散

uniform vec2 quad_size = vec2(64.0, 24.0);   // 必须 = Sprite2D.scale
uniform float max_radius = 26.0;             // 横向最大半径（像素）
uniform float squash = 0.34;                 // 纵向压扁（透视）
uniform int   ring_count = 3;
uniform float period = 1.4;                  // 一圈从生到灭的秒数
uniform float thickness = 1.0;               // 环线宽（像素）
uniform vec4  ring_color : source_color = vec4(0.70, 0.80, 0.86, 1.0);
uniform float ring_alpha : hint_range(0.0, 1.0) = 0.5;
uniform float core_size = 0.0;               // 落点白核半径，0 = 关闭
uniform float core_alpha : hint_range(0.0, 1.0) = 0.0;
uniform float seed = 0.0;

void fragment() {
	vec2 px = floor(UV * quad_size) + 0.5;          // 整像素
	vec2 c  = quad_size * 0.5;                      // 圆心 = 矩形中心
	vec2 d  = (px - c) / vec2(1.0, squash);
	float r = length(d);

	float a = 0.0;
	for (int i = 0; i < 4; i++) {
		if (i >= ring_count) { break; }
		float ph = fract(TIME / period + float(i) / float(ring_count) + seed);
		float radius = ph * max_radius;
		float ring = 1.0 - step(max(thickness, 1.0) * 0.5, abs(r - radius));
		a += ring * (1.0 - ph) * (1.0 - ph);        // 越往外越淡
	}
	a += (1.0 - step(core_size, r)) * core_alpha;    // 可选的落点白核
	COLOR = vec4(ring_color.rgb, clamp(a, 0.0, 1.0) * ring_alpha);
}
