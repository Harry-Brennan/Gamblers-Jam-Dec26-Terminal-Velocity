extends CanvasLayer

var active : bool

func _add_popup(_duration : float, _text : String):
	active = true
	$Control/Label.text = _text
	$"Popup Animation".play("Toggle")
	await get_tree().create_timer(_duration).timeout
	_remove_prompt()
	
func _remove_prompt():
	if active:
		$"Popup Animation".play_backwards("Toggle")
