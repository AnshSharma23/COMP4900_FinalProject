class_name Sink extends ContainerHolder 


enum SinkType {Dishes, Hands, Produce}
@export var type:SinkType

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super._ready()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	super._process(delta)

func wash_food():
	if held_item.size() == 1:
		var f:Food = held_item.get(0)
		if f.washable:
			f.washed = true
			f.food_wash()
			f.check_safe_to_eat()
			floor_debris = false
			salmonella = false
			e_coli = false
			container_wash()

func wash_hands(player: Chef_Player):
	player.hand_cleanliness = 1

func wash_dish():
	if held_item.size() == 1 and held_item[0] is BowlPlate:
		var dish := held_item[0] as BowlPlate
		dish.container_disinfect()
		floor_debris = false
		container_wash()
