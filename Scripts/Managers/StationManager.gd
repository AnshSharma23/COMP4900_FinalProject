class_name StationManager extends Node2D

@onready var stations = [
	$Countertop1,
	$Countertop2
]

@onready var spawners = [
	$ChickenSpawner,
	$LettuceSpawner,
	$CheeseSpawner
]

@onready var trash = $Trash

@onready var idles = [
	$Idle1,
	$Idle2
]

var caesarSalad = [Food.Item.Chicken, Food.Item.Lettuce, Food.Item.Cheese]
var pasta = [Food.Item.Pasta, Food.Item.Tomato]
var banhMi = [Food.Item.Bread, Food.Item.Pork, Food.Item.Carrot, Food.Item.Cucumber]

func GetFridge(food: Food.Item):
	for f in spawners:
		if f.food_item == food:
			return f
	print("ERROR: fridge not found")
	return spawners.get(0)

func GetTrash():
	return trash
	
func GetIdleSpot():
	return idles.pick_random()
	
func GetEmptyCuttingBoard(type: Food.FoodTypes):
	for c in stations:
		print("item count: " + str(c.held_item.size()))
		if not c.held_item.is_empty():
			print("not empty")
			if c.held_item.get(0) is CuttingBoard:
				return c
			else:
				print("not cutting board - " + c.held_item.get(0).get_script().get_global_name())
	print("no cutting board found")

func GetBoard(station):
	return station.held_item.get(0)

func GetPlateTarget(ing: Food.Item):
	var plates = GetPlatesInOrder()
	for c in plates:
		if CheckFoodMatch(c.held_item.get(0) as BowlPlate, ing):
			return c
	print("no plate found")

func GetPlate(station):
	return station.held_item.get(0)
	
func GetPlatesInOrder():
	var plates = []
	for c in stations:
		if not c.held_item.is_empty():
			if c.held_item.get(0) is BowlPlate:
				var i = 0
				for p in plates.size():
					if plates.held_item.get(p).held_item.size() <= c.held_item.size():
						i = p
				plates.insert(i, c)
	return plates
	
func CheckFoodMatch(plate: BowlPlate, food: Food.Item):
	if plate.held_item.is_empty():
		return true
	if caesarSalad.has(food):
		var valid: bool = true
		for ing in plate.held_item:
			if !caesarSalad.has(ing.item):
				valid = false
				print("BAD - found " + str(ing))
		if valid:
			return true
	if pasta.has(food):
		var valid: bool = true
		for ing in plate.held_item:
			if !pasta.has(ing.item):
				valid = false
		if valid:
			return true
	if banhMi.has(food):
		var valid: bool = true
		for ing in plate.held_item:
			if !banhMi.has(ing.item):
				valid = false
		if valid:
			return true
	return false
