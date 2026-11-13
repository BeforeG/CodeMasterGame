extends ActionTask
class_name AddForce

enum ForceType {
	Manual = 0,
	AtDirection = 1
}

var force_x:float = 0
var force_y:float = 0
var once:bool

@export_group("ForceType")
var type:AddForce.ForceType
@export_subgroup("type=Manual")
var relative_to_faced_direction:bool 
var only_if_aerial:bool 
var only_if_grounded:bool 
@export_subgroup("type=AtDirection")
var target_vector:Vector2
var x_only:bool 
var offset:Vector2
var force:float = 10.0

@export_group("Random")
var random:bool = false
@export_subgroup("random=true")
var random_spread_x:float = 10.0
var random_spread_y:float = 10.0

var _random_force_vector:Vector2 = Vector2.ZERO

var _target:Node2D = null

func set_data(_agent:Character, _data:ActionTaskData) -> void:
	super(_agent, _data)
	force_x = action_data.force_x
	force_y = action_data.force_y
	once = action_data.once
	
	type = action_data.type
	relative_to_faced_direction = action_data.relative_to_faced_direction
	only_if_aerial = action_data.only_if_aerial
	only_if_grounded = action_data.only_if_grounded

	target_vector = action_data.target_vector
	x_only = action_data.x_only
	offset = action_data.offset
	force = action_data.force

	random = action_data.random
	random_spread_x = action_data.random_spread_x
	random_spread_y = action_data.random_spread_y

func on_execute() -> void:
	super()	
	if random:
		_random_force_vector = Vector2(randf_range(-random_spread_x, random_spread_x),
									  randf_range(-random_spread_y, random_spread_y))
	_do()
	if once:
		end_action(Enums.Status.Success)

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
		if not _target and target_vector == null:
			return
		vector = target_vector + offset - agent.position.normalized() * force \
		if not _target else (_target.position + offset - agent.position).normalized() * force  
	if x_only: vector.y = 0
	if random: vector += _random_force_vector
	if not once:
		vector /= Engine.physics_ticks_per_second
		
	agent.movement.add_force(vector)
