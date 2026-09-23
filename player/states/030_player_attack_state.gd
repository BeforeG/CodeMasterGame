extends PlayerState
class_name PlayerAttackState

var combo_index: = 1 #攻击动画索引
var combo_limit: = 3 #最大连击数
var attack_direction:int = 1 #攻击方向 这是个中间临时保存数据的变量
var attack_velocity_timer: = 0.0 #攻击速度保持计时器
var combo_attack_queued: = false #记录攻击动作未结束，连续按下攻击
func _ready() -> void:
	super()
	
func _enter() -> void:
	super()
	#攻击动画索引检查
	if (combo_index > combo_limit) || not player.can_combo():
		combo_index = 1
		
	#根据控制按键更新攻击方向 值1 if 条件 else 值2
	attack_direction = floori(player.direction) if player.direction != 0 else player.facing_direction
	#设置攻击初始速度向量
	player.set_character_velocity(Vector2(
		player.attack_velocity[combo_index - 1].x * attack_direction,
		-player.attack_velocity[combo_index - 1].y
	))

	#初始攻击速度保持时间   
	attack_velocity_timer = player.attack_velocity_duration;
	
	# 构造 DamageInfo 并设置给 Hitbox
	var info := DamageInfo.new()
	info.amount = combo_index
	player.hit_box.set_damage_info(info)
	
	player.play_animation(&"Attack_" + str(combo_index));
	
func _physics_update(delta: float) -> void:
	super(delta)
	if not is_active: return #检查super()后是否切换了状态
	
	attack_velocity_timer -= delta
	if attack_velocity_timer < 0: #计时器小于0设置水平速度=0
		player.set_character_velocity(Vector2(0, player.velocity.y))
	
	if player.attack_pressed && combo_index < combo_limit:
		combo_attack_queued = true
	if animation_finished:
		if combo_attack_queued:
			player.change_state_delay(&"AttackState")
		else:
			state_machine.change_state(&"IdleState")

	
func _exit() -> void:
	super()
	combo_attack_queued = false
	combo_index += 1
	player.combo_reset_timer = player.combo_reset_time #重置连击时间
