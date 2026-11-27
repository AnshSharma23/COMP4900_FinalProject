class_name FriendlyChef extends Chef

enum ChefTask {Idle, Ingredient, Cleaning}
enum TaskStep {Fetch, Chop, Wash, Cook, Plate, Trash, Clean, Wait, Idle}

@export var speed: float
@onready var agent: NavigationAgent2D = $NavigationAgent2D
@onready var manager: StationManager = %StationManager

var moving = false
var task: ChefTask = ChefTask.Idle
var step: int = 0
var ingredient: Food.Item = Food.Item.Cheese
var taskList = []
var targetStation
var atTarget = false

var temp = 0

func _ready():
	add_to_group("chefs")
	#MoveTo(Vector2(5,-20))
	super._ready()
	AssignIngredient.call_deferred(Food.Item.Cheese)

func SetRole(role: ChefTask):
	task = role
	if task != ChefTask.Ingredient:
		BuildTaskList()
	
func AssignIngredient(ing: Food.Item):
	task = ChefTask.Ingredient
	ingredient = ing
	BuildTaskList()
	
func BuildTaskList():
	taskList.clear()
	match task:
		ChefTask.Ingredient:
			var holding: bool = false
			if held_item_slot != null:
				if heldItem is Food:
					print("held is " + str(heldItem.item))
					if heldItem.item == ingredient:
						holding = true
					else:
						taskList.append(TaskStep.Trash)
			if !holding:
				taskList.append(TaskStep.Fetch)
			## steps for different ingredients
			## washed ingredients
			if ingredient == Food.Item.Lettuce || ingredient == Food.Item.Cucumber || ingredient == Food.Item.Carrot || ingredient == Food.Item.Tomato:
				taskList.append(TaskStep.Wash)
			## cooked ingredients
			if ingredient == Food.Item.Chicken || ingredient == Food.Item.Pork || ingredient == Food.Item.Tomato || ingredient == Food.Item.Pasta:
				taskList.append(TaskStep.Cook)
			## cut ingredients
			if ingredient == Food.Item.Cheese || ingredient == Food.Item.Chicken || ingredient == Food.Item.Lettuce || ingredient == Food.Item.Cucumber || ingredient == Food.Item.Carrot || ingredient == Food.Item.Pork:
				taskList.append(TaskStep.Chop)
			## all ingredients are plated
			taskList.append(TaskStep.Plate)
		ChefTask.Cleaning:
			pass
		ChefTask.Idle:
			taskList.append(TaskStep.Idle)
	DecideAction()
	
func DecideAction():
	if step >= taskList.size():
		taskList.clear()
		step = 0
		#SetRole(ChefTask.Idle)
		if temp == 0:
			AssignIngredient(Food.Item.Chicken)
			temp += 1
		elif temp == 1:
			AssignIngredient(Food.Item.Lettuce)
			temp += 1
		else:
			SetRole(ChefTask.Idle)
		return
	var current: TaskStep = taskList.get(step)
	print("current task " + str(current))
	if current == TaskStep.Fetch:
		GoToStation(manager.GetFridge(ingredient))
	elif current == TaskStep.Trash:
		GoToStation(manager.GetTrash())
	elif current == TaskStep.Idle:
		GoToStation(manager.GetIdleSpot())
	elif current == TaskStep.Wash:
		GoToStation(manager.GetSinkTarget())
	elif current == TaskStep.Cook:
		GoToStation(manager.GetEmptyStove())
	elif current == TaskStep.Chop:
		GoToStation(manager.GetEmptyCuttingBoard(heldItem.food_type))
	elif current == TaskStep.Plate:
		GoToStation(manager.GetPlateTarget(ingredient))

func CompleteAction():
	step += 1
	DecideAction()
	
func GoToStation(station):
	print("going to " + station.name)
	targetStation = station
	if task != ChefTask.Idle:
		MoveTo(station.interactionPoints.GetClosestTarget(self.global_position))
	else:
		MoveTo(station.global_position)
	moving = true

func MoveTo(target: Vector2):
	agent.target_position = target
	agent.avoidance_enabled = true
	
func AtStation(station):
	if targetStation == station:
		print("arrived at " + targetStation.name)
		atTarget = true

func LeaveStation(station):
	if targetStation == station:
		atTarget = false

func _physics_process(delta: float):
	if !moving:
		return
		
	if agent.is_navigation_finished():
		ArriveAtStation()
		return
	
	var nextPos = agent.get_next_path_position()
	var dir = global_position.direction_to(nextPos)
	
	velocity = dir * speed
	move_and_slide()

func _on_navigation_agent_2d_velocity_computed(safe_velocity: Vector2) -> void:
	velocity = safe_velocity
	move_and_slide()
	
func ArriveAtStation():
	velocity = Vector2.ZERO
	move_and_slide()
	print("now at " + str(global_position))
	moving = false
	agent.avoidance_enabled = false
	
	if atTarget == true:
		if taskList.get(step) == TaskStep.Fetch:
			GetFromFridge()
		elif taskList.get(step) == TaskStep.Trash:
			ThrowOut()
		elif taskList.get(step) == TaskStep.Wash:
			WashIngredient()
		elif taskList.get(step) == TaskStep.Cook:
			CookIngredient()
		elif taskList.get(step) == TaskStep.Chop:
			ChopIngredient()
		elif taskList.get(step) == TaskStep.Plate:
			PlateIngredient()
		
func GetFromFridge():
	await get_tree().create_timer(GetRandomWait()).timeout
	_hold_item(targetStation.spawn_food())
	await get_tree().create_timer(GetRandomWait()).timeout
	#AssignIngredient(Food.Item.Cheese) #temp
	CompleteAction()
	
func ThrowOut():
	await get_tree().create_timer(GetRandomWait()).timeout
	_trash_item(heldItem, targetStation as TrashCan)
	await get_tree().create_timer(GetRandomWait()).timeout
	CompleteAction()
	
func WashIngredient():
	await get_tree().create_timer(GetRandomWait()).timeout
	_place_item_on_station(heldItem, targetStation)
	await get_tree().create_timer(GetRandomWait()).timeout
	targetStation.wash_food() ## TODO add await if delaying wash time
	await get_tree().create_timer(GetRandomWait()).timeout
	_remove_item_from_station(targetStation)
	await get_tree().create_timer(GetRandomWait()).timeout
	CompleteAction()
	
func CookIngredient():
	var cookingItem = heldItem
	await get_tree().create_timer(GetRandomWait()).timeout
	_place_item_on_station(heldItem, targetStation)
	await get_tree().create_timer(GetRandomWait()).timeout
	var cooked: bool = false
	while not cooked:
		await get_tree().create_timer(5).timeout
		if cookingItem.cooked:
			cooked = true
	_remove_item_from_station(targetStation)
	await get_tree().create_timer(GetRandomWait()).timeout
	CompleteAction()
	
func ChopIngredient():
	var board = manager.GetBoard(targetStation)
	await get_tree().create_timer(GetRandomWait()).timeout
	_place_item_on_station(heldItem, board)
	await get_tree().create_timer(GetRandomWait()).timeout
	board.cut_food() ## TODO add await if delaying cut time
	await get_tree().create_timer(GetRandomWait()).timeout
	_remove_item_from_station(board)
	await get_tree().create_timer(GetRandomWait()).timeout
	CompleteAction()
	
func PlateIngredient():
	await get_tree().create_timer(GetRandomWait()).timeout
	_place_item_on_station(heldItem, manager.GetPlate(targetStation))
	await get_tree().create_timer(GetRandomWait()).timeout
	CompleteAction()
	
func GetRandomWait():
	return randf_range(0.8, 1.5)

## PLAN
## containers track who is heading for each point
## if someone reaches the point, all others are notified
## chefs will know to either wait at their point 
##   (but can't interact yet because a chef is interacting 
##     from another point)
## or they will wait once they are x distance away
##   (because their point is occupied)
## if waiting for too long (30s?) chef will give up and
##   return to idle  
