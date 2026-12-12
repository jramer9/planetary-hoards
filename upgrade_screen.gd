extends CanvasLayer

signal next_wave_clicked
signal upgrade_selected(upgrade_name)

@onready var upgrade_1_label = %Upgrade1Label
@onready var upgrade_2_label = %Upgrade2Label
@onready var upgrade_3_label = %Upgrade3Label
@onready var upgrade_1 = %Upgrade1
@onready var upgrade_2 = %Upgrade2
@onready var upgrade_3 = %Upgrade3
@onready var main_node = get_tree().current_scene

# The full list of upgrades
var all_upgrades = [
	"Max HP", "Fire Rate", "Movement Speed",
	"Damage", "Dodge Chance", "Shield",
	"Life Steal", "Crit Chance", "Crit Damage", "Harvesting"
]

var chosen_upgrades = []

# We need a reference to the player to check their XP
@onready var player = get_tree().get_first_node_in_group("player")

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# Shuffle and pick 3
	all_upgrades.shuffle()
	chosen_upgrades = [all_upgrades[0], all_upgrades[1], all_upgrades[2]]
	
	update_ui()

# Helper function to update the labels with the text AND the cost
func update_ui():
	var cost_text = str(int(player.current_upgrade_cost)) + " XP"
	upgrade_1_label.text = chosen_upgrades[0] + " (" + cost_text + ")"
	upgrade_2_label.text = chosen_upgrades[1] + " (" + cost_text + ")"
	upgrade_3_label.text = chosen_upgrades[2] + " (" + cost_text + ")"
	
	var can_afford = player.current_xp >= int(player.current_upgrade_cost)
	upgrade_1.disabled = not can_afford
	upgrade_2.disabled = not can_afford
	upgrade_3.disabled = not can_afford
	
	if can_afford:
		upgrade_1.modulate = Color(1, 1, 1, 1)
		upgrade_2.modulate = Color(1, 1, 1, 1)
		upgrade_3.modulate = Color(1, 1, 1, 1)
	else:
		upgrade_1.modulate = Color(.5, .5, .5, 1)
		upgrade_2.modulate = Color(.5, .5, .5, 1)
		upgrade_3.modulate = Color(.5, .5, .5, 1)

# --- BUTTON FUNCTIONS ---

func _on_upgrade_1_pressed():
	try_buy_upgrade(0)

func _on_upgrade_2_pressed():
	try_buy_upgrade(1)

func _on_upgrade_3_pressed():
	try_buy_upgrade(2)

func try_buy_upgrade(slot_index):
	var upgrade_name = chosen_upgrades[slot_index]
	# Attempt to spend the XP
	if player.spend_xp(int(player.current_upgrade_cost)):
		# If successful, emit the signal to apply the upgrade
		upgrade_selected.emit(upgrade_name)
		
		# Increase the cost for the next purchase
		player.increase_upgrade_cost()
		
		var available_upgrades = all_upgrades.duplicate()
		for upgrade in chosen_upgrades:
			available_upgrades.erase(upgrade)
		if available_upgrades.size() > 0:
			chosen_upgrades[slot_index] = available_upgrades.pick_random()
		else:
			chosen_upgrades[slot_index] = all_upgrades.pick_random()
			
		update_ui() # Refresh the labels to show the new cost
		
		if main_node:
			main_node.update_ui()

func _on_next_wave_pressed():
	next_wave_clicked.emit()
	queue_free()
