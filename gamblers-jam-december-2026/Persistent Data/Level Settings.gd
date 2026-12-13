extends Node

var levels_completed : Array[int] = [
	0
	
]
var level_times : Array[int]
var level_restarts : Array[int]

var level_names : Array[String] = [
	"res://Levels/Actual Levels/outside01.tscn",
	"res://Levels/Actual Levels/office01.tscn",
	"res://Levels/Actual Levels/inandthrough01.tscn",
	"res://Levels/Actual Levels/boundaries01.tscn",
	"res://Levels/Actual Levels/alleys01.tscn",
	"res://Levels/Actual Levels/pulling01.tscn",
	"res://Levels/Actual Levels/highabove01.tscn",
	"res://Levels/Actual Levels/abovetheclouds01.tscn"
]
var current_level_index : int = 0
signal levels_completed_updated

func _increment_current_level() -> String:
	if (levels_completed.size() - 1) == current_level_index:
		print("INCREMENTING LEVELS COMPLETED")
		levels_completed.append(current_level_index)
		levels_completed_updated.emit()
		current_level_index += 1
		
		if level_names.size() != current_level_index:
			return level_names[current_level_index]
		else:
			return "Null"
	else:
		return level_names[levels_completed.size() - 1]

func _format_level_name(_level_index : int) -> String:
	if _level_index <= (level_names.size() - 1):
		var unformatted_name = level_names[_level_index]
		var formatted_name = unformatted_name.substr(27, unformatted_name.length() - 5)
		formatted_name = formatted_name.substr(0, formatted_name.length() - 5)
		return formatted_name
	else:
		return "Null"
