extends StaticBody3D

func restart () -> void:
	process_mode = Node.PROCESS_MODE_INHERIT
	show()

func die () -> void:
	process_mode = Node.PROCESS_MODE_DISABLED
	hide()
