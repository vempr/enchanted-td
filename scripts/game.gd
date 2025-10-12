extends Node2D

signal enable_tower_hitboxes
signal disable_tower_hitboxes
signal tower_bought

var selected_tower = null
var can_place_tower = true

var TowerPreviewScene := preload("res://scenes/tower_preview.tscn")
var last_tower_preview_scene: Node2D


func _ready() -> void:
	get_tree().paused = false
	GLOBAL.reset_game()
	%GameHUD.preview_tower.connect(_on_preview_tower)
	%Enemies.spawn_enemies()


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
	
	if Input.is_action_just_pressed("preview_meeple"):
		if GLOBAL.TOWER_COSTS[GLOBAL.TOWER.MEEPLE] <= GLOBAL.PLAYER.mana:
			_on_preview_tower(GLOBAL.TOWER.MEEPLE)
	if Input.is_action_just_pressed("preview_heidi"):
		if GLOBAL.TOWER_COSTS[GLOBAL.TOWER.HEIDI] <= GLOBAL.PLAYER.mana:
			_on_preview_tower(GLOBAL.TOWER.HEIDI)
	if Input.is_action_just_pressed("preview_orpheus"):
		if GLOBAL.TOWER_COSTS[GLOBAL.TOWER.ORPHEUS] <= GLOBAL.PLAYER.mana:
			_on_preview_tower(GLOBAL.TOWER.ORPHEUS)
	if Input.is_action_just_pressed("preview_beacon"):
		if GLOBAL.TOWER_COSTS[GLOBAL.TOWER.BEACON] <= GLOBAL.PLAYER.mana:
			_on_preview_tower(GLOBAL.TOWER.BEACON)
	if Input.is_action_just_pressed("preview_well"):
		if GLOBAL.TOWER_COSTS[GLOBAL.TOWER.WELL] <= GLOBAL.PLAYER.mana:
			_on_preview_tower(GLOBAL.TOWER.WELL)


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


func _on_next_round_timer_timeout() -> void:
	if GLOBAL.wave >= GLOBAL.MAX_WAVE:
		return
	
	GLOBAL.wave += 1
	%Enemies.spawn_enemies()
	%NextRoundTimer.start(GLOBAL.WAVE_MAX_TIME)
	%ShowSkipTimer.start(20.0)
	%DialogTimer.start(1.0)
	%SkipRoundButton.visible = false
