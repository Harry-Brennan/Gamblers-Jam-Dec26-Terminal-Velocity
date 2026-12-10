extends CanvasLayer

var fade_to_black_tween : Tween
@onready var fade_black_rect : ColorRect = %"Black Fade"

var fade_to_black_duration = 0.0025
var fade_from_black_duration = 0.25

@onready var player = $".."

func _start_camera_fade(_to_black : bool):
	if fade_to_black_tween:
		if fade_to_black_tween.is_valid():
			if fade_to_black_tween.is_running():
				fade_to_black_tween.stop()
				_create_fade_to_black_tween(_to_black)
			else:
				_create_fade_to_black_tween(_to_black)
		else:
			_create_fade_to_black_tween(_to_black)
	else:
		print("CREATING TWEEN FOR FADING TO BLACK")
		_create_fade_to_black_tween(_to_black)

func _create_fade_to_black_tween(_to_black):
	fade_to_black_tween = get_tree().create_tween()
	#fade_to_black_tween.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	fade_to_black_tween.tween_property(fade_black_rect, "color", Color(0,0,0,1 if _to_black else 0), fade_to_black_duration if _to_black else fade_from_black_duration)
	if _to_black:
		await get_tree().create_timer(fade_to_black_duration * 2).timeout
		_fade_black_finished()

func _fade_black_finished():
	print("FADE BLACK FINISHED")
	player._respawn()

func _level_end_fade():
	fade_to_black_tween = get_tree().create_tween()
	#fade_to_black_tween.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	fade_to_black_tween.tween_property(fade_black_rect, "color", Color(0.0, 0.0, 0.0, 1.0), 1)
