extends CharacterBody2D

var moveSpeed = 100
var gravity = 800
var jump_velocity = -300



@onready var tilemap = get_node("../TileMap")
@onready var block_manager = get_node("../BlockManager")

func _physics_process(delta):
	var derection = Input.get_axis("move_left","move_right")
	velocity.x = derection * moveSpeed
	
	if not is_on_floor():
		velocity.y += gravity * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
	
	move_and_slide()

func _input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if block_manager:
			block_manager.break_block(get_global_mouse_position())

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		if block_manager:
			var inventory = get_node("/root/World/InventoryUI")
			if inventory:
				var block_id = inventory.get_current_block()
				block_manager.place_block(get_global_mouse_position(), block_id)
