extends Node2D

@export var world_start : Node3D
@export var world_end : Node3D
@export var thing : Node3D

@export var slider: Slider

var cam : Camera3D
var thing_inital_pos : Vector3

func _ready() -> void:
	
	cam = get_tree().root.get_camera_3d()
	thing_inital_pos = thing.global_position
	
	world_start.top_level = true
	world_end.top_level = true
	
	slider.value_changed.connect(
		
		func _move (_value: float) -> void:
			
			thing.position = world_start.global_position.lerp(
				world_end.global_position, slider.ratio))
	

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("slide_up"):
		slider.value += 1
	elif event.is_action_pressed("slide_down"):
		slider.value -= 1

#func _process(delta: float) -> void:
	#if not cam.is_position_behind(thing_inital_pos):
		#position = cam.unproject_position(thing_inital_pos)
