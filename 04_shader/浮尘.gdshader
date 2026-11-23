//zippoxinxin
shader_type particles;

uniform float sway_amount : hint_range(0.0, 20.0) = 6.0;
uniform float sway_speed : hint_range(0.1, 4.0) = 1.2;

// 辅助函数：从种子生成伪随机数（Godot 官方推荐写法）
float rand_from_seed(in uint seed) {
    int k;
    int s = int(seed);
    if (s == 0) s = 305420679;
    k = s / 127773;
    s = 16807 * (s - k * 127773) - 2836 * k;
    if (s < 0) s += 2147483647;
    seed = uint(s);
    return float(seed % uint(65536)) / 65535.0;
}

void start() {
    // 在 start() 内部用局部变量生成随机相位
    // RANDOM_SEED 是每个粒子唯一的种子，保证摆动不同步
    float phase_x = rand_from_seed(RANDOM_SEED) * 10.0;
    float phase_y = rand_from_seed(RANDOM_SEED + uint(1)) * 10.0;
    
    // 将相位写入 CUSTOM，CUSTOM 是跨帧保留的内置变量[reference:3]
    // 这样 process() 里就能读取到每个粒子独有的相位了
    CUSTOM = vec4(phase_x, phase_y, 0.0, 0.0);
}

void process() {
    // 从 CUSTOM 中取出这个粒子的随机相位
    float phase = CUSTOM.x;
    
    // 在粒子的 X 轴上施加随时间变化的正弦摆动
    float offset_x = sin(TIME * sway_speed + phase) * sway_amount;
    TRANSFORM[3].x += offset_x;
}