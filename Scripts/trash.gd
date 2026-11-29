class_name TrashCan extends StaticBody2D

@onready var sprite: Sprite2D = $TrashSprite
@onready var interactionPoints = $InteractionPoints

# boilerplate
func _ready() -> void:
	if %StationManager != null:
		print(%StationManager.name)
		%StationManager.AddTrash(self)

# boilerplate
func _process(delta: float) -> void:
	pass

# Main functionality, disposes of food or all food on a plate
func dispose_held_item(held_item: Node2D) -> void:

	if held_item is BowlPlate:
		(held_item as BowlPlate).clear_plate()
	
	elif held_item is Food:
		held_item.queue_free()
