extends ActionTask
class_name PlayFX

#@export var effect_name:StringName = &""
@export var effect_path:NodePath
@export var conditional:bool = false
@export_multiline() var condition_string: String = ""
@export var condition_50px_above_ground:bool = false
@export var is_continious_and_stop_on_action_end:bool

var _effect:EffectBase
var at_position:Vector2
## 缓存 Expression 实例，避免每次检查都重新创建
var _expression: Expression 

func set_data(_agent:Character,_state:BaseState = null) -> void:
	super(_agent, _state)
	_expression = Expression.new()
	var error: int =_expression.parse(condition_string)
	if error != OK:
		_expression = null

func on_execute() -> void:
	super()	
	#_effect = agent.fx_list.get(effect_name)
	_effect = agent.state_machine.get_node(effect_path)
	if conditional:
		if condition_50px_above_ground:
			var space_state = agent.get_world_2d().direct_space_state
			# 即时射线检测
			var query := PhysicsRayQueryParameters2D.create(
				at_position,                       # 起点
				at_position + Vector2.DOWN * 55,   # 终点
				agent.collision_mask
			)
			var result:Dictionary = space_state.intersect_ray(query)
			if not result: 
				end_action(ActionTask.Status.Success)
				return
		if condition_string and _expression: 
			var result:Variant = _expression.execute([], agent)
			if _expression.has_execute_failed() or not (result is bool) or not result:
				end_action(ActionTask.Status.Success)
				return
	if not at_position and at_position != Vector2.ZERO:
		_effect.play_at_position(at_position)
	else:
		_effect.play()
	if not is_continious_and_stop_on_action_end:
		end_action(ActionTask.Status.Success)
	
func on_stop() -> void:
	super()	
	if is_continious_and_stop_on_action_end:
		_effect.stop()
