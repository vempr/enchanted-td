extends CanvasLayer

@onready var towers_container: VBoxContainer = %TowersContainer
var TowerCardScene := preload("res://scenes/hud/tower_card.tscn")


func _ready() -> void:
	for tower_enum in GLOBAL.TOWER.values():
		var card = TowerCardScene.instantiate()
		card.tower = tower_enum
		card.tower_cost = GLOBAL.TOWER_COSTS[tower_enum]

		card.ready_tower.connect(_on_ready_tower)
		card.info_tower.connect(_on_info_tower)

		towers_container.add_child(card)


func _on_ready_tower(tower) -> void:
	print("Tower selected:", GLOBAL.tower_name(tower))


func _on_info_tower(tower) -> void:
	print("Tower info requested:", GLOBAL.tower_name(tower))
