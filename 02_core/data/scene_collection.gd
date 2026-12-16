class_name SceneCollection
extends Resource

@export var scenes:Array[SceneData] = []
@export_storage var transitions:Array[SceneTransitionData] = []

var scene_datas:Array[SceneData]:
	get:
		return scenes

var scene_transitions:Array[SceneTransitionData]:
	get:
		return transitions

func find_matching_target_scene_and_entrance(entrance:String) -> Array:
	var tree := Engine.get_main_loop() as SceneTree
	var current_scene := tree.current_scene if tree else null
	var text:String = String(current_scene.name) if current_scene else ""

	for transition in transitions:
		if transition.scene_a.nocasecmp_to(text) == 0:
			if transition.entrance_a == entrance:
				return [transition.scene_b, transition.entrance_b]
		elif transition.scene_b.nocasecmp_to(text) == 0 and transition.entrance_b == entrance:
			return [transition.scene_a, transition.entrance_a]

	push_error("Couldn't find scene connection from \"%s\" entrance \"%s\". Something went really wrong." % [text, entrance])
	return []
