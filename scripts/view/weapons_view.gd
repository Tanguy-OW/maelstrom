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
	"mortier": Color("8a8f99"),
	"chaine": Color("b8862f"),
}

var sim: Simulation
var _mines: Dictionary = {}
var _supplies: Dictionary = {}
var _cables: Dictionary = {}
var _jets: Dictionary = {}
var _shields: Dictionary = {}
var _shells: Dictionary = {}
var _chains: Dictionary = {}
var _hill: Node3D
var _hill_next: Node3D
var _hill_pos: Vector3 = Vector3.ZERO
var _time: float = 0.0
var _race: Node3D
var _flags: Array[Node3D] = []
var _arrows: Dictionary = {}


func reset(p_sim: Simulation) -> void:
	sim = p_sim
	for d in [_mines, _supplies, _cables, _jets, _shields, _shells, _chains]:
		for k in d.keys():
			d[k].queue_free()
		d.clear()
	if _hill != null:
		_hill.queue_free()
		_hill_next.queue_free()
		_hill = null
	if _race != null:
		_race.queue_free()
		_race = null
	for f in _flags:
		f.queue_free()
	_flags.clear()
	for k in _arrows.keys():
		_arrows[k].queue_free()
	_arrows.clear()


func sync(frac: float, delta: float) -> void:
	_time += delta
	_sync_mines(frac)
	_sync_supplies()
	_sync_shells()
	_sync_hill(delta)
	_sync_race()
	_sync_flags(frac)
	for s in sim.ships:
		var p := s.prev_pos.lerp(s.pos, frac)
		var h := lerp_angle(s.prev_heading, s.heading, frac)
		_sync_cable(s, p, h, frac)
		_sync_jets(s, p, h)
		_sync_shield(s, p)
		_sync_chain(s, p)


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
			if c.kind == "boulets":
				node = _make_ammo()
			elif c.kind == "armes":
				node = _make_weapon_crate(c.item)
			else:
				node = _make_item(c.item)
			node.set_meta("item", c.item)
			add_child(node)
			_supplies[c.id] = node
		node.visible = c.active
		node.position = Vector3(c.pos.x, sin(_time * 1.8 + c.id) * 0.08, c.pos.y)
		var icon: Node3D = node.get_node_or_null("Icon")
		if icon != null:
			icon.rotation.y = _time * 1.6
			icon.position.y = (2.9 if c.kind == "armes" else 2.1) + sin(_time * 2.2) * 0.12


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
		"mortier":
			DioramaModels.add(icon, ToyModels.sph(0.22, 12), DioramaModels.mat(Palette.IRON), Vector3(0, -0.04, 0.1))
			DioramaModels.add(icon, ToyModels.cyl(0.03, 0.03, 0.22, 6), DioramaModels.mat(Color("d8c39a")), Vector3(0.1, 0.22, 0.1), Vector3(0, 0, -0.5))
			DioramaModels.add(icon, ToyModels.sph(0.06, 6), Palette.flat(Color("ffb347")), Vector3(0.16, 0.33, 0.1))
		"chaine":
			var iron := DioramaModels.mat(Palette.IRON)
			DioramaModels.add(icon, ToyModels.sph(0.13, 10), iron, Vector3(-0.2, -0.12, 0.1))
			DioramaModels.add(icon, ToyModels.sph(0.13, 10), iron, Vector3(0.2, 0.12, 0.1))
			DioramaModels.add(icon, ToyModels.cyl(0.03, 0.03, 0.45, 6), DioramaModels.mat(col), Vector3(0, 0, 0.1), Vector3(0, 0, -1.1))
	return root


## Caisse d'armes : grosse caisse rouge sombre cerclée de fer, symbole de l'arme au-dessus.
func _make_weapon_crate(item: String) -> Node3D:
	var root := _make_item(item)
	# On remplace le tonneau par une caisse : on garde le symbole.
	for child in root.get_children():
		if child.name != "Icon":
			child.queue_free()
		else:
			child.scale = Vector3.ONE * 1.5
	var crate := DioramaModels.crate(1.5)
	crate.position.y = 0.3
	crate.rotation = Vector3(0.05, 0.3, -0.04)
	root.add_child(crate)
	var band := DioramaModels.mat(Color("9b2f24"))
	DioramaModels.add(root, ToyModels.box(Vector3(1.56, 0.3, 1.56)), band, Vector3(0, 0.3, 0), Vector3(0, 0.3, 0))
	# Deux canons croisés sur le couvercle : « armes » sans un mot.
	var iron := DioramaModels.mat(Palette.IRON)
	for a in [0.6, -0.6]:
		DioramaModels.add(root, ToyModels.cyl(0.08, 0.11, 1.1, 8), iron, Vector3(0, 1.12, 0), Vector3(PI * 0.5, 0.3 + a, 0))
	return root


# --- L'Œil du kraken (roi de la colline) -------------------------------------

const HILL_GOLD := Color("f2c14e")


func _sync_hill(delta: float) -> void:
	if sim.mode != "colline":
		return
	if _hill == null:
		_hill = _make_hill(1.0)
		add_child(_hill)
		_hill_next = _make_hill(0.45)
		add_child(_hill_next)
		var c0 := sim.hill_center()
		_hill_pos = Vector3(c0.x, 0.0, c0.y)
	var c := sim.hill_center()
	# L'Œil glisse vers sa nouvelle place au lieu de sauter.
	_hill_pos = _hill_pos.lerp(Vector3(c.x, 0.0, c.y), clampf(delta * 3.0, 0.0, 1.0))
	_hill.position = _hill_pos
	var r := sim.cfg.hill_radius
	var col := HILL_GOLD
	if sim.hill_holder >= 0:
		col = Palette.color(sim.hill_holder).lerp(HILL_GOLD, 0.25)
	elif sim.hill_holder == -2:
		col = Color.WHITE if fmod(_time * 4.0, 1.0) < 0.5 else HILL_GOLD
	var ring: MeshInstance3D = _hill.get_node("Ring")
	(ring.material_override as StandardMaterial3D).albedo_color = Color(col, 0.95)
	var disc: MeshInstance3D = _hill.get_node("Disc")
	var disc_col := HILL_GOLD if sim.hill_holder == -2 else col
	(disc.material_override as StandardMaterial3D).albedo_color = Color(disc_col, 0.16 + 0.06 * sin(_time * 3.0))
	var beam: MeshInstance3D = _hill.get_node("Beam")
	(beam.material_override as StandardMaterial3D).albedo_color = Color(disc_col, 0.10)
	_hill.scale = Vector3(r, 1.0, r) * (1.0 + 0.02 * sin(_time * 2.5))
	_hill.get_node("Pupil").rotation.y = _time * 0.6
	# Prochaine place : apparaît dans les 6 dernières secondes, et clignote.
	var soon := sim.hill_timer < 6.0
	_hill_next.visible = soon and fmod(_time * 2.0, 1.0) < 0.6
	var n := sim.next_hill_center()
	_hill_next.position = Vector3(n.x, 0.0, n.y)
	_hill_next.scale = Vector3(r, 1.0, r)


func _make_hill(alpha: float) -> Node3D:
	var root := Node3D.new()
	var ring := MeshInstance3D.new()
	ring.name = "Ring"
	ring.mesh = ToyModels.torus(0.93, 1.0)
	ring.material_override = Palette.flat(Color(HILL_GOLD, alpha))
	ring.position.y = 0.12
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(ring)
	if alpha < 1.0:
		return root
	var disc := MeshInstance3D.new()
	disc.name = "Disc"
	disc.mesh = ToyModels.cyl(1.0, 1.0, 0.02, 40)
	disc.material_override = Palette.flat(Color(HILL_GOLD, 0.18))
	disc.position.y = 0.08
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(disc)
	# Pupille fendue au centre : c'est l'œil du kraken, dessiné sur l'eau.
	var pupil := Node3D.new()
	pupil.name = "Pupil"
	root.add_child(pupil)
	var dark := Palette.flat(Color(0.12, 0.05, 0.12, 0.45))
	var slit := MeshInstance3D.new()
	slit.mesh = ToyModels.cyl(1.0, 1.0, 0.02, 24)
	slit.material_override = dark
	slit.scale = Vector3(0.12, 1.0, 0.5)
	slit.position.y = 0.1
	slit.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pupil.add_child(slit)
	# Colonne de lumière légère, pour repérer l'Œil de loin.
	var beam := MeshInstance3D.new()
	beam.name = "Beam"
	var bmesh := ToyModels.cyl(0.98, 1.0, 3.0, 40)
	bmesh.cap_top = false
	bmesh.cap_bottom = false
	beam.mesh = bmesh
	var bm := Palette.flat(Color(HILL_GOLD, 0.1))
	bm.cull_mode = BaseMaterial3D.CULL_DISABLED
	beam.material_override = bm
	beam.position.y = 1.5
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(beam)
	return root


# --- Course : bouées et flèches ---------------------------------------------

const BUOY_RED := Color("c8443a")
const BUOY_WHITE := Color("efe6d2")
const BUOY_BLACK := Color("2a2a30")


func _sync_race() -> void:
	if sim.mode != "course" and sim.mode != "drapeau":
		return
	if _race == null and sim.mode == "course":
		_race = Node3D.new()
		add_child(_race)
		for i in sim.arena.race_gates.size():
			_race.add_child(_make_gate(i))
	# Flotteurs et bouées qui dansent sur l'eau.
	for gate in (_race.get_children() if _race != null else []):
		var k := 0
		for f in gate.get_children():
			f.position.y = (f.get_meta("y0", 0.0) as float) + sin(_time * 2.2 + k * 0.7) * 0.05
			k += 1
	# Une flèche par navire, de sa couleur, vers sa prochaine porte.
	var seen := {}
	for s in sim.ships:
		if not s.alive or sim.over:
			continue
		seen[s.slot] = true
		var arrow: Node3D = _arrows.get(s.slot)
		if arrow == null:
			arrow = _make_arrow(s.slot)
			add_child(arrow)
			_arrows[s.slot] = arrow
		var to := _objective(s) - s.pos
		var dir := to.normalized()
		var p := s.pos + dir * 3.4
		arrow.position = Vector3(p.x, 0.35 + 0.06 * sin(_time * 5.0), p.y)
		arrow.rotation.y = -dir.angle()
	for k in _arrows.keys():
		_arrows[k].visible = seen.has(k)


## Où la flèche d'un navire pointe : sa prochaine porte, ou le coffre à aller chercher.
func _objective(s: ShipState) -> Vector2:
	if sim.mode == "course":
		return sim.gate_center(sim.next_gate(s.slot))
	var t: int = sim.teams[s.slot]
	if sim.carries_flag(s.slot):
		return sim.flag_home(t)
	if not sim.flag_at_home(t):
		return sim.flag_pos[t]
	return sim.flag_pos[1 - t]


# --- Capture du drapeau : coffres et bases ------------------------------------

func _sync_flags(frac: float) -> void:
	if sim.mode != "drapeau":
		return
	if _flags.is_empty():
		for t in 2:
			var home := _make_base(t)
			var h := sim.flag_home(t)
			home.position = Vector3(h.x, 0.0, h.y)
			add_child(home)
			var chest := _make_chest(t)
			add_child(chest)
			_flags.append(chest)
	for t in 2:
		var chest := _flags[t]
		var c := sim.flag_carrier[t]
		var timer: Node3D = chest.get_node("Timer")
		if c >= 0 and sim.get_ship(c) != null:
			# Sur le pont du porteur, bien visible.
			var s := sim.get_ship(c)
			var p := s.prev_pos.lerp(s.pos, frac)
			chest.position = Vector3(p.x, 1.9 + 0.08 * sin(_time * 6.0), p.y)
			chest.rotation.y = _time * 1.5
			chest.scale = Vector3.ONE
			timer.visible = false
		else:
			var p := sim.flag_pos[t]
			chest.position = Vector3(p.x, 0.25 + 0.07 * sin(_time * 2.0 + t), p.y)
			chest.rotation.y = 0.3 + t * PI
			chest.scale = Vector3.ONE * 1.3
			# À l'eau : un cercle blanc se resserre jusqu'au retour au bercail.
			var dropped := not sim.flag_at_home(t)
			timer.visible = dropped
			if dropped:
				var k := clampf(sim.flag_timer[t] / sim.cfg.flag_return, 0.05, 1.0)
				timer.scale = Vector3(2.0 * k, 1.0, 2.0 * k)
				timer.rotation.y = -chest.rotation.y


## Un coffre de pirate aux couleurs de l'équipe : bois peint, ferrures dorées.
func _make_chest(t: int) -> Node3D:
	var root := Node3D.new()
	root.name = "Chest"
	var body_col := Palette.TEAM_MAIN[t]
	var wood := ToyModels.paint(body_col.darkened(0.15))
	var lid := ToyModels.paint(body_col)
	var gold := ToyModels.paint(Color("e2b44a"))
	ToyModels.part(root, ToyModels.box(Vector3(1.5, 0.75, 1.0)), Vector3(0, 0.38, 0), wood)
	ToyModels.part(root, ToyModels.cyl(0.5, 0.5, 1.5, 12), Vector3(0, 0.75, 0), lid, Vector3.ONE, Vector3(0, 0, PI * 0.5)).scale = Vector3(1.0, 1.0, 1.0)
	for x in [-0.5, 0.5]:
		ToyModels.part(root, ToyModels.box(Vector3(0.14, 0.8, 1.04)), Vector3(x, 0.4, 0), gold)
		ToyModels.part(root, ToyModels.cyl(0.53, 0.53, 0.14, 12), Vector3(x, 0.75, 0), gold, Vector3.ONE, Vector3(0, 0, PI * 0.5))
	ToyModels.part(root, ToyModels.box(Vector3(0.26, 0.3, 0.1)), Vector3(0, 0.62, 0.52), gold)
	# Colonne de lumière : on repère le coffre de loin, même sur le pont d'un voleur.
	var beam := MeshInstance3D.new()
	var bmesh := ToyModels.cyl(0.55, 0.55, 7.0, 20)
	bmesh.cap_top = false
	bmesh.cap_bottom = false
	beam.mesh = bmesh
	var bm := Palette.flat(Color(body_col.lightened(0.3), 0.16))
	bm.cull_mode = BaseMaterial3D.CULL_DISABLED
	beam.material_override = bm
	beam.position.y = 3.5
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(beam)
	var timer := MeshInstance3D.new()
	timer.name = "Timer"
	timer.mesh = ToyModels.torus(0.9, 1.0)
	timer.material_override = Palette.flat(Color(1, 1, 1, 0.8))
	timer.position.y = -0.15
	timer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(timer)
	return root


## La base : un cercle aux couleurs de l'équipe, là où dort son coffre
## (et où l'on rapporte celui de l'adversaire).
func _make_base(t: int) -> Node3D:
	var root := Node3D.new()
	var r := sim.cfg.flag_touch + 0.6
	var ring := MeshInstance3D.new()
	ring.mesh = ToyModels.torus(0.9, 1.0)
	ring.material_override = Palette.flat(Color(Palette.TEAM_MAIN[t].lightened(0.15), 0.9))
	ring.scale = Vector3(r, 1.0, r)
	ring.position.y = 0.1
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(ring)
	var disc := MeshInstance3D.new()
	disc.mesh = ToyModels.cyl(1.0, 1.0, 0.02, 32)
	disc.material_override = Palette.flat(Color(Palette.TEAM_MAIN[t], 0.18))
	disc.scale = Vector3(r, 1.0, r)
	disc.position.y = 0.07
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(disc)
	return root


## Une porte : deux bouées à fanion, reliées par une ligne de flotteurs.
## La ligne d'arrivée (porte 0) est en noir et blanc, avec des drapeaux à damier.
func _make_gate(i: int) -> Node3D:
	var g := sim.arena.race_gates[i]
	var finish := i == 0
	var root := Node3D.new()
	var a := Vector3(g[0].x, 0.0, g[0].y)
	var b := Vector3(g[1].x, 0.0, g[1].y)
	var light := BUOY_BLACK if finish else BUOY_WHITE
	var dark := BUOY_WHITE if finish else BUOY_RED
	var count := maxi(2, int(a.distance_to(b) / 0.9))
	var cork := ToyModels.sph(0.17, 10)
	var mat_l := ToyModels.paint(light, false)
	var mat_d := ToyModels.paint(dark, false)
	for k in range(1, count):
		var f := ToyModels.part(root, cork, a.lerp(b, float(k) / count), mat_d if k % 2 == 0 else mat_l, Vector3(1.0, 0.7, 1.0))
		f.set_meta("y0", 0.02)
	for end: Vector3 in [a, b]:
		var buoy := Node3D.new()
		buoy.position = end
		buoy.set_meta("y0", 0.0)
		root.add_child(buoy)
		var paint_d := ToyModels.paint(dark)
		var paint_l := ToyModels.paint(light)
		ToyModels.part(buoy, ToyModels.cyl(0.42, 0.55, 0.7, 14), Vector3(0, 0.2, 0), paint_d)
		ToyModels.part(buoy, ToyModels.cyl(0.44, 0.44, 0.2, 14), Vector3(0, 0.38, 0), paint_l)
		ToyModels.part(buoy, ToyModels.cyl(0.08, 0.42, 0.55, 14), Vector3(0, 0.82, 0), paint_d)
		ToyModels.part(buoy, ToyModels.cyl(0.04, 0.04, 1.5, 6), Vector3(0, 1.6, 0), ToyModels.paint(Color("5a4632")))
		var flag := Node3D.new()
		flag.position = Vector3(0, 2.1, 0)
		buoy.add_child(flag)
		if finish:
			for fx in 3:
				for fy in 2:
					var cc := BUOY_BLACK if (fx + fy) % 2 == 0 else BUOY_WHITE
					ToyModels.part(flag, ToyModels.box(Vector3(0.24, 0.24, 0.04)), Vector3(0.14 + fx * 0.24, 0.12 - fy * 0.24, 0), ToyModels.paint(cc, false))
		else:
			# Fanion triangulaire.
			var pen := ToyModels.part(flag, ToyModels.cyl(0.0, 0.26, 0.04, 3), Vector3(0.36, 0, 0), ToyModels.paint(BUOY_RED), Vector3(1.0, 1.0, 1.0), Vector3(PI * 0.5, 0, PI * 0.5))
			pen.scale = Vector3(1.0, 1.0, 1.6)
		# Le fanion flotte vers l'extérieur de la porte.
		var out := (end - (a + b) * 0.5).normalized()
		flag.rotation.y = -atan2(out.z, out.x)
	return root


func _make_arrow(slot: int) -> Node3D:
	var root := Node3D.new()
	var m := Palette.flat(Color(Palette.color(slot).lightened(0.15), 0.92))
	for sgn in [-1.0, 1.0]:
		var bar := MeshInstance3D.new()
		bar.mesh = ToyModels.box(Vector3(1.1, 0.08, 0.3))
		bar.material_override = m
		bar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bar.rotation.y = sgn * 0.75
		bar.position = Vector3(-0.38, 0, sgn * 0.36)
		root.add_child(bar)
	return root


# --- Obus de mortier et chaînes ---------------------------------------------

func _sync_shells() -> void:
	var seen := {}
	for sh in sim.shells:
		seen[sh.id] = true
		var node: Node3D = _shells.get(sh.id, null)
		if node == null:
			node = Node3D.new()
			var ball := DioramaModels.add(node, ToyModels.sph(0.36, 12), DioramaModels.mat(Palette.IRON))
			ball.name = "Ball"
			# Cible sur l'eau : un cercle qui se resserre, pour pouvoir esquiver.
			var ring := MeshInstance3D.new()
			ring.name = "Ring"
			ring.mesh = ToyModels.torus(0.9, 1.0)
			ring.material_override = Palette.flat(Color(1.0, 0.55, 0.3, 0.8))
			ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			node.add_child(ring)
			add_child(node)
			_shells[sh.id] = node
		var t := clampf(sh.time / sh.flight, 0.0, 1.0)
		var p := sh.origin.lerp(sh.target, t)
		node.get_node("Ball").position = Vector3(p.x, 1.0 + 7.0 * 4.0 * t * (1.0 - t), p.y)
		var ring: Node3D = node.get_node("Ring")
		ring.position = Vector3(sh.target.x, 0.1, sh.target.y)
		ring.scale = Vector3.ONE * sim.cfg.mortar_blast * lerpf(1.3, 1.0, t)
	_prune(_shells, seen)


func _sync_chain(s: ShipState, p: Vector2) -> void:
	var on := s.alive and s.slow > 0.0
	var node: Node3D = _chains.get(s.slot, null)
	if not on:
		if node != null:
			node.visible = false
		return
	if node == null:
		node = Node3D.new()
		var iron := DioramaModels.mat(Color("4a4744"))
		for i in 10:
			var a := TAU * i / 10.0
			DioramaModels.add(node, ToyModels.torus(0.09, 0.17), iron, Vector3(cos(a) * 1.5, 0, sin(a) * 1.5), Vector3(0, -a, PI * 0.5 * (i % 2)))
		add_child(node)
		_chains[s.slot] = node
	node.visible = true
	node.position = Vector3(p.x, 0.9, p.y)
	node.rotation.y = _time * 2.0
	node.scale = Vector3(1.0, 1.0, 1.0)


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
