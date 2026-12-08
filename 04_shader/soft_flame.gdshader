shader_type canvas_item;
render_mode blend_add, unshaded;

uniform sampler2D fire_texture : hint_default_white, filter_linear_mipmap;
uniform vec2 scroll_speed = vec2(8.0, 0.0);
uniform float scroll_scale = 0.1;
uniform float glint_contrast : hint_range(0.0, 1.0) = 0.2;
uniform float glint_intensity : hint_range(0.0, 5.0) = 1.0;
uniform vec4 glint_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 tint_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float brightness : hint_range(0.0, 3.0) = 1.0;

void fragment() {
    vec2 uv = UV;
    uv += scroll_speed * TIME * scroll_scale;
    uv = fract(uv);

    vec4 tex = texture(fire_texture, uv);

    vec3 rgb = tex.rgb * tint_color.rgb * COLOR.rgb * brightness;
    float alpha = tex.a * tint_color.a * COLOR.a;

    float glint_mask = smoothstep(1.0 - glint_contrast, 1.0, tex.a);
    vec3 glint_rgb = glint_color.rgb * glint_mask * glint_intensity;
    rgb += glint_rgb * alpha;

   // 在输出前，给 RGB 乘一个固定值，压低亮度，防止加法过曝
COLOR = vec4(rgb * 0.5, alpha); 
}