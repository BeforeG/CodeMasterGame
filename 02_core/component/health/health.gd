# health.gd
class_name Health
extends Node

## 血量组件。只管数值、扣血、判死。
## 不碰状态机、无敌、VFX，只发信号让别人响应。

#signal damaged(info: DamageInfo)           # 受到伤害
signal healed(current: int, amount: int)   # 被治疗
#signal died(info: DamageInfo)              # 死亡
signal health_changed(current: int, max_value: int)   # 血量变化（UI 用）

var max_health: int = 0
var current_health: int = 0

func init_health(value:int) -> void:
	max_health = value
	current_health = value

# ===== 扣血 =====
#func take_damage(info: DamageInfo) -> void:
	#if current_health <= 0:
		#return                              # 已死，不再处理
#
	#var final_damage := info.get_final_damage()
	#current_health = max(0, current_health - final_damage)
#
	#damaged.emit(info)
	#health_changed.emit(current_health, max_health)
#
	#if current_health <= 0:
		#died.emit(info)

# ===== 治疗 =====
func heal(amount: int) -> void:
	if current_health <= 0:
		return                              # 死了不能治
	if amount <= 0:
		return

	var before := current_health
	current_health = min(current_health + amount, max_health)
	var actual := current_health - before

	if actual > 0:
		healed.emit(current_health, actual)
		health_changed.emit(current_health, max_health)

# ===== 查询 =====
func is_alive() -> bool:
	return current_health > 0

func is_full() -> bool:
	return current_health >= max_health

func get_ratio() -> float:
	if max_health <= 0:
		return 0.0
	return float(current_health) / float(max_health)

# ===== 重置（复活用） =====
func reset() -> void:
	current_health = max_health
	health_changed.emit(current_health, max_health)


#废弃
#extends Node
#class_name HealthComponent
#
#var max_health:float
#var current_health:float
#
#signal unit_damaged(hit_box:HitBox)
#signal unit_health(amount:float)
#signal unit_die
#
#func init_health(value:float) -> void:
	#max_health = value
	#current_health = value
#
#func take_damaged(hit_box:HitBox) -> void:
	##print("hit_box.damage==",hit_box.damage)
	#if current_health > 0:
		#current_health -= hit_box.damage
	#if current_health <= 0:
		#die()
	#else:
		#unit_damaged.emit(hit_box)
		#
#func health(value:float) -> void:
	#if current_health >= max_health: return
	#current_health = min(max_health, current_health + value)
	#unit_health.emit(value)
		#
#func die() -> void:
	#current_health = 0
	#unit_die.emit()
	

	
	
	
#extends Node
#class_name HealthComponent
#
#signal died   # 死亡信号
#signal health_changed(health_percent:float)  # 血量变化信号
#
#@export var max_health: float = 5   # 最大血量值
#@onready var current_health = max_health  # 当前血量值
#
## 用于计算当前血量所占的百分比
#func get_health_percent():
	#if current_health <= 0:
		#return 0
	#return min(current_health / max_health, 1)
#
## 处理受到伤害的逻辑
#func get_damage(damage_value:float):
	#current_health = max(current_health-damage_value, 0)
	#health_changed.emit(get_health_percent())  #触发血量变化信号
	#check_death()
#
## 用于检测血量是否小于等于0
#func check_death():
	#if current_health <= 0:
		#died.emit() # 触发死亡信号
#
## 负责血量升级逻辑
#func upgrade(value):
	#current_health = min(max_health, current_health+value)
	#health_changed.emit(get_health_percent())
	
