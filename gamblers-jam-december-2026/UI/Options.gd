extends Control

signal returning_from_options


func _on_return_button_pressed():

	#remove options menu from visibility
	$".".visible = false
	returning_from_options.emit()


func _ready():
	$"VBoxContainer/Master Volume Panel/MarginContainer/Master Volume Slider".value = AudioServer.get_bus_volume_linear(0)
	$"VBoxContainer/Music Volume Panel/MarginContainer/Music Volume Slider".value = AudioServer.get_bus_volume_linear(1)
	$"VBoxContainer/SFX Volume Panel/MarginContainer/SFX Volume Slider".value = AudioServer.get_bus_volume_linear(2)



func _on_master_volume_slider_value_changed(value):
	AudioServer.set_bus_volume_linear(0, value)


func _on_music_volume_slider_value_changed(value):
	AudioServer.set_bus_volume_linear(1, value)


func _on_sfx_volume_slider_value_changed(value):
	AudioServer.set_bus_volume_linear(2, value)
