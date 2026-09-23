# damage_info.gd
class_name DamageInfo
extends RefCounted

## 一次伤害的完整描述，在 Hitbox → Hurtbox → Health → Character 之间传递。

# ===== 核心数据 =====
var amount: int = 0                      # 基础伤害值
var type: DamageType = null              # 伤害类型资源（可空）

# ===== 来源信息 =====
var attacker: Node2D = null              # 攻击者节点
var source_position: Vector2 = Vector2.ZERO   # 伤害来源位置（用于击退方向、VFX 位置）

# ===== 击退 =====
var knockback_force: float = 0.0         # 击退力度
var knockback_direction: Vector2 = Vector2.ZERO   # 击退方向（为空时按来源位置算）

# ===== 命中规则 =====
var hit_multiple: bool = false           # 是否可命中多个目标
var ignore_invincible: bool = false      # 是否无视无敌

# ===== 可选扩展 =====
var is_critical: bool = false            # 是否暴击
var hit_stop_frames: int = 0             # 命中停顿帧数

# ===== 计算最终伤害 =====
func get_final_damage() -> int:
	var mult := 1.0
	if type:
		mult = type.damage_multiplier
	if is_critical:
		mult *= 1.5
	return max(0, int(amount * mult))

# ===== 获取击退方向 =====
func get_knockback_direction(target_position: Vector2) -> Vector2:
	if knockback_direction != Vector2.ZERO:
		return knockback_direction.normalized()
	if attacker:
		return (target_position - attacker.global_position).normalized()
	if source_position != Vector2.ZERO:
		return (target_position - source_position).normalized()
	return Vector2.ZERO

# ===== 获取最终击退力度 =====
func get_final_knockback() -> float:
	var mult := 1.0
	if type:
		mult = type.knockback_multiplier
	return knockback_force * mult
