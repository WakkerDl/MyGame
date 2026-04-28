extends CanvasLayer

var current_slot = 0
var blocks = [0, 1, 2, 3]

@onready var slots = [$Slot1, $Slot2, $Slot3, $Slot4]

func _ready():
	update_selection()
	
	for slot in slots:
		var style = StyleBoxFlat.new()
		style.bg_color = Color(0.2, 0.2, 0.2, 1)
		slot.add_theme_stylebox_override("panel", style)
	print("Выбран слот: ", current_slot, " блок: ", blocks[current_slot])

func _input(event):
	if event.is_action_pressed("slot1"):
		current_slot = 0
		update_selection()
	if event.is_action_pressed("slot2"):
		current_slot = 1
		update_selection()
	if event.is_action_pressed("slot3"):
		current_slot = 2
		update_selection()
	if event.is_action_pressed("slot4"):
		current_slot = 3
		update_selection()
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			current_slot = (current_slot - 1 + 4) % 4
			update_selection()
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			current_slot = (current_slot + 1) % 4
			update_selection()

func update_selection():
	for i in range(slots.size()):
		if i == current_slot:
			slots[i].modulate = Color(1, 1, 1, 1)
		else:
			slots[i].modulate = Color(0.5, 0.5, 0.5, 1)

func get_current_block():
	return blocks[current_slot]
