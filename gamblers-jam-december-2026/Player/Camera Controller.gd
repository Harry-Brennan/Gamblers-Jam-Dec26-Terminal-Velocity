extends Camera3D

@onready var player = $"../../../.."
@onready var neck = %Neck
@onready var eyes = %Eyes
@onready var camera_animation_player = %"Camera Animations"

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

#HEADING BOBBING
var head_bobbing_enabled : bool
const head_bobbing_speed = 14 # how fast we move side to side and up and down
const head_bobbing_intensity = 0.2 # how much we move side to side and up and down
#intensity is in meters
var head_bobbing_vector = Vector2.ZERO
var head_bobbing_index = 0.0 # how far along the sin function we are
var head_bobbing_lerp_speed = 10

#FOV
var target_fov : float
var max_fov_velocity : float = 20
var min_fov_velocity : float = 4
var base_fov : float
var fov_lerp_speed : float = 1
var max_fov : float = 85

#TERMINAL VELOCITY SHAKING
var is_shaking : bool
var terminal_velocity_y_shake_requirement : float = -25.0
var shaking_current_start_position

#SPEED LINES
var speed_lines_minimum_velocity : float = 6
var speed_lines_maximum_velocity : float = 25
var speed_lines_max_density : float = 1

#KICK WALL TILTING
var kick_wall_tilt_active : bool
var kick_wall_tilt_direction : bool
var kick_wall_tilt_max : float = 0.2
var kick_wall_tilt_speed : float = 1.25


func _ready():
	base_fov = fov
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
	head_bobbing_enabled = PlayerSettings.head_bobbing_enabled
	
	
func _process(delta):
	#print(rotation.z)
	_camera_tilt(0.04)
	_rotate_camera_delayed()
	_lerp_slide_tilt(0.04)
	if head_bobbing_enabled:
		_head_bobbing(delta)
	
	_lerp_camera_fov()
	
	_speed_lines_calculations()
	
	if player.velocity.y <= terminal_velocity_y_shake_requirement:
		if !is_shaking:
			_start_terminal_velocity_shaking()
	else:
		if is_shaking:
			_stop_terminal_velocity_shake()
			
	if kick_wall_tilt_active:
		_lerp_kick_wall_tilt()
	else:
		if player.current_movement_state != player.movement_states.Sliding:
			rotation.z = lerp(rotation.z, 0.0, slide_tilt_lerp_speed * delta)
	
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

func _head_bobbing(delta):
	if player.current_movement_state == player.movement_states.Running:
		head_bobbing_index += head_bobbing_speed*delta
		
		if player.last_input_direction != Vector2.ZERO:
			head_bobbing_vector.y = sin(head_bobbing_index)
			head_bobbing_vector.x = sin(head_bobbing_index / 2) + 0.5
			
			eyes.position.y = lerp(eyes.position.y, head_bobbing_vector.y * (head_bobbing_intensity / 2) + 0.5, delta * head_bobbing_lerp_speed)
			eyes.position.x = lerp(eyes.position.x, head_bobbing_vector.x * (head_bobbing_intensity / 2), delta * head_bobbing_lerp_speed)
	else:
		eyes.position.y = lerp(eyes.position.y, 0.5, delta * head_bobbing_lerp_speed)
		eyes.position.x = lerp(eyes.position.x, 0.0, delta * head_bobbing_lerp_speed)

func _land_animation():
	var random_land_animation_index = randi_range(0,2)
	match random_land_animation_index:
		0:
			camera_animation_player.play("Land")
		1:
			camera_animation_player.play("Land_2")
		2:
			camera_animation_player.play("Land_3")

func _jump_animation():
	var random_jump_animation_index = randi_range(0,2)
	match random_jump_animation_index:
		0:
			camera_animation_player.play("Jump")
		1:
			camera_animation_player.play("Jump_2")
		2:
			camera_animation_player.play("Jump_3")

func _on_options_head_bobbing_changed():
	head_bobbing_enabled = PlayerSettings.head_bobbing_enabled

func _lerp_camera_fov():
	#print((player.velocity.length() / max_fov_velocity) * (max_fov - base_fov) + base_fov)
	if player.velocity.length() > min_fov_velocity:
		target_fov = clampf((player.velocity.length() / max_fov_velocity) * (max_fov - base_fov) + base_fov, base_fov, max_fov)
	else:
		target_fov = base_fov
	#print(target_fov)
	fov = lerp(fov, target_fov, 0.04 * fov_lerp_speed)
	
func _pull_animation():
	%"Camera Animations".play("Pull Animation")

func _start_terminal_velocity_shaking():
	is_shaking = true
	shaking_current_start_position = position
	while is_shaking:
		_terminal_velocity_shake(abs(player.velocity.y) / terminal_velocity_y_shake_requirement)
		await get_tree().process_frame

func _terminal_velocity_shake(intensity : float = 0.02):
	
	var offset := Vector3(randf_range(-intensity, intensity), randf_range(-intensity, intensity), 0.0)
	position = shaking_current_start_position + offset
	print("TERMINAL VELOCITY SHAKING")

func _stop_terminal_velocity_shake():
	is_shaking = false

func _speed_lines_calculations():
	%"Speed Lines".material.set_shader_parameter("line_density", lerp(%"Speed Lines".material.get_shader_parameter("line_density"),clampf((0 if player.velocity.length() <= speed_lines_minimum_velocity else player.velocity.length() / speed_lines_maximum_velocity) * speed_lines_max_density, 0, 1), 0.04 * 3))
	#print(%"Speed Lines".material.get_shader_parameter("line_density"))

func _start_kick_wall_tilt(_direction : bool): # direction when true is right, left when false
	kick_wall_tilt_active = true
	kick_wall_tilt_direction = _direction

func _stop_kick_wall_tilt():
	kick_wall_tilt_active = false
	
func _lerp_kick_wall_tilt():
	rotation.z = lerp(rotation.z, -kick_wall_tilt_max if kick_wall_tilt_direction else kick_wall_tilt_max, kick_wall_tilt_speed * 0.04)
