class_name Sink extends ContainerHolder 


enum SinkType {Dishes, Hands, Produce}
@export var type:SinkType

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super._ready()
	movable_item = false;

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	super._process(delta)

func add_food(f:Food):
	if held_item.is_empty():
		super.add_food(f);
		
func add_dish(d:BowlPlate):
	if held_item.is_empty():
		#Add food to list
		held_item.append(d);
	else:
		print("Cannot Add to Sink")

func wash_food():
	if held_item.size() == 1:
		var f:Food = held_item.get(0)
		if f.washable:
			f.washed = true
			f.food_wash()
			f.check_safe_to_eat()
			floor_debris = false
			container_wash()

func wash_hands(player: Chef_Player):
	player.hand_cleanliness = 1

func wash_dish():
	if held_item.size() == 1 and held_item[0] is BowlPlate:
		var dish := held_item[0] as BowlPlate
		dish.container_disinfect()
		floor_debris = false
		container_wash()

func remove_dish() -> BowlPlate:
	if held_item.size() == 1:
		var d:BowlPlate = held_item.get(0)
		held_item.remove_at(0);
		return d
	else:
		print("Cannot Remove from Sink (NULL VALUE GIVEN)")
		return null;

func remove_food() -> Food:
	if held_item.size() == 1:
		#Add food to list
		var f:Food = held_item.get(0)
		held_item.remove_at(0);
		return f
	else:
		print("Cannot Remove from Cutting Board (NULL VALUE GIVEN)")
		return null;
