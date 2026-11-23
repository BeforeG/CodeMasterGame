//zippoxinxin
shader_type canvas_item;

// 模糊强度，值越大越模糊
uniform float strength : hint_range(0.1, 20.0) = 3.0;
// 遮罩中灰色的占比，0.0为纯模糊，1.0为纯灰
uniform float tint_amount : hint_range(0.0, 1.0) = 0.5;
// 自定义灰色调
uniform vec4 tint_color : source_color = vec4(0.5, 0.5, 0.5, 1.0);

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

// 高斯分布函数
float gaussianDistribution(float x, float std) {
    return exp(-(x * x) / (2.0 * std * std)) / (sqrt(2.0 * PI) * std);
}

// 执行高斯模糊
vec3 gaussianBlur(vec2 uv, vec2 pixel_size, float sigma, int radius) {
    vec3 blurred = vec3(0.0);
    float total_weight = 0.0;
    for (int i = -radius; i <= radius; i++) {
        for (int j = -radius; j <= radius; j++) {
            vec2 offset = vec2(float(i), float(j)) * pixel_size;
            float weight = gaussianDistribution(float(i), sigma) * gaussianDistribution(float(j), sigma);
            blurred += texture(screen_texture, uv + offset).rgb * weight;
            total_weight += weight;
        }
    }
    return blurred / total_weight;
}

void fragment() {
    // 半径与强度挂钩，保证性能与效果平衡
    int radius = int(round(3.0 * strength));
    vec3 blurred_pixel = gaussianBlur(SCREEN_UV, SCREEN_PIXEL_SIZE, strength, radius);
    // 将模糊结果与灰色混合
    vec3 final_color = mix(blurred_pixel, tint_color.rgb, tint_amount);
    COLOR = vec4(final_color, 1.0);
}