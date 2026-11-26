class_name StationManager extends Node2D

@onready var stations = [
	$Countertop
]

@onready var spawners = [
	$ChickenSpawner,
	$LettuceSpawner,
	$CheeseSpawner
]

func GetFridge(food: Food.Item):
	for f in spawners:
		if f.food_item == food:
			return f
	print("ERROR: fridge not found")
	return spawners.get(0)
