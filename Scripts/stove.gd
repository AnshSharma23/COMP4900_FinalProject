class_name Stove extends ContainerHolder

const TEMP_INCREMENT_TIMER = 0.4
const TEMP_INCREMENT_AMOUNT = 0.5

const SURFACE_SALMONELLA_SAFE_TEMP = 74.0 # kills salmonella on the surface
const SURFACE_ECOLI_INSTANT_SAFE_TEMP = 71.0 # kills instanly
const SURFACE_ECOLI_CARRYOVER_SAFE_TEMP = 65.0 # kills within 3 minutes

const ROOM_TEMP := 20.0
const MAX_TEMP := 200.0
var temp = ROOM_TEMP

var ownedBy: Chef = null

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super._ready()
	if %StationManager != null:
		print(%StationManager.name)
		%StationManager.AddStove(self)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if held_item.size() == 1:
		cook_food()
	else:
		cool()
	burner_colour_temp_change()
	
	super._process(delta)

func cook_food():
	if held_item.size() == 1:
		if $DegreeChange.time_left <= 0 || $DegreeChange.is_stopped():
			var f:Food = held_item.get(0)
			f.food_increment_temp(TEMP_INCREMENT_AMOUNT)
			f.check_cooked_temps()
			raise_temp()
			if temp >= f.temp:
				$DegreeChange.start(TEMP_INCREMENT_TIMER/2)
			else:
				$DegreeChange.start(TEMP_INCREMENT_TIMER)
				
	if temp >= SURFACE_SALMONELLA_SAFE_TEMP:
		salmonella = false;
		for f in held_item:
			if f is usable_object:
				f.salmonella = false
	
	if temp >= SURFACE_ECOLI_INSTANT_SAFE_TEMP:
		e_coli = false;
		for f in held_item:
			if f is usable_object:
				f.e_coli = false

func cool():
	if held_item.is_empty() && temp > ROOM_TEMP && $DegreeChange.is_stopped():
		lower_temp()
		$DegreeChange.start(TEMP_INCREMENT_TIMER)

func raise_temp():
	temp += TEMP_INCREMENT_AMOUNT

func lower_temp():
	temp -= TEMP_INCREMENT_AMOUNT

func burner_colour_temp_change():
	$PanSprite.modulate = Color($PanSprite.modulate.r + 0.2 * (temp - ROOM_TEMP),
								$PanSprite.modulate.g, $PanSprite.modulate.b)
	
func AssignStove(chef: Chef):
	if ownedBy != null:
		print("stove owned by " + ownedBy.name + " stolen by " + chef.name)
	if ownedBy != chef && ownedBy != null:
		ownedBy.StoveStolen()
	ownedBy = chef
