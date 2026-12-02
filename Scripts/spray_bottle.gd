class_name SprayBottle extends usable_object

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	salmonella = false
	e_coli = false
	floor_debris = false
	blood = false
	clean_level = 1
	washable = false
