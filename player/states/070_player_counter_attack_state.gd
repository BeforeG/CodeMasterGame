extends PlayerState
class_name PlayerCounterAttackState

var counter_timer:float = 0
var counter_successed:bool = false

func _ready() -> void:
	super()
	
func _enter() -> void:
	super()
	counter_successed = false
	counter_timer = player.counter_attack_duration
	#player.play_animation(&"Counter_Attack")

func _physics_update(delta: float) -> void:
	super(delta)
	if not is_active: return #检查super()后是否切换了状态
	counter_timer -= delta
	if counter_successed:
		counter_successed = false
		#player.play_animation(&"Counter_Attack_Performed")
	if animation_finished:
		state_machine.change_state(&"IdleState")
		return
	if counter_timer < 0 && not counter_successed:
		state_machine.change_state(&"IdleState")
		return

func _exit() -> void:
	super()
