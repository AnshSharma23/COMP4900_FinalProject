class_name FirstAid extends StaticBody2D

@onready var sprite: Sprite2D = $FirstAidSprite
@onready var interactionPoints = $InteractionPoints

# boilerplate
func _ready() -> void:
	pass

# boilerplate
func _process(delta: float) -> void:
	pass

# Main functionality, disposes of food or all food on a plate
func heal(player: Chef_Player) -> void:
	player.bleeding = false
	player.hands_blood = false
	$FirstAidSFX.play()
