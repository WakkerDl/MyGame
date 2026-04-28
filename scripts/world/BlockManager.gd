extends Node
class_name BlockManager

@export var tilemap: TileMap = null

func break_tree(tile_pos: Vector2i):
	var x = tile_pos.x
	var y = tile_pos.y
	var root_y = y
	for offset in range(-6, 6):
		var check_y = y + offset
		var coords = tilemap.get_cell_atlas_coords(0, Vector2i(x, check_y))
		if coords == Vector2i(0, 0):
			root_y = check_y
			break
	tilemap.set_cell(0, Vector2i(x, root_y), -1)
	
	for i in range(1, 10):
		var check_pos = Vector2i(x, root_y - i)
		var coords = tilemap.get_cell_atlas_coords(0, check_pos)
		if coords == Vector2i(2, 1) or coords == Vector2i(4, 1):
			tilemap.set_cell(0, check_pos, -1)

func break_block(mouse_pos: Vector2) -> bool:
	if tilemap == null:
		return false
	
	var tile_pos = tilemap.local_to_map(tilemap.to_local(mouse_pos))
	var source_id = tilemap.get_cell_source_id(0, tile_pos)
	
	if source_id != -1:
		var coords = tilemap.get_cell_atlas_coords(0, tile_pos)
		if coords == Vector2i(0, 1) or coords == Vector2i(1, 1) or coords == Vector2i(2, 1):
			break_tree(tile_pos)
			return true
		tilemap.set_cell(0, tile_pos, -1)
		
		if coords == Vector2i(3, 0):
			remove_light_from_block(tile_pos)
	
	return false

func place_block(mouse_pos: Vector2, block_id: int):
	if tilemap == null:
		return false
	
	var tile_pos = tilemap.local_to_map(tilemap.to_local(mouse_pos))
	
	if tilemap.get_cell_source_id(0, tile_pos) == -1:
		tilemap.set_cell(0, tile_pos, 0, Vector2i(block_id, 0))
		if block_id == 3:
			add_light_to_block(tile_pos)
		return true
	
	return false

func add_light_to_block(tile_pos: Vector2i):
	var light = PointLight2D.new()
	light.energy = 1
	light.color = Color(1, 0.6, 0.2)
	light.texture = create_light_texture()
	light.position = tilemap.to_global(tile_pos * 16) + Vector2(8, 8)
	
	light.set_texture_scale(12)
	
	tilemap.add_child(light)
	
	if not has_meta("lights"):
		set_meta("lights", {})
	var lights = get_meta("lights")
	lights[tile_pos] = light

func create_light_texture():
	var image = Image.create(32, 32, false, Image.FORMAT_RGBA8)
	image.fill(Color(1, 1, 1, 0))
	
	for x in range(32):
		for y in range(32):
			var dx = x - 16
			var dy = y - 16
			var dist = sqrt(dx*dx + dy*dy)
			if dist < 16:
				var alpha = 1.0 - (dist / 16.0)
				image.set_pixel(x, y, Color(1, 1, 1, alpha))
	var texture = ImageTexture.create_from_image(image)
	return texture

func remove_light_from_block(tile_pos: Vector2i):
	if has_meta("lights"):
		var lights = get_meta("lights")
		if lights.has(tile_pos):
			lights[tile_pos].queue_free()
			lights.erase(tile_pos)
