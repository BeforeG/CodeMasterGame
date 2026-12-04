extends ActionTask
class_name AddForce

enum ForceType {
	Manual = 0,
	AtDirection = 1
}

@export var force_x:float = 0
@export var force_y:float = 0
@export var once:bool

@export_group("ForceType")
@export var type:AddForce.ForceType
@export_subgroup("type=Manual")
@export var relative_to_faced_direction:bool 
@export var only_if_aerial:bool 
@export var only_if_grounded:bool 
@export_subgroup("type=AtDirection")
@export var target_vector:Vector2
@export var x_only:bool 
@export var offset:Vector2
@export var force:float = 10.0

@export_group("Random")
@export var random:bool = false
@export_subgroup("random=true")
@export var random_spread_x:float = 10.0
@export var random_spread_y:float = 10.0

var _random_force_vector:Vector2 = Vector2.ZERO

var _target:Node2D = null

func set_data(_agent:Character,_state:BaseState = null) -> void:
	super(_agent, _state)

func on_execute() -> void:
	super()	
	if random:
		_random_force_vector = Vector2(randf_range(-random_spread_x, random_spread_x),
									  randf_range(-random_spread_y, random_spread_y))
	_do()
	if once:
		end_action(Status.Success)

func on_update() -> void:
	super()	
	_do()

func _do() -> void:
	if (only_if_aerial and agent.is_on_floor()) or (only_if_grounded and not agent.is_on_floor()):
		return
	var vector:Vector2 = Vector2.ZERO
	if type == ForceType.Manual:
		var x:float = force_x * agent.facing_direction if relative_to_faced_direction else force_x
		vector = Vector2(x, force_y)
	else:
		if not _target and target_vector == Vector2.ZERO:
			_target = agent.target
			if not _target: return
		vector = target_vector + offset - agent.global_position.normalized() * force \
		if not _target else (_target.global_position + offset - agent.global_position).normalized() * force  
	if x_only: vector.y = 0
	if random: vector += _random_force_vector
	if not once:
		vector *= agent.get_physics_process_delta_time()
	#print(vector)
	agent.movement.add_force(vector)
