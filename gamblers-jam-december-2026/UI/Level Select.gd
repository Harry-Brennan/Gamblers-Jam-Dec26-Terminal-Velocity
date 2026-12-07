extends Control

signal returning_from_level_select


func _on_return_button_pressed():

	#remove level select screen
	$".".visible = false
	returning_from_level_select.emit()


func _on_level_complete_screen_to_level_select():
	visible = true
