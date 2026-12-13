extends Node

var paused : bool = false

func _ready():
	if BuildSettings.in_web_build:
		$"../Pause Menu/VBoxContainer".remove_child($"../Pause Menu/VBoxContainer/Quit Game")
	




func _process(delta):
	if %"Level Complete Layer".visible == false:
		if Input.is_action_just_pressed("Pause"):
			if paused:
				_unpause()
			else:
				_pause()

func _pause():
	%"BG Blur".visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	paused = true
	get_tree().paused = true
	$"..".visible = true
	$"../Pause Menu".visible = true
	$"../Options".visible = false
	
func _unpause():
	%"BG Blur".visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	paused = false
	get_tree().paused = false
	$"..".visible = false
	$"../Options".visible = false

func _on_options_pressed():
	if $"../Options".visible == true:
		$"../Options".visible = false
	else:
		$"../Options".visible = true
	#$"../Pause Menu".visible = false
	

func _on_options_returning_from_options():
	#$"../Pause Menu".visible = true
	$"../Options".visible = false

func _on_resume_pressed():
	_unpause()

func _on_main_menu_pressed():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Main Menu/MainMenu.tscn")

func _on_quit_game_pressed():
	get_tree().quit()
