extends CharacterBody3D


const move_speed = 10
const JUMP_VELOCITY = 4.5

var movement_lerp_speed = 3.0
var direction = Vector3.ZERO

var sliding : bool = false
var sliding_collision_height : float = 1
var collision_lerp_speed = 2
var sliding_required_velocity = 5
@onready var sliding_standup_ray = %"Sliding Standup Ray"


@onready var collision_shape : CollisionShape3D = $"Player Collision"

var current_checkpoint : Node3D = null

var number_of_restarts : int = 0
@onready var optional_trackers : CanvasLayer = $"Optional Trackers Display"

var listening_for_movement_input : bool = true

func _physics_process(delta):
	
	if listening_for_movement_input:
		if Input.is_action_just_pressed("Move Backward") or Input.is_action_just_pressed("Move Forward") or Input.is_action_just_pressed("Move Right") or Input.is_action_just_pressed("Move Left"):
			listening_for_movement_input = false
			$"Optional Trackers Display"._update_waiting_for_movement(false)
	
	
	if Input.is_action_just_pressed("Restart from Checkpoint"):
		_death()
	if Input.is_action_just_pressed("Restart Level"):
		current_checkpoint = null
		_death()
	
	#print(-global_transform.basis.z.dot(velocity))
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * 0.02

	# Handle jump.
	if Input.is_action_just_pressed("Jump") and is_on_floor() and !sliding_standup_ray.is_colliding():
		velocity.y = JUMP_VELOCITY
	
	if Input.is_action_pressed("Slide") and -global_transform.basis.z.dot(velocity) > sliding_required_velocity:
		_sliding()
	else:
		sliding = false
		if sliding_standup_ray.is_colliding():
			_death()

	collision_shape.shape.height = lerp(collision_shape.shape.height, sliding_collision_height if sliding else 2.0, (collision_lerp_speed * 0.04) if sliding else (collision_lerp_speed * 0.04) * 2)

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir = Input.get_vector("Move Left", "Move Right", "Move Forward", "Move Backward")
	direction = lerp(direction,(transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized(), 0.04 * movement_lerp_speed)
	
	if direction:
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed
	elif is_on_floor():
		velocity.x = move_toward(velocity.x, 0, 1)
		velocity.z = move_toward(velocity.z, 0, 1)

	move_and_slide()
	
func _sliding():
	sliding = true

func _death():
	number_of_restarts += 1
	$"Camera Fade"._start_camera_fade(true)

func _respawn():
	
	if current_checkpoint:
		global_position = current_checkpoint.global_position
		global_rotation = current_checkpoint.global_rotation
		%Camera.target_rotation = Vector2(current_checkpoint.global_rotation.x, current_checkpoint.global_rotation.y)
		velocity = Vector3.ZERO
	else:
		listening_for_movement_input = true
		$"Optional Trackers Display"._update_waiting_for_movement(true)
		global_position = Vector3(0,1,0)
		global_rotation = Vector3(0,0,0)
		%Camera.target_rotation = Vector2(0,0)
		velocity = Vector3.ZERO
		
	await get_tree().create_timer(.5).timeout
	$"Camera Fade"._start_camera_fade(false)
	
	if !current_checkpoint:
		$"Optional Trackers Display"._reset_timer()

func _reached_checkpoint(checkpoint : Node3D):
	current_checkpoint = checkpoint

func _reached_end_level():
	$"Optional Trackers Display"._level_complete()
	velocity = Vector3.ZERO
	$"Camera Fade"._level_end_fade()
	print("reached_level_end")
	$"Level Complete Layer/LevelCompleteScreen"._setup_level_complete_screen()
	await get_tree().create_timer(1).timeout
	$"Level Complete Layer".visible = true

func _restart_level():
	current_checkpoint = null
	_death()
	await get_tree().create_timer(0.05).timeout
	number_of_restarts = 0
