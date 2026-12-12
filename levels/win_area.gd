extends Area3D

@onready var canvas_layer: CanvasLayer = $CanvasLayer
@onready var score: Label = $CanvasLayer/Control/MarginContainer/HBoxContainer/VBoxContainer/Score
@onready var music: AudioStreamPlayer = $"../Music"

func _ready() -> void:
	body_entered.connect(_entered)

func _entered (body : Node3D) -> void:
			music.stop()
			canvas_layer.show()
			score.text = str(body.score)
			body.process_mode = Node.PROCESS_MODE_DISABLED
