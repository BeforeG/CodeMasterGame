extends ConditionTask
class_name CheckVectorToTransform

enum DistanceCheckMode{
	X = 0,
	Y = 1,
	XY = 2
}

@export var mode:DistanceCheckMode
@export var check_y_abs:bool = true
@export var comparison:ConditionTask.CompareMethod
@export var distance:float

var target:Node2D

func set_context(agent_ref: Node2D, state_ref: BaseState) -> bool:
	if not super(agent_ref, state_ref): return false
	target = agent.target
	return true

func on_check() -> bool:
	if not super(): return false
	if not target: 
		target = agent.target
		if not target: return false
	var position:Vector2 = target.global_position
	var position2:Vector2 = agent.global_position
	var num:float
	match mode:
		DistanceCheckMode.X:
			num = absf(position.x - position2.x)
		DistanceCheckMode.Y:
			num = position.y - position2.y
			if check_y_abs and num < 0:
				num *= -1
		DistanceCheckMode.XY:
			num = position2.distance_to(position)
	#print("%s[mode:%s, check_y_abs:%s, comparison:%s, distance:%d, result:%s]" % [agent.name, mode, check_y_abs, comparison, distance, Global.compare_float(num, distance, comparison, 0)])
	return Global.compare_float(num, distance, comparison, 0)
