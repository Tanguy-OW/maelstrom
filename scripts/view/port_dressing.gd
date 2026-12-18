class_name PortDressing
extends RefCounted
## Habillage du Port de contrebande. Purement visuel : les collisions viennent de ArenaDef.
## Chaque pâté de maisons est un quai de pierre couvert de maisons serrées, façades vers
## les canaux ; la ville continue tout autour de l'eau ; des ponts enjambent les canaux.

const QUAY_H := 0.9
const WALK := 0.75


static func build(root: Node3D, arena: ArenaDef) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 23
	var hw := arena.size.x * 0.5
	var hh := arena.size.y * 0.5
	# La ville autour du port : bandes de quai le long des bords, puis des rangées de maisons.
	var far := ArenaTerrain.GRASS_DARK.darkened(0.25)
	var band := 16.0
	var outer: Array[Rect2] = [
		Rect2(-hw - band, -hh - band, arena.size.x + 2 * band, band),
		Rect2(-hw - band, hh, arena.size.x + 2 * band, band),
		Rect2(-hw - band, -hh, band, arena.size.y),
		Rect2(hw, -hh, band, arena.size.y),
	]
	for r in outer:
		_quay(root, r)
		_fill(root, r.grow(-WALK), rng, 0.3)
	# Au-delà : la campagne, pour les écrans très larges.
	for r in [Rect2(-hw - 80, -hh - 80, arena.size.x + 160, 80 - band), Rect2(-hw - 80, hh + band, arena.size.x + 160, 60),
			Rect2(-hw - 80, -hh - band, 80 - band, arena.size.y + 2 * band), Rect2(hw + band, -hh - band, 80 - band, arena.size.y + 2 * band)]:
		_ground(root, r, far)
	# Les pâtés de maisons du port.
	for i in arena.islands.size():
		var r := arena.islands[i]
		var kind := arena.rect_kinds[i]
		match kind:
			"pate":
				_quay(root, r)
				_fill(root, r.grow(-WALK), rng, 0.25)
				_props(root, arena, r, rng)
			"douane":
				var c := PortModels.customs(r.size)
				c.position = Vector3(r.get_center().x, 0.0, r.get_center().y)
				root.add_child(c)
			"ponton_bois":
				var long_y := r.size.y >= r.size.x
				var sz := Vector2(r.size.y, r.size.x) if long_y else r.size
				var dock := DioramaModels.dock(sz, 3 + i)
				dock.position = Vector3(r.get_center().x, 0.0, r.get_center().y)
				dock.rotation.y = PI * 0.5 if long_y else 0.0
				root.add_child(dock)
	for i in arena.rocks.size():
		var rock := arena.rocks[i]
		if arena.rock_kinds[i] == "pieux":
			var p := PortModels.pilings(rock.z, 50 + i)
			p.position = Vector3(rock.x, 0.0, rock.y)
			root.add_child(p)
	for b in arena.bridges:
		root.add_child(PortModels.bridge(b[0], b[1]))
	for b in arena.drawbridges:
		root.add_child(PortModels.drawbridge(b[0], b[1]))


static func _quay(root: Node3D, r: Rect2) -> void:
	var q := PortModels.quay(r.size, QUAY_H)
	q.position = Vector3(r.get_center().x, 0.0, r.get_center().y)
	root.add_child(q)


static func _ground(root: Node3D, r: Rect2, col: Color) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(r.size.x, 2.0, r.size.y)
	mi.mesh = bm
	mi.material_override = Palette.mat(col)
	mi.position = Vector3(r.get_center().x, QUAY_H - 1.0, r.get_center().y)
	root.add_child(mi)


## Remplit un rectangle de rangées de maisons adossées deux à deux, séparées par des ruelles.
## La rangée du bas regarde vers le sud (vers la caméra), celle du haut vers le nord.
static func _fill(root: Node3D, inner: Rect2, rng: RandomNumberGenerator, lit: float) -> void:
	var y := inner.position.y
	var end := inner.end.y
	while end - y >= 2.0:
		var left := end - y
		if left < 5.2:
			_row(root, Rect2(inner.position.x, y, inner.size.x, minf(left, 4.0)), true, rng, lit)
			break
		var d := minf(3.3, left * 0.5)
		_row(root, Rect2(inner.position.x, y, inner.size.x, d), false, rng, lit)
		_row(root, Rect2(inner.position.x, y + d, inner.size.x, d), true, rng, lit)
		y += 2.0 * d + 1.3


static func _row(root: Node3D, cell: Rect2, south: bool, rng: RandomNumberGenerator, lit: float) -> void:
	var x := cell.position.x
	var end := cell.end.x
	while end - x > 0.6:
		var w := rng.randf_range(1.8, 3.1)
		if end - x - w < 1.6:
			w = end - x
		var wall_h := rng.randf_range(1.35, 2.0)
		# Une maison sur trois (les étroites surtout) montre son pignon au canal.
		var gable := w < 2.4 and rng.randf() < 0.7
		var h := PortModels.house(w - 0.04, cell.size.y, wall_h, rng, lit, gable)
		h.position = Vector3(x + w * 0.5, QUAY_H, cell.get_center().y)
		h.rotation.y = 0.0 if south else PI
		root.add_child(h)
		x += w


## Petits accessoires sur le chemin de quai : lanternes aux coins, tonneaux, caisses,
## et une grue sur les quais qui donnent sur le Grand Bassin.
static func _props(root: Node3D, arena: ArenaDef, r: Rect2, rng: RandomNumberGenerator) -> void:
	var y := QUAY_H + 0.04
	var corners := [r.position + Vector2(0.4, 0.4), Vector2(r.end.x - 0.4, r.position.y + 0.4),
		Vector2(r.position.x + 0.4, r.end.y - 0.4), r.end - Vector2(0.4, 0.4)]
	var hw := arena.size.x * 0.5
	var hh := arena.size.y * 0.5
	for c in corners:
		# Pas de lanterne collée aux remparts.
		if absf(c.x) > hw - 1.0 or absf(c.y) > hh - 1.0:
			continue
		var l := PortModels.lamp(0.85)
		l.position = Vector3(c.x, y, c.y)
		root.add_child(l)
	for k in 2:
		var p := Vector2(rng.randf_range(r.position.x + 1.0, r.end.x - 1.0), r.end.y - 0.38 if k == 0 else r.position.y + 0.38)
		if absf(p.y) > hh - 1.0:
			continue
		var b := DioramaModels.barrel(0.7)
		b.position = Vector3(p.x, y, p.y)
		root.add_child(b)
		if rng.randf() < 0.5:
			var cr := DioramaModels.crate(0.55)
			cr.position = Vector3(p.x + 0.65, y, p.y)
			cr.rotation.y = rng.randf() * TAU
			root.add_child(cr)
	# Grue sur le quai qui donne sur le Bassin (côté le plus proche du centre).
	var c := r.get_center()
	var kk := arena.size.x / 100.0
	if absf(c.x) < 30.0 * kk and absf(c.y) < 12.0 * kk:
		var g := PortModels.crane()
		var side := -signf(c.x)
		g.position = Vector3(r.end.x - 0.45 if side > 0 else r.position.x + 0.45, y, c.y + 1.5)
		g.rotation.y = 0.0 if side > 0 else PI
		root.add_child(g)
