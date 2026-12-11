extends StaticBody3D

@onready var visual: MeshInstance3D = $Visual

func restart () -> void:
	process_mode = Node.PROCESS_MODE_INHERIT
	visual.show()
	visual.scale = Vector3.ONE*0.5

func die () -> void:
	process_mode = Node.PROCESS_MODE_DISABLED
	visual.scale = Vector3(1.8,0.1,1.8)
	print("Squishh !")
