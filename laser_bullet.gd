extends Area2D

var speed = 800.0 # Bullets are fast!
var direction = Vector2.ZERO
var damage = 2
var crit_chance = 0.0
var crit_multiplier = 2.0

func _ready():
	# Automatically connect the collision signal
	body_entered.connect(_on_body_entered)

func _physics_process(delta):
	# Move the bullet in the direction it was fired
	global_position += direction * speed * delta
	rotation = direction.angle()

func _on_body_entered(body):
	if body.is_in_group("enemies"):
		if body.has_method("take_damage"):
			var final_damage = damage
			if randf() < crit_chance:
				final_damage = int(damage * crit_multiplier)
				print("CRIT! Dealt ", final_damage, " damage!")
				
			body.take_damage(final_damage)
		queue_free()
	
func _on_visible_on_screen_notifier_2d_screen_exited():
	queue_free()
