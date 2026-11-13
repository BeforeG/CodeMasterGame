extends ActionTaskData
class_name AddForceData

@export var force_x:float = 0
@export var force_y:float = 0
@export var once:bool

@export_group("ForceType")
@export var type:AddForce.ForceType
@export_subgroup("type=Manual")
@export var relative_to_faced_direction:bool 
@export var only_if_aerial:bool 
@export var only_if_grounded:bool 
@export_subgroup("type=AtDirection")
@export var target_vector:Vector2
@export var x_only:bool 
@export var offset:Vector2
@export var force:float = 10.0

@export_group("Random")
@export var random:bool = false
@export_subgroup("random=true")
@export var random_spread_x:float = 10.0
@export var random_spread_y:float = 10.0
