class_name WeaponsView
extends Node3D
## Affichage des armes : mines, caisses (boulets et objets), câbles de grappin,
## jets de feu et bouclier. Lit la simulation, ne la modifie jamais.

const ROPE := Color("d8c39a")
const ITEM_COLORS := {
	"flammes": Color("e0602a"),
	"reparation": Color("4f9a58"),
	"vitesse": Color("3f86c9"),
	"bouclier": Color("c9c2b4"),
}

var sim: Simulation
var _mines: Dictionary = {}
var _supplies: Dictionary = {}
var _cables: Dictionary = {}
var _jets: Dictionary = {}
var _shields: Dictionary = {}
var _time: float = 0.0


func reset(p_sim: Simulation) -> void:
	sim = p_sim
	for d in [_mines, _supplies, _cables, _jets, _shields]:
		for k in d.keys():
			d[k].queue_free()
		d.clear()


func sync(frac: float, delta: float) -> void:
	_time += delta
	_sync_mines(frac)
	_sync_supplies()
	for s in sim.ships:
		var p := s.prev_pos.lerp(s.pos, frac)
		var h := lerp_angle(s.prev_heading, s.heading, frac)
		_sync_cable(s, p, h, frac)
		_sync_jets(s, p, h)
		_sync_shield(s, p)


# --- Mines -------------------------------------------------------------------

func _sync_mines(frac: float) -> void:
	var seen := {}
	for m in sim.mines:
		seen[m.id] = true
		var node: Node3D = _mines.get(m.id, null)
		if node == null:
			node = _make_mine(m.author)
			add_child(node)
			_mines[m.id] = node
		var p := m.prev_pos.lerp(m.pos, frac)
		node.position = Vector3(p.x, sin(_time * 2.4 + m.id) * 0.05 - 0.05, p.y)
		node.rotation.y = _time * 0.4 + m.id
		# Voyant : fixe pendant l'armement, puis clignote quand la mine est prête.
		var lamp: Node3D = node.get_node("Lamp")
		lamp.visible = m.arm > 0.0 or fmod(_time * 2.5 + m.id * 0.3, 1.0) < 0.55
	_prune(_mines, seen)


func _make_mine(author: int) -> Node3D:
	var root := Node3D.new()
	var iron := DioramaModels.mat(Color("34302e"))
	DioramaModels.add(root, ToyModels.sph(0.5, 14), iron, Vector3(0, 0.25, 0))
	# Pointes de contact.
	for i in 8:
		var a := TAU * i / 8.0
		var tilt := 0.5 if i % 2 == 0 else -0.1
		var dir := Vector3(cos(a), tilt, sin(a)).normalized()
		var spike := DioramaModels.add(root, ToyModels.cyl(0.05, 0.09, 0.32, 6), iron, Vector3(0, 0.25, 0) + dir * 0.55)
		spike.look_at_from_position(spike.position, spike.position + dir, Vector3.UP if absf(dir.y) < 0.9 else Vector3.RIGHT)
		spike.rotate_object_local(Vector3.RIGHT, PI * 0.5)
	DioramaModels.add(root, ToyModels.cyl(0.08, 0.1, 0.32, 6), iron, Vector3(0, 0.85, 0))
	# Bande à la couleur du poseur, et voyant rouge.
	DioramaModels.add(root, ToyModels.torus(0.47, 0.56), DioramaModels.mat(Palette.color(author)), Vector3(0, 0.25, 0))
	var lamp := DioramaModels.add(root, ToyModels.sph(0.12, 8), Palette.flat(Color("ff4a2a")), Vector3(0, 1.03, 0))
	lamp.name = "Lamp"
	return root


# --- Caisses -----------------------------------------------------------------

func _sync_supplies() -> void:
	for c in sim.supplies:
		var node: Node3D = _supplies.get(c.id, null)
		if node == null or node.get_meta("item", "") != c.item:
			if node != null:
				node.queue_free()
			node = _make_ammo() if c.kind == "boulets" else _make_item(c.item)
			node.set_meta("item", c.item)
			add_child(node)
			_supplies[c.id] = node
		node.visible = c.active
		node.position = Vector3(c.pos.x, sin(_time * 1.8 + c.id) * 0.08, c.pos.y)
		var icon: Node3D = node.get_node_or_null("Icon")
		if icon != null:
			icon.rotation.y = _time * 1.6
			icon.position.y = 2.1 + sin(_time * 2.2) * 0.12


func _make_ammo() -> Node3D:
	var root := Node3D.new()
	var crate := DioramaModels.crate(1.1)
	crate.position.y = 0.25
	crate.rotation = Vector3(0.06, 0.4, -0.05)
	root.add_child(crate)
	# Pyramide de boulets sur le couvercle : on comprend « munitions » sans texte.
	var iron := DioramaModels.mat(Palette.IRON)
	for p in [Vector3(-0.2, 0, -0.2), Vector3(0.2, 0, -0.2), Vector3(-0.2, 0, 0.2), Vector3(0.2, 0, 0.2)]:
		DioramaModels.add(root, ToyModels.sph(0.21, 10), iron, p + Vector3(0, 1.0, 0))
	DioramaModels.add(root, ToyModels.sph(0.21, 10), iron, Vector3(0, 1.3, 0))
	return root


func _make_item(item: String) -> Node3D:
	var root := Node3D.new()
	var col: Color = ITEM_COLORS.get(item, Color.WHITE)
	# Tonneau cerclé à la couleur de l'objet, et son symbole qui tourne au-dessus.
	var keg := DioramaModels.barrel(2.3)
	keg.position.y = -0.1
	root.add_child(keg)
	DioramaModels.add(root, ToyModels.cyl(0.72, 0.72, 0.2, 12), DioramaModels.mat(col), Vector3(0, 0.55, 0))
	DioramaModels.add(root, ToyModels.cyl(0.62, 0.62, 0.05, 12), DioramaModels.mat(col.darkened(0.2)), Vector3(0, 1.25, 0))
	var icon := Node3D.new()
	icon.name = "Icon"
	root.add_child(icon)
	var m := DioramaModels.mat(col.lightened(0.15))
	var cream := DioramaModels.mat(Color("f6ecd2"))
	DioramaModels.add(icon, ToyModels.cyl(0.42, 0.42, 0.1, 20), cream, Vector3.ZERO, Vector3(PI * 0.5, 0, 0))
	match item:
		"flammes":
			DioramaModels.add(icon, ToyModels.cyl(0.0, 0.24, 0.55, 10), m, Vector3(0, 0.0, 0.07))
			DioramaModels.add(icon, ToyModels.cyl(0.0, 0.13, 0.35, 8), DioramaModels.mat(Color("f2b33d")), Vector3(0, -0.06, 0.12))
		"reparation":
			DioramaModels.add(icon, ToyModels.box(Vector3(0.5, 0.16, 0.14)), m, Vector3(0, 0, 0.06))
			DioramaModels.add(icon, ToyModels.box(Vector3(0.16, 0.5, 0.14)), m, Vector3(0, 0, 0.06))
		"vitesse":
			for dx in [-0.12, 0.12]:
				DioramaModels.add(icon, ToyModels.box(Vector3(0.1, 0.36, 0.14)), m, Vector3(dx - 0.06, 0.09, 0.06), Vector3(0, 0, 0.7))
				DioramaModels.add(icon, ToyModels.box(Vector3(0.1, 0.36, 0.14)), m, Vector3(dx - 0.06, -0.09, 0.06), Vector3(0, 0, -0.7))
		"bouclier":
			DioramaModels.add(icon, ToyModels.torus(0.18, 0.3), m, Vector3(0, 0, 0.06), Vector3(PI * 0.5, 0, 0))
	return root


# --- Grappin -----------------------------------------------------------------

func _sync_cable(s: ShipState, p: Vector2, h: float, frac: float) -> void:
	var on := s.alive and (s.hook_target >= 0 or s.hook_anchor_on)
	var node: Node3D = _cables.get(s.slot, null)
	if not on:
		if node != null:
			node.visible = false
		return
	if node == null:
		node = _make_cable(s.slot)
		add_child(node)
		_cables[s.slot] = node
	node.visible = true
	var fwd := Vector2(cos(h), sin(h))
	var a2 := p + fwd * (sim.cfg.ship_half_length + 0.7)
	var b2 := s.hook_anchor
	if s.hook_target >= 0:
		var t := sim.get_ship(s.hook_target)
		if t != null:
			b2 = t.prev_pos.lerp(t.pos, frac)
	var a := Vector3(a2.x, 0.9, a2.y)
	var b := Vector3(b2.x, 0.7, b2.y)
	var rope: MeshInstance3D = node.get_node("Rope")
	var len3 := a.distance_to(b)
	rope.position = (a + b) * 0.5
	rope.scale = Vector3(1, maxf(len3, 0.01), 1)
	if len3 > 0.01:
		rope.look_at(b, Vector3.UP if absf((b - a).normalized().y) < 0.95 else Vector3.RIGHT)
		rope.rotate_object_local(Vector3.RIGHT, PI * 0.5)
	var hook: Node3D = node.get_node("Hook")
	hook.position = b
	hook.rotation.y = -atan2(b.z - a.z, b.x - a.x)
	# Le câble se tend : il vibre un peu.
	rope.position.y += sin(_time * 30.0) * 0.03


func _make_cable(slot: int) -> Node3D:
	var root := Node3D.new()
	var rope := MeshInstance3D.new()
	rope.name = "Rope"
	rope.mesh = ToyModels.cyl(0.09, 0.09, 1.0, 6)
	rope.material_override = DioramaModels.mat(ROPE.lerp(Palette.color(slot), 0.35))
	root.add_child(rope)
	var hook := Node3D.new()
	hook.name = "Hook"
	root.add_child(hook)
	var iron := DioramaModels.mat(Palette.IRON)
	DioramaModels.add(hook, ToyModels.cyl(0.07, 0.07, 0.6, 6), iron, Vector3.ZERO, Vector3(0, 0, PI * 0.5))
	for s in [-1.0, 1.0]:
		DioramaModels.add(hook, ToyModels.torus(0.18, 0.26), iron, Vector3(0.2, 0, s * 0.2), Vector3(PI * 0.5, 0, 0))
	return root


# --- Flammes et bouclier -----------------------------------------------------

func _sync_jets(s: ShipState, p: Vector2, h: float) -> void:
	var lft := Vector2(sin(h), -cos(h))
	for side in [-1, 1]:
		var key := s.slot * 2 + (0 if side < 0 else 1)
		var on := s.alive and (s.jet_left if side < 0 else s.jet_right)
		var node: Node3D = _jets.get(key, null)
		if not on:
			if node != null:
				node.visible = false
			continue
		if node == null:
			node = _make_jet()
			add_child(node)
			_jets[key] = node
		node.visible = true
		var dir := lft if side < 0 else -lft
		var base := p + dir * (sim.cfg.ship_radius + 0.2)
		node.position = Vector3(base.x, 0.7, base.y)
		node.rotation.y = -atan2(dir.y, dir.x)
		var flick := 1.0 + sin(_time * 37.0 + key) * 0.08 + sin(_time * 23.0) * 0.06
		node.scale = Vector3(flick, 1.0 + sin(_time * 29.0) * 0.1, 1.0)
		node.get_node("Inner").rotation.x = _time * 9.0


func _make_jet() -> Node3D:
	var root := Node3D.new()
	var length := sim.cfg.flames_length
	var width := sim.cfg.flames_width
	# Cônes couchés le long de +X : orange dehors, jaune dedans.
	var outer := MeshInstance3D.new()
	outer.mesh = ToyModels.cyl(width * 0.55, 0.25, length, 12)
	outer.material_override = Palette.flat(Color(0.96, 0.42, 0.13, 0.78))
	outer.position = Vector3(length * 0.5, 0, 0)
	outer.rotation.z = -PI * 0.5
	outer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(outer)
	var inner := MeshInstance3D.new()
	inner.name = "Inner"
	inner.mesh = ToyModels.cyl(width * 0.3, 0.12, length * 0.75, 10)
	inner.material_override = Palette.flat(Color(1.0, 0.82, 0.32, 0.9))
	inner.position = Vector3(length * 0.38, 0.05, 0)
	inner.rotation.z = -PI * 0.5
	inner.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(inner)
	return root


func _sync_shield(s: ShipState, p: Vector2) -> void:
	var on := s.alive and s.effect == "bouclier"
	var node: MeshInstance3D = _shields.get(s.slot, null)
	if not on:
		if node != null:
			node.visible = false
		return
	if node == null:
		node = MeshInstance3D.new()
		node.mesh = ToyModels.sph(1.0, 24)
		node.material_override = Palette.flat(Color(0.85, 0.93, 1.0, 0.22))
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)
		_shields[s.slot] = node
	node.visible = true
	# Clignote quand il va s'éteindre.
	var ending := s.effect_time < 1.0 and fmod(_time * 8.0, 1.0) < 0.4
	node.visible = not ending
	var pulse := 1.0 + sin(_time * 5.0) * 0.04
	node.position = Vector3(p.x, 0.5, p.y)
	node.scale = Vector3(2.3, 1.3, 2.3) * pulse


func _prune(d: Dictionary, seen: Dictionary) -> void:
	for k in d.keys():
		if not seen.has(k):
			d[k].queue_free()
			d.erase(k)
