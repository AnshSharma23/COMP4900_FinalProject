class_name Food extends usable_object

const FRIDGE_TEMP = 0
const CHICKEN_WHOLE_SAFE_TEMP = 74.0
const CHICKEN_CUT_SAFE_TEMP = 74.0
const BEEF_PORK_WHOLE_SAFE_TEMP = 71.0
const BEEF_PORK_CUT_SAFE_TEMP = 71.0 # Technically ground
const PASTA_SAFE_TEMP = 71.0 
const TOMATO_SAUCE_OPTIMAL_TEMP = 88.0
const BURN_TEMP = 180.0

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
		"raw_cut": preload("res://assets/pork_raw_cut.png"),
		"cooked_whole": preload("res://assets/pork_cooked_whole.png"),
		"cooked_cut": preload("res://assets/pork_cooked_cut.png"),
	},
	Item.Lettuce: {
		"raw_whole": preload("res://assets/lettuce_whole.png"),
		"raw_cut": preload("res://assets/lettuce_chopped.png"),
	},
	Item.Carrot: {
		"raw_whole": preload("res://assets/carrot_whole.png"),
		"raw_cut": preload("res://assets/carrot_cut.png"),
	},
	Item.Tomato: {
		"raw_whole": preload("res://assets/tomato_whole.png"),
		"cooked_whole": preload("res://assets/tomato_sauce.png"),
		"cooked_cut": preload("res://assets/tomato_sauce.png"),
	},
	Item.Cucumber: {
		"raw_whole": preload("res://assets/cucumber_whole.png"),
		"raw_cut": preload("res://assets/cucumber_cut.png"),
	},
	Item.Bread: {
		"raw_whole": preload("res://assets/bread_whole.png"),
	},
	Item.Pasta: {
		"raw_whole": preload("res://assets/pasta_dry.png"),
		"cooked_whole": preload("res://assets/pasta_cooked.png"),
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

var cuttable = false
var cookable = false

var cut = false
var visual_cooked = false
var cooked = false
var burnt = false
var washed = false

var temp = 0; #CELSIUS

#MIGHT KEEP, MIGHT NOT
var rest_timer = 3; #MINUTES
var rested = false

#var safe_to_eat = false

var ownedBy = null

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_to_group("foods")
	initialize_food()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	super._process(delta)
	check_safe_to_eat()

# Load texture based on the FOOD_TEXTURES const
func update_sprite() -> void:
	var variants: Dictionary = FOOD_TEXTURES.get(item, {})
	var chosen_texture: Texture2D = DEFAULT_TEXTURE
	var has_cut_art := false
	var has_cooked_art := false

	if visual_cooked and cut and variants.has("cooked_cut"):
		chosen_texture = variants["cooked_cut"]
		has_cut_art = true
		has_cooked_art = true
	elif visual_cooked and variants.has("cooked_whole"):
		chosen_texture = variants["cooked_whole"]
		has_cooked_art = true
	elif cut and variants.has("raw_cut"):
		chosen_texture = variants["raw_cut"]
		has_cut_art = true
	elif variants.has("raw_whole"):
		chosen_texture = variants["raw_whole"]

	$ObjectSprite.texture = chosen_texture
	$ObjectSprite/CUT.visible = cut and not has_cut_art
	$ObjectSprite/COOK.visible = visual_cooked and not has_cooked_art

func get_sprite() -> Texture2D:
	return $ObjectSprite.texture

func checked_washed():
	if clean_level >= 1:
		washed = true;
	else:
		washed = false

func check_safe_to_eat() -> bool:
	check_cooked_temps()
	check_bacteria()
	if item == Item.Chicken or item == Item.Beef or item == Item.Pork or item == Item.Pasta:
		if !is_contaminated() && cooked && !blood && !burnt:
			return true
			
	elif item == Item.Lettuce || item == Item.Bell_Pepper || item == Item.Carrot || item == Item.Tomato || item == Item.Cucumber:
		if !is_contaminated() && clean_level >= 1 && !floor_debris && !blood && !burnt:
			return true

	elif item == Item.Bread || item == Item.Tortilla || Item.Cheese || Item.Cream:
		if !is_contaminated() && !floor_debris && !blood && !burnt:
			return true
			
	return false

#CUT value functions
func food_cut():
	cut = true
	update_sprite()

func food_is_cut() ->bool:
	return cut

#CLEAN_LEVEL value functions
func food_wash():
	if washable:
		clean_level = 1
		washed = true
		floor_debris = false
		
func food_dirty(clean_input:float = 0):
	clean_level = clean_input
	washed = false
	floor_debris = true
	clean_level = 0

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

func check_cooked_temps():
	var was_cooked = visual_cooked # check if we should change the sprite IF THE OBJECT LOOKS COOKED (does NOT mean it is)
	
	if temp >= 55 && item != Item.Tomato:
		visual_cooked = true
	elif temp >= 70 && item == Item.Tomato:
		visual_cooked = true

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
	
	if temp > BURN_TEMP:
		burnt = true
		$ObjectSprite.modulate = Color(0.101, 0.057, 0.037)
	else:
		$ObjectSprite.modulate = Color(1.0, 1.0, 1.0)
	
	check_bacteria()
	
	if visual_cooked and not was_cooked:
		print("ABCDEFG")
		update_sprite()
	
func check_bacteria():
	if cut && temp >= CHICKEN_CUT_SAFE_TEMP:
		salmonella = false
		$Contaminated/salmonella.visible = false

	if !cut && temp >= CHICKEN_WHOLE_SAFE_TEMP:
		salmonella = false
		$Contaminated/salmonella.visible = false
		
	if cut && temp >= BEEF_PORK_CUT_SAFE_TEMP:
		e_coli = false
		$Contaminated/e_coli.visible = false

	if !cut && temp >= BEEF_PORK_WHOLE_SAFE_TEMP:
		e_coli = false
		$Contaminated/e_coli.visible = false

func initialize_food():
	cut = false
	cooked = false
	floor_debris = false
	temp = FRIDGE_TEMP
	$ObjectSprite/CUT.visible = false
	$ObjectSprite/COOK.visible = false
	$Contaminated/salmonella.visible = false
	$Contaminated/e_coli.visible = false
	$Contaminated/floor_debris.visible = false
	$Contaminated/blood.visible = false

	match item:
		Item.Chicken:
			food_type = FoodTypes.Meat
			washable = true
			cuttable = true
			cookable = true
			salmonella = true
			$Contaminated/salmonella.visible = true

		Item.Beef:
			food_type = FoodTypes.Meat
			washable = true
			cuttable = true
			cookable = true
			e_coli = true
			$Contaminated/e_coli.visible = true

		Item.Pork:
			food_type = FoodTypes.Meat
			washable = true
			cuttable = true
			cookable = true
			e_coli = true
			$Contaminated/e_coli.visible = true

		Item.Lettuce:
			food_type = FoodTypes.Vegetable
			washable = true
			cuttable = true
			cookable = false
			food_dirty()

		Item.Bell_Pepper:
			food_type = FoodTypes.Vegetable
			washable = true
			cuttable = true
			#cookable = true
			food_dirty()

		Item.Carrot:
			food_type = FoodTypes.Vegetable
			washable = true
			cuttable = true
			#cookable = true
			food_dirty()

		Item.Tomato:
			food_type = FoodTypes.Vegetable
			washable = true
			cuttable = true
			cookable = true
			food_dirty()

		Item.Cucumber:
			food_type = FoodTypes.Vegetable
			washable = true
			cuttable = true
			cookable = false
			food_dirty()

		Item.Bread:
			food_type = FoodTypes.Grain
			washable = false
			cuttable = true
			cookable = true
			cut = false
			clean_level = 1

		Item.Tortilla:
			food_type = FoodTypes.Grain
			washable = false
			cuttable = true
			cookable = true
			clean_level = 1

		Item.Pasta:
			food_type = FoodTypes.Grain
			washable = false
			cuttable = false
			cookable = true
			clean_level = 0

		Item.Cheese:
			food_type = FoodTypes.Dairy
			washable = false
			cuttable = true
			cookable = true
			clean_level = 1

		Item.Cream:
			food_type = FoodTypes.Dairy
			washable = false
			cuttable = false
			cookable = true
			clean_level = 1
	
	update_sprite()

func AssignItem(chef: Chef):
	if ownedBy != chef && ownedBy != null:
		ownedBy.ItemStolen(self)
	ownedBy = chef
