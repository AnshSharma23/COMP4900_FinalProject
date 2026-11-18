#@abstract
class_name usable_object extends Node2D



@export var contaminated = false;
@export var salmonella = false
@export var e_coli = false
@export var movable_item = true;
@export var clean_level = 1;
@export var object_name = "Nothing";

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	contaminated = false;
	salmonella = false
	e_coli = false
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

#Used for placing item on another item while still being visible
func visual_colission_emplace():
	scale = Vector2(0.5,0.5)
	position = Vector2(0,0.5)
	$CollisionShape2D.disabled = true

#Used when object is not placed on another object and in the world
func visual_colission_reset_to_world():
	scale = Vector2(1,1)
	$CollisionShape2D.disabled = false

#Used for item is held by the player
func visual_colission_held():
	position = Vector2(0,-8)
	scale = Vector2(1,1)
	$CollisionShape2D.disabled = true
