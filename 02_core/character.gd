## 角色抽象类
extends CharacterBody2D
class_name Character

#角色参数
@export var max_hp:int = 100

#节点初始化
#精灵图
@warning_ignore("unused_private_class_variable")
@onready var _sprite:Node2D = $Sprite2D
#动画
@onready var _animation_tree:AnimationTree = $AnimationTree
@onready var _animation_state_machine:AnimationNodeStateMachinePlayback = _animation_tree.get("parameters/playback")
#状态机
@onready var state_machine: StateMachine = $StateMachine
#运动组件
var movement:Movement
#生命组件
var health:Health
# 中心点
var center:Marker2D

var current_animation: String = ""      # 当前动画名称
var facing_direction:int = 1            # 朝向
var direction: float = 0                # 水平方向向量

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
	#处理状态机当前状态
	state_machine.physics_update(delta)
	#由组件计算当前应该拥有的速度
	movement.physics_update(delta)
	#更新朝向 
	_update_facing_direction()
	#应用最终移动
	move_and_slide()
	
## 播放动画	
func play_animation(anim_name: StringName = &"") -> void:
	#if current_animation != anim_name:
		#current_animation = anim_name
	_animation_state_machine.travel(anim_name)
	
## 受击	
func receive_hit(hit:Hit) -> Enums.HitResult:	
	print_debug(hit)
	return Enums.HitResult.Success
	
#public virtual HitResult ReceiveHit(Hit hit)
#{
	#if (IsDead)
	#{
		#return HitResult.Ignored;
	#}
	#if (immune)
	#{
		#return HitResult.Ignored;
	#}
	#_lastHitReceived = hit;
	#if (_resetLastHitReceivedCor != null)
	#{
		#StopCoroutine(_resetLastHitReceivedCor);
	#}
	#_resetLastHitReceivedCor = StartCoroutine(ResetLastHitReceived());
	#if (hit.stunType == StunType.Heavy && this is Fjor && (!ArtifactInventory.IsActive<ArtifactStunImmune>() || !((ArtifactShieldOnce)ArtifactInventory.GetArtifactByID("ShieldOnce")).IsReady))
	#{
		#Stun(stunDuration * 1.8f);
	#}
	#if (inGracePeriod && !hit.bypassGracePeriod)
	#{
		#HitSourceType type = hit.type;
		#if (type == HitSourceType.Default || type == HitSourceType.BypassBlock)
		#{
			#return HitResult.Ignored;
		#}
	#}
	#if (IsPhasing)
	#{
		#HitSourceType type = hit.type;
		#if (type == HitSourceType.Default || type == HitSourceType.BypassBlock)
		#{
			#return HitResult.Ignored;
		#}
	#}
	#if ((!hit.IsProjectile || !(this is Fjor)) && hit.type == HitSourceType.Default && (bool)hit.Source.GetComponent<Combatant>() && _anticipatingParry && (!parryOnlyIfFacingTarget || Flippable.IsFacingTransform(hit.SourceCenter)))
	#{
		#StartGracePeriod(gracePeriod / 3f);
		#return HitResult.Parried;
	#}
	#if (hit.type == HitSourceType.Hazard)
	#{
		#if (Time.time - _lastTimeHitByHazard <= 0.2f)
		#{
			#return HitResult.Ignored;
		#}
		#_lastTimeHitByHazard = Time.time;
	#}
	#int num = 0;
	#if (hit.SpearHit)
	#{
		#num += Mathf.RoundToInt(Mathf.Lerp(0f, (float)SystemRandom.Range(1, 3) + (float)hit.damage * 0.2f, SqrDistanceToPlayer / 6900f));
	#}
	#if (this is Fjor && hit.type != HitSourceType.Hazard && ArtifactInventory.IsActive<ArtifactShieldOnce>())
	#{
		#ArtifactShieldOnce artifactShieldOnce = (ArtifactShieldOnce)ArtifactInventory.GetArtifactByID("ShieldOnce");
		#if (artifactShieldOnce.IsReady)
		#{
			#artifactShieldOnce.Trigger();
			#StartGracePeriod(gracePeriod / 2f);
			#return HitResult.Blocked;
		#}
	#}
	#if (hit.isBlink)
	#{
		#num += _hitsTakenFromBlink * 2;
		#_hitsTakenFromBlink++;
	#}
	#TakeDamage(hit, num);
	#return HitResult.Success;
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
