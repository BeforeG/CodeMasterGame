shader_type canvas_item;
render_mode blend_mix, unshaded;

uniform sampler2D flame_tex : filter_nearest, repeat_disable;
uniform sampler2D noise_tex : repeat_enable;

uniform vec4 color_edge : source_color = vec4(0.455, 0.243, 0.212, 1.0);
uniform vec4 color_body : source_color = vec4(0.694, 0.353, 0.263, 1.0);
uniform vec4 color_hot  : source_color = vec4(0.875, 0.600, 0.380, 1.0);
uniform vec4 color_core : source_color = vec4(0.945, 0.816, 0.596, 1.0);

uniform float brightness : hint_range(0.5, 2.0) = 1.15;
uniform float glow : hint_range(0.0, 0.5) = 0.15;

uniform float pixel_size = 1.0;
uniform float anim_fps = 0.0;

uniform float edge_cut = 0.46;

// 阈值起伏：让边缘有的地方缺一大块，有的地方完整
uniform float edge_wobble = 0.14;
uniform float edge_wobble_scale = 0.45;
uniform float edge_wobble_speed = 0.08;

// 打碎强度的空间变化
uniform float breakup_var = 0.80;

uniform float warp_strength = 0.060;
uniform float warp_scale = 0.90;
uniform float warp_speed = 0.20;

uniform float value_amount = 0.15;
uniform float value_scale = 0.55;
uniform float value_speed = 0.30;
uniform float value_detail = 0.04;

uniform float sway_amount = 0.005;

void fragment() {
    float t = TIME;
    if (anim_fps > 0.5) {
        t = floor(TIME * anim_fps) / anim_fps;
    }

    vec2 tex_size = vec2(textureSize(flame_tex, 0));
    vec2 cells = max(tex_size / max(pixel_size, 1.0), vec2(1.0));

    vec2 base_uv = (floor(UV * cells) + 0.5) / cells;
    float h = 1.0 - base_uv.y;

    // 摆动
    vec2 uv = base_uv;
    uv.x += sin(t * 1.3 + base_uv.y * 4.0) * sway_amount * h;

    // 形状扭曲：两层，不同尺度
    float w1 = texture(noise_tex, base_uv * warp_scale + vec2(0.0, t * warp_speed)).r - 0.5;
    float w2 = texture(noise_tex, base_uv * warp_scale * 1.7 + vec2(0.37, t * warp_speed * 1.6)).g - 0.5;
    float w3 = texture(noise_tex, base_uv * warp_scale * 0.55 + vec2(0.71, t * warp_speed * 0.6)).b - 0.5;

    uv += vec2(w1, w2 * 0.6) * warp_strength * (0.35 + h);
    // 第二层：大尺度横向扭，打破底图轮廓的记忆
    uv.x += w3 * warp_strength * 0.9 * h;

    uv = (floor(uv * cells) + 0.5) / cells;

    float shape_v = texture(flame_tex, uv).r;
    float v = shape_v;

    // 打碎强度：有的区域碎得厉害，有的区域几乎完整
    float amp_n = texture(noise_tex, base_uv * 0.33 + vec2(3.7, t * 0.05)).b;
    float amp = mix(1.0, clamp(0.2 + amp_n * 1.4, 0.0, 1.5), breakup_var);

    float f1 = texture(noise_tex, base_uv * value_scale + vec2(0.0, t * value_speed)).r - 0.5;
    float f2 = texture(noise_tex, base_uv * value_scale * 2.2 + vec2(0.51, t * value_speed * 1.7)).g - 0.5;
    v += (f1 * value_amount + f2 * value_detail) * amp;

    // 剪影阈值也随低频噪声起伏
    float cut_n = texture(noise_tex, base_uv * edge_wobble_scale + vec2(0.9, t * edge_wobble_speed)).b - 0.5;
    float cut = edge_cut + cut_n * edge_wobble * 2.0;

    float a = step(cut, v);

    vec3 col = color_edge.rgb;
    col = v > 0.60 ? color_body.rgb : col;
    col = v > 0.76 ? color_hot.rgb  : col;
    col = v > 0.90 ? color_core.rgb : col;

    col *= brightness;

    float core_mask = smoothstep(0.68, 0.98, v);
    col += color_core.rgb * core_mask * glow;

    COLOR = vec4(col, a);
}