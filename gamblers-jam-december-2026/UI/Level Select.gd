extends Control

signal returning_from_level_select


func _on_return_button_pressed():

	#remove level select screen
	$".".visible = false
	returning_from_level_select.emit()
