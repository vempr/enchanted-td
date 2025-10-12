extends Node2D

@export var tower: GLOBAL.TOWER
@export var damage: float
@export var target: Node2D
var bullet_hit := false
var max_distance := 2000.0
var distance_traveled := 0.0
var travel_direction := Vector2.ZERO
var aoe := 0.01


func _ready() -> void:
	%AOECollisionShape.shape.radius = aoe
	%AOECollisionShape.shape = %AOECollisionShape.shape.duplicate()
	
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


func _on_aoe_area_area_entered(area: Area2D) -> void:
	if area.name == "RangeArea":
		return
	
	var enemy = area.get_parent()
	if not enemy or not "enemy" in enemy:
		return
	
	enemy.health -= damage
	bullet_hit = true
	
	%BulletSprite.visible = false
	%AOEArea.set_deferred("monitoring", false)
	%AOEArea.set_deferred("monitorable", false)
	# play animations
	play_bullet_animation()
	%HitAudio.play()


func _on_hit_audio_finished() -> void:
	queue_free()
