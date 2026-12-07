extends Button



func _on_pressed():
	$"Button Press Audio".play()


func _on_mouse_entered():
	$"Button Hover Audio".play()


func _on_mouse_exited():
	pass # Replace with function body.
