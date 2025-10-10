extends Node2D

signal update # for GameHUD to update

var MeepleTowerScene = preload("res://scenes/towers/meeple.tscn")
var HeidiTowerScene = preload("res://scenes/towers/heidi.tscn")
var OrpheusTowerScene = preload("res://scenes/towers/orpheus.tscn")
var BeaconTowerScene = preload("res://scenes/towers/beacon.tscn")
var WellTowerScene = preload("res://scenes/towers/well.tscn")

var towers = {
	GLOBAL.TOWER.MEEPLE: MeepleTowerScene,
	GLOBAL.TOWER.HEIDI: HeidiTowerScene,
	GLOBAL.TOWER.ORPHEUS: OrpheusTowerScene,
	GLOBAL.TOWER.BEACON: BeaconTowerScene,
	GLOBAL.TOWER.WELL: WellTowerScene,
}

var selected_stats_tower: Node = null


func _on_game_enable_tower_hitboxes() -> void:
	for child in get_children():
		child.set_show_hitbox(true)


func _on_game_disable_tower_hitboxes() -> void:
	for child in get_children():
		child.set_show_hitbox(false)


func _on_game_tower_bought(selected_tower) -> void:
	var tower = towers[selected_tower].instantiate()
	
	tower.global_position = get_global_mouse_position()
	tower.update_hud.connect(_on_update_hud)
	
	add_child(tower)


func _on_update_hud() -> void:
	update.emit()
