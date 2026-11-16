extends Node2D
class_name usable_object

@export var contaminated = false;
@export var movable_item = true;
@export var clean_level = 1;
@export var object_name = "Nothing";

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func pickup() -> bool:
	return true;

func drop() -> bool:
	return true;

#Hides sprite and disables collision
func ghost():
	$CollisionShape2D.disabled = true
	$ObjectSprite.visible = false

#Shows sprite and enables collision
func unghost():
	$CollisionShape2D.disabled = true
	$ObjectSprite.visible = false
