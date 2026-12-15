class_name ArenaDressing
extends RefCounted
## Habillage d'une arène : terre autour du bassin, îlots, épaves, rochers, accessoires.
## Purement visuel : les collisions viennent de ArenaDef. Les formes visibles suivent
## exactement les obstacles, pour que ce qu'on voit soit ce qui bloque.

const PX_PER_UNIT := 2.5
const SHORE_RANGE := 6.0


static func build(root: Node3D, arena: ArenaDef) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	_build_land(root, arena, rng)
	for i in arena.islands.size():
		var kind := arena.rect_kinds[i] if i < arena.rect_kinds.size() else ""
		_build_rect(root, arena.islands[i], kind)
	for i in arena.rocks.size():
		_build_rock(root, arena, i, rng)


# --- Terre autour du bassin --------------------------------------------------

static func _build_land(root: Node3D, arena: ArenaDef, rng: RandomNumberGenerator) -> void:
	var hw := arena.size.x * 0.5
	var hh := arena.size.y * 0.5
	var depth := 40.0
	# Nord : quai fortifié.
	_slab(root, Rect2(-hw - depth, -hh - depth, arena.size.x + 2 * depth, depth), 0.9, Palette.STONE, Palette.STONE_TOP)
	var x := -hw - 2.0
	while x <= hw + 2.0:
		Kenney.place(root, "castle-wall", Vector2(x, -hh - 2.6), 0.62, 0.0, 0.6)
		x += 1.24
	for side in [-1.0, 1.0]:
		Kenney.place(root, "tower-complete-small", Vector2(side * (hw + 1.5), -hh - 2.4), 0.85, 0.0, 0.6)
	for cx in [-14.0, 9.0]:
		var c := Kenney.place(root, "cannon", Vector2(cx, -hh - 0.9), 0.5, 0.0, 0.6)
		c.rotation.y = 0.0
	for p in [Vector2(-24, -hh - 1.0), Vector2(-23, -hh - 1.2), Vector2(18, -hh - 1.0), Vector2(26, -hh - 1.1)]:
		Kenney.place(root, "barrel", p, 0.55, rng.randf() * TAU, 0.6)
	for p in [Vector2(-8, -hh - 1.1), Vector2(22, -hh - 1.2)]:
		Kenney.place(root, "crate", p, 0.7, rng.randf() * TAU, 0.6)
	# Sud : plage de sable, palmiers en retrait (ils ne doivent rien cacher du bassin).
	_slab(root, Rect2(-hw - depth, hh, arena.size.x + 2 * depth, depth), 0.25, Palette.SAND.darkened(0.1), Palette.SAND)
	x = -hw - 6.0
	while x <= hw + 6.0:
		Kenney.place(root, "patch-sand-foliage", Vector2(x + rng.randf_range(-1.5, 1.5), hh + 4.5 + rng.randf_range(0.0, 3.0)), rng.randf_range(0.7, 1.0), rng.randf() * TAU, 0.26)
		x += 7.0
	x = -hw - 4.0
	while x <= hw + 4.0:
		if absf(x) > 4.0:
			Kenney.place(root, "palm-bend" if rng.randf() < 0.5 else "palm-straight", Vector2(x + rng.randf_range(-1, 1), hh + 5.5 + rng.randf_range(0, 3)), rng.randf_range(0.55, 0.75), rng.randf() * TAU, 0.25)
		x += rng.randf_range(4.0, 6.0)
	Kenney.place(root, "boat-row-small", Vector2(-9, hh + 1.6), 0.7, 0.4, 0.25)
	Kenney.place(root, "boat-row-small", Vector2(12, hh + 1.8), 0.7, -0.3, 0.25)
	Kenney.place(root, "chest", Vector2(-15, hh + 2.2), 0.6, 0.3, 0.25)
	# Est et ouest : rivages rocheux.
	for side in [-1.0, 1.0]:
		_slab(root, Rect2(-hw - depth if side < 0 else hw, -hh, depth, arena.size.y), 0.7, Palette.STONE.darkened(0.1), Palette.SAND.darkened(0.15))
		var y := -hh + 1.0
		while y <= hh - 1.0:
			var model := "rocks-a" if rng.randf() < 0.5 else "rocks-sand-a"
			Kenney.place(root, model, Vector2(side * (hw + 1.6 + rng.randf_range(0.0, 0.8)), y), rng.randf_range(0.45, 0.6), rng.randf() * TAU, 0.0)
			y += rng.randf_range(3.0, 4.5)
		for k in 3:
			Kenney.place(root, "palm-straight", Vector2(side * (hw + 6.0 + rng.randf_range(0, 4)), rng.randf_range(-hh + 3, hh - 3)), 0.7, rng.randf() * TAU, 0.7)


static func _build_rect(root: Node3D, r: Rect2, kind: String) -> void:
	var c := r.get_center()
	match kind:
		"ponton_bois":
			# Ponton sur pilotis : des plates-formes de 2 × 2 qui couvrent le rectangle.
			var tile := 2.0
			var nx := int(round(r.size.x / tile))
			var ny := int(round(r.size.y / tile))
			for ix in nx:
				for iy in ny:
					var p := r.position + Vector2((ix + 0.5) * tile, (iy + 0.5) * tile)
					Kenney.place(root, "structure-platform-dock", p, tile / 2.5, 0.0, -0.35)
		_:
			_slab(root, r, 0.9, Palette.STONE, Palette.STONE_TOP)
			var tip := Vector2(c.x, r.end.y - 1.6 if r.position.y < 0 else r.position.y + 1.6)
			Kenney.place(root, "tower-watch", tip, 0.6, 0.0, 0.6)
			Kenney.place(root, "barrel", Vector2(c.x - 1.0, c.y - 1.0), 0.45, 0.5, 0.6)


static func _build_rock(root: Node3D, arena: ArenaDef, i: int, rng: RandomNumberGenerator) -> void:
	var rock := arena.rocks[i]
	var p := Vector2(rock.x, rock.y)
	var r := rock.z
	var kind := arena.rock_kinds[i]
	match kind:
		"ilot", "ilot_tour":
			_mound(root, p, r, Palette.SAND, 0.7)
			Kenney.place(root, "patch-sand-foliage", p, (2.0 * r) / 7.0, rng.randf() * TAU, 0.42)
			if kind == "ilot_tour":
				Kenney.place(root, "tower-complete-small", p, 0.55, rng.randf() * TAU, 0.4)
				Kenney.place(root, "flag-high", p + Vector2(1.3, 0.6), 0.6, 0.0, 0.4)
			elif r > 2.5:
				Kenney.place(root, "palm-bend", p + Vector2(rng.randf_range(-0.6, 0.6), rng.randf_range(-0.6, 0.6)), 0.6, rng.randf() * TAU, 0.4)
				Kenney.place(root, "crate", p + Vector2(0.9, 0.9), 0.5, rng.randf() * TAU, 0.45)
			else:
				Kenney.place(root, "rocks-sand-c", p, r * 0.32, rng.randf() * TAU, 0.2)
		"recif":
			_mound(root, p, r, Palette.STONE.darkened(0.2), 0.3)
			Kenney.place(root, "rocks-a", p, (2.0 * r) / 4.6, rng.randf() * TAU, -0.15)
		"falaise":
			_mound(root, p, r, Palette.STONE, 0.5)
			Kenney.place(root, "rocks-sand-b", p, (2.0 * r) / 4.4, rng.randf() * TAU, -0.2)
		"epave":
			# L'épave couvre ce disque et sa poupe (le disque « epave_poupe » le plus proche).
			var stern := p
			var best := INF
			for j in arena.rocks.size():
				if arena.rock_kinds[j] == "epave_poupe":
					var q := Vector2(arena.rocks[j].x, arena.rocks[j].y)
					if q.distance_to(p) < best:
						best = q.distance_to(p)
						stern = q
			var axis := (stern - p).normalized()
			var mid := p.lerp(stern, 0.45)
			var wreck := Kenney.place(root, "ship-wreck", mid, 0.62, atan2(axis.x, axis.y), -0.9)
			wreck.rotation.z = 0.18
			_mound(root, p, r * 0.9, Palette.WOOD_DARK.darkened(0.3), 0.1)
		_:
			pass


# --- Formes simples ----------------------------------------------------------

static func _slab(root: Node3D, r: Rect2, height: float, side: Color, top: Color) -> void:
	var c := r.get_center()
	var body := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(r.size.x, height + 1.0, r.size.y)
	body.mesh = bm
	body.material_override = Palette.mat(side)
	body.position = Vector3(c.x, (height - 1.0) * 0.5, c.y)
	root.add_child(body)
	var cap := MeshInstance3D.new()
	var cm := BoxMesh.new()
	cm.size = Vector3(r.size.x - 0.2, 0.1, r.size.y - 0.2)
	cap.mesh = cm
	cap.material_override = Palette.mat(top)
	cap.position = Vector3(c.x, height + 0.01, c.y)
	root.add_child(cap)


static func _mound(root: Node3D, p: Vector2, r: float, col: Color, height: float) -> void:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.bottom_radius = r + 0.15
	cm.top_radius = maxf(0.2, r - 0.35)
	cm.height = height + 0.6
	cm.radial_segments = 20
	mi.mesh = cm
	mi.material_override = Palette.mat(col)
	mi.position = Vector3(p.x, (height - 0.6) * 0.5, p.y)
	root.add_child(mi)


# --- Écume des côtes ---------------------------------------------------------

## Carte de distance à la côte la plus proche (0 = rivage, 1 = SHORE_RANGE ou plus),
## utilisée par l'eau pour l'écume et les hauts-fonds. Renvoie [texture, rectangle couvert].
static func shore_field(arena: ArenaDef) -> Array:
	var half := arena.size * 0.5
	var area := Rect2(-half - Vector2(2, 2), arena.size + Vector2(4, 4))
	var w := int(area.size.x * PX_PER_UNIT)
	var h := int(area.size.y * PX_PER_UNIT)
	var img := Image.create(w, h, false, Image.FORMAT_L8)
	for py in h:
		for px in w:
			var p := area.position + Vector2((px + 0.5) / PX_PER_UNIT, (py + 0.5) / PX_PER_UNIT)
			var d := minf(half.x - absf(p.x), half.y - absf(p.y))
			for r in arena.islands:
				var q := Vector2(clampf(p.x, r.position.x, r.end.x), clampf(p.y, r.position.y, r.end.y))
				d = minf(d, p.distance_to(q))
			for rock in arena.rocks:
				d = minf(d, p.distance_to(Vector2(rock.x, rock.y)) - rock.z)
			var v := clampf(d / SHORE_RANGE, 0.0, 1.0)
			img.set_pixel(px, py, Color(v, v, v))
	return [ImageTexture.create_from_image(img), area]
