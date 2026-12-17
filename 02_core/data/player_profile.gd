@tool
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
var fury_mode_effect_a: int = 0  # FuryModeEffect.None
var fury_mode_effect_b: int = 0  # FuryModeEffect.None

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
	fury_mode_effect_a = 0
	fury_mode_effect_b = 0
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
	p.visited_scenes = original.visited_scenes.duplicate()
	p.visited_map_chunks = original.visited_map_chunks.duplicate()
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
