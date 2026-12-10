//yang 生成的角色受击shader Shader Graphs_SHG_SpriteExtendedLit.shader guid: c870754ee92a9584e87c0135a70e5565
shader_type canvas_item;
render_mode blend_mix;

uniform sampler2D glint_texture : source_color, repeat_enable, filter_linear;
uniform vec4 overlaid_color : source_color = vec4(1.0, 1.0, 1.0, 0.0);
uniform vec4 glint_color : source_color = vec4(1.0, 1.0, 1.0, 0.0);
uniform float glint_scroll_speed = 0.5;

uniform float dissolve_amount : hint_range(0.0, 1.0) = 1.0;
uniform float dissolve_scale : hint_range(10.0, 100.0) = 40.0;
uniform float dissolve_scroll_speed : hint_range(-0.2, 0.2) = 0.07;
uniform vec4 dissolve_edge_color_inner : source_color = vec4(0.9826664, 10.42718, 2.226717, 1.0);
uniform vec4 dissolve_edge_color_mid : source_color = vec4(0.6636332, 1.580789, 1.392045, 1.0);
uniform vec4 dissolve_edge_color_outer : source_color = vec4(0.266916, 0.5978523, 1.951248, 1.0);
uniform float dissolve_edge_color_outer_spread : hint_range(0.5, 4.0) = 1.0;
uniform float dissolve_edge_outer_width : hint_range(0.0, 1.0) = 0.5;
uniform float dissolve_edge_inner_width : hint_range(0.0, 1.0) = 0.2;
uniform bool pixelate_dissolve = false;

uniform vec2 world_offset = vec2(0.0);
uniform vec2 offset = vec2(0.0);
uniform vec2 scroll_speed = vec2(0.0);

varying vec2 world_position;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float value_noise(vec2 p) {
	vec2 cell = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);

	float a = hash21(cell);
	float b = hash21(cell + vec2(1.0, 0.0));
	float c = hash21(cell + vec2(0.0, 1.0));
	float d = hash21(cell + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float dissolve_noise(vec2 position) {
	float scale = max(dissolve_scale, 0.001) * 0.01;
	vec2 p = (position + world_offset + offset) * scale;
	p += scroll_speed * TIME;
	p.y += dissolve_scroll_speed * TIME;

	if (pixelate_dissolve) {
		p = floor(p * 12.0) / 12.0;
	}

	float n = value_noise(p) * 0.72;
	n += value_noise(p * 2.03 + 17.17) * 0.20;
	n += value_noise(p * 4.07 - 9.23) * 0.08;
	return clamp(n, 0.0, 1.0);
}

void evaluate_dissolve(vec2 position, out float visibility, out float edge, out vec4 edge_color) {
	float amount = clamp(dissolve_amount, 0.0, 1.0);
	float noise_value = dissolve_noise(position);
	float threshold = 1.0 - amount;

	if (amount <= 0.0) {
		visibility = 0.0;
	} else if (amount >= 1.0) {
		visibility = 1.0;
	} else {
		float antialias = max(fwidth(noise_value), 0.001);
		visibility = smoothstep(threshold - antialias, threshold + antialias, noise_value);
	}

	float width = max(dissolve_edge_outer_width * dissolve_edge_color_outer_spread, 0.0001);
	float distance_from_edge = max(noise_value - threshold, 0.0);
	float edge_position = clamp(distance_from_edge / width, 0.0, 1.0);
	float inner_width = clamp(dissolve_edge_inner_width, 0.001, 0.999);
	vec4 inner_to_mid = mix(dissolve_edge_color_inner, dissolve_edge_color_mid,
			clamp(edge_position / inner_width, 0.0, 1.0));
	vec4 mid_to_outer = mix(dissolve_edge_color_mid, dissolve_edge_color_outer,
			clamp((edge_position - inner_width) / (1.0 - inner_width), 0.0, 1.0));
	edge_color = edge_position < inner_width ? inner_to_mid : mid_to_outer;

	edge = (1.0 - smoothstep(0.0, width, distance_from_edge)) * visibility;
	if (amount <= 0.0 || amount >= 1.0) {
		edge = 0.0;
	}
}

void fragment() {
	vec4 main_color = COLOR;
	float visibility;
	float edge;
	vec4 edge_color;
	evaluate_dissolve(world_position, visibility, edge, edge_color);

	main_color.rgb = mix(main_color.rgb, overlaid_color.rgb, clamp(overlaid_color.a, 0.0, 1.0));
	
	vec2 glint_uv = UV + offset + scroll_speed * TIME;
	glint_uv.y += glint_scroll_speed * TIME;
	vec4 glint_sample = texture(glint_texture, glint_uv);
	vec3 emission = glint_sample.rgb * glint_color.rgb * glint_sample.a * glint_color.a;
	emission += edge_color.rgb * edge * edge_color.a;
	emission *= main_color.a * visibility;

	COLOR = vec4(main_color.rgb + emission, main_color.a * visibility);
}
