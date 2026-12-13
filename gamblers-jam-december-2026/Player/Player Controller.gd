extends CharacterBody3D

#STATE MACHINE
enum movement_states{
	Running,
	Sliding,
	Jumping,
	Falling,
	Respawning
	
}
var current_movement_state : movement_states

#TARGET VELOCITY
var target_velocity : Vector3 = Vector3.ZERO
var ground_target_speed : float = 10.0
var air_target_speed : float = 2

var max_target_velocity := Vector3(50,15,50)

#FRICTION
var air_friction : float = 0.02
var ground_friction : float = 1
var air_control : float = 1.2

var max_effective_time_in_air : float = 2.5
var in_air_timer : float

#PERFECT JUMPING
var time_on_floor
var time_sliding
var perfect_jump_time_on_floor : float = 0.1
var slide_perfect_jump_time :float = 0.2

#MOVE SPEED AND JUMPING
const move_speed : float = 10
const JUMP_VELOCITY = 5.5
var jumped : bool = true

#COYOTE TIME
var jump_coyote_time_active : bool = false
var jump_coyote_max_time : float = 0.075
var jump_coyote_timer: float

var off_platform_coyote_time_active : bool = false
var off_platform_coyote_max_time : float = 0.1
var off_platform_coyote_timer : float

var off_platform_coyote_time_activated_this_fall : bool = false

#MOVEMENT INPUT
var movement_lerp_speed = 4.0
var direction = Vector3.ZERO
var last_input_direction : Vector2

#SLIDING
var sliding : bool = false
var sliding_collision_height : float = .75
var collision_lerp_speed = 4
var sliding_required_velocity = 3
@onready var sliding_standup_ray = %"Sliding Standup Ray"
var slide_timer : float
var slide_max_time : float = 3
var sliding_speed : float = 15
var slide_complete_cooldown_max_time : float = 1
var slide_complete_cooldown_timer
var slide_cooldown_active : bool = false
var speed_when_started_slide : float


#COMPONENTS OF PLAYER
@onready var collision_shape : CollisionShape3D = $"Player Collision"

#LEVEL DATA TRACKING
var current_checkpoint : Node3D = null
var number_of_restarts : int = 0
@onready var optional_trackers : CanvasLayer = %"Optional Trackers Display"
var listening_for_movement_input : bool = true

#PREVIOUS FRAME INFORMATION
var previous_state : movement_states = movement_states.Running
var last_velocity : Vector3

#VELOCITY DEATH REQUIREMENTS
var vertical_velocity_death : float = 35

#HORIZONTAL DEATH
@onready var horizontal_impact_ray = %"Horizontal Impact Ray"
var velocity_horizontal_death : float = 35
var horizontal_impact_ray_y_clamp : float = 10

#WALL KICKS
var wall_kick_force : float = 10
var wall_kick_cooldown : bool = false
var can_wall_kick : bool = false
var wall_kick_cooldown_time : float = .55
var wall_kick_cooldown_timer : float
@onready var wall_kick_ray_right = %"Wall Kick Right"
@onready var wall_kick_ray_left = %"Wall Kick Left"
var wall_kick_side : bool # true is right false is left

#PULL
var current_aimed_pull_point : StaticBody3D
var pull_cooldown_active : bool
var pull_cooldown_timer : float
var pull_cooldown_time : float = 1
@onready var pull_detection_ray : ShapeCast3D = %"Pull Detection Ray"
var pull_force : float = 25
var can_pull : bool = false

#MOMENTUM
var speed_when_started_in_air : Vector3
var speed_when_started_ground : Vector3

#AUDIO
var footstep_audio_timer : float
var footstep_max_speed : float = 10
var footstep_min_speed : float = 2
var footstep_max_time : float = 1
var footstep_min_time : float = 0.6

#High speed whooshing
var high_speed_whooshing_max_volume : float = 0.6
var high_speed_whooshing_speed_activation : float = 12
var high_speed_whooshing_max_speed : float = 40
@onready var high_speed_whooshing_audio = $"High Speed Whooshing Audio"
var high_speed_lerp_speed : float = 1

#POPUP
@onready var popup_display = %"Popup Layer"

func _physics_process(delta):
	
	if current_movement_state == movement_states.Falling:
		in_air_timer = clampf(delta + in_air_timer, 0, max_effective_time_in_air)
	
	if velocity.length() >= high_speed_whooshing_speed_activation:
		high_speed_whooshing_audio.volume_linear = lerp(high_speed_whooshing_audio.volume_linear, clampf(velocity.length() / high_speed_whooshing_max_speed,0,high_speed_whooshing_max_volume), 0.04 * high_speed_lerp_speed)
	else:
		high_speed_whooshing_audio.volume_linear = lerp(high_speed_whooshing_audio.volume_linear, 0.0, 0.04 * high_speed_lerp_speed)
	
	_pull_point_detection()
	
	#print(str(horizontal_impact_ray.global_transform.origin) + " - " + str((transform.origin + velocity)))
	if velocity:
		if (horizontal_impact_ray.global_transform.origin) != transform.origin + velocity:
			if !(horizontal_impact_ray.global_transform.origin.is_equal_approx(transform.origin + velocity)):
				horizontal_impact_ray.look_at(transform.origin + Vector3(velocity.x,clampf(velocity.y, -horizontal_impact_ray_y_clamp,horizontal_impact_ray_y_clamp),velocity.z), Vector3.UP)
			#print(horizontal_impact_ray.rotation)
	
	if horizontal_impact_ray.is_colliding():
		_horizontal_impact_check()
	
	_wall_kick_detection()
	
	if is_on_floor() and (current_movement_state == movement_states.Falling or current_movement_state == movement_states.Jumping):
		_land_on_floor()
		_update_current_state(movement_states.Running)
		
	if !is_on_floor() and current_movement_state != movement_states.Jumping:
		_update_current_state(movement_states.Falling)
	
	if !is_on_floor() and current_movement_state != movement_states.Jumping and current_movement_state != movement_states.Respawning and !off_platform_coyote_time_active and !off_platform_coyote_time_activated_this_fall:
		off_platform_coyote_time_active = true
		off_platform_coyote_timer = off_platform_coyote_max_time
		off_platform_coyote_time_activated_this_fall = true
		
	if off_platform_coyote_time_active:
		off_platform_coyote_timer -= delta
		if off_platform_coyote_timer <= 0:
			off_platform_coyote_time_active = false
	
	if listening_for_movement_input:
		if Input.is_action_just_pressed("Move Backward") or Input.is_action_just_pressed("Move Forward") or Input.is_action_just_pressed("Move Right") or Input.is_action_just_pressed("Move Left"):
			listening_for_movement_input = false
			optional_trackers._update_waiting_for_movement(false)
	
	if current_movement_state == movement_states.Running:
		time_on_floor += delta
	
	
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
	if current_movement_state != movement_states.Respawning:
		if Input.is_action_just_pressed("Jump") and is_on_floor() and !sliding_standup_ray.is_colliding() and current_movement_state != movement_states.Jumping:
			_jump()
		elif Input.is_action_just_pressed("Jump") and jumped:
			jump_coyote_timer = jump_coyote_max_time
			jump_coyote_time_active = true
		elif Input.is_action_just_pressed("Jump") and off_platform_coyote_time_active:
			_jump()
		
		
		
		if jump_coyote_time_active:
			jump_coyote_timer -= delta
			#print(jump_coyote_timer)
			if jump_coyote_timer <= 0:
				jump_coyote_time_active = false
			
		if jump_coyote_time_active and is_on_floor():
			_jump()
			
		if Input.is_action_pressed("Slide") and -global_transform.basis.z.dot(velocity) > sliding_required_velocity and current_movement_state != movement_states.Sliding and !slide_cooldown_active and is_on_floor() and current_movement_state != movement_states.Jumping and !(velocity.y >= vertical_velocity_death):
			_sliding()
		elif Input.is_action_just_released("Slide"):
			_end_sliding(true)
		elif !is_on_floor() and current_movement_state == movement_states.Sliding:
			_end_sliding(false)
		elif current_movement_state == movement_states.Jumping:
			_end_sliding(false)

	collision_shape.shape.height = lerp(collision_shape.shape.height, sliding_collision_height if current_movement_state == movement_states.Sliding else 2.0, (collision_lerp_speed * 0.04) if current_movement_state == movement_states.Sliding else (collision_lerp_speed * 0.04) * 2)
	last_velocity = get_real_velocity()
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	if current_movement_state != movement_states.Respawning:
		var input_dir = Input.get_vector("Move Left", "Move Right", "Move Forward", "Move Backward")
		if input_dir:
			last_input_direction = input_dir
		if !input_dir and !is_on_floor():
			direction = lerp(direction,(transform.basis * Vector3(last_input_direction.x, 0, last_input_direction.y)).normalized(), 0.04 * movement_lerp_speed)
		else:
			last_input_direction = input_dir
			direction = lerp(direction,(transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized(), 0.04 * movement_lerp_speed)

		#VELOCITY SETTING
		if direction:
			if current_movement_state == movement_states.Sliding:
				target_velocity = -global_transform.basis.z * (speed_when_started_slide * 0.9) * ((slide_timer / slide_max_time) + 0.1)
			elif is_on_floor():
				target_velocity.x = direction.x * (move_speed)
				target_velocity.z = direction.z * (move_speed)
			else:
				target_velocity.x = (speed_when_started_in_air.x * 0.85) * (1 - in_air_timer / max_effective_time_in_air) + (direction.x * (move_speed / 1.5))
				target_velocity.z = (speed_when_started_in_air.z * 0.85) * (1 - in_air_timer / max_effective_time_in_air) + (direction.z * (move_speed / 1.5))
				#target_velocity.x = move_toward(target_velocity.x, direction.x * (move_speed * ((velocity.x / 2) + 1) * 2), 0.04 * air_control)
				#target_velocity.z = move_toward(target_velocity.z, direction.z * (move_speed * ((velocity.z / 2) + 1) * 2), 0.04 * air_control)
		elif is_on_floor():
			if current_movement_state == movement_states.Sliding:
				target_velocity = -global_transform.basis.z * (speed_when_started_slide * 0.9) * ((slide_timer / slide_max_time) + 0.1)
			else:
				#print("GROUND FRICION")
				target_velocity.x = move_toward(velocity.x, 0, 0.04 * ground_friction)
				target_velocity.z = move_toward(velocity.z, 0, 0.04 * ground_friction)
		else:
			#print("AIR FRICTION")
			target_velocity.x = move_toward(velocity.x, 0, 0.04 * air_friction)
			target_velocity.z = move_toward(velocity.z, 0, 0.04 * air_friction)
		
		#target_velocity.x = move_toward(target_velocity.x, 0, 0.04 * 5)
		#target_velocity.z = move_toward(target_velocity.z, 0, 0.04 * 5)
		target_velocity = clamp(target_velocity, -max_target_velocity, max_target_velocity)
		velocity.x = move_toward(velocity.x,target_velocity.x, 0.04 * ground_target_speed if is_on_floor() else air_target_speed)
		velocity.z = move_toward(velocity.z,target_velocity.z,0.04 * ground_target_speed if is_on_floor() else air_target_speed)
		move_and_slide()
	else:
		velocity.x = 0
		velocity.z = 0
		last_input_direction = Vector2.ZERO
		direction = Vector3.ZERO
		move_and_slide()
		
	if current_movement_state == movement_states.Sliding:
		time_sliding += delta
		slide_timer -= delta
		if slide_timer <= 0:
			_end_sliding(true)
			slide_cooldown_active = true
			slide_complete_cooldown_timer = slide_complete_cooldown_max_time
	
	if slide_cooldown_active:
		if current_movement_state == movement_states.Respawning:
			slide_cooldown_active = false
		else:
			slide_complete_cooldown_timer -= delta
			if slide_complete_cooldown_timer <= 0:
				slide_cooldown_active = false
	
	if wall_kick_cooldown:
		wall_kick_cooldown_timer -= delta
		print(wall_kick_cooldown_timer)
		if wall_kick_cooldown_timer <= 0:
			wall_kick_cooldown = false
			
	if Input.is_action_just_pressed("Jump") and can_wall_kick:
		_wall_kick()
		
	if Input.is_action_just_pressed("Pull Tether"):
		_pull_point()
	
	if pull_cooldown_active:
		pull_cooldown_time -= delta
		if pull_cooldown_time <= 0:
			pull_cooldown_active = false
			
	#FOOTSTEP AUDIO
	if current_movement_state == movement_states.Running:
		if footstep_audio_timer > 0:
			footstep_audio_timer -= delta
			if footstep_audio_timer <= 0:
				_footstep_audio()

func _update_current_state(_new_state : movement_states):
	if _new_state != current_movement_state:
		#print("Update current state: " + str(movement_states.find_key(_new_state)) + " from previous state: " + str(movement_states.find_key(current_movement_state)))
		previous_state = current_movement_state
		current_movement_state = _new_state
		
		match current_movement_state:
			movement_states.Running:
				speed_when_started_ground = velocity
				_footstep_audio()
			movement_states.Jumping:
				speed_when_started_in_air = velocity
			movement_states.Falling:
				speed_when_started_in_air = velocity
				in_air_timer = 0

func _jump():
	if !jumped or is_on_floor():
		_jump_audio()
		%Camera._jump_animation()
		jumped = true
		#print(time_on_floor)
		#print(time_sliding)
		if current_movement_state == movement_states.Sliding:
			_end_sliding(false)
			velocity += (Vector3.UP * JUMP_VELOCITY) + (direction if direction else -global_transform.basis.z * (JUMP_VELOCITY * 2) + (velocity * 0.7)) + ((-global_transform.basis.z * 4) if time_sliding <= slide_perfect_jump_time else Vector3(0,0,0))
		else:
			#velocity = velocity + (-global_transform.basis.z * 15)
			velocity += (Vector3.UP * JUMP_VELOCITY) + (direction if direction else -global_transform.basis.z * (JUMP_VELOCITY * 2) + (velocity * 0.2)) + ((-global_transform.basis.z * 4) if time_on_floor <= perfect_jump_time_on_floor else Vector3(0,0,0))
		_update_current_state(movement_states.Jumping)
		%"Jumping Timer".start()
		if jump_coyote_time_active:
			print("COYOTE TIME INPUT JUMP")
		elif off_platform_coyote_time_active:
			print("OFF PLATFORM COYOTE TIME JUMP")
		
		
		jump_coyote_time_active = false
		off_platform_coyote_time_active = false
		
	
		
		

func _land_on_floor():
	time_on_floor = 0
	#if !Input.is_action_pressed("Slide"):
	%Camera._land_animation()
	jumped = false
	off_platform_coyote_time_activated_this_fall = false
	#print(last_velocity.y)
	if abs(last_velocity.y) >= vertical_velocity_death:
		_death()
		print("land death")

func _horizontal_impact_check():
	#print(last_velocity.length())
	if last_velocity.length() >= velocity_horizontal_death:
		_death()
		print("horizontal death")

func _sliding():
	time_sliding = 0
	speed_when_started_slide = -global_transform.basis.z.dot(velocity) * 1.2
	%Camera._start_slide_tilt()
	slide_timer = slide_max_time
	_update_current_state(movement_states.Sliding)
	_slide_audio()
	
func _end_sliding(_from_ending_sliding : bool):
	_stop_slide_audio()
	%Camera._stop_slide_tilt()
	_update_current_state(movement_states.Running if _from_ending_sliding else movement_states.Jumping)
	if sliding_standup_ray.is_colliding():
		_death()
		print("sliding death")

func _death():
	if current_movement_state != movement_states.Respawning:
		$"Death Audio".play()
		_update_current_state(movement_states.Respawning)
		number_of_restarts += 1
		%"Camera Fade"._start_camera_fade(true)

func _respawn():
	if current_checkpoint:
		velocity = Vector3.ZERO
		global_position = current_checkpoint.global_position
		global_rotation = current_checkpoint.global_rotation
		%Camera.target_rotation = Vector2(current_checkpoint.global_rotation.y, current_checkpoint.global_rotation.x)
	else:#
		velocity = Vector3.ZERO
		listening_for_movement_input = true
		optional_trackers._update_waiting_for_movement(true)
		global_position = Vector3(0,1,0)
		global_rotation = Vector3(0,0,0)
		%Camera.target_rotation = Vector2(0,0)
		
	await get_tree().create_timer(0.5).timeout
	%"Camera Fade"._start_camera_fade(false)
	
	if !current_checkpoint:
		optional_trackers._reset_timer()
	
	await get_tree().create_timer(0.125).timeout
	_update_current_state(movement_states.Running)

func _reached_checkpoint(checkpoint : Node3D):
	current_checkpoint = checkpoint

func _reached_end_level():
	%"Optional Trackers Display"._level_complete()
	velocity = Vector3.ZERO
	$"Camera Fade"._level_end_fade()
	#print("reached_level_end")
	$"Level Complete Layer/LevelCompleteScreen"._setup_level_complete_screen()
	await get_tree().create_timer(1).timeout
	$"Level Complete Layer".visible = true

func _restart_level():
	current_checkpoint = null
	_death()
	await get_tree().create_timer(0.05).timeout
	number_of_restarts = 0


func _on_jumping_timer_timeout():
	if !is_on_floor():
		_update_current_state(movement_states.Falling)
	
func _wall_kick_detection():
	can_wall_kick = !is_on_floor() and !wall_kick_cooldown and (wall_kick_ray_left.is_colliding() or wall_kick_ray_right.is_colliding())
	if can_wall_kick:
		if wall_kick_ray_left.is_colliding() and !wall_kick_ray_right.is_colliding():
			wall_kick_side = true
			%Camera._start_kick_wall_tilt(wall_kick_side)
		elif wall_kick_ray_right.is_colliding() and !wall_kick_ray_left.is_colliding():
			wall_kick_side = false
			%Camera._start_kick_wall_tilt(wall_kick_side)
		elif wall_kick_ray_left.is_colliding() and wall_kick_ray_right.is_colliding():
			wall_kick_side = true if abs(wall_kick_ray_left.get_collision_point() - global_position) < abs(wall_kick_ray_right.get_collision_point() - global_position) else false
			%Camera._start_kick_wall_tilt(wall_kick_side)
	#print(can_wall_kick)
	else:
		%Camera._stop_kick_wall_tilt()

func _wall_kick():
	
	print("WALL KICK")
	%Camera._jump_animation()
	wall_kick_cooldown_timer = wall_kick_cooldown_time
	wall_kick_cooldown = true
	var away_from_wall_direction = (global_position - (wall_kick_ray_left.get_collision_point() if wall_kick_side else wall_kick_ray_right.get_collision_point())).normalized()
	print(away_from_wall_direction)
	velocity = ((-global_transform.basis.z * (wall_kick_force * 1.1)) + Vector3((away_from_wall_direction.x) * (wall_kick_force * 1.2),0,(away_from_wall_direction.z) * (wall_kick_force * 1.2)) + Vector3.UP * (wall_kick_force / 1.4))
	target_velocity = velocity
	speed_when_started_in_air = velocity
	$"Wall Kick Audio".pitch_scale = randf_range(0.95,1.05)
	$"Wall Kick Audio".position.x = -3 if wall_kick_side else 3
	$"Wall Kick Audio".play()
	%Camera._stop_kick_wall_tilt()
	move_and_slide()

func _pull_point_detection():
	if pull_detection_ray.is_colliding() and !pull_cooldown_active:
		#print(pull_detection_ray.get_collider(0))
		if pull_detection_ray.get_collider(0).is_class("StaticBody3D"):
			if current_aimed_pull_point:
				current_aimed_pull_point._toggle_particles(false)
			can_pull = true
			current_aimed_pull_point = pull_detection_ray.get_collider(0)
			current_aimed_pull_point._toggle_particles(true)
		else:
			if current_aimed_pull_point:
				current_aimed_pull_point._toggle_particles(false)
			can_pull = false
			current_aimed_pull_point = null
	else:
		if current_aimed_pull_point:
			current_aimed_pull_point._toggle_particles(false)
		can_pull = false
		current_aimed_pull_point = null

func _pull_point():
	print("ATTEMPTED PULLING")
	if can_pull:
		%Camera._pull_animation()
		$"Hitstop Manager"._add_hitstop(0.2)
		pull_cooldown_timer = pull_cooldown_time
		pull_cooldown_active = true
		var pull_direction = (current_aimed_pull_point.global_position - global_position).normalized()
		velocity += pull_direction * (pull_force * 1.2)
		target_velocity = velocity
		_pull_audio()
		if current_movement_state == movement_states.Jumping or movement_states.Falling:
			speed_when_started_in_air = velocity
		
func _footstep_audio():
	if velocity.length() >= footstep_min_speed:
		var footstep_velocity_normalized = clampf(velocity.length() / footstep_max_speed,0,1)
		footstep_audio_timer = lerp(footstep_velocity_normalized, footstep_min_time, footstep_max_time)
		footstep_audio_timer = (footstep_audio_timer / 2) + footstep_audio_timer * (randf_range(-0.02,0.02))
		var random_footstep_audio_index = randi() % 3
		match random_footstep_audio_index:
			0:
				$"Footstep Audio 1".pitch_scale = randf_range(0.95,1.05)
				$"Footstep Audio 1".play()
			1:
				$"Footstep Audio 2".pitch_scale = randf_range(0.95,1.05)
				$"Footstep Audio 2".play()
			2:
				$"Footstep Audio 3".pitch_scale = randf_range(0.95,1.05)
				$"Footstep Audio 3".play()
	else:
		footstep_audio_timer = footstep_min_time

func _slide_audio():
	var slide_audio_index = randi() % 3
	match slide_audio_index:
		0:
			$"Slide Audio 1".play()
		1:
			$"Slide Audio 2".play()
		2:
			$"Slide Audio 3".play()

func _stop_slide_audio():
	$"Slide Audio 1".stop()
	$"Slide Audio 2".stop()
	$"Slide Audio 3".stop()

func _pull_audio():
	$"Pull Audio".global_position = (current_aimed_pull_point.global_position - global_position).normalized() * 0.75
	$"Pull Audio".play()
	
func _jump_audio():
	var jump_audio_index = randi() % 3
	match jump_audio_index:
		0:
			$"Jump 1".play()
		1:
			$"Jump 2".play()
		2:
			$"Jump 3".play()
