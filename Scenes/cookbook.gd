extends Node2D

var s_c_chicken_t = str(Food.CHICKEN_CUT_SAFE_TEMP)
var s_w_chicken_t = str(Food.CHICKEN_WHOLE_SAFE_TEMP)
var s_c_pork_t = str(Food.BEEF_PORK_CUT_SAFE_TEMP)
var s_w_pork_t = str(Food.BEEF_PORK_WHOLE_SAFE_TEMP)
var s_pasta_t = str(Food.PASTA_SAFE_TEMP)
var tomato_sauce_t = str(Food.TOMATO_SAUCE_OPTIMAL_TEMP)
var burn_t = str(Food.BURN_TEMP)

var cookbook_hide = true

var cookbook_pages= []
var current_page = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Can make a loop to automatically add the cookbook nodes to cookbook_pages later (HARDCODED)
	cookbook_pages.append($Cookbook/Cover)
	cookbook_pages.append($Cookbook/Controls)
	cookbook_pages.append($Cookbook/HowToPlay)
	cookbook_pages.append($Cookbook/Conaminants)
	cookbook_pages.append($Cookbook/PlayerIndicators)
	cookbook_pages.append($Cookbook/WorldItems)
	cookbook_pages.append($Cookbook/TemperatureSafety)
	cookbook_pages.append($Cookbook/CaesarSaladAssembly)
	cookbook_pages.append($Cookbook/BanhMiAssembly)
	cookbook_pages.append($Cookbook/PastaAssembly)
	cookbook_pages.append($Cookbook/Mistakes)
	cookbook_pages.append($Cookbook/CuttingBoards)
	cookbook_pages.append($Cookbook/AiChef)
	
	for p in cookbook_pages:
		p.visible = false
	cookbook_pages.get(0).visible = true
	
	#Set temperature strings
	$Cookbook/TemperatureSafety/SafeTemps.text = "Safe To Eat Temperatures:
	Cut Chicken Breast = "+s_c_chicken_t+"ºC
	Whole Chicken Breast = "+s_w_chicken_t+"ºC
	Cut Pork = "+s_w_pork_t+"ºC
	Whole Pork Piece = "+s_w_pork_t+"ºC
	Fresh Pasta (Eggs) = "+s_pasta_t+"ºC\n****FOOD BURNS ABOVE "+burn_t+"ºC****
	\nCreating Optimal Tomato Sauce:
	Tomato Sauce = "+tomato_sauce_t+"ºC"

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("cookbook_toggle"):
		cookbook_hide = !cookbook_hide
	
	if !cookbook_hide:
		$Cookbook.offset.y = 0.0
	else:
		$Cookbook.offset.y = 245.0
	
	if Input.is_action_just_pressed("cookbook_forward"):
		current_page = (current_page + 1) % cookbook_pages.size()
		for p in cookbook_pages:
			p.visible = false
		cookbook_pages.get(current_page).visible = true
	
	if Input.is_action_just_pressed("cookbook_backward"):
		current_page = (current_page - 1) % cookbook_pages.size()
		if current_page < 0:
			current_page = cookbook_pages.size() + current_page
		print(current_page)
		for p in cookbook_pages:
			p.visible = false
		cookbook_pages.get(current_page).visible = true
	
	$Cookbook/PageNum.text = "("+str(current_page+1)+"/"+str(cookbook_pages.size())+")"
	pass # Replace with function body.

func toggle_TopPrompt(state:bool):
	$Cookbook/Title.visible = state
	$Cookbook/PageNum.visible = state
