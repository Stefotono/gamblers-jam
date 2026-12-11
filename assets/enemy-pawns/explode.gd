@tool
extends Node3D

var exploded : bool = false
@onready var gravity : Vector3 = get_parent().get_gravity()

@export_tool_button("Explode") var act_exp = _explode
@export_tool_button("Reset") var act_reset = _reset

@export var particles : CPUParticles3D
var cam : Camera3D

func _ready() -> void:
	for child in get_children():
		child.set_meta("velocity",Vector3.ZERO)
	
	cam = get_tree().root.get_camera_3d()
	
	_reset()

func _reset () -> void:
	for child : Node3D in get_children():
		child.position = Vector3.ZERO
		child.rotation = Vector3.ZERO
		child.set_meta("velocity",Vector3.ZERO)
	
	exploded = false

func _explode () -> void:
	exploded = true
	particles.emitting = true
	
	var up : = Vector3.UP
	for child : Node3D in get_children():
		var dir_to_cam : = child.global_position.direction_to(cam.global_position)
		
		child.set_meta("velocity",Vector3(
			randf_range(-1,1),
			randf_range(-1,1),
			randf_range(-1,1)).normalized().slerp(dir_to_cam, 0.25).slerp(up, 0.5) * randf_range(10, 30))
		
		child.set_meta("rot_dir",Vector3(
			randf_range(-1,1),
			randf_range(-1,1),
			randf_range(-1,1)).normalized())

func _process(delta: float) -> void:
	if not exploded: return
	
	for child : Node3D in get_children():
		var vel : Vector3 = child.get_meta("velocity")
		var rot_dir : Vector3 = child.get_meta("rot_dir")
		vel += gravity * 0.1
		vel = MathUtil.expDecayVec3(vel, Vector3.ZERO, 1, delta)
		
		child.rotate_object_local(rot_dir, delta*3.0)
		
		child.set_meta("velocity", vel)
		child.position += vel * delta
