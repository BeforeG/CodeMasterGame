extends Node

# ---- 调试锁定 ----
var dbg_time_scale_locked: bool = false

# ---- 冻结帧 ----
var _freeze_time_left: float = 0.0

# ---- 慢动作 ----
var _active_slow_motion_curve: Curve
var _slow_motion_total_time: float = 0.0
var _slow_motion_current_time: float = 0.0
var should_restore_time_on_slow_mo_end: bool = false

# ---- 暂停 ----
var _paused: bool = false
var _time_scale_before_paused: float = 1.0

# ---- 全局时间（不受 time_scale 影响） ----
var global_time_since_startup: float = 0.0


func _process(_delta: float) -> void:
	# 用真实时间累加，不受 Engine.time_scale 影响
	global_time_since_startup += _get_unscaled_delta()
	
	if _paused or dbg_time_scale_locked:
		return
	
	if _freeze_time_left > 0.0:
		_freeze_time_left -= _get_unscaled_delta()
		if _freeze_time_left <= 0.0:
			_freeze_time_left = 0.0
			if not _should_do_slow_motion():
				_set_time_scale(1.0)
	elif _should_do_slow_motion():
		var progress := _slow_motion_current_time / _slow_motion_total_time
		_set_time_scale(_active_slow_motion_curve.sample(progress))
		_slow_motion_current_time += _get_unscaled_delta()
		if not _should_do_slow_motion() and should_restore_time_on_slow_mo_end:
			_set_time_scale(1.0)


func _get_unscaled_delta() -> float:
	# Godot 没有直接的 unscaledDeltaTime，用真实时间差计算
	return get_process_delta_time() / maxf(Engine.time_scale, 0.001)
	# 或者更精确地用 Time.get_ticks_usec() 自行计算
	
	
# ---- 慢动作 ----
func slow_motion(duration: float, intensity: Curve) -> void:
	if dbg_time_scale_locked:
		return
	if intensity == null:
		push_error("TimeManager.slow_motion: intensity curve is null")
		return
	_active_slow_motion_curve = intensity
	_slow_motion_total_time = duration
	_slow_motion_current_time = 0.0


func stop_slow_motion() -> void:
	if dbg_time_scale_locked:
		return
	_slow_motion_total_time = 0.0
	_slow_motion_current_time = 0.0
	_time_scale_before_paused = 1.0
	if not _paused:
		_set_time_scale(1.0)


# ---- 暂停 ----
func pause_time() -> void:
	if _paused:
		return
	AudioServer.set_bus_mute(0, true)       # 静音 Master 总线
	_time_scale_before_paused = Engine.time_scale
	_set_time_scale(0.0)
	_paused = true


func resume_time() -> void:
	if not _paused:
		return
	AudioServer.set_bus_mute(0, false)
	_set_time_scale(_time_scale_before_paused)
	_paused = false


# ---- 冻结帧 ----
func freeze_ticks(ticks: float) -> void:
	#print_debug(ticks)
	if dbg_time_scale_locked or ticks <= 0.0:
		return
	_freeze_time_left += ticks * get_physics_process_delta_time()  # 沿用原逻辑，1 tick ≈ 16ms
	_set_time_scale(0.0)


# ---- 兜底恢复 ----
func restore_time_flow() -> void:
	if dbg_time_scale_locked:
		return
	AudioServer.set_bus_mute(0, false)
	_freeze_time_left = 0.0
	_slow_motion_total_time = 0.0
	_slow_motion_current_time = 0.0
	_paused = false
	_set_time_scale(1.0)


# ---- 调试锁 ----
func dbg_set_and_lock_time_scale(ts: float) -> void:
	dbg_time_scale_locked = true
	_set_time_scale(ts)
	_time_scale_before_paused = clampf(ts, 0.0, 1.0)


func dbg_restore_and_unlock_time_scale() -> void:
	dbg_time_scale_locked = false
	_set_time_scale(1.0)
	_time_scale_before_paused = 1.0


# ---- 内部 ----
func _should_do_slow_motion() -> bool:
	return _slow_motion_current_time < _slow_motion_total_time


func _set_time_scale(value: float) -> void:
	Engine.time_scale = maxf(value, 0.0)
	# Godot 不强制上限 1，可保留加速能力；若想对齐 Unity 行为，用 clampf(value, 0.0, 1.0)	
