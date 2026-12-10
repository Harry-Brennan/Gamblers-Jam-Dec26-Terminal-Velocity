extends Control

signal returning_from_options
signal speed_tracker_toggled
signal timer_toggled
signal mouse_sensitivity_changed
signal head_bobbing_changed
signal motion_blur_changed



func _on_return_button_pressed():

	#remove options menu from visibility
	$".".visible = false
	returning_from_options.emit()
	mouse_sensitivity_changed.emit()

func _ready():
	$"VBoxContainer/Master Volume Panel/MarginContainer/Master Volume Slider".value = AudioServer.get_bus_volume_linear(0)
	$"VBoxContainer/Music Volume Panel/MarginContainer/Music Volume Slider".value = AudioServer.get_bus_volume_linear(1)
	$"VBoxContainer/SFX Volume Panel/MarginContainer/SFX Volume Slider".value = AudioServer.get_bus_volume_linear(2)
	$"VBoxContainer/Look Sensitivity Panel/MarginContainer/Look Sensitivity Slider".value = PlayerSettings.look_sensitivity
	$"VBoxContainer/Speed Tracker Panel/MarginContainer/Speed Tracker Enabled Checkbox".button_pressed = PlayerSettings.speed_tracker_enabled
	$"VBoxContainer/Timer Panel/MarginContainer/Timer Enabled Checkbox".button_pressed = PlayerSettings.timer_enabled
	%"Master Current Volume".text = str(snappedf(AudioServer.get_bus_volume_linear(0), 0.01))
	%"Music Current Volume".text = str(snappedf(AudioServer.get_bus_volume_linear(1), 0.01))
	%"SFX Current Volume".text = str(snappedf(AudioServer.get_bus_volume_linear(2), 0.01))
	%"Look Sensitivity Current Value".text = str(snappedf(PlayerSettings.look_sensitivity, 0.01))
	$"VBoxContainer/Motion Blur Panel/MarginContainer/Motion Blur Enabled Checkbox".button_pressed = PlayerSettings.motion_blur_enabled
	$"VBoxContainer/Head Bobbing Panel/MarginContainer/Head Bobbing Enabled Checkbox".button_pressed = PlayerSettings.head_bobbing_enabled


func _hide_return_button():
	$"Return Button".visible = false

func _on_master_volume_slider_value_changed(value):
	AudioServer.set_bus_volume_linear(0, value)
	%"Master Current Volume".text = str(snappedf(value, 0.01))

func _on_music_volume_slider_value_changed(value):
	AudioServer.set_bus_volume_linear(1, value)
	%"Music Current Volume".text = str(snappedf(value, 0.01))

func _on_sfx_volume_slider_value_changed(value):
	AudioServer.set_bus_volume_linear(2, value)
	%"SFX Current Volume".text = str(snappedf(value, 0.01))

func _on_timer_enabled_checkbox_toggled(toggled_on):
	PlayerSettings.timer_enabled = toggled_on
	timer_toggled.emit()

func _on_speed_tracker_enabled_checkbox_toggled(toggled_on):
	PlayerSettings.speed_tracker_enabled = toggled_on
	speed_tracker_toggled.emit()

func _on_look_sensitivity_slider_value_changed(value):
	PlayerSettings.look_sensitivity = value
	%"Look Sensitivity Current Value".text = str(value)
	


func _on_motion_blur_enabled_checkbox_toggled(toggled_on):
	PlayerSettings.motion_blur_enabled = toggled_on
	motion_blur_changed.emit()

func _on_head_bobbing_enabled_checkbox_toggled(toggled_on):
	PlayerSettings.head_bobbing_enabled = toggled_on
	head_bobbing_changed.emit()
