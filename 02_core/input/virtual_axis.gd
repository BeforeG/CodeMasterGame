# res://input/virtual_axis.gd
class_name VirtualAxis
extends RefCounted

const DEAD_ZONE := 0.3
const TRIGGER_LINGER_WINDOW := 0.3
const MODIFIER_VERTICAL_THRESHOLD := 0.52
const MODIFIER_SECONDARY_THRESHOLD := 0.5

enum VerticalModifier { 
	## 任意垂直输入
	ANY = 0, 
	## 仅允许向上
	UP = 1, 
	## 仅允许向下
	DOWN = 2, 
	## 禁止垂直移动
	NONE = 3, 
	## 禁止向下，允许向上
	NOT_DOWN = 4, 
	## 禁止向上，允许向下
	NOT_UP = 5, 
	## 副武器模式下的垂直限制
	SECONDARY_WEAPON = 6
}

enum Mode { 
	RELEASE_IF_PRESSED = 0, 
	PRESS = 1 
}


# 配置
var input_action: StringName = &""            # 正方向 action
var input_action_positive: StringName = &""   # 正方向 action（新增）
var input_action_negative: StringName = &""   # 负方向 action（仅 analog 轴用）
var press_and_release_triggers_linger: bool = true
var modifier_vertical: VirtualAxis = null
var modifier_secondary_weapon: VirtualAxis = null

# 运行时状态
var analog_value: float = 0.0
var digital_value: int = 0

var _last_value: float = 0.0
var _time_when_became_pressed: float = -100.0
var _time_when_was_released: float = -100.0
var _pressed_trigger: bool = false
var _released_trigger: bool = false

var _input_blocked: bool = false
var _input_blocked_last_time: float = 0.0
var _input_block_duration: float = 0.0
var _input_block_indefinite: bool = false

# 修饰状态：每帧刷新（对齐原版 HandleModifiers 的调用时机）
var press_modified_by_up: bool = false
var press_modified_by_down: bool = false
var press_modified_by_secondary_weapon: bool = false

# 内部时间：等价 Time.time（受 Engine.time_scale 影响）
var _time: float = 0.0

func _init(action: StringName = &"") -> void:
	input_action = action

# ============================ 属性 ============================

func is_pressed() -> bool:
	return not is_zero_approx(analog_value)

func _was_pressed() -> bool:
	return not is_zero_approx(_last_value)

func just_became_pressed() -> bool:
	return not _was_pressed() and is_pressed()

func just_became_released() -> bool:
	return _was_pressed() and not is_pressed()

func time_since_pressed() -> float:
	if not is_pressed():
		return 0.0
	var t := _time - _time_when_became_pressed
	return 0.0 if is_zero_approx(t) else t

func time_since_released() -> float:
	if is_pressed():
		return 0.0
	return _time - _time_when_was_released

func pressed_trigger_alive() -> bool: return _pressed_trigger
func released_trigger_alive() -> bool: return _released_trigger

func press_modified_by_up_or_down() -> bool:
	return press_modified_by_down or press_modified_by_up

# ============================ 每帧更新 ============================

func update(delta: float) -> void:
	_time += delta
	if _input_blocked:
		if _input_block_indefinite or _input_blocked_last_time + _input_block_duration >= _time:
			return
		unblock_input()
	if input_action != &"":
		set_value(_read_input_value())
		
func _read_input_value() -> float:
	# 模拟轴：有正负两个 action
	if input_action_negative != &"":
		var pos := input_action_positive if input_action_positive != &"" else input_action
		if pos == &"" or not InputMap.has_action(pos):
			return 0.0
		if not InputMap.has_action(input_action_negative):
			return 0.0
		return Input.get_axis(input_action_negative, pos)

	# 按钮轴：读单个 action
	if input_action != &"" and InputMap.has_action(input_action):
		return Input.get_action_strength(input_action)

	return 0.0
	

# 对齐原版 SetValue(float)
func set_value(new_value: float) -> void:
	_last_value = analog_value
	analog_value = new_value if absf(new_value) > DEAD_ZONE else 0.0
	digital_value = int(signf(analog_value)) if not is_zero_approx(analog_value) else 0
	_handle_modifiers()

	if just_became_pressed():
		_time_when_became_pressed = _time
		_pressed_trigger = true
	elif just_became_released():
		_time_when_was_released = _time
		# 原版：释放触发只在按下触发还存活时置位
		_released_trigger = _pressed_trigger

	# 原版清理条件
	if time_since_pressed() < time_since_released() \
		and (not press_and_release_triggers_linger or time_since_released() > TRIGGER_LINGER_WINDOW):
		_pressed_trigger = false
		_released_trigger = false

# 对齐原版 HandleModifiers：每帧刷新，非按下瞬间快照
func _handle_modifiers() -> void:
	press_modified_by_secondary_weapon = false
	press_modified_by_up = false
	press_modified_by_down = false

	if modifier_secondary_weapon and modifier_secondary_weapon.digital_value > MODIFIER_SECONDARY_THRESHOLD:
		press_modified_by_secondary_weapon = true

	if modifier_vertical:
		if modifier_vertical.analog_value > MODIFIER_VERTICAL_THRESHOLD:
			press_modified_by_up = true
		elif modifier_vertical.analog_value < -MODIFIER_VERTICAL_THRESHOLD:
			press_modified_by_down = true

# ============================ 消费 ============================

func consume_pressed_trigger() -> bool:
	if not _pressed_trigger:
		return false
	_released_trigger = false
	_pressed_trigger = false
	return true

func consume_released_and_pressed_triggers() -> bool:
	if not _released_trigger or not _pressed_trigger:
		# 原版真实行为：失败时也会清 _releasedTrigger
		_released_trigger = false
		return false
	_released_trigger = false
	_pressed_trigger = false
	return true

# ============================ 静默重置 / 封锁 ============================

func silent_reset() -> void:
	_last_value = analog_value
	_pressed_trigger = false
	_released_trigger = false
	_time_when_became_pressed = -100.0
	_time_when_was_released = -100.0

func block_input_indefinite() -> void:
	_input_block_indefinite = true
	_input_blocked = true
	analog_value = 0.0
	digital_value = 0
	silent_reset()

func block_input(duration: float) -> void:
	_input_blocked_last_time = _time
	_input_block_duration = duration
	_input_blocked = true
	analog_value = 0.0
	digital_value = 0
	silent_reset()

func unblock_input() -> void:
	_input_block_indefinite = false
	_input_blocked_last_time = 0.0
	_input_blocked = false
	
# ============================ 动态绑定（技能槽用）============================

func set_input_action(action: StringName) -> void:
	input_action = action
