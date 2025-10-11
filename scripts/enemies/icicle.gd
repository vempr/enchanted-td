extends "res://scripts/enemy.gd"


func _ready() -> void:
	super()
	%FreezeAreaSprite.modulate.a = 0.3


func _on_freeze_area_area_entered(area: Area2D) -> void:
	var tower = area.get_parent()
	tower.frozen_area_entered.emit()


func _on_freeze_area_area_exited(area: Area2D) -> void:
	var tower = area.get_parent()
	tower.frozen_area_exited.emit()
