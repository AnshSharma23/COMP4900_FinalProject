class_name StationManager extends Node2D

var stations = []

var spawners = []

var stoves = []

var trash = []

@onready var idles = [
	$Idle1,
	$Idle2,
	$Idle3
]

var sinks = []

var caesarSalad = [Food.Item.Chicken, Food.Item.Lettuce, Food.Item.Cheese]
var pasta = [Food.Item.Pasta, Food.Item.Tomato]
var banhMi = [Food.Item.Bread, Food.Item.Pork, Food.Item.Carrot, Food.Item.Cucumber]

# needs to be this instead of "_ready()" so it's added to the group before objects link to it
func _enter_tree() -> void:
	add_to_group("station_manager")

func register_station(node: Node) -> void:
	if node is FoodSpawner:
		AddFridge(node)
	elif node is Countertop:
		AddCounter(node)
	elif node is Stove:
		AddStove(node)
	elif node is Sink:
		AddSink(node)
	elif node is TrashCan:
		AddTrash(node)

func GetFridge(food: Food.Item):
	if spawners.is_empty():
		print("ERROR: no fridges registered")
		return null
	for f in spawners:
		if f.food_item == food:
			return f
	print("ERROR: fridge not found")
	return spawners.get(0)

func GetTrash():
	if trash.is_empty():
		return null
	return trash.pick_random()
	
func GetIdleSpot():
	if idles.is_empty():
		return null
	return idles.pick_random()

func _has_valid_interaction_point(station) -> bool:
	return (
		is_instance_valid(station)
		and station.interactionPoints != null
		and not station.interactionPoints.validPoints.is_empty()
	)

func GetRequiredBoardType(food: Food) -> CuttingBoard.BoardType:
	match food.food_type:
		Food.FoodTypes.Vegetable:
			return CuttingBoard.BoardType.FruitVeg
		Food.FoodTypes.Dairy, Food.FoodTypes.Grain:
			return CuttingBoard.BoardType.BakeDairy
		Food.FoodTypes.Meat:
			return CuttingBoard.BoardType.CookedMeat if food.cooked else CuttingBoard.BoardType.RawMeat
	return CuttingBoard.BoardType.FreeFrom

func GetEmptyCuttingBoard(food: Food):
	if not is_instance_valid(food):
		return null
	var required_type := GetRequiredBoardType(food)
	for c in stations:
		if not _has_valid_interaction_point(c):
			continue
		if not c.held_item.is_empty() and is_instance_valid(c.held_item.get(0)):
			if c.held_item.get(0) is CuttingBoard:
				var board := c.held_item.get(0) as CuttingBoard
				if board.type == required_type and board.held_item.is_empty() and board.usedBy == null:
					return c
	print("no matching cutting board found for " + str(required_type))
	return null
	
func GetEmptyStove():
	for s in stoves:
		if _has_valid_interaction_point(s) and s.held_item.is_empty():
			return s
	return null

func GetBoard(station):
	if not is_instance_valid(station) or station.held_item.is_empty():
		return null
	var item = station.held_item.get(0)
	return item if is_instance_valid(item) else null

func GetPlateTarget(ing: Food.Item):
	var plates = GetPlatesInOrder()
	for c in plates:
		if CheckFoodMatch(c.held_item.get(0) as BowlPlate, ing):
			return c
	print("no plate found")
	return null

func GetSinkTarget():
	for s in sinks:
		if _has_valid_interaction_point(s) and s.held_item.is_empty():
			return s
	return null

func GetPlate(station):
	if not is_instance_valid(station) or station.held_item.is_empty():
		return null
	var item = station.held_item.get(0)
	return item if is_instance_valid(item) else null
	
func GetPlatesInOrder():
	var plates = []
	for c in stations:
		if not _has_valid_interaction_point(c):
			continue
		if not c.held_item.is_empty() and is_instance_valid(c.held_item.get(0)):
			if c.held_item.get(0) is BowlPlate:
				var c_plate := c.held_item.get(0) as BowlPlate
				var i = plates.size()
				for p in plates.size():
					var p_plate := plates[p].held_item.get(0) as BowlPlate
					if p_plate.held_item.size() <= c_plate.held_item.size():
						i = p
						break
				plates.insert(i, c)
	return plates
	
func CheckFoodMatch(plate: BowlPlate, food: Food.Item):
	if not is_instance_valid(plate) or plate.completed or plate.meal_type == BowlPlate.Meal.RUINED:
		return false
	if plate.held_item.is_empty():
		return true
	if caesarSalad.has(food):
		var valid: bool = true
		for ing in plate.held_item:
			if !caesarSalad.has(ing.item):
				valid = false
				print("BAD - found " + str(ing))
			elif food == ing.item:
				valid = false
		if valid:
			return true
	if pasta.has(food):
		var valid: bool = true
		for ing in plate.held_item:
			if !pasta.has(ing.item):
				valid = false
			elif food == ing.item:
				valid = false
		if valid:
			return true
	if banhMi.has(food):
		var valid: bool = true
		for ing in plate.held_item:
			if !banhMi.has(ing.item):
				valid = false
			elif food == ing.item:
				valid = false
		if valid:
			return true
	return false

func AddFridge(spawner: FoodSpawner):
	if not spawners.has(spawner):
		spawners.append(spawner)
		print("fridge " + spawner.name + " added")
	
func AddCounter(counter: Countertop):
	if counter is SubmissionCountertop:
		return
	if not stations.has(counter):
		stations.append(counter)
		print("counter " + counter.name + " added")

func AddStove(stove: Stove):
	if not stoves.has(stove):
		stoves.append(stove)
		print("stove " + stove.name + " added")
	
func AddSink(sink: Sink):
	if not sinks.has(sink):
		sinks.append(sink)
		print("sink " + sink.name + " added")
	
func AddTrash(can: TrashCan):
	if not trash.has(can):
		trash.append(can)
		print("trash " + can.name + " added")
