extends "res://scripts/bullet.gd"


func play_bullet_animation() -> void:
	$AnimatedSprite2D.visible = true
	$AnimatedSprite2D.play("default")


func _on_animated_sprite_2d_animation_finished() -> void:
	queue_free()
