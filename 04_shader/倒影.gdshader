//zippoxinxin
shader_type canvas_item;

uniform vec4 CAST_COLOR : source_color = vec4(0.0, 0.0, 0.0, 0.0);
uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D fast_noise : repeat_enable;

// ---------- 基础波纹 ----------
uniform vec2 speed = vec2(0.01, -0.03);
uniform float wave_strength = 0.2;
uniform float scale_y = 1.0;
uniform float y_zoom = 1.0;
uniform float edge_fade = 0.08;
uniform float vertical_wave = 0.25;

// ---------- 从远往近滚的行波 ----------
uniform float rolling_bands = 5.0;
uniform float rolling_speed = 0.2;
uniform float rolling_amount = 1.0;
uniform float rolling_noise = 1.2;
uniform float rolling_curve = 0.7;
uniform float rolling_vertical = 0.1;

// ---------- 灰白色波峰线 ----------
uniform vec4  crest_color : source_color = vec4(0.72, 0.76, 0.80, 1.0);
uniform float crest_strength = 0.25;
uniform float crest_sharpness = 5.0;
uniform float crest_scale = 2.0;
uniform float crest_soft = 0.5;

// ---------- 纵向涌动 ----------
uniform float swell_amount = 1.5;
uniform float swell_speed = 0.5;
uniform float swell_depth = 1.2;

// ---------- 统一流向 ----------
//  1 = 从水线(远)往画面下方(观众方向) —— 默认
// -1 = 反向
uniform float flow_dir = 1.0;

void fragment() {
    // 0 = 水线(远)，1 = 画面底部(近)
    float depth = clamp(UV.y, 0.0, 1.0);

    // 基础噪声：y 方向用 -abs，旧 speed 值不管是正还是负，都固定往画面下方流
    vec2 scroll = vec2(speed.x, -abs(speed.y) * flow_dir);
    vec2 n = texture(fast_noise, UV + scroll * TIME).rg - 0.5;

    float ratio = SCREEN_PIXEL_SIZE.y / max(fwidth(UV.y), 1e-6);
    float waterline_y = SCREEN_UV.y - depth * ratio;
    float reflected_y = clamp(SCREEN_UV.y - depth * 2.0 * ratio, 0.0, 1.0);

    float edge_mask = smoothstep(0.0, edge_fade, depth);
    float unit = wave_strength / 130.0;

    // ---- 行波：从水线往画面下方 ----
    float curve = pow(max(depth, 0.0), max(rolling_curve, 0.01));
    float phase = (curve * rolling_bands - TIME * rolling_speed * flow_dir) * TAU
                + n.y * rolling_noise * 7.0;
    float rolling = sin(phase);

    // ---- 倒影扰动 ----
    vec2 distortion = n * vec2(1.0, vertical_wave) * y_zoom * unit;
    distortion.x += rolling * rolling_amount * unit * 2.0;
    distortion.y += rolling * rolling_amount * unit * rolling_vertical;

    // 纵向涌动，相位也朝同一方向走
    distortion.y += sin(TIME * swell_speed - depth * abs(swell_depth) * flow_dir)
                  * swell_amount * SCREEN_PIXEL_SIZE.y;

    distortion *= edge_mask;

    vec2 final_uv = vec2(SCREEN_UV.x, reflected_y) + distortion;
    final_uv.y = min(final_uv.y, waterline_y);
    final_uv = clamp(final_uv, vec2(0.0), vec2(1.0));

    vec4 waves = texture(SCREEN_TEXTURE, final_uv);
    COLOR = waves + CAST_COLOR * CAST_COLOR.a;

    // ---- 灰白色波峰线 ----
    float crest_line = pow(max(rolling, 0.0), max(crest_sharpness, 1.0));
    float crest_body = pow(max(rolling, 0.0), 3.0) * crest_soft;
    float crest = crest_line + crest_body;

    // 遮罩也往同一个方向滚
    float crest_mask = texture(fast_noise, vec2(UV.x * crest_scale, depth * 0.35 - TIME * 0.03 * flow_dir)).r;
    crest *= smoothstep(0.2, 0.8, crest_mask);

    crest *= edge_mask;
    crest *= mix(0.5, 1.3, depth);

    COLOR.rgb = mix(COLOR.rgb, crest_color.rgb, crest * crest_strength);
}