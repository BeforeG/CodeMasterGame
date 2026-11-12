extends Character
class_name Player

# 角色参数设置
# 基础移动参数
@export_group("控制参数")
@export var jump_force: float = -172.0        #基础起跳速度
@export var wall_slide_speed:float = 110.0    #墙上下滑速度

@export var coyote_time:float = 0.15          #土狼时间窗口
@export var jump_buffer_time:float = 0.15     #跳跃缓冲

@export_group("攻击参数") 
@export var counter_attack_duration:float = 0.2  #弹反状态持续时间

var coyote_timer:float = 0.0                    #土狼时间计时器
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

var shadow: NinePatchRect
var original_shadow_position:Vector2
var original_shadow_size:Vector2

@onready var collision:CollisionShape2D = %CollisionShape2D

@onready var wall_raycast_face:RayCast2D = %WallRaycastFace
@onready var wall_raycast_back:RayCast2D = %WallRaycastBack
@onready var shadow_raycast: RayCast2D = %ShadowRaycast

@onready var catch_shape_cast: ShapeCast2D = %CatchShapeCast
@onready var skills: Node2D = %Skills

const Skill_Data_List:Array[SkillData] = [
	preload("uid://dc6x2nc5dx0tt"), #default_combo_1.tres
	preload("uid://046tixsa2iy5"),  #default_combo_2.tres	
	preload("uid://dbaxvbr4i6bmj"), #default_combo_3.tres
	preload("uid://d2lcdxji72orl"), #default_combo_4.tres
		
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
		#SkillSystem.register(skill_data)
		
	super()
	#测试状态机所有transition的函数()

func _physics_process(delta: float) -> void:
	direction = InputProvider.horizontal.analog_value
	_update_shadow()
	super(delta)

func restore() -> void:
	coyote_timer = 0.0                     #土狼时间计时器
	since_wall_cling_timer = 0.0           #贴墙计时器  
	last_hit_dealt_timer = 0               #上一次处理伤害计时器

	near_wall = false                      #是否靠近墙
	touching_wall = false                  #是否贴近墙
	nearby_wall_position = Vector2.ZERO    #贴近墙的坐标

	#facing_direction = 1                 # 朝向
	direction = 0                         # 水平方向向量
	movement.reset()
	
	play_animation(&"Ground")
	
	InputProvider.reset_axes()
	
func _update_timer(delta: float) -> void:
	super(delta)
	# 1. 更新土狼计时器
	if is_on_floor():
		coyote_timer = coyote_time
	else:
		coyote_timer = max(coyote_timer - delta, 0.0)
		
	# 2. 跳跃缓冲：输入源改为 just_became_pressed()
	if InputProvider.jump.just_became_pressed():
		jump_buffer_timer = jump_buffer_time
	else:
		jump_buffer_timer = max(jump_buffer_timer - delta, 0.0)
	
	# 3. 更新贴墙计时器		
	since_wall_cling_timer += delta
	# 4. 更新伤害处理计时器
	last_hit_dealt_timer += 1
	# 5. 完美格挡计时器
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
	return is_on_floor() or coyote_timer > 0
## 想要跳跃
func wants_to_jump() -> bool:
	return jump_buffer_timer > 0

## 获取当前动画播放到哪一帧，目前是给动画流转判断条件用的
func get_current_animation_frame(anim_name:String) -> int:
	var current_pos:float = _animation_state_machine.get_current_play_position()
	var animation:Animation = animation_player.get_animation(anim_name)
	var step:float = animation.step  # 动画的步长（帧间隔）
	if step > 0:
		# 计算最近的一帧
		return round(current_pos / step)
	return 0			

## 获取动画的总长度
func get_animation_length(anim_name:String) -> float:
	var animation:Animation = animation_player.get_animation(anim_name)
	if animation and animation.loop_mode == Animation.LoopMode.LOOP_NONE:
		return animation.length
	else:
		return 0
					
#override	
#根据速度方向和sprite朝向更新人物方向，在调用之前必须先更新速度
func _update_facing_direction() -> void:
	if signf(velocity.x) != 0:
		if(velocity.x > 0 && facing_direction < 0) || (velocity.x < 0 && facing_direction > 0):
			flip()
		
func flip() -> void:
	_sprite.scale.x *= -1
	_sprite.offset.x *= -1
	facing_direction *= -1
	collision.position.x *= -1
	wall_raycast_face.target_position.x *= -1
	wall_raycast_back.target_position.x *= -1
	skills.scale.x *= -1
	shadow.scale.x *= -1
	
func face(inverse:bool = false) -> void:
	var flag:bool = not is_zero_approx(direction) \
					and ((direction > 0 && facing_direction < 0) or (direction < 0 && facing_direction > 0))
	if inverse:flag = not flag
	if flag:flip()
	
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
	
	movement.set_position(global_position + vec3)
	catch_shape_cast.enabled = false
	catch_shape_cast.visible = false
	
	if Global.AreaOfEffect_Debug:
		var debug_line := Line2D.new()
		debug_line.add_point(center.global_position)             # 起点
		debug_line.add_point(center.global_position + vec3)      # 终点
		debug_line.default_color = Color.MAGENTA                 # 品红色
		debug_line.width = 2.0                                   # 线宽，可根据需要调整
		# 把线添加到场景中（挂载到当前场景的根节点，确保它不会被角色的移动带跑）
		get_tree().current_scene.add_child(debug_line)
		# 创建一个 0.5 秒的定时器，时间到了就自动销毁这条线
		get_tree().create_timer(0.5).timeout.connect(debug_line.queue_free)
	
	#((CharacterMovementCustom)base.Movement).CatchupRemaining = vector3; #TODO
	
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

# =========================================================
# 信号回调
# =========================================================
func on_dialog_start(_player: Node2D, npc: Node2D) -> void:
	if (npc.global_position.x < global_position.x and facing_direction > 0) \
	or (npc.global_position.x > global_position.x and facing_direction < 0):
		flip()	
		
		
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
