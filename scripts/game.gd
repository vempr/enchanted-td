extends Node2D

signal tower_placed

var selected_tower = null
var can_place_tower = true
var MeepleTowerScene = preload("res://scenes/towers/meeple.tscn")
var towers = [MeepleTowerScene]


func _ready() -> void:
	%GameHUD.preview_tower.connect(_on_preview_tower)


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("place_tower") && can_place_tower && selected_tower != null:
		tower_placed.emit()
		
		var tower = towers[selected_tower].instantiate()
		tower.tower = selected_tower
		tower.global_position = get_global_mouse_position()
		selected_tower = null
		
		%Towers.add_child(tower)


func _on_preview_tower(tower) -> void:
	selected_tower = tower
	print("hi2")


func _on_towers_container_mouse_entered() -> void:
	print("hi")
	can_place_tower = false


func _on_towers_container_mouse_exited() -> void:
	print("bye")
	can_place_tower = true
