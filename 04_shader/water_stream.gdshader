shader_type canvas_item;
// v2 2026-12-01
//   修复 1：包围盒留白不再写像素（旧版整块复制背景，遇到场景压暗会露出矩形）
//   修复 2：unshaded，水流不再被 2D 灯光照第二遍（复制来的背景本身已经含光照，
//           玩家的 PlayerLight / 洞口光晕照到整块包围盒时会亮出一个方框）
render_mode blend_mix, unshaded;

// ============================================================
// 垂直水流柱 / water_stream.gdshader   （像素风 · 单束水流）
// ------------------------------------------------------------
// 用法：挂在 1x1 白色贴图的 Sprite2D 上
//   Sprite2D.centered = false，position = 顶部中点
//   Sprite2D.scale    = (W, H)   包围盒像素尺寸
//   材质 quad_size    = (W, H)   必须与 scale 一致
// 原理：包围盒内先取屏幕背景（可被水平挤压/抖动），只有水柱
//       范围内的像素做「折射 + 水色叠加」，范围外与背景完全
//       一致，所以包围盒留多宽都不会露边。
// 注意：轮廓按 1 像素台阶量化（像素画不能有亚像素软边）。
// ============================================================

// ===== 尺寸（像素）=====
uniform vec2 quad_size = vec2(16.0, 96.0);
uniform float column_width = 5.5;      // 主水束宽度
uniform float taper = 1.4;             // 底部宽 / 顶部宽

// ===== 流动 =====
uniform float flow_speed = 90.0;       // 向下流速（像素/秒）
uniform float bend_amount = 1.6;       // 整条水柱左右摆动幅度（像素）
uniform float bend_speed = 0.5;
uniform float wobble : hint_range(0.0, 1.0) = 0.14;    // 粗细起伏

// ===== 双股水束 =====
uniform float strand_gap = 1.8;        // 副股离主股的距离（像素）
uniform float strand_life = 0.5;       // 副股存在感（0 = 关闭副股）

// ===== 折射 =====
uniform float refract_amount = 2.2;    // 背景最大横向位移（像素）
uniform float refract_lens : hint_range(0.0, 1.0) = 0.55;
uniform float brighten : hint_range(0.0, 0.4) = 0.04;

// ===== 外观 =====
uniform vec4 water_color : source_color = vec4(0.46, 0.68, 0.84, 1.0);
uniform vec4 foam_color : source_color = vec4(0.88, 0.95, 1.00, 1.0);
uniform float foam_mix : hint_range(0.0, 1.0) = 0.55;     // 水丝发白程度
uniform float alpha_body : hint_range(0.0, 1.0) = 0.18;   // 水膜基础不透明度
uniform float alpha_streak : hint_range(0.0, 1.0) = 0.38; // 水丝额外不透明度
uniform float fade_top = 7.0;          // 顶部淡入（像素）
uniform float fade_bottom = 8.0;       // 底部淡出（像素）
uniform float seed = 3.0;              // 换种子 = 另一条水流

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

// ---------- 噪声 ----------
float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

// 一根竖直水束的覆盖度：-1/1 是边缘，返回 0..1（约 1 像素过渡）
float strand(float dcur) {
	return smoothstep(1.0, 0.72, abs(dcur));
}

void fragment() {
	// 取像素中心：整条水柱的轮廓落在 1 像素台阶上
	vec2 px = floor(UV * quad_size) + 0.5;
	float y = px.y;
	float t = TIME;
	float sy = y - t * flow_speed;          // 随水流一起下移的坐标

	float h01 = clamp(y / max(quad_size.y, 1.0), 0.0, 1.0);
	float taper_k = mix(1.0, taper, h01);

	// ===== 1. 主股中心线：慢摆 + 细抖 =====
	float sway = (vnoise(vec2(seed, y * 0.030 - t * bend_speed)) - 0.5) * 2.0;
	sway += sin(y * 0.035 + t * 0.7) * 0.30;               // 慢速 S 形漂移
	float jitter = (vnoise(vec2(seed + 5.0, y * 0.22 - t * 2.1)) - 0.5) * 2.0;
	float cx = quad_size.x * 0.5 + sway * bend_amount + jitter * 0.2;

	float wob = vnoise(vec2(seed + 17.0, y * 0.05 - t * 0.7));
	float wA = column_width * taper_k * (1.0 + (wob - 0.5) * 2.0 * wobble);

	// ===== 2. 副股：细、偏一侧、时隐时现 =====
	float side = sign(vnoise(vec2(seed + 61.0, y * 0.012 - t * 0.18)) - 0.5);
	float cxB = cx + side * strand_gap * (0.7 + 0.7 * vnoise(vec2(seed + 71.0, y * 0.07 - t * 1.0)));
	float wB = column_width * 0.40 * taper_k;
	float lifeB = smoothstep(0.34, 0.74, vnoise(vec2(seed + 31.0, y * 0.018 - t * 0.30)));

	float dn = (px.x - cx) / max(wA * 0.5, 0.5);
	float aMain = strand(dn);
	float aSide = strand((px.x - cxB) / max(wB * 0.5, 0.4)) * lifeB * strand_life;
	float body = max(aMain, aSide);
	// 圆柱感：中间厚、两边薄
	float radial = 1.0 - 0.45 * min(dn * dn, 1.0);

	// ===== 3. 上下淡入淡出 =====
	float vt = smoothstep(0.0, max(fade_top, 0.001), y);
	float vb = 1.0 - smoothstep(quad_size.y - fade_bottom, quad_size.y, y);
	float vfade = vt * vb;

	// ===== 4. 水丝：细亮丝 + 顺流而下的横向水纹 =====
	float f1 = vnoise(vec2(px.x * 1.30 + seed * 13.0, sy * 0.26));
	float f2 = vnoise(vec2(px.x * 2.60 + seed * 7.0 + 31.0, sy * 0.13 + 5.0));
	float filaments = smoothstep(0.52, 0.74, f1 * 0.6 + f2 * 0.5);   // 1px 亮丝

	float ripple = vnoise(vec2(px.x * 0.30 + seed * 5.0, sy * 0.38));
	ripple = smoothstep(0.58, 0.80, ripple);                         // 横向水纹

	float streak = clamp(filaments * 0.9 + ripple * 0.3, 0.0, 1.0);
	// 受光面：中心偏左一条亮带
	float hi = smoothstep(0.5, 0.0, abs(dn + 0.28));

	// 越往下水越碎、越亮（落差带来的曝气感）
	vec3 wcol = mix(water_color.rgb, foam_color.rgb, h01 * 0.25);

	// ===== 5. 不透明度 =====
	float shape = body * vfade;              // 1 = 水柱内，0 = 包围盒留白
	float a = clamp(shape * radial * (alpha_body + alpha_streak * streak + hi * 0.10), 0.0, 0.85);

	// ===== 6. 折射：噪声抖动 + 圆柱透镜挤边 =====
	vec2 n = vec2(
		vnoise(vec2(px.x * 1.4 + seed * 21.0, sy * 0.28)) - 0.5,
		vnoise(vec2(px.x * 1.4 + seed * 43.0, sy * 0.28)) - 0.5
	);
	vec2 off = n * refract_amount;
	off.x += -sign(dn) * refract_lens * refract_amount * min(abs(dn), 1.0);
	// 位移也按整像素走，和像素画对齐
	off = floor(off + 0.5);

	vec2 suv = SCREEN_UV + off * SCREEN_PIXEL_SIZE * body * vfade;
	vec3 bg = texture(screen_texture, suv).rgb;
	bg += brighten * body * radial;

	// ===== 7. 合成：暗水（乘性压暗 + 冷色偏移，而不是往亮色混）=====
	// water_color 当“吸收色”：a 越大，背景被乘得越暗
	vec3 outc = bg * mix(vec3(1.0), water_color.rgb * 2.5, clamp(a, 0.0, 1.0));
	// 亮丝：只在 streak 处出现的一点青灰高光
	outc += foam_color.rgb * (streak * foam_mix + hi * 0.25) * a;
	COLOR = vec4(outc, shape);
}
