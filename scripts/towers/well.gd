extends "res://scripts/tower.gd"

var WellAura := preload("res://scenes/towers/auras/well_aura.tscn")


func _ready() -> void:
	super()
	spawn_aura()


func spawn_aura() -> void:
	%WellAuraPathFollow2D.progress_ratio = randf()
	var aura = WellAura.instantiate()
	aura.modulate.a = 1.0
	
	%WellAuraPathFollow2D.add_child(aura)
	var tween = create_tween()
	tween.tween_property(aura, "modulate:a", 0.0, 1.5)
	await tween.finished
	
	aura.queue_free()


func _on_well_timer_timeout() -> void:
	GLOBAL.PLAYER.mana += upgrades[upgrade_level].mana_gen / 10.0
	update_hud.emit()


func _on_aura_timer_timeout() -> void:
	spawn_aura()
	%AuraTimer.start(2.0 + randf())
