class_name Sink extends ContainerHolder 


enum SinkType {Dishes, Hands, Produce}
@export var type:SinkType

var ownedBy = null

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super._ready()
	var station_manager := get_tree().get_first_node_in_group("station_manager") as StationManager
	if station_manager != null:
		station_manager.AddSink(self)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	super._process(delta)

func wash_food():
	if held_item.size() == 1:
		var f:Food = held_item.get(0)
		if f.food_type == Food.FoodTypes.Meat:
			for area in $ContaminationZone.get_overlapping_areas():
				if area.get_parent() is usable_object:
					var obj = area.get_parent()
					if f.salmonella: obj.salmonella = true
					if f.e_coli: obj.e_coli = true
				if area.get_parent().get_parent().get_parent() is Countertop:
					var countertop = area.get_parent().get_parent().get_parent()
					if f.salmonella: countertop.salmonella = true
					if f.e_coli: countertop.e_coli = true
			
		elif f.washable:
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
		
func AssignSink(chef: Chef):
	if ownedBy != null:
		print("stove owned by " + ownedBy.name + " stolen by " + chef.name)
	if ownedBy != chef && ownedBy != null:
		ownedBy.SinkStolen()
	ownedBy = chef
