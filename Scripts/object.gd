#@abstract
class_name usable_object extends Node2D

@export var salmonella = false
@export var e_coli = false
@export var floor_debris = false
@export var blood = false
@export var movable_item = true
@export var clean_level = 1
@export var object_name = "Nothing"

@export var washable = false

var container: ContainerHolder

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	salmonella = false
	e_coli = false
	floor_debris = false
	blood = false
	check_contaminated()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	check_contaminated()

func check_contaminated():
	$Contaminated/salmonella.visible = salmonella
	$Contaminated/e_coli.visible = e_coli
	$Contaminated/floor_debris.visible = floor_debris
	$Contaminated/blood.visible = blood

# Hides sprite and disables collision
func ghost():
	$CollisionShape2D.disabled = true
	$ObjectSprite.visible = false

# Shows sprite and enables collision
func unghost():
	$CollisionShape2D.disabled = false
	$ObjectSprite.visible = true

# Used for placing item on another item while still being visible
func visual_colission_emplace():
	scale = Vector2(0.5,0.5)
	position = Vector2(0,0.5)
	z_index = 1
	$CollisionShape2D.disabled = true

# Used when object is not placed on another object and in the world
func visual_colission_reset_to_world():
	scale = Vector2(1,1)
	z_index = 0
	$CollisionShape2D.disabled = false

# Used for item is held by the player
func visual_colission_held():
	position = Vector2(0,-16) # draw in front of the player sprite
	scale = Vector2(1,1)
	$CollisionShape2D.disabled = true
	
func is_contaminated():
	return salmonella or e_coli or floor_debris or blood
