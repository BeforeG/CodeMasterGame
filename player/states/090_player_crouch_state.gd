extends PlayerState
class_name PlayerCrouchState

var _in_recovery:bool = false       #能否取消当前攻击 由动画帧回调函数控制
var _combo_window_open:bool = false #连击窗口是否打开，由动画帧回调函数控制
var _combo_queued:bool = false      #能否连击，在连击窗口打开后接受输入缓冲

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()
	player.set_character_velocity(Vector2.ZERO)
	
func _physics_update(delta: float) -> void:
	super(delta)
	if not is_active: return #检查super()后是否切换了状态
	
	# combo检测 在连击窗口打开期间按键都缓冲处理
	if _combo_window_open :
		if player.attack_pressed :
			_combo_queued = true
	
	if _in_recovery:
		if not player.down_pressed:
			state_machine.change_state(&"IdleState")
			return
		if _combo_queued:
			state_machine.change_state(&"Attack/BatterAttack")

		
	if animation_finished:
		state_machine.change_state(&"IdleState")
		return
	
func _exit() -> void:
	super()
	_in_recovery = false
	_combo_queued = false
	
# ===== 动画事件回调（由 Call Method Track 触发）=====
func on_anim_event(event_name: String) -> void:
	match event_name:
		"active":
			#player.combat_active.emit(data)
			pass
		"combo_open":
			_combo_window_open = true
		"combo_close":
			_combo_window_open = false
		"recovery":
			_in_recovery = true
			#player.combat_recovery.emit(data)
		"vfx":
			#player.combat_vfx.emit(data)
			pass
		"sfx":
			#player.combat_sfx.emit(data)
			pass
		"end":
			animation_finished = true
	
	
