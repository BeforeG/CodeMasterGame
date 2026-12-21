extends Node
class_name EventTimer

signal begin
signal complete

@export var time:float = 1.0
@export var randomize_plus_minus:float = 0.0
@export var loop:bool = false
@export var unscaled_time:bool = false
@export var begin_on_ready:bool = true

var _generation:int = 0
var _running:bool = false


# -----------------------------------------------------------
# 生命周期
# -----------------------------------------------------------
func _ready() -> void:
	if begin_on_ready:
		start_timer()


func _exit_tree() -> void:
	stop_timer()

func start_timer() -> void:
	stop_timer()
	if not is_inside_tree():
		return

	_generation += 1
	var gen:int = _generation
	_running = true
	_run(gen)

func stop_timer() -> void:
	_generation += 1
	_running = false

func is_running() -> bool:
	return _running

func _run(gen: int) -> void:
	begin.emit()

	while _generation == gen and is_inside_tree():
		# 计算带随机抖动的延迟
		var delay: float = time + randf_range(-randomize_plus_minus, randomize_plus_minus)
		if delay < 0.0:
			delay = 0.0
		await get_tree().create_timer(delay, unscaled_time, false, unscaled_time).timeout
		if _generation != gen or not is_inside_tree():
			return

		complete.emit()
		if not loop:
			break
	_running = false
