@tool
extends AnimationNodeExtension

func _process_animation_node(playback_info: PackedFloat64Array, test_only: bool) -> PackedFloat32Array:
	# 如果只是测试，且引擎在做“干跑”(dry run)，直接返回空数组或默认值
	if test_only:
		return PackedFloat32Array()

	# 什么都不做，直接把传入的时间(playback_info[0])和增量(playback_info[1])透传出去
	var anim_length: float = 1.0                  # 假装动画长度为 1 秒
	var time_pos: float = float(playback_info[0]) # 当前时间位置 (从 64 转 32)
	var delta: float = float(playback_info[1])    # 时间增量
	var loop_mode: float = 0.0                    # 0 = 不循环
	var will_end: float = 0.0                     # 0 = false
	var is_infinite: float = 0.0                  # 0 = false

	# 必须严格返回包含 6 个 float 的数组
	return PackedFloat32Array([
		anim_length,
		time_pos,
		delta,
		loop_mode,
		will_end,
		is_infinite
	])
