class_name PlayerProfile
extends RefCounted

# ============================================================
# 常量
# ============================================================
const demo: bool = false
const showcase: bool = false  # C# 原为 [Obsolete]，Godot 无对应

# ============================================================
# 静态当前档案（对应 C# 的 PlayerProfile.Current）
# 需要 Godot 4.1+ 的 static var getter
# ============================================================
static var current: PlayerProfile:
	get:
		return SaveSystem.current_profile

# ============================================================
# 实例数据
# ============================================================

var id: int:
	get:
		return _id
var _id: int = -1

## 创建日期（用 Unix 时间戳，Godot 无 DateTime）
var date_created: int = 0

var version: String = ""

var scene_of_latest_checkpoint: String = ""
var story_demo_checkpoint_scene: String = ""

var mini_checkpoint_active: bool = false
var died_or_teleporting: bool = false
var mini_checkpoint_spawn_x: float = 0.0
var mini_checkpoint_spawn_y: float = 0.0
var mini_checkpoint_face_right: bool = false

var current_hp: int = -1
var current_mana: int = -1
var current_ward: int = -1
var current_weapon: int = 0
var currency: int = 0
var skill_points: int = 0
var skill_points_ever_collected: int = 0
var mana_shards_collected: int = 0
var life_shards_collected: int = 0
var max_artifact_slots: int = 1

## FuryModeEffect 假设为 enum；Godot 里用 int 存储
var fury_mode_effect_a: int = Fury.ModeEffect.None   
var fury_mode_effect_b: int = Fury.ModeEffect.None 

var transitioning_entrance: String = ""
var healed_at_least_once: bool = false
var shown_rune_tut: bool = false
var shown_dash_tut: bool = false

## artifacts: Dictionary<String, ItemSavableData>
var artifacts: Dictionary = {}

## skill_datas: Dictionary<String, ItemSavableData>
var skill_datas: Dictionary = {}

## 技能槽，初始 ["", "Heal"]
var skill_slots: Array[String] = ["", "Heal"]

## 世界标记（存小写）
var world_flags: Array[String] = []

## 访问过的区域
var visited_regions: Array[String] = []

## 地图标记：Dictionary<Vector2, int>
## Vector2 是值类型且有 hash，可直接作 key
var map_markers: Dictionary = {}

## 地图图标：Dictionary<String, int>
var map_icon_positions: Dictionary = {}

## 访问过的检查点
var visited_checkpoints: Array[String] = []

## 模拟 HashSet<string>(OrdinalIgnoreCase)
## 存成 { "scene_lowercase": true }
var visited_scenes: HashSet = HashSet.new()

## 模拟 HashSet<string>(OrdinalIgnoreCase)
var visited_map_chunks: HashSet = HashSet.new()

## 原为 Dictionary<Tuple<string, int>, int>
## 改造成 key = "scene|objectId" 的字符串
var world_objects_interacted: Dictionary = {}

## 战斗试炼完成记录：Array<CombatTrialCompletion>
var combat_trials_completed: Array = []

## 试炼场波次：Dictionary<int, int>
var crucible_id_and_wave_sets_reached: Dictionary = {}

# ============================================================
# 构造函数
# ============================================================

func _init(slot_id: int = -1) -> void:
	if slot_id < 0:
		return
	_id = slot_id
	date_created = int(Time.get_unix_time_from_system())
	version = ProjectSettings.get_setting("application/config/version", "0.0.0")
	scene_of_latest_checkpoint = ""
	story_demo_checkpoint_scene = ""
	shown_rune_tut = false
	shown_dash_tut = false
	mini_checkpoint_spawn_x = 0.0
	mini_checkpoint_spawn_y = 0.0
	mini_checkpoint_active = false
	current_hp = -1
	current_mana = -1
	current_ward = -1
	currency = 0
	skill_points = 0
	skill_points_ever_collected = 0
	mana_shards_collected = 0
	life_shards_collected = 0
	max_artifact_slots = 1
	current_weapon = 0
	fury_mode_effect_a = Fury.ModeEffect.None
	fury_mode_effect_b = Fury.ModeEffect.None
	transitioning_entrance = ""
	artifacts = {}
	skill_datas = {}
	skill_slots = ["", "Heal"]
	world_flags = []
	map_markers = {}
	visited_checkpoints = []
	visited_scenes = HashSet.new()
	visited_map_chunks = HashSet.new()
	visited_regions = []
	map_icon_positions = {}
	crucible_id_and_wave_sets_reached = {}
	world_objects_interacted = {}
	combat_trials_completed = []

## 复制构造（对应 PlayerProfile(PlayerProfile original, int newID)）
static func copy_with_new_id(original: PlayerProfile, new_id: int) -> PlayerProfile:
	var p := PlayerProfile.new(new_id)
	p._id = new_id
	p.date_created = int(Time.get_unix_time_from_system())
	p.version = original.version
	p.scene_of_latest_checkpoint = original.scene_of_latest_checkpoint
	p.story_demo_checkpoint_scene = original.story_demo_checkpoint_scene
	p.shown_rune_tut = original.shown_rune_tut
	p.shown_dash_tut = original.shown_dash_tut
	p.mini_checkpoint_spawn_x = original.mini_checkpoint_spawn_x
	p.mini_checkpoint_spawn_y = original.mini_checkpoint_spawn_y
	p.mini_checkpoint_active = original.mini_checkpoint_active
	p.current_hp = original.current_hp
	p.current_mana = original.current_mana
	p.current_ward = original.current_ward
	p.currency = original.currency
	p.skill_points = original.skill_points
	p.skill_points_ever_collected = original.skill_points_ever_collected
	p.mana_shards_collected = original.mana_shards_collected
	p.life_shards_collected = original.life_shards_collected
	p.max_artifact_slots = original.max_artifact_slots
	p.current_weapon = original.current_weapon
	p.fury_mode_effect_a = original.fury_mode_effect_a
	p.fury_mode_effect_b = original.fury_mode_effect_b
	p.transitioning_entrance = original.transitioning_entrance
	# 浅拷贝；如果 ItemSavableData 是可变对象且需要深拷贝，要单独写
	p.artifacts = original.artifacts.duplicate()
	p.skill_datas = original.skill_datas.duplicate()
	p.skill_slots = original.skill_slots.duplicate()
	p.world_flags = original.world_flags.duplicate()
	p.map_markers = original.map_markers.duplicate()
	p.visited_regions = original.visited_regions.duplicate()
	p.map_icon_positions = original.map_icon_positions.duplicate()
	p.visited_checkpoints = original.visited_checkpoints.duplicate()
	p.visited_scenes = _array_to_hs(original.visited_scenes.get_all())
	p.visited_map_chunks = _array_to_hs(original.visited_map_chunks.get_all())
	p.crucible_id_and_wave_sets_reached = original.crucible_id_and_wave_sets_reached.duplicate()
	p.world_objects_interacted = original.world_objects_interacted.duplicate()
	p.combat_trials_completed = original.combat_trials_completed.duplicate()
	return p

# ============================================================
# 只读计算属性（对应 C# 的属性）
# ============================================================

func get_mana_orbs_collected() -> int:
	return roundi(float(mana_shards_collected) / 2.0)

func get_life_orbs_collected() -> int:
	return roundi(float(life_shards_collected) / 3.0)

## 对应 [JsonIgnore] hasUcheckedRunes（保留原拼写）
func has_unchecked_runes() -> bool:
	for data in artifacts.values():
		if data.NewlyAcquired:
			return true
	return false

## 对应 [JsonIgnore] hasUncheckedSkills
func has_unchecked_skills() -> bool:
	#for key in skill_datas:
	#	var skill = SkillTree.get_skill(key)
	#	if skill == null:
	#		continue
	#	if skill.IsSpell and skill.Allocated and skill_datas[key].NewlyAcquired \
	#			and skill.ID != "Heal" and skill.ID != "Firestorm":
	#		return true
	return false

## 对应 [JsonIgnore] hasUncheckedMasteries
func has_unchecked_masteries() -> bool:
	#for key in skill_datas:
	#	var skill = SkillTree.get_skill(key)
	#	if skill == null:
	#		continue
	#	if skill.CanLearnAtCheckpointAndPrereqsMet and skill_datas[key].NewlyAcquired:
	#		return true
	return false

## 对应 CollectedArtifacts
func get_collected_artifacts() -> int:
	var count := 0
	for data in artifacts.values():
		if data.Collected:
			count += 1
	return count

# ============================================================
# 完成度计算
# ============================================================

func get_completion() -> int:
	if scene_of_latest_checkpoint == "prologuedream":
		return 0

	var total := 0
	total += mana_shards_collected
	total += life_shards_collected
	total += get_collected_artifacts()
	total += (max_artifact_slots - 1)
	total += clampi(skill_points_ever_collected, 0, 20)
	total += 1 if _is_skill_allocated("WallJump") else 0
	total += 1 if _is_skill_allocated("Dash") else 0
	total += 1 if _is_skill_allocated("FurySlotA") else 0
	total += 1 if _is_skill_allocated("FurySlotB") else 0
	total += 1 if _is_skill_allocated("CrystalResonator") else 0
	total += 1 if _is_skill_allocated("Firestorm") else 0
	total += 1 if _is_skill_allocated("Earthshatter") else 0
	total += 1 if _is_skill_allocated("Blink") else 0
	total += 1 if _is_skill_allocated("FlameRise") else 0
	total += 1 if _is_skill_allocated("Drain") else 0
	total += 1 if _is_skill_allocated("Fissure") else 0
	total += 1 if _is_skill_allocated("Thunderbolt") else 0
	total += 1 if _is_skill_allocated("Barrage") else 0
	total += 1 if _is_skill_allocated("BladeEcho") else 0
	total += 1 if _is_skill_allocated("Ward") else 0
	total += 1 if _is_skill_allocated("Apotheosis") else 0
	total += 1 if world_flags.has("witchdefeated") else 0
	total += 1 if world_flags.has("received_spear") else 0
	total += 1 if world_flags.has("received_sword") else 0

	return clampi(total, 0, 100)

func _is_skill_allocated(skill_id: String) -> bool:
	return skill_datas.has(skill_id) and skill_datas[skill_id].Collected

# ============================================================
# 静态方法
# ============================================================

static func has_world_flag(string_id: String) -> bool:
	return current.world_flags.has(string_id.to_lower())

static func add_world_flag(string_id: String) -> bool:
	string_id = string_id.to_lower()
	if current.world_flags.has(string_id):
		return false
	current.world_flags.append(string_id)
	#EventCenter.invoke(FlagAddedEvent.new(string_id))
	return true

static func remove_world_flag(string_id: String) -> bool:
	string_id = string_id.to_lower()
	if not current.world_flags.has(string_id):
		push_error("World flag did not exist! " + string_id)
		return false
	current.world_flags.erase(string_id)
	return true

static func is_item_newly_acquired(item_id: String) -> bool:
	if current.artifacts.has(item_id):
		return current.artifacts[item_id].NewlyAcquired
	if current.skill_datas.has(item_id):
		return current.skill_datas[item_id].NewlyAcquired
	return false

static func clear_newly_acquired_item_status(item_id: String) -> void:
	if current.artifacts.has(item_id) and current.artifacts[item_id] != null:
		current.artifacts[item_id].NewlyAcquired = false
	if current.skill_datas.has(item_id) and current.skill_datas[item_id] != null:
		current.skill_datas[item_id].NewlyAcquired = false

# ============================================================
# 世界对象交互辅助（替代 Tuple<string, int> key）
# ============================================================

func world_object_key(scene_name: String, object_id: int) -> String:
	return "%s|%d" % [scene_name, object_id]

func world_object_get(scene_name: String, object_id: int, default_value: int = 0) -> int:
	return world_objects_interacted.get(world_object_key(scene_name, object_id), default_value)

func world_object_set(scene_name: String, object_id: int, value: int) -> void:
	world_objects_interacted[world_object_key(scene_name, object_id)] = value
	
# ============================================================
# 序列化 / 反序列化
# ============================================================

func to_dict() -> Dictionary:
	var p := current
	if p == null:
		return {}

	var d := {}
	d["id"] = p._id
	d["date_created"] = p.date_created
	d["version"] = p.version
	d["scene_of_latest_checkpoint"] = p.scene_of_latest_checkpoint
	d["story_demo_checkpoint_scene"] = p.story_demo_checkpoint_scene
	d["mini_checkpoint_active"] = p.mini_checkpoint_active
	d["died_or_teleporting"] = p.died_or_teleporting
	d["mini_checkpoint_spawn_x"] = p.mini_checkpoint_spawn_x
	d["mini_checkpoint_spawn_y"] = p.mini_checkpoint_spawn_y
	d["mini_checkpoint_face_right"] = p.mini_checkpoint_face_right

	d["current_hp"] = p.current_hp
	d["current_mana"] = p.current_mana
	d["current_ward"] = p.current_ward
	d["current_weapon"] = p.current_weapon
	d["currency"] = p.currency
	d["skill_points"] = p.skill_points
	d["skill_points_ever_collected"] = p.skill_points_ever_collected
	d["mana_shards_collected"] = p.mana_shards_collected
	d["life_shards_collected"] = p.life_shards_collected
	d["max_artifact_slots"] = p.max_artifact_slots
	d["fury_mode_effect_a"] = p.fury_mode_effect_a
	d["fury_mode_effect_b"] = p.fury_mode_effect_b
	d["transitioning_entrance"] = p.transitioning_entrance
	d["healed_at_least_once"] = p.healed_at_least_once
	d["shown_rune_tut"] = p.shown_rune_tut
	d["shown_dash_tut"] = p.shown_dash_tut

	# artifacts: Dictionary<String, ItemSavableData>
	var arts := {}
	for k in p.artifacts:
		var v = p.artifacts[k]
		arts[k] = v.to_dict() if v != null and v.has_method("to_dict") else v
	d["artifacts"] = arts

	# skill_datas: Dictionary<String, ItemSavableData>
	var skills := {}
	for k in p.skill_datas:
		var v = p.skill_datas[k]
		skills[k] = v.to_dict() if v != null and v.has_method("to_dict") else v
	d["skill_datas"] = skills

	d["skill_slots"] = p.skill_slots.duplicate()
	d["world_flags"] = p.world_flags.duplicate()
	d["visited_regions"] = p.visited_regions.duplicate()
	d["visited_checkpoints"] = p.visited_checkpoints.duplicate()
	d["map_icon_positions"] = p.map_icon_positions.duplicate()

	# map_markers: Dictionary<Vector2, int> → [{x, y, v}]
	var markers := []
	for k in p.map_markers:
		markers.append({"x": k.x, "y": k.y, "v": p.map_markers[k]})
	d["map_markers"] = markers

	# HashSet → Array
	d["visited_scenes"] = _hs_to_array(p.visited_scenes)
	d["visited_map_chunks"] = _hs_to_array(p.visited_map_chunks)

	d["world_objects_interacted"] = p.world_objects_interacted.duplicate()

	# combat_trials_completed: Array<CombatTrialCompletion>
	var trials := []
	for t in p.combat_trials_completed:
		if t != null and t.has_method("to_dict"):
			trials.append(t.to_dict())
		else:
			trials.append(t)
	d["combat_trials_completed"] = trials

	# crucible: Dictionary<int, int> → JSON key 只能是字符串
	var crucible := {}
	for k in p.crucible_id_and_wave_sets_reached:
		crucible[str(k)] = p.crucible_id_and_wave_sets_reached[k]
	d["crucible_id_and_wave_sets_reached"] = crucible

	return d

static func from_dict(data: Dictionary) -> PlayerProfile:
	if data == null or data.is_empty():
		return null

	var p := PlayerProfile.new(int(data.get("id", 1)))
	p._id = int(data.get("id", 1))
	p.date_created = int(data.get("date_created", 0))
	p.version = str(data.get("version", p.version))
	p.scene_of_latest_checkpoint = str(data.get("scene_of_latest_checkpoint", ""))
	p.story_demo_checkpoint_scene = str(data.get("story_demo_checkpoint_scene", ""))
	p.mini_checkpoint_active = bool(data.get("mini_checkpoint_active", false))
	p.died_or_teleporting = bool(data.get("died_or_teleporting", false))
	p.mini_checkpoint_spawn_x = float(data.get("mini_checkpoint_spawn_x", 0.0))
	p.mini_checkpoint_spawn_y = float(data.get("mini_checkpoint_spawn_y", 0.0))
	p.mini_checkpoint_face_right = bool(data.get("mini_checkpoint_face_right", false))

	p.current_hp = int(data.get("current_hp", -1))
	p.current_mana = int(data.get("current_mana", -1))
	p.current_ward = int(data.get("current_ward", -1))
	p.current_weapon = int(data.get("current_weapon", 0))
	p.currency = int(data.get("currency", 0))
	p.skill_points = int(data.get("skill_points", 0))
	p.skill_points_ever_collected = int(data.get("skill_points_ever_collected", 0))
	p.mana_shards_collected = int(data.get("mana_shards_collected", 0))
	p.life_shards_collected = int(data.get("life_shards_collected", 0))
	p.max_artifact_slots = int(data.get("max_artifact_slots", 1))
	p.fury_mode_effect_a = int(data.get("fury_mode_effect_a", 0))
	p.fury_mode_effect_b = int(data.get("fury_mode_effect_b", 0))
	p.transitioning_entrance = str(data.get("transitioning_entrance", ""))
	p.healed_at_least_once = bool(data.get("healed_at_least_once", false))
	p.shown_rune_tut = bool(data.get("shown_rune_tut", false))
	p.shown_dash_tut = bool(data.get("shown_dash_tut", false))

	# artifacts
	var raw_artifacts = data.get("artifacts", {})
	if raw_artifacts is Dictionary:
		for k in raw_artifacts:
			var v = raw_artifacts[k]
			if v is Dictionary:
				pass
				#p.artifacts[k] = ItemSavableData.from_dict(v)
			else:
				p.artifacts[k] = v

	# skill_datas
	var raw_skills = data.get("skill_datas", {})
	if raw_skills is Dictionary:
		for k in raw_skills:
			var v = raw_skills[k]
			if v is Dictionary:
				pass
				#p.skill_datas[k] = ItemSavableData.from_dict(v)
			else:
				p.skill_datas[k] = v

	# skill_slots: Array[String]
	var raw_slots = data.get("skill_slots", ["", "Heal"])
	var slots: Array[String] = []
	if raw_slots is Array:
		for s in raw_slots:
			slots.append(str(s))
	if slots.is_empty():
		slots = ["", "Heal"]
	p.skill_slots = slots

	# 字符串数组
	p.world_flags = _to_string_array(data.get("world_flags", []))
	p.visited_regions = _to_string_array(data.get("visited_regions", []))
	p.visited_checkpoints = _to_string_array(data.get("visited_checkpoints", []))

	# map_icon_positions: Dictionary<String, int>
	var raw_icons = data.get("map_icon_positions", {})
	var icons := {}
	if raw_icons is Dictionary:
		for k in raw_icons:
			icons[str(k)] = int(raw_icons[k])
	p.map_icon_positions = icons

	# map_markers: 兼容数组格式与旧的 "x,y" 字符串键格式
	var raw_markers = data.get("map_markers", [])
	if raw_markers is Array:
		for item in raw_markers:
			if item is Dictionary:
				var x := float(item.get("x", 0.0))
				var y := float(item.get("y", 0.0))
				p.map_markers[Vector2(x, y)] = int(item.get("v", 0))
	elif raw_markers is Dictionary:
		for k in raw_markers:
			var parts := str(k).split(",")
			if parts.size() == 2:
				p.map_markers[Vector2(float(parts[0]), float(parts[1]))] = int(raw_markers[k])

	# HashSet
	p.visited_scenes = _array_to_hs(data.get("visited_scenes", []))
	p.visited_map_chunks = _array_to_hs(data.get("visited_map_chunks", []))
	
	# world_objects_interacted
	var raw_woi = data.get("world_objects_interacted", {})
	var woi := {}
	if raw_woi is Dictionary:
		for k in raw_woi:
			woi[str(k)] = int(raw_woi[k])
	p.world_objects_interacted = woi

	# combat_trials_completed
	var raw_trials = data.get("combat_trials_completed", [])
	var trials := []
	if raw_trials is Array:
		for t in raw_trials:
			if t is Dictionary:
				pass
				#trials.append(CombatTrialCompletion.from_dict(t))
			else:
				trials.append(t)
	p.combat_trials_completed = trials

	# crucible: 字符串 key 转回 int
	var raw_crucible = data.get("crucible_id_and_wave_sets_reached", {})
	var crucible := {}
	if raw_crucible is Dictionary:
		for k in raw_crucible:
			crucible[int(str(k))] = int(raw_crucible[k])
	p.crucible_id_and_wave_sets_reached = crucible

	return p


# ============================================================
# 序列化辅助
# ============================================================

static func _to_string_array(raw) -> Array[String]:
	var arr: Array[String] = []
	if raw == null:
		return arr
	if raw is Array:
		for v in raw:
			arr.append(str(v))
	return arr

static func _hs_to_array(hs:HashSet) -> Array:
	if hs == null:
		return []
	if hs.has_method("get_all"):
		return hs.get_all()
	return []

static func _array_to_hs(raw:Array) -> HashSet:
	var hs := HashSet.new()
	if raw == null:
		return hs
	if raw is Array:
		for v in raw:
			hs.add(v)
	return hs
