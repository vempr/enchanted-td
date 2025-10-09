extends CanvasLayer

signal preview_tower

@onready var towers_container: VBoxContainer = %TowersContainer
@onready var information_panel: Panel = %InformationPanel
var TowerPreviewScene := preload("res://scenes/tower_preview.tscn")
var TowerCardScene := preload("res://scenes/hud/tower_card.tscn")
var TowerInformationScene := preload("res://scenes/hud/tower_information.tscn")
var last_information_scene: Node2D
var last_tower_preview_scene: Node2D


func _ready() -> void:
	for tower_enum in GLOBAL.TOWER.values():
		var card = TowerCardScene.instantiate()
		card.tower = tower_enum
		card.tower_cost = GLOBAL.TOWER_COSTS[tower_enum]

		card.ready_tower.connect(_on_ready_tower)
		card.info_tower.connect(_on_info_tower)

		towers_container.add_child(card)


func _process(_delta: float) -> void:
	%ManaLabel.text = str(GLOBAL.PLAYER.mana)


func _on_ready_tower(tower) -> void:
	if last_tower_preview_scene:
		last_tower_preview_scene.queue_free()
	
	var tower_preview = TowerPreviewScene.instantiate()
	tower_preview.tower = tower
	
	last_tower_preview_scene = tower_preview
	add_child(tower_preview)
	preview_tower.emit(tower)


func _on_info_tower(tower) -> void:
	information_panel.visible = true
	
	if last_information_scene:
		last_information_scene.visible = false
	
	last_information_scene = get_node("InformationPanel/" + GLOBAL.tower_name(tower))
	last_information_scene.visible = true


func _on_hide_button_pressed() -> void:
	information_panel.visible = false


func _on_check_panel_visibility_button_toggled(toggled_on: bool) -> void:
	if toggled_on:
		%TowersPanel.visible = false
	else:
		%TowersPanel.visible = true


func _on_game_tower_placed() -> void:
	last_tower_preview_scene.queue_free()
