extends Character
class_name Player

## 信号
#public UltEvent onInitiateCheckPointActivation;
## 完美格挡
signal did_perfect_block(hit:Hit)
#public HitEvent onDidPerfectBlock;
## 未完美格挡
signal did_non_perfect_block(hit:Hit)
#public HitEvent onDidNonPerfectBlock;
## 闪避
signal dodged
#public UltEvent onDodged;
## 重晕
signal heavy_stunned
#public UltEvent onHeavyStunned;

#public UltEvent onWallCling;

# 角色参数设置
# 基础移动参数
@export_group("控制参数")
@export var jump_force: float = -172.0        #基础起跳速度
@export var wall_slide_speed:float = 110.0    #墙上下滑速度

@export var coyote_time:float = 0.15          #土狼时间窗口
@export var jump_buffer_time:float = 0.15     #跳跃缓冲

@export_group("攻击参数") 
@export var counter_attack_duration:float = 0.2  #弹反状态持续时间

## 计时器
var jump_buffer_timer: float = 0.0              #跳跃缓冲计时器
var since_wall_cling_timer:float = 0.0          #贴墙计时器  
var last_hit_dealt_timer:int = 0                #处理伤害计时器 
var last_perfect_block_timer:float = 0.0        #完美格挡计时器

#var dash_cooldown_timer:float = 0.0            #冲刺冷却计时器 状态机负责重置
#var wall_jump_cooldown_timer:float = 0.0       #离墙锁定输入计时器 状态机负责重置

var near_wall:bool = false                      #是否靠近墙
var touching_wall:bool = false                  #是否贴近墙
var nearby_wall_position:Vector2 = Vector2.INF  #贴近墙的坐标

var climb_area:ClimbArea = null                 #当前可攀爬区域

var has_weapon:bool = true                      #是否持有武器
var no_y_catchup:bool = false                    #不检测Y轴敌方碰撞体

## shadow
var shadow: NinePatchRect
var original_shadow_position:Vector2
var original_shadow_size:Vector2

## 格挡相关参数
## 完美弹反窗口是否打开
var is_perfect_block_window:bool = false
## 普通格挡窗口是否打开
var is_block_window:bool = false
## 刚刚完美格挡
var is_just_performed_perfect_block:bool = false
## 最近一次完美格挡时间
var last_perfect_block_time:float = 0
## 
var _perfect_block_window_generation:int = 0

## 闪避几率
var dodge_chance:int:
	get:
		return 20 if is_on_floor() else 40
	
## 属性组件
## 怒气属性组件
var rage:Rage

var fury:Fury

@onready var wall_raycast_face:RayCast2D = %WallRaycastFace
@onready var wall_raycast_back:RayCast2D = %WallRaycastBack
@onready var shadow_raycast: RayCast2D = %ShadowRaycast

@onready var catch_shape_cast: ShapeCast2D = %CatchShapeCast
@onready var skills: Node2D = %Skills
@onready var vfx: Node2D = %VFX

const Skill_Data_List:Array[SkillData] = [
	preload("uid://dc6x2nc5dx0tt"),  #default_combo_1.tres
	preload("uid://046tixsa2iy5"),   #default_combo_2.tres	
	preload("uid://dbaxvbr4i6bmj"),  #default_combo_3.tres
	preload("uid://d2lcdxji72orl"),  #default_combo_4.tres
	#preload("uid://d15p3p3matdur"), #aerial_combo_1.tres
	#preload("uid://dgu6do3xkytx6"), #aerial_combo_2.tres
	#preload("uid://dvkvv4ut1ww6a"), #aerial_combo_3.tres
	#preload("uid://8fydkguq76dn"),  #aerial_combo_4.tres
				
	preload("uid://bd870pbb5gshd"),  #block.tres
	preload("uid://cg6kcdtuwupof"),  #block_perfect.tres
	
]

func _ready() -> void:	
	center = %Center
	faction = Enums.Faction.Player
	EventBus.dialog_start.connect(on_dialog_start)
	
	state_machine.register(&"GroundState", PlayerGroundState.new(), self)
	state_machine.register(&"FallState", PlayerFallState.new(), self)
	state_machine.register(&"JumpState", PlayerJumpState.new(), self)
	state_machine.register(&"WallSlideState", PlayerWallSlideState.new(), self)
	state_machine.register(&"ClimbShortState", PlayerClimbShortState.new(), self)
	state_machine.register(&"ClimbHighState", PlayerClimbHighState.new(), self)
		
	for skill_data in Skill_Data_List:
		if skill_data.area_of_effect_data and skill_data.hit_data:
			var skill_node2d:Node2D = Global.Skill.instantiate()
			skill_node2d.name = skill_data.id
			
			var area_of_effect := skill_node2d.get_node_or_null("AreaOfEffect") as AreaOfEffect
			area_of_effect.set_data(skill_data.area_of_effect_data)
			area_of_effect.hit.set_data(skill_data.hit_data)
			area_of_effect.set_hit_dealer(self)
			skills.add_child(skill_node2d)
		
		var state := PlayerSkillState.new()	
		state_machine.register(skill_data.id, state, self)
		state.set_data(skill_data)
		
	if not rage:
		rage = Rage.new()
		rage.name = &"Rage"
		rage.max_value = 100
		rage.start()
		add_child(rage)
	
	if not fury:
		fury = Fury.new()
		fury.name = &"Fury"
		fury.max_value = 100
		fury.start()
		add_child(fury)
		
	super()
	#测试状态机所有transition的函数()

func _physics_process(delta: float) -> void:
	direction = InputProvider.horizontal.analog_value
	if shadow: _update_shadow()
	super(delta)

func restore() -> void:
	since_wall_cling_timer = 0.0           #贴墙计时器  
	last_hit_dealt_timer = 0               #上一次处理伤害计时器

	near_wall = false                      #是否靠近墙
	touching_wall = false                  #是否贴近墙
	nearby_wall_position = Vector2.ZERO    #贴近墙的坐标

	direction = 0                         # 水平方向向量
	movement.reset()
	InputProvider.reset_axes()
	
	play_animation(&"Ground")
	
func _update_timer(delta: float) -> void:
	super(delta)
		
	# 1. 跳跃缓冲：输入源改为 just_became_pressed()
	if InputProvider.jump.just_became_pressed():
		jump_buffer_timer = jump_buffer_time
	else:
		jump_buffer_timer = max(jump_buffer_timer - delta, 0.0)
	
	# 2. 更新贴墙计时器		
	since_wall_cling_timer += delta
	# 3. 更新伤害处理计时器
	last_hit_dealt_timer += 1
	# 4. 完美格挡计时器
	last_perfect_block_timer += delta
			
#是否可以冲刺
func can_dash() -> bool:
	#return ((dash_cooldown_timer <= 0.0) 
		#and (not wall_detected) 
		#and (not state_machine.current_state.name == "DashState"))
	return (not touching_wall 
		#and (not state_machine.current_state.name == &"WallJumpState")
		and (not state_machine.current_state.name == &"Attack/Dash")
		and (not state_machine.current_state.name == &"Attack/Roll")
		)

## 将角色贴近墙
func stick_to_nearby_wall() -> void:
	if (facing_direction > 0 and nearby_wall_position.x < global_position.x) \
	   or (facing_direction < 0 and nearby_wall_position.x > global_position.x):
		flip()
	global_position.x = nearby_wall_position.x - facing_direction * 9.0 

## 更新shadow
func _update_shadow() -> void:
	if not is_on_floor() and shadow_raycast.is_colliding():
		var hit_point = shadow_raycast.get_collision_point()
		shadow.global_position.x = global_position.x + facing_direction * original_shadow_position.x 
		shadow.global_position.y = floor(hit_point.y) + original_shadow_position.y
		shadow.visible = true
	elif is_on_floor():
		shadow.global_position.x = global_position.x + facing_direction * original_shadow_position.x 
		shadow.global_position.y = floor(global_position.y) + original_shadow_position.y
		shadow.visible = true
	else:
		shadow.visible = false

## 检测是否朝向墙	
func is_facing_wall() -> bool:
	if nearby_wall_position == Vector2.INF: 
		return false
	else:	
		return is_facing_point(nearby_wall_position)
	
## 可以跳跃	
func can_jump() -> bool:
	return is_on_floor() or movement.time_mid_air <= coyote_time
## 想要跳跃
func wants_to_jump() -> bool:
	return jump_buffer_timer > 0

#override		
func flip() -> void:
	_sprite.scale.x *= -1
	_sprite.offset.x *= -1 ### TODO ????? enemy不能翻转，为什么player可以翻转
	facing_direction *= -1
	collision.position.x *= -1
	wall_raycast_face.target_position.x *= -1
	wall_raycast_back.target_position.x *= -1
	skills.scale.x *= -1
	vfx.scale.x *= -1
	if shadow: shadow.scale.x *= -1
	

#region	攻击相关函数	
func catchup(start_distance:float, end_distance:float) -> void:
	catch_shape_cast.enabled = true
	catch_shape_cast.visible = true
	catch_shape_cast.position = center.position + facing_direction * Vector2(end_distance * 0.5, 0)
	catch_shape_cast.shape.size = Vector2(end_distance, 60)
	catch_shape_cast.force_shapecast_update()
	if not catch_shape_cast.is_colliding():
		catch_shape_cast.enabled = false
		catch_shape_cast.visible = false
		return
	var num2:float = INF
	var collider2D:Character = null
	for i in catch_shape_cast.get_collision_count():
		var collider:Character = catch_shape_cast.get_collider(i)
		var num3:float = absf(collider.center.global_position.x - center.global_position.x)
		if num3 <= num2:
			num2 = num3
			collider2D = collider
	if not collider2D:
		catch_shape_cast.enabled = false
		catch_shape_cast.visible = false
		return
	var vec2:Vector2 = collider2D.center.global_position + Vector2(-facing_direction * 10, 0)
					   
	var vec3:Vector2 = vec2 - center.global_position + Vector2(0, -6)
	var num4:float = start_distance - 5.0
	if vec3.x > 0:
		vec3.x -= num4
		if vec3.x < 0: vec3.x = 0
	else:
		vec3.x += num4
		if vec3.x > 0: vec3.x = 0
	if is_on_floor() or no_y_catchup:
		vec3.y = 0
	else:
		vec3.y = maxf(12.0, vec3.y - 15.0) if vec3.y > 12.0 else minf(12.0, vec3.y + 15.0)
		var num5:float = lerpf(1, 0.75, movement.time_mid_air * 0.1)
		vec3.y *= num5
		# 原代码
		# if vec3.y < 0: vec3.y *= 0.2
		# else: vec3.y *= 0.6	
		# 修改为：
		if vec3.y < 0: vec3.y *= 0.6  # Godot 中 < 0 代表目标在上方，对应原 Unity 的向上 0.6 倍
		else: vec3.y *= 0.2  # Godot 中 > 0 代表目标在下方，对应原 Unity 的向下 0.2 倍
		# 原代码
		# if vec3.y > 0 and vec3.y < 8.0: vec3.y = 0
		# elif vec3.y < 0 and vec3.y > -4.0: vec3.y = 0
		# 修改为：
		if vec3.y < 0 and vec3.y > -8.0: 
			vec3.y = 0  # 目标在正上方且差距小于 8 像素时清零
		elif vec3.y > 0 and vec3.y < 4.0: 
			vec3.y = 0  # 目标在正下方且差距小于 4 像素时清零	
				
	catch_shape_cast.enabled = false
	catch_shape_cast.visible = false
	movement.catchup_remaining = vec3

	
func deal_hit(hit:Hit, _target:Node2D) -> Enums.HitResult:
	#print_debug(hit, target)
	#if (LevelManager.DBG_OverrideDamage > 0) #TODO
	#{
		#hit.damage = LevelManager.DBG_OverrideDamage;
	#}
	
	var hit_result:Enums.HitResult = super(hit, _target)
	if hit_result != Enums.HitResult.Success: return hit_result
	#print_debug("last_hit_dealt_timer:",last_hit_dealt_timer)
	var num:bool = (last_hit_dealt_timer < 1)
	var _flag:bool = (last_hit_dealt_timer < 4)
	if not num and (not hit.is_projectile and hit.damage >= 2):
		TimeManager.freeze_ticks((clampf(hit.damage, 5.0, 20.0) + 5.0) * 0.1)
		last_hit_dealt_timer = 0
	##TODO TODO 
	if hit.damage >= 3:
		if hit.damage < 7:
			pass
			#_screenShakeOnHitLow.Play();
		else:
			pass
			#_screenShakeOnHitMedium.Play()
	return hit_result
	#

	#if (!hit.IsProjectile || !hit.GetComponent<ProjectileReflectableMod>())
	#{
		#int num2 = (hit.isSpell ? 6 : 3);
		#num2 += (int)((float)hit.damage * 4.68f * (UsePrologueSword ? 1.05f : 1f) * ((!hit.isSpell) ? 1f : (ArtifactInventory.IsActive<ArtifactManaOnSkill>() ? 1.11f : 0.33f)));
		#if (ArtifactInventory.IsActive<ArtifactManaGainIncrease>())
		#{
			#num2 *= 2;
		#}
		#if (flag)
		#{
			#num2 = Mathf.RoundToInt((float)num2 * (hit.isSpell ? 0.22f : 0.33f));
		#}
		#if (!hit.isSpell && ArtifactInventory.IsActive<ArtifactRampingSpellDamage>())
		#{
			#num2 /= 2;
		#}
		#_rage.Restore(num2);
	#}
	#int damage = hit.damage;
	#if (damage >= 3)
	#{
		#if (damage < 7)
		#{
			#_screenShakeOnHitLow.Play();
		#}
		#else
		#{
			#_screenShakeOnHitMedium.Play();
		#}
	#}
	#EventCenter.Invoke(new PlayerDealtDamageEvent(hit.damage, target.CountAsCharacter, hit));
	#return hitResult;
#}		
#endregion
#region	受击相关函数	

## 主受击函数
func receive_hit(hit:Hit) -> Enums.HitResult:
	if is_dead:
		return Enums.HitResult.Ignored
	if is_perfect_block_window:
		var type:Enums.HitSourceType = hit.hit_source_type
		if type == Enums.HitSourceType.Default or type == Enums.HitSourceType.BypassBlock:
			_perfect_block_success(hit) 
			if last_hit_received != hit:
				return Enums.HitResult.PerfectBlocked
			return Enums.HitResult.Ignored
	if is_just_performed_perfect_block:
		_try_reflect_if_proj(hit)
		return Enums.HitResult.PerfectBlocked
	if dodge_chance > 0 and not is_in_grace_period and randi_range(0, 100) < dodge_chance:
		start_grace_period(0.5)
		dodged.emit()
		return Enums.HitResult.Ignored
	if not is_in_grace_period and is_block_window and hit.hit_source_type == Enums.HitSourceType.Default:
		block_success(hit)
		return Enums.HitResult.Blocked
	var hitResult:Enums.HitResult = super(hit)
	if (not ward or ward.current_value <= 0) and hit.poisonous \
	and hitResult == Enums.HitResult.Success and randf() <= hit.poison_chance:
		poison()
	return hitResult
		
## 完美格挡成功
func _perfect_block_success(hit:Hit) -> void:
	print(name,":>>>>>>>>>>>>>>>>>>>>_perfect_block_success")
	last_perfect_block_time = Time.get_ticks_msec()
	is_perfect_block_window = false
	_perfect_block_window_generation += 1
	var generation:int = _perfect_block_window_generation
	is_just_performed_perfect_block = true
	perfect_block_window_turn_off_after_block(generation)
	if hit.source:
		face_target(hit.source)
	EventBus.player_perfect_blocked.emit()
	did_perfect_block.emit(hit)
	start_grace_period(0.25)
	_try_reflect_if_proj(hit)

func perfect_block_window_turn_off_after_block(generation:int) -> void:
	await get_tree().create_timer(0.25, false).timeout	
	if generation != _perfect_block_window_generation:
		return   
	is_just_performed_perfect_block = false
	
## 尝试反弹投射物
@warning_ignore("unused_parameter")
func _try_reflect_if_proj(hit:Hit) -> void:
	pass
#private void TryReflectIfProj(Hit hit)
#{
	#ProjectileReflectableMod component = hit.GetComponent<ProjectileReflectableMod>();
	#if ((bool)component && hit.Dealer != null)
	#{
		#blockingHit.Target = hit.Dealer;
		#component.Reflect(blockingHit, blockingHit.Target.Center.position - component.transform.position);
	#}
#}

func block_success(hit:Hit) -> void:
	print(name,":block_success")
	last_hit_received = hit
	#if (_resetLastHitReceivedCor != null)
	#{
		#StopCoroutine(_resetLastHitReceivedCor);
	#}
	#_resetLastHitReceivedCor = StartCoroutine(ResetLastHitReceived());
	if hit.hit_source_type != Enums.HitSourceType.Hazard and ArtifactInventory.is_active("ArtifactShieldOnce"):
		var artifact_shield_once:ArtifactShieldOnce = ArtifactInventory.get_artifact_by_id("ShieldOnce")
		if artifact_shield_once.is_ready:
			artifact_shield_once.trigger()
			start_grace_period(grace_period * 0.5)
			return
	#int num = (SkillTree.IsUnlocked("BlockLessMana") ? 75 : 150);
	var num:int = 100
	if ArtifactInventory.is_active("ArtifactImperfectBlockImprove"):
		num += 50
	var num2:int = -1
	if ArtifactInventory.is_active("ArtifactImperfectBlockImprove") and rage.current_value >= num:
		num2 = -2		
	if ArtifactInventory.is_active("ArtifactHealOnBlock"):
		num2 = 0
	if hit.damage + num2 == 1:
		poise.restore(2)
	take_damage(hit, num2)
	if not rage.spend(num) and not is_dead:
		rage.spend(rage.current_value)
		stun(stun_duration * 2)
		apply_knockback(Vector2(
			hit.x_direction * maxf(350.0, absf(hit.knockback.x * 1.3)),
			maxf(100.0, hit.knockback.y * 1.2)
		))
		heavy_stunned.emit()
		
	did_non_perfect_block.emit(hit)

#endregion
#region	信号回调函数
func on_dialog_start(_player: Node2D, npc: Node2D) -> void:
	if (npc.global_position.x < global_position.x and facing_direction > 0) \
	or (npc.global_position.x > global_position.x and facing_direction < 0):
		flip()	
		
#endregion

#region	debug函数	
func 测试状态机所有transition的函数():
	var root = _animation_tree.tree_root
	# 1. 确认根节点是状态机
	if root is AnimationNodeStateMachine:
		var animation_state_machine = root as AnimationNodeStateMachine
		
		# 2. 获取过渡的总数
		var transition_count: int = animation_state_machine.get_transition_count()
		print("找到 %d 个过渡。" % transition_count)
		
		# 3. 遍历所有索引，获取每个过渡资源
		for i in transition_count:
			var transition: AnimationNodeStateMachineTransition = animation_state_machine.get_transition(i)
			var from_state: String = animation_state_machine.get_transition_from(i)
			var to_state: String = animation_state_machine.get_transition_to(i)
			print("过渡 %d: %s -> %s [%s]" % [i, from_state, to_state, transition.advance_expression])
			var	_expression = Expression.new()
			var error: int = _expression.parse(transition.advance_expression)
			if error != OK:		
				#print("error:",_expression.get_error_text())
				pass	
			else:				
				var result = _expression.execute([], self)
				print("result：",result)
			
			
			# 此时 transition 变量就是你要找的 AnimationNodeStateMachineTransition 对象
			# 你可以读取或修改它的属性，例如：
			# print("  高级表达式: ", transition.advance_expression)
	else:
		print("当前 AnimationTree 的根节点不是 AnimationNodeStateMachine。")
#endregion
