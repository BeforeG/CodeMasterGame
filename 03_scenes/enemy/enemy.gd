extends Character
class_name Enemy

@export var idle_time:float = 1.0

@onready var wall_ray_cast: RayCast2D = %WallRayCast
@onready var ground_ray_cast: RayCast2D = %GroundRayCast
@onready var target_ray_cast: RayCast2D = %TargetRayCast

@onready var skills:Node2D = %Skills
@onready var triggers: Node2D = %Triggers

var wall_detected: = false         #墙体检测
var ground_detected: = false       #地面边缘检测

@export var battle_move_speed:float = 100      #追击时移动速度
@export var attack_distance:float = 50         #距离目标多远开始攻击
@export var battle_time_duration:float = 5     #攻击状态保持的持续时间，每次攻击后会刷新重新计时

@export_group("基础数据")
@export var speed:int

@export_group("动画状态数据")
@export var state_list:Array[AnimationStateData] = []

@export_group("技能数据")
@export var skill_data_list:Array[EnemySkillData] = []
		 
func _ready() -> void:
	
	faction = Enums.Faction.Enemy
	center = %Center
	direction = 1 if randi() % 10 > 5 else -1
	
	for skill_data in skill_data_list:
		var skill_node2d:Node2D = Global.Skill.instantiate()
		skill_node2d.name = skill_data.skill_name
		
		var area_of_effect := skill_node2d.get_node_or_null("AreaOfEffect") as AreaOfEffect
		area_of_effect.set_data(skill_data.area_of_effect_data)
		area_of_effect.hit.set_data(skill_data.hit_data)
		area_of_effect.set_hit_dealer(self)
		skills.add_child(skill_node2d)
	
	for state_data in state_list:	
		var state := AnimationState.new()
		state_machine.register(state_data.id, state, self)
		state.set_data(state_data)

	super()
	
	poise.max_value = 1

func _physics_process(delta: float) -> void:
	super(delta)
	
#目标检测	
func target_detected() -> bool:	
	#get_collider()返回射线相交的第一个物体
	return target_ray_cast.is_colliding() and target_ray_cast.get_collider() is Player

#如果检测到目标返回目标对象	
func get_target_reference() -> Object:
	if target == null && target_detected():
		target = target_ray_cast.get_collider() as Player	
	return target	
	
#override
func _collision_detection() -> void:
	wall_detected = wall_ray_cast.is_colliding()
	ground_detected = ground_ray_cast.is_colliding()

#override	
func flip() -> void:
	_sprite.scale.x *= -1
	#_sprite.offset.x *= -1
	facing_direction *= -1
	#collision.position.x *= -1
	skills.scale.x *= -1
	triggers.scale.x *= -1
	#if shadow: shadow.scale.x *= -1
	
## 播放动画	
func play_animation(anim_name: StringName = &"", reset: bool = true) -> void:
	# 如果要求重置，且当前正是这个动画，先停止并重置进度
	if reset and animation_player.current_animation == anim_name:
		animation_player.stop(true) # 停止并重置到 0
	
	# 如果 reset 为 false，或者播放的是不同动画，直接 play 即可
	# play() 对相同动画会续播，对不同动画会从头播放
	animation_player.play(anim_name)

## 获取当前动画播放到哪一帧，目前是给动画流转判断条件用的
func get_current_animation_frame(anim_name:String) -> int:
	if animation_player.current_animation != anim_name:
		return -1  # 表示当前并未播放该动画
		
	#获取动画资源并判空
	var animation: Animation = animation_player.get_animation(anim_name)
	if animation == null:
		return -1
		
	#step 必须大于 0
	var step: float = animation.step
	if step <= 0.0:
		return 0 
		
	#当前播放时间（秒）
	var current_pos: float = animation_player.current_animation_position
	#四舍五入到最近帧（使用 roundi 返回 int）
	var frame: int = roundi(current_pos / step)
	#可选：限制在有效帧范围内
	var max_frame: int = int(floor(animation.length / step))
	return clampi(frame, 0, max_frame)			

## 获取动画的总长度
func get_animation_length(anim_name:String) -> float:
	var animation:Animation = animation_player.get_animation(anim_name)
	if animation:
	#if animation and animation.loop_mode == Animation.LoopMode.LOOP_NONE:
		return animation.length
	else:
		return 0
