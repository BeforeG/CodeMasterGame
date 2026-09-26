extends EnemyState
class_name EnemyBattleState

var target:Player = null
var battle_timer: float = 0
var last_direction :float

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()	
	battle_timer = enemy.battle_time_duration
	last_direction = enemy.direction
	if target == null:
		target = enemy.get_target_reference()
			
	#逻辑写在这里是因为每次attack切换回来都要进入enter
	if _distance_to_player() < enemy.min_retret_distance: #当前距离小于后撤距离
		enemy.set_character_velocity(Vector2(
			-_direction_to_target() * enemy.retret_velocity.x,
			- enemy.retret_velocity.y
		),false)
	enemy.play_animation(&"Battle")

func _physics_update(delta: float) -> void:
	super(delta)
	if not is_active: return #检查super()后是否切换了状态
	battle_timer -= delta
	if enemy.target_detected(): #当前帧还能检测到target 就更新battletime
		battle_timer = enemy.battle_time_duration
	if battle_timer < 0:   #超过持续时长就切换状态
		state_machine.change_state(&"IdleState")
		return
	if(enemy.is_on_floor()): #在地面
		if (enemy.target_detected() #能检测到目标
		&& _distance_to_player() < enemy.attack_distance): #进入到攻击范围
			enemy.direction = 0 #停止移动
			enemy.set_character_velocity(Vector2(0, 0))
			state_machine.change_state(&"AttackState")
		else:
			enemy.direction = _direction_to_target()
			enemy.set_character_velocity(Vector2(
				enemy.direction * enemy.battle_move_speed,
				enemy.velocity.y
			))	
func _exit() -> void:
	super()

## override
func _update_animation_parameters() -> void: 
	super()
	enemy._animation_tree["parameters/Battle/direction/blend_position"] = abs(enemy.direction)
	enemy._animation_tree["parameters/Battle/TimeScale/scale"] = enemy.battle_move_speed / enemy.speed


#根据目标位置计算方向
#func _direction_to_target() -> int:
	#if target == null:
		#return 0;
	#else:
		#return 1 if target.global_position.x > enemy.global_position.x else -1
		
func _direction_to_target() -> float:
	if target == null:
		return 0

	var dx := target.global_position.x - enemy.global_position.x
	if absf(dx) > enemy.min_retret_distance:
		last_direction = signf(dx)
	return last_direction
		
#根据目标位置计算距离
func _distance_to_player() -> float:
	if target == null:
		return INF #返回正无穷
	else:
		return abs(target.global_position.x - enemy.global_position.x)
		
		
