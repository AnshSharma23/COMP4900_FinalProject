class_name CuttingBoard extends ContainerHolder

enum BoardType {RawMeat, CookedMeat, SeaMeat, BakeDairy, FruitVeg, RootsUnwashed, FreeFrom}
@export var type:BoardType

var ownedBy = null
var usedBy = null

func _ready() -> void:
	add_to_group("cutting_boards")
	initialize_type()
	super._ready()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if held_item.size() <= 0: movable_item = true
	super._process(delta)

func cut_food():
	if held_item.size() >= 1 and held_item[0] is Food:
		var f:Food = held_item.get(0)
		if not f.cut:
			f.food_cut();
			$CutSFX.pitch_scale = randf_range(0.95, 1.05)
			$CutSFX.play()
			return true
	return false

func cuttable_food() -> bool:
	if held_item.size() >= 1 and held_item[0] is Food:
		var f:Food = held_item.get(0)
		return !f.cut
	return false

func initialize_type():
	if type == BoardType.RawMeat:
		$ObjectSprite.modulate = Color.INDIAN_RED
	elif type == BoardType.CookedMeat:
		$ObjectSprite.modulate = Color.DARK_SALMON
	elif type == BoardType.SeaMeat:
		$ObjectSprite.modulate = Color.SKY_BLUE
	elif type == BoardType.BakeDairy:
		$ObjectSprite.modulate = Color.WHITE_SMOKE
	elif type == BoardType.FruitVeg:
		$ObjectSprite.modulate = Color.LIGHT_GREEN
	elif type == BoardType.RootsUnwashed:
		$ObjectSprite.modulate = Color.TAN
	elif type == BoardType.FreeFrom:
		$ObjectSprite.modulate = Color.MEDIUM_PURPLE
	else:
		$ObjectSprite.modulate = Color.BLACK

func AssignBoard(chef: Chef):
	if ownedBy != null:
		print("board owned by " + ownedBy.name + " stolen by " + chef.name)
	if ownedBy != chef && ownedBy != null:
		ownedBy.BoardStolen()
	ownedBy = chef

func UsingBoard(chef: Chef):
	usedBy = chef
	print("board locked to " + chef.name)

func DoneUsing():
	usedBy = null
	print("board free")
