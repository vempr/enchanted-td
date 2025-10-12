extends Node2D

signal update # for hud to update
signal game_win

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


func _on_enemy_died(enemy: GLOBAL.ENEMY) -> void:
	GLOBAL.PLAYER.mana += GLOBAL.ENEMIES[enemy].mana
	GLOBAL.enemies_in_wave -= 1
	
	if GLOBAL.enemies_in_wave == 0:
		if GLOBAL.wave == GLOBAL.MAX_WAVE:
			game_win.emit()
		else:
			%NextRoundTimer.start(0.001)
	
	update.emit()


func _on_enemy_is_in() -> void:
	update.emit()


func spawn_enemies() -> void:
	var wave_data = GLOBAL.WAVE_ENEMIES[GLOBAL.wave]
	for entry in wave_data:
		var enemy_type = entry["type"]
		var count = entry["count"]
		
		for i in range(count):
			var delay = i * 1.0
			get_tree().create_timer(delay).timeout.connect(func():
				spawn_enemy(enemy_type)
			)


func spawn_enemy(enemy_type: GLOBAL.ENEMY) -> void:
	var e = enemies[enemy_type].instantiate()
	e.enemy_died.connect(_on_enemy_died)
	e.enemy_is_in.connect(_on_enemy_is_in)
	
	var path = %EnemyPath.curve.get_baked_points()
	e.set_path(path)
	
	add_child(e)
	GLOBAL.enemies_in_wave += 1
