shader_type canvas_item;

// 这个纹理由上面脚本里的 set_shader_parameter 强行塞进来，不需要手动拖拽
uniform sampler2D reflection_texture : repeat_disable, filter_nearest;
uniform sampler2D noise_texture : repeat_enable, filter_nearest;

// 水色
uniform vec4 water_color : source_color = vec4(0.1, 0.4, 0.5, 1.0);
// 水的透明度
uniform float water_alpha = 0.6;

void fragment() {
    // 1. 获取基础倒影 UV
    vec2 uv = UV;
    
    // 2. 生成水波扭曲 (如果没有噪声图，给个默认值防止崩溃)
    float noise_val = 0.5;
    if (noise_texture != null) {
        vec2 noise_uv = vec2(UV.x * 3.0, UV.y + TIME * 0.2);
        noise_val = texture(noise_texture, noise_uv).r;
    }
    
    // 让水波横向轻微扭曲画面
    uv.x += (noise_val - 0.5) * 0.01;
    
    // 3. 抓取背景
    vec4 ref_color = texture(reflection_texture, uv);
    
    // 4. 混合水色
    vec3 final_rgb = mix(ref_color.rgb, water_color.rgb, 0.4);
    
    // 5. 输出 (注意：一定要乘 water_alpha，否则水面会完全盖住底下的画面)
    COLOR = vec4(final_rgb, water_alpha);
}