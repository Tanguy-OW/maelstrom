class_name WeaponsView
extends Node3D
## Affichage des armes : caisses de couleur, mines, zones sur l'eau (feu, huile, fumée,
## soufre), mur, bélier, câbles de grappin, jets de feu, obus en cloche, appât et
## tentacule. Lit la simulation, ne la modifie jamais.

const ROPE := Color("d8c39a")
## Couleur de chaque caisse : rouge l'arrière, jaune les flancs, bleu l'avant, blanc le soin.
const CRATE_COLORS := {
	"arriere": Color("d6382c"),
	"flancs": Color("f3e7c9"),
	"secondaire": Color("9a6ae0"),
	"avant": Color("2a7fd4"),
	"soin": Color("f4f1ea"),
}
const KRAKEN := Color("7d4a86")
const ROPE_SHADER := """
shader_type spatial;
uniform vec3 base : source_color;
uniform vec3 strand : source_color;
uniform float len = 1.0;
uniform float glow = 0.0;
void fragment() {
	// Torons en spirale : bandes en biais, trois tours par unité de longueur.
	float t = fract(UV.y * len * 3.0 + UV.x * 2.0);
	float band = smoothstep(0.35, 0.5, t) * (1.0 - smoothstep(0.85, 1.0, t));
	ALBEDO = mix(base, strand, band * 0.8);
	ROUGHNESS = 0.85;
	EMISSION = strand * glow * 1.4;
}
"""

var sim: Simulation
var _mines: Dictionary = {}
var _supplies: Dictionary = {}
var _cables: Dictionary = {}
var _jets: Dictionary = {}
var _zones: Dictionary = {}
var _walls: Dictionary = {}
var _rams: Dictionary = {}
var _stuns: Dictionary = {}
var _burns: Dictionary = {}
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
	for d in [_mines, _supplies, _cables, _jets, _zones, _walls, _rams, _stuns, _burns, _shells, _chains]:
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
	_sync_zones()
	_sync_hill(delta)
	_sync_race()
	_sync_flags(frac)
	for s in sim.ships:
		var p := s.prev_pos.lerp(s.pos, frac)
		var h := lerp_angle(s.prev_heading, s.heading, frac)
		_sync_cable(s, p, h, frac)
		_sync_jets(s, p, h)
		_sync_chain(s, p)
		_sync_wall(s, p, h)
		_sync_ram(s, p, h)
		_sync_stun(s, p)
		_sync_burn(s, p)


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
		if node == null:
			node = _make_crate(c.kind)
			add_child(node)
			_supplies[c.id] = node
		node.visible = c.active
		node.position = Vector3(c.pos.x, sin(_time * 1.8 + c.id) * 0.08, c.pos.y)
		var icon: Node3D = node.get_node_or_null("Icon")
		if icon != null:
			icon.rotation.y = _time * 1.6
			icon.position.y = (3.2 if c.kind in ["avant", "secondaire"] else 2.6) + sin(_time * 2.2 + c.id) * 0.12


## Une caisse par catégorie, reconnaissable à sa forme autant qu'à sa couleur :
## tonneau rouge (arrière), caisse carrée jaune (flancs), caisse en pointe bleue (avant),
## caisse blanche à croix verte (réparation). Au-dessus, une gemme à sa couleur tourne.
## Fichier, hauteur et orientation de chaque caisse.
const CRATE_PLACE := {
	"arriere": {"file": "arriere", "y": -0.2, "rot": 0.0},
	"flancs": {"file": "flancs", "y": -0.15, "rot": 0.3},
	"avant": {"file": "avant", "y": 0.0, "rot": 0.0},
	"secondaire": {"file": "avant", "y": 0.0, "rot": 0.0},
	"soin": {"file": "soin", "y": -0.1, "rot": 0.4},
}


func _make_crate(kind: String) -> Node3D:
	var root := Node3D.new()
	var col: Color = CRATE_COLORS.get(kind, Color.WHITE)
	var paint := DioramaModels.mat(col)
	var dark := DioramaModels.mat(col.darkened(0.35))
	var iron := DioramaModels.mat(Palette.IRON)
	# Les modèles viennent de Sculta (recettes dans assets/sculta/*.sculta) ;
	# on les repeint aux matières du jeu d'après le nom de chaque matière.
	var place: Dictionary = CRATE_PLACE.get(kind, CRATE_PLACE["soin"])
	var model: Node3D = (load("res://assets/sculta/caisse_%s.glb" % place.file) as PackedScene).instantiate()
	model.position = Vector3(0, place.y, 0)
	model.rotation.y = place.rot
	_repaint(model, {
		"peint": paint, "peint_fonce": dark, "fer": iron,
		"clair": DioramaModels.mat(col.lightened(0.3)),
		"vert": DioramaModels.mat(Color("3f9a52")),
	})
	root.add_child(model)
	# Un losange sur l'eau, à la couleur de la caisse : les navires ont des anneaux ronds,
	# les caisses des losanges. On ne confond plus la caisse jaune avec le navire jaune.
	var ring := Node3D.new()
	ring.name = "Diamond"
	ring.position.y = 0.04
	ring.rotation.y = PI * 0.25
	root.add_child(ring)
	var edge_mat := Palette.flat(Color(col, 0.85))
	var dark_edge := Palette.flat(Color(0.08, 0.06, 0.05, 0.55))
	for k in 4:
		var bar := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(2.1, 0.03, 0.16)
		bar.mesh = bm
		bar.material_override = edge_mat
		bar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var ang := k * PI * 0.5
		bar.rotation.y = ang
		bar.position = Vector3(cos(ang + PI * 0.5), 0.0, -sin(ang + PI * 0.5)) * 0.97
		ring.add_child(bar)
		# Un liseré sombre à l'extérieur, pour qu'il se détache sur l'écume.
		var rim := MeshInstance3D.new()
		var rmesh := BoxMesh.new()
		rmesh.size = Vector3(2.3, 0.02, 0.08)
		rim.mesh = rmesh
		rim.material_override = dark_edge
		rim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rim.rotation.y = ang
		rim.position = Vector3(cos(ang + PI * 0.5), -0.01, -sin(ang + PI * 0.5)) * 1.1
		ring.add_child(rim)
	var icon := Node3D.new()
	icon.name = "Icon"
	root.add_child(icon)
	var gem := DioramaModels.add(icon, ToyModels.sph(0.32, 6), Palette.flat(col.lightened(0.15)))
	gem.scale = Vector3(1.0, 1.4, 1.0)
	return root


## Remplace les matières d'un modèle importé par celles du jeu, d'après leur nom.
func _repaint(node: Node, mats: Dictionary) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			var m := mi.mesh.surface_get_material(i)
			if m != null and mats.has(m.resource_name):
				mi.set_surface_override_material(i, mats[m.resource_name])
	for ch in node.get_children():
		_repaint(ch, mats)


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
			node = _make_shell(sh)
			add_child(node)
			_shells[sh.id] = node
		var t := clampf(sh.time / sh.land, 0.0, 1.0)
		var p := sh.origin.lerp(sh.target, t)
		var high := 7.0 if sh.kind == "mortier" else 3.0
		var ball: Node3D = node.get_node("Ball")
		ball.position = Vector3(p.x, 1.0 + high * 4.0 * t * (1.0 - t), p.y)
		if sh.time >= sh.land:
			# L'appât flotte et fait des bulles : le tentacule arrive.
			ball.position = Vector3(sh.target.x, 0.1 + sin(_time * 9.0) * 0.08, sh.target.y)
			var bub: Node3D = node.get_node("Bubbles")
			bub.visible = true
			bub.position = Vector3(sh.target.x, 0.0, sh.target.y)
			for i in bub.get_child_count():
				var b: Node3D = bub.get_child(i)
				var k := fmod(_time * 1.6 + i * 0.37, 1.0)
				b.position.y = k * 1.4
				b.scale = Vector3.ONE * (1.0 - k)
		ball.rotation.x = sh.time * 6.0
		# Le kraken frappe de lui-même : pas d'appât, seulement les bulles.
		ball.visible = sh.land > 0.0
		var ring: Node3D = node.get_node("Ring")
		ring.position = Vector3(sh.target.x, 0.1, sh.target.y)
		var whole := clampf(sh.time / sh.flight, 0.0, 1.0)
		ring.scale = Vector3.ONE * float(node.get_meta("radius")) * lerpf(1.3, 1.0, whole)
	_prune(_shells, seen)


func _make_shell(sh: ShellState) -> Node3D:
	var node := Node3D.new()
	var col := Color(1.0, 0.55, 0.3, 0.8)
	var radius := sim.cfg.mortar_blast
	var ball: Node3D
	match sh.kind:
		"soufre":
			col = Color(0.95, 0.85, 0.2, 0.85)
			radius = sim.cfg.sulfur_radius
			ball = Node3D.new()
			DioramaModels.add(ball, ToyModels.cyl(0.3, 0.3, 0.6, 10), DioramaModels.mat(Color("e0c23a")))
			DioramaModels.add(ball, ToyModels.cyl(0.33, 0.33, 0.08, 10), DioramaModels.mat(Color("6b4a2a")), Vector3(0, 0.18, 0))
			DioramaModels.add(ball, ToyModels.cyl(0.33, 0.33, 0.08, 10), DioramaModels.mat(Color("6b4a2a")), Vector3(0, -0.18, 0))
			node.add_child(ball)
		"appat":
			col = Color(KRAKEN.lightened(0.3), 0.85)
			radius = sim.cfg.bait_radius
			ball = Node3D.new()
			DioramaModels.add(ball, ToyModels.sph(0.3, 10), DioramaModels.mat(Color("c0503a")))
			DioramaModels.add(ball, ToyModels.cyl(0.04, 0.04, 0.5, 5), DioramaModels.mat(ROPE), Vector3(0, 0.35, 0))
			node.add_child(ball)
			var bub := Node3D.new()
			bub.name = "Bubbles"
			bub.visible = false
			for i in 6:
				var a := TAU * i / 6.0
				var b := DioramaModels.add(bub, ToyModels.sph(0.16, 6), Palette.flat(Color(0.85, 0.95, 1.0, 0.8)), Vector3(cos(a) * 0.6, 0, sin(a) * 0.6))
				b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			node.add_child(bub)
		_:
			ball = DioramaModels.add(node, ToyModels.sph(0.36, 12), DioramaModels.mat(Palette.IRON))
	ball.name = "Ball"
	node.set_meta("radius", radius)
	# Cible sur l'eau : un cercle qui se resserre, pour pouvoir esquiver.
	var ring := MeshInstance3D.new()
	ring.name = "Ring"
	ring.mesh = ToyModels.torus(0.9, 1.0)
	ring.material_override = Palette.flat(col)
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.add_child(ring)
	return node


## Le tentacule de l'appât : il jaillit, frappe, et replonge.
func strike(p: Vector2) -> void:
	var root := Node3D.new()
	root.position = Vector3(p.x, -4.0, p.y)
	var flesh := DioramaModels.mat(KRAKEN)
	var belly := DioramaModels.mat(Color("e3b7c8"))
	for i in 6:
		var r0 := 0.75 - i * 0.11
		var seg := DioramaModels.add(root, ToyModels.cyl(r0 - 0.1, r0, 0.8, 10), flesh, Vector3(sin(i * 0.5) * 0.25, 0.4 + i * 0.75, 0))
		seg.rotation.z = sin(i * 0.5) * 0.2
		DioramaModels.add(root, ToyModels.sph(0.13, 6), belly, Vector3(sin(i * 0.5) * 0.25 + r0 * 0.9, 0.4 + i * 0.75, 0))
	add_child(root)
	root.rotation.y = randf() * TAU
	var tw := root.create_tween()
	tw.tween_property(root, "position:y", 0.0, 0.18).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tw.tween_property(root, "rotation:z", 1.2, 0.16).set_ease(Tween.EASE_IN)
	tw.tween_interval(0.25)
	tw.tween_property(root, "position:y", -5.0, 0.5).set_ease(Tween.EASE_IN)
	tw.tween_callback(root.queue_free)


# --- Zones sur l'eau ---------------------------------------------------------

func _sync_zones() -> void:
	var seen := {}
	for z in sim.zones:
		seen[z.id] = true
		var fire := z.kind == "feu" or z.burning > 0.0
		var key := "%s:%s" % [z.kind, "f" if fire else ""]
		var node: Node3D = _zones.get(z.id, null)
		if node != null and node.get_meta("key") != key:
			node.queue_free()
			node = null
		if node == null:
			node = _make_zone(z, fire)
			node.set_meta("key", key)
			add_child(node)
			_zones[z.id] = node
		var age := 1.0 - z.life / maxf(z.max_life, 0.001)
		node.position = Vector3(z.pos.x, 0.06, z.pos.y)
		match z.kind:
			"fumee":
				# La fumée gonfle, monte et s'efface.
				node.scale = Vector3.ONE * z.radius * lerpf(0.6, 1.15, minf(age * 3.0, 1.0))
				node.position.y = 0.4 + age * 0.8
				node.rotation.y = _time * 0.3 + z.id
			"soufre":
				node.scale = Vector3.ONE * z.radius * lerpf(0.5, 1.1, minf(age * 4.0, 1.0))
				node.rotation.y = _time * 0.8
			_:
				var fade := 1.0 if age < 0.8 else lerpf(1.0, 0.4, (age - 0.8) / 0.2)
				if fire:
					# Le nœud reste à l'échelle 1 : les particules ne doivent pas s'aplatir.
					var flick := 1.0 + sin(_time * 21.0 + z.id) * 0.05
					var r := z.radius * fade
					node.get_node("Disc").scale = Vector3(r * flick, 1.0, r * flick)
					var blaze: Node3D = node.get_node("Blaze")
					FlameFx.set_blaze_radius(blaze, r * 0.85)
					FlameFx.flicker(blaze, _time, z.id)
				else:
					node.scale = Vector3(z.radius * fade, 1.0, z.radius * fade)
	_prune(_zones, seen)


func _make_zone(z: ZoneState, fire: bool) -> Node3D:
	var root := Node3D.new()
	var no_shadow := GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if fire:
		# Nappe de feu : bois et huile carbonisés, fissures de braise, halo orange sur l'eau.
		var disc := FlameFx.pool(float(z.id) * 1.37)
		disc.name = "Disc"
		disc.position.y = 0.02
		root.add_child(disc)
		var blaze := FlameFx.blaze(z.radius * 0.85)
		blaze.name = "Blaze"
		root.add_child(blaze)
		var l := FlameFx.light(z.radius * 3.0 + 2.0, 1.6)
		l.position = Vector3(0, 1.0, 0)
		blaze.add_child(l)
		return root
	match z.kind:
		"huile":
			var slick := DioramaModels.add(root, ToyModels.cyl(1.0, 1.0, 0.05, 22), Palette.flat(Color(0.05, 0.05, 0.07, 0.82)))
			slick.cast_shadow = no_shadow
			# Reflets irisés : on voit que ça glisse.
			for i in 3:
				var a := TAU * i / 3.0 + z.id
				var sheen := DioramaModels.add(root, ToyModels.torus(0.16 + i * 0.08, 0.22 + i * 0.08), Palette.flat(Color(0.55, 0.4, 0.85, 0.55)), Vector3(cos(a) * 0.45, 0.05, sin(a) * 0.45))
				sheen.cast_shadow = no_shadow
		"fumee":
			for i in 5:
				var a := TAU * i / 5.0 + z.id
				var puff := DioramaModels.add(root, ToyModels.sph(0.55, 10), Palette.flat(Color(0.82, 0.82, 0.8, 0.72)), Vector3(cos(a) * 0.45, sin(i * 1.7) * 0.15, sin(a) * 0.45))
				puff.cast_shadow = no_shadow
		"soufre":
			for i in 4:
				var a := TAU * i / 4.0
				var puff := DioramaModels.add(root, ToyModels.sph(0.55, 10), Palette.flat(Color(0.95, 0.86, 0.25, 0.6)), Vector3(cos(a) * 0.4, 0.3, sin(a) * 0.4))
				puff.cast_shadow = no_shadow
	return root


# --- Mur, bélier, soufre, brûlure ---------------------------------------------

func _sync_wall(s: ShipState, p: Vector2, h: float) -> void:
	var on := s.alive and s.rear == "mur" and s.rear_on
	var node: Node3D = _walls.get(s.slot, null)
	if not on:
		if node != null:
			node.visible = false
		return
	if node == null:
		node = Node3D.new()
		var wood := DioramaModels.mat(Color("8a5a33"))
		var dark := DioramaModels.mat(Color("5a3a20"))
		var w := sim.cfg.wall_width
		for i in 6:
			var z := lerpf(-w * 0.5 + 0.28, w * 0.5 - 0.28, i / 5.0)
			DioramaModels.add(node, ToyModels.box(Vector3(0.18, 1.5 + (i % 2) * 0.25, 0.52)), wood, Vector3(0, 0.6, z))
		DioramaModels.add(node, ToyModels.box(Vector3(0.22, 0.16, w)), dark, Vector3(0, 0.95, 0))
		add_child(node)
		_walls[s.slot] = node
	node.visible = true
	var fwd := Vector2(cos(h), sin(h))
	var c := p - fwd * (sim.cfg.ship_half_length + sim.cfg.ship_radius + 0.55)
	node.position = Vector3(c.x, sin(_time * 3.0) * 0.05, c.y)
	node.rotation.y = -h


func _sync_ram(s: ShipState, p: Vector2, h: float) -> void:
	var on := s.alive and s.front == "belier"
	var node: Node3D = _rams.get(s.slot, null)
	if not on:
		if node != null:
			node.visible = false
		return
	if node == null:
		node = Node3D.new()
		# Éperon de fer à la proue ; une vague d'étrave quand on charge.
		DioramaModels.add(node, ToyModels.cyl(0.0, 0.32, 1.1, 8), DioramaModels.mat(Palette.IRON), Vector3(0.45, 0.45, 0), Vector3(0, 0, -PI * 0.5))
		var foam := DioramaModels.add(node, ToyModels.cyl(0.0, 1.0, 1.4, 10), Palette.flat(Color(1, 1, 1, 0.7)), Vector3(-0.2, 0.15, 0), Vector3(0, 0, -PI * 0.5))
		foam.name = "Foam"
		foam.scale = Vector3(1.0, 1.0, 0.35)
		foam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)
		_rams[s.slot] = node
	node.visible = true
	var fwd := Vector2(cos(h), sin(h))
	var bow := p + fwd * (sim.cfg.ship_half_length + sim.cfg.ship_radius * 0.6)
	node.position = Vector3(bow.x, 0.0, bow.y)
	node.rotation.y = -h
	var foam_node: Node3D = node.get_node("Foam")
	foam_node.visible = s.front_on
	foam_node.scale = Vector3(1.0 + sin(_time * 18.0) * 0.1, 1.0, 0.35)


func _sync_stun(s: ShipState, p: Vector2) -> void:
	var on := s.alive and (s.stun > 0.0 or s.held > 0.0)
	var node: Node3D = _stuns.get(s.slot, null)
	if not on:
		if node != null:
			node.visible = false
		return
	if node == null:
		node = Node3D.new()
		for i in 5:
			var a := TAU * i / 5.0
			var star := DioramaModels.add(node, ToyModels.sph(0.2, 5), Palette.flat(Color("ffe35a")), Vector3(cos(a) * 1.1, 0, sin(a) * 1.1))
			star.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)
		_stuns[s.slot] = node
	node.visible = true
	node.position = Vector3(p.x, 2.6 + sin(_time * 4.0) * 0.1, p.y)
	node.rotation.y = _time * (5.0 if s.stun > 0.0 else 1.5)


func _sync_burn(s: ShipState, p: Vector2) -> void:
	var on := s.alive and s.burn > 0.0
	var node: Node3D = _burns.get(s.slot, null)
	if node != null and node.get_meta("on", true) != on:
		FlameFx.set_on(node, on)
		node.set_meta("on", on)
	if not on:
		return
	if node == null:
		# Le pont du navire prend feu : foyers sur le château, le flanc et l'avant, fumée qui traîne.
		node = FlameFx.ship_fire(1.25)
		var l := FlameFx.light(4.0, 1.4)
		l.position = Vector3(0, 1.2, 0)
		node.add_child(l)
		add_child(node)
		_burns[s.slot] = node
	node.position = Vector3(p.x, 0.0, p.y)
	node.rotation.y = -s.heading
	FlameFx.flicker(node, _time, s.slot)


func _sync_chain(s: ShipState, p: Vector2) -> void:
	var on := s.alive and s.slow > 0.0
	var node: Node3D = _chains.get(s.slot, null)
	if not on:
		if node != null:
			node.visible = false
		return
	if node == null:
		node = Node3D.new()
		# Une chaîne de laiton enroulée autour de la coque, et deux boulets qui la lestent.
		var brass := DioramaModels.mat(Color("e0b24a"))
		var iron := DioramaModels.mat(Color("2e2c2b"))
		for i in 14:
			var a := TAU * i / 14.0
			DioramaModels.add(node, ToyModels.torus(0.13, 0.24), brass, Vector3(cos(a) * 2.0, 0, sin(a) * 2.0), Vector3(0, -a, PI * 0.5 * (i % 2)))
		for k in 2:
			var a2 := PI * k
			DioramaModels.add(node, _iron_ball(), iron, Vector3(cos(a2) * 2.0, 0, sin(a2) * 2.0), Vector3.ZERO)
		add_child(node)
		_chains[s.slot] = node
	node.visible = true
	node.position = Vector3(p.x, 0.9, p.y)
	node.rotation.y = _time * 2.6
	var pulse := 1.0 + 0.08 * sin(_time * 9.0)
	node.scale = Vector3(pulse, 1.0, pulse)


func _iron_ball() -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = 0.34
	m.height = 0.68
	m.radial_segments = 12
	m.rings = 6
	return m


# --- Grappin -----------------------------------------------------------------

func _sync_cable(s: ShipState, p: Vector2, h: float, frac: float) -> void:
	var on := s.alive and (s.hook_target >= 0 or s.hook_anchor_on or s.hook_floater >= 0)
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
			# Le croc mord le bordage, côté tireur : il reste visible au lieu de se cacher sous le pont.
			b2 += (a2 - b2).normalized() * sim.cfg.ship_radius * 0.9
	elif s.hook_floater >= 0:
		for f in sim.floaters:
			if f.id == s.hook_floater:
				b2 = f.prev_pos.lerp(f.pos, frac)
	var a := Vector3(a2.x, 0.9, a2.y)
	var b := Vector3(b2.x, 1.0, b2.y)
	# Le lancer : le croc file de la proue jusqu'à sa prise, en un éclair, avec un arc.
	var k := clampf(s.hook_time / 0.18, 0.0, 1.0)
	b = a.lerp(b, k) + Vector3.UP * sin(k * PI) * 1.2
	var rope: MeshInstance3D = node.get_node("Rope")
	var len3 := a.distance_to(b)
	# Le cylindre (axe Y, longueur 1) est orienté de a vers b, puis étiré : on pose la base
	# à la main, look_at ne garde pas l'étirement.
	rope.position = (a + b) * 0.5
	var rmat: ShaderMaterial = rope.material_override
	rmat.set_shader_parameter("len", len3)
	# Au moment où le croc mord, la corde se tend et luit un instant.
	rmat.set_shader_parameter("glow", clampf(1.0 - (s.hook_time - 0.18) / 0.4, 0.0, 1.0) if s.hook_time >= 0.18 else 0.0)
	if len3 > 0.01:
		var y := (b - a) / len3
		var x := y.cross(Vector3.UP if absf(y.y) < 0.95 else Vector3.RIGHT).normalized()
		var z := x.cross(y)
		rope.basis = Basis(x, y * len3, z)
	var hook: Node3D = node.get_node("Hook")
	hook.position = b
	hook.rotation.y = -atan2(b.z - a.z, b.x - a.x)
	# Le câble se tend : il vibre un peu.
	rope.position.y += sin(_time * 30.0) * 0.03


func _make_cable(slot: int) -> Node3D:
	var root := Node3D.new()
	var rope := MeshInstance3D.new()
	rope.name = "Rope"
	# Une corde torsadée : des torons clairs et sombres en spirale, teintés de la couleur
	# du joueur. Elle tranche sur l'eau et ne ressemble plus à une tige.
	rope.mesh = ToyModels.cyl(0.13, 0.13, 1.0, 8)
	var rm := ShaderMaterial.new()
	var rs := Shader.new()
	rs.code = ROPE_SHADER
	rm.shader = rs
	rm.set_shader_parameter("base", ROPE.darkened(0.5).lerp(Palette.color(slot), 0.45))
	rm.set_shader_parameter("strand", ROPE.lerp(Palette.color(slot), 0.3).lightened(0.15))
	rope.material_override = rm
	root.add_child(rope)
	var hook := Node3D.new()
	hook.name = "Hook"
	root.add_child(hook)
	# Un croc à quatre branches, en fer sombre, cerclé de la couleur du joueur :
	# vu de haut, une croix noire nette au bout du câble.
	var iron := DioramaModels.mat(Palette.IRON.darkened(0.35))
	DioramaModels.add(hook, ToyModels.cyl(0.1, 0.1, 0.9, 8), iron, Vector3.ZERO, Vector3(0, 0, PI * 0.5))
	for i in 4:
		var ang := i * PI * 0.5
		var arm := Node3D.new()
		arm.rotation.x = ang
		hook.add_child(arm)
		DioramaModels.add(arm, ToyModels.cyl(0.08, 0.05, 0.55, 6), iron, Vector3(0.38, 0, 0.24), Vector3(PI * 0.5 - 0.5, 0, 0))
	DioramaModels.add(hook, ToyModels.torus(0.16, 0.24), DioramaModels.mat(Palette.color(slot)), Vector3(-0.42, 0, 0), Vector3(0, 0, PI * 0.5))
	return root


# --- Flammes et bouclier -----------------------------------------------------

func _sync_jets(s: ShipState, p: Vector2, h: float) -> void:
	var lft := Vector2(sin(h), -cos(h))
	for side in [-1, 1]:
		var key := s.slot * 2 + (0 if side < 0 else 1)
		var on := s.alive and (s.jet_left if side < 0 else s.jet_right)
		var node: Node3D = _jets.get(key, null)
		if node == null:
			if not on:
				continue
			node = FlameFx.jet(sim.cfg.flames_length, sim.cfg.flames_width)
			add_child(node)
			_jets[key] = node
		# Les flammes déjà lâchées finissent leur course même quand le jet s'arrête.
		if node.get_meta("on", false) != on:
			FlameFx.set_on(node, on)
			node.get_node("Glow").visible = on
			node.set_meta("on", on)
		if not on:
			continue
		var dir := lft if side < 0 else -lft
		var base := p + dir * (sim.cfg.ship_radius + 0.2)
		node.position = Vector3(base.x, 0.75, base.y)
		node.rotation.y = -atan2(dir.y, dir.x)
		FlameFx.flicker(node, _time, key)


func _prune(d: Dictionary, seen: Dictionary) -> void:
	for k in d.keys():
		if not seen.has(k):
			d[k].queue_free()
			d.erase(k)
