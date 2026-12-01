//zippoxinxin
shader_type canvas_item;
render_mode blend_add, unshaded;

uniform vec4 light_color : source_color = vec4(0.8, 0.9, 1.0, 0.4);
uniform float light_width : hint_range(0.01, 1.0) = 0.2; // 光的宽度
uniform float angle : hint_range(-3.14, 3.14) = 0.3; // 倾斜角度

void fragment() {
    // 计算当前像素到倾斜中线的距离
    vec2 uv = UV;
    // 旋转 UV 中心
    vec2 p = uv - 0.5;
    float s = sin(angle);
    float c = cos(angle);
    p = vec2(p.x * c - p.y * s, p.x * s + p.y * c);
    
    // 到中轴线的距离
    float dist = abs(p.x);
    
    // 利用 fwidth 自动计算抗锯齿过渡（无论怎么拉伸都不会有像素台阶！）
    float edge = fwidth(dist);
    
    // 边缘平滑过渡，但过渡极窄，保证了“清晰锐利”且不模糊
    float alpha = 1.0 - smoothstep(light_width - edge, light_width + edge, dist);
    
    // 纵向两端渐隐
    float alpha_y = smoothstep(0.0, 0.2, uv.y) * (1.0 - smoothstep(0.8, 1.0, uv.y));
    
    COLOR = vec4(light_color.rgb, light_color.a * alpha * alpha_y);
}