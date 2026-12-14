shader_type canvas_item;
render_mode blend_add, unshaded; // 火星要发光，所以用叠加；不参与光照

// 颜色：火星“头”亮，“尾/将灭”暗
uniform vec4 color_start : source_color = vec4(1.0, 0.72, 0.25, 1.0);
uniform vec4 color_end : source_color = vec4(0.85, 0.12, 0.02, 0.0);

// 横向切多少条“上升通道”。你场景里现在 fire_amount=12 会太稀，建议 80~140。
uniform float fire_amount = 90.0;
// 每条通道是否出火星的概率，0~1
uniform float density = 0.52;

// 像素风分辨率：按你 ColorRect 的设计分辨率来；想更细就提高
uniform vec2 pixel_resolution = vec2(384.0, 216.0);

// 上升时的横向漂移：正值向右上方，负值向左上方
uniform float slant = 0.18;
// 一个完整从下到上循环的速度，单位大概是“次/秒”
uniform float speed = 0.18;
uniform float speed_spread = 0.55;

// 尾迹长度（像素）
uniform float tail_min = 5.0;
uniform float tail_max = 16.0;
// 火星核大小（像素）
uniform float size_min = 0.7;
uniform float size_max = 1.6;

// 左右摆动
uniform float sway = 5.0;
uniform float sway_speed = 1.3;

// 出生/消失余量（像素），避免在门口硬闪现
uniform float bottom_margin = 10.0;
uniform float top_margin = 14.0;
uniform float flicker_strength = 0.35;

float h1(float n) {
	return fract(sin(n) * 43758.5453123);
}

void fragment() {
	vec2 res = max(pixel_resolution, vec2(1.0));
	vec2 p = floor(UV * res) + 0.5; // 像素中心，保证像素风
	float cell_w = res.x / max(fire_amount, 1.0);
	float base_j = floor(p.x / cell_w);

	float best_d = 1e5;
	float best_t = 0.0;
	float best_life = 0.0;
	float best_j = base_j;

	for (int k = -1; k <= 1; k++) {
		float j = base_j + float(k);
		if (j < 0.0 || j >= fire_amount) {
			continue;
		}
		if (h1(j * 0.731 + 11.17) > density) {
			continue;
		}

		float phase = h1(j * 1.317 + 9.11);
		float sp = speed * mix(1.0 - speed_spread, 1.0 + speed_spread, h1(j * 2.113 + 4.71));
		float life = fract(TIME * sp + phase); // 0 出生，1 到顶消失

		float path_len = res.y + bottom_margin + top_margin;
		vec2 dir = normalize(vec2(slant, -1.0)); // Godot UV 的 y 向下，所以 -y 是上升
		float x = (j + 0.5) * cell_w
			+ (h1(j * 5.131 + 2.03) - 0.5) * cell_w * 0.8
			+ sin(TIME * sway_speed * (0.6 + h1(j * 7.77)) + phase * 6.2831853) * sway;

		vec2 spawn = vec2(x, res.y + bottom_margin);
		vec2 head = spawn + dir * (life * path_len);

		float tail_len = mix(tail_min, tail_max, pow(h1(j * 3.311 + 8.81), 1.8));
		vec2 tail = head - dir * tail_len;

		vec2 ab = head - tail;
		float ab2 = max(dot(ab, ab), 0.0001);
		float t = clamp(dot(p - tail, ab) / ab2, 0.0, 1.0);
		float d = length(p - (tail + ab * t));

		if (d < best_d) {
			best_d = d;
			best_t = t;
			best_life = life;
			best_j = j;
		}
	}

	// Godot 的 fragment() 里不能提前 return，用可见开关代替
	float visible = 1.0 - step(24.0, best_d);

	float phase = h1(best_j * 1.317 + 9.11);
	float size = mix(size_min, size_max, h1(best_j * 4.771 + 6.61));
	float core = exp(-(best_d * best_d) / (size * size));
	float glow = exp(-(best_d * best_d) / (size * size * 9.0)) * 0.26;

	float fade_in = smoothstep(0.0, 0.06, best_life);
	float fade_out = 1.0 - smoothstep(0.70, 1.0, best_life);
	float flicker = 1.0 - flicker_strength * (0.5 + 0.5 * sin(TIME * (6.0 + 10.0 * h1(best_j * 8.181)) + phase * 20.0));

	float a = (core + glow) * fade_in * fade_out * flicker * visible;
	vec4 col = mix(color_end, color_start, best_t); // 越靠头部越亮
	COLOR = vec4(col.rgb, col.a * a);
}
