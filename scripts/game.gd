extends Node2D

signal enable_tower_hitboxes
signal disable_tower_hitboxes
signal tower_bought

var selected_tower = null
var can_place_tower = true

var TowerPreviewScene := preload("res://scenes/tower_preview.tscn")
var last_tower_preview_scene: Node2D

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


func _ready() -> void:
	%GameHUD.preview_tower.connect(_on_preview_tower)


func free_last_tower_preview_scene() -> void:
	last_tower_preview_scene.queue_free()
	last_tower_preview_scene.disconnect("tower_overlapping", _on_tower_overlapping)
	last_tower_preview_scene.disconnect("tower_unoverlapping", _on_tower_unoverlapping)


func _process(_delta: float) -> void:	
	if Input.is_action_just_pressed("place_tower") && can_place_tower && selected_tower != null:
		disable_tower_hitboxes.emit()
		free_last_tower_preview_scene()
		
		GLOBAL.PLAYER.mana -= GLOBAL.TOWER_COSTS[selected_tower]
		tower_bought.emit()
		
		var tower = towers[selected_tower].instantiate()
		tower.tower = selected_tower
		tower.global_position = get_global_mouse_position()
		selected_tower = null
		
		%Towers.add_child(tower)
	
	if Input.is_action_just_pressed("deselect_tower"):
		disable_tower_hitboxes.emit()
		free_last_tower_preview_scene()


func _on_preview_tower(tower) -> void:
	enable_tower_hitboxes.emit()
	selected_tower = tower
	
	if last_tower_preview_scene:
		free_last_tower_preview_scene()
	
	var tower_preview = TowerPreviewScene.instantiate()
	tower_preview.tower = selected_tower
	
	last_tower_preview_scene = tower_preview
	last_tower_preview_scene.tower_overlapping.connect(_on_tower_overlapping)
	last_tower_preview_scene.tower_unoverlapping.connect(_on_tower_unoverlapping)
	add_child(tower_preview)


func _on_towers_container_mouse_entered() -> void:
	can_place_tower = false


func _on_towers_container_mouse_exited() -> void:
	can_place_tower = true


func _on_tower_overlapping() -> void:
	can_place_tower = false


func _on_tower_unoverlapping() -> void:
	can_place_tower = true
