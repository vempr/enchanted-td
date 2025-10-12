extends "res://scripts/bullet.gd"


func play_bullet_animation() -> void:
	$AnimatedSprite2D.visible = true
	$AnimatedSprite2D.play("default")
