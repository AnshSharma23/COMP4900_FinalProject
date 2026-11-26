extends Node2D

@onready var stations = [
	$Countertop
]

#temp
@export var chef: CharacterBody2D

func _ready():
	chef.GoToStation(stations[0])
	pass

func SwapStation(tempChef: Node2D):
	#tempChef.GoToStation(stations[1])
	pass
