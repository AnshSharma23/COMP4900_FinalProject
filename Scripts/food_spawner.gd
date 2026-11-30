class_name FoodSpawner extends StaticBody2D

var food_scene: PackedScene = preload("res://Scenes/food.tscn")
const PANTRY_TEXTURE = preload("res://assets/pantry_unit.png")

@export var food_item: Food.Item = Food.Item.Chicken # default
@export var preview_texture: Texture2D

@onready var interactionPoints = $InteractionPoints

func _ready() -> void:

	# setup preview and storage (container) texture
	if (food_item == Food.Item.Tomato
		or food_item == Food.Item.Bread
		or food_item == Food.Item.Tortilla
		or food_item == Food.Item.Pasta
	):
		$ContainerTexture.texture = PANTRY_TEXTURE
	if preview_texture:
		$PreviewSprite.texture = preview_texture

	interactionPoints.station = self
	var station_manager := get_tree().get_first_node_in_group("station_manager") as StationManager
	if station_manager != null:
		station_manager.AddFridge(self)

# Main functionality, spawns food for the player
func spawn_food() -> Food:
	if food_scene:
		var new_food := food_scene.instantiate() as Food
		new_food.item = food_item
		return new_food
	return null # error prevention, should always be setup with an attached food scene

# boilerplate that might be necessary later
func _process(delta: float) -> void:
	pass
