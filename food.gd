class_name Food extends usable_object

const FRIDGE_TEMP = 0
const CHICKEN_WHOLE_SAFE_TEMP = 74.0
const CHICKEN_CUT_SAFE_TEMP = 78.0
const BEEF_PORK_WHOLE_SAFE_TEMP = 63.0
const BEEF_PORK_CUT_SAFE_TEMP = 71.0 #Technically ground
const PASTA_SAFE_TEMP = 71.0 
const TOMATO_SAUCE_OPTIMAL_TEMP = 88.0

# For Loading Ed's Textures
const DEFAULT_TEXTURE = preload("res://assets/Apple.png")
const FOOD_TEXTURES := {
	Item.Chicken: {
		"raw_whole": preload("res://assets/chicken_raw_whole.png"),
		"raw_cut": preload("res://assets/chicken_raw_cut.png"),
		"cooked_whole": preload("res://assets/chicken_cooked_whole.png"),
		"cooked_cut": preload("res://assets/chicken_cooked_cut.png"),
	},
	Item.Beef: {
		"raw_whole": preload("res://assets/beef_raw_whole.png"),
	},
	Item.Pork: {
		"raw_whole": preload("res://assets/pork_raw_whole.png"),
	},
	Item.Lettuce: {
		"raw_whole": preload("res://assets/lettuce_whole.png"),
		"raw_cut": preload("res://assets/lettuce_chopped.png"),
	},
	Item.Carrot: {
		"raw_whole": preload("res://assets/carrot_whole.png"),
	},
	Item.Tomato: {
		"raw_whole": preload("res://assets/tomato_whole.png"),
	},
	Item.Cucumber: {
		"raw_whole": preload("res://assets/cucumber_whole.png"),
	},
	Item.Bread: {
		"raw_whole": preload("res://assets/bread_whole.png"),
	},
	Item.Pasta: {
		"raw_whole": preload("res://assets/pasta_dry.png"),
	},
	Item.Cheese: {
		"raw_whole": preload("res://assets/cheese_whole.png"),
		"raw_cut": preload("res://assets/cheese_cut.png"),
	},
}

enum FoodTypes {Vegetable, Dairy, Meat, Grain}

enum Item {Chicken, Beef, Pork, 
Lettuce, Bell_Pepper, Carrot, Tomato, Cucumber,
Bread, Tortilla, Pasta,
Cheese, Cream}

@export var item: Item
var food_type: FoodTypes

var washable = false
var cuttable = false
var cookable = false

var cut= false
var cooked = false
var washed = false

var temp = 0; #CELSIUS

#MIGHT KEEP, MIGHT NOT
var rest_timer = 3; #MINUTES
var rested = false

var safe_to_eat = false


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	initialize_food()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	check_safe_to_eat()

# Load texture based on the FOOD_TEXTURES const
func update_sprite() -> void:
	var variants: Dictionary = FOOD_TEXTURES.get(item, {})
	var chosen_texture: Texture2D = DEFAULT_TEXTURE
	var has_cut_art := false
	var has_cooked_art := false

	if cooked and cut and variants.has("cooked_cut"):
		chosen_texture = variants["cooked_cut"]
		has_cut_art = true
		has_cooked_art = true
	elif cooked and variants.has("cooked_whole"):
		chosen_texture = variants["cooked_whole"]
		has_cooked_art = true
	elif cut and variants.has("raw_cut"):
		chosen_texture = variants["raw_cut"]
		has_cut_art = true
	elif variants.has("raw_whole"):
		chosen_texture = variants["raw_whole"]

	$ObjectSprite.texture = chosen_texture
	$ObjectSprite/CUT.visible = cut and not has_cut_art
	$ObjectSprite/COOK.visible = cooked and not has_cooked_art

func checked_washed():
	if clean_level >= 1:
		washed = true;
	else:
		washed = false

func check_safe_to_eat():
	check_cooked_temps()
	check_bacteria()
	if item == Item.Chicken:
		if !contaminated && cooked:
			safe_to_eat = true
		else:
			safe_to_eat = false
		
	elif item == Item.Beef:
		if !contaminated && cooked:
			safe_to_eat = true
		else:
			safe_to_eat = false
			
	elif item == Item.Pork:
		if !contaminated  && cooked:
			safe_to_eat = true
		else:
			safe_to_eat = false
			
	elif item == Item.Lettuce || item == Item.Bell_Pepper || item == Item.Carrot || item == Item.Tomato || item == Item.Cucumber:
		if !contaminated && clean_level >= 1 && !floor_debris:
			safe_to_eat = true
		else:
			safe_to_eat = false
			
	elif item == Item.Bread || item == Item.Tortilla || Item.Cheese || Item.Cream:
		if !contaminated:
			safe_to_eat = true
		else:
			safe_to_eat = false
			
	elif item == Item.Pasta:
		if !contaminated && cooked:
			safe_to_eat = true
		else:
			safe_to_eat = false

func cross_salmonella():
	salmonella = true
	contaminated = true
	$ObjectSprite/Contaminated/salmonella.visible = true

func cross_ecoli():
	e_coli = true
	contaminated = true
	$ObjectSprite/Contaminated/e_coli.visible = true

func cross_floor_debris():
	contaminate_floor_debris()

func wash_cleanable() -> bool:
	if item == Item.Chicken || item == Item.Beef || item == Item.Pork || (salmonella || e_coli):
		return false
	else:
		return true

#CUT value functions
func food_cut():
	cut = true
	update_sprite()

func food_is_cut() ->bool:
	return cut

#CLEAN_LEVEL value functions
func food_wash():
	if wash_cleanable() && washable:
		clean_level = 1
		washed = true
		$ObjectSprite/Contaminated/floor_debris.visible = false
		floor_debris = false
		
func food_dirty(clean_input:float = 0):
	clean_level = clean_input
	washed = false

func food_is_clean() -> bool:
	return clean_level == 1 && washed

#TEMP value functions
func food_set_temp(temp_input: float):
	temp = temp_input
	check_cooked_temps()

func food_increment_temp(value = 0.1):
	food_set_temp(temp + value)
	check_cooked_temps()

func food_decrement_temp(value = 0.1):
	food_set_temp(temp - value)

func food_get_temp() -> float:
	return temp

#CONTAMINATED value functions
func food_contaminate():
	contaminated = true

func food_decontaminate():
	contaminated = false


func check_cooked_temps():
	var was_cooked = cooked # check if we should change the sprite

	if item == Item.Chicken && cut && temp >= CHICKEN_CUT_SAFE_TEMP:
		cooked = true
		
	elif item == Item.Chicken && !cut && temp >= CHICKEN_WHOLE_SAFE_TEMP:
		cooked = true
	
	elif (item == Item.Beef || item == Item.Pork) && cut && temp >= BEEF_PORK_CUT_SAFE_TEMP:
		cooked = true
	
	elif (item == Item.Beef || item == Item.Pork) && !cut && temp >= BEEF_PORK_WHOLE_SAFE_TEMP:
		cooked = true
	
	elif item == Item.Pasta && temp >= PASTA_SAFE_TEMP:
		cooked = true
	
	elif item == Item.Tomato && temp >= TOMATO_SAUCE_OPTIMAL_TEMP:
		cooked = true
	
	check_bacteria()
	
	if cooked and not was_cooked:
		update_sprite()
	
func check_bacteria():
	if cut && temp >= CHICKEN_CUT_SAFE_TEMP:
		salmonella = false
		$ObjectSprite/Contaminated/salmonella.visible = false

	if !cut && temp >= CHICKEN_WHOLE_SAFE_TEMP:
		salmonella = false
		$ObjectSprite/Contaminated/salmonella.visible = false
		
	if cut && temp >= BEEF_PORK_CUT_SAFE_TEMP:
		e_coli = false
		$ObjectSprite/Contaminated/e_coli.visible = false

	if !cut && temp >= BEEF_PORK_WHOLE_SAFE_TEMP:
		e_coli = false
		$ObjectSprite/Contaminated/e_coli.visible = false
	
	if !(salmonella || e_coli || floor_debris):
		contaminated = false


func initialize_food():
	cut = false
	cooked = false
	floor_debris = false
	temp = FRIDGE_TEMP
	$ObjectSprite/CUT.visible = false
	$ObjectSprite/COOK.visible = false
	$ObjectSprite/Contaminated/salmonella.visible = false
	$ObjectSprite/Contaminated/e_coli.visible = false
	$ObjectSprite/Contaminated/floor_debris.visible = false

	# switch case (just for good practice)
	match item:
		Item.Chicken:
			#washable = false
			cuttable = true
			cookable = true
			salmonella = true
			$ObjectSprite/Contaminated/salmonella.visible = true
			contaminated = true

		Item.Beef:
			#washable = false
			cuttable = true
			cookable = true
			e_coli = true
			$ObjectSprite/Contaminated/e_coli.visible = true
			contaminated = true

		Item.Pork:
			#washable = false
			cuttable = true
			cookable = true
			e_coli = true
			$ObjectSprite/Contaminated/e_coli.visible = true
			contaminated = true

		Item.Lettuce:
			washable = true
			cuttable = true
			cookable = false
			clean_level = 0
			washed = false
			contaminated = false

		Item.Bell_Pepper:
			washable = true
			cuttable = true
			#cookable = true
			clean_level = 0
			washed = false
			contaminated = false

		Item.Carrot:
			washable = true
			cuttable = true
			#cookable = true
			clean_level = 0
			washed = false
			contaminated = false

		Item.Tomato:
			washable = true
			cuttable = true
			cookable = true
			clean_level = 0
			washed = false
			contaminated = false

		Item.Cucumber:
			washable = true
			cuttable = true
			cookable = false
			clean_level = 0
			washed = false
			contaminated = false

		Item.Bread:
			washable = false
			cuttable = true
			cookable = true
			cut = false
			clean_level = 1
			contaminated = false

		Item.Tortilla:
			washable = false
			cuttable = true
			cookable = true
			clean_level = 1
			contaminated = false

		Item.Pasta:
			washable = false
			cuttable = false
			cookable = true
			clean_level = 0

		Item.Cheese:
			washable = false
			cuttable = true
			cookable = true
			clean_level = 1
			contaminated = false

		Item.Cream:
			washable = false
			cuttable = false
			cookable = true
			clean_level = 1
			contaminated = false
	
	update_sprite()
