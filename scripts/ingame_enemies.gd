extends Node2D

signal update # for hud to update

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


func _ready() -> void:
	for enemy in enemies:
		var e = enemies[enemy].instantiate()
		e.enemy_died.connect(_on_enemy_died)
		e.enemy_is_in.connect(_on_enemy_is_in)
		var path = %EnemyPath.curve.get_baked_points()
		e.set_path(path)
		add_child(e)


func _on_enemy_died(enemy: GLOBAL.ENEMY) -> void:
	GLOBAL.PLAYER.mana += GLOBAL.ENEMIES[enemy].mana
	update.emit()

func _on_enemy_is_in() -> void:
	update.emit()
