extends CharacterBody2D

var moveSpeed = 100
var gravity = 800
var jump_velocity = -300

@onready var camera = $Camera2D
var world_width = 200 * 16
var world_height = 100 * 16

@onready var tilemap = get_node("../TileMap")
@onready var block_manager = get_node("../BlockManager")

func _ready():
	camera.limit_left = 0
	camera.limit_right = world_width
	camera.limit_top = -500
	camera.limit_bottom = world_height
	camera.zoom = Vector2(2.2,2.2)
	
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 5.0

func _physics_process(delta):
	var derection = Input.get_axis("move_left","move_right")
	velocity.x = derection * moveSpeed
	
	if not is_on_floor():
		velocity.y += gravity * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
	
	move_and_slide()
	
	var half_player_width = 8
	var half_player_height = 8
	
	if position.x < half_player_width:
		position.x = half_player_width
		velocity.x = 0
		
	var world_right = 3200 - half_player_width
	if position.x > world_right:
		position.x = world_right
		velocity.x = 0
		
	if position.y < half_player_height:
		position.y = half_player_height
		velocity.y = 0
	
	var world_bottom = 1600
	if position.y > world_bottom:
		respawn()

func respawn():
	var spawn_position = find_spawn_position()
	if spawn_position != Vector2.ZERO:
		position = spawn_position
	else:
		position =Vector2(100, 100)
	
	velocity = Vector2.ZERO

func find_spawn_position():
	for x in range(200):
		for y in range(100):
			var source = tilemap.get_cell_source_id(0, Vector2i(x, y))
			if source != -1:
				var coords = tilemap.get_cell_atlas_coords(0, Vector2i(x, y))
				if coords == Vector2i(0, 0):
					return Vector2(x * 16, (y - 2) * 16)
	return Vector2.ZERO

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
