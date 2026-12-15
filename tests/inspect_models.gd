extends SceneTree
## Outil : mesure les modèles du pack (taille, orientation, couleurs de la palette utilisées).

const NAMES := ["ship-medium", "ship-large", "ship-small", "ship-wreck", "crate", "barrel", "cannon-ball", "patch-sand", "patch-sand-foliage", "patch-grass", "rocks-a", "rocks-sand-a", "rocks-sand-b", "palm-bend", "palm-straight", "structure-platform-dock", "castle-wall", "tower-watch", "tower-complete-small", "platform-planks", "boat-row-small"]


func _init() -> void:
	for n in NAMES:
		var scene: PackedScene = load("res://assets/kenney_pirate/glb/%s.glb" % n)
		var root: Node3D = scene.instantiate()
		var aabb := AABB()
		var first := true
		var surfaces := 0
		for mi in root.find_children("*", "MeshInstance3D", true, false):
			var m := mi as MeshInstance3D
			var b := m.transform * m.mesh.get_aabb()
			aabb = b if first else aabb.merge(b)
			first = false
			surfaces += m.mesh.get_surface_count()
		print("%-28s taille %s  origine %s  surfaces %d" % [n, aabb.size.snapped(Vector3.ONE * 0.01), aabb.position.snapped(Vector3.ONE * 0.01), surfaces])
		root.free()
	_sail_colors("ship-medium")
	quit()


## Couleurs de la palette sous les sommets les plus hauts (les voiles).
func _sail_colors(n: String) -> void:
	var scene: PackedScene = load("res://assets/kenney_pirate/glb/%s.glb" % n)
	var root: Node3D = scene.instantiate()
	var tex: Image = null
	var counts := {}
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		for si in m.mesh.get_surface_count():
			var mat := m.mesh.surface_get_material(si) as StandardMaterial3D
			if mat and mat.albedo_texture:
				tex = mat.albedo_texture.get_image()
				if tex.is_compressed():
					tex.decompress()
			var arrays := m.mesh.surface_get_arrays(si)
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
			for i in verts.size():
				var v := m.transform * verts[i]
				if tex == null:
					continue
				var px := Vector2i(clampi(int(uvs[i].x * tex.get_width()), 0, tex.get_width() - 1), clampi(int(uvs[i].y * tex.get_height()), 0, tex.get_height() - 1))
				var band := "haut" if v.y > 1.2 else "bas"
				var key := "%s %s %s" % [band, px, tex.get_pixelv(px).to_html(false)]
				counts[key] = counts.get(key, 0) + 1
	print("Palette ", tex.get_size() if tex else "aucune")
	var keys := counts.keys()
	keys.sort_custom(func(a, b): return counts[a] > counts[b])
	for k in keys.slice(0, 24):
		print("  ", k, "  x", counts[k])
	root.free()
