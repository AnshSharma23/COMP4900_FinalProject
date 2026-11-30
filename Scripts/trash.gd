class_name TrashCan extends StaticBody2D

@onready var sprite: Sprite2D = $TrashSprite
@onready var interactionPoints = $InteractionPoints

# boilerplate
func _ready() -> void:
	interactionPoints.station = self
	var station_manager := get_tree().get_first_node_in_group("station_manager") as StationManager
	if station_manager != null:
		station_manager.AddTrash(self)

# boilerplate
func _process(delta: float) -> void:
	pass

# Main functionality, disposes of food or all food on a plate
func dispose_held_item(held_item: Node2D) -> void:

	if held_item is BowlPlate:
		(held_item as BowlPlate).clear_plate()
	
	elif held_item is Food:
		held_item.queue_free()
