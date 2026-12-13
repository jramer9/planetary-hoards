extends CharacterBody2D

signal died

@export var max_health: int = 5 
var current_health: int
var speed = 100.0
var player: Node2D
var can_damage = true
var current_wave = 1 
var can_shoot = false 
var shoot_timer = null
@onready var hit_sound = %HitSound
@onready var death_sound = %DeathSound

const EXPLOSION_SCENE = preload("res://explosion.tscn")
const XP_GEM_SCENE = preload("res://xp_gem.tscn")
const ENEMY_BULLET_SCENE = preload("res://enemy_bullet.tscn")

func _ready():
	player = get_tree().get_first_node_in_group("player")
	speed = randf_range(80.0, 120.0)
	
	if not (name.contains("Boss") or max_health > 100):
		var wave_multiplier = pow(1.2, current_wave - 1)
		max_health = int(max_health * wave_multiplier)
	
	current_health = max_health
	
	# --- SHOOTING LOGIC ---
	if can_shoot:
		shoot_timer = Timer.new()
		shoot_timer.wait_time = randf_range(1.5, 2.5) # Randomize so they don't all shoot at once
		shoot_timer.timeout.connect(_on_shoot_timer_timeout)
		add_child(shoot_timer)
		shoot_timer.start()

func _physics_process(_delta):
	if player:
		var direction = global_position.direction_to(player.global_position)
		velocity = direction * speed
		move_and_slide()

		var collision_count = get_slide_collision_count()
		if collision_count > 0:
			for i in range(collision_count):
				var collision = get_slide_collision(i)
				if collision and collision.get_collider():
					var body = collision.get_collider()
					
					# Only deal damage if it's the player and NOT an enemy
					if body.is_in_group("player") and not body.is_in_group("enemies") and can_damage:
						can_damage = false
						if body.has_method("take_damage"):
							body.take_damage(1)
						
						# --- BOSS KNOCKBACK ---
						# If this is the boss, push it back hard so it doesn't get stuck
						if name.contains("Boss") or max_health > 100:
							var push_dir = body.global_position.direction_to(global_position)
							global_position += push_dir * 100 
						
						await get_tree().create_timer(1.0).timeout
						can_damage = true

func _on_shoot_timer_timeout():
	if player:
		var bullet = ENEMY_BULLET_SCENE.instantiate()
		bullet.global_position = global_position
		bullet.direction = global_position.direction_to(player.global_position)
		get_parent().add_child(bullet)

func take_damage(amount: int):
	current_health -= amount
	hit_sound.volume_db = -10
	hit_sound.play()
	if current_health <= 0:
		die()

func die():
	death_sound.reparent(get_parent())
	death_sound.play()
	death_sound.finished.connect(death_sound.queue_free)
	# Spawn explosion
	var explosion = EXPLOSION_SCENE.instantiate()
	explosion.global_position = global_position
	get_parent().add_child(explosion)
	
	# Chance to drop XP Gem
	if randf() < 0.75:
		var gem = XP_GEM_SCENE.instantiate()
		gem.global_position = global_position
		# Defer the gem so physics doesn't crash
		get_parent().call_deferred("add_child", gem)
		
	# Tell the game this enemy died (for Life Steal)
	died.emit()
	
	# Defer the deletion of the enemy
	call_deferred("queue_free")
