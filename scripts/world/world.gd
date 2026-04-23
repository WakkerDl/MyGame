extends Node2D

@onready var tilemap = $TileMap
@onready var generator = $WorldGenerator
@onready var player = $Player

func _ready():
	generator.generate(tilemap)
	place_player_on_ground()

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
