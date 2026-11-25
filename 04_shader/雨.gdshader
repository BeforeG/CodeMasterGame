//zippoxinxin
shader_type canvas_item;

uniform vec4 rain_color : source_color = vec4(0.7, 0.85, 1.0, 0.4);
uniform float rain_amount = 80.0;
uniform float slant = 0.35;
uniform float speed = 1.2;

// 新增：非线性波动（幅度是基准速度的比例，频率固定）
uniform float warp_amount = 0.15;
uniform float warp_freq = 1.7;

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

    float min_len = 0.01;
    float max_len = 0.04;
    float rain_length = mix(min_len, max_len, pow(rand_length, 5.0));

    float current_speed = speed * mix(1.8, 3.0, rand_speed);

    // 【关键修改】
    // 波动幅度随 current_speed 缩放，频率固定 1.7。
    // 导数最大 = 0.15 * 1.7 = 0.255 倍 current_speed，
    // 所以总速度始终在 0.745 ~ 1.255 倍之间，永远不会停住或倒流。
    float time_warp = TIME * current_speed
                    + sin(TIME * warp_freq + rand_angle * 6.2831853)
                      * current_speed * warp_amount;

    float tail = fract(uv.y + rand_angle - time_warp);

    float trail_mask = step(0.5 - rain_length, tail) * step(tail, 0.5);

    float current_width = mix(0.04, 0.1, rand_width);
    float width_mask = step(current_remainder * rain_amount, current_width);
    float current_bright = mix(0.2, 1.0, rand_bright);

    float alpha = width_mask * trail_mask * current_bright;
    COLOR = vec4(rain_color.rgb, rain_color.a * alpha);
}