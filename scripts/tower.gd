extends Node2D

@export var tower: GLOBAL.TOWER
@export var show_hitbox := false

var upgrade_level := 0
var upgrades
var is_in_mouse_area := false


func _ready() -> void:
	%TowerArt.modulate.a = 0.5
	
	if position.y - 400 < 0:
		%TowerStats.position.y += 420
	
	upgrades = GLOBAL.TOWER_UPGRADES[tower]
	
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
	if upgrade_level != 2:
		if GLOBAL.PLAYER.mana > upgrades[upgrade_level + 1].cost:
			%DisabledButton.visible = false
			%BuyButton.visible = true
		else:
			%BuyButton.visible = false
			%DisabledButton.visible = true


func set_show_hitbox(b: bool) -> void:
	show_hitbox = b
	queue_redraw()


func _draw_hitbox_circle(radius: float) -> void:
	draw_circle(Vector2.ZERO, radius, "00c90096")
	draw_circle(Vector2.ZERO, radius, Color.GREEN, false)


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
				draw_circle(Vector2.ZERO, GLOBAL.RANGE_MULTIPLIER * upgrades[upgrade_level].range, "00c90096")
				draw_circle(Vector2.ZERO, GLOBAL.RANGE_MULTIPLIER * upgrades[upgrade_level].range, Color.GREEN, false)
			"buff":
				draw_circle(Vector2.ZERO, GLOBAL.RANGE_MULTIPLIER * upgrades[upgrade_level].effect_radius, "00c90096")
				draw_circle(Vector2.ZERO, GLOBAL.RANGE_MULTIPLIER * upgrades[upgrade_level].effect_radius, Color.GREEN, false)


func _on_buy_button_pressed() -> void:
	upgrade_level += 1
	if upgrade_level == 1:
		%UpgradeBar2.visible = true
	elif upgrade_level == 2:
		%UpgradeBar3.visible = true
	
	GLOBAL.PLAYER.mana -= upgrades[upgrade_level].cost
	%UpgradeBefore.text = GLOBAL.upgrade_stats_to_string(upgrades[upgrade_level])
	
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
		%TowerStats.visible = !%TowerStats.visible


func _on_hitbox_area_mouse_entered() -> void:
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)
	is_in_mouse_area = true
	queue_redraw()


func _on_hitbox_area_mouse_exited() -> void:
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	is_in_mouse_area = false
	queue_redraw()


func _on_hide_button_pressed() -> void:
	%TowerStats.visible = false
