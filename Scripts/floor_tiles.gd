extends TileMapLayer

# Helper for the FriendlyChef AI to navigate via floor tiles

@export var blocking_layers: Array[TileMapLayer] = []

var extra_blocked_cells: Dictionary[Vector2i, bool] = {}

# TEMPORARY, needed for the "dedicated scene"-less objects
func set_extra_blocked_cells(cells: Array[Vector2i]) -> void:
	extra_blocked_cells.clear()
	for cell in cells:
		extra_blocked_cells[cell] = true
	notify_runtime_tile_data_update()

func is_cell_walkable(cell: Vector2i) -> bool:
	if get_cell_source_id(cell) == -1 or extra_blocked_cells.has(cell):
		return false
	for layer in blocking_layers:
		if layer != null and layer.get_cell_source_id(cell) != -1:
			return false
	return true

func _use_tile_data_runtime_update(coords: Vector2i) -> bool:
	if extra_blocked_cells.has(coords):
		return true
	for layer in blocking_layers:
		if layer != null and layer.get_cell_source_id(coords) != -1:
			return true
	return false

func _tile_data_runtime_update(_coords: Vector2i, tile_data: TileData) -> void:
	tile_data.set_navigation_polygon(0, null)
