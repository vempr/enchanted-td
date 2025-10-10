extends Node2D

signal enable_tower_hitboxes
signal disable_tower_hitboxes
signal tower_bought

var selected_tower = null
var can_place_tower = true

var TowerPreviewScene := preload("res://scenes/tower_preview.tscn")
var EnemyScene := preload("res://scenes/enemy.tscn")

var MinimeepleScene := preload("res://scenes/enemies/minimeeple.tscn")
var EepleScene := preload("res://scenes/enemies/eeple.tscn")
var IcicleScene := preload("res://scenes/enemies/icicle.tscn")
var GoliathScene := preload("res://scenes/enemies/goliath.tscn")
var OliveScene := preload("res://scenes/enemies/olive.tscn")

var enemies := {
	GLOBAL.ENEMY.MINIMEEPLE: MinimeepleScene,
	GLOBAL.ENEMY.EEPLE: EepleScene,
	GLOBAL.ENEMY.ICICLE: IcicleScene,
	GLOBAL.ENEMY.GOLIATH: GoliathScene,
	GLOBAL.ENEMY.OLIVE: OliveScene
}

var last_tower_preview_scene: Node2D


func _ready() -> void:
	%GameHUD.preview_tower.connect(_on_preview_tower)
	for enemy in enemies:
		var e = enemies[enemy].instantiate()
		var path = %EnemyPath.curve.get_baked_points()
		e.set_path(path)
		add_child(e)


func free_last_tower_preview_scene() -> void:
	last_tower_preview_scene.queue_free()
	last_tower_preview_scene.disconnect("tower_overlapping", _on_tower_overlapping)
	last_tower_preview_scene.disconnect("tower_unoverlapping", _on_tower_unoverlapping)


func _process(_delta: float) -> void:	
	if Input.is_action_just_pressed("place_tower") && can_place_tower && selected_tower != null:
		disable_tower_hitboxes.emit()
		free_last_tower_preview_scene()

		GLOBAL.PLAYER.mana -= GLOBAL.TOWER_COSTS[selected_tower]
		tower_bought.emit(selected_tower)
		selected_tower = null
	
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
