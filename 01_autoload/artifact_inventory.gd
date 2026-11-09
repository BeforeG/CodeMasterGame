extends Node

var _artifacts:Dictionary[String, Artifact] = {}

func is_active(artifact_id:String) -> bool:
	return _artifacts.has(artifact_id)
	
func get_artifact_by_id(artifact_id:String) -> Artifact:
	return _artifacts.get(artifact_id)
