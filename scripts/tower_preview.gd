extends Node2D

var tower: GLOBAL.TOWER
var overlapping_areas: Array[Area2D] = []
signal tower_overlapping
signal tower_unoverlapping


func _ready() -> void:
	var tn = GLOBAL.tower_name(tower)
	get_node(tn).visible = true
	modulate.a = 0.5
	
	%MeepleCollisionShape.disabled = true
	%HeidiCollisionShape.disabled = true
	%OrpheusCollisionShape.disabled = true
	%BeaconCollisionShape.disabled = true
	%WellCollisionShape.disabled = true
	
	match tower:
		GLOBAL.TOWER.MEEPLE:
			%MeepleCollisionShape.disabled = false
		GLOBAL.TOWER.HEIDI:
			%HeidiCollisionShape.disabled = false
		GLOBAL.TOWER.ORPHEUS:
			%OrpheusCollisionShape.disabled = false
		GLOBAL.TOWER.BEACON:
			%BeaconCollisionShape.disabled = false
		GLOBAL.TOWER.WELL:
			%WellCollisionShape.disabled = false


func _draw_hitbox_circle(radius: float) -> void:
	if !overlapping_areas.is_empty():
		draw_circle(Vector2.ZERO, radius, "c9000364")
		draw_circle(Vector2.ZERO, radius, Color.RED, false)
	else:
		draw_circle(Vector2.ZERO, radius, "00c90096")
		draw_circle(Vector2.ZERO, radius, Color.GREEN, false)


func _draw() -> void:
	match tower:
		GLOBAL.TOWER.MEEPLE:
			_draw_hitbox_circle(%MeepleCollisionShape.shape.radius)
		GLOBAL.TOWER.HEIDI:
			_draw_hitbox_circle(%HeidiCollisionShape.shape.radius)
		GLOBAL.TOWER.ORPHEUS:
			_draw_hitbox_circle(%OrpheusCollisionShape.shape.radius)
		GLOBAL.TOWER.BEACON:
			_draw_hitbox_circle(%BeaconCollisionShape.shape.radius)
		GLOBAL.TOWER.WELL:
			var size = %WellCollisionShape.shape.size
			var rect := Rect2(-size / 2.0, size)

			if !overlapping_areas.is_empty():
				draw_rect(rect, Color(0.78, 0, 0, 0.4), true)
				draw_rect(rect, Color.RED, false, 2.0)
			else:
				draw_rect(rect, Color(0, 0.78, 0, 0.4), true)
				draw_rect(rect, Color.GREEN, false, 2.0)


func _process(_delta: float) -> void:
	global_position = get_global_mouse_position()


func overlap(area: Area2D) -> void:
	if area.name == "FreezeArea":
		return
	
	overlapping_areas.append(area)
	tower_overlapping.emit()
	queue_redraw()


func unoverlap(area: Area2D) -> void:
	overlapping_areas.erase(area)
	if overlapping_areas.is_empty():
		tower_unoverlapping.emit()
		queue_redraw()


func _on_beacon_area_entered(area: Area2D) -> void:
	overlap(area)


func _on_beacon_area_exited(area: Area2D) -> void:
	unoverlap(area)


func _on_meeple_area_entered(area: Area2D) -> void:
	overlap(area)


func _on_meeple_area_exited(area: Area2D) -> void:
	unoverlap(area)


func _on_heidi_area_entered(area: Area2D) -> void:
	overlap(area)


func _on_heidi_area_exited(area: Area2D) -> void:
	unoverlap(area)


func _on_orpheus_area_entered(area: Area2D) -> void:
	overlap(area)


func _on_orpheus_area_exited(area: Area2D) -> void:
	unoverlap(area)


func _on_well_area_entered(area: Area2D) -> void:
	overlap(area)


func _on_well_area_exited(area: Area2D) -> void:
	unoverlap(area)
