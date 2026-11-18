class_name CuttingBoard extends ContainerHolder


enum BoardType {RawMeat, CookedMeat, SeaMeat, BakeDairy, FruitVeg, RootsUnwashed, FreeFrom}
@export var type:BoardType

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	initialize_type()
	
	super._ready()
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	check_contaminated()
	super._process(delta)
	pass

func add_food(f:Food):
	if held_item.is_empty():
		movable_item = false;
		super.add_food(f);
		
	else:
		print("Cannot Add to Cutting Board")

func cut_food():
	if held_item.size() == 1:
		var f:Food = held_item.get(0)
		f.food_cut();
	else:
		print("cannot cut")

func remove_food() -> Food:
	if held_item.size() == 1:
		#Add food to list
		var f:Food = held_item.get(0)
		held_item.remove_at(0);
		movable_item = true;
		return f
	else:
		print("Cannot Remove from Cutting Board (NULL VALUE GIVEN)")
		return null;

func initialize_type():
	if type == BoardType.RawMeat:
		$ObjectSprite/CuttingBoardSprite.modulate = Color.INDIAN_RED
	elif type == BoardType.CookedMeat:
		$ObjectSprite/CuttingBoardSprite.modulate = Color.DARK_SALMON
	elif type == BoardType.SeaMeat:
		$ObjectSprite/CuttingBoardSprite.modulate = Color.SKY_BLUE
	elif type == BoardType.BakeDairy:
		$ObjectSprite/CuttingBoardSprite.modulate = Color.WHITE_SMOKE
	elif type == BoardType.FruitVeg:
		$ObjectSprite/CuttingBoardSprite.modulate = Color.LIGHT_GREEN
	elif type == BoardType.RootsUnwashed:
		$ObjectSprite/CuttingBoardSprite.modulate = Color.TAN
	elif type == BoardType.FreeFrom:
		$ObjectSprite/CuttingBoardSprite.modulate = Color.MEDIUM_PURPLE
	else:
		$ObjectSprite/CuttingBoardSprite.modulate = Color.BLACK
