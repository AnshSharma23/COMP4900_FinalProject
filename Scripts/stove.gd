class_name Stove extends ContainerHolder

const SURFACE_SALMONELLA_SAFE_TEMP = 74.0 # kills salmonella on the surface
const SURFACE_ECOLI_INSTANT_SAFE_TEMP = 71.0 # kills instanly
const SURFACE_ECOLI_CARRYOVER_SAFE_TEMP = 65.0 # kills within 3 minutes

const TEMP_INCREMENT_TIMER := 0.5
const TEMP_INCREMENT_AMOUNT := 0.5
const ROOM_TEMP := 20.0
const MAX_TEMP := 200.0

var pan_temp = ROOM_TEMP
var ownedBy: Chef = null

func _ready() -> void:
	super._ready()
	var station_manager := get_tree().get_first_node_in_group("station_manager") as StationManager
	if station_manager != null:
		station_manager.AddStove(self)
	$PanSprite.self_modulate = Color(0.6, 0.6, 0.6) # init color, dull

func _process(delta: float) -> void:
	if held_item.size() == 1:
		cook_food()
	else:
		cool()
	check_burnoff_contam()
	super._process(delta)

# overriden method so the SFX plays
func add_item(i: usable_object):
	if super.add_item(i):
		$SimmerSFX.pitch_scale = randf_range(0.95, 1.05)
		$SimmerSFX.play()
		return true
	return false

func cook_food():
	if held_item.size() == 1:
		if $DegreeChange.time_left <= 0 || $DegreeChange.is_stopped():
			var f:Food = held_item.get(0)
			f.food_increment_temp(TEMP_INCREMENT_AMOUNT)
			f.check_cooked_temps()
			raise_temp()
			if pan_temp >= f.temp:
				$DegreeChange.start(TEMP_INCREMENT_TIMER / 2)
			else:
				$DegreeChange.start(TEMP_INCREMENT_TIMER)

func cool():
	if held_item.is_empty() && pan_temp > ROOM_TEMP && $DegreeChange.is_stopped():
		lower_temp()
		$DegreeChange.start(TEMP_INCREMENT_TIMER)

func raise_temp():
	pan_temp += TEMP_INCREMENT_AMOUNT
	if $PanSprite.self_modulate.r <= 3.0: # overbright HDR nonsense that somehow affects SDR
		$PanSprite.self_modulate.r += 0.08 * TEMP_INCREMENT_AMOUNT

func lower_temp():
	pan_temp -= TEMP_INCREMENT_AMOUNT
	if $PanSprite.self_modulate.r >= 0.6:
		$PanSprite.self_modulate.r -= 0.08 * TEMP_INCREMENT_AMOUNT

func check_burnoff_contam():
	if pan_temp >= SURFACE_SALMONELLA_SAFE_TEMP: # Salmonella Check
		salmonella = false;
		for f in held_item:
			if f is usable_object:
				f.salmonella = false
	if pan_temp >= SURFACE_ECOLI_INSTANT_SAFE_TEMP: # E.Coli Check
		e_coli = false;
		for f in held_item:
			if f is usable_object:
				f.e_coli = false

func AssignStove(chef: Chef):
	if ownedBy != null:
		print("stove owned by " + ownedBy.name + " stolen by " + chef.name)
	if ownedBy != chef && ownedBy != null:
		ownedBy.StoveStolen()
	ownedBy = chef
