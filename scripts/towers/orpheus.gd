extends "res://scripts/tower.gd"

var OrpheusBulletScene := preload("res://scenes/bullets/orpheus_bullet.tscn")


func shoot() -> void:
	var bullet = OrpheusBulletScene.instantiate()
	bullet.target = current_target
	bullet.damage = d
	add_child(bullet)

	%ShootTimer.start(1.0 / fr)
