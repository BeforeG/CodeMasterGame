extends Node
class_name KnockbackGravityDamper

@export var damp_curve:Curve
@export var uppercut_damp_curve:Curve
@export var damp_time:float = 0.4

var _cached_gravity:float
var _movement:CharacterMovement
var _character:Character
var _reduce_generation:int = 0

func _ready() -> void:
	_character = get_parent()
	_movement = _character.get_node_or_null("Movement") as CharacterMovement
	_character.knocked_back.connect(_do)
	_cached_gravity = _movement.gravity

func _do(kb:Vector2) -> void:
	if _character.is_dead:
		_reduce_generation += 1
		_movement.gravity = _cached_gravity
		return
		
	_reduce_generation += 1
	_movement.gravity = _cached_gravity
	var generation:int = _reduce_generation
	if kb.y <= -150.0:
		reduce_gravity_uppercut(generation)		
	elif not _character.is_on_floor() and kb.y <= -10:
		reduce_gravity_aerial(generation)
	
func reduce_gravity_aerial(generation) -> void:
	if damp_curve == null:
		_movement.gravity = _cached_gravity
		return
	var t := 0.0
	while t < damp_time:
		_movement.gravity = _cached_gravity * damp_curve.sample(t / damp_time)
		t += get_physics_process_delta_time()
		await get_tree().physics_frame
		if generation != _reduce_generation:
			return
	_movement.gravity = _cached_gravity
	
func reduce_gravity_uppercut(generation) -> void:
	while _movement.total_force.y <= -50.0:
		await get_tree().physics_frame
		if generation != _reduce_generation:
			return

	var t:float = 0.0
	while t < damp_time:
		_movement.gravity = _cached_gravity * uppercut_damp_curve.sample(t / damp_time)
		t += get_physics_process_delta_time()
		await get_tree().physics_frame
		if generation != _reduce_generation:
			return
	_movement.gravity = _cached_gravity
