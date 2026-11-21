extends CanvasLayer

@onready var dialogue_text: Label = %DialogueText
@onready var speaker_name: Label = %SpeakerName
@onready var margin_container: MarginContainer = $MarginContainer

var tween: Tween

# 内部状态管理
var _lines: Array[DialogueLine] = []
var _current_index: int = 0
var _is_typing: bool = false
var _is_dialogue_active: bool = false # 防止未打开时按键触发
var _is_player_on_left:bool = true #player对话时是否在左侧

func _ready() -> void:
	hide() # 初始状态隐藏
	
# 监听按键
func _unhandled_input(event: InputEvent) -> void:
	if not _is_dialogue_active:
		return
		
	# 这里以 F 键为例，如果你有 InputMap 动作，请用 event.is_action_pressed("interact")
	#if event is InputEventKey and event.is_action_pressed(&"Dialog") and event.pressed and not event.echo:
	if InputProvider.consume_released_if_pressed(
		Axis.INTERACT,
		VirtualAxis.VerticalModifier.NONE,
		VirtualAxis.Mode.PRESS,
		true):
	#if event.is_action_pressed(&"Dialog"):
		get_viewport().set_input_as_handled() # 消耗事件，防止穿透给 Player
		_advance_dialogue()

# 显示对话的接口（改造版）
func show_dialogue(player: Node2D, npc: Node2D, lines: Array[DialogueLine]) -> void:
	if lines.is_empty():
		return
		
	_lines = lines
	_current_index = 0
	_is_dialogue_active = true
	show()
	_is_player_on_left = player.global_position.x <= npc.global_position.x
	# 如果你之前写了 InputGate，这里可以锁住玩家输入：
	# InputGate.acquire("dialogue")
	
	_play_line()

# 播放当前索引对应的台词
func _play_line() -> void:
	var line := _lines[_current_index]
	
	# 更新 UI
	if line.speaker == Enums.Speaker.NPC:
		speaker_name.text = str(line.npc_name)
		speaker_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if _is_player_on_left else HORIZONTAL_ALIGNMENT_LEFT
	else:
		speaker_name.text = str(line.player_name)
		speaker_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if _is_player_on_left else HORIZONTAL_ALIGNMENT_RIGHT
		
	dialogue_text.text = line.text
	
	# 重置 Label 的可见字符数，实现打字机效果
	dialogue_text.visible_characters = 0
	_is_typing = true
	
	# 如果之前有 tween 还在跑，杀掉它
	if tween and tween.is_valid():
		tween.kill()
		
	tween = create_tween()
	# 根据文本长度和打字速度计算时间，这里假设每秒打 30 个字
	var type_speed := 30.0
	var duration := dialogue_text.text.length() / type_speed
	
	# 动画：从 0 个字符显示到全部字符
	tween.tween_property(dialogue_text, "visible_characters", dialogue_text.text.length(), duration)
	
	# 打字结束后
	tween.finished.connect(func():
		_is_typing = false
	)

# 推进对话的逻辑
func _advance_dialogue() -> void:
	if _is_typing:
		# 如果正在打字，按 F 直接瞬间显示全部文字
		if tween and tween.is_valid():
			tween.kill()
		dialogue_text.visible_characters = -1 # -1 表示显示所有字符
		_is_typing = false
		return
		
	# 如果已经显示完毕，按 F 看下一句
	_current_index += 1
	
	if _current_index >= _lines.size():
		# 没有下一句了，结束对话
		_end_dialogue()
	else:
		# 播放下一句
		_play_line()

# 结束对话
func _end_dialogue() -> void:
	_is_dialogue_active = false
	hide()
	
	# 如果你之前写了 InputGate，这里释放：
	# InputGate.release("dialogue")
	
	# 4. 发出结束信号！
	EventBus.dialog_end.emit()
