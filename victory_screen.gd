extends CanvasLayer

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	# You can set a stats label here if you want

func _on_retry_button_pressed():
	get_tree().paused = false
	queue_free()
	get_tree().change_scene_to_file("res://main.tscn")

func _on_quit_button_pressed():
	get_tree().paused = false
	queue_free()
	get_tree().change_scene_to_file("res://title_screen.tscn")
