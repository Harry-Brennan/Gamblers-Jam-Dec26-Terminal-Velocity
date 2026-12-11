extends Area3D

@export var duration : float
@export var text : String
var activated : bool

func _on_body_entered(body):
	if !activated:
		body.popup_display._add_popup(duration,text)
		print(str(duration) + str(text))
		activated = true
