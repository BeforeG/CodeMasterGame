extends AnimationTree

func _post_process_key_value(_animation: Animation, _track: int, value: Variant, _object_id: int, _object_sub_idx: int) ->Variant:
	#print("animation=%s track=%d, value=%s, object_id=%d ,object_sub_idx=%d" % [animation, track, value, object_id ,object_sub_idx])
	return value
