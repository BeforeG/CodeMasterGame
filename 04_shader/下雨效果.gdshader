//zippoxinxin
shader_type canvas_item;

uniform vec4 rain_color : source_color = vec4(0.7, 0.85, 1.0, 0.3);
uniform float rain_amount = 80.0;
uniform float slant = 0.35;

// 基准速度：每秒下落多少个屏幕高度。
// 480p 下 0.6≈324px/s；1080p 下 0.6≈648px/s
uniform float speed = 0.6;

// 速度差异：0 = 所有雨丝一样快；0.6 = 1.0~1.6 倍
uniform float speed_spread = 0.6;

void fragment() {
    vec2 uv = UV;

    // 强制像素化
    uv = floor(uv * vec2(960.0, 540.0)) / vec2(960.0, 540.0);

    float base_line = uv.x - uv.y * slant;
    float base_remainder = mod(base_line, 1.0 / rain_amount);
    float base_ruv_x = base_line - base_remainder;

    // 五个独立随机数
    float rand_angle = fract(sin(base_ruv_x * 12.9898) * 43758.5453);
    float rand_length = fract(sin(base_ruv_x * 78.233) * 43758.5453);
    float rand_width = fract(sin(base_ruv_x * 45.789) * 43758.5453);
    float rand_bright = fract(sin(base_ruv_x * 91.234) * 43758.5453);
    float rand_speed = fract(sin(base_ruv_x * 23.456) * 43758.5453);

    float current_slant = slant + (rand_angle - 0.5) * 0.1;
    float current_line = uv.x - uv.y * current_slant;
    float current_remainder = mod(current_line, 1.0 / rain_amount);

    // 加长雨丝：从 0.03 到 0.09（约 16~49 px）
    float min_len = 0.03;
    float max_len = 0.07;
    float rain_length = mix(min_len, max_len, pow(rand_length, 3.0));

    // 每根雨丝速度恒定，只和 rand_speed 有关
    float current_speed = speed * mix(1.0, 1.0 + speed_spread, rand_speed);

    // 关键：不再叠加 sin，不会出现瞬时速度接近 0 的雨丝
    float time_warp = TIME * current_speed
                + sin(TIME * 0.8 + rand_angle * 6.2832) * current_speed * 0.1;

    // 下落
    float tail = fract(uv.y + rand_angle - time_warp);

    float trail_mask = step(0.5 - rain_length, tail) * step(tail, 0.5);

    float current_width = mix(0.04, 0.1, rand_width);
    float width_mask = step(current_remainder * rain_amount, current_width);
    float current_bright = mix(0.2, 1.0, rand_bright);

    float alpha = width_mask * trail_mask * current_bright;
    COLOR = vec4(rain_color.rgb, rain_color.a * alpha);
}