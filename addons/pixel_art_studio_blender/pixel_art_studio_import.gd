# version: 1.4.1
@tool
# Post import step for models painted with Pixel Art Studio.

extends EditorScenePostImport

const FLAG := "pixel_art_studio"

const CRISP := true

const UNSHADED := true

const SCISSOR := true


func _post_import(scene: Node) -> Object:
	var done := {}
	_walk(scene, done)
	print("Pixel Art Studio: %d material(s) corrected in %s" % [done.size(), get_source_file()])
	return scene


func _walk(node: Node, done: Dictionary) -> void:
	if node is MeshInstance3D:
		var mesh: Mesh = node.mesh
		if mesh != null:
			for i in mesh.get_surface_count():
				_fix(mesh.surface_get_material(i), done)
				_fix(node.get_surface_override_material(i), done)
	for child in node.get_children():
		_walk(child, done)


func _looks_like_ours(mat: BaseMaterial3D) -> bool:
	if mat.albedo_texture != null:
		return false
	if not mat.emission_enabled or mat.emission_texture == null:
		return false
	var albedo := mat.albedo_color
	return albedo.r < 0.01 and albedo.g < 0.01 and albedo.b < 0.01


func _flagged(mat: BaseMaterial3D) -> bool:
	if not mat.has_meta("extras"):
		return false
	var extras = mat.get_meta("extras")
	if typeof(extras) != TYPE_DICTIONARY or not extras.has(FLAG):
		return false
	var value = extras[FLAG]
	return typeof(value) == TYPE_DICTIONARY and not value.is_empty()


func _fix(mat: Material, done: Dictionary) -> void:
	if mat == null or not (mat is BaseMaterial3D):
		return
	if done.has(mat.get_instance_id()):
		return
	var base: BaseMaterial3D = mat
	if not _flagged(base) and not _looks_like_ours(base):
		return
	done[base.get_instance_id()] = true
	var from_export: bool = base.albedo_texture != null \
		and not base.emission_enabled
	if CRISP:
		base.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	if UNSHADED:
		base.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		var tex: Texture2D = base.emission_texture
		if tex != null and base.albedo_texture == null:
			base.albedo_texture = tex
			base.albedo_color = Color.WHITE
			base.emission_enabled = false
			base.emission_texture = null
	if SCISSOR and not from_export:
		if _has_cut_texels(base.albedo_texture):
			base.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			base.alpha_scissor_threshold = 0.5
			base.alpha_antialiasing_mode = BaseMaterial3D.ALPHA_ANTIALIASING_OFF
		else:
			base.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED


func _has_cut_texels(tex: Texture2D) -> bool:
	if tex == null:
		return false
	var img: Image = tex.get_image()
	if img == null:
		return false
	if img.is_compressed():
		if img.decompress() != OK:
			return true
	return img.detect_alpha() != Image.ALPHA_NONE
