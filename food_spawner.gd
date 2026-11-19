class_name FoodSpawner extends StaticBody2D

@export var food_scene: PackedScene = preload("res://food.tscn")
@export var food_item: Food.Item = Food.Item.Chicken # default
@export var preview_texture: Texture2D

@onready var sprite: Sprite2D = $ContainerTexture
@onready var preview_sprite: Sprite2D = $PreviewSprite


# Called when the node enters the scene tree for the first time.
func _ready() -> void:

	# just to differentiate the container from other sprites
	if sprite:
		sprite.modulate = Color(0.8, 0.85, 0.9) 

	# for the food sprite in the center
	if preview_sprite and preview_texture:
		preview_sprite.z_index = 1 # ensure proper draw order
		preview_sprite.texture = preview_texture
		preview_sprite.scale = Vector2(3.2, 3.2)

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
