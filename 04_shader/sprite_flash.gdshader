//yang
shader_type canvas_item;

uniform vec4 overlaid_color : source_color = vec4(1.0, 1.0, 1.0, 0.0);

void fragment() {
    COLOR.rgb = mix(COLOR.rgb, overlaid_color.rgb, overlaid_color.a);
}