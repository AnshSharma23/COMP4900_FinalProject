extends Node2D

@onready var points = [
	$NorthPoint,
	$EastPoint,
	$SouthPoint,
	$WestPoint
]

var validPoints = []
var station

func _ready() -> void:
	for point in points:
		if point.visible == true:
			validPoints.append(point)

func GetClosestTarget(pos: Vector2):
	var distance: float = 1000000
	var closest: Vector2 = Vector2.ZERO
	var temp
	for point in validPoints:
		var newDist = pos.distance_to(point.global_position)
		if newDist < distance:
			distance = newDist
			closest = point.global_position
			temp = point.name
	print("selected " + temp)
	return closest

func GetRandomTarget():
	return validPoints.pick_random().global_position
		
		
func _on_area_2d_body_entered_north(body: Node2D) -> void:
	if body.is_in_group("chefs"):
		body.AtStation(station)
