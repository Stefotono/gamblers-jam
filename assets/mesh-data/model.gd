extends Node3D
class_name Model

var meshes : Array[MeshInstance3D]

func _ready() -> void:
	meshes = _iterate_through_mesh(self)

func _iterate_through_mesh (parent : Node) -> Array[MeshInstance3D]:
	var found_meshes : Array[MeshInstance3D] = []
	
	for kid in parent.get_children():
		if kid is MeshInstance3D:
			found_meshes.append(kid)
		
		var found := _iterate_through_mesh(kid)
		found_meshes.append_array(found)
	
	return found_meshes

var disable_flash_calls : Array[Callable] = []
var unflash_timer : Timer = Timer.new()

func flash (colour : Color = Color.WHITE, duration : float = 0.1, timeout_method : Callable = _unflash, blend_mode : = BaseMaterial3D.BLEND_MODE_ADD) -> void:
	
	if not disable_flash_calls.is_empty():
		cancel_flash()
	
	var flash_material : = StandardMaterial3D.new()
	flash_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flash_material.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_ALWAYS
	flash_material.blend_mode = blend_mode
	flash_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	flash_material.disable_ambient_light = true
	flash_material.disable_fog = true
	flash_material.disable_specular_occlusion = true
	flash_material.albedo_color = colour
	flash_material.render_priority = 5
	flash_material.grow = true
	flash_material.grow_amount = 0.05
	flash_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	
	
	for mesh : MeshInstance3D in meshes:
		#var original_texture : Texture2D
		
		#var mesh_material : = mesh.mesh.surface_get_material(0)
		#
		#if mesh_material is ShaderMaterial:
			#var texture : Texture2D = mesh_material.get_shader_parameter("albedo_texture")
			#var unique_flash : StandardMaterial3D = flash_material.duplicate()
			#unique_flash.albedo_texture = texture
			#
			#mesh.material_overlay = unique_flash
			#
			#disable_flash_calls.append(
				#func disable_flash () -> void:
					#mesh.material_overlay = null)
			#
		#else:
			mesh.material_overlay = flash_material
			
			disable_flash_calls.append(
				func disable_flash () -> void:
					mesh.material_overlay = null)
	
	if unflash_timer.is_stopped():
		unflash_timer.paused = false
	
	if duration != -1:
		unflash_timer.wait_time = duration
		unflash_timer.autostart = false
		add_child(unflash_timer)
		unflash_timer.start(duration)
		
		if not unflash_timer.timeout.is_connected(timeout_method):
			unflash_timer.timeout.connect(timeout_method, CONNECT_ONE_SHOT)

func _unflash () -> void:
		
		if unflash_timer.timeout.is_connected(_unflash):
			unflash_timer.timeout.disconnect(_unflash)
		unflash_timer.stop()
		if unflash_timer.is_inside_tree():
			remove_child(unflash_timer)
		
		for method in disable_flash_calls:
			method.call()
		
		disable_flash_calls.clear()

func cancel_flash () -> void:
	_unflash()
