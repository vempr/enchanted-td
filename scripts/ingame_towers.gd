extends Node2D


func _on_game_enable_tower_hitboxes() -> void:
	for child in get_children():
		child.set_show_hitbox(true)


func _on_game_disable_tower_hitboxes() -> void:
	for child in get_children():
		child.set_show_hitbox(false)
