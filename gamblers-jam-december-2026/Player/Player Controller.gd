extends CharacterBody3D


const move_speed = 10
const JUMP_VELOCITY = 4.5

var movement_lerp_speed = 3.0
var direction = Vector3.ZERO


func _physics_process(delta):
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("Jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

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
	
