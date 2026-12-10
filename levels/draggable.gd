extends Area3D

@onready var cube: UBMeshInstance3D = $".."


var holding : bool = false
var screen_mouse_pos : Vector2 = Vector2.ZERO

func _on_input_event(camera: Node, event: InputEvent, event_position: Vector3, normal: Vector3, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MouseButton.MOUSE_BUTTON_LEFT:
			holding = true

func _unhandled_input(event: InputEvent) -> void:
	if holding:
		if event is InputEventMouseButton and event.is_released():
			if event.button_index == MouseButton.MOUSE_BUTTON_RIGHT:
				holding = false
	
	if event is InputEventMouseMotion:
		screen_mouse_pos = event.position

func _process(delta: float) -> void:
	if holding:
		
		var camera : = get_window().get_camera_3d()
		
		var drag_pos : = Geometry3D.get_closest_points_between_segments(
			camera.project_ray_origin(screen_mouse_pos),
			camera.project_ray_origin(screen_mouse_pos)+\
				camera.project_ray_normal(screen_mouse_pos),
			cube.global_position+Vector3(100,0,0),
			cube.global_position+Vector3(-100,0,0)
		)
		
		cube.global_position = drag_pos[0]
