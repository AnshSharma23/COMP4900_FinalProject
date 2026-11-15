extends Area2D

var occupied = false
var occupants = []

@onready var manager = %StationManager

func _on_body_entered(body: Node2D):
	if body.is_in_group("chefs"):
		print(name + " occupied")
		occupied = true
		occupants.append(body)

func _on_body_exited(body: Node2D):
	if body.is_in_group("chefs"):
		print(name + " unoccupied")
		occupied = false
		occupants.erase(body)
		var chef := body as CharacterBody2D
		manager.SwapStation(chef)
