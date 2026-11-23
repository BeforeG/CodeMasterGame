//yang
shader_type canvas_item;

// 屏幕纹理
uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear_mipmap;

// 虚拟分辨率，决定扫描线的密度。值越小，扫描线越粗。
uniform vec2 virtual_resolution = vec2(320.0, 180.0);

// 扫描线强度：0.0 无效果，1.0 最强
uniform float scan_line_amount : hint_range(0.0, 1.0) = 0.5;

// 屏幕弯曲强度
uniform float warp_amount : hint_range(0.0, 1.0) = 0.05;

// 暗角强度
uniform float vignette_amount : hint_range(0.0, 1.0) = 0.5;
uniform float vignette_intensity : hint_range(0.0, 1.0) = 0.3;

// 亮度补偿，抵消扫描线导致的变暗
uniform float brightness_boost : hint_range(1.0, 2.0) = 1.2;

void fragment() {
    vec2 uv = SCREEN_UV;

    // 1. 屏幕弯曲（模拟 CRT 球面效果）
    vec2 delta = uv - 0.5;
    float warp_factor = dot(delta, delta) * warp_amount;
    uv += delta * warp_factor;

    // 2. 使用 SCREEN_PIXEL_SIZE 进行像素对齐，稳定扫描线
    //    将 UV 转换为像素坐标，并取像素中心
    vec2 pixel_coord = uv / SCREEN_PIXEL_SIZE;
    vec2 pixel_center = floor(pixel_coord) + 0.5;
    //    回到 UV 空间，得到对齐到像素中心的稳定 UV
    vec2 stable_uv = pixel_center * SCREEN_PIXEL_SIZE;

    // 3. 基于稳定 UV 和虚拟分辨率计算扫描线
    float scanline = sin(stable_uv.y * virtual_resolution.y * PI) * 0.5 + 0.5;
    scanline = mix(1.0, scanline, scan_line_amount * 0.5);

    // 4. 可选的像素网格（增强复古感）
    float grille = mod(stable_uv.x * virtual_resolution.x, 3.0) < 1.5 ? 0.95 : 1.05;
    grille = mix(1.0, grille, 0.05 * 0.5);

    // 5. 采样原始屏幕颜色，并应用扫描线与网格
    vec3 color = texture(SCREEN_TEXTURE, uv).rgb * scanline * grille;

    // 6. 暗角效果
    vec2 v_uv = uv * (1.0 - uv.xy);
    float vignette = v_uv.x * v_uv.y * 15.0;
    vignette = mix(1.0, vignette, vignette_amount * 0.7);

    // 7. 最终输出
    color *= vignette * brightness_boost;
    COLOR.rgb = color;
    COLOR.a = 1.0;
}