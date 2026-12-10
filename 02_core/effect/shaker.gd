extends RefCounted
class_name Shaker
## 在不动原始 Sprite2D 位置的前提下，做一个"抖动副本"。
## 调用方式：SpriteShaker.shake(main_ren, ...) 
static func shake(
	main_ren: Sprite2D,
	shake_count: int,
	ticks_between_shakes: int,
	unscaled_time: bool = false,
	delay: float = 0
) -> void:
	#print("Shaker: %s %d %d" % [main_ren,shake_count,ticks_between_shakes])
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return

	# 1) 起始延迟
	if unscaled_time:
		await tree.create_timer(delay, true, false, true).timeout
	else:
		await tree.create_timer(delay, true, false, false).timeout

	if not is_instance_valid(main_ren):
		return

	var rnd_x := 0
	var rnd_y := 0

	# 2) 创建克隆 Sprite2D 并挂到主 Sprite 下（局部坐标抖动，不影响父物体逻辑）
	var clone := Sprite2D.new()
	clone.name = "ShakableSpriteClone"
	_copy_sprite_properties(main_ren, clone)
	main_ren.add_child(clone)
	clone.position = Vector2.ZERO

	# 3) 记录原始 alpha 并隐藏主 Sprite（用 alpha=0，不用 visible，避免影响依赖 visible 的逻辑）
	var original_a := main_ren.modulate.a
	if is_zero_approx(original_a):
		original_a = 1.0
	var hidden := main_ren.modulate
	hidden.a = 0.0
	main_ren.modulate = hidden

	# 4) 抖动主循环
	for i in shake_count:
		rnd_x = _generate_integer_shake_offset(rnd_x, 1)
		rnd_y = _generate_integer_shake_offset(rnd_y, 1)
		clone.position = Vector2(rnd_x, rnd_y)

		for j in ticks_between_shakes:
			if not is_instance_valid(main_ren) or not main_ren.visible:
				_safe_free(clone)
				return

			# 每个 tick 同步一次视觉属性（以应对帧动画 / 材质 / 颜色变化）
			_sync_sprite_visuals(main_ren, clone, original_a)

			if unscaled_time:
				await tree.create_timer(0.016, true, false, true).timeout
			else:
				await tree.physics_frame

	# 5) 恢复主 Sprite 并销毁克隆体
	if is_instance_valid(main_ren):
		var restored := main_ren.modulate
		restored.a = original_a
		main_ren.modulate = restored

	_safe_free(clone)


static func _copy_sprite_properties(src: Sprite2D, dst: Sprite2D) -> void:
	dst.texture = src.texture
	dst.hframes = src.hframes
	dst.vframes = src.vframes
	dst.frame = src.frame
	dst.region_enabled = src.region_enabled
	dst.region_rect = src.region_rect
	dst.centered = src.centered
	dst.offset = src.offset
	dst.flip_h = src.flip_h
	dst.flip_v = src.flip_v
	dst.material = src.material
	dst.z_index = src.z_index
	dst.z_as_relative = src.z_as_relative
	dst.y_sort_enabled = src.y_sort_enabled


static func _sync_sprite_visuals(main_ren: Sprite2D, clone: Sprite2D, original_a: float) -> void:
	clone.texture = main_ren.texture
	clone.hframes = main_ren.hframes
	clone.vframes = main_ren.vframes
	clone.frame = main_ren.frame
	clone.region_enabled = main_ren.region_enabled
	clone.region_rect = main_ren.region_rect
	clone.material = main_ren.material

	# 用 original_a 同步，避免主 Sprite 因为 alpha=0 让 clone 也透明
	var m := main_ren.modulate
	m.a = original_a
	clone.modulate = m
	clone.self_modulate = main_ren.self_modulate


static func _generate_integer_shake_offset(previous: int, max_delta: int) -> int:
	# 生成 [-max_delta, max_delta] 内不等于 previous 的随机整数
	var result := previous
	var attempts := 0
	while true:
		result = previous + randi_range(-max_delta, max_delta)
		attempts += 1
		if result != previous or attempts > 10:
			break
	return result


static func _safe_free(node: Node) -> void:
	if is_instance_valid(node):
		node.queue_free()
