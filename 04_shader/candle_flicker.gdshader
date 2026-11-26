shader_type canvas_item;
render_mode blend_mix, unshaded;

uniform float flicker_speed : hint_range(1.0, 20.0) = 7.0;
uniform float sway_pixels : hint_range(0.0, 2.0) = 0.8;
uniform float brightness_amount : hint_range(0.0, 1.0) = 0.45;
uniform float warm_boost : hint_range(0.0, 1.0) = 0.15;

float flame_mask(vec4 c) {
	// 这张图的火焰偏粉，蓝通道不低，不能再用“蓝很小”判断。
	// 改成：够亮 + 红比蓝高出一截。
	float bright = smoothstep(0.70, 0.90, max(c.r, c.g));
	float warm = smoothstep(0.30, 0.50, c.r - c.b);
	return bright * warm * c.a;
}

void fragment() {
	vec2 tex_size = vec2(textureSize(TEXTURE, 0));
	vec4 base = texture(TEXTURE, UV);
	float m = flame_mask(base);

	vec2 uv = UV;
	uv.x += sin(TIME * 4.0 + UV.y * 15.0) * (sway_pixels / tex_size.x) * m;
	uv.y += cos(TIME * 5.0 + UV.x * 11.0) * (sway_pixels * 0.6 / tex_size.y) * m;
	vec4 swayed = texture(TEXTURE, uv);

	vec3 col = mix(base.rgb, swayed.rgb, m);
	float wave = sin(TIME * flicker_speed) * 0.6 + sin(TIME * flicker_speed * 2.3 + 1.7) * 0.4;
	col = mix(col, col * vec3(1.0, 0.92, 0.78), m * warm_boost);
	col *= 1.0 + wave * brightness_amount * m;
	float alpha = base.a * mix(1.0, 0.85 + 0.15 * (wave * 0.5 + 0.5), m);

	COLOR = vec4(col, alpha);
}