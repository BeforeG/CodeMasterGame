extends Node
class_name Stat

# 信号定义
## 比例变化时触发 (用于 UI 动画)
signal proportion_changed(delta_ratio:float)  
## 耗尽时触发
signal depleted 
## 被扣除时触发                               
signal reduced 
## 被恢复时触发                                
signal restored
## 满状态时触发                               
signal become_full                             

## 初始化是否为满
@export var start_with_full: bool = true
## 属性最大值
@export var max_value: int = 100:
	set(value):
		var new_max = maxi(1, value) # 最大不能小于1
		if new_max != max_value:
			max_value = new_max
			# 确保当前值不超过新的最大值
			current_value = mini(current_value, max_value)
			_notify_proportion_change()

## 属性当前值
@export var current_value: int = -1:
	set(value):
		var safe_value = clampi(value, 0, max_value)
		if safe_value != current_value:
			# 记录变化前的值
			previous_value = current_value if current_value != -1 else 0
			current_value = safe_value
			_notify_proportion_change()
			
var previous_value: int = 0

## 属性百分比
var percentage_full: float:
	get:
		return float(current_value) / float(max_value) if max_value > 0 else 0.0

## 是否满属性值	
var is_full: bool:
	get:
		return current_value >= max_value

## 是否耗尽
var is_depleted: bool:
	get:
		return current_value <= 0

func _ready() -> void:
	start()

## 设置最大值
func set_max_and_current_value(value: int) -> void:
	previous_value = current_value
	max_value = maxi(1, value)
	current_value = maxi(1, value)
	_notify_proportion_change()

## 设置当前值
func set_value(value: int) -> void:
	var safe_value = clampi(value, 0, max_value)
	if safe_value != current_value:
		previous_value = current_value
		current_value = safe_value

## 消耗所有属性值
func spend_all() -> void:
	spend(current_value)

## 消耗属性值，如果不够返回 false
func spend(amount: int) -> bool:
	if amount > current_value:
		return false
	
	var old_value:int = current_value
	change(-amount)
	
	if old_value > 0 and amount > 0:
		reduced.emit()
	return true
	
## 强制扣除属性值，不管够不够
func reduce(amount: int) -> void:
	if amount > 0:
		var old_value:int = current_value
		change(-amount)
		if old_value > 0:
			reduced.emit()

## 恢复到指定值
func restore_up_to(amount: int) -> void:
	if _check_restore() and amount > 0 and amount > current_value: # 检查是否允许恢复
		change(amount - current_value)


func _check_restore() -> bool:
	var parent:Node2D = get_parent()
	return not parent is Player or not self is Health or not parent.has_node("/ArtifactLifeRegen")


## 直接增加指定值
func restore(amount: int) -> void:
	if _check_restore:
		restored.emit()
		if amount > 0:
			change(amount)

## 通过遗物恢复
func restore_from_rune(amount: int) -> void:
	restored.emit()
	if amount > 0:
		change(amount)

		
## 延迟恢复
func restore_delayed(delay: float) -> void:
	await get_tree().create_timer(delay, false).timeout
	_restore_one()
	
func _restore_one() -> void:
	if current_value > 0:
		restore(1)

## 统一的数值变更入口，保证数值永远被限制在 0 到 MaxValue 之间
func change(amount: int) -> void:
	current_value = clampi(current_value + amount, 0, max_value)

## 满状态恢复
func restore_full() -> void:
	current_value = max_value

#属性变更通知
func _notify_proportion_change() -> void:
	# 发送比例变化信号，注意强制转为 float 防止整数除法精度丢失
	var delta = float(current_value - previous_value) / float(max_value)
	proportion_changed.emit(delta)
	
	if current_value <= 0:
		depleted.emit()
	elif previous_value != current_value and current_value == max_value:
		# 防止游戏刚启动时误触发满血信号
		if Time.get_ticks_msec() > 200:
			become_full.emit()
			
## 初始化当前属性值为最大属性值
func start() -> void:
	if start_with_full:
		current_value = max_value
	previous_value = current_value
