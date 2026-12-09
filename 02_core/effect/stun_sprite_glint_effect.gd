extends SpriteGlintEffect
class_name StunSpriteGlintEffect

## 眩晕专用的闪光效果：
## - 眩晕期间贴一层暖黄色叠加
## - 落地后才开始闪烁；剩余眩晕时间 ≤ 0.7s 时才急促闪烁
## - 离地时停止闪烁、只显示稳定色；眩晕结束/死亡时立即清空

# 三个原版常量语义（原 C# 里协程用了字面量，这里统一成常量更规范）
const BLINK_FREQ: float       = 0.065
const BLINK_START_TIME: float = 0.7
const BLINK_END_TIME: float   = 0.1

const STUN_COLOR: Color       = Color(1.0, 0.82, 0.4, 0.36)
const BLINKING_CONTRAST: Color= Color(1.0, 0.85, 0.4, 0.2)
const CLEAR: Color            = Color.TRANSPARENT

# 代际 token：每次递增，旧的协程醒来后发现自己过期就退出
var _coroutine_token: int = 0

# ------------------------------------------------------------------ #
#  订阅 / 反订阅（对应 OnEnable / OnDisable）                         #
# ------------------------------------------------------------------ #
func _notification(what: int) -> void:
	match what:
		NOTIFICATION_ENTER_TREE:
			_subscribe()
		NOTIFICATION_EXIT_TREE:
			_unsubscribe()
			_stop_all_coroutines()


func _subscribe() -> void:
	if character == null or not is_instance_valid(character):
		return
	if not character.un_stun.is_connected(_on_unstun):
		character.un_stun.connect(_on_unstun)
	if not character.stunned.is_connected(_on_stun):
		character.stunned.connect(_on_stun)
	if not character.death.is_connected(_on_death):
		character.death.connect(_on_death)
	var mv := character.movement
	if mv != null:
		if not mv.on_ungrounded.is_connected(_on_ungrounded):
			mv.on_ungrounded.connect(_on_ungrounded)
		if not mv.on_grounded.is_connected(_on_grounded):
			mv.on_grounded.connect(_on_grounded)


func _unsubscribe() -> void:
	if character == null or not is_instance_valid(character):
		return
	if character.on_unstun.is_connected(_on_unstun):
		character.on_unstun.disconnect(_on_unstun)
	if character.on_stun.is_connected(_on_stun):
		character.on_stun.disconnect(_on_stun)
	if character.on_death.is_connected(_on_death):
		character.on_death.disconnect(_on_death)
	var mv := character.movement
	if mv != null and is_instance_valid(mv):
		if mv.ungrounded.is_connected(_on_ungrounded):
			mv.ungrounded.disconnect(_on_ungrounded)
		if mv.grounded.is_connected(_on_grounded):
			mv.grounded.disconnect(_on_grounded)


# ------------------------------------------------------------------ #
#  事件回调                                                           #
# ------------------------------------------------------------------ #
func _on_unstun() -> void:
	_stop_all_coroutines()
	set_added_color(CLEAR)


func _on_stun() -> void:
	if character.is_dead:
		return
	_stop_all_coroutines()
	set_added_color(STUN_COLOR)
	if character.is_grounded:
		_update_color()


func _on_death(_hit) -> void:
	# 对应原版 OnDeath(Hit h) 直接转调 OnUnstun
	_on_unstun()

func _on_ungrounded() -> void:
	if character.is_dead or not character.is_stunned or character.is_flying:
		return
	_stop_all_coroutines()
	set_added_color(STUN_COLOR)


func _on_grounded() -> void:
	if character.is_dead or not character.is_stunned or character.is_flying:
		return
	_stop_all_coroutines()
	_update_color()
	set_added_color(STUN_COLOR)


# ------------------------------------------------------------------ #
#  闪烁协程（对应 UpdateColor）                                       #
# ------------------------------------------------------------------ #
func _update_color() -> void:
	# 先作废旧协程，再占用一个新代
	_stop_all_coroutines()
	var token := _coroutine_token

	# yield return null：等一帧
	await get_tree().process_frame
	if token != _coroutine_token:
		return

	set_added_color(STUN_COLOR)

	while true:
		if token != _coroutine_token:
			return

		# 眩晕还长：先静默等到只剩 BLINK_START_TIME 秒再开始闪
		if character._stun_duration_left > BLINK_START_TIME:
			await get_tree().create_timer(character._stun_duration_left - BLINK_START_TIME).timeout
			if token != _coroutine_token:
				return

		# 快结束了：收尾
		if character._stun_duration_left < BLINK_END_TIME:
			break

		set_added_color(STUN_COLOR)
		await get_tree().create_timer(BLINK_FREQ).timeout
		if token != _coroutine_token:
			return

		set_added_color(BLINKING_CONTRAST)
		await get_tree().create_timer(BLINK_FREQ).timeout

	# 循环正常结束（眩晕快结束）
	set_added_color(CLEAR)


# ------------------------------------------------------------------ #
#  协程管理                                                           #
# ------------------------------------------------------------------ #
func _stop_all_coroutines() -> void:
	# 递增 token 使所有在跑的协程失效；
	# 协程下一次 await 返回时会发现 token 不一致并 return
	_coroutine_token += 1
