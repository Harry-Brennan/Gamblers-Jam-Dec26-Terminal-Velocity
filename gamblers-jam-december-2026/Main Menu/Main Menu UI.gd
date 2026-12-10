extends Control


func _ready():
	_setup_main_menu_UI()
	Input.mouse_mode = Input.MOUSE_MODE_CONFINED


func _setup_main_menu_UI():
	$"VBoxContainer/Play Continue Button".text = "START" if LevelSettings.levels_completed.size() < 1 else "CONTINUE"
	# need to update this depending on if we are in a web build or not
	if BuildSettings.in_web_build:
		$VBoxContainer.remove_child($"VBoxContainer/Quit Button")



func _on_quit_button_pressed():
	get_tree().quit()


func _on_level_select_button_pressed():
	$"../LevelSelect".visible = true
	$".".visible = false


func _on_options_button_pressed():
	if $"../Options".visible == true:
		$"../Options".visible = false
	else:
		$"../Options".visible = true


func _on_level_select_returning_from_level_select():
	$".".visible = true


func _on_options_returning_from_options():
	$".".visible = true


func _on_play_continue_button_pressed():
	get_tree().change_scene_to_file("res://Levels/Testing Level.tscn")
