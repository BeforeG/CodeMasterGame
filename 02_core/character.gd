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
# 生命组件
var health:Health

var faction:Enums.Faction = Enums.Faction.Enemy

var center:Marker2D                     # 中心点
var current_animation: String = ""      # 当前动画名称
var facing_direction:int = 1            # 朝向
var direction: float = 0                # 水平方向向量

var is_dead:bool = false                # 角色是否死亡
var immune:bool  = false                # 角色免疫
var in_grace_period:bool = false        # 是否处于被命中的保护时间
var grace_period:float = 0.1            # 保护时间
var grace_duration_timer:float = 0      # 保护时间Timer
var is_phasing:bool = false             # 处于灵体状态

var hit_by_hazard_timer:float = 0       #被陷阱伤害计时器

var _last_hit_received:Hit              #最近一次受击
var stun_duration:float = 1.2           #眩晕事件

@onready var label: Label = $Label
func _process(_delta: float) -> void:
	# 推荐：直接获取当前状态名称字符串
	label.text = str(_animation_state_machine.get_current_node())
	pass

func _ready() -> void:
	# 状态机初始化
	if state_machine:
		state_machine.initialize(self)

	movement = get_node_or_null("Movement")
	health = get_node_or_null("HealthComponent")

	_init_components()
		
## 初始化组件	
func _init_components():
	# 运动组件
	if movement:	
		movement.setup(self) # 注入宿主节点
	# 生命组件
	if health:
		health.init_health(max_hp)
		#health.damaged.connect(_on_damaged)
		#health.died.connect(_on_died)
		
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
	
	
func stun(override_duration:float) -> void:
	pass #TODO
	
func start_grace_period(override_duration:float) -> void:
	var num:float = override_duration if override_duration > 0 else grace_period
	if num > grace_duration_timer:
		grace_duration_timer = num
		in_grace_period = true

func stop_grace_period() -> void:
	grace_duration_timer = 0
	in_grace_period = false

## 受击	
func receive_hit(hit:Hit) -> Enums.HitResult:	
	print_debug(hit)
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
	var dmg_added:float = 0
	if hit.spear_hit:
		pass
	if hit.is_blink:
		pass
	take_damage(hit, dmg_added)
	return Enums.HitResult.Success

func take_damage(hit:Hit, dmg_added:int = 0) -> void:
	var num:int = hit.damage + dmg_added
	if self is not Player and hit.faction == Enums.Faction.Hazards and hit.damage < 4:
		num *= 10
	????	
#protected void TakeDamage(Hit hit, int dmgAdded = 0)
#{
	#int num = hit.damage + dmgAdded;
	#if (!(this is Fjor) && hit.Faction == Faction.Hazards && hit.damage < 4)
	#{
		#num *= 10;
	#}
	#Faction faction;
	#if (!(this is Fjor) && !(hit.Dealer is Fjor))
	#{
		#faction = hit.Faction;
		#if (faction == Faction.Enemy || faction == Faction.Neutral)
		#{
			#num *= 6;
		#}
	#}
	#if (!(this is Fjor))
	#{
		#float num2 = 1f;
		#if (hit.isSpell)
		#{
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
	#if (!Stunned)
	#{
		#num = Mathf.RoundToInt((float)num * damageTakenMultiUnstunned);
	#}
	#if (!(this is Fjor))
	#{
		#if (hit.isSpell)
		#{
			#if (ArtifactInventory.IsActive<ArtifactManaOnSkill>())
			#{
				#num = Mathf.RoundToInt((float)num * 0.801f);
			#}
		#}
		#else
		#{
			#if (ArtifactInventory.IsActive<ArtifactManaRegen>() && LevelManager.ActiveSceneID != "prologuedream" && num > 3)
			#{
				#num = ((num > 8) ? Mathf.RoundToInt((float)num * 0.8f) : (num - 1));
			#}
			#if ((Stunned || AtDeathsDoor) && ArtifactInventory.IsActive<ArtifactDamageVsLowLife>() && num > 2)
			#{
				#num = ((num > 5) ? Mathf.RoundToInt((float)num * 1.201f) : (num + 1));
			#}
		#}
	#}
	#int num3 = num;
	#if (this is Fjor)
	#{
		#num3 = Mathf.Max(0, num - Ward.CurrentValue);
		#Ward.Reduce(num);
	#}
	#else if ((bool)Ward && (int)Ward > 0)
	#{
		#float num4 = num;
		#if (hit.isSpell)
		#{
			#num4 *= 0.66f;
		#}
		#else if (hit.IsProjectile)
		#{
			#num4 = ((!(hit.Source == base.transform)) ? (num4 * 0.75f) : (num4 * 0.33f));
		#}
		#int num5 = Mathf.FloorToInt(num4);
		#if (num5 == 0)
		#{
			#num5 = 1;
		#}
		#num3 = Mathf.Max(0, num5 - Ward.CurrentValue);
		#Ward.Reduce(num5);
		#DivinumDebug.SpawnFallingText(Center.position.PlusY(55f), num5.ToString(), hit.knockback * 0.1f);
	#}
	#bool atDeathsDoor = AtDeathsDoor;
	#if (this is Fjor && hit.type == HitSourceType.Hazard && ArtifactInventory.IsActive<ArtifactShieldOnce>())
	#{
		#ArtifactShieldOnce artifactShieldOnce = (ArtifactShieldOnce)ArtifactInventory.GetArtifactByID("ShieldOnce");
		#if (artifactShieldOnce.IsReady)
		#{
			#artifactShieldOnce.Trigger();
			#StartGracePeriod(gracePeriod / 2f);
		#}
		#else
		#{
			#Health.Reduce(num3);
		#}
	#}
	#else
	#{
		#Health.Reduce(num3);
	#}
	#DivinumDebug.SpawnFallingText(Center.position.PlusY(35f), num3.ToString(), hit.knockback * 0.1f);
	#if (Health.CurrentValue <= 0)
	#{
		#Die(hit);
		#if (IsDead)
		#{
			#if (Mathf.Abs(hit.knockback.x) > 40f || hit.knockback.y > 40f || hit.knockback.y < 40f)
			#{
				#_flippable.Face(-hit.XDirection);
			#}
			#ReceiveKnockbackFrom(hit, num3);
			#return;
		#}
	#}
	#if (!atDeathsDoor && AtDeathsDoor)
	#{
		#if ((bool)deathsDoorIndicator)
		#{
			#deathsDoorIndicator.SetActive(value: true);
		#}
	#}
	#else if (atDeathsDoor && !AtDeathsDoor && (bool)deathsDoorIndicator)
	#{
		#deathsDoorIndicator.SetActive(value: false);
	#}
	#if (hit != LevelManager.PoisonHit)
	#{
		#ReceivePoiseDamage((hit.type == HitSourceType.Hazard) ? ((int)(100f * hit.poiseDamageMultiplier)) : ((int)((float)num3 * hit.poiseDamageMultiplier)));
		#if (Stunned && (Mathf.Abs(hit.knockback.x) > 40f || hit.knockback.y > 40f || hit.knockback.y < 40f))
		#{
			#_flippable.Face(-hit.XDirection);
		#}
		#ReceiveKnockbackFrom(hit, (hit.type == HitSourceType.Hazard) ? 1 : num3);
	#}
	#faction = this.faction;
	#if ((faction == Faction.Enemy || faction == Faction.Neutral) && !Target && !isBoss && (bool)hit.Source)
	#{
		#GameObject gameObject = hit.Source.gameObject;
		#if (gameObject.CompareTag("Player") && ScreenUtility.ScreenRectWorldSpace.Contains(gameObject.transform.position))
		#{
			#Target = gameObject;
		#}
		#else if ((bool)gameObject.GetComponent<Combatant>())
		#{
			#Target = gameObject;
		#}
	#}
	#onHitReceived.Invoke(hit);
	#float num6 = ((hit.type == HitSourceType.BypassBlock) ? (gracePeriod / 2f) : gracePeriod);
	#num6 *= hit.gracePeriodMulti;
	#if (num3 > 0)
	#{
		#onDamageReceived.Invoke();
		#onDamageReceivedAmount?.Invoke(num3);
		#if (!hit.doesntCauseGracePeriod)
		#{
			#StartGracePeriod(num6);
		#}
	#}
	#else if (!hit.doesntCauseGracePeriod)
	#{
		#StartGracePeriod(num6 / 2.4f);
	#}
#}

## 攻击	
func deal_hit(hit:Hit, target:Node2D) -> Enums.HitResult:
	#print_debug(hit, target)
	hit.dealer = self
	if hit.source_facing_direction_is_hit_direction:
		hit.override_hit_direction(facing_direction)
	var hit_result:Enums.HitResult = hit.apply(self, center, target)
	match hit_result:
		Enums.HitResult.Success:
			pass
		Enums.HitResult.Parried:
			pass
		Enums.HitResult.PerfectBlocked:
			pass
		Enums.HitResult.Blocked:
			pass
		Enums.HitResult.Ignored:
			pass
	return hit_result
	

	#HitResult hitResult = hit.Apply(base.transform, Center, target);
	#switch (hitResult)
	#{
	#case HitResult.Success:
		#onHitDealt.Invoke(hit);
		#break;
	#case HitResult.Parried:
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
		#break;
	#case HitResult.PerfectBlocked:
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
		#break;
	#case HitResult.Blocked:
		#if (!hit.IsProjectile)
		#{
			#float num = Mathf.Sign(Center.position.x - hit.Target.Center.position.x);
			#Vector2 kb = new Vector2(num * 100f, 60f);
			#ApplyKnockback(kb, hit.knockbackType);
		#}
		#break;
	#default:
		#throw new ArgumentOutOfRangeException();
	#case HitResult.Ignored:
		#break;
	#}
	#return hitResult;
#}
	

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
	
# =========================================================
# 信号回调
# =========================================================
#region	信号回调
	
#endregion
