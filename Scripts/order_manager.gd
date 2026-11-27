extends Node2D

var active_orders = []
var current_money = 0
var mistakes_made = 0
var recent_order_submission_mistakes = []
var order_scene = preload("res://Scenes/order.tscn")

@export var orderUI:GridContainer
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_to_group("order_manager")
	var order = order_scene.instantiate()
	orderUI.add_child(order)
	#add_child(order)
	
	active_orders.append(order)
	print(order.order_type)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	check_expired_orders()
	check_make_new_order()
	
	for o in active_orders.duplicate():
		if o is Order:
			var meal_order = o as Order
			var index = active_orders.find(meal_order)
			meal_order.get_node("UI").position.y = 80 * index


func check_make_new_order():
	if ($OrderTimer.is_stopped() || $OrderTimer.wait_time <= 0) && active_orders.size() < 4:
		var order = order_scene.instantiate()
		orderUI.add_child(order)
		#add_child(order)

		active_orders.append(order);
		for o in active_orders:
			var current_order = o as Order
		
		var nGenerator = RandomNumberGenerator.new()
		var random_time_add_amount = (nGenerator.randi() % 20)
		var wait_time = 25 + random_time_add_amount
		$OrderTimer.wait_time = wait_time
		$OrderTimer.start()

func check_expired_orders():
	for o in active_orders.duplicate():
		if o is Order:
			var meal_order = o as Order
			if meal_order.check_expired():
				active_orders.erase(meal_order)

				o.queue_free()

func check_order_submission(given_meal:BowlPlate):
	recent_order_submission_mistakes.clear()
	for o in active_orders:
		if o is Order:
			var meal_order = o as Order
			if !meal_order.check_expired() && given_meal.completed && given_meal.meal_type == meal_order.order:
				if given_meal.check_safe_to_eat_meal():
					current_money += meal_order.get_gain()
					print("Good Order Submitted! Current Money = $" + str(current_money))
					
				else:
					if given_meal.salmonella:
						mistakes_made += 1
						recent_order_submission_mistakes.append("Contaminated with Salmonella, make sure to cook your cut CHICKEN to "+str(Food.CHICKEN_CUT_SAFE_TEMP)+" degrees C and WHOLE CHICKEN to " +str(Food.CHICKEN_WHOLE_SAFE_TEMP)+" degrees C")
						print("Salmonella Contaminated Order Submitted")
					if given_meal.e_coli:
						mistakes_made += 1
						recent_order_submission_mistakes.append("Contaminated with E.Coli, make sure to cook your CUT BEEF/PORK to "+str(Food.BEEF_PORK_CUT_SAFE_TEMP)+" degrees C and WHOLE BEEF PORK to "+str(Food.BEEF_PORK_WHOLE_SAFE_TEMP)+" degrees C" )
						print("E.Coli Contaminated Order Submitted")
					if given_meal.floor_debris:
						mistakes_made += 1
						recent_order_submission_mistakes.append("Contaminated with Floor Debris, do not drop stuff on the floor!")
						print("Floor Debris Contaminated Order Submitted")

				given_meal.clear_plate()
				active_orders.erase(o)
				o.queue_free()
				break

func _on_zone_body_entered(object: Node2D) -> void:
	if object is Chef_Player:
		var player = object as Chef_Player
		if player.is_holding_an_item():
			if player.get_held_item() is BowlPlate:
				var bowlplate = player.get_held_item() as BowlPlate
				check_order_submission(bowlplate)
