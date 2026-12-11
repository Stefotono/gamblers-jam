extends Area3D

func _ready() -> void:
	body_entered.connect(_entered)

func _entered (body : Node3D) -> void:
			print("saw a body !!",body)
			body.die()
