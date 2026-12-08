class_name FoodSpawner extends StaticBody2D

var food_scene: PackedScene = preload("res://Scenes/food.tscn")
const PANTRY_TEXTURE = preload("res://assets/pantry_unit.png")

@export var food_item: Food.Item = Food.Item.Chicken # default
@export var preview_texture: Texture2D

@onready var interactionPoints = $InteractionPoints
@onready var food_label = $FoodName
var players_in_range: int = 0


# General spawner setup
func _ready() -> void:
	# setup the preview & container texture
	if (food_item == Food.Item.Tomato
		or food_item == Food.Item.Bread
		or food_item == Food.Item.Tortilla
		or food_item == Food.Item.Pasta
	):
		$ContainerTexture.texture = PANTRY_TEXTURE
	if preview_texture:
		$PreviewSprite.texture = preview_texture

	# initialize food label, appears when you are in range of the food spawner
	# this addition is based on eval session, players had trouble distinguishing the food sprites (e.g. chicken & beef)
	food_label.visible = false
	_init_food_label()

	interactionPoints.station = self
	var station_manager := get_tree().get_first_node_in_group("station_manager") as StationManager
	if station_manager != null:
		station_manager.AddFridge(self)


# boilerplate that might be necessary later
func _process(_delta: float) -> void:
	pass


# Main functionality, spawns food for the player
func spawn_food() -> Food:
	if food_scene:
		var new_food := food_scene.instantiate() as Food
		new_food.item = food_item
		return new_food
	return null # error prevention, should always be setup with an attached food scene


# Helper for making sure the food label accurately describes the food
func _init_food_label() -> void:
	var key = Food.Item.find_key(food_item)
	if key != null:
		food_label.text = str(key).replace("_", " ")
	else: 
		food_label.text = "ERR: Bad Food Label"


# signal for a Node2D entering ShowTooltipArea
func _on_tooltip_zone_entered(body: Node2D) -> void:
	if body is Chef_Player:
		players_in_range += 1
		$FoodName.visible = true


func _on_tooltip_zone_exited(body: Node2D) -> void:
	if body is Chef_Player:
		players_in_range = max(0, players_in_range - 1)
		$FoodName.visible = players_in_range > 0
