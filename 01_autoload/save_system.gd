extends Node
# 依赖：PlayerProfile、AchievementProfile、ItemSavableData、EventCenter、FlagAddedEvent

const SAVE_PREFIX := "r"

var _current_profile: PlayerProfile = null

## 只读：外部通过 SaveSystem.current_profile 访问
var current_profile: PlayerProfile:
	get:
		return _current_profile

var save_prefix: String:
	get:
		return SAVE_PREFIX

var preferences_file_path: String:
	get:
		return "user://prefs.prs"

var achievements_file_path: String:
	get:
		return "user://achievs.prs"

var binds_file_path: String:
	get:
		return "user://binds.prs"

# ============================================================
# 路径
# ============================================================

func get_slot_file_path(slot_index: int) -> String:
	return "user://save_%s%d.sav" % [SAVE_PREFIX, slot_index]

# ============================================================
# 文件辅助
# ============================================================

func _remove_file(path: String) -> void:
	if not FileAccess.file_exists(path):
		return
	var dir := DirAccess.open(path.get_base_dir())
	if dir:
		dir.remove(path.get_file())

func _rename_file(from_path: String, to_path: String) -> bool:
	var dir := DirAccess.open(from_path.get_base_dir())
	if dir == null:
		return false
	return dir.rename(from_path.get_file(), to_path.get_file()) == OK

func _copy_file(from_path: String, to_path: String) -> bool:
	if not FileAccess.file_exists(from_path):
		return false
	var src := FileAccess.open(from_path, FileAccess.READ)
	if src == null:
		return false
	var data := src.get_buffer(src.get_length())
	src.close()
	var dst := FileAccess.open(to_path, FileAccess.WRITE)
	if dst == null:
		return false
	dst.store_buffer(data)
	dst.close()
	return true

# ============================================================
# PlayerProfile
# ============================================================

func get_profile(slot_id: int) -> PlayerProfile:
	return _load_profile_from(get_slot_file_path(slot_id))

func dbg_init_profile_for_level_startup() -> void:
	_current_profile = PlayerProfile.new(4)
	save_player_profile()
	print("Editor save cleared!")

func dbg_load_editor_profile_for_level_startup() -> void:
	set_current_profile(4)
	print("Editor save loaded!")

func _save_player_profile(p:PlayerProfile) -> void:
	if p == null:
		push_error("SaveSystem: cannot save null profile")
		return

	var slot_file_path := get_slot_file_path(p.ID)
	var tmp_path := slot_file_path + ".tmp"
	var bak_path := slot_file_path + ".bak"

	# PlayerProfile 自定义序列化（Vector2/Tuple key 需特殊处理）
	var json_str := JSON.stringify(p.to_dict(), "\t")

	# 1) 写 tmp
	var f := FileAccess.open(tmp_path, FileAccess.WRITE)
	if f == null:
		push_error("SaveSystem: failed to open tmp file: " + tmp_path)
		return
	f.store_string(json_str)
	f.close()

	# 2) 备份原文件（Godot 无 File.Replace，手动模拟）
	if FileAccess.file_exists(slot_file_path):
		_remove_file(bak_path)
		_copy_file(slot_file_path, bak_path)
		_remove_file(slot_file_path)

	# 3) tmp -> slot
	if not _rename_file(tmp_path, slot_file_path):
		push_error("SaveSystem: failed to move tmp file to slot")

func save_player_profile() -> void:
	if _current_profile == null:
		push_error("SaveSystem: no current profile to save")
		return
	_save_player_profile(_current_profile)

func delete_profile(slot_id: int) -> void:
	_delete_profile_file(get_slot_file_path(slot_id + 10))
	_delete_profile_file(get_slot_file_path(slot_id))
	reset_current_profile()

func _delete_profile_file(path: String) -> void:
	_remove_file(path)
	_remove_file(path + ".bak")
	_remove_file(path + ".tmp")

func _load_profile_from(path: String) -> PlayerProfile:
	if not FileAccess.file_exists(path):
		path += ".bak"
		if not FileAccess.file_exists(path):
			return null

	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_error("SaveSystem: failed to open: " + path)
		return null
	var text := f.get_as_text()
	f.close()

	var json := JSON.new()
	if json.parse(text) != OK:
		push_error("Invalid save file '%s'. Renaming. Exception: %s"
				% [path, json.get_error_message()])
		_rename_invalid(path)
		return null

	if typeof(json.data) != TYPE_DICTIONARY:
		push_error("Invalid save file '%s': root is not dictionary. Renaming." % path)
		_rename_invalid(path)
		return null

	# 注意：PlayerProfile.from_dict 需要你自己实现（参见前次回答）
	#return PlayerProfile.from_dict(json.data)
	return null

func _rename_invalid(path: String) -> void:
	var invalid_path := path + ".invalid"
	_remove_file(invalid_path)
	_rename_file(path, invalid_path)

func set_current_profile(slot_id: int) -> void:
	if _current_profile == null or _current_profile.ID != slot_id:
		_current_profile = get_profile(slot_id)
		if _current_profile == null:
			_current_profile = PlayerProfile.new(slot_id)
			_save_player_profile(_current_profile)

func reset_current_profile() -> void:
	_current_profile = null

func do_any_saves_exist() -> bool:
	for i in range(3):
		if get_profile(i) != null:
			return true
	return false

func check_migrate_saves_to_split_challenge_mode() -> void:
	for i in range(3):
		var profile := get_profile(i)
		if profile != null and not profile.storyDemoCheckpointScene.is_empty():
			# 挑战模式：新 ID = i + 10
			var challenge := PlayerProfile.copy_with_new_id(profile, i + 10)
			challenge.storyDemoCheckpointScene = ""
			challenge.miniCheckpointActive = false
			challenge.miniCheckpointSpawnX = 0.0
			challenge.miniCheckpointSpawnY = 0.0
			_save_player_profile(challenge)

			# 剧情模式：新 ID = i
			var story := PlayerProfile.new(i)
			story.sceneOfLatestCheckpoint = profile.storyDemoCheckpointScene
			story.storyDemoCheckpointScene = ""
			story.miniCheckpointActive = profile.miniCheckpointActive
			story.miniCheckpointSpawnX = profile.miniCheckpointSpawnX
			story.miniCheckpointSpawnY = profile.miniCheckpointSpawnY
			story.healedAtLeastOnce = profile.healedAtLeastOnce
			story.worldFlags = profile.worldFlags.duplicate()
			story.worldObjectsInteracted = profile.worldObjectsInteracted.duplicate()
			story.currency = profile.currency
			_save_player_profile(story)

# ============================================================
# 通用 Key-Value
# ============================================================

func _load_key_value_data_from(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_error("SaveSystem: failed to open: " + path)
		return {}
	var text := f.get_as_text()
	f.close()

	var json := JSON.new()
	if json.parse(text) != OK:
		push_error("SaveSystem: JSON parse failed: %s (%s)"
				% [path, json.get_error_message()])
		return {}
	if typeof(json.data) != TYPE_DICTIONARY:
		return {}
	return json.data

# ============================================================
# 偏好 / 绑定 / 成就
# ============================================================

func save_preferences(prefs: Dictionary) -> void:
	var contents := JSON.stringify(prefs, "\t")
	var f := FileAccess.open(preferences_file_path, FileAccess.WRITE)
	if f == null:
		push_error("SaveSystem: failed to open preferences file")
		return
	f.store_string(contents)
	f.close()

func get_preferences() -> Dictionary:
	return _load_key_value_data_from(preferences_file_path)

# ------------------------------------------------------------
# Binds（Unity InputSystem 专属 API）
# ------------------------------------------------------------

func save_binds(input_asset) -> void:
	# 原 C# 用 InputActionAsset.SaveBindingOverridesAsJson()。
	# Godot 没有等价 API，InputMap 是全局的，不按 asset 序列化。
	# 如果你的输入是自建数据结构，请改成调用它自己的 to_json()/to_dict()。
	if input_asset == null:
		push_error("SaveSystem: input_asset is null")
		return
	var contents: String
	if input_asset.has_method("to_json"):
		contents = input_asset.to_json()
	else:
		push_error("SaveSystem: input_asset 没有 to_json()，请自行实现 binds 序列化")
		return
	var f := FileAccess.open(binds_file_path, FileAccess.WRITE)
	if f == null:
		push_error("SaveSystem: failed to open binds file")
		return
	f.store_string(contents)
	f.close()

func get_binds() -> String:
	if not FileAccess.file_exists(binds_file_path):
		return ""
	var f := FileAccess.open(binds_file_path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text

# ------------------------------------------------------------
# 成就
# ------------------------------------------------------------

func save_achievements(profile) -> void:
	# 假设 AchievementProfile 有 to_dict()；否则传 Dictionary 进来
	var data = profile.to_dict() if profile.has_method("to_dict") else profile
	var contents := JSON.stringify(data, "\t")
	var f := FileAccess.open(achievements_file_path, FileAccess.WRITE)
	if f == null:
		push_error("SaveSystem: failed to open achievements file")
		return
	f.store_string(contents)
	f.close()

func get_achievements():
	if not FileAccess.file_exists(achievements_file_path):
		return null
	var f := FileAccess.open(achievements_file_path, FileAccess.READ)
	if f == null:
		return null
	var text := f.get_as_text()
	f.close()

	var json := JSON.new()
	if json.parse(text) != OK:
		push_error("SaveSystem: Invalid achievement file. " + json.get_error_message())
		return null
	# 假设 AchievementProfile 有 from_dict()
	#return AchievementProfile.from_dict(json.data)
	return null
