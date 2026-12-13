extends Area2D

var spin_speed = 2.0
var bob_speed = 5.0
var start_y = 0.0
var xp_value = 1
@onready var xp_sound = %XPSound

func _ready():
	start_y = global_position.y
	area_entered.connect(_on_area_entered)
	
	var player = get_tree().get_first_node_in_group("player")
	if player:
		xp_value = player.harvesting

func _process(delta):
	rotation += spin_speed * delta
	global_position.y = start_y + sin(Time.get_ticks_msec() / 1000.0 * bob_speed) * 5.0

func _on_area_entered(area):
	if area.get_parent().is_in_group("player"):
		if area.get_parent().has_method("collect_xp"):
			area.get_parent().collect_xp(xp_value)
		
		xp_sound.reparent(get_parent())
		xp_sound.play()
		xp_sound.finished.connect(xp_sound.queue_free)
		
		queue_free()
