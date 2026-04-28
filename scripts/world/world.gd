extends Node2D

@onready var tilemap = $TileMap
@onready var generator = $WorldGenerator
@onready var player = $Player
@onready var world_env = $WorldEnvironment
@onready var darkness = $Darkness

var current_brightness = 1.0
var target_darkness = 1.0
var time_of_day = 0.0

func _process(delta):
	time_of_day += delta / 120
	if time_of_day >= 1.0:
		time_of_day -= 1.0
	
	var raw = (sin(time_of_day * PI * 2) + 1.0) / 2.0
	target_darkness = 0.2 + raw * 0.8
	
	current_brightness = lerp(current_brightness, target_darkness, 3.0 * delta)
	
	if darkness:
		darkness.color = Color(current_brightness, current_brightness, current_brightness, 1)
	
	update_lighting()
	update_sky_color()

func update_sky_color():
	var sky = $Sky
	if sky:
		var brightness = current_brightness
		sky.modulate = Color(brightness, brightness * 0.9, 1.0, 1)

func update_lighting():
	if world_env and world_env.environment:
		var color = Color(1, 1, 1).lerp(Color(0.3, 0.4, 0.8), 1.0 - current_brightness * 1.2)
		world_env.environment.ambient_light_color = color
		world_env.environment.ambient_light_energy = 0.5 + current_brightness * 0.8

func _ready():
	generator.generate(tilemap)
	place_player_on_ground()
	
	if world_env and world_env.environment:
		world_env.environment.ambient_light_energy = 1.0
		world_env.environment.ambient_light_color = Color(1, 1, 1)

func place_player_on_ground():
	for x in range(200):
		for y in range(100):
			var cell_pos = Vector2i(x, y)
			var source_id = tilemap.get_cell_source_id(0, cell_pos)
			if source_id != -1:
				var atlas_coords = tilemap.get_cell_atlas_coords(0, cell_pos)
				if atlas_coords == Vector2i(0, 0):
					player.position = Vector2(x * 16, (y - 2) * 16)
					return
