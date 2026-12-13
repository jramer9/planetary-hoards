extends CharacterBody2D

signal health_changed(new_health)
signal xp_changed(new_xp)


@export var speed: float = 500.0
var health = 3
var max_health = 3
var fire_rate = 0.5
var min_fire_rate = 0.1
var upgrade_scene = preload("res://upgrade_screen.tscn")
var current_xp = 0
var level = 0
var xp_to_next_level = 9
var current_upgrade_cost = 1.0
var upgrade_cost_multiplier = 1.5
var bullet_damage = 2
var xp_into_current_level = 0
var dodge_chance = 0.0
var crit_chance = 0.0
var crit_multiplier = 2.0
var max_shield = 0
var current_shield = 0
var life_steal = 0.0
var harvesting = 1

@onready var sprite = $PlayerWithPistol
@onready var shoot_timer = $ShootTimer
@onready var shield_bubble = %ShieldBubble
@onready var canvas_layer = %CanvasLayer
@onready var shoot_sound = %ShootSound
@onready var hurt_sound = %HurtSound

# Load the bullet scene so we can create copies of it
var bullet_scene = preload("res://laser_bullet.tscn")

func _ready():
	shoot_timer.timeout.connect(_on_shoot_timer_timeout)
	shoot_timer.start()
	shoot_timer.wait_time = fire_rate

	# Emit initial health so the UI updates at the start of the game
	health_changed.emit(health)
	
	if shield_bubble:
		shield_bubble.visible = false

func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * speed
	move_and_slide()

	var mouse_position = get_global_mouse_position()
	var look_direction = mouse_position - global_position
	var angle = look_direction.angle()
	
	sprite.rotation = angle + (-PI / 2)
	
	# Debug key to open upgrade screen
	if Input.is_action_just_pressed("debug_upgrade"):
		if not get_tree().root.has_node("UpgradeScreen"):
			var upgrade_ui = upgrade_scene.instantiate()
			upgrade_ui.name = "UpgradeScreen"
			get_tree().root.add_child(upgrade_ui)
			get_tree().paused = true

func _on_shoot_timer_timeout():
	var bullet = bullet_scene.instantiate()
	var mouse_pos = get_global_mouse_position()
	var angle_to_mouse = global_position.angle_to_point(mouse_pos)
	var spawn_distance = 150.0 
	
	bullet.global_position = global_position + Vector2.RIGHT.rotated(angle_to_mouse) * spawn_distance
	bullet.direction = Vector2.RIGHT.rotated(angle_to_mouse)
	shoot_sound.play()
	get_parent().add_child(bullet)
	bullet.damage = bullet_damage
	
	bullet.crit_chance = crit_chance
	bullet.crit_multiplier = crit_multiplier

func take_damage(amount):
	hurt_sound.play()
	if randf() < dodge_chance:
		var dodge_tween = create_tween()
		sprite.modulate = Color(0, 0.5, 1, 1)
		dodge_tween.tween_property(sprite, "modulate", Color(1, 1, 1, 1), 0.15)
		return
	
	if current_shield > 0:
		var damage_absorbed = min(amount, current_shield)
		current_shield -= damage_absorbed
		amount -= damage_absorbed
		
		var damage_tween = create_tween()
		sprite.modulate = Color(1, 0, 0, 1) # Flash red
		damage_tween.tween_property(sprite, "modulate", Color(1, 1, 1, 1), 0.15)
		
	if current_shield <= 0:
		current_shield = 0
		shield_bubble.visible = false
	
	if amount <= 0:
		return
		
	health -= amount
	health_changed.emit(health) # Tell the UI the health changed
	
	var tween = create_tween()
	sprite.modulate = Color(1, 0, 0, 1)
	tween.tween_property(sprite, "modulate", Color(1, 1, 1, 1), 0.15)
	
	if health <= 0:
		get_tree().current_scene.trigger_game_over()

func collect_xp(amount):
	current_xp += amount
	xp_into_current_level += amount
	xp_changed.emit(current_xp)
	
	# Check if we have enough TOTAL XP to reach the next level
	while xp_into_current_level >= xp_to_next_level:
		xp_into_current_level -= xp_to_next_level
		level += 1
		xp_to_next_level = ((level + 3) * (level + 3))

func upgrade_max_hp(amount):
	max_health += amount
	health += amount
	health_changed.emit(health)

func upgrade_fire_rate(amount):
	fire_rate = max(min_fire_rate, fire_rate - amount)
	
	shoot_timer.wait_time = fire_rate

func spend_xp(amount) -> bool:
	if current_xp >= amount:
		current_xp -= amount
		xp_into_current_level = max(0, xp_into_current_level - amount)
		xp_changed.emit(current_xp)
		return true
	else:
		return false

func increase_upgrade_cost():
	current_upgrade_cost *= upgrade_cost_multiplier

func upgrade_speed(amount):
	speed += amount

func upgrade_damage(amount):
	bullet_damage += amount

func upgrade_dodge(amount):
	dodge_chance = min(0.75, dodge_chance + amount)

func upgrade_crit_chance(amount):
	crit_chance = min(1.0, crit_chance + amount)

func upgrade_crit_damage(amount):
	crit_multiplier += amount

func upgrade_shield(amount):
	max_shield += amount
	current_shield = max_shield # Refill the shield immediately
	
	# Make the bubble visible
	if shield_bubble:
		shield_bubble.visible = true

func upgrade_life_steal(amount):
	life_steal += amount
	
func heal(amount):
	health = min(health + amount, max_health)
	health_changed.emit(health)

func upgrade_harvesting(amount):
	harvesting += amount

func get_xp_multiplier() -> int:
	return 1.0 + harvesting
