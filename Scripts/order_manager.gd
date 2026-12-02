extends Node2D

var active_orders = []
var current_money = 0
var reviews:Array = []
var current_rating = 4.00
var mistake_history = []
var order_scene = preload("res://Scenes/order.tscn")

@export var orderUI:GridContainer
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	reviews.append(4.0)
	add_to_group("order_manager")
	var order = order_scene.instantiate()
	$OrderTimer.wait_time = 12.0
	$OrderTimer.start()
	#orderUI.add_child(order)
	current_rating = calculate_reviews()
	#add_child(order)
	
	#active_orders.append(order)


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
				reviews.append(0.5)
				current_rating = calculate_reviews()
				o.queue_free()

func check_order_submission(given_meal:BowlPlate):
	var review = ""
	var meal_found = false
	for o in active_orders:
		if o is Order:
			var meal_order = o as Order
			
			#if given_meal.meal_type == BowlPlate.Meal.RUINED:
				#var recent_order_submission_mistakes = []
				#recent_order_submission_mistakes.append(given_meal.order)
				#recent_order_submission_mistakes.append("This Meal Is Not A Proper Meal!")
				#mistake_history.append(recent_order_submission_mistakes)
					
			if !meal_order.check_expired() && given_meal.completed && given_meal.meal_type == meal_order.order:
				if given_meal.check_safe_to_eat_meal():
					current_money += meal_order.get_gain()
					reviews.append(meal_order.get_effecieny())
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
						#print("Floor Debris Contaminated Order Submitted")
					if given_meal.blood:
						recent_order_submission_mistakes.append("Blood Contaminated The Order, Heal Yourself And Ensure Your Knife Is Sharp!")
						review = review+"I noticed blood in my food, I think I caught something and might be dying soon"
					if given_meal.burnt_item:
						recent_order_submission_mistakes.append("Burnt Food Given Out, Make Sure Food Temps <= 180ºC!")
						review = review+"Thanks for the carbon in my meal!!!!"
						#print("Floor Debris Contaminated Order Submitted")
					review = "CUSTOMER NOTE (0 Stars):\n'"+review+"'"
					recent_order_submission_mistakes.append(review)
					reviews.append(0.00)
					mistake_history.append(recent_order_submission_mistakes)
					$BadOrderSFX.play()
					
				current_rating = calculate_reviews()
				given_meal.clear_plate()
				active_orders.erase(o)
				o.queue_free()
				meal_found = true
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

func _on_zone_body_entered(object: Node2D) -> void:
	if object is Chef_Player:
		var player = object as Chef_Player
		if player.is_holding_an_item():
			if player.get_held_item() is BowlPlate:
				var bowlplate = player.get_held_item() as BowlPlate
				check_order_submission(bowlplate)
