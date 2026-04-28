extends Node
class_name WorldGenerator

var noise = FastNoiseLite.new()
var cave_noise = FastNoiseLite.new()
var width = 1000
var height = 300
var tilemap: TileMap

func generate(world_tilemap: TileMap):
	tilemap = world_tilemap
	noise.noise_type = FastNoiseLite.TYPE_PERLIN
	noise.seed = randi()
	noise.frequency = 0.05
	
	cave_noise.noise_type = FastNoiseLite.TYPE_PERLIN
	cave_noise.seed = randi()
	cave_noise.frequency = 0.008
	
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
				
				if x % 10 == 0 and randf() < 0.4:
					generate_tree(x,y) 
	generate_sloping_tunnels()
	generate_all_ores()
	print("Мир сгенерирован!")

func generate_sloping_tunnels():
	var num_tunnels = randi_range(3, 6)
	
	for i in range(num_tunnels):
		var start_x = randi_range(20, width - 20)
		var start_y = find_ground_height(start_x) - 1
		var direction = 1 if randf() > 0.5 else -1
		var length = randi_range(60, 120)
		
		var current_x = float(start_x)
		var current_y = float(start_y)
		
		for step in range(length):
			current_x += direction * 0.8
			current_y = start_y + step / 3.5 + sin(step * 0.08) * 1.5
			
			var x_int = int(current_x)
			var y_int = int(current_y)
			
			if x_int > 1 and x_int < width - 2 and y_int > 0 and y_int < height - 5:
				for offset_y in range(-1, 2):
					for offset_x in range(-1, 2):
						tilemap.set_cell(0, Vector2i(x_int + offset_x, y_int + offset_y), -1)
			if randf() < 0.15:
				for offset_y in range(-2, 3):
					tilemap.set_cell(0, Vector2i(x_int, y_int + offset_y), -1)
			
			if step % 40 == 0 and step > 15 and randf() < 0.4:
				var room_x = int(current_x)
				var room_y = int(current_y) + 2
				for ox in range(-3, 4):
					for oy in range(-2, 3):
						var check_x = room_x + ox
						var check_y = room_y + oy
						if check_x > 0 and check_x < width and check_y > 0 and check_y < height - 5:
							if abs(ox) + abs(oy) < 5:
								tilemap.set_cell(0, Vector2i(check_x, check_y), -1)
			
			if current_x < 8 or current_x > width - 8:
				break
			if current_y > height - 25:
				break

func find_ground_height(x: int) -> int:
	for y in range(height):
		var cell = tilemap.get_cell_source_id(0, Vector2i(x, y))
		if cell != -1:
			return y
	return 50

func generate_all_ores():
	# Медь
	for i in range(30):
		var x = randi_range(10, width - 10)
		var y = randi_range(35, 45)
		var size = randi_range(2, 2)
		generate_ore_vein_by_id(3, x, y, size)
	# Железо
	for i in range(20):
		var x = randi_range(10, width - 10)
		var y = randi_range(55, 65)
		var size = randi_range(2, 2)
		generate_ore_vein_by_id(4, x, y, size)
	# Золото
	for i in range(10):
		var x = randi_range(10, width - 10)
		var y = randi_range(65, 75)
		var size = randi_range(2, 2)
		generate_ore_vein_by_id(5, x, y, size)

func generate_ore_vein_by_id(ore_id: int, center_x: int, center_y: int, size: int):
	print("Генерирую жилу в центре (", center_x, ",", center_y, ") размером ", size)
	var atlas_coords = Vector2i(-1, -1)
	match ore_id:
		3: atlas_coords = Vector2i(1, 2)  # медь
		4: atlas_coords = Vector2i(2, 2)  # железо
		5: atlas_coords = Vector2i(0, 2)  # золото
	if atlas_coords == Vector2i(-1, -1):
		return
	for ox in range(-size, size + 1):
		for oy in range(-size, size + 1):
			var dist = sqrt(ox*ox + oy*oy)
			if dist <= size:
				var x = center_x + ox
				var y = center_y + oy
				if x > 0 and x < width and y > 0 and y < height - 5:
					if tilemap.get_cell_atlas_coords(0, Vector2i(x, y)) == Vector2i(1, 0):
						tilemap.set_cell(0, Vector2i(x, y), 0, atlas_coords)

func generate_tree(x: int, ground_y: int):
	var _height = randi_range(5, 7)
	tilemap.set_cell(0, Vector2i(x, ground_y), 0, Vector2i(0, 1))
	for i in range(1, _height):
		tilemap.set_cell(0, Vector2i(x, ground_y - i), 0, Vector2i(1, 1))
	tilemap.set_cell(0, Vector2i(x, ground_y - _height), 0, Vector2i(2, 1))
