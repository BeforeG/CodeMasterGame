# hitbox.gd
class_name HitBox
extends Area2D

signal hit(hurtbox: HurtBox)   # 攻击方订阅自己的 Hitbox

var damage_info: DamageInfo    # 本次攻击的伤害信息
var hit_targets: Array = []

func _ready():
	monitoring = false
	monitorable = false
	visible = false
	area_entered.connect(_on_area_entered)

# 设置本次攻击的 DamageInfo 状态机中的 攻击状态 在enter方法中调用
func set_damage_info(info: DamageInfo):
	damage_info = info

# 动画帧调用：开判定
func activate():
	hit_targets.clear()
	set_deferred("monitoring", true)
	visible = true

# 动画帧调用：关判定
func deactivate():
	set_deferred("monitoring", false)
	visible = false

func _on_area_entered(area: Area2D):
	if area is HurtBox:
		_try_hit(area)

func _try_hit(hurtbox: HurtBox):
	if damage_info == null:
		return
	var target = hurtbox.owner
	if (target == null 
	  || target in hit_targets
	  || not hurtbox.has_method("take_hit")):
		return
	hit_targets.append(target)

	# 填充来源信息
	damage_info.attacker = owner
	damage_info.source_position = global_position

	hurtbox.take_hit(damage_info) #调用hurtbox的方法
	hit.emit(hurtbox)             #使用信号告知攻击方此次攻击命中，做后续的震屏，命中停顿，音效， 连击计数

	# TODO这里暂时先不做判断
	#if not damage_info.hit_multiple:
		#deactivate()


#废弃
#extends Area2D
#class_name HitBox
#
#signal hit #击中反馈信号
#
#@export var damage:int = 1 #基础伤害
#@export var hit_multiple:bool = false #是否具有群杀能力
#
#func _ready() -> void:
	#area_entered.connect(on_area_entered)
	#body_entered.connect(on_body_entered)
#
## 触发对方的get_hurt函数，传递伤害值
#func apply_hit(hurt_box: Area2D):
	#if hurt_box.has_method("get_hurt"):
		#hurt_box.get_hurt(self)
	#set_deferred("monitoring", hit_multiple)
#
#func on_area_entered(area:Area2D) -> void:
	#hit.emit()
	#apply_hit(area)
#
#@warning_ignore("unused_parameter")	
#func on_body_entered(body:Node2D) -> void:
	#hit.emit()
