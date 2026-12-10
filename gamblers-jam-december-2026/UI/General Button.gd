extends Button



func _on_pressed():

	$"Button Press Audio".play()
	$"General Button Animation Player".play("Press")


func _on_mouse_entered():

	$"Button Hover Audio".play()
	$"General Button Animation Player".play("Toggle")


func _on_mouse_exited():
	$"General Button Animation Player".play_backwards("Toggle")
