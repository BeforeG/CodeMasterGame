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

# 角色状态
#var can_double_jump:bool = true #TODO 连跳
var jump_pressed:bool = false
var dash_pressed:bool = false
var down_pressed:bool = false
var up_pressed:bool = false
var attack_pressed:bool = false
var heavy_attack_pressed:bool = false
var block_pressed:bool = false
#var counter_attack_pressed:bool = false

var coyote_timer:float = 0.0                    #土狼时间计时器
var jump_buffer_timer:float = 0.0               #跳跃缓冲计时器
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

var faction:Enums.Faction = Enums.Faction.Player

@onready var collision:CollisionShape2D = %CollisionShape2D

@onready var wall_raycast_face:RayCast2D = %WallRaycastFace
@onready var wall_raycast_back:RayCast2D = %WallRaycastBack

@onready var animation_player:AnimationPlayer = $AnimationPlayer
@onready var catch_shape_cast: ShapeCast2D = %CatchShapeCast
@onready var skills: Node2D = %Skills

#const ATTACK_DATA_LIST := [
	#preload("uid://dis5b0t141cas"), #DEFAULT_COMBO_1
	#preload("uid://cnys34sn7aqnu"), #DEFAULT_COMBO_2
	#preload("uid://wkx7ceojpo5w"),  #DEFAULT_COMBO_3 
	#preload("uid://chsgxt07oyfri"), #DEFAULT_COMBO_4 
	#
	#preload("uid://rej6acmxionv"),  #ROLL 
	#preload("uid://buvwuc0u55j77"), #STING
	#
	#preload("uid://c4bpjwcu1j18e"), #AERIAL_COMBO_1
	#preload("uid://uq38728nupae"),  #AERIAL_COMBO_2
	#preload("uid://da77vh5oho5ln"), #AERIAL_COMBO_3
	#preload("uid://co5u5yi57i8ik"), #AERIAL_COMBO_4
	#
	#preload("uid://dbdx2orj5n1dg"), #LAND_STRIKE
	##preload("uid://27jqpf7mc4yq"), #UPPERCUT	
#]

const Skill_Data_List:Array[SkillData] = [
	preload("uid://dc6x2nc5dx0tt"), #default_combo_1.tres
	]

func _ready() -> void:
	center = %Center
	EventBus.dialog_start.connect(on_dialog_start)
	
	state_machine.register(&"GroundState", PlayerGroundState.new(), self)
	state_machine.register(&"FallState", PlayerFallState.new(), self)
	state_machine.register(&"JumpState", PlayerJumpState.new(), self)
	state_machine.register(&"WallSlideState", PlayerWallSlideState.new(), self)
	state_machine.register(&"ClimbShortState", PlayerClimbShortState.new(), self)
	state_machine.register(&"ClimbHighState", PlayerClimbHighState.new(), self)
		
	for skill_data in  Skill_Data_List:
		var skill_node2d:Node2D = Global.Skill.instantiate()
		skill_node2d.name = skill_data.id
		var area_of_effect := skill_node2d.get_node_or_null("AreaOfEffect") as AreaOfEffect
		area_of_effect.set_data(skill_data.area_of_effect_data)
		area_of_effect.set_hit_dealer(self)
		skills.add_child(skill_node2d)
		
		var state := PlayerSkillState.new()	
		state_machine.register(&"Skill/" + skill_data.id, state, self)
		state.set_data(skill_data)
		#SkillSystem.register(skill_data)
		
	super()

func _physics_process(delta: float) -> void:
	# 更新player特有的计数器
	_update_timer(delta)
	super(delta)

func restore() -> void:
	coyote_timer = 0.0                     #土狼时间计时器
	jump_buffer_timer = 0.0                #跳跃缓冲计时器
	since_wall_cling_timer = 0.0           #贴墙计时器  
	last_hit_dealt_timer = 0               #上一次处理伤害计时器

	near_wall = false                      #是否靠近墙
	touching_wall = false                  #是否贴近墙
	nearby_wall_position = Vector2.ZERO    #贴近墙的坐标
	
	jump_pressed = false
	dash_pressed = false
	down_pressed = false
	up_pressed = false
	attack_pressed = false
	heavy_attack_pressed = false
	block_pressed = false
	
	#facing_direction = 1                 # 朝向
	direction = 0                         # 水平方向向量
	movement.reset()
	
	play_animation(&"Ground")
	
func _update_timer(delta: float) -> void:
	# 1. 更新土狼计时器
	if is_on_floor():
		coyote_timer = coyote_time
	else:
		coyote_timer = max(coyote_timer - delta, 0.0)

	# 2. 更新跳跃缓冲计时器
	if jump_pressed:
		jump_buffer_timer = jump_buffer_time
		jump_pressed = false #消耗掉跳跃输入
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

#将角色贴近墙
func stick_to_nearby_wall() -> void:
	if (facing_direction > 0 and nearby_wall_position.x < global_position.x) or \
	   (facing_direction < 0 and nearby_wall_position.x > global_position.x):
		flip()
	global_position.x = nearby_wall_position.x - facing_direction * 9.0 

#检测是否朝向node2D
func is_facing_node2D(node_2d:Node2D) -> bool:
	return is_facing_point(node_2d.global_position)
#检测是否朝向墙	
func is_facing_wall() -> bool:
	if nearby_wall_position == Vector2.INF: 
		return false
	else:	
		return is_facing_point(nearby_wall_position)
#检测是否朝向一个坐标点
func is_facing_point(point:Vector2) -> bool:
	if global_position.x < point.x and facing_direction > 0 or \
	   global_position.x > point.x and facing_direction < 0:
		return true
	return false
	

#可以跳跃	
func can_jump() -> bool:
	return is_on_floor() or coyote_timer > 0
#想要跳跃
func wants_to_jump() -> bool:
	return jump_buffer_timer > 0

#获取当前动画播放到哪一帧，目前是给动画流转判断条件用的
func get_current_animation_frame(anim_name:String) -> int:
	var current_pos:float = _animation_state_machine.get_current_play_position()
	var animation:Animation = animation_player.get_animation(anim_name)
	var step:float = animation.step  # 动画的步长（帧间隔）
	if step > 0:
		# 计算最近的一帧
		return round(current_pos / step)
	return 0			
	
func _input(event: InputEvent) -> void:
	direction = Input.get_axis(&"Left", &"Right")
	if event.is_action_pressed(&"Jump"):
		jump_pressed = true
	if event.is_action_pressed(&"Dash"):
		dash_pressed = true	
	if event.is_action_pressed(&"Attack"):
		attack_pressed = true
	if event.is_action_pressed(&"Block"):
		block_pressed = true	
	if event.is_action_pressed(&"Down"):
		down_pressed = true
	if event.is_action_pressed(&"Up"):
		up_pressed = true	
		
	if event.is_action_released(&"Jump"):
		jump_pressed = false
	if event.is_action_released(&"Dash"):
		dash_pressed = false	
	if event.is_action_released(&"Attack"):
		attack_pressed = false
	if event.is_action_released(&"Block"):
		block_pressed = false	
	if event.is_action_released(&"Down"):
		down_pressed = false
	if event.is_action_released(&"Up"):
		up_pressed = false	
			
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
	
func face(inverse:bool = false) -> void:
	var flag:bool = not is_zero_approx(direction) and \
					((direction > 0 && facing_direction < 0) or (direction < 0 && facing_direction > 0))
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
	var vec2:Vector2 = collider2D.center.global_position + \
					   Vector2(-facing_direction * 10, 0)

	var vec3:Vector2 = vec2 - center.global_position + Vector2(0, 6)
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
		if vec3.y < 0: vec3.y *= 0.2
		else: vec3.y *= 0.6	
		if vec3.y > 0 and vec3.y < 8.0: vec3.y = 0
		elif vec3.y < 0	and vec3.y > -4.0: vec3.y = 0
	
	movement.set_position(global_position + vec3)
	catch_shape_cast.enabled = false
	catch_shape_cast.visible = false
	#((CharacterMovementCustom)base.Movement).CatchupRemaining = vector3; #TODO
	
func deal_hit(hit:Hit, target:Node2D) -> Enums.HitResult:
	#print_debug(hit, target)
	#if (LevelManager.DBG_OverrideDamage > 0) #TODO
	#{
		#hit.damage = LevelManager.DBG_OverrideDamage;
	#}
	
	var hit_result:Enums.HitResult = super(hit, target)
	if hit_result != Enums.HitResult.Success: return hit_result
	#print_debug("last_hit_dealt_timer:",last_hit_dealt_timer)
	var num:bool = (last_hit_dealt_timer < 1)
	var flag:bool = (last_hit_dealt_timer < 4)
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
