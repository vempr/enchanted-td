extends "res://scripts/bullet.gd"


func play_bullet_animation() -> void:
	var label = $Label
	label.visible = true
	label.modulate.a = 1.0 
	
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "modulate:a", 0.0, 0.5)
	tween.tween_property(label, "position", label.position + Vector2(0, -10), 0.5)
	tween.tween_callback(func(): queue_free())
