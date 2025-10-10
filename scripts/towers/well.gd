extends "res://scripts/tower.gd"


func _on_well_timer_timeout() -> void:
	GLOBAL.PLAYER.mana += upgrades[upgrade_level].mana_gen
	update_hud.emit()
