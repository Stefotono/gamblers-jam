@tool
extends RayCast3D

@onready var shadow: Node3D = $Shadow

func _process(_delta: float) -> void:
	shadow.global_position = get_collision_point()
