shader_type canvas_item;
render_mode unshaded, blend_add;

// ============================================================
// 界碑碑文流光着色器
//
// 作用：
//   让「界碑.png」中 alpha=0 的镂空碑文区域发出
//   流动、脉冲、呼吸式的红色能量光，并带外溢辉光。
//
// 原理要点：
//   1. 贴图里 alpha=0 的像素有两种可能：碑文镂空 / 碑体外。
//      用 5x5 邻域 alpha 平均值来判断这个透明像素在不在碑体内部。
//   2. 在内部的镂空处叠加流纹、脉冲、呼吸，并向外溢出辉光。
//   3. 碑体本身（不透明处）不输出任何东西，配合 blend_add 只叠加光。
//
// 检查器分组：Color / Overall / Flow / Pulse / Breath / Bleed / Mask
// 注：Godot 的 shader uniform 不支持自定义中文显示名，
//     所以参数名保持英文，注释写成中文，方便对照调节。
// ============================================================


// ------------------------------------------------------------
// 【颜色 Color】能量带的三个色阶
// ------------------------------------------------------------
group_uniforms Color;

// 低亮色：能量带最暗处的颜色（偏暗红）。
// 调亮 → 整体发光更"实"；调暗 → 流纹明暗对比更强。
uniform vec4 color_low : source_color = vec4(0.70, 0.15, 0.03, 1.0);

// 中亮色：能量带的主体过渡色，画面里占比最大。
uniform vec4 color_mid : source_color = vec4(1.00, 0.22, 0.03, 1.0);

// 高亮色：能量带峰值处的颜色（偏橙黄），制造"炽热"感。
uniform vec4 color_high : source_color = vec4(1.00, 0.32, 0.05, 1.0);

group_uniforms;


// ------------------------------------------------------------
// 【整体 Overall】全局面板
// ------------------------------------------------------------
group_uniforms Overall;

// 整体亮度：对所有输出颜色做倍率。
//   1.0 = 原始亮度
//   >1  更亮（会轻微过曝）
//   <1  变暗
// 建议范围 1.0 ~ 1.5。
uniform float intensity : hint_range(0.0, 3.0) = 1.2;

// 整体透明度：最终 alpha 的总乘数，用来整体淡入淡出。
//   1.0 = 全强度显示
//   0.0 = 完全隐藏（但 shader 仍在算）
// 做转场、蓄力、熄灭时改这一个就行。
uniform float breath_alpha : hint_range(0.0, 1.0) = 1.0;

group_uniforms;


// ------------------------------------------------------------
// 【流纹 Flow】纵向流动的能量条纹
// ------------------------------------------------------------
group_uniforms Flow;

// 流纹缩放 (x=横向密度, y=纵向密度)。
//   数值越大，条纹越密越细。
//   横向调大可让条纹更"窄"，纵向调大可让明暗节奏更快。
// 默认 (2.6, 5.0)，一般不用改。
uniform vec2 flow_scale = vec2(2.6, 5.0);

// 流纹流动速度（沿 Y 轴）。
//   负数 = 向下流动（推荐，符合能量下沉感）
//   正数 = 向上流动
//   0    = 静止
// 建议 -0.5 ~ 0。
uniform float flow_speed : hint_range(-3.0, 3.0) = -0.30;

// 流纹扭曲强度：用噪声把条纹横向揉弯，避免呆板的直条纹。
//   0    = 完全笔直
//   越大 = 扭曲越明显
// 建议 0.3 ~ 0.8。
uniform float warp_strength : hint_range(0.0, 1.5) = 0.55;

// 扭曲噪声的变化速度。
//   0    = 扭曲形状固定不动
//   越大 = 扭曲形状变化越快（像"活"起来）
uniform float noise_speed : hint_range(0.0, 2.0) = 0.18;

group_uniforms;


// ------------------------------------------------------------
// 【脉冲 Pulse】上下扫描的竖向亮带
// ------------------------------------------------------------
group_uniforms Pulse;

// 脉冲速度：亮带上下循环移动的速度。
//   0 = 不动；越大越快。默认 0.28 比较含蓄。
uniform float pulse_speed : hint_range(0.0, 2.0) = 0.28;

// 脉冲宽度：亮带高度占整块高度的比例。
//   越小 → 越细越锐利（像一道光扫过）
//   越大 → 越像一整段渐亮区域
// 建议 0.05 ~ 0.2。
uniform float pulse_width : hint_range(0.02, 0.6) = 0.14;

// 脉冲强度：亮带额外叠加的亮度。
//   0    = 完全没有脉冲效果
//   越大 = 扫描时越亮
// 建议 0.1 ~ 0.3。
uniform float pulse_strength : hint_range(0.0, 2.0) = 0.15;

group_uniforms;


// ------------------------------------------------------------
// 【呼吸 Breath】整体亮度做缓慢的周期性起伏
// ------------------------------------------------------------
group_uniforms Breath;

// 呼吸速度：亮度起伏的频率。
// ⚠ 必须和「界碑辉光」shader 的呼吸速度保持一致，
//    否则两个效果会不同步（看起来像互相打架）。
uniform float breath_speed : hint_range(0.05, 3.0) = 0.35;

// 呼吸幅度：亮度波动的范围。
//   0    = 不呼吸，恒定亮度
//   0.25 = 亮度在 ±25% 之间起伏
// 建议 0.15 ~ 0.35。
uniform float breath_amount : hint_range(0.0, 1.0) = 0.25;

group_uniforms;


// ------------------------------------------------------------
// 【外溢辉光 Bleed】镂空处向碑体外溢出的光晕
// ------------------------------------------------------------
group_uniforms Bleed;

// 外溢半径：向四周采样模糊的半径，单位是 1 个像素(texel)。
//   越大 → 光晕越宽越糊
//   0 会被强制抬到 0.75，避免除零
// 建议 1.0 ~ 3.0。
uniform float bleed_radius : hint_range(0.0, 6.0) = 1.8;

// 外溢强度：外溢光晕的亮度。
//   0    = 完全没有外溢（光只在镂空里）
//   越大 = 光越往外洒
// 建议 0.5 ~ 1.0。
uniform float bleed_strength : hint_range(0.0, 2.0) = 0.8;

// 外溢阈值（门限）：只有"足够内部"的像素才向外洒光。
//   越大 → 越保守，只有很深的内部才外溢
//   越小 → 连靠近边缘的内部也往外洒
// 建议 0.5 ~ 0.7。
uniform float bleed_gate : hint_range(0.0, 1.0) = 0.62;

group_uniforms;


// ------------------------------------------------------------
// 【内部判定 Mask】判断透明像素是"碑文镂空"还是"碑体外"
// ------------------------------------------------------------
group_uniforms Mask;

// 判定采样间距：5x5 邻域采样时每个采样点相隔多少个像素(texel)。
//   决定判断"内部/外部"的尺度。
//   太大 → 会把碑体外的像素也误判成内部
//   太小 → 细笔画碑文可能判不到，光会断
// 默认 4.0，一般不用动。
uniform float inside_spacing : hint_range(1.0, 8.0) = 4.0;

// 判定阈值区间 (x=起点, y=终点)：
//   对 5x5 邻域 alpha 平均值做 smoothstep 的过渡区间。
//   想让镂空更容易被判为"内部" → 调低 x
//   想让判定更严格             → 调高 x
// 默认 (0.50, 0.74)。
uniform vec2 inside_range = vec2(0.50, 0.74);

group_uniforms;


// ============================================================
// 以下工具函数无需调节
// ============================================================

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