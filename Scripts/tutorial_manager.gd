class_name TutorialManager extends Node

const STEP_TRANSITION_DELAY := 0.3

# Types of mistakes that the player gets notified of
enum FallbackType {
	NONE,
	BLEEDING,
	BURNT_FOOD,
	CONTAMINATED_FOOD,
	DISH_RUINED,
	DISH_DIRTY,
	DIRTY_HANDS,
	CONTAMINATED_BOARD,
}

# Sequential Tutorial Step Messages, these are intended to go one-at-a-time but can be skipped or repeated based on certain conditions (like errors).
# Tweak these if I explained something poorly
const STEP_MESSAGES := {
	1: "Welcome to Please Eat Raw Chicken! Use 'WASD' to move around.",
	2: "This tutorial will guide you through creating a Caesar Salad [caesar_salad], visible in the Order Menu at the top left.",
	3: "Let's start with the cheese [cut_cheese]. Pick up the cheese [whole_cheese] from a countertop or cooler (on the right side of the kitchen) by pressing 'E'.",
	4: "Place the cheese on the dairy cutting board [dairy_board] by pressing 'E' on it.",
	5: "Press 'Q' on the cutting board to cut the cheese.",
	6: "Pick up the cheese from the cutting board, and place it on the dish [dish] at the top of the kitchen by pressing 'E' on it.",
	7: "Good job! Let's move onto the lettuce [cut_lettuce]. Pick up the lettuce [whole_lettuce] from a countertop or cooler, and place it in a sink [sink] by pressing 'E' on it.",
	8: "Produce must be washed before it is safe to eat. Press 'Q' on the sink to wash the lettuce, which also washes your hands! Note that this only cleans the dirt off the produce.",
	9: "Take the freshly cleaned lettuce out of the sink by pressing 'E' on it, and place it on the produce cutting board [produce_board].",
	10: "Press 'Q' on the cutting board to cut the lettuce.",
	11: "Pick up the lettuce from the cutting board, and place it on the dish with the cheese.",
	12: "Great! Note that you can add ingredients to dishes in any order, and you can move the cutting boards and dishes around to suit your preferences.",
	13: "Lastly, we will prepare the chicken [cut_cooked_chicken]. Pick up a piece of raw chicken [whole_raw_chicken] from a countertop or cooler.",
	14: "Note that raw chicken carries salmonella [salmonella]. Do not try to wash this off in a sink! Instead, cook it off by placing it on a stove [stove] on the left side of the kitchen.",
	15: "You can check the temperature of food cooking on a stove by pressing 'Q' on it. This brings up your meat thermometer.",
	16: "The safe-to-eat temperature for chicken is 74.0°C. Cook the chicken until it has reached that temperature, but don't let it get too high or else it will char!",
	17: "All the safe-to-eat temperatures can be found in the cookbook on page 5. Viewing the cookbook is done by pressing 'SPACE', and you can flip through pages using 'V' and 'B'.",
	18: "Feel free to explore the kitchen area while you wait for the chicken to fully cook. Note that just because a food LOOKS cooked does not mean it is safe-to-eat!",
	19: "Take the chicken out of the stove, place it on the cooked meat cutting board [cooked_meat_board], and cut it by pressing 'Q' on it.",
	20: "Cutting all these foods takes a real toll on your knife! Go to the knife sharpener [sharpener] and press 'Q' on it to make your knife good as new.",
	21: "Place your cut, cooked chicken [cut_cooked_chicken] on the dish to complete the Caesar Salad.",
	22: "Pick up the dish and bring it to the submission counter [submission_counter] to complete the order! Hopefully you don't get a bad review!",
	23: "After submitting an order, the plate comes back dirty. To clean it, pick it up and place it into a sink [sink] and press 'Q' to wash it off.",
	24: "Your kitchen has likely gotten pretty messy! Don't worry though, you can pick up the spray bottle [spray_bottle] (spawns at the top left) to disinfect surfaces by pressing 'Q' on them.",
	25: "One more order has come in, and an assistant chef [assistant_chef] has showed up to help you! Assign them a Caesar Salad ingredient using '1', '2', or '3'. Make sure there's a clean plate on a countertop!",
	26: "You're all set to run the kitchen! You can play around stress-free here for as long as you'd like. When you're ready, press 'ESC' to return to the main menu.",
}

# Should probably add fall-back step messages as a constant too, but I gotta get this done

var player: Chef_Player
var dish: BowlPlate
var ui: Node2D
var order_manager: Node2D
var friendly_chef: FriendlyChef
var station_manager: StationManager

var tutorial_initialized: bool = false

var current_step: int = 1
var pending_step: int = 0
var transition_timer: float = 0.0
var step_elapsed: float = 0.0

# Step-specific state variables
var moved_in_step1: bool = false
var step1_move_elapsed: float = 0.0
var first_order_spawned: bool = false
var step2_initial_held: Node = null
var tracked_sink_lettuce: Food = null
var stove_chicken_elapsed: float = 0.0
var thermometer_checked_chicken: bool = false
var step15_thermometer_elapsed: float = 0.0
var surface_disinfected_in_step24: bool = false
var second_order_spawned: bool = false
var ai_chef_assigned_in_step25: bool = false
var step25_assigned_elapsed: float = 0.0

# Fallback state variables
var fallbacks_enabled: bool = true
var active_fallback: FallbackType = FallbackType.NONE
var pre_fallback_step: int = 1
var fallback_triggered_dish_ruin: bool = false


''' ===== MAIN FUNCTIONS ===== '''

# Setup all required elts based on main_game objects
func setup(p_player: Chef_Player, p_dish: BowlPlate, p_ui: Node2D, p_order_manager: Node2D,
			p_friendly_chef: FriendlyChef, p_station_manager: StationManager) -> void:

	player = p_player
	dish = p_dish
	ui = p_ui
	order_manager = p_order_manager
	friendly_chef = p_friendly_chef
	station_manager = p_station_manager

	if ui != null and ui.has_signal("thermometer_triggered") and not ui.thermometer_triggered.is_connected(_on_thermometer_triggered):
		ui.thermometer_triggered.connect(_on_thermometer_triggered)
	if player != null and player.has_signal("surface_disinfected") and not player.surface_disinfected.is_connected(_on_surface_disinfected):
		player.surface_disinfected.connect(_on_surface_disinfected)
	if friendly_chef != null and friendly_chef.has_signal("ingredient_assigned") and not friendly_chef.ingredient_assigned.is_connected(_on_friendly_chef_assigned):
		friendly_chef.ingredient_assigned.connect(_on_friendly_chef_assigned)
	if order_manager != null and order_manager.has_signal("order_fulfilled") and not order_manager.order_fulfilled.is_connected(_on_order_fulfilled):
		order_manager.order_fulfilled.connect(_on_order_fulfilled)

	tutorial_initialized = true
	_enter_step(1)


# Main control of this whole thing, manages what step should appear
func _process(delta: float) -> void:
	if not tutorial_initialized or not is_instance_valid(player) or not is_instance_valid(ui):
		return

	# check fallbacks first so any mistakes interrupt the sequential steps immediately
	if fallbacks_enabled:
		var fallbacks := _collect_active_fallbacks()
		if not fallbacks.is_empty():
			if active_fallback == FallbackType.NONE:
				pre_fallback_step = pending_step if pending_step > 0 else current_step
				pending_step = 0
				transition_timer = 0.0
			var primary: Dictionary = fallbacks[0]
			active_fallback = primary["type"]
			ui.set_tutorial_message(primary["message"], true, fallbacks.size() - 1)
			return
		elif active_fallback != FallbackType.NONE:
			active_fallback = FallbackType.NONE
			var resume_step := _compute_resume_step_after_fallback()
			fallback_triggered_dish_ruin = false
			_enter_step(resume_step)
			return

	# handle the transition delay between sequential steps
	if pending_step > 0:
		transition_timer -= delta
		if transition_timer <= 0.0:
			var next_step := pending_step
			pending_step = 0
			transition_timer = 0.0
			_enter_step(next_step)
		return

	step_elapsed += delta
	var target_step := _evaluate_current_step(delta)
	if target_step > 0 and target_step != current_step:
		_queue_step_transition(target_step)


''' ===== CRITICAL HELPERS / HANDLERS ===== '''

func _queue_step_transition(target_step: int) -> void:
	var resolved := _resolve_skipped_steps(target_step)
	if resolved == current_step:
		return
	pending_step = resolved
	transition_timer = STEP_TRANSITION_DELAY


# Helper if a player already completed requirements for certain steps
func _resolve_skipped_steps(target_step: int) -> int:
	var step := target_step
	if step == 19 and _has_safe_cut_cooked_chicken():
		step = 20
	if step == 20 and player.sharpness >= 0.999 and not player.busy:
		step = 21
	return step


# Initialization and state changes for particular steps to be handled correctly
func _enter_step(step: int) -> void:
	current_step = _resolve_skipped_steps(step)
	pending_step = 0
	transition_timer = 0.0
	step_elapsed = 0.0

	match current_step:
		1:	# welcome message
			moved_in_step1 = false
			step1_move_elapsed = 0.0
		2:	# tutorial objective
			step2_initial_held = player.get_held_item()
			if not first_order_spawned and is_instance_valid(order_manager):
				first_order_spawned = true
				order_manager.spawn_tutorial_order()
		8:	# washing lettuce (produce in general)
			if not is_instance_valid(tracked_sink_lettuce):
				tracked_sink_lettuce = _find_unwashed_lettuce_in_sink()
		14: # tracking chicken temp
			stove_chicken_elapsed = 0.0
		15: # meat thermometer helpers
			thermometer_checked_chicken = false
			step15_thermometer_elapsed = 0.0
			if ui.checkingTemp and ui.checkingFood is Food and (ui.checkingFood as Food).item == Food.Item.Chicken:
				thermometer_checked_chicken = true
				step15_thermometer_elapsed = ui.timer
		24: # disinfection with spray bottle
			surface_disinfected_in_step24 = false
		25:	# AI chef introduction, stop fallback steps from interrupting once we get here
			fallbacks_enabled = false
			active_fallback = FallbackType.NONE
			fallback_triggered_dish_ruin = false
			ai_chef_assigned_in_step25 = false
			step25_assigned_elapsed = 0.0
			if is_instance_valid(friendly_chef):
				friendly_chef.set_tutorial_hidden(false, player.global_position)
			if not second_order_spawned and is_instance_valid(order_manager):
				second_order_spawned = true
				order_manager.spawn_tutorial_order()

	ui.set_tutorial_message(STEP_MESSAGES.get(current_step, ""), false, 0)


# Handles step progression (sequential and skipping) and where to go back to after a mistake (fall-back)
func _evaluate_current_step(delta: float) -> int:
	var held := player.get_held_item()

	match current_step:
		1:	# welcome message, ensure the player moves
			if (Input.is_action_pressed("p1_move_up")
				or Input.is_action_pressed("p1_move_down")
				or Input.is_action_pressed("p1_move_left")
				or Input.is_action_pressed("p1_move_right")):
				moved_in_step1 = true
			if moved_in_step1:
				step1_move_elapsed += delta
				if step1_move_elapsed >= 2.0:
					return 2
		2:	# tutorial objective (skippable by picking something up)
			if step_elapsed >= 6.0:
				return 3
			if held is Food and held != step2_initial_held:
				return 3
		3:	# picking up cheese
			if _dish_has_clean_cut_item(Food.Item.Cheese):
				return 7
			if _has_clean_cut_cheese_anywhere():
				return 6
			if _get_clean_food_on_clean_board(Food.Item.Cheese, CuttingBoard.BoardType.BakeDairy, false) != null:
				return 5
			if held is Food and (held as Food).item == Food.Item.Cheese and not (held as Food).is_contaminated():
				return 6 if (held as Food).cut else 4
		4:	# placing cheese on cutboard
			if _dish_has_clean_cut_item(Food.Item.Cheese):
				return 7
			if held is Food and (held as Food).item == Food.Item.Cheese and (held as Food).cut and not (held as Food).is_contaminated():
				return 6
			var cheese_on_board := _get_clean_food_on_clean_board(Food.Item.Cheese, CuttingBoard.BoardType.BakeDairy)
			if cheese_on_board != null:
				return 6 if cheese_on_board.cut else 5
		5:	# cutting the cheese (lol)
			if _dish_has_clean_cut_item(Food.Item.Cheese):
				return 7
			var cut_cheese_on_board := _get_clean_food_on_clean_board(Food.Item.Cheese, CuttingBoard.BoardType.BakeDairy, true)
			if cut_cheese_on_board != null and not player.busy:
				return 6
			if _get_clean_food_on_clean_board(Food.Item.Cheese, CuttingBoard.BoardType.BakeDairy) == null and not _has_clean_cut_cheese_anywhere():
				if held is Food and (held as Food).item == Food.Item.Cheese and not (held as Food).is_contaminated():
					return 4
				return 3
		6:	# adding cheese to the dish
			if _dish_has_clean_cut_item(Food.Item.Cheese):
				return 7
			if not _has_clean_cut_cheese_anywhere():
				return 3
		7:	# placing lettuce in a sink
			if _dish_has_clean_cut_item(Food.Item.Lettuce):
				return 12
			if _has_clean_washed_cut_lettuce_anywhere():
				return 11
			if _get_clean_washed_lettuce_on_clean_board(false) != null:
				return 10
			if _has_clean_washed_lettuce_anywhere():
				return 9
			var sink_lettuce := _find_unwashed_lettuce_in_sink()
			if sink_lettuce != null:
				tracked_sink_lettuce = sink_lettuce
				return 8
		8:	# washing lettuce (produce)
			if _dish_has_clean_cut_item(Food.Item.Lettuce):
				return 12
			var sink_lettuce := tracked_sink_lettuce if _is_lettuce_in_any_sink(tracked_sink_lettuce) else _find_any_lettuce_in_sink()
			if sink_lettuce != null:
				if sink_lettuce.washed and not sink_lettuce.is_contaminated() and not player.busy:
					return 9
			else:
				if _has_clean_washed_cut_lettuce_anywhere():
					return 11
				if _get_clean_washed_lettuce_on_clean_board(false) != null:
					return 10
				if _has_clean_washed_lettuce_anywhere():
					return 9
				return 7
		9:	# placing lettuce on cboard
			if _dish_has_clean_cut_item(Food.Item.Lettuce):
				return 12
			if _has_clean_washed_cut_lettuce_anywhere():
				return 11
			var board_lettuce := _get_clean_washed_lettuce_on_clean_board()
			if board_lettuce != null:
				return 11 if board_lettuce.cut else 10
			if not _has_clean_washed_lettuce_anywhere():
				return 7
		10:	# cutting the lettuce
			if _dish_has_clean_cut_item(Food.Item.Lettuce):
				return 12
			var cut_board_lettuce := _get_clean_washed_lettuce_on_clean_board(true)
			if cut_board_lettuce != null and not player.busy:
				return 11
			if _get_clean_washed_lettuce_on_clean_board() == null and not _has_clean_washed_cut_lettuce_anywhere():
				if _has_clean_washed_lettuce_anywhere():
					return 9
				return 7
		11:	# adding lettuce to the dish
			if _dish_has_clean_cut_item(Food.Item.Cheese) and _dish_has_clean_cut_item(Food.Item.Lettuce):
				return 12
			if not _has_clean_washed_cut_lettuce_anywhere():
				return 7
		12:	# info about moving items
			if step_elapsed >= 7.0:
				return 13
			if held is Food and (held as Food).item == Food.Item.Chicken and not (held as Food).cooked:
				return 13
		13:	# picking up raw chicken, lots of skips due to this being very fuckup-able
			if is_instance_valid(order_manager) and order_manager.tutorial_orders_fulfilled >= 1:
				return 23
			if _is_valid_completed_caesar_salad(dish):
				return 22
			if _has_safe_cooked_chicken():
				return 19
			if _has_raw_chicken_on_stove():
				return 15
			if held is Food and (held as Food).item == Food.Item.Chicken and not (held as Food).cooked and not _is_food_abnormally_contaminated(held as Food):
				return 14
		14: # placing chicken on a stove
			if _has_safe_cooked_chicken():
				return 19
			if _has_raw_chicken_on_stove():
				stove_chicken_elapsed += delta
				if stove_chicken_elapsed >= 1.0:
					return 15
			else:
				stove_chicken_elapsed = 0.0
		15:	# meat thermometer
			if _has_safe_cooked_chicken():
				return 19
			if thermometer_checked_chicken:
				step15_thermometer_elapsed += delta
				if step15_thermometer_elapsed >= 1.0:
					return 16
			elif not _has_raw_chicken_on_stove():
				if _has_valid_raw_chicken_anywhere():
					return 14
				return 13
		16:	# safe-to-eat temp info
			if _has_safe_cooked_chicken():
				return 19
			if step_elapsed >= 7.0:
				return 17
		17: # cookbook info
			if _has_safe_cooked_chicken():
				return 19
			if step_elapsed >= 7.0:
				return 18
		18: # waiting for safe-to-eat chicken
			if _has_safe_cooked_chicken():
				return 19
			if not _has_raw_chicken_on_stove():
				if _has_valid_raw_chicken_anywhere():
					return 14
				return 13
		19: # getting cut cooked chicken
			if _has_safe_cut_cooked_chicken() and not player.busy:
				return 20
			if not _has_safe_cooked_chicken() and not _has_raw_chicken_on_stove():
				return 13
		20: # sharpening knife
			if player.sharpness >= 0.999 and not player.busy:
				return 21
		21: # caesar salad dish done, not ruined (fallback if so)
			if is_instance_valid(order_manager) and order_manager.tutorial_orders_fulfilled >= 1:
				return 23
			if _is_valid_completed_caesar_salad(dish):
				return 22
			if not _has_safe_cut_cooked_chicken() and not _has_raw_chicken_on_stove():
				if _has_safe_cooked_chicken():
					return 19
				return 13
		22: # dish submission
			if is_instance_valid(order_manager) and order_manager.tutorial_orders_fulfilled >= 1:
				return 23
		23: # dish cleaning (non-fallback version)
			if is_instance_valid(dish) and dish.held_item.is_empty() and not dish.is_contaminated() and not player.busy:
				return 24
		24: # surface disinfection
			if surface_disinfected_in_step24 or step_elapsed >= 16.0:
				return 25
		25: # ai chef introduction
			if ai_chef_assigned_in_step25:
				step25_assigned_elapsed += delta
				if step25_assigned_elapsed >= 6.0:
					return 26
		26: # final step, dicking around in the tutorial, can't go further from here
			pass

	return 0


''' ===== FALL-BACK STEP DETECTION AND RESOLUTION ===== '''

# See what fall-back steps should be active, ordered from what should appear first
func _collect_active_fallbacks() -> Array[Dictionary]:
	var active_fallback_arr: Array[Dictionary] = []
	var order_one_done: bool = is_instance_valid(order_manager) and order_manager.tutorial_orders_fulfilled >= 1

	# 1. Bleeding
	if player.bleeding or (active_fallback == FallbackType.BLEEDING and player.busy):
		active_fallback_arr.append({
			"type": FallbackType.BLEEDING,
			"message": "OMG!!! You've cut yourself! Go to the first aid station [first_aid] at the top left and press 'Q' on it to patch yourself up!"
		})

	# 2. Burnt food (not already inside dish)
	var burnt_food := _find_priority_burnt_food()
	if burnt_food != null:
		active_fallback_arr.append({
			"type": FallbackType.BURNT_FOOD,
			"message": "The %s has been burnt from being left on the stove for too long! Bring it to a trash can [trash] and press 'E' on it to throw it out." % _food_display_name(burnt_food)
		})

	# early exit if the first order has already been done
	if order_one_done:
		return active_fallback_arr

	# 3. Contaminated food (outside a dish, not burnt)
	var contam_food := _find_priority_contaminated_food()
	if contam_food != null:
		active_fallback_arr.append({
			"type": FallbackType.CONTAMINATED_FOOD,
			"message": "The %s has been contaminated! Bring it to a trash can [trash] and press 'E' on it to throw it out." % _food_display_name(contam_food)
		})

	# 4. Contaminated or Ruined Dish that holds items
	if is_instance_valid(dish) and _is_dish_ruined_for_tutorial(dish):
		fallback_triggered_dish_ruin = true
		active_fallback_arr.append({
			"type": FallbackType.DISH_RUINED,
			"message": "The dish has been ruined! Bring it to a trash can [trash] and press 'E' on it to clear all of its contents."
		})

	# 5. Contaminated Dish with no items
	if is_instance_valid(dish) and dish.held_item.is_empty() and (dish.is_contaminated() or (active_fallback == FallbackType.DISH_DIRTY and player.busy)):
		active_fallback_arr.append({
			"type": FallbackType.DISH_DIRTY,
			"message": "The dish is dirty. Bring it to a sink [sink] and press 'E' on it to place the dish in it, then press 'Q' to clean the dish (and your hands)."
		})

	# 6. Dirty hands (suppressed during required raw meat / produce handling)
	if (_player_has_dirty_hands() and not _should_suppress_dirty_hands()) or (active_fallback == FallbackType.DIRTY_HANDS and player.busy):
		active_fallback_arr.append({
			"type": FallbackType.DIRTY_HANDS,
			"message": "Your hands are dirty from holding a contaminated item. Go to a sink [sink] and press 'Q' on it while holding nothing to wash your hands."
		})

	# 7. Contaminated cutting board (ignore salmonella / e.coli on RawMeat board)
	var contam_board := _find_priority_contaminated_board()
	if contam_board != null:
		var msg := "The %s cutting board has been contaminated! Pick up the spray bottle [spray_bottle] (spawns at the top left), bring it to the cutting board, and press 'Q' on it to disinfect it." % _board_display_name(contam_board)
		if not contam_board.held_item.is_empty():
			msg += " Remove any food from it first!"
		active_fallback_arr.append({
			"type": FallbackType.CONTAMINATED_BOARD,
			"message": msg
		})

	return active_fallback_arr


# Helper for what step to go back to after resolving all present fallback steps
func _compute_resume_step_after_fallback() -> int:
	if fallback_triggered_dish_ruin:
		return 3

	if pre_fallback_step >= 3 and pre_fallback_step <= 6:
		return 3
	if pre_fallback_step >= 7 and pre_fallback_step <= 11:
		return 7
	if pre_fallback_step >= 13 and pre_fallback_step <= 21:
		if _has_safe_cooked_chicken():
			return maxi(19, pre_fallback_step)
		if _has_raw_chicken_on_stove():
			return 15 if pre_fallback_step <= 14 else pre_fallback_step
		return 13

	return pre_fallback_step


''' ===== SIGNAL HANDLING ===== '''

func _on_thermometer_triggered(food: Food) -> void:
	if current_step == 15 and food != null and food.item == Food.Item.Chicken:
		thermometer_checked_chicken = true


func _on_surface_disinfected(target: Node2D) -> void:
	if current_step == 24 and (target is Countertop or target is CuttingBoard or target is Stove):
		surface_disinfected_in_step24 = true


func _on_friendly_chef_assigned(_ing: Food.Item, _assigned_by_player: int) -> void:
	if current_step == 25:
		ai_chef_assigned_in_step25 = true


func _on_order_fulfilled(_meal_type: BowlPlate.Meal, _was_safe: bool) -> void:
	pass


''' ===== QUERY HELPERS (more situational) ===== '''

func _get_active_foods() -> Array[Food]:
	var result: Array[Food] = []
	for node in get_tree().get_nodes_in_group("foods"):
		if is_instance_valid(node) and not node.is_queued_for_deletion() and node is Food:
			result.append(node as Food)
	return result


func _get_active_boards() -> Array[CuttingBoard]:
	var result: Array[CuttingBoard] = []
	for node in get_tree().get_nodes_in_group("cutting_boards"):
		if is_instance_valid(node) and not node.is_queued_for_deletion() and node is CuttingBoard:
			result.append(node as CuttingBoard)
	return result


func _is_food_inside_dish(food: Food) -> bool:
	if not is_instance_valid(food):
		return false
	if food.container is BowlPlate:
		return true
	return is_instance_valid(dish) and dish.held_item.has(food)


# Only returns true if a food contaminant is not intrinsic, i.e., salmonella chicken is ignored, dirty chicken isnt
func _is_food_abnormally_contaminated(f: Food) -> bool:
	if not is_instance_valid(f):
		return false
	if f.item == Food.Item.Chicken and not f.cooked:
		return f.e_coli or f.floor_debris or f.blood
	if (f.item == Food.Item.Beef or f.item == Food.Item.Pork) and not f.cooked:
		return f.salmonella or f.floor_debris or f.blood
	if f.food_type == Food.FoodTypes.Vegetable and not f.washed:
		return f.salmonella or f.e_coli or f.blood
	return f.is_contaminated()


# Similar to above, but for the raw meat cutting board
func _is_board_abnormally_contaminated(board: CuttingBoard) -> bool:
	if not is_instance_valid(board):
		return false
	if board.type == CuttingBoard.BoardType.RawMeat:
		return board.floor_debris or board.blood
	return board.is_contaminated()


func _player_has_dirty_hands() -> bool:
	return (player.hands_salmonella
		or player.hands_e_coli
		or player.hands_floor_debris
		or player.hands_blood)


# Don't do the dirty hands fallback step if it was forced
func _should_suppress_dirty_hands() -> bool:
	if player.hands_blood:
		return false
	var held := player.get_held_item()
	if held is Food:
		var f := held as Food
		if f.item == Food.Item.Chicken and not f.cooked:
			return player.hands_salmonella and not player.hands_e_coli and not player.hands_floor_debris
		if (f.item == Food.Item.Beef or f.item == Food.Item.Pork) and not f.cooked:
			return player.hands_e_coli and not player.hands_salmonella and not player.hands_floor_debris
		if f.food_type == Food.FoodTypes.Vegetable and not f.washed:
			return player.hands_floor_debris and not player.hands_salmonella and not player.hands_e_coli
	elif held == null:
		if (
			player.hands_floor_debris
			and not player.hands_salmonella
			and not player.hands_e_coli
			and _has_unwashed_vegetable_in_sink()
		):
			return true
	return false


func _has_unwashed_vegetable_in_sink() -> bool:
	if station_manager == null:
		return false
	for s in station_manager.sinks:
		if is_instance_valid(s) and not s.held_item.is_empty():
			var item = s.held_item[0]
			if item is Food and (item as Food).food_type == Food.FoodTypes.Vegetable and not (item as Food).washed:
				return true
	return false


func _find_priority_burnt_food() -> Food:
	var fallback_match: Food = null
	var target_item := _current_phase_food_item()
	for f in _get_active_foods():
		if _is_food_inside_dish(f):
			continue
		if f.burnt:
			if f.item == target_item:
				return f
			if fallback_match == null:
				fallback_match = f
	return fallback_match


func _find_priority_contaminated_food() -> Food:
	var fallback_match: Food = null
	var target_item := _current_phase_food_item()
	for f in _get_active_foods():
		if _is_food_inside_dish(f) or f.burnt:
			continue
		if _is_food_abnormally_contaminated(f):
			if f.item == target_item:
				return f
			if fallback_match == null:
				fallback_match = f
	return fallback_match


func _find_priority_contaminated_board() -> CuttingBoard:
	var fallback_match: CuttingBoard = null
	var target_type := _current_phase_board_type()
	for board in _get_active_boards():
		if _is_board_abnormally_contaminated(board):
			if int(board.type) == target_type:
				return board
			if fallback_match == null:
				fallback_match = board
	return fallback_match


# Maps what ingredient (food) was being prepared based on sequential step num
func _current_phase_food_item() -> int:
	var step := pre_fallback_step if active_fallback != FallbackType.NONE else current_step
	if step >= 3 and step <= 6:
		return Food.Item.Cheese
	if step >= 7 and step <= 11:
		return Food.Item.Lettuce
	if step >= 13 and step <= 21:
		return Food.Item.Chicken
	return -1


# Similar to above but for cutting boards
func _current_phase_board_type() -> int:
	var step := pre_fallback_step if active_fallback != FallbackType.NONE else current_step
	if step >= 3 and step <= 6:
		return CuttingBoard.BoardType.BakeDairy
	if step >= 7 and step <= 11:
		return CuttingBoard.BoardType.FruitVeg
	if step >= 13 and step <= 21:
		return CuttingBoard.BoardType.CookedMeat
	return -1


func _is_dish_ruined_for_tutorial(p_dish: BowlPlate) -> bool:
	if not is_instance_valid(p_dish) or p_dish.held_item.is_empty():
		return false
	if p_dish.container is SubmissionCountertop and (p_dish.container as SubmissionCountertop).is_submitting:
		return false
	if (p_dish.is_contaminated()
		or p_dish.burnt_item
		or p_dish.undercooked_chicken
		or p_dish.undercooked_pork
		or p_dish.meal_type == BowlPlate.Meal.RUINED
		or p_dish.meal_type == BowlPlate.Meal.BanhMi
		or p_dish.meal_type == BowlPlate.Meal.Pasta):
		return true

	var seen: Dictionary = {}
	for obj in p_dish.held_item:
		if not (obj is Food):
			return true
		var f := obj as Food
		if seen.has(f.item):
			return true
		seen[f.item] = true
		if f.burnt or f.is_contaminated() or not f.cut:
			return true
		match f.item:
			Food.Item.Cheese:
				pass
			Food.Item.Lettuce:
				if not f.washed:
					return true
			Food.Item.Chicken:
				if not f.cooked:
					return true
			_:
				return true
	return false


func _is_valid_completed_caesar_salad(p_dish: BowlPlate) -> bool:
	if not is_instance_valid(p_dish):
		return false
	if _is_dish_ruined_for_tutorial(p_dish):
		return false
	return (
		p_dish.completed
		and p_dish.meal_type == BowlPlate.Meal.CaesarSalad
		and p_dish.check_safe_to_eat_meal()
	)


func _dish_has_clean_cut_item(item_type: Food.Item) -> bool:
	if not is_instance_valid(dish) or _is_dish_ruined_for_tutorial(dish):
		return false
	for obj in dish.held_item:
		if obj is Food:
			var f := obj as Food
			if f.item == item_type and f.cut and not f.burnt and not f.is_contaminated():
				if item_type == Food.Item.Lettuce and not f.washed:
					continue
				if item_type == Food.Item.Chicken and not f.cooked:
					continue
				return true
	return false


func _get_clean_food_on_clean_board(item_type: Food.Item, board_type: CuttingBoard.BoardType,
	require_cut: Variant = null) -> Food:

	for board in _get_active_boards():
		if board.type != board_type or board.is_contaminated():
			continue
		if not board.held_item.is_empty() and board.held_item[0] is Food:
			var f := board.held_item[0] as Food
			if f.item == item_type and not f.burnt and not f.is_contaminated():
				if require_cut == null or f.cut == require_cut:
					return f
	return null


''' ===== FINDERS (does an item exist?) (still query helpers) ===== '''

func _has_clean_cut_cheese_anywhere() -> bool:
	for f in _get_active_foods():
		if f.item == Food.Item.Cheese and f.cut and not f.burnt and not f.is_contaminated():
			if f.container is CuttingBoard and (f.container as CuttingBoard).is_contaminated():
				continue
			return true
	return false


func _find_unwashed_lettuce_in_sink() -> Food:
	if station_manager == null:
		return null
	for s in station_manager.sinks:
		if is_instance_valid(s) and not s.held_item.is_empty() and s.held_item[0] is Food:
			var f := s.held_item[0] as Food
			if f.item == Food.Item.Lettuce and not f.washed and not f.burnt and not _is_food_abnormally_contaminated(f):
				return f
	return null


func _find_any_lettuce_in_sink() -> Food:
	if station_manager == null:
		return null
	for s in station_manager.sinks:
		if is_instance_valid(s) and not s.held_item.is_empty() and s.held_item[0] is Food:
			var f := s.held_item[0] as Food
			if f.item == Food.Item.Lettuce:
				return f
	return null


func _is_lettuce_in_any_sink(f: Food) -> bool:
	return is_instance_valid(f) and not f.is_queued_for_deletion() and f.container is Sink


func _has_clean_washed_lettuce_anywhere() -> bool:
	for f in _get_active_foods():
		if f.item == Food.Item.Lettuce and f.washed and not f.burnt and not f.is_contaminated():
			if f.container is CuttingBoard and (f.container as CuttingBoard).is_contaminated():
				continue
			return true
	return false


func _has_clean_washed_cut_lettuce_anywhere() -> bool:
	for f in _get_active_foods():
		if f.item == Food.Item.Lettuce and f.washed and f.cut and not f.burnt and not f.is_contaminated():
			if f.container is CuttingBoard and (f.container as CuttingBoard).is_contaminated():
				continue
			return true
	return false


func _get_clean_washed_lettuce_on_clean_board(require_cut: Variant = null) -> Food:
	var f := _get_clean_food_on_clean_board(Food.Item.Lettuce, CuttingBoard.BoardType.FruitVeg, require_cut)
	if f != null and f.washed:
		return f
	return null


func _has_valid_raw_chicken_anywhere() -> bool:
	for f in _get_active_foods():
		if f.item == Food.Item.Chicken and not f.cooked and not f.burnt and not _is_food_abnormally_contaminated(f):
			if not _is_food_inside_dish(f):
				return true
	return false


func _has_raw_chicken_on_stove() -> bool:
	if station_manager == null:
		return false
	for s in station_manager.stoves:
		if is_instance_valid(s) and not s.held_item.is_empty() and s.held_item[0] is Food:
			var f := s.held_item[0] as Food
			if f.item == Food.Item.Chicken and not f.cooked and not f.burnt and not _is_food_abnormally_contaminated(f):
				return true
	return false


func _has_safe_cooked_chicken() -> bool:
	for f in _get_active_foods():
		if f.item == Food.Item.Chicken and f.cooked and not f.burnt and not f.is_contaminated():
			if f.container is CuttingBoard and (f.container as CuttingBoard).is_contaminated():
				continue
			return true
	return false


func _has_safe_cut_cooked_chicken() -> bool:
	for f in _get_active_foods():
		if f.item == Food.Item.Chicken and f.cooked and f.cut and not f.burnt and not f.is_contaminated():
			if f.container is CuttingBoard and (f.container as CuttingBoard).is_contaminated():
				continue
			return true
	return false


''' ===== STRING FORMATTING HELPERS ===== '''

func _food_display_name(f: Food) -> String:
	match f.item:
		Food.Item.Chicken:
			return "Cooked Chicken" if f.cooked else "Raw Chicken"
		Food.Item.Cheese:
			return "Cheese"
		Food.Item.Lettuce:
			return "Lettuce"
		Food.Item.Beef:
			return "Beef"
		Food.Item.Pork:
			return "Pork"
		Food.Item.Carrot:
			return "Carrot"
		Food.Item.Tomato:
			return "Tomato"
		Food.Item.Cucumber:
			return "Cucumber"
		Food.Item.Bread:
			return "Bread"
		Food.Item.Tortilla:
			return "Tortilla"
		Food.Item.Pasta:
			return "Pasta"
		Food.Item.Bell_Pepper:
			return "Bell Pepper"
		Food.Item.Cream:
			return "Cream"
	return "Food"


func _board_display_name(board: CuttingBoard) -> String:
	match board.type:
		CuttingBoard.BoardType.RawMeat:
			return "raw meat"
		CuttingBoard.BoardType.CookedMeat:
			return "cooked meat"
		CuttingBoard.BoardType.SeaMeat:
			return "seafood"
		CuttingBoard.BoardType.BakeDairy:
			return "dairy"
		CuttingBoard.BoardType.FruitVeg:
			return "produce"
		CuttingBoard.BoardType.RootsUnwashed:
			return "roots"
		CuttingBoard.BoardType.FreeFrom:
			return "allergen-free"
	return "cutting"
