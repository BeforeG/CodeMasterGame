extends ActionTask
class_name ShootProjectile

## 源节点路径
@export var source_path:NodePath
## 源位置节点（用于确定发射起点）
var source_node:Node2D
## 目标节点
var target:Node2D
## 是否朝当前朝向发射
@export var fire_toward_facing:bool
## 是否随机化发射位置
@export var randomize_position:bool
## 随机化位置偏移量
@export var randomize_position_amount:int = 12
## 发射数量
@export var amount:int = 1
## 目标方向
var target_direction:Variant = null
@export var target_vector_meta:String
## 目标向量
var target_vector:Variant = null
## 相对目标的偏移量
@export var offset_from_target:Vector2
## 抛射物基础场景
@export var projectile_base:PackedScene
## 角度吸附步长（0 到 180 度）
@export_range(0, 180) var snap_angle:int
## 是否覆盖抛射物初始速度
@export var do_override_initial_speed:bool = true
## 覆盖后的抛射物速度
@export var override_projectile_speed:float
## 对抗重力的距离因子
@export var distance_factor_against_gravity:float
## 距离因子阻尼
@export var damp_distance_factor:float
## 旋转角度
@export var rotation:float
## 由距离因子附加的速度
@export var extra_speed_from_distance_factor:float
## 向下射击时是否阻尼
@export var damp_shooting_down:bool
## 是否直接朝向移动方向
@export var direct_to_movement:bool
## 是否将目标设置为最近的可伤害对象
@export var set_target_to_closest_damageable:bool
## 是否启用散布
@export var spread:bool
## 散布强度
@export var spread_intensity:float = 0.15
## 是否朝移动向量方向旋转
@export var rotate_towards_movement_vector:bool

func set_data(_agent:Character,_state:BaseState = null) -> void:
	super(_agent, _state)
	if source_path:
		source_node = agent.state_machine.get_node_or_null(source_path)

func on_execute() -> void:
	super()	
	if target_vector_meta:
		if state:
			target_vector = state.get_meta(target_vector_meta)
	_shoot()
	end_action(Status.Success)

func _shoot() -> void:
	var source_position:Vector2 = agent.global_position if not source_node else source_node.global_position
	for i in amount:
		var projectile:ProjectileBase = projectile_base.instantiate()
		projectile.global_position = source_position + random_point_in_circle(randomize_position_amount) if randomize_position else source_position
		agent.get_tree().current_scene.add_child(projectile)
		
		if agent is Character:
			if projectile.aoe:
				projectile.aoe.set_hit_dealer(agent)
				
		var vector2:Vector2 = offset_from_target
		var num:float = agent.facing_direction
		if set_target_to_closest_damageable:
			var vector3:Vector2 = Vector2(LevelManager.player.facing_direction, InputProvider.vertical.digital_value) if direct_to_movement else Vector2.ZERO
			#anyHittableNearby 是一个静态变量
			if Player.any_hittable_nearby:
				pass
			#if (Fjor.anyHittableNearby)
			#{
				#Transform transform = (Fjor.VisibleClosestCombatant ? Fjor.VisibleClosestCombatant.Center : Fjor.VisibleClosestHittable.Center);
				#projectileBase.SetTarget(transform);
				#num *= 2.5f;
				#vector2 = Vector2.Lerp(((Vector2)transform.position - (Vector2)sourcePosition.value.position).normalized, vector3, 0.5f) + offsetFromTarget.value;
			#}
			else:
				vector2 = vector3 + offset_from_target
			if fire_toward_facing:
				if (vector2.x < 0 and agent.facing_direction > 0) or (vector2.x > 0 and agent.facing_direction < 0):
					vector2.x *= -1
		elif not target_direction:
			if fire_toward_facing:
				if vector2.x == 0: 
					vector2.x = 1.0
				vector2.x *= agent.facing_direction
			elif not target or target_vector != Vector2.ZERO:	 
				var vector4:Vector2 = (target_vector as Vector2 if target_vector else (Vector2.ZERO if not target else target.global_position)) - source_position
				var vector5:Vector2 = offset_from_target
				#print("Before====vector4:%s vector5:%s" % [vector4, vector5])
				if distance_factor_against_gravity != 0:
					vector5.y += vector4.x * vector4.x * distance_factor_against_gravity
					vector5.y -= damp_distance_factor * vector5.y
				#print("After=====vector4:%s vector5:%s" % [vector4, vector5])
				vector2 = (vector4 + vector5).normalized()
		if spread:
			vector2.x += randf_range(-spread_intensity, spread_intensity)
			vector2.y += randf_range(-spread_intensity, spread_intensity)
		if target:
			projectile.set_target(target.center if target is Character else target)
		vector2 = vector2.rotated(deg_to_rad(rotation * num)) # 旋转向量
		projectile.set_direction(vector2, snap_angle)
		projectile.source = agent.center as Node2D if (agent is Character) else agent
		projectile.caster = agent
		if do_override_initial_speed:
			var vector6:Vector2 = (target_vector if target_vector else (Vector2.ZERO if not target else target.global_position)) - source_position
			var num2:float = override_projectile_speed + vector6.length_squared() * extra_speed_from_distance_factor
			if damp_shooting_down:
				num2 = lerpf(num2, num2*0.6, -vector2.y)
			projectile.min_initial_velocity = num2
			projectile.max_initial_velocity = num2

		projectile.activate()
	
## 随机生成圆周向量	
func random_point_in_circle(radius: float) -> Vector2:
	var angle:float = randf_range(0.0, TAU) # 随机角度 0 到 360 度
	var dist:float = sqrt(randf()) * radius # 使用 sqrt 保证点在圆内均匀分布
	return Vector2.RIGHT.rotated(angle) * dist
