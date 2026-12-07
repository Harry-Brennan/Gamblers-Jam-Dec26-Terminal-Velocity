extends Control


func _setup_main_menu_UI():
	# need to update this depending on if we have done a level previously or not
	$"VBoxContainer/Play Continue Button".text = "START" if true else "CONTINUE"
	# need to update this depending on if we are in a web build or not
	if false:
		$VBoxContainer.remove_child($"VBoxContainer/Quit Button")



func _on_quit_button_pressed():
	get_tree().quit()


func _on_level_select_button_pressed():
	$"../LevelSelect".visible = true
	$".".visible = false


func _on_options_button_pressed():
	$"../Options".visible = true
	$".".visible = false


func _on_level_select_returning_from_level_select():
	$".".visible = true


func _on_options_returning_from_options():
	$".".visible = true
