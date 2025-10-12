extends CanvasLayer

var MessageScene := preload("res://scenes/dialog_message.tscn")
var messages = {
	1: [
		{
			"character": "Orpheus",
			"message": "It is time, commander. The enemies stir once more. Rally the towers and ready the mana!"
		}
	],
	
	3: [
		{
			"character": "Heidi",
			"message": "Ooooh, winged ones! Don’t let those Eeples zip past—they hate fire and courage!"
		}
	],
	
	5: [
		{
			"character": "Orpheus",
			"message": "Beware the Icicles... shards of frozen mana that slow us. Keep your flames bright and steady."
		}
	],
	
	7: [
		{
			"character": "Heidi",
			"message": "So much ice, so little time! Good thing my acorns melt through anything with flair!"
		}
	],
	
	8: [
		{
			"character": "Orpheus",
			"message": "A Goliath approaches—massive, slow, unyielding. Focus your might, commander, and strike before it looms too large."
		}
	],
	
	10: [
		{
			"character": "Heidi",
			"message": "Phew! These big ones make me wish for double mana and enchanted coffee!"
		}
	],
	
	13: [
		{
			"character": "Orpheus",
			"message": "Hold steady. The tides grow strong, yet so do we. The battlefield hums with resolve."
		}
	],
	
	16: [
		{
			"character": "Heidi",
			"message": "More flying Eeples?! Ugh, someone get them a one-way trip to the void!"
		}
	],
	
	20: [
		{
			"character": "Orpheus",
			"message": "Your command has not gone unnoticed. The magic hums with life, singing your name."
		}
	],
	
	23: [
		{
			"character": "Heidi",
			"message": "Heh, they just keep coming! At least it’s never boring—like me!"
		}
	],
	
	25: [
		{
			"character": "Orpheus",
			"message": "The air trembles... I sense the void’s god approaching, twisting silence into fear."
		}
	],
	
	28: [
		{
			"character": "Heidi",
			"message": "Okay, okay... this is serious. I might stop joking—nah, let’s burn brighter!"
		}
	],
	
	30: [
		{
			"character": "O.L.I.V.E",
			"message": "Your resistance has amused me long enough. I am the end and the beginning."
		},
		{
			"character": "Orpheus",
			"message": "The Overlord of Looming Interdimensional Void Entities... O.L.I.V.E. itself. The ancient hunger awakens."
		},
		{
			"character": "Heidi",
			"message": "Let’s show that salad-brained overlord what towers can do—roots deep, mana blazing!"
		}
	]
}


var last_messages: Array[Panel] = []


func _on_dialog_timer_timeout() -> void:
	if messages.has(GLOBAL.wave):
		for msg in last_messages:
			if is_instance_valid(msg):
				msg.queue_free()
		last_messages.clear()
		
		if messages[GLOBAL.wave].size() == 1:
			var message_info = messages[GLOBAL.wave][0]
			var m = MessageScene.instantiate()
			
			m.character = message_info.character
			m.message = message_info.message
			m.total_messages_in_wave = 1
			m.message_i = 0
			
			%Messages.add_child(m)
			play_audio(message_info.character)
			return
		
		# there are 3 messages in last dialog
		for i in [0, 1, 2]:
			var message_info = messages[GLOBAL.wave][i]
			var m = MessageScene.instantiate()
			
			if i != 0:
				m.visible = false
			else:
				play_audio(message_info.character)
				
			m.character = message_info.character
			m.message = message_info.message
			m.total_messages_in_wave = 3
			m.message_i = i
			
			m.next_message.connect(_on_next_message)
			
			last_messages.append(m)
			%Messages.add_child(m)


func _on_next_message(next_message_i: int) -> void:
	if next_message_i > 2 || next_message_i >= last_messages.size():
		return
	
	if next_message_i - 1 >= 0 && next_message_i - 1 < last_messages.size():
		last_messages[next_message_i - 1].visible = false
	
	if next_message_i < last_messages.size():
		var next_message = last_messages[next_message_i]
		next_message.visible = true
		play_audio(next_message.character)


func _on_next_round_timer_timeout() -> void:
	if messages.has(GLOBAL.wave - 1) && GLOBAL.wave != GLOBAL.MAX_WAVE:
		for message in %Messages.get_children():
			message.fade_away()


func _on_skip_round_button_pressed() -> void:
	if messages.has(GLOBAL.wave - 1) && GLOBAL.wave != GLOBAL.MAX_WAVE:
		for message in %Messages.get_children():
			message.fade_away()


func play_audio(character: String) -> void:
	match character:
		"Heidi":
			%HeidiTalking.play()
		"Orpheus":
			%OrpheusTalking.play()
		"O.L.I.V.E":
			%OliveTalking.play()
