shader_type canvas_item;
render_mode blend_add; // 叠加模式，让火星在暗处发光

// 颜色配置
uniform vec4 color_start : source_color = vec4(1.0, 0.8, 0.3, 1.0); // 头部亮黄
uniform vec4 color_end : source_color = vec4(1.0, 0.2, 0.0, 0.0);   // 尾部暗红透明

// 火星密度 (屏幕上有多少列火星)
uniform float fire_amount = 60.0; 

// 倾斜度：负数表示向右上飞 (根据你的画面调整)
uniform float slant = -1.5; 

// 飞行速度
uniform float speed = 0.2;
uniform float speed_spread = 0.4;

void fragment() {
    vec2 uv = UV;

    // 强制像素化 (这里设为 480x270，如果是高清游戏可以改成 960x540)
    uv = floor(uv * vec2(480.0, 270.0)) / vec2(480.0, 270.0);

    // 利用斜线方向切割屏幕空间
    float base_line = uv.x - uv.y * slant;
    float base_remainder = mod(base_line, 1.0 / fire_amount);
    float base_ruv_x = base_line - base_remainder;

    // 四个独立随机数
    float rand_angle = fract(sin(base_ruv_x * 12.9898) * 43758.5453);
    float rand_length = fract(sin(base_ruv_x * 78.233) * 43758.5453);
    float rand_width = fract(sin(base_ruv_x * 45.789) * 43758.5453);
    float rand_speed = fract(sin(base_ruv_x * 23.456) * 43758.5453);
    float rand_glitch = fract(sin(base_ruv_x * 56.789) * 43758.5453); // 用于断裂

    // 加一点随机角度，让火星不那么死板
    float current_slant = slant + (rand_angle - 0.5) * 0.1;
    float current_line = uv.x - uv.y * current_slant;
    float current_remainder = mod(current_line, 1.0 / fire_amount);

    // 🌟 长度控制：用 pow 让大部分是小点，少部分是长线
    float min_len = 0.01; // 最短的
    float max_len = 0.03; // 最长的
    float fire_length = mix(min_len, max_len, pow(rand_length, 2.5));

    // 速度与时间（减去时间让碎片向负方向移动，即右上角）
    float current_speed = speed * mix(0.8, 1.0 + speed_spread, rand_speed);
    float time_warp = TIME * current_speed;

    // 计算飞行轨迹
    float tail = fract(uv.y + rand_angle + time_warp);

    // 生成线条掩码
    float trail_mask = step(0.5 - fire_length, tail) * step(tail, 0.5);

    // 宽度控制（像素火星通常很细）
    float current_width = mix(0.02, 0.04, rand_width);
    float width_mask = step(current_remainder * fire_amount, current_width);

    // 🌟 断裂感控制：把长条切碎
    float glitch_mask = step(0.2, fract(tail * 10.0 + rand_glitch));

    // 综合透明度
    float alpha = width_mask * trail_mask * glitch_mask;

    // 颜色渐变：tail 越靠近尾端，颜色越红
    float life_ratio = (tail - (0.5 - fire_length)) / fire_length; 
    vec4 final_color = mix(color_end, color_start, life_ratio);

    // 输出最终像素
    COLOR = vec4(final_color.rgb, final_color.a * alpha);
}