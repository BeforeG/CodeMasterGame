//yang Universal Render Pipeline_2D_Sprite-Unlit-Default.shader  guid: 6b25febf6b1e0994bb681eb68cbb900e
shader_type canvas_item;
render_mode unshaded, blend_mix, world_vertex_coords;

uniform vec4 tint : source_color = vec4(1.0);
uniform bool pixel_snap = false;

void vertex() {
	if (pixel_snap) {
		vec4 canvas_position = CANVAS_MATRIX * vec4(VERTEX, 0.0, 1.0);
		canvas_position.xy = floor(canvas_position.xy) + vec2(0.5);
		VERTEX = (inverse(CANVAS_MATRIX) * canvas_position).xy;
	}
}

void fragment() {
	COLOR = texture(TEXTURE, UV) * COLOR * tint;
}
