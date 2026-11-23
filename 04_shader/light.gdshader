//zippoxinxin
shader_type canvas_item;

// 光的颜色：默认用带一点冷蓝色的白，去除土黄感
uniform vec4 light_color : source_color = vec4(0.85, 0.92, 1.0, 1.0); 
uniform float flow_speed = 0.05; // 流动速度
uniform float noise_amount = 0.2; // 噪点强度（让光看起来有灰尘感）

// 简单的随机噪点函数
float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	// 获取原图的纹理和透明度
	vec4 tex_color = texture(TEXTURE, UV);
	
	// 用 UV 结合时间产生流动的噪点
	vec2 uv = UV * 2.0;
	uv.y -= TIME * flow_speed; 
	float noise = hash(uv);
	
	// 将原透明度、噪点混合，算出最终的透明度
	float final_alpha = tex_color.a * (1.0 - noise_amount + (noise_amount * noise));
	
	// 输出最终颜色：使用设定的冷白色，配合动态透明度
	COLOR = vec4(light_color.rgb, final_alpha);
}