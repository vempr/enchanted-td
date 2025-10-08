extends Panel

signal ready_tower
signal info_tower

@export var tower_cost: int
@export var tower: GLOBAL.TOWER
var is_on_card := false


func _ready() -> void:
	%TowerName.text = GLOBAL.tower_name(tower)
	%TowerCost.text = str(tower_cost)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			print("Left click on panel: " + GLOBAL.tower_name(tower))
			ready_tower.emit(tower)
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			print("Right click on panel: " + GLOBAL.tower_name(tower))
			info_tower.emit(tower)


func _on_mouse_entered() -> void:
	is_on_card = true


func _on_mouse_exited() -> void:
	is_on_card = false
