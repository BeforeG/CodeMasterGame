# hurtbox.gd
class_name HurtBox
extends Area2D

## 受击框。被对方 Hitbox 检测，收到伤害后转发信号。
## 不扣血、不切状态，只负责"被打了"和"无敌开关"。

signal hurt(info: DamageInfo)          # 收到伤害
signal stunned(counter_box: CounterBox)        # 被弹反

# ===== 无敌 =====
var is_invincible := false

func _ready() -> void:
	monitoring = false                 # 不主动检测
	monitorable = true                 # 但能被检测到

# ===== 被 Hitbox 调用 =====
func take_hit(info: DamageInfo) -> void:
	if is_invincible and not info.ignore_invincible:
		return
	hurt.emit(info)
	
func take_counter(counter_box:CounterBox) -> void:
	stunned.emit(counter_box)

# ===== 无敌开关 =====
func set_invincible(v: bool) -> void:
	is_invincible = v
	visible = not v 
	set_deferred("monitorable", not v)  # 延迟到物理帧安全时机执行
				


#废弃
#extends Area2D
#class_name HurtBox
#
#signal take_damaged(hit_box:HitBox)
#
#func get_hurt(hit_box:HitBox) -> void:
	#take_damaged.emit(hit_box)
	
