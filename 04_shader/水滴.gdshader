shader_type canvas_item;

// 水滴颜色（上浅下深）
uniform vec4 color_top : source_color = vec4(0.55, 0.80, 1.00, 0.90);
uniform vec4 color_bottom : source_color = vec4(0.22, 0.52, 0.90, 0.95);
uniform vec4 highlight_color : source_color = vec4(1.0, 1.0, 1.0, 0.85);
// 像素格数：越大越"细"，越小越"块"
uniform float grid = 8.0;

void fragment() {
    // 像素化 UV，让边缘是硬像素块
    vec2 uv = floor(UV * grid) / grid;

    // 垂直渐变（上浅下深）
    vec3 col = mix(color_top.rgb, color_bottom.rgb, uv.y);
    float a = mix(color_top.a, color_bottom.a, uv.y);

    // 左上角一小格高光，让方块看起来像"水"
    float hl = step(0.125, uv.x) * step(uv.x, 0.375)
             * step(0.125, uv.y) * step(uv.y, 0.375);
    col = mix(col, highlight_color.rgb, hl);
    a   = mix(a, highlight_color.a, hl);

    COLOR = vec4(col, a);
}