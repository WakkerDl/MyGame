extends Node
class_name WorldGenerator

var noise = FastNoiseLite.new()
var width = 200
var height = 100

func generate(world_tilemap: TileMap):
	noise.noise_type = FastNoiseLite.TYPE_PERLIN
	noise.seed = randi()
	noise.frequency = 0.05
	
	world_tilemap.clear()
	
	for x in range(width):
		var ground_height = int(noise.get_noise_1d(x) * 20 + 50)
		
		for y in range(height):
			if y > ground_height + 5:
				world_tilemap.set_cell(0, Vector2i(x, y), 0, Vector2i(1, 0))
			elif y > ground_height:
				world_tilemap.set_cell(0, Vector2i(x, y), 0, Vector2i(2, 0))
			elif y == ground_height:
				world_tilemap.set_cell(0, Vector2i(x, y), 0, Vector2i(0, 0)) 
	print("Мир сгенерирован!")
