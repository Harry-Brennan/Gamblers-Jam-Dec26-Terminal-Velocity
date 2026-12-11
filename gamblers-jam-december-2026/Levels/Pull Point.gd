extends StaticBody3D

func _toggle_particles(_active : bool):
	$CPUParticles3D.emitting = _active
