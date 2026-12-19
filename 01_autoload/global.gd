extends Node

const State_Debug:bool = false
const Action_Debug:bool = false
const Condition_Debug:bool = false
const AreaOfEffect_Debug:bool = false

# 预加载技能场景 res://02_core/combat/skill.tscn
#const Skill = preload("uid://cd5y5ehgrsvio")

func compare_float(a:float, b:float, op:ConditionTask.CompareMethod, threshold:float) -> bool:
	match op:
		ConditionTask.CompareMethod.EQUAL_TO:
			return absf(a - b) <= threshold
		ConditionTask.CompareMethod.NOT_EQUAL_TO:
			return absf(a - b) > threshold
		ConditionTask.CompareMethod.GREATER_THAN:
			return a > b
		ConditionTask.CompareMethod.LESS_THAN:
			return a < b
		ConditionTask.CompareMethod.GREATER_THAN_OR_EQUAL:
			return a >= b
		ConditionTask.CompareMethod.LESS_THAN_OR_EQUAL:
			return a <= b
	return false

func compare_int(a:int, b:int, op:ConditionTask.CompareMethod) -> bool:
	match op:
		ConditionTask.CompareMethod.EQUAL_TO:
			return a == b
		ConditionTask.CompareMethod.NOT_EQUAL_TO:
			return a != b
		ConditionTask.CompareMethod.GREATER_THAN:
			return a > b
		ConditionTask.CompareMethod.LESS_THAN:
			return a < b
		ConditionTask.CompareMethod.GREATER_THAN_OR_EQUAL:
			return a >= b
		ConditionTask.CompareMethod.LESS_THAN_OR_EQUAL:
			return a <= b
	return false
	
func smooth_damp(
	current:float, 
	target:float, 
	velocity:float,
	smooth_time:float, 
	delta_time:float = -1.0) -> Array:
	var dt:float = delta_time if delta_time >= 0.0 else get_physics_process_delta_time()
	if dt <= 0.0:
		return [current, velocity] 
	smooth_time = maxf(0.0001, smooth_time)
	var omega:float = 2.0 / smooth_time
	var x:float = omega * dt
	var _exp:float = 1.0 / (1.0 + x + 0.48 * x * x + 0.235 * x * x * x)
	var change:float = current - target
	var max_change:float = INF
	change = clampf(change, -max_change, max_change)
	target = current - change
	var temp:float = (velocity + omega * change) * dt
	return [target + (change + temp) * _exp, (velocity - omega * temp) * _exp]
	
func smooth_damp_vector2(
	current:Vector2,
	target:Vector2,
	current_velocity:Vector2,
	smooth_time:float,
	max_speed:float,
	delta_time:float) -> Array:
	smooth_time = maxf(0.0001, smooth_time)

	var omega:float = 2.0 / smooth_time
	var x:float = omega * delta_time
	var exp_val:float = 1.0 / (1.0 + x + 0.48 * x * x + 0.235 * x * x * x)

	var change:Vector2 = current - target
	var original_to:Vector2 = target

	if not is_inf(max_speed):
		var max_change:float = max_speed * smooth_time
		change = change.limit_length(max_change)

	target = current - change

	var temp:Vector2 = (current_velocity + change * omega) * delta_time
	var new_velocity:Vector2 = (current_velocity - temp * omega) * exp_val
	var output:Vector2 = target + (change + temp) * exp_val

	var overshoot_x:bool = (original_to.x - current.x > 0.0) == (output.x > original_to.x)
	if overshoot_x:
		output.x = original_to.x
		new_velocity.x = (output.x - original_to.x) / delta_time

	var overshoot_y:bool = (original_to.y - current.y > 0.0) == (output.y > original_to.y)
	if overshoot_y:
		output.y = original_to.y
		new_velocity.y = (output.y - original_to.y) / delta_time

	return [output, new_velocity]
	
func generate_guid() -> String:
	# 简单的 GUID 生成（Godot 没有内置 Guid.NewGuid）
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var bytes := PackedByteArray()
	bytes.resize(16)
	for i in range(16):
		bytes[i] = rng.randi() & 0xFF
	# 设置为 UUID v4 格式
	bytes[6] = (bytes[6] & 0x0F) | 0x40
	bytes[8] = (bytes[8] & 0x3F) | 0x80
	return "%02x%02x%02x%02x-%02x%02x-%02x%02x-%02x%02x-%02x%02x%02x%02x%02x%02x" % [
		bytes[0], bytes[1], bytes[2], bytes[3],
		bytes[4], bytes[5],
		bytes[6], bytes[7],
		bytes[8], bytes[9],
		bytes[10], bytes[11], bytes[12], bytes[13], bytes[14], bytes[15]
	]
	
func layer_from_name(layer_name:String) -> int:
	for i in range(32):
		if str(ProjectSettings.get_setting("layer_names/2d_physics/layer_%d" % (i + 1), "")) == layer_name:
			return i
	return 0
	
