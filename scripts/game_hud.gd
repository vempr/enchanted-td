extends CanvasLayer

signal preview_tower

@onready var towers_container: VBoxContainer = %TowersContainer
@onready var information_panel: Panel = %InformationPanel
var TowerCardScene := preload("res://scenes/hud/tower_card.tscn")
var TowerInformationScene := preload("res://scenes/hud/tower_information.tscn")
var main_menu := preload("res://scenes/main_menu.tscn")
var last_information_scene: Node2D
var tower_cards = []

var sped_up := false


func _ready() -> void:
	%ManaLabel.text = str(GLOBAL.PLAYER.mana)
	
	for tower_enum in GLOBAL.TOWER.values():
		var card = TowerCardScene.instantiate()
		card.tower = tower_enum
		card.tower_cost = GLOBAL.TOWER_COSTS[tower_enum]

		card.ready_tower.connect(_on_ready_tower)
		card.info_tower.connect(_on_info_tower)

		tower_cards.append(card)
		towers_container.add_child(card)


func _process(_delta: float) -> void:
	update_mana_count()
	%WaveLabel.text = "Wave " + str(GLOBAL.wave) + "/30"
	
	if Input.is_action_just_pressed("pause_game") && %GameWinPanel.visible == false:
		%PausePanel.visible = !%PausePanel.visible
		get_tree().paused = %PausePanel.visible


func _on_ready_tower(tower) -> void:
	preview_tower.emit(tower)


func _on_info_tower(tower) -> void:
	if last_information_scene == get_node("InformationPanel/" + GLOBAL.tower_name(tower)):
		last_information_scene.visible = !last_information_scene.visible
		information_panel.visible = !information_panel.visible
		return
	
	information_panel.visible = true
	if last_information_scene:
		last_information_scene.visible = false
	
	last_information_scene = get_node("InformationPanel/" + GLOBAL.tower_name(tower))
	last_information_scene.visible = true


func _on_hide_button_pressed() -> void:
	information_panel.visible = false


func _on_check_panel_visibility_button_toggled(toggled_on: bool) -> void:
	if toggled_on:
		%TowersPanel.visible = false
	else:
		%TowersPanel.visible = true


func update_mana_count() -> void:
	var mana = GLOBAL.PLAYER.mana
	%ManaLabel.text = str(snapped(mana, 0.1))
	
	for i in len(GLOBAL.TOWER_COSTS):
		if mana - GLOBAL.TOWER_COSTS[i] < 0:
			tower_cards[i].modulate.a = 0.5
			tower_cards[i].mouse_filter = 2
		else:
			tower_cards[i].modulate.a = 1.0
			tower_cards[i].mouse_filter = 0


func _on_game_tower_bought(_selected_tower) -> void:
	update_mana_count()


func _on_towers_update() -> void:
	update_mana_count()


func _on_enemies_update() -> void:
	if GLOBAL.PLAYER.health <= 0.0:
		Engine.time_scale = 1.0
		%HealthLabel.text = "You failed the siege.."
		%HealthProgressBar.value = 0.0
		
		%GameOverPanel.visible = true
		%GameOverPanel.modulate.a = 0.0
		var tween = create_tween()
		tween.tween_property(%GameOverPanel, "modulate:a", 1.0, 2.0)
		await tween.finished
		get_tree().paused = true
		return
	
	%HealthLabel.text = str(roundi(GLOBAL.PLAYER.health)) + " Health Remaining"
	%HealthProgressBar.value = GLOBAL.PLAYER.health
	update_mana_count()


func _on_speed_button_pressed() -> void:
	if sped_up:
		Engine.time_scale = 1.0
		%SpeedButton.text = "1x >>"
	else:
		Engine.time_scale = 2.0
		%SpeedButton.text = "2x >>"
	
	sped_up = !sped_up


func _on_try_again_button_pressed() -> void:
	GLOBAL.reset_game()
	await Fade.fade_out(0.5).finished
	get_tree().reload_current_scene()
	Fade.fade_in(0.5)


func _on_main_menu_button_pressed() -> void:
	GLOBAL.reset_game()
	await Fade.fade_out().finished
	get_tree().change_scene_to_packed(main_menu)
	Fade.fade_in()


func _on_continue_button_pressed() -> void:
	%PausePanel.visible = false
	get_tree().paused = false


func _on_show_skip_timer_timeout() -> void:
	if GLOBAL.wave == GLOBAL.MAX_WAVE:
		return
	%SkipRoundButton.visible = true


func _on_skip_round_button_pressed() -> void:
	%NextRoundTimer.start(0.001)
	%SkipRoundButton.visible = false


func _on_enemies_game_win() -> void:
	%DeadAudio.play()
	await get_tree().create_timer(0.5).timeout
	var win_screen = %GameWinPanel
	
	win_screen.modulate.a = 0.0
	win_screen.visible = true
	
	var tween = create_tween()
	tween.tween_property(win_screen, "modulate:a", 1.0, 2.0)
