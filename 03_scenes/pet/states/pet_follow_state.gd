extends BaseState
class_name PetFollowState

# ===== 可调参数 =====
@export var max_speed: float = 300.0        # 最大移动速度
@export var acceleration: float = 400.0     # 加速度（越大越快到达最大速度）
@export var deceleration: float = 600.0     # 减速度（越大刹车越快）
@export var arrive_radius: float = 10.0      # 进入这个范围就开始减速
@export var stop_threshold: float = 50.0     # 速度低于这个值就认为停下

var follow_target: Character = null
var _current_velocity: Vector2 = Vector2.ZERO

func _ready() -> void:
	super()

func _enter() -> void:
	super()
	if follow_target == null:
		follow_target = character.follow_target
	_current_velocity = Vector2.ZERO

func _physics_update(delta: float) -> void:
	super(delta)

	if follow_target == null:
		return

	# 1. 计算从宠物指向目标的方向和距离
	var to_target: Vector2 = follow_target.global_position - character.global_position
	var distance: float = to_target.length()

	# 2. 已经进入最小跟随距离：减速停下，切 Idle
	if distance <= character.min_distance:
		_current_velocity = _current_velocity.move_toward(Vector2.ZERO, deceleration * delta)
		character.set_character_velocity(_current_velocity)

		# 真正停下来了才切状态
		if _current_velocity.length() <= stop_threshold:
			state_machine.change_state(&"IdleState")
		return

	# 3. 计算目标速度
	#    距离越远，速度越快；接近 min_distance 时速度平滑降低
	var direction: Vector2 = to_target.normalized()
	var speed_ratio: float = clampf(
		(distance - character.min_distance) / arrive_radius,
		0.0, 1.0
	)
	var target_speed: float = max_speed * speed_ratio
	var target_velocity: Vector2 = direction * target_speed

	# 4. 平滑逼近目标速度
	#    当前速度小于目标 → 用加速度
	#    当前速度大于目标 → 用减速度
	var rate: float = acceleration if target_speed > _current_velocity.length() else deceleration
	_current_velocity = _current_velocity.move_toward(target_velocity, rate * delta)

	# 5. 应用速度
	character.set_character_velocity(Vector2(_current_velocity.x, 0))

	# 6. 朝向跟随移动方向
	if abs(_current_velocity.x) > 1.0:
		character.facing_direction = signi(int(_current_velocity.x))

func _exit() -> void:
	super()
	_current_velocity = Vector2.ZERO
	
func _update_animation_parameters() -> void: 
	super()
	character._animation_tree["parameters/Run/TimeScale/scale"] = character.velocity.x / max_speed

#extends BaseState
#class_name PetFollowState
#
#var follow_target:Character = null
#
#func _ready() -> void:
	#super()
	#
#func _enter() -> void:
	#super()
	#if follow_target == null:
		#follow_target = character.follow_target	
		#
	#character.set_character_velocity(Vector2(character.direction_to_target() * 200, 0))
#
#func _physics_update(delta: float) -> void:
	#super(delta)
#
	#character.set_character_velocity(Vector2(
		#move_toward(character.velocity.x, 0 , 5 * delta), 0))
					#
	#if character.distance_to_target() <= character.min_distance:
		#state_machine.change_state(&"IdleState")
		#
	#
#
#func _exit() -> void:
	#super()
		
