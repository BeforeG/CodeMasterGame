extends PlayerState
class_name PlayerSkillState

var _combat_data:CombatData          #传入的攻击数据
var _in_recovery:bool = false       #能否取消当前攻击 由动画帧回调函数控制
var _combo_window_open:bool = false #连击窗口是否打开，由动画帧回调函数控制
var _combo_queued:bool = false      #能否连击，在连击窗口打开后接受输入缓冲

var _total_duration_timer:float = 0.0  #总时长计时器，

var _velocity_duration_timer:float = 0.0 
var _attack_velocity_active: bool = false              # 当前是否处于速度作用阶段（动画事件控制）
var _attack_velocity: Vector2 = Vector2.ZERO    # 缓存的攻击速度向量，进入时算好

var _attack_direction:int = 1 #攻击方向 这是个中间临时保存数据的变量

var state_timeout:bool = false #提供给animationTree，用作技能持续时间结束进入到后摇的判断

##########################################################################
var allowed_exit_frame:int = 7     #允许退出的帧数 

##设置攻击数据
func setup(data: CombatData):
	_combat_data = data
	allowed_exit_frame = _combat_data.exit_frame
	
func _ready() -> void:
	super()
	
func _enter() -> void:
	super()
	player.movement.reset()
	player.movement.affected_by_gravity = false #默认先关闭重力

	if not _combat_data.keep_velocity:
		player.movement.set_controlled_movement(Vector2.ZERO)#默认关闭速度
	
	_in_recovery = false
	_combo_queued = false
	_attack_velocity_active = false                        # 等待动画事件激活
	_total_duration_timer = _combat_data.total_duration
	state_timeout = false
	
	_attack_direction = 1 if player.direction >0 else -1  if player.direction != 0 else player.facing_direction
	_attack_velocity = Vector2(
		_combat_data.attack_velocity.x * _attack_direction,
		_combat_data.attack_velocity.y
	)
	
	#如果技能的持续时间大于0，设置计时器
	if _combat_data.velocity_duration > 0:
		_velocity_duration_timer = _combat_data.velocity_duration
		on_anim_event("velocity_end")
	
	if _combat_data.cooldown_after_release:
		#进入攻击状态时开始冷却
		#TODO 2个冲刺特殊处理
		if(_combat_data.id == &"Dash" or _combat_data.id == &"BackDash"):
			SkillSystem.start_timer(&"Dash")
			SkillSystem.start_timer(&"BackDash")
		else:
			SkillSystem.start_timer(_combat_data.id)	
	
	player.play_animation(_combat_data.anim_name)
	#player.combat_started.emit(data)

func _physics_update(delta: float) -> void:
	#print(player.velocity)
	super(delta)
	if not is_active: return #检查super()后是否切换了状态
	
	if not state_timeout:
		_total_duration_timer -= delta
		#print(_total_duration_timer)
		if _total_duration_timer <= 0: 
			state_timeout = true #设置状态位 让animationTree自己判断跳转动画
	
	if _attack_velocity_active and _combat_data.velocity_duration > 0:
		_velocity_duration_timer -= delta
		if _velocity_duration_timer <= 0:
			on_anim_event("velocity_end")
			
	# combo检测 在连击窗口打开期间按键都缓冲处理
	if _combo_window_open and not _combat_data.combo_chain.is_empty():
		if player.attack_pressed or player.heavy_attack_pressed:
			_combo_queued = true

	# 后摇阶段：处理取消
	if _in_recovery:
		if _try_cancel(): return
			
	if animation_finished:
		if player.is_on_floor():
			state_machine.change_state(&"GroundState")
		else:
			state_machine.change_state(&"FallState")
	

func _exit() -> void:
	super()
	_in_recovery = false
	_combo_queued = false
	_attack_velocity_active = false
	_total_duration_timer = 0
	_velocity_duration_timer = 0
	state_timeout = false
	
	player.movement.reset()
	if not _combat_data.cooldown_after_release:
		#进入攻击状态时开始冷却
		SkillSystem.start_timer(_combat_data.id)

#处理取消
func _try_cancel() -> bool:
	# 连击优先
	if _combo_queued and not _combat_data.combo_chain.is_empty():
		var next_id:String
		if _combat_data.combo_chain.size() > 1: #数组大于1时，第一个配置地面后续，第二个配置空中攻击	
			next_id = _combat_data.combo_chain[0] if player.is_on_floor() else _combat_data.combo_chain[1]
		else:
			next_id = _combat_data.combo_chain[0]
			
		# 连击冷却检查
		if SkillSystem.can_use(next_id):
			state_machine.change_state(&"Attack/" + next_id)
			return true
		
	#翻滚状态如果检测到按键直接进入Run状态	
	if state_machine.current_state.name == &"Attack/Roll":
		state_machine.change_state(&"RunState")
		return true

	# 遍历取消规则
	for rule in _combat_data.cancel_rules:
		if rule.can_cancel(player, self):
			state_machine.change_state(rule.target_state)
			return true
			
	return false
	
# ===== 动画事件回调（由 Call Method Track 触发）=====
func on_anim_event(event_name: String) -> void:
	#print(event_name)
	match event_name:
		"active":
			#player.combat_active.emit(data)
			pass
		"combo_open":
			_combo_window_open = true
		"combo_close":
			_combo_window_open = false
		"velocity_start":
			_attack_velocity_active = true
			if _combat_data.keep_velocity:
				#player.set_character_velocity(_attack_velocity + player.velocity, _combat_data.flip_based_on_velocity)
				player.movement.add_force(_attack_velocity)
			else:
				#player.set_character_velocity(_attack_velocity, _combat_data.flip_based_on_velocity)
				player.movement.set_controlled_movement(_attack_velocity)
			player.movement.affected_by_gravity = _combat_data.allow_gravity
		"velocity_end":
			_attack_velocity_active = false
			#player.set_character_velocity(Vector2.ZERO)
			player.movement.set_controlled_movement(Vector2.ZERO)
			player.movement.affected_by_gravity = false #关闭重力
		"recovery":
			_in_recovery = true
			#player.combat_recovery.emit(data)
		"vfx":
			#player.combat_vfx.emit(data)
			pass
		"sfx":
			#player.combat_sfx.emit(data)
			pass
		"end":
			animation_finished = true
