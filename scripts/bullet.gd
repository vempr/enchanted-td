extends Node2D

@export var damage: float
var bullet_hit := false


func _physics_process(delta: float) -> void:
	if !bullet_hit:
		position.y += delta * 800


func _on_area_2d_area_entered(area: Area2D) -> void:
	bullet_hit = true
	var enemy = area.get_parent()
	enemy.health -= damage
	
	%Sprite2D.visible = false
	%Area2D.monitoring = false
	%Area2D.monitorable = false
	# play animations
	play_bullet_animation()


func play_bullet_animation() -> void:
	pass
