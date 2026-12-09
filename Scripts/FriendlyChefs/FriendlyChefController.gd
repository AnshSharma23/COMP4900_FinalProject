class_name FriendlyChef extends Chef

signal ingredient_assigned(ing: Food.Item, assigned_by_player: int)

enum ChefTask {Idle, Ingredient, Cleaning}
enum TaskStep {Fetch, Chop, Wash, Cook, Plate, Trash, Clean, Wait, Idle}

const TIMEOUT := false

@export var speed: float
@export var commands_enabled: bool = true
var _last_input_player: int = 1
var _saved_collision_layer: int = -1
var _saved_collision_mask: int = -1

@onready var agent: NavigationAgent2D = $NavigationAgent2D

var manager: StationManager

var moving = false
var task: ChefTask = ChefTask.Idle
var step: int = 0
var ingredient: Food.Item = Food.Item.Cheese
var taskList = []
var targetStation
var claimedObject = null
var atTarget = false

var temp = 0

var abandon: bool = false
var delay: bool = false
var reset: bool = false

var newTask: ChefTask = ChefTask.Idle
var newIngredient: Food.Item = Food.Item.Cheese

func _ready():
	add_to_group("chefs")
	manager = get_node_or_null("%StationManager") as StationManager
	if manager == null:
		manager = get_tree().get_first_node_in_group("station_manager") as StationManager
	super._ready()


# Hides/disables or reveals/enables the assistant chef for the tutorial
func set_tutorial_hidden(is_hidden: bool, avoid_position: Vector2 = Vector2.INF) -> void:
	if _saved_collision_layer < 0:
		_saved_collision_layer = collision_layer
		_saved_collision_mask = collision_mask

	var col_shape := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if is_hidden:
		visible = false
		commands_enabled = false
		moving = false
		velocity = Vector2.ZERO
		collision_layer = 0
		collision_mask = 0
		if col_shape != null:
			col_shape.disabled = true
		if agent != null:
			agent.avoidance_enabled = false
		set_physics_process(false)
	else:
		if avoid_position != Vector2.INF and global_position.distance_to(avoid_position) < 36.0 and manager != null and not manager.idles.is_empty():
			var farthest_spot: Node2D = null
			var max_dist := -1.0
			for spot in manager.idles:
				if is_instance_valid(spot) and spot is Node2D:
					var spot_node := spot as Node2D
					var d := spot_node.global_position.distance_to(avoid_position)
					if d > max_dist:
						max_dist = d
						farthest_spot = spot_node
			if farthest_spot != null:
				global_position = farthest_spot.global_position
		visible = true
		collision_layer = _saved_collision_layer
		collision_mask = _saved_collision_mask
		if col_shape != null:
			col_shape.disabled = false
		set_physics_process(true)
		commands_enabled = true
	
func _input(event: InputEvent) -> void:
	if (event.is_action_pressed("Friendly_Cheese")
		or event.is_action_pressed("Friendly_Chicken")
		or event.is_action_pressed("Friendly_Lettuce")):
		var is_joypad := event is InputEventJoypadButton or event is InputEventJoypadMotion
		_last_input_player = 2 if is_joypad else 1

## TEMP
func _process(_delta: float) -> void:
	if not commands_enabled:
		return
	if Input.is_action_just_pressed("Friendly_Cheese"):
		print("cheese time")
		AssignIngredient(Food.Item.Cheese, _last_input_player)
	elif Input.is_action_just_pressed("Friendly_Chicken"):
		print("chicken time")
		AssignIngredient(Food.Item.Chicken, _last_input_player)
	elif Input.is_action_just_pressed("Friendly_Lettuce"):
		print("lettuce time")
		AssignIngredient(Food.Item.Lettuce, _last_input_player)

func SetRole(role: ChefTask):
	if task != ChefTask.Idle:
		reset = true
		newTask = role
		abandon = true
		return
	task = role
	if task != ChefTask.Ingredient:
		BuildTaskList()

func IdleRole():
	task = ChefTask.Idle
	SetRole(ChefTask.Idle)
	
func is_assigned_ingredient(ing: Food.Item) -> bool:
	if reset:
		return newTask == ChefTask.Ingredient and newIngredient == ing
	return task == ChefTask.Ingredient and ingredient == ing

func _has_player_two() -> bool:
	for p in get_tree().get_nodes_in_group("player"):
		if p is Chef_Player and p.playerNum == 2:
			return true
	return false

func AssignIngredient(ing: Food.Item, assigned_by_player: int = 1):
	if is_assigned_ingredient(ing): 	# don't rebuild task list for the same ingredient
		return
	var target_player := 1 if (assigned_by_player == 2 and not _has_player_two()) else assigned_by_player
	if task != ChefTask.Idle:
		reset = true
		newTask = ChefTask.Ingredient
		newIngredient = ing
		abandon = true
		ingredient_assigned.emit(ing, target_player)
		return
	task = ChefTask.Ingredient
	ingredient = ing
	BuildTaskList()
	ingredient_assigned.emit(ing, target_player)
	
func BuildTaskList():
	print("building task list")
	taskList.clear()
	step = 0
	abandon = false
	match task:
		ChefTask.Ingredient:
			var holding: bool = false
			if held_item_slot != null and is_instance_valid(heldItem):
				if heldItem is Food:
					print("held is " + str(heldItem.item))
					if heldItem.item == ingredient:
						holding = true
						heldItem.AssignItem(self)
					else:
						taskList.append(TaskStep.Trash)
			if !holding:
				taskList.append(TaskStep.Fetch)
			## steps for different ingredients
			## washed ingredients
			if ingredient == Food.Item.Lettuce || ingredient == Food.Item.Cucumber || ingredient == Food.Item.Carrot || ingredient == Food.Item.Tomato:
				if holding:
					if not heldItem.washed:
						taskList.append(TaskStep.Wash)
				else:
					taskList.append(TaskStep.Wash)
			## cooked ingredients
			if ingredient == Food.Item.Chicken || ingredient == Food.Item.Pork || ingredient == Food.Item.Tomato || ingredient == Food.Item.Pasta:
				if holding:
					if not heldItem.cooked:
						taskList.append(TaskStep.Cook)
				else:
					taskList.append(TaskStep.Cook)
			## cut ingredients
			if ingredient == Food.Item.Cheese || ingredient == Food.Item.Chicken || ingredient == Food.Item.Lettuce || ingredient == Food.Item.Cucumber || ingredient == Food.Item.Carrot || ingredient == Food.Item.Pork:
				if holding:
					if not heldItem.cut:
						taskList.append(TaskStep.Chop)
				else:
					taskList.append(TaskStep.Chop)
			## all ingredients are plated
			taskList.append(TaskStep.Plate)
		ChefTask.Cleaning:
			pass
		ChefTask.Idle:
			taskList.append(TaskStep.Idle)
	DecideAction()
	
func DecideAction():
	_release_claimed_object()
	delay = false
	if step >= taskList.size():
		taskList.clear()
		step = 0
		if abandon or reset:
			abandon = true
			CheckContinue()
			return
		IdleRole()
		return
	var current: TaskStep = taskList.get(step)
	print("current task " + str(current))
	if current == TaskStep.Fetch:
		var fridge = manager.GetFridge(ingredient)
		if fridge != null:
			GoToStation(fridge)
		else:
			delay = true
			CheckContinue()
	elif current == TaskStep.Trash:
		var trash_can = manager.GetTrash()
		if trash_can != null:
			GoToStation(trash_can)
		else:
			delay = true
			CheckContinue()
	elif current == TaskStep.Idle:
		var idle_spot = manager.GetIdleSpot()
		if idle_spot != null:
			GoToStation(idle_spot)
	elif current == TaskStep.Wash:
		var station = manager.GetSinkTarget()
		if station != null:
			station.AssignSink(self)
			claimedObject = station
			GoToStation(station)
		else:
			delay = true
			CheckContinue()
	elif current == TaskStep.Cook:
		var station = manager.GetEmptyStove()
		if station != null:
			station.AssignStove(self)
			claimedObject = station
			GoToStation(station)
		else:
			delay = true
			CheckContinue()
	elif current == TaskStep.Chop:
		if not is_instance_valid(heldItem) or not (heldItem is Food):
			abandon = true
			CheckContinue()
			return
		var station = manager.GetEmptyCuttingBoard(heldItem)
		if station != null:
			var board = manager.GetBoard(station)
			board.AssignBoard(self)
			claimedObject = board
			GoToStation(station)
		else:
			delay = true
			CheckContinue()
	elif current == TaskStep.Plate:
		var station = manager.GetPlateTarget(ingredient)
		if station != null:
			var plate = manager.GetPlate(station)
			plate.AssignPlate(self)
			claimedObject = plate
			GoToStation(station)
		else:
			delay = true
			CheckContinue()
	elif current == TaskStep.Wait:
		if TIMEOUT:
			var waitCount: int = 0
			var index = step
			var cont: bool = true
			while cont:
				if index < 0:
					cont = false
				else:
					if taskList.get(index) != TaskStep.Wait:
						cont = false
					else:
						waitCount += 1
					index -= 1
			print("Wait count: " + str(waitCount))
			if waitCount >= 6:
				print("done waiting")
				SetRole(ChefTask.Idle)
			else:
				print("waiting")
				Wait()
		else:
			print("waiting")
			Wait()

func CompleteAction():
	if not CheckContinue():
		return
	step += 1
	DecideAction()
	
func GoToStation(station):
	if station == null:
		return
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
		
	if delay:
		moving = false
		agent.target_position = global_position
		velocity = Vector2.ZERO
		agent.avoidance_enabled = false
		CheckContinue()
		return
	
	# allows changing jobs mid shit
	if abandon:
		moving = false
		velocity = Vector2.ZERO
		agent.avoidance_enabled = false
		CheckContinue()
		return
		
	if agent.is_navigation_finished():
		ArriveAtStation()
		return
	
	var nextPos = agent.get_next_path_position()
	var dir = global_position.direction_to(nextPos)
	var desired_velocity = dir * speed
	if agent.avoidance_enabled:
		agent.set_velocity(desired_velocity)
	else:
		velocity = desired_velocity
		move_and_slide()

	# rotation refactor to work with the new sprite
	var move_dir = velocity if velocity.length_squared() > 1.0 else dir
	_update_facing(move_dir, delta, 10.0)

func _on_navigation_agent_2d_velocity_computed(safe_velocity: Vector2) -> void:
	if !moving:
		return
	velocity = safe_velocity
	move_and_slide()
	
func ArriveAtStation():
	velocity = Vector2.ZERO
	move_and_slide()
	print("now at " + str(global_position))
	moving = false
	agent.avoidance_enabled = false

	if step >= taskList.size():
		return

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
	if !CheckContinue(): return
	await get_tree().create_timer(GetRandomWait()).timeout
	if !CheckContinue(): return
	_hold_item(targetStation.spawn_food())
	heldItem.AssignItem(self)
	await get_tree().create_timer(GetRandomWait()).timeout
	#AssignIngredient(Food.Item.Cheese) #temp
	CompleteAction()
	
func ThrowOut():
	if !CheckContinue(): return
	if not is_instance_valid(heldItem):
		CompleteAction()
		return
	await get_tree().create_timer(GetRandomWait()).timeout
	if !CheckContinue(): return
	if is_instance_valid(heldItem):
		_trash_item(heldItem, targetStation as TrashCan)
	await get_tree().create_timer(GetRandomWait()).timeout
	CompleteAction()
	
func WashIngredient():
	if !CheckContinue(): return
	if not is_instance_valid(heldItem):
		abandon = true
		CheckContinue()
		return
	await get_tree().create_timer(GetRandomWait()).timeout
	if !CheckContinue(): return
	_place_item_on_station(heldItem, targetStation)
	await get_tree().create_timer(GetRandomWait()).timeout
	if !CheckContinue(): return
	targetStation.wash_food() ## TODO add await if delaying wash time
	await get_tree().create_timer(GetRandomWait()).timeout
	if !CheckContinue(): return
	_remove_item_from_station(targetStation)
	await get_tree().create_timer(GetRandomWait()).timeout
	CompleteAction()
	
func CookIngredient():
	if !CheckContinue(): return
	if not is_instance_valid(heldItem):
		abandon = true
		CheckContinue()
		return
	var cookingItem = heldItem
	await get_tree().create_timer(GetRandomWait()).timeout
	if !CheckContinue(): return
	_place_item_on_station(heldItem, targetStation)
	await get_tree().create_timer(GetRandomWait()).timeout
	var cooked: bool = false
	while not cooked:
		await get_tree().create_timer(5).timeout
		if !CheckContinue(): return
		if not is_instance_valid(cookingItem):
			abandon = true
			CheckContinue()
			return
		if cookingItem.cooked:
			cooked = true
	if !CheckContinue(): return
	_remove_item_from_station(targetStation)
	await get_tree().create_timer(GetRandomWait()).timeout
	CompleteAction()
	
func ChopIngredient():
	if !CheckContinue(): return
	var board = manager.GetBoard(targetStation)
	if not (board is CuttingBoard) or not is_instance_valid(heldItem):
		delay = true
		CheckContinue()
		return
	board.UsingBoard(self)
	await get_tree().create_timer(GetRandomWait()).timeout
	if !CheckContinue(): 
		board.DoneUsing()
		return
	if !board.held_item.is_empty():
		abandon = true
	if !CheckContinue(): 
		board.DoneUsing()
		return
	_place_item_on_station(heldItem, board)
	await get_tree().create_timer(GetRandomWait()).timeout
	if !CheckContinue(): 
		board.DoneUsing()
		return
	board.cut_food() ## TODO add await if delaying cut time
	await get_tree().create_timer(GetRandomWait()).timeout
	if !CheckContinue(): 
		board.DoneUsing()
		return
	_remove_item_from_station(board)
	await get_tree().create_timer(GetRandomWait()).timeout
	board.DoneUsing()
	CompleteAction()
	
func PlateIngredient():
	await get_tree().create_timer(GetRandomWait()).timeout
	if !CheckContinue(): return
	var plate = manager.GetPlate(targetStation)
	if not (plate is BowlPlate) or not is_instance_valid(heldItem) or not manager.CheckFoodMatch(plate, ingredient):
		delay = true
		CheckContinue()
		return
	var item = heldItem
	_place_item_on_station(heldItem, plate)
	item.ghost()
	plate.check_meal()
	_release_claimed_object()
	await get_tree().create_timer(GetRandomWait()).timeout
	CompleteAction()
	
func Wait():
	await get_tree().create_timer(5).timeout
	CompleteAction()
	
func GetRandomWait():
	return randf_range(0.8, 1.5)

func _release_claimed_object() -> void:
	if is_instance_valid(claimedObject) and claimedObject.ownedBy == self:
		claimedObject.ownedBy = null
	claimedObject = null

func _get_current_step() -> TaskStep:
	if step >= 0 and step < taskList.size():
		return taskList.get(step)
	return TaskStep.Idle

func CheckContinue():
	if !abandon:
		if !delay:
			return true
		else:
			_release_claimed_object()
			taskList.insert(step, TaskStep.Wait)
			DecideAction()
			return false
	_release_claimed_object()
	if reset:
		reset = false
		abandon = false
		task = ChefTask.Idle
		if newTask == ChefTask.Ingredient:
			task = ChefTask.Ingredient
			ingredient = newIngredient
			BuildTaskList()
		else:
			SetRole(newTask)
		return false
	if task != ChefTask.Ingredient:
		SetRole(task)
	else:
		BuildTaskList()
	return false
		
func ItemStolen(food: Food):
	print(food.name + " has been stolen")
	abandon = true
	
func BoardStolen():
	if _get_current_step() == TaskStep.Chop:
		print("board has been stolen")
		delay = true

func StoveStolen():
	if _get_current_step() == TaskStep.Cook:
		print("stove has been stolen")
		delay = true
	
func SinkStolen():
	if _get_current_step() == TaskStep.Wash:
		print("sink has been stolen")
		delay = true
	
func PlateStolen():
	if _get_current_step() == TaskStep.Plate:
		print("plate has been stolen")
		delay = true

## PLAN - if multiple friendly chefs (out of scope?)
## containers track who is heading for each point
## if someone reaches the point, all others are notified
## chefs will know to either wait at their point 
##   (but can't interact yet because a chef is interacting 
##     from another point)
## or they will wait once they are x distance away
##   (because their point is occupied)
## if waiting for too long (30s?) chef will give up and
##   return to idle  
