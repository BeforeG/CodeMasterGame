shader_type canvas_item;

// 符文颜色 (纯正橘红，不用带黄)
uniform vec4 rune_core_color : source_color = vec4(1.0, 0.25, 0.0, 1.0); // 核心亮橘红
uniform vec4 rune_glow_color : source_color = vec4(0.6, 0.05, 0.0, 1.0); // 外围暗红光晕
uniform vec4 stone_tint : source_color = vec4(0.3, 0.05, 0.02, 1.0); // 石头染一点暗红

// 动效
uniform float flow_speed = 3.0;
uniform float flow_scale = 5.0;
uniform float breath_speed = 2.0;

void fragment() {
    vec4 tex_color = texture(TEXTURE, UV) * COLOR;
    if (tex_color.a < 0.1) { discard; }

    // 1. 提取原图亮度，彻底抛弃原图的颜色（黄色）
    float lum = dot(tex_color.rgb, vec3(0.299, 0.587, 0.114));
    
    // 2. 流动效果计算
    float t = TIME * flow_speed;
    float n1 = sin((UV.x + UV.y) * flow_scale + t);
    float n2 = sin((UV.x - UV.y) * flow_scale * 0.8 - t * 1.3);
    float flow = (n1 + n2) * 0.5;
    flow = smoothstep(-0.5, 1.0, flow); // 0~1 波浪

    // 3. 呼吸效果
    float breath = sin(TIME * breath_speed) * 0.5 + 0.5; 

    // ==========================================
    // 核心逻辑：手搓伪发光
    // ==========================================
    
    // 区分符文核心 (极亮) 和符文边缘 (稍暗)
    float core_mask = smoothstep(0.4, 0.7, lum);
    float glow_mask = smoothstep(0.15, 0.4, lum);

    // 计算符文的颜色：基础色和流动色叠加
    vec3 active_rune = mix(rune_core_color.rgb, rune_glow_color.rgb, flow);
    
    // 利用呼吸让核心颜色更亮一些（逼近纯色），产生刺眼感
    active_rune = mix(active_rune, vec3(1.0, 0.5, 0.1), breath * 0.3); 
    
    // 计算最终符文颜色：核心是最亮的，边缘稍微变暗，模拟光晕衰减
    vec3 final_rune = mix(rune_glow_color.rgb, active_rune, core_mask);

    // 石头部分：保留原图，但压暗并染上暗红
    vec3 stone_color = mix(tex_color.rgb * 0.5, stone_tint.rgb, 0.5);

    // 最终混合 (glow_mask 决定哪里是符文发光区)
    vec3 final_color = mix(stone_color, final_rune, glow_mask);

    // 【死锁】强行限制绿色，哪怕绿了也给你压成橘红
    final_color.g = min(final_color.g, final_color.r * 0.4);

    COLOR = vec4(final_color, tex_color.a);
}