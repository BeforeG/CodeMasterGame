extends CollisionShape2D

@onready var wall_raycast_face: RayCast2D = %WallRaycastFace      #14px
@onready var wall_raycast_back: RayCast2D = %WallRaycastBack      #10px

var player:Player

var _last_touch_time:float = 0.0
var _last_near_time:float  = 0.0
var _leeway:float = 0.1

func _ready() -> void:
	player = get_parent() as Player

func _physics_process(delta: float) -> void:
	var collision_point:Vector2 = Vector2.INF
	var distance:float = INF
	
	if wall_raycast_face.is_colliding():
		collision_point = wall_raycast_face.get_collision_point()
		distance = wall_raycast_face.global_position.distance_to(collision_point)
		if distance <= 10.0:
			player.touching_wall = true
			_last_touch_time = _leeway
		elif _last_touch_time < 0.0:
			player.touching_wall = false
		_last_near_time = _leeway
		player.nearby_wall_position = collision_point
		player.near_wall = true
	elif wall_raycast_back.is_colliding():
		collision_point = wall_raycast_back.get_collision_point()
		distance = wall_raycast_back.global_position.distance_to(collision_point)
		if distance <= 10.0:
			player.touching_wall = true
			_last_touch_time = _leeway
		elif _last_touch_time < 0.0:
			player.touching_wall = false
		_last_near_time = _leeway
		player.nearby_wall_position = collision_point
		player.near_wall = true	
	else:
		if _last_touch_time < 0.0:
			player.touching_wall = false	
		if _last_near_time < 0.0:
			player.near_wall = false	
			
	_last_touch_time -= delta
	_last_near_time -= delta
	
