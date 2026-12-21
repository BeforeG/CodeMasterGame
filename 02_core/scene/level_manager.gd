extends Node

static var LayerDamageable:int = 0
static var LayerDefault:int    = 0
static var LayerProjectile:int = 0

const SCENE_PATH:String = "res://03_scenes/levels/"
const PlAYER_SCENE = preload("uid://1q2k28bo4uxo") #加载player场景

@export var scene_collection_asset:SceneCollection
@export var scene_names:PackedStringArray = PackedStringArray()
@export var crucible_tp_point:Node2D
@export var scene_fade_in_duration:float = 0.5
@export var money_drops_enabled:bool = true
@export var poison_hit:Hit
@export var wall_hit:Hit
@export var enemy_database:Array[PackedScene] = []

var vcam:Node = null
var main_cam:Camera2D = null
var _active_scene_id:String
var active_scene_id:String = "":
	get:
		if _active_scene_id.is_empty():
			var tree := Engine.get_main_loop() as SceneTree
			if tree and tree.current_scene:
				_active_scene_id = tree.current_scene.name.to_lower()
		return _active_scene_id
	set(value):
		_active_scene_id = value

var active_region_id:String = "":
	get:
		var d = get_scene_data(active_scene_id)
		return d.region_id if d else ""
	
var enemy_lookup:Dictionary = {}
var is_transitioning:bool = false
var player:Player
var is_main_menu:bool = false:
	get:
		return active_scene_id.to_lower() == "mainmenu"

func _ready() -> void:
	seed(Time.get_ticks_msec())
	#Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)   #设置鼠标为隐藏模式
	#effect.mouse_filter = Control.MOUSE_FILTER_STOP 
	
	LayerDamageable = 1 << Global.layer_from_name("Damageable")
	LayerDefault    = 1 << Global.layer_from_name("Default")
	LayerProjectile = 1 << Global.layer_from_name("Projectile")

	# Dialogue.isAnyDialogueCurrentlyShown = false
	# TrialGroup.CurrentRunning = null
	# TrialGroup.CurrentInRange = null

	if PlayerProfile.current == null:
		SaveSystem.dbg_load_editor_profile_for_level_startup()

	main_cam = get_viewport().get_camera_2d()

	# CinemachineBrain.SoloCamera = null
	# _vcam = GameObject.Find("VCam_MAIN")?.GetComponent<CinemachineVirtualCamera>()
	var vcam_node = get_tree().current_scene.find_child("VCam_MAIN", true, false)
	vcam = vcam_node
	if not vcam:
		pass
		#push_error("Cannot find main VCam!")
	
	#player = get_tree().get_first_node_in_group("Player")
	player = PlAYER_SCENE.instantiate()
	if player:
		get_tree().root.add_child.call_deferred(player)
		load_player_stats()
		#player.init()
		
	if enemy_lookup.is_empty():
		for i in range(enemy_database.size()):
			var enemy_name:String = enemy_database[i].name
			var cleaned:String = enemy_name.replace("ENEMY_", "").to_lower()
			var space_idx:int = cleaned.find(" ")
			if space_idx >= 0:
				cleaned = cleaned.substr(0, space_idx)
			enemy_lookup[cleaned] = i

	InputProvider.init()
	if not EventBus.player_died.is_connected(on_player_died):
		EventBus.player_died.connect(on_player_died)

	# MoneyCollectible.LastTimePlayedMoneySound = 0f
	scene_changed.call_deferred()  # 覆盖初始场景

## 场景切换之后的处理函数
## 在第一次ready之后 和 每次接收到场景切换信号之后调用	
func scene_changed() -> void:
	await get_tree().process_frame
	# AudioManager.FadeInAllAudio()
	# TimeManager.RestoreTimeFlow()
	# TimeManager.DBG_RestoreAndUnlockTimeScale()
	Engine.time_scale = 1.0
	if is_main_menu:
		_finalize_load()
		return
	else:
		## 由于levelManager是全局的，这里需要手动设置
		player.restore()
		player.reparent(get_tree().current_scene.get_node_or_null("PlayerNode"))
		##active_scene_id 必须设置，后面需要这个变量
		active_scene_id = get_tree().current_scene.name.to_lower()
	var entrance:String = PlayerProfile.current.transitioning_entrance
	if entrance != null and entrance != "" and entrance != "Invalid":
		_init_at_entrance()
		_finalize_load()
	else:
		if scene_fade_in_duration > 0.0:
			ScreenUtility.fade_out_instantly()
			ScreenUtility.fade_in(Callable(), 0.4, scene_fade_in_duration)
		if active_scene_id == PlayerProfile.current.scene_of_latest_checkpoint:
			_init_at_latest_checkpoint()
			_finalize_load()
		elif get_tree().current_scene.get_node_or_null("PlayerSpawnPosition"):
			_init_at_preset_position(get_tree().current_scene.get_node("PlayerSpawnPosition").global_position)
			_finalize_load()
		else:
			_finalize_load()

#region player位置相关
## 在入口初始化player位置
func _init_at_entrance() -> void:
	print("[LevelManager]_init_at_entrance()")
	var entrances:Array = get_tree().get_nodes_in_group("SceneTransitionEntrance")
	if entrances.is_empty():
		return

	var target_name:String = PlayerProfile.current.transitioning_entrance
	if target_name == null:
		target_name = ""

	var found:SceneTransitionEntrance = null
	for e in entrances:
		if e.name == target_name:
			found = e as SceneTransitionEntrance
			break

	if found == null:
		# 找不到对应 entrance → 回退到最近检查点（对应原 try/catch）
		PlayerProfile.current.transitioning_entrance = ""
		_init_at_latest_checkpoint()
		return

	found.play_fade_in()
	if player:
		player.movement.set_position(found.global_position)
		player.face_direction(-1 if found.face_left else 1)

## 在最后一个检查点初始化player位置	
func _init_at_latest_checkpoint() -> void:
	print("[LevelManager]_init_at_latest_checkpoint()")
	if not player:
		return

	player.rage.restore_full()
	player.health.restore_full()

	if PlayerProfile.current.mini_checkpoint_active:
		player.movement.set_position(Vector2(
			PlayerProfile.current.mini_checkpoint_spawn_x,
			PlayerProfile.current.mini_checkpoint_spawn_y))
		if not PlayerProfile.current.mini_checkpoint_face_right:
			player.face_direction(-1.0)
	else:
		var checkpoints:Array[Node] = get_tree().get_nodes_in_group("CheckPoint")
		for cp in checkpoints:
			if not cp.mini_checkpoint:
				player.movement.set_position(cp.global_position)
				break
		if active_scene_id == "cataarena2" and crucible_tp_point:
			player.movement.set_position(crucible_tp_point.global_position)

	if PlayerProfile.current.died_or_teleporting:
		player.tp_in = true
		PlayerProfile.current.died_or_teleporting = false

## 在场景指定地点初始化player位置
func _init_at_preset_position(pos:Vector2) -> void:
	print("[LevelManager]_init_at_preset_position()")
	if player:
		player.movement.set_position(pos)

## 结束加载		
func _finalize_load() -> void:
	print("[LevelManager]_finalize_load()")
	if not is_main_menu:
		print("_finalize_load()",active_scene_id," ",PlayerProfile.current.visited_scenes.has(active_scene_id))
		if not PlayerProfile.current.visited_scenes.has(active_scene_id):
			PlayerProfile.current.visited_scenes.add(active_scene_id)
		PlayerProfile.current.transitioning_entrance = ""
		CameraFollowProxy.reset_follow()
		_show_area_title()
	is_transitioning = false
	_send_load_event()
#endregion
	
func _send_load_event() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	EventBus.scene_loaded.emit()
	
func _show_area_title() -> void:
	pass
	#PlayerHUD TitleLabel
	#if not AreaTitleUI.is_same_area and PlayerProfile.has_world_flag("PrologueStartScenario"):
	#	AreaTitleUI.shown = true
	#	await get_tree().create_timer(0.1).timeout
	#	AreaTitleUI.show_title()
	

#region 场景切换
## 加载场景函数				
func _load_scene_internal(scene_name:String, delay:float = 0.0) -> void:
	# 原代码用 try/catch 捕获异常 → Godot 中直接判断
	_prep_load_scene()
	ScreenUtility.fade_out(func(): _start_loading_scene(scene_name), delay)
	# AudioManager.FadeOutAllAudio()

## 预加载场景函数	
func _prep_load_scene() -> void:
	# SelectionUI.Shown = false
	#if ((bool)EventSystem.current)
	#{
	#	EventSystem.current.SetSelectedGameObject(null);
	#}
	is_transitioning = true
	PlayerPreferences.on_begin_load_new_scene()

## 加载场景失败函数		
func _on_fail_load_scene(err:int) -> void:
	is_transitioning = false
	push_error("Failed to load scene: %d" % err)
	_load_scene_internal(active_scene_id)

## 开始加载场景函数	
func _start_loading_scene(scene_name:String) -> void:
	print("[LevelManager]_start_loading_scene:", scene_name, " position:", player.global_position)
	SaveSystem.save_player_profile()
	var path := SCENE_PATH + "%s/%s.tscn" % [get_region_id(scene_name), scene_name]  # 按项目结构调整
	if not ResourceLoader.exists(path):
		path = scene_name
	if not ResourceLoader.exists(path):
		_on_fail_load_scene(ERR_FILE_NOT_FOUND)
		return
	if player.get_parent() != get_tree().root:
		player.reparent(get_tree().root)
		player.movement.movement_forces_and_gravity_locked = false
		player.movement.affected_by_gravity = true
	var err:Error = get_tree().change_scene_to_file(path)
	await get_tree().scene_changed  # 挂起，直到新场景完全就绪
	# 这里的 current_scene 一定是新场景，可以安全操作
	if err != OK:
		_on_fail_load_scene(err)
	else:
		scene_changed()

#endregion

#region 对外接口		
func get_scene_data(scene_name:String) -> SceneData:
	if scene_collection_asset == null:
		return null
	for d in scene_collection_asset.scene_datas:
		if d.name.to_lower() == scene_name.to_lower():
			return d
	return null
		
func get_enemy_prefab_by_id(id:String) -> PackedScene:
	var text:String = id.to_lower()
	if enemy_lookup.has(text):
		return enemy_database[enemy_lookup[text]]
	var keys := enemy_lookup.keys()
	keys.sort_custom(func(a, b): return a.length() > b.length())
	for key in keys:
		if key.begins_with(text):
			return enemy_database[enemy_lookup[key]]
	push_warning("Enemy with ID starting with '%s' not found." % id)
	return null
	
func get_region_id(scene:String) -> String:
	var d:SceneData = get_scene_data(scene)
	return d.region_id if d else ""

func get_all_scene_names() -> PackedStringArray:
	return scene_names

func travel_to(scene_id:String, delay:float = 0.0) -> bool:
	if is_transitioning:
		return false
	if scene_id.is_empty():
		return false
	scene_id = scene_id.to_lower()
	if not get_all_scene_names().has(scene_id):
		return false

	PlayerProfile.current.scene_of_latest_checkpoint = scene_id
	if not is_main_menu and player:
		PlayerProfile.current.current_hp = player.health.current_value
		PlayerProfile.current.current_mana = player.rage.current_value
		PlayerProfile.current.current_ward = player.ward.current_value
		pass
	_load_scene_internal(scene_id, delay)
	return true

func transition_from_entrance(entrance:String) -> void:
	print("[LevelManager]", ":transition_from_entrance(%s)" % entrance, get_tree().current_scene.name)
	if is_transitioning:
		print("[LevelManager]正在执行传送, return")
		return

	if player:
		if player.is_dead:
			return
		PlayerProfile.current.current_hp = player.health.current_value
		PlayerProfile.current.current_mana = player.rage.current_value
		PlayerProfile.current.current_ward = player.ward.current_value

	var result:Array = scene_collection_asset.find_matching_target_scene_and_entrance(entrance)
	var target_scene:String = result[0]
	var target_entrance:String = result[1]
	PlayerProfile.current.transitioning_entrance = target_entrance
	_load_scene_internal(target_scene)
	
## 传送到最后一个检查点
func load_at_last_checkpoint() -> void:
	if is_transitioning:
		return
	ScreenUtility.set_crossfade_color(Color.BLACK)
	PlayerProfile.current.transitioning_entrance = ""
	if PlayerProfile.current.scene_of_latest_checkpoint.is_empty():
		_load_scene_internal("prologuetown")
	else:
		travel_to(PlayerProfile.current.scene_of_latest_checkpoint)

func load_main_menu() -> void:
	if is_transitioning:
		return
	ScreenUtility.set_crossfade_color(Color.BLACK)
	_load_scene_internal("mainmenu")

func load_player_stats() -> void:
	if not player:
		return
	if PlayerProfile.current.current_hp < 0:
		PlayerProfile.current.current_hp = 5 + PlayerProfile.current.get_life_orbs_collected()
	if PlayerProfile.current.current_mana < 0:
		PlayerProfile.current.current_mana = 500 + PlayerProfile.current.get_mana_orbs_collected() * 50
	if PlayerProfile.current.current_ward < 0:
		PlayerProfile.current.current_ward = 0
		
	if not player.rage:
		player.rage = player.get_node_or_null("Rage")	
	player.rage.max_value = 500 + PlayerProfile.current.get_mana_orbs_collected() * 50
	player.rage.set_value(min(player.rage.max_value, PlayerProfile.current.current_mana))
	
	var heal_penalty:int = 3 if ArtifactInventory.is_active("ArtifactHealOnSkill") else 0
	if not player.health:
		player.health = player.get_node_or_null("Health")
	player.health.max_value = 5 + PlayerProfile.current.get_life_orbs_collected() - heal_penalty
	player.health.set_value(min(player.health.max_value, PlayerProfile.current.current_hp))
	
	if not player.ward:
		player.ward = player.get_node_or_null("Ward")
	player.ward.set_value(min(player.ward.max_value, PlayerProfile.current.current_ward))
	
func get_travel_target_status(scene_id:String) -> String:
	if is_transitioning:
		return "Transitioning: cannot travel again!"
	if scene_id.is_empty():
		return "Target is null or empty!"
	if not get_all_scene_names().has(scene_id):
		return "Scene not found!"
	return "Can travel."
#endregion
		
func on_player_died(_event:Variant = null) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	# TimeManager.SlowMotion(0.3f, AnimationCurve.Constant(0f, 1f, 0.2f))
	await get_tree().create_timer(0.3, true, false, true).timeout
	await get_tree().process_frame
	var has_amulet = player.has_amulet if player else false
	#TimeManager.SlowMotion(5f, AnimationCurve.Linear(0f, 0.5f, timeEnd, 0.25f));
	await get_tree().create_timer(1.2 if has_amulet else 0.1, true, false, true).timeout
	PlayerProfile.current.died_or_teleporting = true
	load_at_last_checkpoint()
