extends EnemyState
class_name EnemyBattleState

var target:Player = null
var last_time_was_in_battle:float = 0
var lastTimeAttacked:float = INF

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()
	if target == null:
		target = enemy.get_target_reference()
	
	#逻辑写在这里是因为每次attack切换回来都要进入enter
	if _distance_to_player() < enemy.min_retret_distance: #当前距离小于后撤距离
		enemy.set_character_velocity(Vector2(
			-_direction_to_target() * enemy.retret_velocity.x,
			- enemy.retret_velocity.y
		),false)
		pass	
	enemy.play_animation(&"Battle")
	print("EnemyBattleState_enter()", enemy.velocity)

func _physics_update(delta: float) -> void:
	print("EnemyBattleState__physics_update(1)", enemy.velocity)
	super(delta)
	if not is_active: return #检查super()后是否切换了状态
	print("EnemyBattleState__physics_update(2)", enemy.velocity)
	if enemy.target_detection(): #当前帧还能检测到target 就更新battletime
		_update_battle_time() #TODO 更新时间函数可以修改一下 用delta能不能行
	if _battle_time_is_over():   #超过持续时长就切换状态
		state_machine.change_state(&"IdleState")
		return
	print("EnemyBattleState__physics_update(3)", enemy.velocity)	
	if (enemy.target_detection() #能检测到目标
	   && (abs(enemy.global_position.x - target.global_position.x) < enemy.attack_distance)#进入到攻击范围
	   ): 
		enemy.direction = 0 #停止移动
		enemy.set_character_velocity(Vector2(0, enemy.velocity.y))
		state_machine.change_state(&"AttackState")
	else:
		enemy.direction = _direction_to_target()
		enemy.set_character_velocity(Vector2(
			enemy.direction * enemy.battle_move_speed,
			enemy.velocity.y
		))	
		print("EnemyBattleState__physics_update(4)", enemy.velocity)
func _exit() -> void:
	super()

## override
func _update_animation_parameters() -> void: 
	super()
	enemy._animation_tree["parameters/Battle/direction/blend_position"] = abs(enemy.direction)
	enemy._animation_tree["parameters/Battle/TimeScale/scale"] = enemy.battle_move_speed / enemy.speed

#更新battle time
func _update_battle_time() -> void:	
	last_time_was_in_battle = Time.get_ticks_msec()#获取当前系统微秒时间
	
#当前帧时间距离上次battle time 的时间差 是否已经超过 设定的最大时长
func _battle_time_is_over() -> bool:
	return Time.get_ticks_msec() - last_time_was_in_battle > enemy.battle_time_duration * 1000

#根据目标位置计算方向
func _direction_to_target() -> int:
	if target == null:
		return 0;
	else:
		return 1 if target.global_position.x > enemy.global_position.x else -1
		
#根据目标位置计算距离
func _distance_to_player() -> float:
	if target == null:
		return INF #返回正无穷
	else:
		return abs(target.global_position.x - enemy.global_position.x)
		
		
