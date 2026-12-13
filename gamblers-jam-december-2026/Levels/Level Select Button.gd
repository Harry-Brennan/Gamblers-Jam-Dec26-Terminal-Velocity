extends Control

@export var level_index : int
var level_file_name : String
var level_image_texture : Texture

@onready var level_select_icon : Panel = $Panel

func _ready():
	$GeneralButton.text = LevelSettings.level_names[level_index]

	match level_index:
		0:
			level_file_name = "res://Levels/Actual Levels/outside01.tscn"
			level_image_texture
		1:
			level_file_name = "res://Levels/Actual Levels/office01.tscn"
			level_image_texture
		2:
			level_file_name = "res://Levels/Actual Levels/inandthrough01.tscn"
			level_image_texture
		3:
			level_file_name = "res://Levels/Actual Levels/boundaries01.tscn"
			level_image_texture
		4:
			level_file_name = "res://Levels/Actual Levels/alleys01.tscn"
			level_image_texture
		5:
			level_file_name = "res://Levels/Actual Levels/pulling01.tscn"
			level_image_texture
		6:
			level_file_name = "res://Levels/Actual Levels/highabove01.tscn"
			level_image_texture
		7:
			level_file_name = "res://Levels/Actual Levels/abovetheclouds01.tscn"
			level_image_texture
	
	level_select_icon


func _on_general_button_pressed():
	get_tree().change_scene_to_file(level_file_name)

func _enable_level_select_button():
	$GeneralButton.disabled = false

func _disable_level_select_button():
	$GeneralButton.disabled = false
