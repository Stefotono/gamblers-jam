extends StaticBody3D

@onready var die_visuals: Node3D = $DieVisuals
@onready var visual: MeshInstance3D = $Visual

func restart () -> void:
	process_mode = Node.PROCESS_MODE_INHERIT
	visual.show()
	die_visuals.hide()
	die_visuals._reset()

func die () -> void:
	process_mode = Node.PROCESS_MODE_DISABLED
	visual.hide()
	print("Explodeee !")
	die_visuals.show()
	die_visuals._explode()
