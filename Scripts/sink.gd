class_name Sink extends ContainerHolder 

const SINK_CLEAN_TEXTURE := preload("res://assets/sink_clean.png")
const SINK_RUNNING_TEXTURE := preload("res://assets/sink_running.png")
const RUNNING_DURATION := 1.0

enum SinkType {Dishes, Hands, Produce}
@export var type:SinkType

var ownedBy = null
var _running_timer: float = 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super._ready()
	var station_manager := get_tree().get_first_node_in_group("station_manager") as StationManager
	if station_manager != null:
		station_manager.AddSink(self)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	super._process(delta)
	if _running_timer > 0.0:
		_running_timer -= delta
		if _running_timer <= 0.0:
			$ObjectSprite.texture = SINK_CLEAN_TEXTURE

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
			$WashSFX.pitch_scale = randf_range(0.95, 1.05)
			$WashSFX.play()
			_trigger_running_visual()
			container_wash()

func wash_hands(player: Chef_Player):
	player.hand_cleanliness = 1
	floor_debris = false
	player.hands_floor_debris = false
	$WashHandsSFX.pitch_scale = randf_range(0.95, 1.05)
	$WashHandsSFX.play()
	_trigger_running_visual()

func wash_dish():
	if held_item.size() == 1 and held_item[0] is BowlPlate:
		var dish := held_item[0] as BowlPlate
		dish.container_disinfect()
		floor_debris = false
		$WashSFX.pitch_scale = randf_range(0.95, 1.05)
		$WashSFX.play()
		_trigger_running_visual()
		container_wash()

func _trigger_running_visual() -> void:
	$ObjectSprite.texture = SINK_RUNNING_TEXTURE
	_running_timer = RUNNING_DURATION

func AssignSink(chef: Chef):
	if ownedBy != null:
		print("stove owned by " + ownedBy.name + " stolen by " + chef.name)
	if ownedBy != chef && ownedBy != null:
		ownedBy.SinkStolen()
	ownedBy = chef
