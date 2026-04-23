extends Node
class_name BlockManager

@export var tilemap: TileMap = null

func break_block(mouse_pos: Vector2) -> bool:
	if tilemap == null:
		return false
	
	var tile_pos = tilemap.local_to_map(tilemap.to_local(mouse_pos))
	var source_id = tilemap.get_cell_source_id(0, tile_pos)
	
	if source_id != -1:
		tilemap.set_cell(0, tile_pos, -1)
		return true
	
	return false

func place_block(mouse_pos: Vector2, block_id: int) -> bool:
	if tilemap == null:
		return false
	var tile_pos = tilemap.local_to_map(tilemap.to_local(mouse_pos))
	
	if tilemap.get_cell_source_id(0, tile_pos) == -1:
		tilemap.set_cell(0, tile_pos, 0, Vector2i(block_id, 0))
		return true
	return false
