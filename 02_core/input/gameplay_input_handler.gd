# res://input/gameplay_input_handler.gd
extends IInputHandler

# ============================ 输入意图信号 ============================
# 游戏层订阅这些信号，自己决定"打开菜单"具体做什么
signal open_ingame_menu_requested(abandon_button_active: bool)
signal no_weapon_hint_requested
signal open_map_requested
signal map_not_available_hint_requested
signal weapon_swap_requested

enum WeaponSwapMode { PRESS, HOLD_FOR_SECONDARY, HOLD_FOR_PRIMARY }

# ============================ 配置 ============================
## 全过场模式：true 时 on_input_updated 直接返回，不消费任何输入
var full_cutscene_mode: bool = false

## 试炼是否进行中（用于菜单的"放弃试炼"按钮状态）
var trial_active: bool = false

## 武器交换模式
var weapon_swap_mode: int = WeaponSwapMode.PRESS

# ============================ 外部依赖注入 ============================
# 游戏层在启动时把 Callable 塞进来，GameplayInputHandler 不直接引用游戏类
var has_weapon_provider: Callable = Callable()          # () -> bool
var using_alt_weapon_provider: Callable = Callable()    # () -> bool
var map_exists_provider: Callable = Callable()          # () -> bool
var spear_unlocked_provider: Callable = Callable()      # () -> bool
var trial_running_provider: Callable = Callable()       # () -> bool

# ============================ 状态 ============================
## 总闸：true 时 consume_released_if_pressed() 才会真正消费输入
var active: bool = false

# ============================ 生命周期 ============================

func _ready() -> void:
	# 延后一帧，确保 InputProvider 的 _axes 已经构建完成
	call_deferred("_register_self")

func _register_self() -> void:
	if _is_main_menu():
		return
	InputProvider.push_handler(self)

## 子类或外部可覆写：主菜单场景不 push handler
func _is_main_menu() -> bool:
	# 默认实现：按当前场景根节点名判断，项目里可改成更精确的方式
	var scene := get_tree().current_scene
	if scene == null:
		return false
	return "main_menu" in scene.name.to_lower()

# ============================ IInputHandler ============================

func on_started_handling_input() -> void:
	active = true

func on_stopped_handling_input() -> void:
	active = false
	# 关闭时清空所有触发，防止暂停期间按下的键在恢复后被误消费
	InputProvider.reset_all_triggers()

func on_input_updated(_provider: Node) -> void:
	if full_cutscene_mode:
		return

	_handle_cancel()
	_handle_primary_attack_without_weapon()
	_handle_map()
	_handle_weapon_swap()

# ============================ 具体输入处理 ============================

func _handle_cancel() -> void:
	if not InputProvider.cancel.consume_pressed_trigger():
		return
	var abandon_active: bool = trial_active \
		and trial_running_provider.is_valid() \
		and bool(trial_running_provider.call())
	open_ingame_menu_requested.emit(abandon_active)

func _handle_primary_attack_without_weapon() -> void:
	if not has_weapon_provider.is_valid():
		return
	if bool(has_weapon_provider.call()):
		return
	if InputProvider.primary_attack.consume_pressed_trigger():
		no_weapon_hint_requested.emit()

func _handle_map() -> void:
	if not InputProvider.map.consume_pressed_trigger():
		return
	if map_exists_provider.is_valid() and bool(map_exists_provider.call()):
		open_map_requested.emit()
	else:
		map_not_available_hint_requested.emit()

func _handle_weapon_swap() -> void:
	# 未解锁长矛时不做武器交换
	if spear_unlocked_provider.is_valid() and not spear_unlocked_provider.call():
		return

	match weapon_swap_mode:
		WeaponSwapMode.PRESS:
			if InputProvider.modifier_secondary_weapon.consume_pressed_trigger():
				weapon_swap_requested.emit()

		WeaponSwapMode.HOLD_FOR_SECONDARY:
			var using_alt := _get_using_alt_weapon()
			var mod_pressed:bool = InputProvider.modifier_secondary_weapon.is_pressed()
			# 当前用主武器 + 按住副武器键 → 切换
			# 当前用副武器 + 松开副武器键 → 切回
			if (not using_alt and mod_pressed) or (using_alt and not mod_pressed):
				weapon_swap_requested.emit()

		WeaponSwapMode.HOLD_FOR_PRIMARY:
			var using_alt := _get_using_alt_weapon()
			var mod_pressed:bool = InputProvider.modifier_secondary_weapon.is_pressed()
			# 当前用副武器 + 按住副武器键 → 切回
			# 当前用主武器 + 松开副武器键 → 切换
			if (using_alt and mod_pressed) or (not using_alt and not mod_pressed):
				weapon_swap_requested.emit()

func _get_using_alt_weapon() -> bool:
	if using_alt_weapon_provider.is_valid():
		return using_alt_weapon_provider.call()
	return false

# ============================ 外部调用的状态切换 ============================

## 玩家死亡时调，关闭输入
func on_player_died() -> void:
	active = false

## 试炼开始时调
func on_trial_started() -> void:
	trial_active = true

## 试炼结束时调
func on_trial_ended() -> void:
	trial_active = false

## 进入/退出全过场模式
func set_full_cutscene_mode(enabled: bool) -> void:
	full_cutscene_mode = enabled
	
# gameplay_input_handler.gd

## 进入过场/对话等需要完全屏蔽 gameplay 输入的状态
func set_gameplay_input_enabled(enabled: bool) -> void:
	full_cutscene_mode = not enabled
	if enabled:
		InputProvider.pop_gameplay_input_block()
	else:
		InputProvider.push_gameplay_input_block()
