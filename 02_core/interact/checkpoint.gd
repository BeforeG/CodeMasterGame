extends Interactable
class_name Checkpoint

@export var mini_checkpoint:bool = false
@export var face_right:bool = true
@export var active_interact_trigger:Trigger
@export var prompt_text_key:String = ""     # 对应 LocalizedString

signal loaded_as_active                 

# ---------- 属性覆盖 ----------
func get_prompt_text() -> String:
	return tr(prompt_text_key)

func _entry_exists_in_profile() -> bool:
	return PlayerProfile.current.visited_checkpoints.has(LevelManager.active_scene_id)

static func is_checkpoint_visited(scene_id:String) -> bool:
	return PlayerProfile.current.visited_checkpoints.has(scene_id)

# ---------- 生命周期 ----------
func _ready() -> void:
	if Engine.is_editor_hint():
		return
	if not mini_checkpoint and is_checkpoint_visited(LevelManager.active_scene_id):
		if not _entry_exists_in_profile():
			PlayerProfile.current.visited_checkpoints.append(LevelManager.active_scene_id)
			SaveSystem.save_player_profile()
		loaded_as_active.emit()

# ---------- 覆盖基类钩子 ----------
func on_player_entered() -> void:
	if mini_checkpoint:
		if not LevelManager.is_transitioning:
			PlayerProfile.current.scene_of_latest_checkpoint = LevelManager.active_scene_id
			PlayerProfile.current.mini_checkpoint_active = true
			PlayerProfile.current.mini_checkpoint_spawn_x = global_position.x
			PlayerProfile.current.mini_checkpoint_spawn_y = global_position.y
			PlayerProfile.current.mini_checkpoint_face_right = face_right
			SaveSystem.save_player_profile()
	else:
		EventBus.interactable_in_range_event.emit(self)

func on_player_exited() -> void:
	if not mini_checkpoint:
		EventBus.interactable_out_of_range_event.emit(self)

func save() -> void:
	PlayerProfile.current.scene_of_latest_checkpoint = LevelManager.active_scene_id
	PlayerProfile.current.mini_checkpoint_active = false
	if not is_checkpoint_visited(LevelManager.active_scene_id) and not _entry_exists_in_profile():
		PlayerProfile.current.visited_checkpoints.append(LevelManager.active_scene_id)
	SaveSystem.save_player_profile()

func on_interacted() -> void:
	save()
	EventBus.menu_interaction_submit_event.emit(self)
	if not EventBus.menu_interaction_cancel_event.is_connected(on_interaction_cancel):
		EventBus.menu_interaction_cancel_event.connect(on_interaction_cancel)

func on_interaction_cancel(interactable:Interactable) -> void:
	if interactable != self:
		return
	end_interaction()   # 调基类的公开方法

func on_interaction_ended() -> void:
	if EventBus.menu_interaction_cancel_event.is_connected(on_interaction_cancel):
		EventBus.menu_interaction_cancel_event.disconnect(on_interaction_cancel)
	EventBus.interaction_stopped_event.emit(self)
