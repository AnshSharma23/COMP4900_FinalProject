class_name Sharpener extends StaticBody2D

@onready var sprite: Sprite2D = $SharpenerSprite
@onready var interactionPoints = $InteractionPoints

# boilerplate
func _ready() -> void:
	pass

# boilerplate
func _process(_delta: float) -> void:
	pass

# Reset knife sharpness to max
func sharpen_knife(player: Chef) -> void:
	player.sharpness = 1.0
	$SharpenSFX.pitch_scale = randf_range(0.95, 1.05)
	$SharpenSFX.play()
	print("Knife Sharpened!")
