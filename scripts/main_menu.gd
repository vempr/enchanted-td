extends Node2D


func _on_play_button_pressed() -> void:
	await Fade.fade_out().finished
	get_tree().change_scene_to_file("res://scenes/game.tscn")
	Fade.fade_in()
