extends Control

var player : CharacterBody3D
signal to_level_select

func _ready():
	player = get_tree().get_first_node_in_group("Player")

func _setup_level_complete_screen():
	if LevelSettings._increment_current_level() == "Null":
		$VBoxContainer.remove_child(%Continue)
	$"Level Name".text = str(LevelSettings._format_level_name(LevelSettings.current_level_index - 1))
	$"Deaths Restarts".text = "Deaths / Restarts: " + str(player.number_of_restarts)
	$Time.text = "TIME: " + str(snappedf(player.optional_trackers.current_time, 0.01))
	Input.mouse_mode = Input.MOUSE_MODE_CONFINED


func _on_replay_pressed():
	visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	$"../.."._restart_level()


func _on_continue_pressed():
	pass # Replace with function body.


func _on_main_menu_pressed():
	get_tree().change_scene_to_file("res://Main Menu/MainMenu.tscn")


func _on_level_select_pressed():
	visible = false
	to_level_select.emit()


func _on_level_select_returning_from_level_select():
	visible = true
	
