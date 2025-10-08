extends Node2D

signal tower_placed

var selected_tower = null
var can_place_tower = true


func _ready() -> void:
	%GameHUD.preview_tower.connect(_on_preview_tower)


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("place_tower") && can_place_tower && selected_tower != null:
		print("now place down tower " + GLOBAL.tower_name(selected_tower))
		selected_tower = null
		tower_placed.emit()


func _on_preview_tower(tower) -> void:
	selected_tower = tower


func _on_towers_container_mouse_entered() -> void:
	can_place_tower = false


func _on_towers_container_mouse_exited() -> void:
	can_place_tower = true
