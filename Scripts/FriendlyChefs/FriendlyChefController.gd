class_name FriendlyChef extends Chef

enum ChefTask {Idle, Ingredient, Cleaning}
enum TaskStep {Fetch, Chop, Cook, Plate, Clean, Wait}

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

func _ready():
	add_to_group("chefs")
	#MoveTo(Vector2(5,-20))
	super._ready()
	AssignIngredient.call_deferred(Food.Item.Lettuce)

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
			if heldItem != null:
				if heldItem is Food:
					if heldItem.item == ingredient:
						holding = true
			if !holding:
				taskList.append(TaskStep.Fetch)
		ChefTask.Cleaning:
			pass
	DecideAction()
	
func DecideAction():
	if step >= taskList.size():
		taskList.clear()
		step = 0
		SetRole(ChefTask.Idle)
		return
	var current: TaskStep = taskList.get(step)
	if current == TaskStep.Fetch:
		GoToStation(manager.GetFridge(ingredient))
		

func CompleteAction():
	step += 1
	DecideAction()
	
func GoToStation(station):
	print("going to " + station.name)
	targetStation = station
	MoveTo(station.interactionPoints.GetClosestTarget(self.global_position))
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
	
	if taskList.get(step) == TaskStep.Fetch && atTarget == true:
		GetFromFridge()
		
func GetFromFridge():
	await get_tree().create_timer(1.5).timeout
	_hold_item(targetStation.spawn_food())
