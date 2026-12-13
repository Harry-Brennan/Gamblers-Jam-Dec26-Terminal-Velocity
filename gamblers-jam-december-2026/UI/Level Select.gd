extends Control

signal returning_from_level_select

func _ready():
	LevelSettings.levels_completed_updated.connect(_update_level_select_screen)
	var levels_completed = LevelSettings.levels_completed.size()
	for i in range(0,8):
		match i:
			0:
				$VBoxContainer/HBoxContainer/LevelSelectButton._disable_level_select_button()
			1:
				$VBoxContainer/HBoxContainer/LevelSelectButton2._disable_level_select_button()
			2:
				$VBoxContainer/HBoxContainer/LevelSelectButton3._disable_level_select_button()
			3:
				$VBoxContainer/HBoxContainer/LevelSelectButton4._disable_level_select_button()
			4:
				$VBoxContainer/HBoxContainer2/LevelSelectButton5._disable_level_select_button()
			5:
				$VBoxContainer/HBoxContainer2/LevelSelectButton6._disable_level_select_button()
			6:
				$VBoxContainer/HBoxContainer2/LevelSelectButton7._disable_level_select_button()
			7:
				$VBoxContainer/HBoxContainer2/LevelSelectButton8._disable_level_select_button()
	for i in range(0,levels_completed):
		match i:
			0:
				$VBoxContainer/HBoxContainer/LevelSelectButton._enable_level_select_button()
			1:
				$VBoxContainer/HBoxContainer/LevelSelectButton2._enable_level_select_button()
			2:
				$VBoxContainer/HBoxContainer/LevelSelectButton3._enable_level_select_button()
			3:
				$VBoxContainer/HBoxContainer/LevelSelectButton4._enable_level_select_button()
			4:
				$VBoxContainer/HBoxContainer2/LevelSelectButton5._enable_level_select_button()
			5:
				$VBoxContainer/HBoxContainer2/LevelSelectButton6._enable_level_select_button()
			6:
				$VBoxContainer/HBoxContainer2/LevelSelectButton7._enable_level_select_button()
			7:
				$VBoxContainer/HBoxContainer2/LevelSelectButton8._enable_level_select_button()

func _on_return_button_pressed():

	#remove level select screen
	$".".visible = false
	returning_from_level_select.emit()

func _on_level_complete_screen_to_level_select():
	visible = true

func _update_level_select_screen():
	var levels_completed = LevelSettings.levels_completed.size()
	for i in range(0,8):
		match i:
			0:
				$VBoxContainer/HBoxContainer/LevelSelectButton._disable_level_select_button()
			1:
				$VBoxContainer/HBoxContainer/LevelSelectButton2._disable_level_select_button()
			2:
				$VBoxContainer/HBoxContainer/LevelSelectButton3._disable_level_select_button()
			3:
				$VBoxContainer/HBoxContainer/LevelSelectButton4._disable_level_select_button()
			4:
				$VBoxContainer/HBoxContainer2/LevelSelectButton5._disable_level_select_button()
			5:
				$VBoxContainer/HBoxContainer2/LevelSelectButton6._disable_level_select_button()
			6:
				$VBoxContainer/HBoxContainer2/LevelSelectButton7._disable_level_select_button()
			7:
				$VBoxContainer/HBoxContainer2/LevelSelectButton8._disable_level_select_button()
	for i in range(0,levels_completed):
		match i:
			0:
				$VBoxContainer/HBoxContainer/LevelSelectButton._enable_level_select_button()
			1:
				$VBoxContainer/HBoxContainer/LevelSelectButton2._enable_level_select_button()
			2:
				$VBoxContainer/HBoxContainer/LevelSelectButton3._enable_level_select_button()
			3:
				$VBoxContainer/HBoxContainer/LevelSelectButton4._enable_level_select_button()
			4:
				$VBoxContainer/HBoxContainer2/LevelSelectButton5._enable_level_select_button()
			5:
				$VBoxContainer/HBoxContainer2/LevelSelectButton6._enable_level_select_button()
			6:
				$VBoxContainer/HBoxContainer2/LevelSelectButton7._enable_level_select_button()
			7:
				$VBoxContainer/HBoxContainer2/LevelSelectButton8._enable_level_select_button()
