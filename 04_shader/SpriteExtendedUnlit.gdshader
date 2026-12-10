//yang Unlit_Sprites_Extended.shader guid:243683d9f708db54ebc64915bb1941e0
shader_type canvas_item;
render_mode unshaded, blend_mix;

uniform sampler2D glint_texture : source_color, repeat_enable, filter_linear;
uniform vec2 offset = vec2(0.0);
uniform vec4 tint : source_color = vec4(1.0);
uniform float glint_scale = 1.0;
uniform vec4 glint_color : source_color = vec4(1.0);
uniform float glint_contrast = 0.2;
uniform float scroll_speed = 8.0;
uniform float scroll_speed_y = 0.0;
uniform vec4 overlaid_color : source_color = vec4(1.0, 1.0, 1.0, 0.0);
uniform bool pixel_snap = false;
uniform bool show_texture = false;

varying vec4 vertex_color;

void vertex() {
	vertex_color = COLOR;

	if (!show_texture) {
		vertex_color *= tint;
	}

	if (pixel_snap) {
		vec4 canvas_position = CANVAS_MATRIX * vec4(VERTEX, 0.0, 1.0);
		canvas_position.xy = floor(canvas_position.xy) + vec2(0.5);
		VERTEX = (inverse(CANVAS_MATRIX) * canvas_position).xy;
	}
}

void fragment() {
	vec4 main_color = texture(TEXTURE, UV) * vertex_color;

	vec2 centered_uv = UV - vec2(0.5);
	vec2 glint_uv = centered_uv * glint_scale;
	glint_uv += vec2(0.5);
	glint_uv += offset;
	glint_uv += vec2(scroll_speed, scroll_speed_y) * TIME;

	vec4 glint = texture(glint_texture, glint_uv);
	float glint_luminance = dot(glint.rgb, vec3(0.299, 0.587, 0.114));
	float contrast = clamp(glint_luminance + glint_contrast, 0.0, 1.0);
	vec3 glint_effect = glint.rgb * smoothstep(0.0, 1.0, contrast);
	glint_effect *= glint_color.rgb * glint_color.a;

	main_color.rgb = mix(main_color.rgb, overlaid_color.rgb,
			clamp(overlaid_color.a, 0.0, 1.0));
	main_color.rgb += glint_effect * main_color.a;

	COLOR = main_color;
}
