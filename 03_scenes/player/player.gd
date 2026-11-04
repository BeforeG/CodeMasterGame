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
#var dash_cooldown_timer:float = 0.0            #冲刺冷却计时器 状态机负责重置
#var wall_jump_cooldown_timer:float = 0.0       #离墙锁定输入计时器 状态机负责重置

var near_wall:bool = false                      #是否靠近墙
var touching_wall:bool = false                  #是否贴近墙
var nearby_wall_position:Vector2 = Vector2.INF  #贴近墙的坐标

var climb_area:ClimbArea = null                 #当前可攀爬区域

var has_weapon:bool = true                      #是否持有武器
var no_y_catchup:bool = false                    #不检测Y轴敌方碰撞体

@onready var collision:CollisionShape2D = %CollisionShape2D

@onready var wall_raycast_face:RayCast2D = %WallRaycastFace
@onready var wall_raycast_back:RayCast2D = %WallRaycastBack

@onready var weapon_sprite:Sprite2D = $WeaponSprite2D
@onready var animation_player:AnimationPlayer = $AnimationPlayer
@onready var center:Marker2D = %Center
@onready var catch_shape_cast: ShapeCast2D = $CatchShapeCast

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

const Skill_Data_List:Array = [
	preload("uid://dc6x2nc5dx0tt"), #default_combo_1.tres
	]

func _ready() -> void:
	EventBus.dialog_start.connect(on_dialog_start)
	
	state_machine.register(&"GroundState", PlayerGroundState.new(), self)
	#state_machine.register(&"IdleState", PlayerIdleState.new(), self)
	#state_machine.register(&"RunState", PlayerRunState.new(), self)
	state_machine.register(&"FallState", PlayerFallState.new(), self)
	state_machine.register(&"JumpState", PlayerJumpState.new(), self)
	#state_machine.register(&"DashState", PlayerDashState.new(), self) #Dash状态用技能取代了
	#state_machine.register(&"WallClingState", PlayerWallClingState.new(), self)
	state_machine.register(&"WallSlideState", PlayerWallSlideState.new(), self)
	state_machine.register(&"ClimbShortState", PlayerClimbShortState.new(), self)
	state_machine.register(&"ClimbHighState", PlayerClimbHighState.new(), self)
	
	#state_machine.register(&"WallJumpState", PlayerWallJumpState.new(), self)
	#state_machine.register(&"CrouchState", PlayerCrouchState.new(), self)
	
	# 注册所有攻击
	#for attack_data in ATTACK_DATA_LIST:
		#var state := PlayerCombatState.new()
		#state.setup(attack_data)   #装载技能数据
		#state_machine.register(&"Attack/" + attack_data.id, state, self)
		#
		#SkillSystem.register(attack_data)
		
	for skill_data in  Skill_Data_List:
		var state := PlayerSkillState.new()
		state.setup(skill_data)
		state_machine.register(&"Skill/" + skill_data.id, state, self)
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
	hit_box.scale.x *= -1
	counter_box.scale.x *= -1
	weapon_sprite.scale.x *= -1
	
func face(inverse:bool = false) -> void:
	var flag:bool = not is_zero_approx(direction) and \
					((direction > 0 && facing_direction < 0) or (direction < 0 && facing_direction > 0))
	if inverse:flag = not flag
	if flag:flip()
	
func catchup(start_distance:float, end_distance:float) -> void:
	catch_shape_cast.force_shapecast_update()
	print(Time.get_unix_time_from_system(),"catchup:")	
	if catch_shape_cast.is_colliding():
		var count:int = catch_shape_cast.get_collision_count()
		for i in count:
			var collider = catch_shape_cast.get_collider(i)
	
#public void Catchup(float startDistance, float endDistance)
#{
	#Collider2D[] array = new Collider2D[5];
	#_catchUpStartDistanceX = startDistance;
	#_catchupRangeWidth = endDistance - startDistance;
	#_catchupBoxDetectCenter = base.Center.position.PlusX((float)base.FacingDirection * endDistance / 2f);
	#base.Center.position.PlusX((float)base.FacingDirection * (startDistance + _catchupRangeWidth / 2f));
	#_catchupBoxDetectSize.x = endDistance;
	#_catchupBoxDetectSize.y = 60f;
	#DivinumDebug.DrawBox(_catchupBoxDetectCenter, _catchupBoxDetectSize, Color.yellow, 0.2f);
	#Vector3 vector = base.Center.position.PlusX((float)base.FacingDirection * startDistance + _catchupRangeWidth / 2f);
	#DivinumDebug.DrawBox(size: new Vector2(_catchupRangeWidth, 60f), center: vector, color: Color.green, duration: 0.2f);
	#int num = Physics2D.OverlapBoxNonAlloc(_catchupBoxDetectCenter, _catchupBoxDetectSize, 0f, array, damageables);
	#if (num == 0)
	#{
		#return;
	#}
	#float num2 = float.PositiveInfinity;
	#Collider2D collider2D = null;
	#for (int i = 0; i < num; i++)
	#{
		#Collider2D collider2D2 = array[i];
		#if ((bool)collider2D2)
		#{
			#float num3 = (collider2D2.bounds.center.x - base.Center.position.x).Abs();
			#if (num3 <= num2)
			#{
				#collider2D = collider2D2;
				#num2 = num3;
			#}
		#}
	#}
	#if (!collider2D)
	#{
		#return;
	#}
	#Vector3 vector2 = collider2D.bounds.center.WithY(collider2D.bounds.max.y - 8f);
	#if (base.FacingDirection >= 0)
	#{
		#vector2.x -= collider2D.bounds.extents.x;
	#}
	#else
	#{
		#vector2.x += collider2D.bounds.extents.x;
	#}
	#DivinumDebug.DrawBox(vector2, Vector2.one * 10f, Color.magenta, 0.5f);
	#DivinumDebug.DrawBox(vector2, Vector2.one * 12f, Color.magenta, 0.5f);
	#DivinumDebug.DrawBox(vector2, Vector2.one * 14f, Color.magenta, 0.5f);
	#Vector3 vector3 = vector2 - base.Center.position.PlusY(6f);
	#float num4 = _catchUpStartDistanceX - 5f;
	#if (vector3.x > 0f)
	#{
		#vector3.x -= num4;
		#if (vector3.x < 0f)
		#{
			#vector3.x = 0f;
		#}
	#}
	#else
	#{
		#vector3.x += num4;
		#if (vector3.x > 0f)
		#{
			#vector3.x = 0f;
		#}
	#}
	#if (base.IsGrounded || NoYCatchup)
	#{
		#vector3.y = 0f;
	#}
	#else
	#{
		#vector3.y = ((vector3.y > 12f) ? Mathf.Max(12f, vector3.y - 15f) : Mathf.Min(12f, vector3.y + 15f));
		#float num5 = Mathf.Lerp(1f, 0.75f, base.Movement.TimeMidAir / 10f);
		#vector3.y *= num5;
		#if (vector3.y < 0f)
		#{
			#vector3.y *= 0.2f;
		#}
		#else
		#{
			#vector3.y *= 0.6f;
		#}
		#if (vector3.y > 0f && vector3.y < 8f)
		#{
			#vector3.y = 0f;
		#}
		#else if (vector3.y < 0f && vector3.y > -4f)
		#{
			#vector3.y = 0f;
		#}
	#}
	#DivinumDebug.DrawLine(base.Center.position, base.Center.position + vector3, Color.magenta, 0.5f);
	#((CharacterMovementCustom)base.Movement).CatchupRemaining = vector3;
#}
		

#override
func _on_take_damaged(_hit_box:HitBox) -> void:
	pass
	#var target = _hit_box.owner
	#var knock_direction = 1 if target.global_position.x < global_position.x else -1
	#_knockback(Vector2(knock_back_power.x * knock_direction, -knock_back_power.y), knock_back_duration)
	#vfx.play_on_damage_vfx()
	
# =========================================================
# 信号回调
# =========================================================
func on_dialog_start(_player: Node2D, npc: Node2D) -> void:
	if (npc.global_position.x < global_position.x and facing_direction > 0) \
	or (npc.global_position.x > global_position.x and facing_direction < 0):
		flip()	

#攻击到目标的回调函数
func _on_hit(_hurtbox: HurtBox) -> void:
	super(_hurtbox)
	#print("player_on_hit:", _hurtbox)
	# 命中反馈
	# 比如 hitstop、音效
	pass
	
func _on_counter(_hurtbox: HurtBox) -> void:

	
	#缓动  TODO
	#var tween = create_tween()
	#var _default_scale := 1.0
	#var duration: float = 1
	#var target_scale: float = 0.3
	#var ease_time: float = 0.1
	#tween.tween_method(_set_time_scale, Engine.time_scale, target_scale, ease_time)
	#tween.tween_interval(duration)
	#tween.tween_method(_set_time_scale, target_scale, _default_scale, ease_time)
	
	if state_machine.current_state.name == "CounterAttackState":
		state_machine.current_state.counter_successed = true

func _set_time_scale(v: float):
	Engine.time_scale = v		
	
#被攻击到，伤害还未生效
func _on_hurt(_info: DamageInfo) -> void:
	#逻辑决策受伤逻辑
	super(_info)

#伤害已经生效
func _on_damaged(_info: DamageInfo) -> void:
	#视觉/音效反馈
	super(_info)

func _on_stunned(_counter_box: CounterBox) -> void:
	pass

func _on_died(_info: DamageInfo) -> void:
	pass
	

	
	
