## 角色抽象类
extends CharacterBody2D
class_name Character

## 信号 ##########################################
## 目标已经变换信号
signal target_changed(target:Node2D)
## 被攻击成功信号
signal hit_received(hit:Hit)
#public HitEvent onHitReceived;
## 攻击命中信号
signal hit_dealt(hit:Hit)
#public HitEvent onHitDealt;
## 死亡信号
signal death(hit:Hit)
#public HitEvent onDeath;
## 被击晕信号
signal stunned
#public UltEvent onStun;
## 击晕解除信号
signal un_stun
## 弹反成功信号
signal did_parry(hit:Hit)
#public HitEvent onDidParry;
## 被完美格挡信号
signal perfect_blocked(hit:Hit)
#public HitEvent onPerfectBlocked;
## 被格挡或者被弹反信号
signal got_blocked_or_parried(hit:Hit)
#public HitEvent onGotBlockedOrParried;
#
#public FloatEvent onGracePeriodStarted;
#
#public UltEvent onPoisoned;
#
#public UltEvent onPoisonDamageTaken;
#
#public UltEvent onAggro;
## 被击退信号
signal knocked_back(kb:Vector2)
## 受伤信号
signal damage_received
#public UltEvent onDamageReceived;
## 受伤数值信号
signal damage_received_amount(amount:int)

const SPAWN_FX_DURATION:float = 0.5
# 角色参数
@export_group("角色参数")
## 角色生成时效果
@export var spawn_fx_scene:PackedScene
@export var damp_time:float
## 清理距离
@export var distance:float
@export var pushable_by_aerial_chars:bool = true
## 格挡伤害
@export var parry_hit:Hit
@export var blocking_hit:Hit
@export var center:Marker2D
## 角色是否飞
@export var is_flying:bool = false  
## 是否为boss
@export var is_boss:bool = false
## 阵营
@export var faction:Enums.Faction = Enums.Faction.Enemy
## 击退倍率
@export var _knockback_taken_multi:Vector2 = Vector2.ONE
## 处于眩晕状态时，所受击退倍率
@export var _knockback_taken_multi_stunned:Vector2 = Vector2.ONE
## 最小击退向量
@export var minimum_knockback:Vector2 = Vector2(1, -1)
## 眩晕时长
@export var stun_duration:float = 1.2 
## 保护时间
@export var grace_period:float = 0.1 
## 角色免疫
@export var is_immune:bool  = false
## 仅朝向目标时才可弹反 
@export var _parry_only_if_facing_target:bool = true  
## 被格挡时削减的韧性百分比
@export var _poise_reduced_percent_on_got_blocked:float = 0.2
## 不允许失去目标
@export var does_not_lose_target:bool = false
## 死亡时需要关闭的组件
@export var disable_children_on_death: Array[Node] = []

## 运动组件
var movement:CharacterMovement
## 护盾属性组件
var ward:Ward
## 生命属性组件
var health:Health
## 韧性属性组件
var poise:Poise
##
var fury:Fury
##
var rage:Rage

var current_animation: String = ""      # 当前动画名称
var facing_direction:int = 1            # 朝向
var direction: float = 0                # 水平方向向量

## 角色是否死亡
var is_dead:bool = false  
## 角色是否在地面上
var is_grounded:bool:
	get:
		return movement.is_grounded
	set(value):
		movement.is_grounded = value
## 角色被击晕                
var is_stunned:bool = false 
## 处于灵体状态
var is_phasing:bool = false  
## 是否处于被命中的保护时间
var is_in_grace_period:bool = false  
## 韧性霸体
var is_poise_super_armor:bool = false
## 死亡不清除
var dont_cleanup_on_death:bool = false
## 保持状态机
var cleanup_but_keep_fsm:bool = false      
## 击晕剩余时间  
var _stun_duration_left:float = 0
## 击晕协程计数器
var _stun_generation:int = 0  
## 未被击晕时的伤害倍数
var damage_taken_multi_unstunned:float = 1.0 
	  		   
## 保护时间Timer
var grace_duration_timer:float = 0      
## 是否处于预格挡  
var is_anticipating_parry:bool = false 
## 预格挡携程计数器
var _parry_generation:int = 0  
## 最近一次被陷阱伤害时间 毫秒
var _last_time_hit_by_hazard:float = 0       
## 最近一次被完美格挡时间
var _last_time_got_perfect_blocked:float = 0 

## 最近一次受击
var last_hit_received:Hit = null 
## 最近一次受击清理计时器          
var last_hit_received_timer:float = 0  
	  
## 上一次连续眩晕开始的时间点
var last_time_continuous_stun_began:float = 0    
## 被blink攻击次数
var _hits_taken_from_blink:int = 0
## 生命值是否在斩杀线
var at_deaths_door:bool:
	get:
		if health:
			return health.percentage_full < 0.333
		else:
			return false
var deaths_door_indicator:Object
## 距离player的距离
var sqr_distance_to_player:float = 0:
	get:
		var player = get_tree().get_first_node_in_group("Player")
		if player:
			return (player.global_position - global_position).length_squared()
		return 0
## 是否免疫击退
var immune_to_knockback:bool = false

## 目标中心
var _target_center:Node2D = null
## 目标同步其他同类查询半径
var aggro_around_radius:float = 65.0
## 最近一次受击时间
var last_time_anyone_got_hit:float

var _summons:Array[Character] = []
## 目标
var target:Node2D = null:
	get:
		return target
	set(value):
		if target == value or self is Player \
		or (value and target and does_not_lose_target) \
		or (not value and does_not_lose_target and get_tree().get_first_node_in_group("Player")):
			return
		target = value
		if target: 
			_target_center = target.center
			target_changed.emit(target)
			if is_instance_valid(self):
				_aggro_around()
		else:
			_target_center = null
			target_changed.emit(null)
var facing_vector:Vector2:
	get:
		if facing_direction == 1:
			return Vector2.RIGHT
		else:
			return Vector2.LEFT

# 节点初始化
# 精灵图
@warning_ignore("unused_private_class_variable")
@onready var sprite:Node2D = $Sprite2D
@onready var collision: CollisionShape2D = %CollisionShape2D

# 动画
#@onready var _animation_tree:AnimationTree
#@onready var _animation_state_machine:AnimationNodeStateMachinePlayback
@onready var animation_player:AnimationPlayer = $AnimationPlayer
# 状态机
@onready var state_machine:StateMachine = $StateMachine

func _ready() -> void:
	#_animation_tree = get_node_or_null("AnimationTree")
	#if _animation_tree:
	#	_animation_state_machine = _animation_tree.get("parameters/playback")
	#	_animation_tree.active = true
	#	animation_player.active = false
	#else:
	#	animation_player.active = true
		
	_init_components()
	
	## 信号连接#########################
	# 韧性耗尽眩晕
	if poise: 
		poise.depleted.connect(stun)
	# 治疗解毒
	health.restored.connect(un_poison)
	####################################
	#_defaultLayerOfThis = base.gameObject.layer;
	#_phasingLayer = LayerMask.NameToLayer("Phasing");
	#HomePosition = base.transform.position;
	#DefaultFacingDirection = Flippable.FacingDirection;
	#if ((bool)Poise)
	#{
		#Poise.Depleted += Stun;
	#}
	#_col = GetComponent<Collider2D>();
	#_movement = GetComponent<CharacterMovement>();
	#_hasMovementComponent = _movement;
	#Health.Restored += Unpoison;
	#_renderer = GetComponent<SpriteRenderer>();
	#if (isBoss && FSMOwner.enabled)
	#{
		#CalculateArenaBounds();
	#}
	#_pushFilter = default;
	#_pushFilter.SetLayerMask(LevelManager.LayerDamageable);
	#_pushFilter.useTriggers = false;
	if parry_hit:
		parry_hit.source_center = center
		parry_hit.target = null
	#if ((bool)parryHit)
	#{
		#parryHit.SourceCenter = base.transform;
		#parryHit.Target = null;
	#}
	
## ready中调用函数 初始化组件	
func _init_components():
	if not movement:
		movement = get_node_or_null("Movement")	
	if not ward:	
		ward = get_node_or_null("Ward")
	if not health:
		health = get_node_or_null("Health")
	if not poise:
		poise = get_node_or_null("Poise")
	if not fury:	
		fury = get_node_or_null("Fury")
	if not rage:
		rage = get_node_or_null("Rage")
	# 状态机初始化
	if state_machine:
		state_machine.initialize(self)
			
#func _init_fx_list() -> void:
	#var vfx_node:Node = get_node_or_null("VFX")
	#if vfx_node:
		#for child in vfx_node.get_children():
			#fx_list[child.name] = child
	#####	
	#var sfx_node:Node = get_node_or_null("SFX")
	#if sfx_node:
		#for child in sfx_node.get_children():
			#fx_list[child.name] = child
		
func _physics_process(delta: float) -> void:
	if movement:
		_handle_enemy_collision()
	_update_timer(delta)
	#处理状态机当前状态
	state_machine.physics_update(delta)
	#由组件计算当前应该拥有的速度
	movement.physics_update(delta)

func _handle_enemy_collision() -> void:
	if movement.ignore_characters:
		movement.set_character_push_dir(Vector2.ZERO)
		return
	var space := get_world_2d().direct_space_state
	var shape := collision.shape	
	var query: = PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = global_transform
	query.collision_mask = LevelManager.LayerDamageable
	query.collide_with_bodies = true
	query.collide_with_areas = false
	var items:Array[Dictionary] = space.intersect_shape(query, 3)
	if items.size() <= 0:
		movement.set_character_push_dir(Vector2.ZERO)
		return
	var push_dir:Vector2 = Vector2.ZERO
	for item in items:
		var body_movement:CharacterMovement = item.collider.movement
		if not body_movement: continue
		if (pushable_by_aerial_chars or not body_movement is CharacterMovementNative) and not body_movement.doesnt_push_other_characters:
			push_dir += (global_position - item.collider.global_position).normalized()
	movement.set_character_push_dir(push_dir)
	
func _update_timer(delta) -> void:
	#1、更新保护时间计时器
	if grace_duration_timer > 0:
		grace_duration_timer = max(0, grace_duration_timer - delta)
	else:
		stop_grace_period()
	
	#2、受击清理计时器
	if last_hit_received_timer > 0:
		last_hit_received_timer = max(0, last_hit_received_timer - delta)
	else:
		last_hit_received_timer = 0
		last_hit_received = null
		
#region	格挡相关函数
## 开启快速反击
func anticipate_parry_quick(hit_override:Hit = null) -> void:
	if hit_override:
		parry_hit = hit_override	
	is_anticipating_parry = true
	_parry_generation += 1
	var gen:int = _parry_generation
	_reset_parry_anticipation(gen)

## 重置反击	
func _reset_parry_anticipation(gen:int) -> void:
	# 等2帧
	await get_tree().physics_frame
	await get_tree().physics_frame
	if not is_instance_valid(self) or not is_inside_tree():
		return
	if gen != _parry_generation:
		return   #被新的预判覆盖了

	is_anticipating_parry = false 

## 开启反击
func anticipate_parry_continuous_begin() -> void:
	is_anticipating_parry = true
	_parry_generation += 1

## 关闭反击
func anticipate_parry_continuous_end() -> void:
	is_anticipating_parry = false
#endregion
	
#region	受击相关函数
## 被击晕	
func stun(duration:float = stun_duration) -> void:
	if not is_dead and health.current_value > 0 and duration > 0:
		if not is_stunned:
			last_time_continuous_stun_began = Time.get_ticks_msec()
		# 取消旧协程：代数 +1，旧协程恢复时会发现代数变了直接退出
		_stun_generation += 1
		var generation:int = _stun_generation
		var num:float = duration
		if not self is Player and ArtifactInventory.is_active("ArtifactMoreStun"):
			num *= 0.66
		_stun_duration_left = maxf(_stun_duration_left, num)
		is_stunned = true
		is_poise_super_armor = false
		if not self is Player and poise.max_value > 10:
			EventBus.enemy_stunned.emit(self)
			
		stun_coroutine(generation)
		if last_hit_received and absf(last_hit_received.knockback.x) > 50.0:
			face_direction(-last_hit_received.x_direction)
		stunned.emit()
		
## 击晕协程函数，用来清理击晕状态、计时器、发信号		
func stun_coroutine(generation:int) -> void:
	await get_tree().create_timer(_stun_duration_left, false).timeout
	if generation != _stun_generation:
		return   # 已被新的 stun 取消
	if not movement.is_grounded and not is_flying and not self is Player:
		_stun_duration_left = 1.0
		# 加入超时保护：最多等待 1 秒
		# 防止掉入深渊、卡在墙里永远不落地
		var timeout_frames := Engine.physics_ticks_per_second
		while not (movement.is_grounded and movement.total_force.y > -10.0):
			await get_tree().physics_frame
			timeout_frames -= 1		
			# 如果被新晕眩覆盖，立即退出
			if generation != _stun_generation:
				return	
			# 节点被释放（死亡等），退出
			if not is_instance_valid(self) or not is_instance_valid(movement):
				return
			# 超时强制解晕，防止卡死
			if timeout_frames <= 0:
				break
		_stun_duration_left = 0.0
	if generation != _stun_generation:
		return	
	is_stunned = false
	if is_instance_valid(movement):
		movement.stop_forces_y()
	un_stun.emit()
	
## 开启受保护状态
func start_grace_period(override_duration:float = 0) -> void:
	var num:float = override_duration if override_duration > 0 else grace_period
	if num > grace_duration_timer:
		grace_duration_timer = num
		is_in_grace_period = true
		
## 关闭受保护状态
func stop_grace_period() -> void:
	grace_duration_timer = 0
	is_in_grace_period = false

## 受击的主体函数，根据攻击Hit和自身状态来判断此次受击是否生效
func receive_hit(hit:Hit) -> Enums.HitResult:	
	if is_dead or is_immune: 
		return Enums.HitResult.Ignored
		
	last_hit_received = hit
	last_hit_received_timer = 0.1 #计时器归0时会自动清理_last_hit_received = null

	if hit.stun_type == Enums.StunType.Heavy and self is Player \
	and (not ArtifactInventory.is_active("ArtifactStunImmune") \
		 or not ArtifactInventory.get_artifact_by_id("ShieldOnce").is_ready):
		stun(stun_duration * 1.8)
		
	if (is_in_grace_period && not hit.bypass_grace_period) or is_phasing:
		if hit.hit_source_type == Enums.HitSourceType.Default or \
		   hit.hit_source_type == Enums.HitSourceType.BypassBlock:
			return Enums.HitResult.Ignored
			
	if (not hit.is_projectile or not self is Player) \
		and hit.hit_source_type == Enums.HitSourceType.Default \
		and hit.source \
		and is_anticipating_parry \
		and (not _parry_only_if_facing_target or is_facing_node2D(hit.source_center)):
		start_grace_period(grace_period / 3.0)
		return Enums.HitResult.Parried
		
	if hit.hit_source_type == Enums.HitSourceType.Hazard:
		if Time.get_ticks_msec() - _last_time_hit_by_hazard <= 200:
			return Enums.HitResult.Ignored
		_last_time_hit_by_hazard = Time.get_ticks_msec()
	
	if self is Player and hit.hit_source_type != Enums.HitSourceType.Hazard \
	and ArtifactInventory.is_active("ArtifactShieldOnce"):
		var artifact_shield_once:ArtifactShieldOnce = ArtifactInventory.get_artifact_by_id("ShieldOnce")
		if artifact_shield_once.is_ready:
			artifact_shield_once.trigger()
			start_grace_period(grace_period * 0.5)
			return Enums.HitResult.Blocked
		
	#计算附加害
	var dmg_added:int = 0
	if hit.spear_hit:
		dmg_added += roundi(lerpf(0.0, randf_range(1.0, 3.0) + float(hit.damage) * 0.2, sqr_distance_to_player / 6900.0))
	if hit.is_blink:
		dmg_added += _hits_taken_from_blink * 2
		_hits_taken_from_blink += 1

	take_damage(hit, dmg_added)
	return Enums.HitResult.Success

## 受到伤害主函数
func take_damage(hit:Hit, dmg_added:int = 0) -> void:
	var num:int = hit.damage + dmg_added
	if not self is Player and hit.faction == Enums.Faction.Hazards and hit.damage < 4:
		num *= 10
	if not self is Player and not hit.dealer is Player:
		if 	hit.faction == Enums.Faction.Enemy or hit.faction == Enums.Faction.Neutral:
			num *= 6
	if not self is Player:
		var num2:float = 1.0
		if hit.is_spell:
			if ArtifactInventory.is_active("ArtifactStunOnce"): #&& !PlayerProfile.Current.skillSlots.Contains("Heal"))
				num2 += 0.2
			if ArtifactInventory.is_active("ArtifactRampingSpellDamage"):	
				num2 += ArtifactRampingSpellDamage.increase
			if LevelManager.player.fury.is_fury_effect_active(Fury.ModeEffect.IncreaseDamageSpells):
				num2 += 0.501
		elif LevelManager.player.fury.is_fury_effect_active(Fury.ModeEffect.IncreaseDamageAttacks):
			num2 += 0.501
		if num2 > 1.0:
			num = roundi(num * num2)
	if self is Player and num != 0 and ArtifactInventory.is_active("ArtifactFuryGainTradeoff"):
		num += 1
	if not is_stunned:
		num = roundi(num * damage_taken_multi_unstunned)
	if not self is Player:
		if hit.is_spell:
			if ArtifactInventory.is_active("ArtifactManaOnSkill"):
				num = roundi(num * 0.801)
		else:
			if ArtifactInventory.is_active("ArtifactManaRegen") and LevelManager.active_scene_id != "prologuedream" and num > 3:
				num = roundi(num * 0.8) if num > 8 else num - 1
			if (is_stunned or at_deaths_door) and ArtifactInventory.is_active("ArtifactDamageVsLowLife") and num > 2:
				num = roundi(num * 1.201) if num > 5 else num + 1
	var num3:int = num
	if self is Player:
		num3 = maxi(0, num - ward.current_value)
		ward.reduce(num)
	elif ward and ward.current_value > 0:
		var num4:float = num
		if hit.is_spell:
			num4 *= 0.66
		elif hit.is_projectile: 
			num4 = num4 * 0.75 if hit.source == self else num4 * 0.33 #== self这里是不是判断自己发射的被弹反了
		var num5:int = floori(num4)
		if num5 == 0: num5 = 1
		num3 = maxi(0, num5 - ward.current_value)
		ward.reduce(num5)	
	
	var _at_deaths_door:bool = at_deaths_door # 记录一个临时状态,后面生命值有变化
	
	if self is Player and hit.hit_source_type == Enums.HitSourceType.Hazard and ArtifactInventory.is_active("ArtifactShieldOnce"):
		var artifact_shield_once = ArtifactInventory.get_artifact_by_id("ShieldOnce") as ArtifactShieldOnce
		if artifact_shield_once.is_ready:
			artifact_shield_once.trigger()
			start_grace_period(grace_period * 0.5)
		else:
			health.reduce(num3)
	else:
		health.reduce(num3)
	if health.current_value <= 0:
		die(hit)
		if is_dead:
			if absf(hit.knockback.x) > 40.0 or absf(hit.knockback.y) > 40.0:
				face_direction(-hit.x_direction)
			receive_knockback_from(hit, num3)
			return	
	if not _at_deaths_door and at_deaths_door:
		if deaths_door_indicator:
			deaths_door_indicator.active(true)  #TODO 这个deaths_door_indicator 不确定是干吗用的
	elif _at_deaths_door and not at_deaths_door and deaths_door_indicator:
		deaths_door_indicator.set_active(false)
	if hit != LevelManager.poison_hit:
		receive_poise_damage(int(100 * hit.poise_damage_multiplier) \
							if hit.hit_source_type == Enums.HitSourceType.Hazard else int(num3 * hit.poise_damage_multiplier))
		if is_stunned and (absf(hit.knockback.x) > 40.0 or absf(hit.knockback.y) > 40.0):
			face_direction(-hit.x_direction)
			receive_knockback_from(hit, 1 if hit.hit_source_type == Enums.HitSourceType.Hazard else num3)
			
	if (faction == Enums.Faction.Enemy or faction == Enums.Faction.Neutral) \
		and not target and not is_boss and hit.source:
			
		if hit.source is Player: #TODO && ScreenUtility.ScreenRectWorldSpace.Contains(gameObject.transform.position))
			target = hit.source
		elif hit.source is Character:
			target = hit.source

	hit_received.emit(hit)		
	var num6:float = grace_period * 0.5 if hit.hit_source_type == Enums.HitSourceType.BypassBlock else grace_period
	num6 *= hit.grace_period_multi
	if num3 > 0:
		damage_received.emit()
		damage_received_amount.emit(num3)
		if not hit.doesnt_cause_grace_period:
			start_grace_period(num6)
	elif not hit.doesnt_cause_grace_period:
		start_grace_period(num6 / 2.4)
	if Global.AreaOfEffect_Debug:
		print("[%s]:hit_damage=%s apply_damage=%s  health=%d" % [self.name, hit.damage, num3, health.current_value])

func die(hit:Hit) -> void:
	if is_dead or not is_inside_tree() or is_queued_for_deletion():
		return
	if deaths_door_indicator:
		deaths_door_indicator.set_active(false)
	is_dead = true
	death.emit(hit)
	#onDeathGeneral.Invoke();
	#FSMOwner.UpdateBehaviour();
	#_movement.Collision.IgnoreCharacters = true;
	#_movement.Collision.DoesntPushOtherCharacters = true;
	if is_boss:
		pass
	#if (isBoss)
	#{
		#BossStatBar.current.RestoreColor();
		#EventCenter.Invoke(new BossDiedEvent(this));
	#}
	if not dont_cleanup_on_death:
		if not cleanup_but_keep_fsm:
			state_machine.set_process(false)
			state_machine.set_physics_process(false)
			
		movement.stop_forces()
		movement.set_physics_process(false)
		
		#if _animation_tree:
		#	_animation_tree.active = false
		#	animation_player.active = false
		#else:
		#	animation_player.active = false
		
		if collision:
			collision.set_deferred("disabled", true)	
		sprite.hide()	

		#if ((bool)extraCollider)
		#{
			#extraCollider.enabled = false;
		#}
		for item in disable_children_on_death:
			if not is_instance_valid(item):
				continue
			item.set_process(false)
			item.set_physics_process(false)

			if item is CanvasItem: 
				item.hide()

		var timer := get_tree().create_timer(2.5, true, false, true)
		timer.timeout.connect(queue_free)
		
	for summon in _summons:
		summon.die(last_hit_received)
	_summons.clear()
	# 禁用自身处理
	set_process(false)
	set_physics_process(false)
	
	EventBus.enemy_died.emit(self)

	#if (LevelManager.MoneyDropsEnabled && CanDropMoney)
	#{
		#DropSpawner.DropMoney(moneyDrop, Center.position, hit);
	#}
	if hit:
		if last_time_anyone_got_hit > Time.get_ticks_msec() + get_physics_process_delta_time() * 2:
			TimeManager.freeze_ticks(0.75)
			return
		TimeManager.freeze_ticks(0.75 + clampf((health.max_value + 30) * 0.05, 1.5, 3))
		last_time_anyone_got_hit = Time.get_ticks_msec()

func receive_knockback_from(hit:Hit, dmg_after_absorption:float) -> void:
	if not hit or not hit.source_center:
		return
	var vector:Vector2 = Vector2.ZERO
	var f:float = center.global_position.x - hit.source_center.global_position.x
	if is_flying:
		if hit.knockback.x < 40.0:
			vector.x = 0
		else:
			vector.x = hit.calc_knockback_x_rel_to_dmg() * hit.x_direction
		vector.y = hit.knockback.y
		if vector.y < -200.0:
			vector.y *= 0.33
		elif vector.y < 0:
			vector.y *= 0.66
			
		if vector.y < 0 and vector.y > -50.0:
			vector.y *= 0.33
		apply_knockback(vector, hit.knockback_type)
		return	
	var x:float = maxf(minimum_knockback.x, hit.knockback.x) if hit.knockback.x > 0 else hit.knockback.x
	var y:float = hit.knockback.y
	var num:float = maxf(minimum_knockback.y, hit.knockback.y) if (y <= 0 and y > -20)  else hit.knockback.y
	if hit.knockback_type == Enums.KnockbackType.Uppercut and not is_on_floor() and not is_flying:
		num = lerpf(num, num * 0.33, movement.time_mid_air / 3.2)
		
		var space_state = get_world_2d().direct_space_state
		var query := PhysicsRayQueryParameters2D.create(
			global_position,                    	# 起点
			global_position + Vector2.DOWN * 300,   # 终点
			collision_mask
		)
		var result:Dictionary = space_state.intersect_ray(query)
		if result:
			vector.y = lerpf(vector.y, 0.33, global_position.distance_to(result.position) / 300)
	vector = Vector2(x, num)	
	if health.current_value <= 0 and self is Player:
		vector.x = maxf(350, absf(vector.x * 1.5))
		vector.y = minf(-125, vector.y * 1.2)
	if dmg_after_absorption == 0 and hit.stun_type == Enums.StunType.Default:
		vector.x *= 0.5
		vector.y *= 0.25
	vector.x *= signf(f)
	vector.x *= hit.calc_knockback_penalized_multi()
	apply_knockback(vector, hit.knockback_type)

## 应用击退
func apply_knockback(kb:Vector2, type:Enums.KnockbackType = Enums.KnockbackType.Default) -> void:
	if Global.AreaOfEffect_Debug: print("[%s]>>>>>apply_knockback:%s type:%s" % [self.name, kb, type])
	if immune_to_knockback: return
	var flag:bool = (is_stunned and _stun_duration_left > 0.02) or is_dead
	
	if not is_flying and type == Enums.KnockbackType.BringDown and is_stunned:
		kb = kb * _knockback_taken_multi_stunned
	elif type == Enums.KnockbackType.Parry:
		var vector:Vector2 = kb * (_knockback_taken_multi_stunned if flag else _knockback_taken_multi)
		kb.x = lerpf(kb.x, vector.x, 0.4)
		if vector.y < 2.0:
			kb.y = 0
		else:
			kb.y = lerpf(kb.y, vector.y, 0.2)
	else:
		kb = kb * (_knockback_taken_multi_stunned if flag else _knockback_taken_multi)
	match type:
		Enums.KnockbackType.Default: pass
		Enums.KnockbackType.Parry:
			if is_zero_approx(kb.x):
				movement.stop_forces_x()
			if 	kb.y < 0 and not is_flying:
				if kb.y < movement.total_force.y:
					movement.stop_forces_y()
				else:
					kb.y = 0
		Enums.KnockbackType.Light:
			movement.multiply_total_force(0.85)
		Enums.KnockbackType.Uppercut:
			if kb.y >= movement.total_force.y:
				kb.y = 0
			else:
				movement.multiply_total_force(0.6)
	if is_flying and type != Enums.KnockbackType.BringDown:
		kb.y *= 0.5
		var space_state = get_world_2d().direct_space_state
		# 即时射线检测
		var query := PhysicsRayQueryParameters2D.create(
			global_position,                    	# 起点
			global_position + Vector2.DOWN * 100,   # 终点
			collision_mask
		)
		var result:Dictionary = space_state.intersect_ray(query)
		if not result:
			kb.y = 0
		else:
			kb.y = lerpf(kb.y, 0 , global_position.distance_to(result.position) * 0.01)
			
	if is_on_floor() and kb.y > 30.0:
		kb.y = 0
	movement.add_force(kb)
	if not is_zero_approx(kb.x) or not is_zero_approx(kb.y):
		if Global.AreaOfEffect_Debug: print("[%s]<<<<<apply_knockback:%s type:%s" % [self.name, kb, type])
		knocked_back.emit(kb)

## 被弹反
func on_got_parried(hit:Hit) -> void:
	got_blocked_or_parried.emit(hit)

## 承受韧性伤害
func receive_poise_damage(amount:int) -> void:
	if not self is Player:
		var num:float = float(amount)
		if ArtifactInventory.is_active("ArtifactMoreStun"):
			num *= 1.2
		if LevelManager.player.fury.is_fury_effect_active(Fury.ModeEffect.StunPotencyAndResistance):
			num *= 1.33
		if is_poise_super_armor:
			num -= 1
			num *= 0.6
		amount = roundi(num)
	if poise:
		poise.reduce(amount)
		
## 		
func poison() -> void:
	pass
#public void Poison()
#{
	#if (!_poisoned)
	#{
		#onPoisoned.Invoke();
		#_poisoned = true;
		#_poisonCor = StartCoroutine(ProcessPoison());
		#if (this is Fjor)
		#{
			#EventCenter.Invoke<PlayerPoisonedEvent>();
		#}
	#}
	#IEnumerator ProcessPoison()
	#{
		#yield return new WaitForSeconds(3.5f);
		#_poisoned = false;
		#if (this is Fjor)
		#{
			#EventCenter.Invoke<PlayerUnpoisonedEvent>();
		#}
		#if ((int)Health > 1 && !inGracePeriod && !Immune && !IsDead)
		#{
			#LevelManager.PoisonHit.SourceCenter = Center;
			#LevelManager.PoisonHit.Target = this;
			#TakeDamage(LevelManager.PoisonHit);
			#onPoisonDamageTaken.Invoke();
		#}
	#}
#}

func un_poison() -> void:
	pass
		
#public void Unpoison()
#{
	#if (_poisoned)
	#{
		#if (_poisonCor != null)
		#{
			#StopCoroutine(_poisonCor);
		#}
		#_poisoned = false;
		#if (this is Fjor)
		#{
			#EventCenter.Invoke<PlayerUnpoisonedEvent>();
		#}
	#}
#}

#endregion	

#region	攻击相关函数
## 攻击	
func deal_hit(hit:Hit, _target:Node2D) -> Enums.HitResult:
	hit.dealer = self
	if hit.source_facing_direction_is_hit_direction:
		hit.override_hit_direction(facing_direction)
	var hit_result:Enums.HitResult = hit.apply(_target, self, center)
	match hit_result:
		# 成功
		Enums.HitResult.Success: 
			hit_dealt.emit(hit)
		# 被弹反
		Enums.HitResult.Parried: 
			on_got_parried(hit)
			if not self is Player:
				var amount:int = 3 + roundi(poise.max_value * _poise_reduced_percent_on_got_blocked * 0.66)
				receive_poise_damage(amount)
				var num:float = signf(center.global_position.x - hit.target.center.global_position.x)
				var kb:Vector2 = Vector2(num * (100 + hit.knockback.x * 0.33), -20.0 + hit.knockback.y / 2)
				apply_knockback(kb, hit.knockback_type)
				start_grace_period()
			if target and target is Character:
				target.parry_success(hit)
			pass
		# 被完美格挡
		Enums.HitResult.PerfectBlocked: 
			if not hit.is_projectile and not hit.is_shockwave \
			and Time.get_ticks_msec() - _last_time_got_perfect_blocked >= 260:
				_last_time_got_perfect_blocked = Time.get_ticks_msec()
				if poise.max_value < 5:
					stun(2.5)
				else:
					var amount:int = 6 + roundi(poise.max_value * _poise_reduced_percent_on_got_blocked)
					receive_poise_damage(amount)
				var kb:Vector2 = Vector2(-facing_direction * 170, -110) if is_on_floor() else Vector2(-facing_direction * 120, -40)
				apply_knockback(kb, Enums.KnockbackType.Parry)
				perfect_blocked.emit(hit)
		# 被格挡
		Enums.HitResult.Blocked:
			if not hit.is_projectile:
				var num:float = signf(center.global_position.x - hit.target.center.global_position.x)
				var kb:Vector2 = Vector2(num * 100.0, -60.0)
				apply_knockback(kb, hit.knockback_type)
		# 被忽略
		Enums.HitResult.Ignored: 
			pass
	return hit_result

## 弹反成功
func parry_success(hit:Hit) -> void:
	if hit.source_center:
		face_target(hit.source_center)
		var num:float = signf(center.global_position.x - hit.source_center.global_position.x)
		var kb:Vector2 = Vector2(-num * 100.0, -60)
		apply_knockback(kb, hit.knockback_type)
	did_parry.emit(hit)
#endregion	

#检测是否朝向node2D
func is_facing_node2D(node_2d:Node2D) -> bool:
	if not node_2d:return false
	return is_facing_point(node_2d.global_position)

#检测是否朝向一个坐标点
func is_facing_point(point:Vector2) -> bool:
	if global_position.x < point.x and facing_direction > 0 \
	   or global_position.x > point.x and facing_direction < 0:
		return true
	return false

## 延时到下一帧切换状态机状态	
#func change_state_delay(state_name) -> void:
	#await get_tree().physics_frame
	#state_machine.change_state(state_name)
	
# 扫描周边并赋值target
func _aggro_around() -> void:
	var wait_time := randf_range(0.2, 0.5)   # 随机 0.2~0.5 秒
	await get_tree().create_timer(wait_time, false).timeout
	
	var space := get_world_2d().direct_space_state
	var shape := CircleShape2D.new()
	shape.radius = aggro_around_radius

	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.collision_mask = collision_layer
	query.collide_with_bodies = true
	query.collide_with_areas = false
	query.exclude = [get_rid()] # 排除自己
	query.transform = global_transform
	
	for item in space.intersect_shape(query):
		if item.collider is Character and not item.collider.target:
			item.collider.target = target

## 播放动画	
#func play_animation(anim_name: StringName = &"", reset_on_teleport: bool = true) -> void:
#	#if current_animation != anim_name:
#		#current_animation = anim_name
#	_animation_state_machine.travel(anim_name, reset_on_teleport)

func play_animation(anim_name: StringName = &"", reset: bool = false) -> void:
	# 如果要求重置，且当前正是这个动画，先停止并重置进度
	if reset and animation_player.current_animation == anim_name:
		animation_player.stop(true) # 停止并重置到 0
	
	# 如果 reset 为 false，或者播放的是不同动画，直接 play 即可
	# play() 对相同动画会续播，对不同动画会从头播放
	animation_player.play(anim_name)

## 获取当前动画播放到哪一帧，目前是给动画流转判断条件用的
#func get_current_animation_frame(anim_name:String) -> int:
#	var current_pos:float = _animation_state_machine.get_current_play_position()
#	var animation:Animation = animation_player.get_animation(anim_name)
#	var step:float = animation.step  # 动画的步长（帧间隔）
#	if step > 0:
#		# 计算最近的一帧
#		return round(current_pos / step)
#	return 0	


## 获取当前动画播放到哪一帧，目前是给动画流转判断条件用的
func get_current_animation_frame(anim_name:String) -> int:
	if animation_player.current_animation != anim_name:
		return -1  # 表示当前并未播放该动画
		
	#获取动画资源并判空
	var animation: Animation = animation_player.get_animation(anim_name)
	if animation == null:
		return -1
		
	#step 必须大于 0
	var step: float = animation.step
	if step <= 0.0:
		return 0 
		
	#当前播放时间（秒）
	var current_pos: float = animation_player.current_animation_position
	#四舍五入到最近帧（使用 roundi 返回 int）
	var frame: int = roundi(current_pos / step)
	#可选：限制在有效帧范围内
	var max_frame: int = int(floor(animation.length / step))
	return clampi(frame, 0, max_frame)			

## 获取动画的总长度
func get_animation_length(anim_name:String) -> float:
	var animation:Animation = animation_player.get_animation(anim_name)
	if animation:
	#if animation and animation.loop_mode == Animation.LoopMode.LOOP_NONE:
		return animation.length
	else:
		return 0
	
func get_animation_motion() -> Vector2:
	if not animation_player or animation_player.current_animation == "":
		return Vector2.ZERO
	var animation:Animation = animation_player.get_animation(animation_player.current_animation)
	if animation == null:
		return Vector2.ZERO

	var track_idx:int = animation.find_track("MotionProbe:position", Animation.TYPE_VALUE)
	if track_idx == -1:
		return Vector2.ZERO

	var t: float = animation_player.current_animation_position
	var value = animation.value_track_interpolate(track_idx, t)
	if value is Vector2:
		return Vector2(value.x * facing_direction, value.y) * animation.step
	return Vector2.ZERO		

### 获取动画的总长度
#func get_animation_length(anim_name:String) -> float:
#	var animation:Animation = animation_player.get_animation(anim_name)
#	if animation and animation.loop_mode == Animation.LoopMode.LOOP_NONE:
#		return animation.length
#	else:
#		return 0

#给攻击状态中转做的桥接，动画无法直接调用状态中的函数
func on_anim_event(event_name: String) -> void:
	var state:BaseState = state_machine.current_state
	if state.has_method("on_anim_event"):
		state.on_anim_event(event_name)	
	
## 需要子类自行处理	
func flip() -> void:
	pass
		
func face_direction(x_direction:float, inverse:bool = false) -> void:
	var flag:bool = not is_zero_approx(x_direction) \
					and ((x_direction > 0 && facing_direction < 0) or (x_direction < 0 && facing_direction > 0))
	if inverse:flag = not flag
	if flag:flip()

func face_target(_target:Node2D, inverse:bool = false) -> void:
	var target_direction:float = _target.global_position.x - global_position.x
	var flag:bool = not is_zero_approx(target_direction) \
					and ((target_direction > 0 && facing_direction < 0) or (target_direction < 0 && facing_direction > 0))
	if inverse:flag = not flag
	if flag:flip()

func clear_target() -> void:
	target = null
	print("[%s]clear_target================[%s]" % [name, target])
	
func set_target(_target:Node2D) -> void:
	target = _target
	print("[%s]set_target================[%s]" % [name, target.name])
	
func play_spawn_fx() -> void:
	if spawn_fx_scene:
		var fx_instance:SpriteDissolveEffect = spawn_fx_scene.instantiate()
		#fx_instance.global_position = global_position
		fx_instance.sprite = sprite
		add_child(fx_instance)
		fx_instance.play()
#public void PlaySpawnFX()
#{
	#if ((bool)spawnFXPrefab)
	#{
		#SpriteDissolveEffect spriteDissolveEffect = UnityEngine.Object.Instantiate(spawnFXPrefab, base.transform);
		#spriteDissolveEffect.Renderer = Renderer;
		#spriteDissolveEffect.Play();
	#}
#}
# =========================================================
# 信号回调
# =========================================================
