extends Node2D

@onready var points = [
	$NorthPoint,
	$EastPoint,
	$SouthPoint,
	$WestPoint
]

const DIRECTIONS: Array[Vector2i] = [
	Vector2i.UP,
	Vector2i.RIGHT,
	Vector2i.DOWN,
	Vector2i.LEFT
]

var validPoints = []
var station

func _ready() -> void:
	for point in points:
		if point.visible == true:
			validPoints.append(point)

# Don't put interaction points in unreachable areas
func compute_valid_points(floor_tiles: TileMapLayer) -> void:
	validPoints.clear()
	var origin_pos: Vector2 = station.global_position if station is Node2D else global_position
	var cell := floor_tiles.local_to_map(floor_tiles.to_local(origin_pos))
	for i in range(points.size()):
		var point: Node2D = points[i]
		var neighbor := cell + DIRECTIONS[i]
		var walkable: bool = floor_tiles.is_cell_walkable(neighbor)
		point.visible = walkable
		if walkable:
			point.global_position = floor_tiles.to_global(floor_tiles.map_to_local(neighbor))
			validPoints.append(point)

func GetClosestTarget(pos: Vector2):
	if validPoints.is_empty(): # error handler
		push_warning("No valid interaction points on " + str(get_parent().name))
		return global_position
	var distance: float = INF
	var closest: Vector2 = validPoints[0].global_position
	var temp: String = validPoints[0].name
	for point in validPoints:
		var newDist = pos.distance_to(point.global_position)
		if newDist < distance:
			distance = newDist
			closest = point.global_position
			temp = point.name
	print("selected " + temp)
	return closest

func GetRandomTarget():
	if validPoints.is_empty():
		return global_position
	return validPoints.pick_random().global_position
		
func _on_area_2d_body_entered_north(body: Node2D) -> void:
	if body.is_in_group("chefs"):
		body.AtStation(station)
