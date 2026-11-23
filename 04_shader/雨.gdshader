//zippoxinxin
shader_type canvas_item;

uniform vec4 rain_color : source_color = vec4(0.7, 0.85, 1.0, 0.4);
uniform float rain_amount = 80.0; 
uniform float slant = 0.35; 
uniform float speed = 1.2; 

void fragment() {
    vec2 uv = UV;
    
    // 强制像素化
    uv = floor(uv * vec2(960.0, 540.0)) / vec2(960.0, 540.0);
    
    float base_line = uv.x - uv.y * slant;
    float base_remainder = mod(base_line, 1.0 / rain_amount);
    float base_ruv_x = base_line - base_remainder;
    
    // 生成五个完全独立的随机数（用不同的超大质数错开）
    float rand_angle = fract(sin(base_ruv_x * 12.9898) * 43758.5453);
    float rand_length = fract(sin(base_ruv_x * 78.233) * 43758.5453);
    float rand_width = fract(sin(base_ruv_x * 45.789) * 43758.5453);
    float rand_bright = fract(sin(base_ruv_x * 91.234) * 43758.5453);
    
    // 【关键1】速度专属随机数
    float rand_speed = fract(sin(base_ruv_x * 23.456) * 43758.5453);
    
    float current_slant = slant + (rand_angle - 0.5) * 0.1; 
    float current_line = uv.x - uv.y * current_slant;
    float current_remainder = mod(current_line, 1.0 / rain_amount);
    
    // ================= 核心修改：长短与速度彻底解绑 =================
    // 长度：极短，大部分都是 0.01 到 0.03
    float min_len = 0.01; 
    float max_len = 0.04; 
    float rain_length = mix(min_len, max_len, pow(rand_length, 5.0));
    
    // 速度：有的极慢，有的极快（0.3倍 到 3.0倍基础速度）
    // 完全不受长度影响，彻底打破固有节奏
    float current_speed = speed * mix(1.8, 3.0, rand_speed); 
    // ==============================================================
    
    // 【关键2】时间扭曲（非线性运动）
    // 让下落的线性时间叠加一个随速度变化的 sin 波，
    // 这样雨滴下落时会像遇到阵风一样忽快忽慢，永远不会在同一时间点循环。
    float time_warp = TIME * current_speed + sin(TIME * rand_speed * 3.0) * 1.5;
    
    // 计算下落
    float tail = fract(uv.y + rand_angle - time_warp);
    
    // 截断（两头齐平）
    float trail_mask = step(0.5 - rain_length, tail) * step(tail, 0.5);
    
    // 粗细与亮度
    float current_width = mix(0.04, 0.1, rand_width);
    float width_mask = step(current_remainder * rain_amount, current_width); 
    float current_bright = mix(0.2, 1.0, rand_bright);
    
    float alpha = width_mask * trail_mask * current_bright;
    COLOR = vec4(rain_color.rgb, rain_color.a * alpha);
}