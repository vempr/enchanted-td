extends "res://scripts/tower.gd"

var HeidiBulletScene := preload("res://scenes/bullets/heidi_bullet.tscn")


func shoot() -> void:
	var bullet = HeidiBulletScene.instantiate()
	bullet.target = current_target
	bullet.damage = d
	add_child(bullet)

	%ShootTimer.start(1.0 / fr)
