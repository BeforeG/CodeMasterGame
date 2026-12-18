extends Node

## 震屏
var screenshake_intensity:int = 2

func on_begin_load_new_scene() -> void:
	save_to_disk()
	
#public static void OnBeginLoadNewScene()
#{
#	if (_gameResolutionHeight != Screen.height || _gameResolutionWidth != Screen.width)
#	{
#		_gameResolutionHeight = Screen.height;
#		_gameResolutionWidth = Screen.width;
#		SaveToDisk();
#	}

func save_to_disk() -> void:
	pass


#} 
