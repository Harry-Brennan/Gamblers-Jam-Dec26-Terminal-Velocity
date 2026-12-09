extends Camera3D

@onready var player = $"../.."
@onready var neck = %Neck

#MOVEMENT TILTING
var max_horizontal_camera_tilt = 0.05
var max_vertical_camera_tilt = 0.03
var camera_tilt_lerp_speed = 1

#SENSITIVITY
var mouse_sensitivity = 0.2

#CLAMPING
var look_down_max_angle : float = 80
var look_up_max_angle : float = 75

#LERPING ROTATION / CAMERA LAG
var target_rotation : Vector2
var rotation_speed : float = 0.0025
var ease_curve: float = 0.1

#SLIDING TILTING
var slide_tilt_active : bool = false
var slide_tilt_max_amount : float = -0.075
var slide_tilt_lerp_speed : float = 0.5
var slide_tilt_direction : bool = true

func _ready():
	mouse_sensitivity = PlayerSettings.look_sensitivity
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event):
	if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED and player.current_movement_state != player.movement_states.Respawning:
		if event is InputEventMouseMotion:
			target_rotation -= event.relative * rotation_speed
			target_rotation.y = clampf(target_rotation.y, deg_to_rad(-look_down_max_angle),deg_to_rad(look_up_max_angle))
			#rotation.y = lerp(rotation.y, deg_to_rad(-event.relative.x * mouse_sensitivity), 0.04 * 5)
			#player.rotate_y(deg_to_rad(-event.relative.x * mouse_sensitivity))
			#neck.rotation.x = lerp(neck.rotation.x, deg_to_rad(-event.relative.y * mouse_sensitivity), 0.04 * 5)
			#neck.rotate_x(deg_to_rad(-event.relative.y * mouse_sensitivity))
			#neck.rotation.x = clamp(neck.rotation.x, deg_to_rad(-look_down_max_angle),deg_to_rad(look_up_max_angle))
	
func _process(delta):
	print(rotation.z)
	_camera_tilt(0.04)
	_rotate_camera_delayed()
	_lerp_slide_tilt(0.04)
	
func _camera_tilt(delta):
	#print(velocity.x / move_speed)
	var rotated_velocity = player.velocity * player.transform.basis
	#print(str(rotated_velocity) + " " + str(velocity))
	if !slide_tilt_active:
		rotation.z = lerp(rotation.z, (-rotated_velocity.x / player.move_speed) * max_horizontal_camera_tilt, delta * camera_tilt_lerp_speed)
	
	
	rotation.x = lerp(rotation.x, (rotated_velocity.z / player.move_speed) * max_vertical_camera_tilt, delta * camera_tilt_lerp_speed)
	
func _rotate_camera_delayed():
	player.rotation.y = lerp_angle(player.rotation.y, target_rotation.x, ease(0.04, ease_curve))
	neck.rotation.x = lerp_angle(neck.rotation.x, target_rotation.y, ease(0.04, ease_curve))
	
func _on_options_mouse_sensitivity_changed():
	mouse_sensitivity = PlayerSettings.look_sensitivity

func _start_slide_tilt():
	slide_tilt_direction = true
	slide_tilt_active = true
	
func _stop_slide_tilt():
	slide_tilt_direction = false
	
func _lerp_slide_tilt(delta):
	if slide_tilt_active:
		rotation.z = lerp(rotation.z, slide_tilt_max_amount if slide_tilt_direction else 0.0, slide_tilt_lerp_speed * delta)
		if rotation.z == 0 and !slide_tilt_direction:
			slide_tilt_active = false
