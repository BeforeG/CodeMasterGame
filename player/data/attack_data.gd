extends CombatData
class_name AttackData

@export var attack_velocity:Vector2 = Vector2(0.0 ,0.0)  #角色攻击速度向量
@export var velocity_duration:float = 0    #技能持续时间
@export var allow_gravity:bool = false    #技能是否受重力影响
@export var flip_based_on_velocity: bool = true #是否根据速度方向翻转角色
