extends Character
class_name Enemy

@export var max_hp: = 100
@export var idle_time:float = 2.0

@onready var hurt_box: HurtBox = $HurtBoxComponent
@onready var health_component: HealthComponent = $HealthComponent
@onready var wall_ray_cast: RayCast2D = %WallRayCast
@onready var ground_ray_cast: RayCast2D = %GroundRayCast

var wall_detected: = false
var ground_detected: = false

var speed_scale:float = 1

func _ready() -> void:
	super()
	health_component.init_health(max_hp)

	hurt_box.take_damaged.connect(health_component.take_damaged)
	# 这里受伤是不是应该先通知health，根据health的情况再调用本类的take_damage????
	# hurt_box.take_damaged.connect(on_take_damaged) 先注释掉
	health_component.unit_damaged.connect(_on_take_damaged)
	health_component.unit_die.connect(_on_die)
	
	direction = 1 if randi() % 10 > 5 else -1

func _physics_process(delta: float) -> void:
	raycast_collision_detection()
	super(delta)

# 受伤 
func _on_take_damaged(_hit_box:HitBox) -> void:
	state_machine.change_state(&"HurtState")
	
	
# 死亡  生命组件中的信号连接函数
func _on_die() -> void:
	state_machine.change_state(&"DieState")
	
#射线检测是否遇到墙面
func raycast_collision_detection() -> void:
	wall_detected = wall_ray_cast.is_colliding()
	ground_detected = ground_ray_cast.is_colliding()
	
func _update_facing_direction() ->void:
	if signf(velocity.x) != 0:
		if(velocity.x > 0 && facing_direction < 0) || (velocity.x < 0 && facing_direction > 0):
			_sprite.scale.x *= -1
			facing_direction *= -1
			wall_ray_cast.target_position.x *= -1
			ground_ray_cast.position.x *= -1
			#hit_box.scale.x *= -1
			
func _update_animation_parameters() -> void: 
	_animation_tree["parameters/Walk/TimeScale/scale"] = speed_scale
