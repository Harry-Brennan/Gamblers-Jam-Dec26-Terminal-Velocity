extends CanvasLayer
@onready var speed_tracker : Label = %"Speed Tracker"
@onready var timer : Label = %Timer

var starting_time : float = 0
var current_time : float = 0
var level_complete : bool = false
var waiting_for_movement : bool = true

@onready var player = $"../.."

func _ready():
	_setup_optional_trackers_display()

func _setup_optional_trackers_display():
	speed_tracker.visible = PlayerSettings.speed_tracker_enabled
	timer.visible = PlayerSettings.timer_enabled
		
func _reset_timer():
	current_time -= current_time
	timer.text = str(snappedf(current_time, 0.01))

func _level_complete():
	level_complete = true

func _process(delta):
	if !get_tree().paused and !level_complete and !waiting_for_movement:
		current_time = current_time + delta
		timer.text = str(snappedf(current_time, 0.01))
		speed_tracker.text = str(snapped(player.velocity.length(), 1))

func _update_waiting_for_movement(_waiting : bool):
	waiting_for_movement = _waiting
	timer.text = str(snappedf(current_time, 0.01))
	
