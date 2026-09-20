extends Character
class_name Skeleton

@export var max_hp:int = 100

@onready var hurt_box: HurtBox = $HurtBoxComponent
@onready var health_component: HealthComponent = $HealthComponent

func _ready() -> void:
	super()
	health_component.init_health(max_hp)

	hurt_box.take_damaged.connect(health_component.take_damaged)
	# 这里受伤是不是应该先通知health，根据health的情况再调用本类的take_damage????
	# hurt_box.take_damaged.connect(on_take_damaged) 先注释掉
	health_component.unit_damaged.connect(on_take_damaged)
	health_component.unit_die.connect(_on_die)


func _physics_process(delta: float) -> void:
	super(delta)

# 受伤 
func on_take_damaged(_hit_box:HitBox) -> void:
	state_machine.change_state(&"HurtState")
	
	
# 死亡  生命组件中的信号连接函数
func _on_die() -> void:
	state_machine.change_state(&"DieState")
