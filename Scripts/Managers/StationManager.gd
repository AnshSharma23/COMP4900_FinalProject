extends Node2D

@onready var stations = [
	$Station1,
	$Station2
]

#temp
@export var chef: CharacterBody2D

func _ready():
	chef.GoToStation(stations[0])

func SwapStation(tempChef: Node2D):
	tempChef.GoToStation(stations[1])
