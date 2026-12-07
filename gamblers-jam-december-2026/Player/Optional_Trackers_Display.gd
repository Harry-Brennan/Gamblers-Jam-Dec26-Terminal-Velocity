extends CanvasLayer
@onready var speed_tracker : Label = %"Speed Tracker"
@onready var timer : Label = %Timer

var starting_time : float = 0
var current_time : float = 0

func _ready():
	_setup_optional_trackers_display()

func _setup_optional_trackers_display():
	speed_tracker.visible = PlayerSettings.speed_tracker_enabled
	timer.visible = PlayerSettings.timer_enabled
	
	if timer.visible or speed_tracker.visible:
		process_mode = Node.PROCESS_MODE_ALWAYS
	else:
		process_mode = Node.PROCESS_MODE_DISABLED
		
		
func _reset_timer():
	current_time -= current_time

func _process(delta):
	if !get_tree().paused:
		current_time = current_time + delta
		timer.text = str(snappedf(current_time, 0.01))
		speed_tracker.text = str(snapped($"..".velocity.length(), 1))
