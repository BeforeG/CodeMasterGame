extends Node
class_name Hit

##武器ID
var weapon_id:int
##基础伤害	
var damage:int = 1
##破韧倍率, 对敌人架势/韧性的伤害倍率。
var poise_damage_multiplier:float = 1.0	
##击退向量, 命中后产生的 X/Y 击退力量
var knockback:Vector2 = Vector2(50.0, 50.0)
##近距离击退倍率, 目标距离过近时的击退修正
var knockback_proximity_multiplier:float = 1.0
##击退距离上限, 近距离击退修正的最大计算距离
var knockback_proximity_max_distance:float = 50.0
##击退距离下限
const knock_back_proximity_min_distance:float = 25.0
##伤害类型, 区分普通攻击、法术、投射物等来源 
var hit_source_type:Enums.HitSourceType
##击退类型, 决定击退计算方式	
var knockback_type:Enums.KnockbackType
##晕眩类型, 决定命中后的硬直或眩晕类型
var stun_type:Enums.StunType
##不产生 Grace 时间, 命中后是否不赋予目标无敌保护时间	
var doesnt_cause_grace_period:bool
##是否冲击波, 标识该伤害是否来自冲击波	
var is_shockwave:bool
##是否长枪攻击, 标识是否为长枪命中	
var spear_hit:bool
##命中方向随朝向, 是否根据攻击者朝向确定击退方向	
var source_facing_direction_is_hit_direction:bool = true
##Grace 倍率, 命中保护时间的倍率	
var grace_period_multi:float = 1.0
##绕过 Grace, 是否忽略目标当前的命中保护时间	
var bypass_grace_period:bool
##是否法术伤害, 标识伤害是否属于技能/法术	
var is_spell:bool
##是否带毒, 是否附加中毒效果	
var poisonous:bool
##中毒概率, 触发中毒的概率	
var poison_chance:float = 1.0
##是否闪现伤害, 标识是否由 Blink/瞬移产生	
var is_blink:bool

var _do_override_hit_direction:bool
var _overriden_hit_direction:int
##附加效果, 命中成功后执行的额外效果	
#var _effects:HitEffectBase[]
@warning_ignore("unused_private_class_variable")
var _effects:Array[Node2D] = []
## 是否为投射物
var is_projectile:bool:
	get:
		return get_parent().get_node("AreaOfEffect").query_collision_mask == 9 #"Projectile"
var source:Node2D
var original_source:String
var source_center:Node2D
var target:Node2D
var x_direction:int:
	get:
		if _do_override_hit_direction:
			return _overriden_hit_direction
		if target and source_center:
			return signi(target.center.global_position.x - source_center.global_position.x)
		return 1
var faction:Enums.Faction
var dealer:Character

func set_data(data:HitData) -> void:
	weapon_id = data.weapon_id
	damage = data.damage
	poise_damage_multiplier = data.poise_damage_multiplier
	knockback = data.knockback
	knockback_proximity_multiplier = data.knockback_proximity_multiplier
	knockback_proximity_max_distance = data.knockback_proximity_max_distance
	hit_source_type = data.hit_source_type
	knockback_type = data.knockback_type
	stun_type = data.stun_type
	doesnt_cause_grace_period = data.doesnt_cause_grace_period
	is_shockwave = data.is_shockwave
	spear_hit = data.spear_hit
	source_facing_direction_is_hit_direction = data.source_facing_direction_is_hit_direction
	grace_period_multi = data.grace_period_multi
	bypass_grace_period = data.bypass_grace_period
	is_spell = data.is_spell
	poisonous = data.poisonous
	poison_chance = data.poison_chance
	is_blink = data.is_blink

func override_hit_direction(dir:int) -> void:
	_do_override_hit_direction = true
	_overriden_hit_direction = dir

func apply(_target:Node2D, _source:Node2D = null, _source_center:Node2D = null)-> Enums.HitResult:
	target = _target
	if _source:
		source = _source
	if _source_center:
		source_center = _source_center

	var result:Enums.HitResult = target.receive_hit(self)
	if result == Enums.HitResult.Success:
		apply_all_effects()
	return result

##应用粒子效果
func apply_all_effects() -> void:
	pass

#private void ApplyAllEffects()
#{
	#_effects = GetComponents<HitEffectBase>();
	#HitEffectBase[] effects = _effects;
	#foreach (HitEffectBase hitEffectBase in effects)
	#{
		#if (hitEffectBase.enabled)
		#{
			#hitEffectBase.Apply(this, Source, Target, SourceCenter);
		#}
	#}
#}
## 计算衰减后的击退倍率
func calc_knockback_penalized_multi() -> float:
	if not source:
		return 1.0
	if not target:
		return 1.0
	var value:float = absf(target.center.global_position.x - source.global_position.x)
	var t:float = inverse_lerp(25.0, knockback_proximity_max_distance, value)
	return lerpf(1.0, knockback_proximity_multiplier, t)

## 计算相对于伤害的 X 轴击退值
func calc_knockback_x_rel_to_dmg() -> float:
	var num:float = 1.15
	var num2:float = 6.4
	return 150.0 / (1 + exp(-num * (damage - num2)))
