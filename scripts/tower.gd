extends Node2D

signal update_hud
signal buff_upgraded
signal beacon_deleted(beacon: Node)
signal frozen_area_entered
signal frozen_area_exited

@export var tower: GLOBAL.TOWER
@export var show_hitbox := false

var TOWER_TYPE
var upgrade_level := 0
var upgrades
var is_in_mouse_area := false
var fr
var d
var base_firing_rate
var base_damage
var sell_price

# buff tracking
# each entry looks like: { "source": beacon_node, "buff": upgrade_dict }
var active_buffs: Array = []

var enemies_in_range: Array = []
var current_target: Node = null

var is_frozen := false


func _ready() -> void:
	%FrozenSprite.modulate.a = 0.5
	
	# avoid (non-)upgraded towers of same tower to same range
	%RangeAreaCS.shape = %RangeAreaCS.shape.duplicate()
	%BufferAreaCS.shape = %BufferAreaCS.shape.duplicate()
	
	%TowerArt.modulate.a = 0.5
	
	if position.y - 400 < 0:
		%TowerStats.position.y += 420
	if position.x - 400 < 0:
		%TowerStats.position.x += 300
	elif position.x + 500 > 2160:
		%TowerStats.position.x -= 300
		%DeleteButton.position.x -= 880
	
	upgrades = GLOBAL.TOWER_UPGRADES[tower]
	TOWER_TYPE = upgrades[0].type
	
	base_firing_rate = upgrades[0].get("firing_rate", 0.0)
	base_damage = upgrades[0].get("damage", 0.0)
	fr = base_firing_rate
	d = base_damage
	
	if TOWER_TYPE == "damage":
		%RangeAreaCS.shape.radius = GLOBAL.RANGE_MULTIPLIER * upgrades[upgrade_level].get("range")
		%Stats.text = "DPH: " + str(d) + ", FR: " + str(fr)
		%BuffedSprite.modulate.a = 0.7
	
	sell_price = GLOBAL.TOWER_COSTS[tower] / 2.0
	%DeleteButton.text = "Retire (+" + str(sell_price) + ")"
	
	%UpgradeBefore.text = GLOBAL.upgrade_stats_to_string(upgrades[upgrade_level])
	
	if upgrade_level == 2:
		%Upgrade.text = upgrades[upgrade_level].name
		%UpgradeAfter.text = ""
		%Arrow.visible = false
		%UpgradeCost.visible = false
		%Bubble.visible = false
	else:
		%Upgrade.text = upgrades[upgrade_level].name + " to " + upgrades[upgrade_level + 1].name
		%UpgradeAfter.text = GLOBAL.upgrade_stats_to_string(upgrades[upgrade_level + 1])
		%UpgradeCost.text = str(upgrades[upgrade_level + 1].cost)


func _process(_delta: float) -> void:
	if TOWER_TYPE == "damage":
		%BuffAreaCS.shape.radius = 24
		
		if current_target and is_instance_valid(current_target):
			if !(tower == GLOBAL.TOWER.MEEPLE && current_target.enemy == GLOBAL.ENEMY.EEPLE):
				var dir = (current_target.global_position - global_position).normalized()
				if dir.length() > 0:
					var desired_angle = dir.angle() + deg_to_rad(90)
					%Sprite2D.rotation = lerp_angle(%Sprite2D.rotation, desired_angle, 0.15)
		else:
			%ShootTimer.stop()
			current_target = null
			
	elif TOWER_TYPE == "buff":
		%BufferAreaCS.shape.radius = GLOBAL.RANGE_MULTIPLIER * upgrades[upgrade_level].get("effect_radius")
	
	if upgrade_level != 2:
		if GLOBAL.PLAYER.mana > upgrades[upgrade_level + 1].cost:
			%DisabledButton.visible = false
			%BuyButton.visible = true
		else:
			%BuyButton.visible = false
			%DisabledButton.visible = true
	
	if %TowerStats.visible && Input.is_action_just_pressed("sell_tower"):
		_on_delete_button_pressed()


func set_show_hitbox(b: bool) -> void:
	show_hitbox = b
	queue_redraw()


func _draw_hitbox_circle(radius: float) -> void:
	draw_circle(Vector2.ZERO, radius, "00c90028")
	draw_circle(Vector2.ZERO, radius, "00c90096", false)


func _draw() -> void:
	if show_hitbox:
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

				draw_rect(rect, Color(0, 0.78, 0, 0.4), true)
				draw_rect(rect, Color.GREEN, false, 2.0)
	
	elif is_in_mouse_area:
		match upgrades[upgrade_level].type:
			"damage":
				draw_circle(Vector2.ZERO, GLOBAL.RANGE_MULTIPLIER * upgrades[upgrade_level].range, "00c90028")
				draw_circle(Vector2.ZERO, GLOBAL.RANGE_MULTIPLIER * upgrades[upgrade_level].range, "00c90096", false)
			"buff":
				draw_circle(Vector2.ZERO, GLOBAL.RANGE_MULTIPLIER * upgrades[upgrade_level].effect_radius, "00c90028")
				draw_circle(Vector2.ZERO, GLOBAL.RANGE_MULTIPLIER * upgrades[upgrade_level].effect_radius, "00c90096", false)


func _on_buy_button_pressed() -> void:
	upgrade_level += 1
	if upgrade_level == 1:
		%UpgradeBar2.visible = true
	elif upgrade_level == 2:
		%UpgradeBar3.visible = true
	
	sell_price += upgrades[upgrade_level].cost / 2.0
	%DeleteButton.text = "Retire (+" + str(sell_price) + ")"
	
	GLOBAL.PLAYER.mana -= upgrades[upgrade_level].cost
	update_hud.emit()
	%UpgradeBefore.text = GLOBAL.upgrade_stats_to_string(upgrades[upgrade_level])
	
	base_firing_rate = upgrades[upgrade_level].get("firing_rate")
	base_damage = upgrades[upgrade_level].get("damage")
	recalculate_stats()
	
	if TOWER_TYPE == "buff":
		buff_upgraded.emit(upgrades[upgrade_level], self)
	elif TOWER_TYPE == "damage":
		%RangeAreaCS.shape.radius = GLOBAL.RANGE_MULTIPLIER * upgrades[upgrade_level].get("range")
	
	if upgrade_level == 2:
		%Upgrade.text = upgrades[upgrade_level].name
		%UpgradeAfter.text = ""
		%Arrow.visible = false
		%UpgradeCost.visible = false
		%Bubble.visible = false
		%DisabledButton.visible = false
		%BuyButton.visible = false
		%MaxButton.visible = true
	else:
		%Upgrade.text = upgrades[upgrade_level].name + " to " + upgrades[upgrade_level + 1].name
		%UpgradeAfter.text = GLOBAL.upgrade_stats_to_string(upgrades[upgrade_level + 1])
		%UpgradeCost.text = str(upgrades[upgrade_level + 1].cost)


func _on_hitbox_area_input_event(_viewport: Node, _event: InputEvent, _shape_idx: int) -> void:
	if Input.is_action_just_pressed("click"):
		if GLOBAL.selected_tower_stats and GLOBAL.selected_tower_stats != self:
			GLOBAL.selected_tower_stats.hide_stats()

		%TowerStats.visible = !%TowerStats.visible
		if %TowerStats.visible:
			GLOBAL.selected_tower_stats = self
		else:
			GLOBAL.selected_tower_stats = null


func _on_hitbox_area_mouse_entered() -> void:
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)
	is_in_mouse_area = true
	queue_redraw()


func _on_hitbox_area_mouse_exited() -> void:
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	is_in_mouse_area = false
	queue_redraw()


func hide_stats() -> void:
	%TowerStats.visible = false


func _on_hide_button_pressed() -> void:
	hide_stats()


# Buff Handling Logic

func _on_buffer_area_area_entered(area: Area2D) -> void:
	var parent = area.get_parent()
	if parent.TOWER_TYPE != "damage":
		return

	if not is_connected("buff_upgraded", Callable(parent, "_on_buff_upgraded")):
		connect("buff_upgraded", Callable(parent, "_on_buff_upgraded"))
	if not is_connected("beacon_deleted", Callable(parent, "_on_beacon_deleted")):
		connect("beacon_deleted", Callable(parent, "_on_beacon_deleted"))

	parent._on_buff_upgraded(upgrades[upgrade_level], self)


func _on_buff_upgraded(new_buff: Dictionary, beacon: Node) -> void:
	for i in range(active_buffs.size()):
		if active_buffs[i]["source"] == beacon:
			active_buffs[i]["buff"] = new_buff
			recalculate_stats()
			return

	active_buffs.append({"source": beacon, "buff": new_buff})
	recalculate_stats()


func _on_beacon_deleted(beacon: Node) -> void:
	for i in range(active_buffs.size()):
		if active_buffs[i]["source"] == beacon:
			active_buffs.remove_at(i)
			break
	recalculate_stats()


func recalculate_stats() -> void:
	fr = base_firing_rate
	d = base_damage

	if active_buffs.is_empty():
		if TOWER_TYPE == "damage":
			%Stats.text = "DPH: " + str(d) + ", FR: " + str(fr)
		return
		
	var best_buff = active_buffs[0]["buff"]
	for entry in active_buffs:
		var buff = entry["buff"]
		if buff.get("buff_rate", 0) > best_buff.get("buff_rate", 0) or buff.get("buff_damage", 0) > best_buff.get("buff_damage", 0):
			best_buff = buff

	if best_buff.has("buff_rate"):
		fr *= (1.0 + best_buff["buff_rate"])
	if best_buff.has("buff_damage"):
		d *= (1.0 + best_buff["buff_damage"])
	
	if TOWER_TYPE == "damage":
		%Stats.text = "DPH: " + str(d) + ", FR: " + str(fr)
		if active_buffs.size() > 1:
			%BuffedSprite.visible = true
		else:
			%BuffedSprite.visible = false


func _on_delete_button_pressed() -> void:
	GLOBAL.PLAYER.mana += sell_price
	update_hud.emit()
	
	if TOWER_TYPE == "buff":
		beacon_deleted.emit(self)
	
	queue_free()


func _on_range_area_area_entered(area: Area2D) -> void:
	if fr == null:
		return

	var enemy = area.get_parent()
	if not enemy.is_in_group("enemies"):
		return

	if tower == GLOBAL.TOWER.MEEPLE && enemy.enemy == GLOBAL.ENEMY.EEPLE:
		return

	if enemy not in enemies_in_range:
		enemies_in_range.append(enemy)

	if not current_target:
		_set_new_target(enemy)


func _on_range_area_area_exited(area: Area2D) -> void:
	var enemy = area.get_parent()
	if enemy in enemies_in_range:
		enemies_in_range.erase(enemy)

	if enemy == current_target:
		if enemies_in_range.size() > 0 and is_instance_valid(enemies_in_range[0]):
			_set_new_target(enemies_in_range[0])
		else:
			_set_new_target(null)


func _set_new_target(enemy: Node) -> void:
	if not is_instance_valid(self):
		return
	if not %ShootTimer:
		return
	
	current_target = enemy
	
	if enemy and fr != null:
		if not %ShootTimer.is_stopped():
			var time_since_last_shot = %ShootTimer.time_left
			var time_between_shots
			
			if is_frozen:
				time_between_shots = GLOBAL.FIRE_RATE_NUMERATOR_FROZEN / fr
			else:
				time_between_shots = GLOBAL.FIRE_RATE_NUMERATOR / fr
			
			if time_since_last_shot <= 0:
				shoot()
				%ShootTimer.start(time_between_shots)
			else:
				pass
		else:
			if is_frozen:
				%ShootTimer.start(GLOBAL.FIRE_RATE_NUMERATOR_FROZEN / fr)
			else:
				%ShootTimer.start(GLOBAL.FIRE_RATE_NUMERATOR / fr)
	else:
		%ShootTimer.stop()



func _on_shoot_timer_timeout() -> void:
	if current_target and is_instance_valid(current_target):
		shoot()
	else:
		if enemies_in_range.size() > 0:
			_set_new_target(enemies_in_range[0])
		else:
			current_target = null


func shoot() -> void:
	if is_frozen:
		%ShootTimer.start(GLOBAL.FIRE_RATE_NUMERATOR_FROZEN / fr)
	else:
		%ShootTimer.start(GLOBAL.FIRE_RATE_NUMERATOR / fr)


func _on_frozen_area_entered() -> void:
	%FrozenSprite.visible = true
	is_frozen = true


func _on_frozen_area_exited() -> void:
	%FrozenSprite.visible = false
	is_frozen = false
