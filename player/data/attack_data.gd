extends CombatData
class_name AttackData

@export var keep_velocity: bool = false              # 是否保持原速度
@export var attack_velocity: Vector2 = Vector2.ZERO  # 攻击位移速度
@export var velocity_duration: float = 0.0           # 位移持续时间
@export var allow_gravity: bool = false              # 位移期间是否受重力
@export var flip_based_on_velocity: bool = true      # 是否根据位移方向翻转角色
