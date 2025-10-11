extends "res://scripts/tower.gd"

var BeaconAura := preload("res://scenes/towers/auras/beacon_aura.tscn")


func _ready() -> void:
	super()
	spawn_aura()


func spawn_aura() -> void:
	%BeaconAuraPathFollow.progress_ratio = randf()
	var aura = BeaconAura.instantiate()
	aura.modulate.a = 1.0
	
	%BeaconAuraPathFollow.add_child(aura)
	var tween = create_tween()
	tween.tween_property(aura, "modulate:a", 0.0, 0.5)
	await tween.finished
	
	aura.queue_free()


func _on_aura_timer_timeout() -> void:
	spawn_aura()
	%AuraTimer.start(1.0 + randf())
