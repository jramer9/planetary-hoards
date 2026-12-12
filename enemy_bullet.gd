extends Area2D

var speed = 400.0
var direction = Vector2.ZERO
var damage = 1 # Enemy bullets do 1 damage
var can_hit = false

func _ready():
	body_entered.connect(_on_body_entered)
	# Automatically destroy the bullet after 3 seconds so they don't fly forever
	get_tree().create_timer(3.0).timeout.connect(queue_free)
	await get_tree().create_timer(0.1)
	can_hit = true

func _physics_process(delta):
	global_position += direction * speed * delta
	rotation = direction.angle()

func _on_body_entered(body):
	# If it hits the player
	if can_hit and body.is_in_group("player"):
		if body.has_method("take_damage"):
			body.take_damage(damage)
