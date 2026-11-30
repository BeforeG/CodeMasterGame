shader_type canvas_item;
render_mode unshaded, blend_add; // 【关键1】开启加色混合，光会叠加，越叠越亮

uniform vec4 light_color : source_color = vec4(0.6, 0.7, 0.8, 1.0); 
uniform float intensity : hint_range(0.0, 5.0) = 2.0; // 【关键2】发光强度，默认2倍亮
uniform float width : hint_range(0.01, 1.0) = 0.15; 
uniform float angle : hint_range(-3.14, 3.14) = 0.785; 
uniform float fade_start : hint_range(0.0, 1.0) = 0.2; 
uniform float fade_end : hint_range(0.0, 1.0) = 1.0; 
uniform float breath_alpha : hint_range(0.0, 1.0) = 1.0; 

void fragment() {
    vec2 uv = UV - 0.5;
    float s = sin(angle);
    float c = cos(angle);
    vec2 rotated = vec2(uv.x * c - uv.y * s, uv.x * s + uv.y * c);
    
    float dist = abs(rotated.x);
    float pixel_width = fwidth(dist); 
    
    float edge_mask = 1.0 - smoothstep(width - pixel_width, width + pixel_width, dist);
    float progress = rotated.y + 0.5; 
    float fade_mask = 1.0 - smoothstep(fade_start, fade_end, progress);
    
    float final_alpha = light_color.a * edge_mask * fade_mask * breath_alpha;
    
    // 乘以 intensity 让 RGB 突破 1.0 的亮度限制
    vec3 final_rgb = light_color.rgb * intensity * final_alpha;
    
    COLOR = vec4(final_rgb, final_alpha);
}