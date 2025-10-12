extends Panel

signal next_message(next_message_i: int)

@export var character: String
@export var message: String
@export var total_messages_in_wave: int
@export var message_i: int


func _ready() -> void:
	%Name.text = character
	%Message.text = message
	
	match character:
		"Heidi":
			%HeidiSprite.visible = true
		"Orpheus":
			%OrpheusSprite.visible = true
		"O.L.I.V.E":
			%OliveSprite.visible = true
	
	if total_messages_in_wave == 1 || message_i == 0:
		modulate.a = 0.0
		var tween = create_tween()
		tween.tween_property(self, "modulate:a", 1.0, 0.1)


func _on_button_pressed() -> void:
	next_message.emit(message_i + 1)
	if message_i + 1 == total_messages_in_wave:
		fade_away()


func fade_away() -> void:
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.3)
	await tween.finished
	queue_free()
