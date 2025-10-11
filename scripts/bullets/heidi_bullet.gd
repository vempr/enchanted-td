extends "res://scripts/bullet.gd"


func play_bullet_animation() -> void:
	rotation = 0.0
	var label = $Label
	var splash = $SplashSprite
	label.visible = true
	label.modulate.a = 1.0 
	splash.visible = true
	splash.modulate.a = 0.4
	
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "modulate:a", 0.0, 0.3)
	tween.tween_property(label, "position", label.position + Vector2(0, -10), 0.5)
	tween.tween_property(splash, "modulate:a", 0.0, 0.4)
	
	await tween.finished
	queue_free()
