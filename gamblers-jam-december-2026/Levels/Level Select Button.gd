extends Control

@export var level_index : int
var level_file_name : String
var level_image_texture : Texture

@onready var level_select_icon : Panel = $Panel

func _ready():
	$GeneralButton.text = LevelSettings._format_level_name(level_index)

	match level_index:
		0:
			level_file_name = "res://Levels/Actual Levels/outside01.tscn"
			level_image_texture = load("res://Levels/Actual Levels/SCs/outside01.png")
		1:
			level_file_name = "res://Levels/Actual Levels/office01.tscn"
			level_image_texture = load("res://Levels/Actual Levels/SCs/office01.png")
		2:
			level_file_name = "res://Levels/Actual Levels/inandthrough01.tscn"
			level_image_texture = load("res://Levels/Actual Levels/SCs/inandthrough01.png")
		3:
			level_file_name = "res://Levels/Actual Levels/boundaries01.tscn"
			level_image_texture = load("res://Levels/Actual Levels/SCs/boundaries01.png")
		4:
			level_file_name = "res://Levels/Actual Levels/alleys01.tscn"
			level_image_texture = load("res://Levels/Actual Levels/SCs/alleys01.png")
		5:
			level_file_name = "res://Levels/Actual Levels/pulling01.tscn"
			level_image_texture = load("res://Levels/Actual Levels/SCs/pulling01.png")
		6:
			level_file_name = "res://Levels/Actual Levels/highabove01.tscn"
			level_image_texture = load("res://Levels/Actual Levels/SCs/highabove01.png")
		7:
			level_file_name = "res://Levels/Actual Levels/abovetheclouds01.tscn"
			level_image_texture = load("res://Levels/Actual Levels/SCs/abovetheclouds01.png")
	var style_box_texture : StyleBoxTexture = StyleBoxTexture.new()
	style_box_texture.texture = level_image_texture
	level_select_icon.add_theme_stylebox_override("panel", style_box_texture)


func _on_general_button_pressed():
	LevelSettings.current_level_index = level_index
	get_tree().change_scene_to_file(level_file_name)

func _enable_level_select_button():
	$GeneralButton.disabled = false
	$Panel.modulate = Color(1.0, 1.0, 1.0, 1.0)

func _disable_level_select_button():
	$GeneralButton.disabled = true
	$Panel.modulate = Color(0.107, 0.107, 0.107, 1.0)
