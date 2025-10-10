extends Node2D

@export var tower: GLOBAL.TOWER


func _ready() -> void:
	%TowerName.text = GLOBAL.tower_name(tower)
	%TowerDescription.text = GLOBAL.TOWER_INTRODUCTIONS[tower]
	%TowerStats.text = GLOBAL.TOWER_STATS[tower]
