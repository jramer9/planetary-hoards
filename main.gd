extends Node

@onready var spawn_timer = $SpawnTimer
@onready var player = $Player
@onready var wave_timer = %WaveTimer
@onready var wave_timer_label = %WaveTimerLabel
@onready var health_label = %HealthLabel
@onready var xp_label = %XPLabel

const SPIDER_SCENE = preload("res://Enemies/Spider/Spider.tscn")
const SLIME_SCENE = preload("res://Enemies/Slime/Slime.tscn")
const ALIEN_1_SCENE = preload("res://Enemies/Alien_1/alien_1.tscn")
const ALIEN_2_SCENE = preload("res://Enemies/Alien_2/alien_2.tscn")
const ALIEN_3_SCENE = preload("res://Enemies/Alien_3/alien_3.tscn")
const ALIEN_4_SCENE = preload("res://Enemies/Alien_4/alien_4.tscn")
const UPGRADE_SCREEN = preload("res://upgrade_screen.tscn")
const BOSS_SCENE = preload("res://Enemies/Boss/boss.tscn")

var wave_durations = [20, 25, 30, 35, 40, 45, 50, 55, 60, 60, 60, 60, 60, 60, 60, 60, 60, 60, 60, 90]
var current_wave = 0

func _ready():
	wave_timer.timeout.connect(_on_wave_timer_timeout)
	
	player.health_changed.connect(_on_player_health_changed)
	health_label.text = "HP: " + str(player.health) +  "/" + str(player.max_health)
	
	start_next_wave()

func start_next_wave():
	var duration = wave_durations[current_wave]
	wave_timer.wait_time = duration
	wave_timer.start()
	
	var new_spawn_time = max(0.3, 2.5 - (current_wave * 0.05))
	spawn_timer.wait_time = new_spawn_time
	
	spawn_timer.start()
	
	if current_wave == 19:
		spawn_boss()

func _on_wave_timer_timeout():
	spawn_timer.stop()
	wave_timer.stop()
	
	if current_wave == 19:
		trigger_victory()
		return
		
	for child in get_children():
		if child.is_in_group("enemies") or child.is_in_group("bullets"):
			child.queue_free()
	
	player.hide()
	
	var upgrade_ui = UPGRADE_SCREEN.instantiate()
	upgrade_ui.name = "UpgradeScreen"
	upgrade_ui.next_wave_clicked.connect(_on_next_wave_button_pressed)
	upgrade_ui.upgrade_selected.connect(_on_upgrade_selected)
	get_tree().root.add_child(upgrade_ui)
	get_tree().paused = true

func _on_next_wave_button_pressed():
	get_tree().paused = false
	player.show()
	current_wave += 1
	start_next_wave()
	
func _on_spawn_timer_timeout():
	var enemy_scene = [SLIME_SCENE, SPIDER_SCENE, ALIEN_1_SCENE, ALIEN_2_SCENE, ALIEN_3_SCENE, ALIEN_4_SCENE].pick_random()
	var enemy = enemy_scene.instantiate()
	var random_x = randf_range(0, 1000)
	enemy.global_position = Vector2(random_x, player.global_position.y + 500)
	
	enemy.current_wave = current_wave + 1
	
	if enemy_scene in [ALIEN_1_SCENE, ALIEN_2_SCENE, ALIEN_3_SCENE, ALIEN_4_SCENE]:
		enemy.can_shoot = true
	
	enemy.died.connect(_on_enemy_died)
	
	add_child(enemy)

func _process(_delta):
	if wave_timer.time_left > 0:
		var time_left = int(wave_timer.time_left)
		wave_timer_label.text = "Wave " + str(current_wave + 1) + " | " + str(time_left) + "s"
		
	xp_label.text = "Level: " + str(player.level) + " | XP: " + str(player.xp_into_current_level) + "/" + str(player.xp_to_next_level)
	
	update_ui()

func _on_player_health_changed(new_health):
	health_label.text = "HP: " + str(new_health) + "/" + str(player.max_health)

func _on_enemy_died():
	if player.life_steal > 0:
		var heal_amount= int(player.life_steal)
		if heal_amount > 0:
			player.heal(heal_amount)

func _on_upgrade_selected(upgrade_name):
	match upgrade_name:
		"Max HP":
			player.upgrade_max_hp(1)
		"Fire Rate":
			player.upgrade_fire_rate(0.05)
		"Movement Speed":
			player.upgrade_speed(25.0)
		"Damage":
			player.upgrade_damage(1)
		"Dodge Chance":
			player.upgrade_dodge(0.05)
		"Crit Chance":
			player.upgrade_crit_chance(0.1)
		"Crit Damage":
			player.upgrade_crit_damage(0.5)
		"Shield":
			player.upgrade_shield(5)
		"Life Steal":
			player.upgrade_life_steal(1)
		"Harvesting":
			player.upgrade_harvesting(1)

func update_ui():
	xp_label.text = "Level: " + str(player.level) + " | XP: " + str(player.xp_into_current_level) + "/" + str(player.xp_to_next_level)
	health_label.text = "HP: " + str(player.health) + "/" + str(player.max_health)

func trigger_game_over():
	get_tree().paused = true
	
	var game_over_scene = preload("res://game_over_screen.tscn")
	var game_over_ui = game_over_scene.instantiate()
	
	game_over_ui.final_wave = current_wave + 1
	game_over_ui.final_level = player.level
	
	get_tree().root.add_child(game_over_ui)

func spawn_boss():
	var boss = BOSS_SCENE.instantiate()
	boss.global_position = player.global_position + Vector2(0, -500) 
	boss.current_wave = 20
	boss.died.connect(_on_boss_died)
	add_child(boss)

func _on_boss_died():
	print("Boss defeated!")
	spawn_timer.stop()
	wave_timer.stop()
	trigger_victory()

func trigger_victory():
	get_tree().paused = true
	
	# Hide the main game scene
	for child in get_children():
		if child is CanvasItem:
			child.hide()
			
	var victory_scene = preload("res://victory_screen.tscn")
	var victory_ui = victory_scene.instantiate()
	get_tree().root.add_child(victory_ui)

func _unhandled_input(event):
	# DEBUG: Press 'N' to instantly end the current wave
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_N:
			print("DEBUG: Skipping to next wave!")
			wave_timer.stop()
			_on_wave_timer_timeout()
