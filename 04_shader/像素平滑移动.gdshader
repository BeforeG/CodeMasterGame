shader_type canvas_item;

uniform vec2 cam_offset = vec2(0.0, 0.0);

void fragment() {
	VERTEX += cam_offset;
}
