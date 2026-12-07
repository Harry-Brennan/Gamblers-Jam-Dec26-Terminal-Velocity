extends Node

var levels_completed : Array[int] = [
	
	
]
var level_times : Array[int]
var level_restarts : Array[int]

var level_names : Array[String] = [
	"res://Levels/Testing Level.tscn"
	
]
var current_level_index : int = 0

func _increment_current_level() -> String:
	if (levels_completed.size() - 1) == level_names.find(str(get_tree().current_scene)):
		current_level_index += 1
		if level_names.size() != current_level_index:
			return level_names[current_level_index]
		else:
			return "Null"
	else:
		return level_names[levels_completed.size() - 1]
