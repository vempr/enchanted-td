extends CanvasLayer

@onready var towers_container: VBoxContainer = %TowersContainer
@onready var information_panel: Panel = %InformationPanel
var TowerCardScene := preload("res://scenes/hud/tower_card.tscn")
var TowerInformationScene := preload("res://scenes/hud/tower_information.tscn")
var last_information_scene: Node2D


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
	information_panel.visible = true
	
	if last_information_scene:
		last_information_scene.visible = false
	
	last_information_scene = get_node("InformationPanel/" + GLOBAL.tower_name(tower))
	last_information_scene.visible = true


func _on_hide_button_pressed() -> void:
	information_panel.visible = false
