extends Node2D

func _ready() -> void:
	Engine.set_max_fps(60)
	Engine.physics_ticks_per_second = 60
	
	if OS.has_feature("JavaScript"):
		JavaScriptBridge.eval("""
			window.addEventListener('error', function(e) {
				console.error('Godot Web Error:', e.error);
			});
		""", true)
	
	update_button_text()
	get_tree().paused = false


func _on_play_button_pressed() -> void:
	await Fade.fade_out().finished
	get_tree().change_scene_to_file("res://scenes/game.tscn")
	Fade.fade_in()


func _on_easy_mode_button_pressed() -> void:
	GLOBAL.easy_mode = !GLOBAL.easy_mode
	update_button_text()


func update_button_text() -> void:
	if GLOBAL.easy_mode:
		%EasyModeButton.text = "Active"
	else:
		%EasyModeButton.text = "Inactive"
