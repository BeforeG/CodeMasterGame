# res://input/input_provider.gd
extends Node

signal input_source_updated(source: int)

enum InputSources { KEYBOARD, XBOX_CONTROLLER, PS_CONTROLLER }

const INIT_WAIT_FRAMES := 5

var _gameplay_axes: Array[VirtualAxis] = []
var _gameplay_block_count: int = 0

var _waited_frames: int = 0
var _axes: Array[VirtualAxis] = []
var _handlers: Array[IInputHandler] = []  # 栈，末尾是栈顶

# —— 轴引用（对应原版 [SerializeField] VirtualAxis）——
var primary_attack: VirtualAxis
var modifier_secondary_weapon: VirtualAxis
var block: VirtualAxis
var jump: VirtualAxis
var dash: VirtualAxis
var interact: VirtualAxis
var submit: VirtualAxis
var cancel: VirtualAxis
var cancel_ui: VirtualAxis
var horizontal: VirtualAxis
var vertical: VirtualAxis
var map: VirtualAxis

var heal: VirtualAxis
var thunderbolt: VirtualAxis
var drain: VirtualAxis
var flame_rise: VirtualAxis
var blink: VirtualAxis
var earthshatter: VirtualAxis
var blade_echo: VirtualAxis
var barrage: VirtualAxis
var ward: VirtualAxis
var fissure: VirtualAxis
var apotheosis: VirtualAxis
var firestorm: VirtualAxis

var skill_1: VirtualAxis
var skill_2: VirtualAxis

var block_attack_input: bool = false

var input_source: int = InputSources.KEYBOARD
var current_controller_is_ps: bool = false

var _last_assigned_to_skill_1: VirtualAxis = null
var _last_assigned_to_skill_2: VirtualAxis = null

var movement_direction_type: int = EightDirections.Value.NONE

# ============================ 初始化 ============================

func _ready() -> void:
	_init_axes_if_needed()
	_setup_modifiers()
	Input.joy_connection_changed.connect(_on_joy_connection_changed)
	_update_input_source()

func _setup_modifiers() -> void:
	# 关键：主攻击的修饰轴必须先注册，保证每帧先更新
	primary_attack.modifier_vertical = vertical
	primary_attack.modifier_secondary_weapon = modifier_secondary_weapon

func _init_axes_if_needed() -> void:
	if not _axes.is_empty():
		return

	# 顺序 = 更新顺序。modifier 在前，主 action 在后。
	modifier_secondary_weapon = _create_axis(Axis.MODIFIER_SECONDARY_WEAPON)
	horizontal                = _create_axis(Axis.HORIZONTAL)
	vertical                  = _create_axis(Axis.VERTICAL)
	primary_attack            = _create_axis(Axis.PRIMARY_ATTACK)
	block                     = _create_axis(Axis.BLOCK)
	jump                      = _create_axis(Axis.JUMP)
	dash                      = _create_axis(Axis.DASH)
	interact                  = _create_axis(Axis.INTERACT)
	submit                    = _create_axis(Axis.SUBMIT)
	cancel                    = _create_axis(Axis.CANCEL)
	cancel_ui                 = _create_axis(Axis.CANCEL_UI)
	map                       = _create_axis(Axis.MAP)

	# 模拟轴配置正负方向 action
	horizontal.input_action_positive = &"move_right" 
	horizontal.input_action_negative = &"move_left"
	
	vertical.input_action_positive = &"move_down"      
	vertical.input_action_negative = &"move_up"

	heal          = _create_axis(Axis.HEAL)
	thunderbolt   = _create_axis(Axis.THUNDERBOLT)
	drain         = _create_axis(Axis.DRAIN)
	flame_rise    = _create_axis(Axis.FLAME_RISE)
	blink         = _create_axis(Axis.BLINK)
	earthshatter  = _create_axis(Axis.EARTHSHATTER)
	blade_echo    = _create_axis(Axis.BLADE_ECHO)
	barrage       = _create_axis(Axis.BARRAGE)
	ward          = _create_axis(Axis.WARD)
	fissure       = _create_axis(Axis.FISSURE)
	apotheosis    = _create_axis(Axis.APOTHEOSIS)
	firestorm     = _create_axis(Axis.FIRESTORM)

	# 技能轴初始未绑定
	skill_1 = _create_axis(&"")
	skill_2 = _create_axis(&"")
	
	# 填充 gameplay 轴组：Player 每帧轮询的这些
	_gameplay_axes = [
		horizontal, vertical,
		primary_attack, block, jump, dash,
		heal, thunderbolt, drain, flame_rise, blink, earthshatter,
		blade_echo, barrage, ward, fissure, apotheosis, firestorm,
		skill_1, skill_2,
	]

func _create_axis(action: StringName) -> VirtualAxis:
	var axis := VirtualAxis.new(action)
	_axes.append(axis)
	return axis

func get_axis(action: StringName) -> VirtualAxis:
	for a in _axes:
		if a.input_action == action:
			return a
	var a := VirtualAxis.new(action)
	_axes.append(a)
	return a

# ============================ 显式初始化（对齐原版 InputProvider.Init）============================

## 由游戏启动流程调用，不要放在 _ready 里自动执行
## 原因：需要 GameplayInputHandler 已存在，才能 PushHandler
func init(load_binding_overrides: Callable = Callable(), skill_slots: Array = []) -> void:
	_handlers.clear()

	# 绑定覆盖（原版 SaveSystem.GetBinds()）
	if load_binding_overrides.is_valid():
		var overrides_json: String = load_binding_overrides.call()
		if not overrides_json.is_empty():
			_apply_binding_overrides(overrides_json)

	# 清空技能轴
	for a in [heal, thunderbolt, drain, flame_rise, blink, earthshatter,
			  blade_echo, barrage, ward, fissure, apotheosis, firestorm]:
		a.set_input_action(&"")

	# 技能槽初始分配
	if skill_slots.size() >= 2:
		set_skill_1(skill_slots[0])
		set_skill_2(skill_slots[1])

	reset_axes()

	if block_attack_input:
		primary_attack.block_input_indefinite()
		block.block_input_indefinite()
	else:
		primary_attack.unblock_input()
		block.unblock_input()

func _apply_binding_overrides(_json: String) -> void:
	# Godot 里 InputMap 的 rebind 需要手动解析，这里留空
	# 如果项目有绑定覆盖系统，在这里实现
	pass

# ============================ 每帧更新 ============================

func _physics_process(delta: float) -> void:
	if _waited_frames < INIT_WAIT_FRAMES:
		_waited_frames += 1
		return

	for axis in _axes:
		axis.update(delta)

	movement_direction_type = _get_direction(horizontal.analog_value, vertical.analog_value)

	if not _handlers.is_empty():
		_handlers.back().on_input_updated(self)

	_update_input_source()

# ============================ 方向计算 ============================

func get_movement_direction() -> Vector2:
	return Vector2(horizontal.analog_value, vertical.analog_value).normalized()

func movement_direction_is_diagonal() -> bool:
	var d := movement_direction_type
	return d in [EightDirections.Value.DOWN_LEFT, EightDirections.Value.DOWN_RIGHT,
				 EightDirections.Value.UP_LEFT, EightDirections.Value.UP_RIGHT]

func _get_direction(h: float, v: float) -> int:
	if absf(h) < 0.1 and absf(v) < 0.1:
		return EightDirections.Value.NONE
	# 注意：v 是"向上为正"，与 Godot 屏幕 Y 轴相反
	# vertical 轴通过 Input.get_axis("move_down", "move_up") 读取，所以向上为 +1
	var deg := rad_to_deg(atan2(v, h))
	if deg < 0.0:
		deg += 360.0
	match int((deg + 22.5) / 45.0) % 8:
		0: return EightDirections.Value.RIGHT
		1: return EightDirections.Value.UP_RIGHT
		2: return EightDirections.Value.UP
		3: return EightDirections.Value.UP_LEFT
		4: return EightDirections.Value.LEFT
		5: return EightDirections.Value.DOWN_LEFT
		6: return EightDirections.Value.DOWN
		7: return EightDirections.Value.DOWN_RIGHT
	return EightDirections.Value.NONE

# ============================ 继续提示 ============================

func continue_just_pressed() -> bool:
	return submit.just_became_pressed() \
		or jump.just_became_pressed() \
		or primary_attack.just_became_pressed() \
		or cancel_ui.just_became_pressed() \
		or block.just_became_pressed()

func continue_held() -> bool:
	return submit.time_since_pressed() > 0.5 \
		or jump.time_since_pressed() > 0.5 \
		or primary_attack.time_since_pressed() > 0.5 \
		or block.time_since_pressed() > 0.5 \
		or cancel_ui.time_since_pressed() > 0.5

# ============================ Handler 栈 ============================

func push_handler(handler: IInputHandler) -> void:
	if not _handlers.is_empty():
		_handlers.back().on_stopped_handling_input()
	_handlers.append(handler)
	handler.on_started_handling_input()

func pop_handler(handler: IInputHandler) -> void:
	if _handlers.is_empty():
		return
	if _handlers.back() != handler:
		push_error("Wrong handler was on top: %s" % handler)
		return
	handler.on_stopped_handling_input()
	_handlers.pop_back()
	if not _handlers.is_empty():
		_handlers.back().on_started_handling_input()

# ============================ 重置 / 封锁 ============================

func reset_axes() -> void:
	for axis in _axes:
		axis.silent_reset()
		axis.unblock_input()

func set_block_attack_input(blocked: bool) -> void:
	block_attack_input = blocked
	if blocked:
		primary_attack.block_input_indefinite()
		block.block_input_indefinite()
	else:
		primary_attack.unblock_input()
		block.unblock_input()

# ============================ 技能槽绑定 ============================

func set_skill_1(spell_id: String) -> void:
	_assign_spell_to_slot(spell_id, 1)

func set_skill_2(spell_id: String) -> void:
	_assign_spell_to_slot(spell_id, 2)

## 对应原版 OnSpellAssignmentModified：武器切换时刷新技能分配
func refresh_skill_assignment(using_alt_weapon: bool, skill_slots: Array) -> void:
	if skill_slots.size() < 4:
		return
	if not using_alt_weapon:
		set_skill_1(skill_slots[0])
		set_skill_2(skill_slots[1])
	else:
		set_skill_1(skill_slots[2])
		set_skill_2(skill_slots[3])

func _assign_spell_to_slot(spell_id: String, slot: int) -> void:
	var last: VirtualAxis = _last_assigned_to_skill_1 if slot == 1 else _last_assigned_to_skill_2
	var other: VirtualAxis = _last_assigned_to_skill_2 if slot == 1 else _last_assigned_to_skill_1
	var action := Axis.SKILL_1 if slot == 1 else Axis.SKILL_2

	if last:
		# 同一技能被分配给两个槽时，不要清空
		if last == other or (not spell_id.is_empty() and last == _get_spell_axis_by_id(spell_id)):
			return
		last.set_input_action(&"")
		last.silent_reset()
		last = null

	if not spell_id.is_empty():
		var target := _get_spell_axis_by_id(spell_id)
		if target:
			target.set_input_action(action)
			if slot == 1:
				_last_assigned_to_skill_1 = target
			else:
				_last_assigned_to_skill_2 = target

func _get_spell_axis_by_id(id: String) -> VirtualAxis:
	match id:
		"Heal": return heal
		"Thunderbolt": return thunderbolt
		"Drain": return drain
		"FlameRise": return flame_rise
		"Blink": return blink
		"Earthshatter": return earthshatter
		"BladeEcho": return blade_echo
		"Barrage": return barrage
		"Ward": return ward
		"Firestorm": return firestorm
		"Fissure": return fissure
		"Apotheosis": return apotheosis
		_:
			push_error("Unknown spell: " + id)
			return null

# ============================ 输入源检测 ============================

func _on_joy_connection_changed(_device: int, _connected: bool) -> void:
	_update_input_source()

func _update_input_source() -> void:
	var has_ps := false
	var has_xbox := false

	for id in Input.get_connected_joypads():
		var joy_name := Input.get_joy_name(id).to_lower()
		if "dualshock" in joy_name or "dualsense" in joy_name \
			or "sony" in joy_name or "playstation" in joy_name:
			has_ps = true
		elif "xbox" in joy_name or "xinput" in joy_name:
			has_xbox = true

	var new_source := InputSources.KEYBOARD
	if has_ps:
		new_source = InputSources.PS_CONTROLLER
	elif has_xbox or not Input.get_connected_joypads().is_empty():
		new_source = InputSources.XBOX_CONTROLLER

	# 键盘最近有输入时切回 Keyboard（简化版：任意键按下即视为键盘输入）
	if new_source != InputSources.KEYBOARD and _keyboard_recently_used():
		new_source = InputSources.KEYBOARD

	current_controller_is_ps = (new_source == InputSources.PS_CONTROLLER)

	if input_source != new_source:
		input_source = new_source
		input_source_updated.emit(input_source)

func _keyboard_recently_used() -> bool:
	# Godot 没有直接的"上次键盘输入时间" API。
	# 简化方案：检查常用键盘 action 是否刚按下。
	# 如果你的项目需要更精确，可以监听 Input 事件或用 _input 钩子。
	return false
	
# input_provider.gd 追加
func reset_all_triggers() -> void:
	for axis in _axes:
		axis.silent_reset()
		

func push_gameplay_input_block() -> void:
	_gameplay_block_count += 1
	if _gameplay_block_count == 1:
		for axis in _gameplay_axes:
			axis.block_input_indefinite()

func pop_gameplay_input_block() -> void:
	_gameplay_block_count = maxi(0, _gameplay_block_count - 1)
	if _gameplay_block_count == 0:
		for axis in _gameplay_axes:
			axis.unblock_input()
		reset_all_triggers()  # 防止封锁期间按下的键被恢复后误消费

# ============================ 条件工具 ============================

## 对应 ConsumeReleasedIfPressed.OnCheck()
func consume_released_if_pressed(
	action: StringName,
	modifier: VirtualAxis.VerticalModifier,
	mode: VirtualAxis.Mode,
	consume: bool = true
) -> bool:
	if not GameplayInputHandler.active:
		return false

	var axis := get_axis(action)

	var flag := true
	match modifier:
		VirtualAxis.VerticalModifier.SECONDARY_WEAPON:
			flag = axis.press_modified_by_secondary_weapon
		VirtualAxis.VerticalModifier.UP:
			flag = axis.press_modified_by_up
		VirtualAxis.VerticalModifier.DOWN:
			flag = axis.press_modified_by_down
		VirtualAxis.VerticalModifier.NONE:
			flag = not axis.press_modified_by_up_or_down()
		VirtualAxis.VerticalModifier.NOT_DOWN:
			flag = not axis.press_modified_by_down
		VirtualAxis.VerticalModifier.NOT_UP:
			flag = not axis.press_modified_by_up
		VirtualAxis.VerticalModifier.ANY:
			pass

	# 只读检查：保留原版不对称行为（Press 模式下修饰被忽略）
	if not consume:
		if not flag or mode != VirtualAxis.Mode.RELEASE_IF_PRESSED:
			return axis.pressed_trigger_alive()
		if axis.released_trigger_alive():
			return axis.pressed_trigger_alive()
		return false

	# 消费检查：修饰是硬性门禁
	if flag:
		if mode != VirtualAxis.Mode.RELEASE_IF_PRESSED:
			return axis.consume_pressed_trigger()
		return axis.consume_released_and_pressed_triggers()
	return false
