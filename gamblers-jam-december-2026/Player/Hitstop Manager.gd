extends Node

var hitstop_active : bool
var current_hitstop_duration : float

func _add_hitstop(_duration : float):
	hitstop_active = true
	current_hitstop_duration += _duration
	get_tree().paused = true
	
func _process(delta):
	if hitstop_active:
		current_hitstop_duration -= delta
		if current_hitstop_duration <= 0:
			_disable_hitstop()
			
func _disable_hitstop():
	hitstop_active = false
	get_tree().paused = false
	$"../Pull Audio 2".play()
