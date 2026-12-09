extends Node2D

signal order_fulfilled(meal_type: BowlPlate.Meal, was_safe: bool)

const MAX_ACTIVE_ORDERS := 4
const MAX_ORDERS_COOLDOWN := 10.0
const STARTING_ORDER_MEAL: BowlPlate.Meal = BowlPlate.Meal.CaesarSalad	# Set to `BowlPlate.Meal.NONE` to make this random again
const TUTORIAL_TOTAL_ORDERS := 2

var starting_order_spawned: bool = false
var active_orders = []
var current_money = 0
var reviews: Array = []
var current_rating = 4.00
var mistake_history = []
var order_scene = preload("res://Scenes/order.tscn")
var tutorial_mode: bool = false
var tutorial_orders_spawned: int = 0
var tutorial_orders_fulfilled: int = 0

@export var orderUI: GridContainer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	reviews.append(4.0)
	add_to_group("order_manager")
	$OrderTimer.wait_time = 10.0
	$OrderTimer.start()
	current_rating = calculate_reviews()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	check_expired_orders()
	check_make_new_order()
	for o in active_orders.duplicate():
		if o is Order:
			var meal_order = o as Order
			var index = active_orders.find(meal_order)
			meal_order.get_node("UI").position.y = 80 * index


func check_make_new_order():
	if tutorial_mode: return	# early exit for the tutorial since meals are tutorial-step based instead

	if ($OrderTimer.is_stopped() || $OrderTimer.wait_time <= 0) && active_orders.size() < MAX_ACTIVE_ORDERS:
		var order = order_scene.instantiate()

		# check if we should use the specified starting meal
		if not starting_order_spawned:
			order.starting_order = STARTING_ORDER_MEAL
			starting_order_spawned = true

		orderUI.add_child(order)
		active_orders.append(order)

		var nGenerator = RandomNumberGenerator.new()
		var random_time_add_amount = (nGenerator.randi() % 20)
		var wait_time = 30 + random_time_add_amount
		$OrderTimer.wait_time = wait_time
		$OrderTimer.start()


func check_expired_orders():
	for o in active_orders.duplicate():
		if o is Order:
			var meal_order = o as Order
			if meal_order.check_expired():
				var was_at_max := active_orders.size() >= MAX_ACTIVE_ORDERS
				active_orders.erase(meal_order)
				_start_cooldown_if_was_full(was_at_max)
				reviews.append(0.5)
				current_rating = calculate_reviews()
				o.queue_free()


func _start_cooldown_if_was_full(was_at_max: bool) -> void:
	if was_at_max and ($OrderTimer.is_stopped() or $OrderTimer.time_left < MAX_ORDERS_COOLDOWN):
		$OrderTimer.wait_time = MAX_ORDERS_COOLDOWN
		$OrderTimer.start()


func check_order_submission(given_meal:BowlPlate):
	var review = ""
	var meal_found = false
	for o in active_orders:
		if o is Order:
			var meal_order = o as Order
					
			if !meal_order.check_expired() && given_meal.completed && given_meal.meal_type == meal_order.order:
				var was_safe := given_meal.check_safe_to_eat_meal()
				if was_safe:
					current_money += meal_order.get_gain()
					reviews.append(meal_order.get_efficiency())
					$GoodOrderSFX.play()
					print("Good Order Submitted! Current Money = $" + str(current_money))
					
				else:
					var recent_order_submission_mistakes = []
					
					#Adds the meal type to the begining of each of the sub array at index 0
					recent_order_submission_mistakes.append(o.order_type)
					
					if given_meal.salmonella || given_meal.undercooked_chicken:
						#"Contaminated with Salmonella, make sure to cook your CUT CHICKEN to "+str(Food.CHICKEN_CUT_SAFE_TEMP)+" degrees C and WHOLE CHICKEN to " +str(Food.CHICKEN_WHOLE_SAFE_TEMP)+" degrees C"
						recent_order_submission_mistakes.append("Salmonella Contaminated Order, Clean Workspace And Cook Chicken Properly!")
						review = review+"Got really sick probably from salmonella! NEVER COMING AGAIN."
					if given_meal.e_coli || given_meal.undercooked_pork:
						#"Contaminated with E.Coli, make sure to cook your CUT BEEF/PORK to "+str(Food.BEEF_PORK_CUT_SAFE_TEMP)+" degrees C and WHOLE BEEF PORK to "+str(Food.BEEF_PORK_WHOLE_SAFE_TEMP)+" degrees C" 
						recent_order_submission_mistakes.append("E.Coli Contaminated Order, Clean Workspace And Cook Pork Properly!")
						review = review+"Super sick from the e.coli! THIS PLACE SUCKS."
					if given_meal.floor_debris:
						recent_order_submission_mistakes.append("Dirty Unwashed Food In Order, Wash Your Food Properly!")
						review = review+"Everything tasted gross and unwashed"
					if given_meal.blood:
						recent_order_submission_mistakes.append("Blood Contaminated The Order, Heal Yourself And Ensure Your Knife Is Sharp!")
						review = review+"I noticed blood in my food, I think I caught something and might be dying soon"
					if given_meal.burnt_item:
						recent_order_submission_mistakes.append("Burnt Food Given Out, Make Sure Food Temps <= 180ºC!")
						review = review+"Thanks for the carbon in my meal!!!!"
					review = "CUSTOMER NOTE (0 Stars):\n'"+review+"'"
					recent_order_submission_mistakes.append(review)
					reviews.append(0.00)
					mistake_history.append(recent_order_submission_mistakes)
					$BadOrderSFX.play()
					
				var fulfilled_meal: BowlPlate.Meal = meal_order.order
				current_rating = calculate_reviews()
				given_meal.clear_plate()
				var was_at_max := active_orders.size() >= MAX_ACTIVE_ORDERS
				active_orders.erase(o)
				if tutorial_mode:
					tutorial_orders_fulfilled += 1
				else:
					_start_cooldown_if_was_full(was_at_max)
				o.queue_free()
				meal_found = true
				order_fulfilled.emit(fulfilled_meal, was_safe)
				break
	
	if !meal_found:
		var recent_order_submission_mistakes = []
		recent_order_submission_mistakes.append(given_meal.meal_name)
		if given_meal.meal_type == BowlPlate.Meal.RUINED:
			recent_order_submission_mistakes.append("This Is Not A Meal, Throw It In The Trash!")
		elif !given_meal.completed:
			recent_order_submission_mistakes.append("This Meal Is Missing Ingredients")
		else:
			recent_order_submission_mistakes.append("No Order Of This Meal! (Check The Active Orders)")
		mistake_history.append(recent_order_submission_mistakes)
		$BadOrderSFX.play()
		given_meal.clear_plate()


func calculate_reviews()->float:
	var sum = 0.00
	for r in reviews:
		if r > 5.00:
			r = 5.00
		if r < 0.00:
			r = 0.00
		sum = sum + r
	return sum/reviews.size()


# Called by main_game to enforce tutorial constraints
func enable_tutorial_mode() -> void:
	tutorial_mode = true
	tutorial_orders_spawned = 0
	tutorial_orders_fulfilled = 0
	$OrderTimer.stop()


# Send out Caesar Salad orders, limited to a max of TUTORIAL_TOTAL_ORDERS = 2
func spawn_tutorial_order() -> void:
	if tutorial_orders_spawned >= TUTORIAL_TOTAL_ORDERS:
		return
	var order = order_scene.instantiate()
	order.starting_order = BowlPlate.Meal.CaesarSalad
	orderUI.add_child(order)
	order.timer.paused = true 	# prevent expiry so the player can take as long as they need
	active_orders.append(order)
	tutorial_orders_spawned += 1


# Redundant now but imo this has sentimental value so it stays :)
func _on_zone_body_entered(object: Node2D) -> void:
	if object is Chef_Player:
		var player = object as Chef_Player
		if player.is_holding_an_item():
			if player.get_held_item() is BowlPlate:
				var bowlplate = player.get_held_item() as BowlPlate
				check_order_submission(bowlplate)
