extends "res://scripts/enemy.gd"

var MinimeepleScene := preload("res://scenes/enemies/minimeeple.tscn")
var EepleScene := preload("res://scenes/enemies/eeple.tscn")
var IcicleScene := preload("res://scenes/enemies/icicle.tscn")
var GoliathScene := preload("res://scenes/enemies/goliath.tscn")

var ENEMIES = {
	GLOBAL.ENEMY.MINIMEEPLE: MinimeepleScene,
	GLOBAL.ENEMY.EEPLE: EepleScene,
	GLOBAL.ENEMY.ICICLE: IcicleScene,
	GLOBAL.ENEMY.GOLIATH: GoliathScene,
}


func _on_spawn_enemy_timer_timeout() -> void:
	# boss is supposed to spawn enemies behind them
	# dont have enough time to implement :(
	pass # Replace with function body.
