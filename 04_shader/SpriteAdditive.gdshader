//yang YellowGhostBase 场景使用的 shader
shader_type canvas_item;
render_mode unshaded, blend_add, world_vertex_coords;

uniform vec4 tint : source_color = vec4(1.0);
uniform bool pixel_snap = false;
uniform bool show_texture = false;

void vertex() {
	if (pixel_snap) {
		vec4 canvas_position = CANVAS_MATRIX * vec4(VERTEX, 0.0, 1.0);
		canvas_position.xy = floor(canvas_position.xy) + vec2(0.5);
		VERTEX = (inverse(CANVAS_MATRIX) * canvas_position).xy;
	}
}

void fragment() {
	if (!show_texture) {
		COLOR *= tint;
	}
}
