shader_type canvas_item;

// 水流方向上的噪声（repeat 平铺）
uniform sampler2D flow_noise : repeat_enable;
// 区域遮罩：白色 = 显示水流，黑色 = 不显示
uniform sampler2D mask_texture : hint_default_white;
// 屏幕纹理：抓取水流“背后”的画面
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

// 水流颜色
uniform vec4 stream_color : source_color = vec4(0.55, 0.62, 0.66, 0.30);
uniform vec4 streak_color : source_color = vec4(0.85, 0.90, 0.92, 0.55);

// 条纹密度（横向）
uniform float stripe_density = 19.0;
// 条纹粗细变化强度：0 = 等宽直条，1 = 粗细变化明显
uniform float width_variation : hint_range(0.0, 1.0) = 0.65;
// 向下滚动速度（UV/秒）
uniform float flow_speed = -0.2;
// 横向蜿蜒幅度（UV，越大越弯）
uniform float bend_amount : hint_range(0.0, 0.5) = 0.12;
// 像素块大小（屏幕像素）
uniform float pixel_size = 8.0;

// 顶部 / 底部 / 横向淡出
uniform float fade_top = 0.08;
uniform float fade_bottom = 0.15;
uniform float fade_sides = 0.22;

// 条纹粗细阈值
uniform float streak_threshold = 0.55;
uniform float streak_contrast = 3.5;

// 背景扭曲强度（越大背后东西晃得越厉害）
uniform float bg_distort : hint_range(0.0, 0.2) = 0.025;

void fragment() {
    // 像素网格
    vec2 block = max(fwidth(UV), vec2(1e-6)) * max(pixel_size, 1.0);
    vec2 uvq = (floor(UV / block) + 0.5) * block;

    // 纵向滚动
    float scroll = TIME * flow_speed;

    // ===== 1. 让水流不是一根直条 =====
    // 低频横向弯曲：整条水流左右蜿蜒
    float bend = (texture(flow_noise, vec2(uvq.y * 0.9 + scroll * 0.4, 0.15)).b - 0.5)
                 * 2.0 * bend_amount;
    // 叠一层正弦摆动
    bend += sin(uvq.y * 5.0 + TIME * 1.3) * bend_amount * 0.18;

    // 低频宽度调制：沿纵向让条纹“忽粗忽细”
    float w = texture(flow_noise, vec2(uvq.y * 0.45 + scroll * 0.2, 0.55)).r;
    w = mix(1.0, mix(0.45, 1.9, w), width_variation);

    vec2 st = vec2(uvq.x + bend, uvq.y);

    // ===== 2. 条纹 =====
    vec2 n_uv = vec2(st.x * stripe_density * w, st.y * 1.2 + scroll);
    float n1 = texture(flow_noise, n_uv).r;

    vec2 n_uv2 = vec2(st.x * stripe_density * 0.55 * w + 0.37,
                      st.y * 0.8 + scroll * 0.6);
    float n2 = texture(flow_noise, n_uv2).g;

    float streak = max(n1, n2);
    // 对比度拉伸：条纹边缘更硬，更像像素画
    streak = clamp((streak - streak_threshold) * streak_contrast + 0.5, 0.0, 1.0);

    // ===== 3. 边缘淡出 & 遮罩 =====
    float edge_top = smoothstep(0.0, fade_top, UV.y);
    float edge_bottom = 1.0 - smoothstep(1.0 - fade_bottom, 1.0, UV.y);
    float edge_x = smoothstep(0.0, fade_sides, UV.x)
                 * smoothstep(0.0, fade_sides, 1.0 - UV.x);
    float fade = edge_top * edge_bottom * edge_x;

    float m = texture(mask_texture, uvq).r;

    // ===== 4. 背景扭曲 =====
    // 用同一套流动噪声当方向场，让背后画面跟着水流一起摆动
    float d1 = texture(flow_noise, vec2(st.x * 3.0, st.y * 2.5 + scroll * 1.5)).r - 0.5;
    float d2 = texture(flow_noise, vec2(st.x * 3.0 + 0.5, st.y * 2.5 + scroll * 1.5 + 0.37)).g - 0.5;
    vec2 distort = vec2(d1, d2 * 0.5) * bg_distort;
    // 条纹处折射更明显，水感更强
    distort *= (0.5 + streak);

    vec2 screen_uv = SCREEN_UV + distort * fade * m;
    vec3 bg = texture(screen_texture, screen_uv).rgb;

    // ===== 5. 合成 =====
    vec3 water_col = mix(stream_color.rgb, streak_color.rgb, streak);
    float water_alpha = mix(stream_color.a, streak_color.a, streak) * fade * m;

    // 先扭曲背景，再把半透明水色叠上去
    COLOR = vec4(mix(bg, water_col, water_alpha), 1.0);
}