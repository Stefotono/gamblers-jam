extends Node3D

@export var player : Node3D
var spawn_point : Vector3

func _ready() -> void:
	spawn_point = player.global_position

func restart () -> void:
	# player calls restart on themselves already.
	player.global_position = spawn_point
	
	for enemy in get_tree().get_nodes_in_group("enemies"):
		enemy.restart()
