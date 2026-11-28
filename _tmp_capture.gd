extends SceneTree

# Temporary helper: load a level, optionally add lighting variants, save a screenshot, quit.
# Usage: godot --path <project> --script res://_tmp_capture.gd
# Env: SHOT_SCENE, SHOT_PATH, SHOT_MODE = none|light|overlay|lightonly
#      SHOT_ENERGY, SHOT_SCALE, SHOT_SIZE, SHOT_AMBIENT

func _initialize() -> void:
	var scene_path := OS.get_environment("SHOT_SCENE")
	if scene_path == "":
		scene_path = "res://03_scenes/levels/level_01/prologue_1.tscn"
	var out_path := OS.get_environment("SHOT_PATH")
	if out_path == "":
		out_path = "C:/Users/zippoxin/Documents/deepseek-harness/default-workspace/shot.png"
	var mode := OS.get_environment("SHOT_MODE")
	print("[capture] loading ", scene_path, " mode=", mode, " -> ", out_path)
	var ps := load(scene_path) as PackedScene
	if ps == null:
		print("[capture] FAILED to load scene")
		quit(1)
		return
	var scene := ps.instantiate()
	root.add_child(scene)
	_apply_mode(scene)
	_shoot(out_path)


func _radial_texture(size: int) -> GradientTexture2D:
	var grad := Gradient.new()
	grad.set_color(0, Color(1, 1, 1, 1))
	grad.set_color(1, Color(1, 1, 1, 0))
	grad.add_point(0.6, Color(1, 1, 1, 0.5))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	tex.width = size
	tex.height = size
	return tex


func _envf(key: String, def: float) -> float:
	var s := OS.get_environment(key)
	if s == "":
		return def
	return float(s)


func _apply_mode(scene: Node) -> void:
	var mode := OS.get_environment("SHOT_MODE")
	if mode.contains("light"):
		var amb := OS.get_environment("SHOT_AMBIENT")
		if amb != "":
			var cm := CanvasModulate.new()
			cm.name = "TestCanvasModulate"
			var c := Color.html(amb)
			cm.color = c
			scene.add_child(cm)

		var light := PointLight2D.new()
		light.name = "TestPlayerLight"
		light.color = Color(1.0, 0.96, 0.88)
		light.energy = _envf("SHOT_ENERGY", 1.35)
		light.texture = _radial_texture(int(_envf("SHOT_SIZE", 256)))
		light.texture_scale = _envf("SHOT_SCALE", 1.15)
		light.texture_filter = 1
		light.position = Vector2(0, -18)
		scene.get_node("PlayerNode/Player").add_child(light)

	if mode.contains("overlay"):
		var sh := Shader.new()
		sh.code = """
shader_type canvas_item;
uniform float radius = 78.0;
uniform float falloff = 1.0;
uniform float darkness : hint_range(0.0, 1.0) = 0.72;
uniform vec4 dark_color : source_color = vec4(0.008, 0.016, 0.035, 1.0);
uniform float dither : hint_range(0.0, 1.0) = 0.35;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void fragment() {
	vec2 p = (UV - 0.5) * vec2(1600.0, 1200.0);
	float d = length(p) / radius;
	float a = darkness * (1.0 - exp(-d * falloff));
	float n = hash12(FRAGCOORD.xy) - 0.5;
	a += n * dither * 0.03;
	COLOR = vec4(dark_color.rgb, clamp(a, 0.0, 1.0));
}
"""
		var mat := ShaderMaterial.new()
		mat.shader = sh
		var rect := ColorRect.new()
		rect.name = "TestDarkness"
		rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rect.position = Vector2(-800, -600)
		rect.size = Vector2(1600, 1200)
		rect.z_index = 50
		rect.material = mat
		scene.get_node("PlayerNode").add_child(rect)


func _shoot(out_path: String) -> void:
	await create_timer(2.0).timeout
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var err := img.save_png(out_path)
	print("[capture] saved=", err == OK, " size=", img.get_size())
	quit(0)
