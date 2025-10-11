extends "res://scripts/tower.gd"

var MeepleBulletScene := preload("res://scenes/bullets/meeple_bullet.tscn")


func shoot() -> void:
	var bullet = MeepleBulletScene.instantiate()
	bullet.target = current_target
	bullet.damage = d
	add_child(bullet)

	%ShootTimer.start(1.0 / fr)
