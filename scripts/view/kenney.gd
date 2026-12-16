class_name Kenney
extends RefCounted
## Accès aux modèles du « Pirate Kit » de Kenney (licence CC0, domaine public).
## Ce sont des modèles de travail, à remplacer plus tard par notre direction artistique.

const DIR := "res://assets/kenney_pirate/glb/"
const QDIR := "res://assets/quaternius_pirate/gltf/"
## Bande de la palette utilisée par les voiles (blanc lavande dégradé).
const SAIL_STRIP := Rect2i(288, 380, 34, 132)

static var _scenes: Dictionary = {}
static var _sail_textures: Dictionary = {}
static var _styled: Dictionary = {}
static var _outline: StandardMaterial3D
## Épaisseur du contour, en unités du modèle (avant mise à l'échelle).
const OUTLINE := 0.05


static func instance(model: String) -> Node3D:
	if not _scenes.has(model):
		# « q:Nom » désigne un modèle du Pirate Kit de Quaternius (CC0).
		if model.begins_with("q:"):
			_scenes[model] = load(QDIR + model.substr(2) + ".gltf")
		else:
			_scenes[model] = load(DIR + model + ".glb")
	var scene: PackedScene = _scenes[model]
	var node: Node3D = scene.instantiate()
	for mi in node.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		for i in m.mesh.get_surface_count():
			var mat := m.mesh.surface_get_material(i) as StandardMaterial3D
			if mat != null:
				m.set_surface_override_material(i, stylize(mat))
	return node


## Style commun à tous les modèles : ombrage en aplats (façon dessin animé)
## et fin contour sombre, pour l'aspect « jouet » et la lisibilité.
static func stylize(mat: StandardMaterial3D) -> StandardMaterial3D:
	if _styled.has(mat):
		return _styled[mat]
	var copy := mat.duplicate() as StandardMaterial3D
	copy.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	copy.specular_mode = BaseMaterial3D.SPECULAR_TOON
	copy.roughness = 0.7
	copy.next_pass = outline_material()
	_styled[mat] = copy
	return copy


static func outline_material() -> StandardMaterial3D:
	if _outline == null:
		_outline = StandardMaterial3D.new()
		_outline.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_outline.albedo_color = Color(0.13, 0.09, 0.07)
		_outline.cull_mode = BaseMaterial3D.CULL_FRONT
		_outline.grow = true
		_outline.grow_amount = OUTLINE
	return _outline


## Un modèle posé au sol : position (x, y du plan), échelle, rotation (radians).
static func place(parent: Node3D, model: String, p: Vector2, scale: float = 1.0, rot: float = 0.0, height: float = 0.0) -> Node3D:
	var n := instance(model)
	n.position = Vector3(p.x, height, p.y)
	n.scale = Vector3.ONE * scale
	n.rotation.y = rot
	parent.add_child(n)
	return n


## Remplace la couleur des voiles d'un modèle par celle du joueur.
static func tint_sails(node: Node3D, color: Color) -> void:
	var tex := _sail_texture(color)
	if tex == null:
		return
	for mi in node.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		for i in m.mesh.get_surface_count():
			var mat := m.get_surface_override_material(i) as StandardMaterial3D
			if mat == null:
				mat = m.mesh.surface_get_material(i) as StandardMaterial3D
			if mat == null or mat.albedo_texture == null:
				continue
			var copy := mat.duplicate() as StandardMaterial3D
			copy.albedo_texture = tex
			m.set_surface_override_material(i, copy)


static func _sail_texture(color: Color) -> Texture2D:
	var key := color.to_html()
	if _sail_textures.has(key):
		return _sail_textures[key]
	var base: Texture2D = load(DIR + "Textures/colormap.png")
	var img := base.get_image()
	if img == null:
		return null
	img = img.duplicate()
	if img.is_compressed():
		if img.decompress() != OK:
			return null
	img.convert(Image.FORMAT_RGBA8)
	for y in range(SAIL_STRIP.position.y, mini(SAIL_STRIP.end.y, img.get_height())):
		for x in range(SAIL_STRIP.position.x, mini(SAIL_STRIP.end.x, img.get_width())):
			var c := img.get_pixel(x, y)
			# Seulement le blanc-lavande des voiles (gris clair, légèrement bleuté).
			if c.v > 0.6 and c.s < 0.15:
				var shade := clampf(c.v / 0.97, 0.0, 1.0)
				var vivid := Color.from_hsv(color.h, minf(1.0, color.s * 1.1), minf(1.0, color.v * 1.08))
				img.set_pixel(x, y, Color(vivid.r * shade, vivid.g * shade, vivid.b * shade, c.a))
	var tex := ImageTexture.create_from_image(img)
	_sail_textures[key] = tex
	return tex
