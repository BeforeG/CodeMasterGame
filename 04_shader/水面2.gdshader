shader_type canvas_item;
render_mode blend_mix;

// ---------- 参数映射 ----------
uniform sampler2D mirror_tex : source_color, filter_linear, repeat_disable;
uniform vec2 camera_pos = vec2(0.0);
uniform vec2 camera_size = vec2(384.0, 216.0);
// 用于像素化的参考分辨率，建议与 camera_size 或视口一致
uniform vec2 pixel_resolution = vec2(384.0, 216.0);

uniform vec4 water_color : source_color = vec4(1.521569, 2.0, 1.866667, 1.0);
uniform float scroll_speed : hint_range(-3.0, 3.0) = 1.0;
uniform float noise_scale : hint_range(1.0, 50.0) = 10.0;
uniform float caustic_scale : hint_range(5.0, 15.0) = 10.0;
uniform float perspective_strength : hint_range(1.0, 2.0) = 1.5;
uniform float distortion_strength : hint_range(0.0, 50.0) = 30.0;
uniform float caustic_opacity : hint_range(0.0, 1.0) = 1.0;
uniform float caustic_scroll_angle_speed : hint_range(0.0, 7.0) = 1.0;
uniform float caustic_contrast : hint_range(1.0, 5.0) = 2.0;
uniform float symmetry_line_height : hint_range(0.0, 1.0) = 0.2;
uniform float glow_strength : hint_range(0.0, 1.0) = 0.0;
uniform float darken_strength : hint_range(0.0, 1.0) = 0.2;
uniform float weaken_with_height_factor : hint_range(0.0, 1.0) = 0.0;
uniform float cell_width : hint_range(1.0, 3.0) = 2.0;
uniform vec4 caustic_color : source_color = vec4(1.0, 1.0, 1.0, 0.0);

// ---------- 工具函数 ----------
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
    for (int i = 0; i < 4; i++) {
        v += amp * value_noise(p);
        p *= 2.0;
        amp *= 0.5;
    }
    return v;
}

// 像素化 UV：cell 表示每个格子占多少个参考分辨率像素
vec2 pixel_snap(vec2 uv, float cell) {
    vec2 step_uv = vec2(cell) / pixel_resolution;
    return floor(uv / step_uv) * step_uv + step_uv * 0.5;
}

// ---------- 主逻辑 ----------
void fragment() {
    // 所有程序纹理采样都基于像素化后的 UV，避免对最终颜色做 posterize
    vec2 puv = pixel_snap(UV, cell_width);
    float t = TIME * scroll_speed;

    // 1) 基础噪声扰动
    vec2 noise_uv = puv * noise_scale;
    float n1 = fbm(noise_uv + vec2(t * 0.3, t * 0.1));
    float n2 = fbm(noise_uv * 1.7 - vec2(t * 0.2, t * 0.4));
    vec2 distortion = vec2(n1 - 0.5, n2 - 0.5) * (distortion_strength * 0.001);

    // 2) 镜面反射：屏幕坐标 → mirror_tex UV
    vec2 mirror_uv = (FRAGCOORD.xy - camera_pos) / camera_size + distortion;
    mirror_uv = clamp(mirror_uv, vec2(0.0), vec2(1.0));
    vec4 mirror = texture(mirror_tex, mirror_uv);

    // 3) 焦散：两层旋转噪声相乘，再按对比度重映射
    float angle = TIME * caustic_scroll_angle_speed;
    mat2 rot = mat2(vec2(cos(angle), sin(angle)), vec2(-sin(angle), cos(angle)));
    vec2 caustic_uv = rot * (puv * caustic_scale);
    float c1 = fbm(caustic_uv + vec2(t, 0.0));
    float c2 = fbm(caustic_uv * 1.5 - vec2(0.0, t));
    float caustic = pow(clamp(c1 * c2 * 2.0, 0.0, 1.0), caustic_contrast);
    caustic *= caustic_opacity;

    // 4) 对称线：水上/水下分界
    float sym = smoothstep(symmetry_line_height - 0.01, symmetry_line_height + 0.01, puv.y);

    // 5) 高度衰减
    float height_fade = 1.0 - weaken_with_height_factor * puv.y;

    // 6) 基础水色 + 镜面混合
    vec3 base = water_color.rgb * height_fade;
    vec3 reflected = mirror.rgb * mix(1.0, perspective_strength, sym);
    vec3 col = mix(base, reflected, sym);

    // 7) 焦散叠加
    col += caustic * caustic_color.rgb * sym;

    // 8) 变暗 / 发光
    col *= (1.0 - darken_strength * sym);
    col += glow_strength * caustic;

    COLOR = vec4(col, water_color.a);
}