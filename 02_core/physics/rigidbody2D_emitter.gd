extends Node2D
class_name Rigidbody2DEmitter

@export var min_base_force_x:float = -100.0
@export var max_base_force_x:float = 100.0
@export var min_base_force_y:float = -100.0
@export var max_base_force_y:float = 100.0

@export var max_damage_factor:float = 14.0
@export var corpse_group:Node2D
@export_range(0, 1.0, 0.01) var emission_chance = 1.0

@export var look_for_last_hit_received:Character
@export var override_count:bool
## 可复用的
@export var reusable:bool

@export var override_count_min:int = 1
@export var override_count_max:int = 1

var _corpses:Array[RigidBody2D] = []

func _ready() -> void:
	if corpse_group:
		for child in corpse_group.get_children():
			_corpses.append(child as RigidBody2D)
#
#public void Emit(Rigidbody2D bodyPrefab, Vector2 multiplier, int count = 1)
#{
	#System.Random random = new System.Random();
	#if (!(emissionChance < 1f) || !(random.NextDouble() >= (double)emissionChance))
	#{
		#if (overrideCount)
		#{
			#count = random.Next(overrideCountMin, overrideCountMax + 1);
		#}
		#for (int i = 0; i < count; i++)
		#{
			#Vector2 force = new Vector2(baseForceX.GetRandomValue(), baseForceY.GetRandomValue());
			#force.Scale(multiplier);
			#UnityEngine.Object.Instantiate(bodyPrefab, base.transform.position, Quaternion.identity).AddForce(force, ForceMode2D.Impulse);
		#}
	#}
#}
#
#public void Emit(Hit hit, Rigidbody2D bodyPrefab, int count = 1)
#{
	#Vector2 multiplier;
	#if ((bool)hit)
	#{
		#float num = 1.1f + Mathf.Min(hit.damage, maxDamageFactor) / 25f;
		#multiplier = new Vector2(num * (float)hit.XDirection, num);
	#}
	#else
	#{
		#float num = 1.1f + UnityEngine.Random.Range(1f, maxDamageFactor) / 25f;
		#multiplier = new Vector2(num * UnityEngine.Random.Range(-1f, 1f), num);
	#}
	#Emit(bodyPrefab, multiplier, count);
#}
#
#public void EditorPreview()
#{
	#if (Application.isPlaying)
	#{
		#EmitCorpse(null);
	#}
#}

func emit_corpse(hit:Hit) -> void:
	if not hit and look_for_last_hit_received:
		hit = look_for_last_hit_received.last_hit_received
	var num:float = 1.75
	if hit:
		num += minf(hit.damage, max_damage_factor) / 24.0
	var vector:Vector2 = Vector2(num, num)
	if hit:
		vector.x *= hit.x_direction
	var corpse_group_node:Node2D = self if reusable else corpse_group
	if reusable:
		for child in corpse_group_node.get_children():
			_corpses.append(child as RigidBody2D)
	#Transform transform = (reusable ? UnityEngine.Object.Instantiate(corpseGroup, base.transform.position, Quaternion.identity) : corpseGroup);
	#if (reusable)
	#{
		#Transform[] allDirectChildren = transform.transform.GetAllDirectChildren();
		#foreach (Transform transform2 in allDirectChildren)
		#{
			#_corpseRBs.Add(transform2.GetComponent<Rigidbody2D>());
		#}
	#}
	corpse_group_node.process_mode = Node.PROCESS_MODE_PAUSABLE
	var scene := get_tree().current_scene
	if scene == null:
		scene = get_tree().root
	corpse_group_node.call_deferred("reparent", scene)
	#corpse_group_node.reparent(get_tree().current_scene)
	corpse_group_node.show()
	for corpse in _corpses:
		var vector2:Vector2 = Vector2(randf_range(min_base_force_x, max_base_force_x), randf_range(min_base_force_y, max_base_force_y))
		vector2.x += vector.x
		vector2.x *= vector.x
		vector2.y *= vector.y
		if hit:
			if hit.faction == Enums.Faction.Hazards:
				vector2.x = randf_range(-max_base_force_x, max_base_force_x)
			else:
				var vector3:Vector2 = Vector2(hit.knockback.x * hit.x_direction, hit.knockback.y)
				vector2 += Vector2(randf_range(vector3.x / 25.0, vector3.x / 13.0), randf_range(vector3.y / 17.0, vector3.y / 13.0))
		
		corpse.apply_impulse(vector2)
		var torque:float = randf_range(-vector2.x, vector2.x)
		corpse.apply_torque_impulse(torque)
