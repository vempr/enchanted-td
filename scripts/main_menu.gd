extends Node2D

func _ready() -> void:
	get_tree().paused = false


func _on_play_button_pressed() -> void:
	await Fade.fade_out().finished
	get_tree().change_scene_to_file("res://scenes/game.tscn")
	Fade.fade_in()


func _on_toggle_easy_mode_button_toggled(toggled_on: bool) -> void:
	GLOBAL.easy_mode = toggled_on
