extends Node2D

var tower: GLOBAL.TOWER
var upgrade_level := 0
var upgrades
var is_in_mouse_area := false


func _ready() -> void:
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


func _draw() -> void:
	if is_in_mouse_area:
		match upgrades[upgrade_level].type:
			"damage":
				draw_circle(Vector2.ZERO, GLOBAL.RANGE_MULTIPLIER * upgrades[upgrade_level].range, "00c90096")
				draw_circle(Vector2.ZERO, GLOBAL.RANGE_MULTIPLIER * upgrades[upgrade_level].range, Color.GREEN, false)
			"buff":
				draw_circle(Vector2.ZERO, GLOBAL.RANGE_MULTIPLIER * upgrades[upgrade_level].effect_radius, "00c90096")
				draw_circle(Vector2.ZERO, GLOBAL.RANGE_MULTIPLIER * upgrades[upgrade_level].range, Color.GREEN, false)


func _on_buy_button_pressed() -> void:
	upgrade_level += 1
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
