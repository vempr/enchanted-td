extends Node2D

@export var damage: float
@export var target: Node2D
var bullet_hit := false
var max_distance := 2000.0
var distance_traveled := 0.0
var travel_direction := Vector2.ZERO


func _ready() -> void:
	if target and is_instance_valid(target):
		travel_direction = (target.global_position - global_position).normalized()
	else:
		travel_direction = Vector2.RIGHT


func _physics_process(delta: float) -> void:
	if bullet_hit:
		return
	
	var move_distance = 800 * delta
	position += travel_direction * move_distance
	rotation = travel_direction.angle()
	distance_traveled += move_distance
	
	if distance_traveled >= max_distance:
		queue_free()


func play_bullet_animation() -> void:
	pass


func _on_bullet_area_area_entered(area: Area2D) -> void:
	if area.name == "RangeArea":
		return
	
	var enemy = area.get_parent()
	if enemy.name.to_upper() not in GLOBAL.ENEMY:
		return
	
	enemy.health -= damage
	bullet_hit = true
	
	%BulletSprite.visible = false
	%BulletArea.set_deferred("monitoring", false)
	%BulletArea.set_deferred("monitorable", false)
	# play animations
	play_bullet_animation()
