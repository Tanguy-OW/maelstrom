class_name Kenney
extends RefCounted
## Accès aux modèles du « Pirate Kit » de Kenney (licence CC0, domaine public).
## Ce sont des modèles de travail, à remplacer plus tard par notre direction artistique.

const DIR := "res://assets/kenney_pirate/glb/"
## Bande de la palette utilisée par les voiles (blanc lavande dégradé).
const SAIL_STRIP := Rect2i(288, 380, 34, 132)

static var _scenes: Dictionary = {}
static var _sail_textures: Dictionary = {}


static func instance(model: String) -> Node3D:
	if not _scenes.has(model):
		_scenes[model] = load(DIR + model + ".glb")
	var scene: PackedScene = _scenes[model]
	var node: Node3D = scene.instantiate()
	for mi in node.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	return node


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
			var mat := m.mesh.surface_get_material(i) as StandardMaterial3D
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
