class_name Sharpener extends StaticBody2D

@onready var sprite: Sprite2D = $SharpenerSprite
@onready var interactionPoints = $InteractionPoints

# boilerplate
func _ready() -> void:
	pass

# boilerplate
func _process(delta: float) -> void:
	pass

# Main functionality, disposes of food or all food on a plate
func sharpen_knife(player: Chef) -> void:
	player.sharpness = 1
