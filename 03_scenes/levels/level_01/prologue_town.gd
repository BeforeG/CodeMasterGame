extends Node2D

@export var npc_array:Array[NPCData] = []

@onready var player_marker: Marker2D = $PlayerMarker
@onready var player_node: Node2D = $PlayerNode
@onready var npc_node: Node2D = $NPCNode
@onready var camera: Camera2D = $Camera2D
@onready var transition: Area2D = %Transition

var player:Player
var player_hud:PlayerHUD
var player_hud_control:Control
var npc_in_dialog:bool = false

var is_transtioning:bool = false

@onready var shadow: NinePatchRect

const NPC_SCENE = preload("uid://c2mksmoicdm7l") #加载npc场景
const PlAYER_SCENE = preload("uid://1q2k28bo4uxo") #加载player场景

func _ready() -> void:
	EventBus.dialog_start.connect(on_dialog_start)
	EventBus.dialog_end.connect(on_dialog_end)
	transition.body_entered.connect(on_body_entered)
	
	if not shadow:
		shadow = get_node_or_null("PlayerNode/Shadow")
	
	_show_level_title()
	_create_player()
	_create_npc()
	set_player_shadow()

#TODO 这个函数要放到更高一层
func _show_level_title() -> void:
	var tween:Tween = create_tween()
	tween.tween_property(%TitleLabel, "self_modulate", Color(1.0, 1.0, 1.0 ,1.0), 1.0)
	tween.tween_interval(1.0)
	tween.tween_property(%TitleLabel, "self_modulate", Color(1.0, 1.0, 1.0, 0.0), 1.0)	

func set_player_shadow() -> void:
	player.shadow = shadow
	player.original_shadow_position = shadow.position
	player.original_shadow_size = shadow.size

func _create_player() -> void:
	var player_instance = PlAYER_SCENE.instantiate() as Player
	player_instance.global_position = player_marker.global_position
	if player_node:
		player_node.add_child(player_instance)
	else:
		add_child(player_instance)
	player = player_instance
	player_hud = get_node_or_null("PlayerHUD")
	player_hud_control = player_hud.get_node("Control")
	camera.set_target(player)
	
func _create_npc() -> void:
	if not npc_array.is_empty():
		for npc_data in npc_array:
			var npc_instance = NPC_SCENE.instantiate() as Area2D
			npc_instance.global_position = npc_data.position
			npc_instance.name = npc_data.npc_name
			if npc_node:
				npc_node.add_child(npc_instance)
			else:
				add_child(npc_instance)
			npc_instance.init(npc_data)
			
func on_dialog_start(_player: Node2D, _npc: Node2D) -> void:
	npc_in_dialog = true
	player_hud_control.visible = false
	player.set_process_input(false)#关闭player的控制

func on_dialog_end() -> void:
	npc_in_dialog = false
	player_hud_control.visible = true	
	player.set_process_input(true)#打开player的控制
	
func on_body_entered(body:Node2D) -> void:
	if not is_transtioning and body is Player:
		is_transtioning = true
		get_tree().paused = true #暂停
		Transition.switch_to.call_deferred(&"prologue_1")
	
func _process(_delta: float) -> void:
	# 首先判断条件：如果当前不在对话中
	if not npc_in_dialog:
		# 查询是否按下了 ui_cancel
		if InputProvider.consume_released_if_pressed(
			&"ui_cancel",                       # 动作名（如果是字符串用 "ui_cancel"）
			VirtualAxis.VerticalModifier.NONE, 
			VirtualAxis.Mode.PRESS, 
			true
		):
			PauseMenu.open_pause_menu()
		
