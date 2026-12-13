shader_type canvas_item;
render_mode unshaded;

// 读取已经画好的屏幕画面（需要场景里有一个 BackBufferCopy 节点）
uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_nearest;

// ---------- 整体 ----------
// 总强度：0 = 原画面，1 = 完全生效
uniform float strength : hint_range(0.0, 1.0) = 0.85;

// 整体染色：接近白色，只做很小偏色，不负责压暗
uniform vec4 tint : source_color = vec4(1.00, 1.01, 1.04, 1.0);

// 饱和度：低于 0.8 角色肤色会变灰
uniform float saturation : hint_range(0.0, 2.0) = 0.86;

// 对比度
uniform float contrast : hint_range(0.5, 2.0) = 1.02;

// ---------- 冷蓝雾气 ----------
// 主要给暗部加蓝，这是这张目标图的关键
uniform vec4 haze_color : source_color = vec4(0.05, 0.07, 0.11, 1.0);
uniform float haze_strength : hint_range(0.0, 2.0) = 0.60;
// 雾气作用到多亮：0.45 表示亮度超过 45% 的地方基本不加雾
uniform float haze_height : hint_range(0.1, 1.0) = 0.45;

// ---------- 暗角 ----------
uniform float vignette : hint_range(0.0, 1.0) = 0.20;
uniform float vignette_radius : hint_range(0.2, 1.5) = 0.65;

float luma(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

void fragment() {
	vec3 base = texture(screen_tex, SCREEN_UV).rgb;
	vec3 c = base;

	// 1) 冷蓝雾气：越暗加得越多，亮部几乎不动
	float l = luma(c);
	float haze = 1.0 - smoothstep(0.0, haze_height, l);
	c += haze_color.rgb * haze_strength * haze;

	// 2) 极轻的整体染色
	c *= tint.rgb;

	// 3) 轻微降饱和，保留角色肤色和石头高光
	float l2 = luma(c);
	c = mix(vec3(l2), c, saturation);

	// 4) 对比
	c = (c - 0.5) * contrast + 0.5;

	// 5) 暗角（宽高比从屏幕像素尺寸自动推算）
	float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	vec2 p = (SCREEN_UV - 0.5) * vec2(aspect, 1.0);
	float d = length(p) / vignette_radius;
	c *= 1.0 - smoothstep(0.5, 1.3, d) * vignette;

	// 6) 按强度回混原画面
	c = mix(base, c, strength);

	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
