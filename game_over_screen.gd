extends CanvasLayer

var final_wave = 1
var final_level = 0

@onready var stats_label = $Control/StatsLabel
@onready var retry_button = $Control/RetryButton
@onready var quit_button = $Control/QuitButton # Make sure this matches your node name exactly!

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	stats_label.text = "You reached Wave " + str(final_wave) + "\nLevel: " + str(final_level)
	
	# Hardcode the button connections (bypasses the Editor UI)
	retry_button.pressed.connect(_on_retry_pressed)
	quit_button.pressed.connect(_on_quit_pressed)

func _on_retry_pressed():
	get_tree().paused = false
	queue_free()
	get_tree().reload_current_scene()

func _on_quit_pressed():
	print("Quit button clicked!")
	
	get_tree().paused = false
	
	quit_button.disabled = true 
	
	get_tree().call_deferred("change_scene_to_file", "res://title_screen.tscn")
	
	queue_free()
