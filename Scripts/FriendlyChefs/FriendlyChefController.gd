extends Chef

@export var speed: float
@onready var agent: NavigationAgent2D = $NavigationAgent2D

var moving = false

func _ready():
	add_to_group("chefs")
	#MoveTo(Vector2(5,-20))
	super._ready()
	
func GoToStation(station: ContainerHolder):
	print("going to " + station.name)
	MoveTo(station.interactionPoints.GetClosestTarget(self.global_position))
	moving = true

func MoveTo(target: Vector2):
	agent.target_position = target
	agent.avoidance_enabled = true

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
