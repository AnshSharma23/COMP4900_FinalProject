class_name Stove extends ContainerHolder

const TEMP_INCREMENT_TIMER = 0.4
const TEMP_INCREMENT_AMOUNT = 0.5

const SURFACE_SALMONELLA_SAFE_TEMP = 74.0 #kills salmonella on the surface
const SURFACE_ECOLI_INSTANT_SAFE_TEMP = 71.0 #Kills instanly
const SURFACE_ECOLI_CARRYOVER_SAFE_TEMP = 65.0 #Kills within 3 minutes



const ROOM_TEMP = 20
const MAX_TEMP = 200
var temp = ROOM_TEMP

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	temp = ROOM_TEMP
	movable_item = false
	
	super._ready()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if held_item.size() == 1:
		cook_food()
	else:
		cool()
	burner_colour_temp_change()
	
	check_contaminated()
	super._process(delta)

func add_food(f:Food):
	if held_item.is_empty():
		check_contaminated()
		super.add_food(f);
		
	else:
		print("Cannot Add to specific burner")

func cook_food():
	if held_item.size() == 1:
		if $DegreeChange.time_left <= 0 || $DegreeChange.is_stopped():
			var f:Food = held_item.get(0)
			f.food_increment_temp(TEMP_INCREMENT_AMOUNT)
			f.check_cooked_temps()
			raise_temp()
			# print(temp) # commenting this out just to clear the messages a bit
			if temp >= f.temp:
				$DegreeChange.start(TEMP_INCREMENT_TIMER/2)
			else:
				$DegreeChange.start(TEMP_INCREMENT_TIMER)
		
	else:
		print("cannot add to the burner")

func remove_food() -> Food:
	if held_item.size() == 1:
		#Add food to list
		var f:Food = held_item.get(0)
		held_item.remove_at(0);
		return f
	else:
		print("Cannot Remove from stove burner (NULL VALUE GIVEN)")
		return null;

func cool():
	if held_item.is_empty() && temp > ROOM_TEMP && $DegreeChange.is_stopped():
		lower_temp()
		$DegreeChange.start(TEMP_INCREMENT_TIMER)

func raise_temp():
	temp += TEMP_INCREMENT_AMOUNT

func lower_temp():
	temp -= TEMP_INCREMENT_AMOUNT

func burner_colour_temp_change():
	$Burner.modulate = Color($Burner.modulate.r + (temp - ROOM_TEMP), $Burner.modulate.g, $Burner.modulate.b)

func check_contaminated():
	super.check_contaminated()
	if salmonella && temp >= SURFACE_SALMONELLA_SAFE_TEMP:
		salmonella = false;
		$ObjectSprite/Contaminated/salmonella.visible = false
	
	if e_coli && temp >= SURFACE_ECOLI_INSTANT_SAFE_TEMP:
		e_coli = false;
		$ObjectSprite/Contaminated/e_coli.visible = false
		
	if !(salmonella || e_coli):
		contaminated = false
	else:
		contaminated = true
		
#func initialize_type():
	#if type == BoardType.RawMeat:
		#$ObjectSprite/CuttingBoardSprite.modulate = Color.INDIAN_RED
	#elif type == BoardType.CookedMeat:
		#$ObjectSprite/CuttingBoardSprite.modulate = Color.DARK_SALMON
	#elif type == BoardType.SeaMeat:
		#$ObjectSprite/CuttingBoardSprite.modulate = Color.SKY_BLUE
	#elif type == BoardType.BakeDairy:
		#$ObjectSprite/CuttingBoardSprite.modulate = Color.WHITE_SMOKE
	#elif type == BoardType.FruitVeg:
		#$ObjectSprite/CuttingBoardSprite.modulate = Color.LIGHT_GREEN
	#elif type == BoardType.RootsUnwashed:
		#$ObjectSprite/CuttingBoardSprite.modulate = Color.TAN
	#elif type == BoardType.FreeFrom:
		#$ObjectSprite/CuttingBoardSprite.modulate = Color.MEDIUM_PURPLE
	#else:
		#$ObjectSprite/CuttingBoardSprite.modulate = Color.BLACK
