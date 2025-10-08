extends Node2D

var tower: GLOBAL.TOWER


func _ready() -> void:
	get_child(tower).visible = true
	modulate.a = 0.5


func _process(_delta: float) -> void:
	global_position = get_global_mouse_position()
