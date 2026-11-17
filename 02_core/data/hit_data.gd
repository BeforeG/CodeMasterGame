extends Resource
class_name HitData

##武器ID
@export var weapon_id:int
##基础伤害	
@export var damage:int = 1
##破韧倍率, 对敌人架势/韧性的伤害倍率。
@export var poise_damage_multiplier:float = 1.0	
##击退向量, 命中后产生的 X/Y 击退力量
@export var knockback:Vector2 = Vector2(50.0, 50.0)
##近距离击退倍率, 目标距离过近时的击退修正
@export var knockback_proximity_multiplier:float = 1.0
##击退距离上限, 近距离击退修正的最大计算距离
@export var knockback_proximity_max_distance:float = 50.0
##伤害类型, 区分普通攻击、法术、投射物等来源 
@export var hit_source_type:Enums.HitSourceType
##击退类型, 决定击退计算方式	
@export var knockback_type:Enums.KnockbackType
##晕眩类型, 决定命中后的硬直或眩晕类型
@export var stun_type:Enums.StunType
##不产生 Grace 时间, 命中后是否不赋予目标无敌保护时间	
@export var doesnt_cause_grace_period:bool
##是否冲击波, 标识该伤害是否来自冲击波	
@export var is_shockwave:bool
##是否长枪攻击, 标识是否为长枪命中	
@export var spear_hit:bool
##命中方向随朝向, 是否根据攻击者朝向确定击退方向	
@export var source_facing_direction_is_hit_direction:bool = true
##Grace 倍率, 命中保护时间的倍率	
@export var grace_period_multi:float = 1.0
##绕过 Grace, 是否忽略目标当前的命中保护时间	
@export var bypass_grace_period:bool
##是否法术伤害, 标识伤害是否属于技能/法术	
@export var is_spell:bool
##是否带毒, 是否附加中毒效果	
@export var poisonous:bool
##中毒概率, 触发中毒的概率	
@export var poison_chance:float = 1.0
##是否闪现伤害, 标识是否由 Blink/瞬移产生	
@export var is_blink:bool
