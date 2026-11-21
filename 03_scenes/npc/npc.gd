extends Area2D

var player:Node2D

@onready var dialog_button: VBoxContainer = $VBoxContainer
@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var sprite: Sprite2D = $Sprite2D
@onready var dialog_collision: CollisionShape2D = $CollisionShape2D

@export var amplitude: float = 3.0
@export var period: float = 1.5      # 一次完整上下往复的秒数

var _tween: Tween

var can_dialog:bool = false
var in_dialog:bool = false

var npc_data:NPCData
var has_talked:bool = false


func _ready() -> void:

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
	EventBus.dialog_end.connect(on_dialog_end)

	dialog_button.visible = false

func init(data:NPCData) ->void:		
	npc_data = data
	if not player:
		player = get_tree().get_first_node_in_group("Player")
	dialog_button.position.y = -(data.npc_texture.get_height() + 25)
	
	dialog_collision.position += npc_data.collision_area_offset
	dialog_collision.shape.size.x = npc_data.collision_area_width
	
	_add_animation()

func _add_animation() -> void:
	# 一共 6 张图，强制设置 hframes 为 6
	var frame_count:int = 6
	var fps:float = 6.0
	var loop_time:float = 1.0 # 循环时间 1 秒
	
	# 1. 创建动画资源
	var anim:Animation = Animation.new()
	anim.length = loop_time
	anim.loop_mode = Animation.LOOP_LINEAR
	
	# 2. 添加 frame 轨道
	# ========== 轨道 1：texture ==========
	var t_texture:int = anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(t_texture, "Sprite2D:texture")
	anim.track_insert_key(t_texture, 0.0, npc_data.npc_texture)
	
	# ========== 轨道 2：offset ==========
	var t_offset:int = anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(t_offset, "Sprite2D:offset")
	anim.track_insert_key(t_offset, 0.0, npc_data.offset)
	
	# ========== 轨道 3：hframes ==========
	var t_hframes:int = anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(t_hframes, "Sprite2D:hframes")
	anim.track_insert_key(t_hframes, 0.0, 6)
	
	# ========== 轨道 4：frame (核心) ==========
	var t_frame:int = anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(t_frame, "Sprite2D:frame")
	anim.track_set_interpolation_type(t_frame, Animation.INTERPOLATION_NEAREST)

	# 3. 插入 0~5 的关键帧
	# 时间间隔 = 1.0 / 6.0 秒
	for i in range(frame_count):
		var time:float = i / fps 
		anim.track_insert_key(t_frame, time, i)

	# 4. 安全写入 AnimationPlayer
	var lib:AnimationLibrary = anim_player.get_animation_library("")
	if lib == null:
		lib = AnimationLibrary.new()
		anim_player.add_animation_library("", lib)		
	
	if lib.has_animation(npc_data.npc_name):
		lib.remove_animation(npc_data.npc_name)
	lib.add_animation(npc_data.npc_name, anim)
	
	# 5. 播放
	anim_player.play(npc_data.npc_name)

func _physics_process(_delta: float) -> void:
	_face_player()
	if not in_dialog and can_dialog \
		and player.state_machine.current_state.id == &"GroundState" \
		and InputProvider.consume_released_if_pressed(Axis.INTERACT, VirtualAxis.VerticalModifier.NONE, VirtualAxis.Mode.PRESS, true):
		dialog_button.visible = false
		in_dialog = true
		start_dialogue()
	
#func _process(delta: float) -> void:
	#_time += delta
	## 在逻辑层保持高精度浮点数，不提前取整
	#var offset: float = sin(_time * TAU / period) * amplitude
	#dialog_button.position.y = _base_y + offset

func _on_body_entered(body: Node2D) -> void:
	if body == player:
		can_dialog = true
	_show_dialog_button()

		
func _on_body_exited(body: Node2D) -> void:
	if body == player:
		can_dialog = false
		_hide_dialog_button()
		
func on_dialog_end() -> void:
	if not in_dialog:return
	await get_tree().create_timer(0.5, false).timeout
	in_dialog = false
	has_talked = true
	_show_dialog_button()

func _face_player() -> void:
	# 侧视角 2D：左右翻转面向玩家
	sprite.flip_h = player.global_position.x < global_position.x
	
func start_dialogue() -> void:
	_hide_dialog_button()
	if has_talked and not npc_data.final_lines.is_empty():
		DialogueUI.show_dialogue(player, self, npc_data.final_lines)
	else:
		DialogueUI.show_dialogue(player, self, npc_data.lines)
	EventBus.dialog_start.emit(player, self)
	
	
func _kill_tween() -> void:
	if _tween and _tween.is_valid():
		_tween.kill()	
		
func _show_dialog_button() -> void:
	_kill_tween()
	dialog_button.visible = true                 # 先打开节点
	dialog_button.modulate.a = 0.0               # 从全透明开始
	_tween = create_tween()
	_tween.tween_property(dialog_button, "modulate:a", 1.0, 0.3)	
	
func _hide_dialog_button() -> void:	
	_kill_tween()
	_tween = create_tween()
	_tween.tween_property(dialog_button, "modulate:a", 0.0, 0.3)
	# 动画结束后才真正隐藏
	_tween.tween_callback(func() -> void: dialog_button.visible = false)

		

	
	   
		
