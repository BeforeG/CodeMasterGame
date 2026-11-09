## 角色抽象类
extends CharacterBody2D
class_name Character

# 角色参数
@export var max_hp:int = 100

# 节点初始化
# 精灵图
@warning_ignore("unused_private_class_variable")
@onready var _sprite:Node2D = $Sprite2D
# 动画
@onready var _animation_tree:AnimationTree = $AnimationTree
@onready var _animation_state_machine:AnimationNodeStateMachinePlayback = _animation_tree.get("parameters/playback")
# 状态机
@onready var state_machine: StateMachine = $StateMachine
# 运动组件
var movement:Movement

# 属性组件
# 护盾属性
var ward:Ward
# 生命属性
var health:Health

var faction:Enums.Faction = Enums.Faction.Enemy

var center:Marker2D                     # 中心点
var current_animation: String = ""      # 当前动画名称
var facing_direction:int = 1            # 朝向
var direction: float = 0                # 水平方向向量

var is_dead:bool = false                # 角色是否死亡
var immune:bool  = false                # 角色免疫
var stunned:bool = false                # 角色被击晕
var damage_taken_multi_unstunned:float = 1.0 #未被击晕时的伤害倍数
var in_grace_period:bool = false        # 是否处于被命中的保护时间
var grace_period:float = 0.1            # 保护时间
var grace_duration_timer:float = 0      # 保护时间Timer
var is_phasing:bool = false             # 处于灵体状态

var hit_by_hazard_timer:float = 0       #被陷阱伤害计时器

var _last_hit_received:Hit              #最近一次受击
var stun_duration:float = 1.2           #眩晕时间

var at_deaths_door:bool:
	get:
		return health.percentage_full < 0.333
var deaths_door_indicator:Object

var target:Node2D = null
var is_boss:bool = false
	
func _ready() -> void:
	# 状态机初始化
	if state_machine:
		state_machine.initialize(self)
	movement = get_node_or_null("Movement")

	_init_components()
		
## 初始化组件	
func _init_components():
	# 运动组件
	if movement:	
		movement.setup(self) # 注入宿主节点
		
func _physics_process(delta: float) -> void:
	_update_timer(delta)
	#处理状态机当前状态
	state_machine.physics_update(delta)
	#由组件计算当前应该拥有的速度
	movement.physics_update(delta)
	#更新朝向 
	_update_facing_direction()
	#应用最终移动
	move_and_slide()
	
func _update_timer(delta) -> void:
	#1、更新保护时间计时器
	if grace_duration_timer > 0:
		grace_duration_timer -= delta
	else:
		stop_grace_period()
	
## 播放动画	
func play_animation(anim_name: StringName = &"") -> void:
	#if current_animation != anim_name:
		#current_animation = anim_name
	_animation_state_machine.travel(anim_name)
	
#region	受击相关函数
## 被击晕	
func stun(override_duration:float) -> void:
	pass #TODO
	
## 开启受保护状态
func start_grace_period(override_duration:float) -> void:
	var num:float = override_duration if override_duration > 0 else grace_period
	if num > grace_duration_timer:
		grace_duration_timer = num
		in_grace_period = true
		
## 关闭受保护状态
func stop_grace_period() -> void:
	grace_duration_timer = 0
	in_grace_period = false

## 受击的主体函数，根据攻击Hit和自身状态来判断此次受击是否生效
func receive_hit(hit:Hit) -> Enums.HitResult:	
	print_debug(self, "<=",hit)
	if is_dead or immune: return Enums.HitResult.Ignored
	_last_hit_received = hit
	#if (_resetLastHitReceivedCor != null)
	#{
		#StopCoroutine(_resetLastHitReceivedCor);
	#}
	#_resetLastHitReceivedCor = StartCoroutine(ResetLastHitReceived());
	if hit.stun_type == Enums.StunType.Heavy and self is Player :
		stun(stun_duration * 1.8)
	if (in_grace_period && not hit.bypass_grace_period) or is_phasing:
		if hit.hit_source_type == Enums.HitSourceType.Default or \
		   hit.hit_source_type == Enums.HitSourceType.BypassBlock:
			return Enums.HitResult.Ignored
	if (not hit.is_projectile or self is not Player) \
		and hit.hit_source_type == Enums.HitSourceType.Default \
		and hit.source:
		start_grace_period(grace_period / 3.0)
		return Enums.HitResult.Parried
	if hit.hit_source_type == Enums.HitSourceType.Hazard:
		if hit_by_hazard_timer > 0:
			return Enums.HitResult.Ignored
		hit_by_hazard_timer = 0.2
	var dmg_added:int = 0
	if hit.spear_hit:
		pass
	if hit.is_blink:
		pass
	take_damage(hit, dmg_added)
	return Enums.HitResult.Success

## 
func take_damage(hit:Hit, dmg_added:int = 0) -> void:
	var num:int = hit.damage + dmg_added
	if self is not Player and hit.faction == Enums.Faction.Hazards and hit.damage < 4:
		num *= 10
	var _faction:Enums.Faction
	if self is not Player and hit.dealer is not Player:
		_faction = hit.faction
		if 	_faction == Enums.Faction.Enemy or _faction == Enums.Faction.Neutral:
			num *= 6
	if self is not Player:
		var num2:float = 1.0
		if hit.is_spell:
			pass
			#if (ArtifactInventory.IsActive<ArtifactStunOnce>() && !PlayerProfile.Current.skillSlots.Contains("Heal"))
			#{
				#num2 += 0.2f;
			#}
			#if (ArtifactInventory.IsActive<ArtifactRampingSpellDamage>())
			#{
				#num2 += ArtifactRampingSpellDamage.increase;
			#}
			#if (LevelManager.Player.Fury.IsFuryEffectActive(FuryModeEffect.IncreaseDamageSpells))
			#{
				#num2 += 0.501f;
			#}
		#}
		#else if (LevelManager.Player.Fury.IsFuryEffectActive(FuryModeEffect.IncreaseDamageAttacks))
		#{
			#num2 += 0.501f;
		#}
		#if (num2 > 1f)
		#{
			#num = Mathf.RoundToInt((float)num * num2);
		#}
	#}
	#if (this is Fjor && ArtifactInventory.IsActive<ArtifactFuryGainTradeoff>() && num != 0)
	#{
		#num++;
	#}
	if not stunned:
		num = roundi(num * damage_taken_multi_unstunned)
	if self is not Player:
		if hit.is_spell:
			#if (ArtifactInventory.IsActive<ArtifactManaOnSkill>())
			#{
				#num = Mathf.RoundToInt((float)num * 0.801f);
			#}
			pass
		else:
			#if (ArtifactInventory.IsActive<ArtifactManaRegen>() && LevelManager.ActiveSceneID != "prologuedream" && num > 3)
			#{
				#num = ((num > 8) ? Mathf.RoundToInt((float)num * 0.8f) : (num - 1));
			#}
			#if ((Stunned || AtDeathsDoor) && ArtifactInventory.IsActive<ArtifactDamageVsLowLife>() && num > 2)
			#{
				#num = ((num > 5) ? Mathf.RoundToInt((float)num * 1.201f) : (num + 1));
			#}
			pass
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
		if num5 == 0:num5 = 1
		num3 = maxi(0, num5 - ward.current_value)
		ward.reduce(num5)	
		#DivinumDebug.SpawnFallingText(Center.position.PlusY(55f), num5.ToString(), hit.knockback * 0.1f);
	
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
			if abs(hit.knockback.x > 40.0) or hit.knockback.y > 40.0 or hit.knockback.y < 40.0:
				face(-hit.x_direction) #TODO 
			receive_knockback_from(hit, num3)
			return	
	if not _at_deaths_door and at_deaths_door:
		if deaths_door_indicator:
			deaths_door_indicator.active(true)
	elif _at_deaths_door and not at_deaths_door and deaths_door_indicator:
		deaths_door_indicator.set_active(false)
	
	#if (hit != LevelManager.PoisonHit)
	#{
		#ReceivePoiseDamage((hit.type == HitSourceType.Hazard) ? ((int)(100f * hit.poiseDamageMultiplier)) : ((int)((float)num3 * hit.poiseDamageMultiplier)));
		#if (Stunned && (Mathf.Abs(hit.knockback.x) > 40f || hit.knockback.y > 40f || hit.knockback.y < 40f))
		#{
			#_flippable.Face(-hit.XDirection);
		#}
		#ReceiveKnockbackFrom(hit, (hit.type == HitSourceType.Hazard) ? 1 : num3);
	#}
	if (faction == Enums.Faction.Enemy or faction == Enums.Faction.Neutral) \
	and not target and not is_boss and hit.source:
		if hit.source is Player:
			target = hit.source
		#else if ((bool)gameObject.GetComponent<Combatant>())
		#{
			#Target = gameObject;
		#}
			
	#onHitReceived.Invoke(hit);
	var num6:float = grace_period * 0.5 if hit.hit_source_type == Enums.HitSourceType.BypassBlock else grace_period
	num6 *= hit.grace_period_multi
	if num3 > 0:
		#onDamageReceived.Invoke();
		#onDamageReceivedAmount?.Invoke(num3);
		if not hit.doesnt_cause_grace_period:
			start_grace_period(num6)
	elif not hit.doesnt_cause_grace_period:
		start_grace_period(num6 / 2.4)

func die(hit:Hit) -> void:
	pass
#
#public virtual void Die(Hit hit)
#{
	#if (this == null || IsDead || base.gameObject == null || !base.gameObject.activeInHierarchy)
	#{
		#return;
	#}
	#if ((bool)deathsDoorIndicator)
	#{
		#deathsDoorIndicator.SetActive(value: false);
	#}
	#IsDead = true;
	#onDeath.Invoke(hit);
	#onDeathGeneral.Invoke();
	#FSMOwner.UpdateBehaviour();
	#_movement.Collision.IgnoreCharacters = true;
	#_movement.Collision.DoesntPushOtherCharacters = true;
	#if (isBoss)
	#{
		#BossStatBar.current.RestoreColor();
		#EventCenter.Invoke(new BossDiedEvent(this));
	#}
	#if (!dontCleanupOnDeath)
	#{
		#if (!cleanupButKeepFSM)
		#{
			#FSMOwner.StopBehaviour();
			#FSMOwner.enabled = false;
		#}
		#Movement.StopForces();
		#Movement.enabled = false;
		#Animation.animator.enabled = false;
		#Renderer.enabled = false;
		#Renderer.color = Color.clear;
		#_col.enabled = false;
		#if ((bool)extraCollider)
		#{
			#extraCollider.enabled = false;
		#}
		#foreach (GameObject item in disableChildrenOnDeath)
		#{
			#if ((bool)item)
			#{
				#item.SetActive(value: false);
			#}
		#}
		#UnityEngine.Object.Destroy(base.gameObject, 2.5f);
	#}
	#foreach (Combatant summon in _summons)
	#{
		#summon.Die(_lastHitReceived);
	#}
	#_summons.Clear();
	#base.enabled = false;
	#EventCenter.Invoke(new EnemyDiedEvent(this));
	#if (LevelManager.MoneyDropsEnabled && CanDropMoney)
	#{
		#DropSpawner.DropMoney(moneyDrop, Center.position, hit);
	#}
	#if (hit != null)
	#{
		#if (lastTimeAnyoneGotHit > Time.time + 0.032f)
		#{
			#TimeManager.FreezeTicks(0.75f);
			#return;
		#}
		#TimeManager.FreezeTicks(0.75f + Mathf.Clamp(Mathf.FloorToInt((float)(Health.MaxValue + 30) / 20f), 1.5f, 3f));
		#lastTimeAnyoneGotHit = Time.time;
	#}
#}
func receive_knockback_from(hit:Hit , dmgAfterAbsorption:float) -> void:
	pass
#endregion	

#region	攻击相关函数
## 攻击	
func deal_hit(hit:Hit, target:Node2D) -> Enums.HitResult:
	#print_debug(hit, target)
	hit.dealer = self
	if hit.source_facing_direction_is_hit_direction:
		hit.override_hit_direction(facing_direction)
	var hit_result:Enums.HitResult = hit.apply(self, center, target)
	match hit_result:
		Enums.HitResult.Success:
			#onHitDealt.Invoke(hit);
			pass
		Enums.HitResult.Parried:
			#OnGotParried(hit);
			#if (!CompareTag("Player"))
			#{
				#int amount = 3 + Mathf.RoundToInt((float)Poise.MaxValue * poiseReducedPercentOnGotBlocked * 0.66f);
				#ReceivePoiseDamage(amount);
				#float num2 = Mathf.Sign(Center.position.x - hit.Target.Center.position.x);
				#Vector2 kb2 = new Vector2(num2 * (100f + hit.knockback.x / 3f), 20f + hit.knockback.y / 2f);
				#ApplyKnockback(kb2, hit.knockbackType);
				#StartGracePeriod();
			#}
			#(target as Combatant)?.ParrySuccess(hit);
			pass
		Enums.HitResult.PerfectBlocked:
			#if (!hit.IsProjectile && !hit.isShockwave && !(_lastTimeGotPerfectBlocked > Time.time - 0.26f))
			#{
				#_lastTimeGotPerfectBlocked = Time.time;
				#if (_poise.MaxValue < 5)
				#{
					#Stun(2.5f);
				#}
				#else
				#{
					#int amount2 = 6 + Mathf.RoundToInt((float)Poise.MaxValue * poiseReducedPercentOnGotBlocked);
					#ReceivePoiseDamage(amount2);
				#}
				#float num3 = -FacingDirection;
				#Vector2 kb3 = (IsGrounded ? new Vector2(num3 * 170f, 110f) : new Vector2(num3 * 120f, 40f));
				#ApplyKnockback(kb3, KnockbackType.Parry);
				#onPerfectBlocked.Invoke(hit);
			#}
			pass
		Enums.HitResult.Blocked:
			#if (!hit.IsProjectile)
			#{
				#float num = Mathf.Sign(Center.position.x - hit.Target.Center.position.x);
				#Vector2 kb = new Vector2(num * 100f, 60f);
				#ApplyKnockback(kb, hit.knockbackType);
			#}
			pass
		Enums.HitResult.Ignored:
			pass
	return hit_result
#endregion	

## 设置速度并根据条件设置翻转逻辑
#func set_character_velocity(_velocity: Vector2, _flip_based_on_velocity:bool = true) -> void:
	##print("set_character_velocity:",_velocity)
	#set_velocity(_velocity)
	#if _flip_based_on_velocity : _update_facing_direction()
	
## 延时到下一帧切换状态机状态	
#func change_state_delay(state_name) -> void:
	#await get_tree().physics_frame
	#state_machine.change_state(state_name)
			
#给攻击状态中转做的桥接，动画无法直接调用状态中的函数
func on_anim_event(event_name: String) -> void:
	var state:BaseState = state_machine.current_state
	if state.has_method("on_anim_event"):
		state.on_anim_event(event_name)	
	
## 更新朝向 需要子类自行处理
func _update_facing_direction() -> void:
	pass
	
func face(inverse:bool = false) -> void:
	pass
# =========================================================
# 信号回调
# =========================================================
