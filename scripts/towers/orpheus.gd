extends "res://scripts/tower.gd"

var OrpheusBulletScene := preload("res://scenes/bullets/orpheus_bullet.tscn")


func shoot() -> void:
	super()
	
	var bullet = OrpheusBulletScene.instantiate()
	bullet.target = current_target
	bullet.damage = d
	bullet.aoe = 30 * (GLOBAL.TOWER_UPGRADES[tower][upgrade_level]["aoe_radius"]) + 10
	add_child(bullet)
