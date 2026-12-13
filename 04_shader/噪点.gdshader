shader_type canvas_item;

uniform float grain_intensity : hint_range(0.0, 0.5) = 0.1; // 噪点强度
uniform float grain_speed : hint_range(0.0, 50.0) = 15.0; // 闪烁速度
uniform float grain_size : hint_range(1.0, 10.0) = 3.0; // 🌟 核心：控制颗粒大小（数字越大，颗粒越粗）
uniform float noise_contrast : hint_range(0.01, 1.0) = 0.3; // 🌟 控制噪点对比度（数字越小，黑白越分明）

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

void fragment() {
    // 1. 获取原始屏幕颜色
    vec4 screen_color = textureLod(screen_texture, SCREEN_UV, 0.0);

    // 2. 像素化处理：将屏幕坐标除以颗粒大小并取整，强制让多个像素使用同一个UV
    vec2 pixel_uv = SCREEN_UV / SCREEN_PIXEL_SIZE; // 转为真实像素坐标
    vec2 block_uv = floor(pixel_uv / grain_size) * grain_size; // 按颗粒大小取整
    vec2 final_uv = block_uv * SCREEN_PIXEL_SIZE; // 转回UV坐标

    // 3. 生成随机噪点（加入时间变量让它跳动）
    // 使用 floor() 让时间按帧跳跃，模拟老电视的闪烁感，而不是平滑过渡
    float time_step = floor(TIME * grain_speed); 
    float noise = fract(sin(dot(final_uv, vec2(12.9898, 78.233)) + time_step) * 43758.5453);

    // 4. 增加噪点对比度（用 smoothstep 让噪点更偏向纯黑或纯白，减少中间的灰色地带）
    float sharpened_noise = smoothstep(0.5 - noise_contrast * 0.5, 0.5 + noise_contrast * 0.5, noise);

    // 5. 计算最终颜色叠加
    float grain = (sharpened_noise - 0.5) * grain_intensity;
    COLOR = vec4(screen_color.rgb + grain, 1.0);
}