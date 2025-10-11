extends Node2D

signal enemy_died(enemy: GLOBAL.ENEMY)

@export var enemy: GLOBAL.ENEMY
var rotate_speed := 5.0
var path_points := []
var current_index := 0
var health: float


func _ready() -> void:
	health = GLOBAL.ENEMIES[enemy].health
	add_to_group("enemies")
	
	%TowerArt.modulate.a = 0.8
	%Name.text = GLOBAL.ENEMIES[enemy].name
	%Description.text = GLOBAL.ENEMIES[enemy].description
	%Mana.text = str(GLOBAL.ENEMIES[enemy].mana)


func set_path(points: Array) -> void:
	path_points = points
	global_position = path_points[0]
	current_index = 1


func _process(delta: float) -> void:
	%HealthLabel.text = str(snapped(health, 0.1))
	if health <= 0:
		enemy_died.emit(enemy)
		queue_free()
		
	%EnemyStats.position = Vector2(-180, -261)

	if global_position.y - 300 < 0:
		%EnemyStats.position.y += 400
	if global_position.x - 300 < 0:
		%EnemyStats.position.x += 180
	elif global_position.x + 300 > 2160:
		%EnemyStats.position.x -= 180
	
	if current_index >= path_points.size():
		GLOBAL.PLAYER.health -= GLOBAL.ENEMIES[enemy].health
		queue_free()
		return

	var target = path_points[current_index]
	var direction = (target - global_position).normalized()
	var distance = GLOBAL.ENEMIES[enemy].speed * delta

	if global_position.distance_to(target) <= distance:
		global_position = target
		current_index += 1
	else:
		global_position += direction * distance

	if direction.length() > 0:
		var desired_angle = direction.angle() + deg_to_rad(90)
		%Sprite2D.rotation = lerp_angle(%Sprite2D.rotation, desired_angle, rotate_speed * delta)


func _on_hide_button_pressed() -> void:
	%EnemyStats.visible = false


func _on_hitbox_area_input_event(_viewport: Node, _event: InputEvent, _shape_idx: int) -> void:
	if Input.is_action_just_pressed("click"):
		%EnemyStats.visible = !%EnemyStats.visible


func _on_hitbox_area_mouse_entered() -> void:
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)


func _on_hitbox_area_mouse_exited() -> void:
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)


func _on_hitbox_area_body_entered(body: Node2D) -> void:
	print("enemy.gd (_on_hitbox_area_body_entered): " + str(body))
