extends "res://scripts/tower.gd"

var MeepleBulletScene := preload("res://scenes/bullets/meeple_bullet.tscn")


func shoot() -> void:
	super()
	
	var bullet = MeepleBulletScene.instantiate()
	bullet.target = current_target
	bullet.damage = d
	bullet.aoe = 30 * (GLOBAL.TOWER_UPGRADES[tower][upgrade_level]["aoe_radius"]) + 10
	add_child(bullet)
