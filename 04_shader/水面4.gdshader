shader_type canvas_item;

// 不需要 SCREEN_TEXTURE，直接采样传入的 ViewportTexture (即 TEXTURE)
uniform sampler2D noise_texture : filter_linear, repeat_enable;
uniform vec4 water_albedo : source_color = vec4(0.1, 0.2, 0.4, 1.0);
uniform float water_opacity : hint_range(0.0, 1.0) = 0.5;
uniform float water_speed = 0.1;
uniform float wave_distortion : hint_range(0.0, 0.05) = 0.01;
uniform float wave_frequency = 30.0;

void fragment() {
    // 计算水波扭曲
    float noise = texture(noise_texture, vec2(UV.x * 2.0 + TIME * water_speed, UV.y * wave_frequency)).r;
    float distortion = (noise - 0.5) * 2.0 * wave_distortion;
    
    // 采样 SubViewport 拍到的画面（加上波纹偏移）
    vec3 reflection_color = texture(TEXTURE, vec2(UV.x + distortion, UV.y)).rgb;
    
    // 混合水色
    vec3 final_color = mix(reflection_color, water_albedo.rgb, water_opacity);
    COLOR = vec4(final_color, 1.0);
}