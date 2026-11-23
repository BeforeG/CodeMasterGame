//zippoxinxin
shader_type canvas_item;

uniform vec2 scroll_speed = vec2(0.03, 0.0); // 控制滚动的方向和速度

void fragment() {
    // 随时间持续偏移 UV
    vec2 offset = scroll_speed * TIME;
    COLOR = texture(TEXTURE, UV + offset);
}
