class_name CounterBox
extends Area2D

signal counter(hurtbox: HurtBox)   # 攻击方订阅自己的 CounterBox

var counter_targets: Array = []

func _ready():
	monitoring = false
	monitorable = false
	visible = false
	area_entered.connect(_on_area_entered)

# 动画帧调用：开判定
func activate():
	counter_targets.clear()
	set_deferred("monitoring", true)
	visible = true

# 动画帧调用：关判定
func deactivate():
	set_deferred("monitoring", false)
	visible = false
	print("deactivate()",visible," ",monitoring)

func _on_area_entered(area: Area2D):
	if area is HurtBox:
		_try_counter(area)

func _try_counter(hurtbox: HurtBox):
	var target = hurtbox.owner
	print(target in counter_targets, target.can_be_stunned)
	if (target == null 
		|| target in counter_targets 
		|| not target.can_be_stunned
		|| not hurtbox.has_method("take_counter")):
		return
	counter_targets.append(target)

	hurtbox.take_counter(self)        #调用hurtbox的方法
	counter.emit(hurtbox)             #使用信号告知攻击方此次攻击命中
