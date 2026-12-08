extends Node
class_name ProjectileReflectableMod

## 反射时发出的信号
signal reflected(hit:Hit)
## 与谐振器作用发生反射时发出的信号
@warning_ignore("unused_signal")
signal reflected_if_resonator

## 范围检测区域，用于获取阵营等信息
@export var aoe:AreaOfEffect
## 是否启用范围检测
@export var toggle_aoe_detection:bool = true
## 是否禁用重力
@export var disable_gravity:bool = true
## 与谐振器反射时是否额外生成其他对象
@export var spawn_other_on_reflect_with_resonator:bool
## 伤害倍率
@export var damage_multi:float = 10.0
## 反射速度的基础值
@export var reflected_velocity_base:float = 100.0
## Y 方向偏移量
@export var offset_y_direction:float
## 反射生效前的延迟时间
@export var delay_before_reflectable:float = 0.1
@export var override_layer_mask_trigger:Trigger
## 覆盖使用的层掩码
@export_flags_2d_physics var override_layer_mask:int
## 反射后生成的预制体
@export var reflected_scene:PackedScene

## 当前关联的投射物实例
var _proj:ProjectileBase

## 是否已经发生反射
var _reflected:bool
## 对象创建时间
var _time_created:float
## 当前阵营；若没有范围检测区域则默认为敌方
var faction:Enums.Faction:
	get:
		if not aoe:
			return Enums.Faction.Enemy
		return aoe.faction

## 是否作为角色计数
var count_as_character:bool = false
## 中心节点
var center:Node2D

## 朝向方向：根据投射物目标方向返回 -1 或 1
var facing_direction:int:
	get:
		if _proj.direction_to_target.x < 0:
			return -1
		return 1

func _ready() -> void:
	_time_created = Time.get_ticks_msec()
	_proj = get_parent() as ProjectileBase
	if not aoe:
		aoe = get_parent().get_node("AreaOfEffect")
		
func reflect(reflecting_hit:Hit, direction:Vector2) -> void:
	if Global.AreaOfEffect_Debug:	
		print("reflect:%s => %s" % [reflecting_hit, direction])
	if _reflected: return
	_reflected = true
	var flag:bool = spawn_other_on_reflect_with_resonator
	#bool flag = spawnOtherOnReflectWithResonator && SkillTree.IsUnlocked("CrystalResonator");
	var projectile:ProjectileBase = _proj
	if flag:
		projectile = reflected_scene.instantiate()
		projectile.global_position = get_parent().global_position
		get_tree().current_scene.add_child(projectile)
	if projectile.aoe:
		projectile.aoe.hit.original_source = aoe.hit.original_source
	direction.y += offset_y_direction
	projectile.set_direction(direction)
	var new_vel:float = maxf(reflected_velocity_base * clampf(reflecting_hit.damage, 5, 7), projectile.velocity.length())
	projectile.deactivate_and_override_velocity(new_vel)
	
	if disable_gravity:
		projectile.linear_damp = 0
		projectile.gravity_scale = 0
	var _aoe:AreaOfEffect = projectile.aoe
	if _aoe:
		_aoe.faction = Enums.Faction.Player
		_aoe.set_hit_dealer(LevelManager.player)
		if not flag:
			_aoe.hit.hit_source_type = Enums.HitSourceType.BypassBlock
			_aoe.hit.bypass_grace_period = true
			_aoe.hit.damage = roundi(_aoe.hit.damage * damage_multi)
			if toggle_aoe_detection:
				_aoe.end_overlap_detection()
				_aoe.begin_overlap_detection()
		_aoe.set_hit_dealer(LevelManager.player)	
	if override_layer_mask_trigger:
		override_layer_mask_trigger.collision_mask = override_layer_mask
	reflected.emit(reflecting_hit)
	if flag:
		get_parent().queue_free()

func receive_hit(hit:Hit) -> Enums.HitResult:
	if _time_created + delay_before_reflectable * 1000 > Time.get_ticks_msec():
		return Enums.HitResult.Ignored
	if hit.faction != Enums.Faction.Player:
		return Enums.HitResult.Ignored
	reflect(hit, Vector2.RIGHT * hit.x_direction)
	return Enums.HitResult.Success
