# autoload/skill_system.gd
extends Node

signal skill_cd_started(skill_id: String, duration: float)
signal skill_ready(skill_id: String)

var _database: Dictionary = {}    # id -> CombatData
var _cooldowns: Dictionary = {}   # id -> { remaining, base_cooldown }

# 全局冷却缩减（buff、装备），0.0 表示无缩减
var global_cd_reduction: float = 0.0

# ===== 注册 =====
func register(data: CombatData) -> void:
	if data == null or data.id.is_empty():
		push_error("SkillSystem.register: CombatData 无效")
		return
	_database[data.id] = data
	_cooldowns[data.id] = {
		"remaining": 0.0,          		# 当前剩余冷却秒数
		"base_cooldown": data.cooldown  # 技能配置里的基础冷却
	}

func get_data(skill_id: String) -> CombatData:
	return _database.get(skill_id) as CombatData

# ===== 能否释放 =====
func can_use(skill_id: String) -> bool:
	if not _cooldowns.has(skill_id):
		return false
	return _cooldowns[skill_id].remaining <= 0.0

# ===== 开始冷却 =====
func start_timer(skill_id: String) -> void:
	if not _cooldowns.has(skill_id):
		return
	var cd: Dictionary = _cooldowns[skill_id]
	var duration:float = cd.base_cooldown * (1.0 - global_cd_reduction)
	if duration <= 0.0:
		cd.remaining = 0.0
		skill_ready.emit(skill_id)
		return
	cd.remaining = duration
	skill_cd_started.emit(skill_id, duration)

# ===== 查询 =====
func get_remaining(skill_id: String) -> float:
	return _cooldowns.get(skill_id, {}).get("remaining", 0.0)

func get_total_cooldown(skill_id: String) -> float:
	var cd: Dictionary = _cooldowns.get(skill_id, {})
	return cd.get("base_cooldown", 0.0) * (1.0 - global_cd_reduction)

func get_ratio(skill_id: String) -> float:
	var total := get_total_cooldown(skill_id)
	if total <= 0.0:
		return 0.0
	return get_remaining(skill_id) / total

# ===== 每帧更新 =====
func _process(delta: float) -> void:
	for skill_id in _cooldowns.keys():
		var cd: Dictionary = _cooldowns[skill_id]
		if cd.remaining <= 0.0:
			continue
		cd.remaining -= delta
		if cd.remaining <= 0.0:
			cd.remaining = 0.0
			skill_ready.emit(skill_id)
