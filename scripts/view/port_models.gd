class_name PortModels
extends RefCounted
## Le Port de contrebande, en jouet : maisons basses aux toits de tuile et d'ardoise,
## quais de pierre, ponts en dos d'âne, Douane et son phare, faisceaux de pieux, lanternes.
## Même facture que DioramaModels (facettes nettes, arêtes chanfreinées, couleurs par sommet).
## Unité : 1 = 1 mètre ; pivot en bas au centre.

const QUAY_TOP := Color("b9ab8e")
const QUAY_SIDE := Color("7d7262")
const QUAY_EDGE := Color("cfc3a6")
const WALLS: Array[Color] = [Color("efe2c4"), Color("e6c992"), Color("d9a066"), Color("c97c5d"), Color("a9b9a9"), Color("b9c3c9"), Color("e8d2b4"), Color("d8b98a")]
const ROOFS: Array[Color] = [Color("a95a44"), Color("8e4b3a"), Color("b8704f"), Color("5b6170"), Color("4e5563"), Color("7a5545"), Color("8a7f72")]
const TIMBER := Color("5a3f2c")
const WINDOW := Color("2f3640")
const WINDOW_LIT := Color("f0c46c")
const SHUTTER: Array[Color] = [Color("3f6e78"), Color("6b8f4e"), Color("8a3b32"), Color("3b5a85")]
const IRON := Color("2c2e33")
const LANTERN := Color("ffd88a")


static func _f() -> DioramaModels.Facets:
	return DioramaModels.Facets.new()


static func _box(f: DioramaModels.Facets, size: Vector3, col: Color, at: Vector3, r := 0.04) -> void:
	DioramaModels.bevel_box(size, r, col, f, at)


## Maison de quai : murs, toit à deux pans en rangs de tuiles, fenêtres à volets, porte,
## cheminée. Façade principale vers +Z. Deux silhouettes qui alternent le long des quais :
## toit long (faîte selon X) ou pignon sur rue (faîte selon Z, le triangle vers le canal).
## Murs bas et pente douce : on doit voir les navires derrière.
static func house(w: float, d: float, wall_h: float, rng: RandomNumberGenerator, lit_chance := 0.25, gable_front := false) -> Node3D:
	var root := Node3D.new()
	var f := _f()
	var wall: Color = WALLS[rng.randi() % WALLS.size()]
	var roof: Color = ROOFS[rng.randi() % ROOFS.size()]
	var shutter: Color = SHUTTER[rng.randi() % SHUTTER.size()]
	_box(f, Vector3(w, wall_h, d), wall, Vector3(0, wall_h * 0.5, 0), 0.05)
	_box(f, Vector3(w + 0.04, 0.28, d + 0.04), QUAY_SIDE, Vector3(0, 0.14, 0), 0.03)
	_box(f, Vector3(w + 0.06, 0.1, d + 0.06), TIMBER, Vector3(0, wall_h - 0.05, 0), 0.02)
	# Toit : on le construit dans le repère du faîte (a le long du faîte, b en travers).
	var length := d if gable_front else w
	var span := w if gable_front else d
	var o := 0.16
	var rh := span * rng.randf_range(0.26, 0.34)
	var a0 := -length * 0.5 - o
	var a1 := length * 0.5 + o
	var be := span * 0.5 + o
	var y0 := wall_h - 0.04
	var y1 := wall_h + rh
	var bands := 4
	for sgn: float in [1.0, -1.0]:
		# Rangs de tuiles : bandes alternées du bas du pan jusqu'au faîte.
		for k in bands:
			var t0 := float(k) / bands
			var t1 := float(k + 1) / bands
			var b0 := be * (1.0 - t0) * sgn
			var b1 := be * (1.0 - t1) * sgn
			var ya := lerpf(y0, y1, t0)
			var yb := lerpf(y0, y1, t1)
			var col := roof if k % 2 == 0 else roof.darkened(0.09)
			f.poly([_rp(a0, ya, b0, gable_front), _rp(a1, ya, b0, gable_front), _rp(a1, yb, b1, gable_front), _rp(a0, yb, b1, gable_front)], col, _rp(0, 1, sgn, gable_front))
		f.poly([_rp(a0, y0, be * sgn, gable_front), _rp(a1, y0, be * sgn, gable_front), _rp(a1, y0 - 0.1, be * sgn, gable_front), _rp(a0, y0 - 0.1, be * sgn, gable_front)], roof.darkened(0.3), _rp(0, 0, sgn, gable_front))
	# Pignons (triangles de mur) aux deux bouts du faîte, avec une lucarne ronde.
	for sa: float in [-1.0, 1.0]:
		var a := length * 0.5 * sa
		f.poly([_rp(a, y0, span * 0.5, gable_front), _rp(a, y0, -span * 0.5, gable_front), _rp(a, y1 - 0.04, 0, gable_front)], wall, _rp(sa, 0, 0, gable_front))
		if gable_front and rh > 0.55:
			_box(f, Vector3(0.26, 0.26, 0.05), WINDOW_LIT if rng.randf() < lit_chance else WINDOW, _rp(a + 0.03 * sa, y0 + rh * 0.4, 0, gable_front), 0.06)
	var ridge := _rp(a1 - a0 + 0.04, 0.1, 0.16, gable_front)
	_box(f, Vector3(absf(ridge.x), 0.1, absf(ridge.z)), roof.darkened(0.25), Vector3(0, y1 + 0.02, 0), 0.03)
	# Cheminée sur le pan arrière.
	if rng.randf() < 0.65:
		var ca := rng.randf_range(-length * 0.3, length * 0.3)
		var cp := _rp(ca, wall_h + rh * 0.6, -span * 0.16, gable_front)
		_box(f, Vector3(0.36, 0.75, 0.36), Color("8f5a46"), cp, 0.04)
		_box(f, Vector3(0.46, 0.1, 0.46), Color("5d4038"), cp + Vector3(0, 0.4, 0), 0.03)
	# Fenêtres à volets sur les quatre faces ; une porte au milieu de la façade avant.
	for face in 4:
		var along_x := face < 2
		var sgn := 1.0 if face % 2 == 0 else -1.0
		var side_len := w if along_x else d
		var n := maxi(1, int(side_len / 1.05))
		for k in n:
			var u := lerpf(-side_len * 0.5, side_len * 0.5, (k + 0.5) / n)
			var c := Vector3(u, 0, d * 0.5 * sgn + 0.03 * sgn) if along_x else Vector3(w * 0.5 * sgn + 0.03 * sgn, 0, u)
			if face == 0 and k == n / 2:
				_box(f, Vector3(0.46, 0.8, 0.08) if along_x else Vector3(0.08, 0.8, 0.46), TIMBER, c + Vector3(0, 0.6, 0), 0.03)
				continue
			var y := wall_h * 0.6
			var lit := rng.randf() < lit_chance
			_box(f, Vector3(0.32, 0.4, 0.06) if along_x else Vector3(0.06, 0.4, 0.32), WINDOW_LIT if lit else WINDOW, c + Vector3(0, y, 0), 0.02)
			for sv: float in [-1.0, 1.0]:
				var off := Vector3(0.24 * sv, y, 0.01 * sgn) if along_x else Vector3(0.01 * sgn, y, 0.24 * sv)
				_box(f, Vector3(0.11, 0.42, 0.05) if along_x else Vector3(0.05, 0.42, 0.11), shutter, c + off, 0.02)
	DioramaModels.add(root, f.commit(), DioramaModels.vmat())
	return root


## Point du toit : a le long du faîte, b en travers ; le faîte suit X, ou Z pour un pignon sur rue.
static func _rp(a: float, y: float, b: float, gable_front: bool) -> Vector3:
	return Vector3(b, y, a) if gable_front else Vector3(a, y, b)


## Bloc de quai : la maçonnerie qui sort de l'eau, avec un liseré de pierres de taille
## et des défenses de bois sur les faces. Pivot au centre du rectangle, au niveau de l'eau.
static func quay(size: Vector2, height := 0.9) -> Node3D:
	var root := Node3D.new()
	var f := _f()
	_box(f, Vector3(size.x, height + 1.0, size.y), QUAY_SIDE, Vector3(0, (height - 1.0) * 0.5, 0), 0.06)
	_box(f, Vector3(size.x - 0.1, 0.08, size.y - 0.1), QUAY_TOP, Vector3(0, height + 0.02, 0), 0.02)
	# Liseré de dalles au bord du quai.
	for sgn: float in [-1.0, 1.0]:
		_box(f, Vector3(size.x + 0.06, 0.12, 0.34), QUAY_EDGE, Vector3(0, height + 0.02, (size.y * 0.5 - 0.15) * sgn), 0.03)
		_box(f, Vector3(0.34, 0.12, size.y + 0.06), QUAY_EDGE, Vector3((size.x * 0.5 - 0.15) * sgn, height + 0.02, 0), 0.03)
	# Défenses de bois verticales, régulières.
	for sgn: float in [-1.0, 1.0]:
		var x := -size.x * 0.5 + 1.2
		while x < size.x * 0.5 - 0.8:
			_box(f, Vector3(0.18, height + 0.3, 0.14), DioramaModels.DOCK_WOOD_DARK, Vector3(x, height * 0.5 - 0.2, (size.y * 0.5 + 0.06) * sgn), 0.03)
			x += 2.6
		var z := -size.y * 0.5 + 1.2
		while z < size.y * 0.5 - 0.8:
			_box(f, Vector3(0.14, height + 0.3, 0.18), DioramaModels.DOCK_WOOD_DARK, Vector3((size.x * 0.5 + 0.06) * sgn, height * 0.5 - 0.2, z), 0.03)
			z += 2.6
	DioramaModels.add(root, f.commit(), DioramaModels.vmat())
	return root


## Pont de pierre en dos d'âne entre deux points du quai (au niveau de l'eau).
## Le tablier passe assez haut pour que les navires glissent dessous.
static func bridge(a: Vector2, b: Vector2) -> Node3D:
	var root := Node3D.new()
	var span := a.distance_to(b)
	var mid := (a + b) * 0.5
	root.position = Vector3(mid.x, 0.0, mid.y)
	root.rotation.y = -atan2(b.y - a.y, b.x - a.x)
	var f := _f()
	var half := span * 0.5 + 0.9
	var width := 1.7
	var n := 9
	# Tablier en voussoirs, qui monte au milieu (dos d'âne).
	for k in n:
		var t0 := float(k) / n
		var t1 := float(k + 1) / n
		var x0 := lerpf(-half, half, t0)
		var x1 := lerpf(-half, half, t1)
		var y0 := 1.1 + 1.55 * sin(PI * t0)
		var y1 := 1.1 + 1.55 * sin(PI * t1)
		var cx := (x0 + x1) * 0.5
		var cy := (y0 + y1) * 0.5
		var piece := DioramaModels.bevel_box(Vector3(x1 - x0 + 0.06, 0.4, width), 0.04, DioramaModels.STONE if k % 2 == 0 else DioramaModels.STONE_ACCENT)
		var mi := DioramaModels.add(root, piece, DioramaModels.vmat(), Vector3(cx, cy, 0), Vector3(0, 0, atan2(y1 - y0, x1 - x0)))
		# Parapets.
		for sgn: float in [-1.0, 1.0]:
			DioramaModels.add(root, DioramaModels.bevel_box(Vector3(x1 - x0 + 0.04, 0.32, 0.18), 0.03, DioramaModels.STONE_DARK), DioramaModels.vmat(), Vector3(cx, cy + 0.34, (width * 0.5 - 0.09) * sgn), Vector3(0, 0, atan2(y1 - y0, x1 - x0)))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	# Culées sur les quais.
	for sx: float in [-1.0, 1.0]:
		_box(f, Vector3(1.4, 1.5, width + 0.3), QUAY_SIDE, Vector3((span * 0.5 + 0.5) * sx, 0.6, 0), 0.06)
	DioramaModels.add(root, f.commit(), DioramaModels.vmat())
	# Une lanterne au sommet.
	var lamp_node := lamp(0.8)
	lamp_node.position = Vector3(0, 2.65 + 0.15, width * 0.5 - 0.1)
	root.add_child(lamp_node)
	return root


## Pont-levis à deux volées de bois : chaque volée pivote sur son quai, tirée par deux
## chaînes depuis un portique à lanternes rouges. Levé, le canal est libre ; baissé, le
## tablier passe à hauteur de quai et ferme le canal. Animé par set_drawbridge().
static func drawbridge(a: Vector2, b: Vector2) -> Node3D:
	var root := Node3D.new()
	root.add_to_group("drawbridge")
	var span := a.distance_to(b)
	root.position = Vector3(a.x, 0.0, a.y)
	root.rotation.y = -atan2(b.y - a.y, b.x - a.x)
	var leaf_len := span * 0.5 + 0.02
	var width := 2.1
	var red := StandardMaterial3D.new()
	red.albedo_color = Color("6e1c16")
	red.emission_enabled = true
	red.emission = Color("ff3a22")
	red.emission_energy_multiplier = 0.0
	var pivots: Array[Node3D] = []
	var chains: Array = []
	for side in 2:
		var base_x := 0.0 if side == 0 else span
		var out := -1.0 if side == 0 else 1.0
		# Portique de bois sur le quai, derrière l'axe de la volée.
		var f := _f()
		for sz: float in [-1.0, 1.0]:
			_box(f, Vector3(0.32, 2.9, 0.32), TIMBER, Vector3(base_x + 0.6 * out, 0.9 + 1.45, (width * 0.5 + 0.25) * sz), 0.04)
			_box(f, Vector3(0.5, 0.4, 0.5), QUAY_SIDE, Vector3(base_x + 0.6 * out, 0.9 + 0.2, (width * 0.5 + 0.25) * sz), 0.05)
		_box(f, Vector3(0.36, 0.3, width + 0.9), TIMBER.darkened(0.15), Vector3(base_x + 0.6 * out, 0.9 + 2.85, 0), 0.04)
		# Treuil.
		_box(f, Vector3(0.6, 0.5, 0.9), DioramaModels.DOCK_WOOD_DARK, Vector3(base_x + 1.5 * out, 0.9 + 0.25, -width * 0.5), 0.05)
		DioramaModels.add(root, f.commit(), DioramaModels.vmat())
		for sz: float in [-1.0, 1.0]:
			var lamp_glass := MeshInstance3D.new()
			lamp_glass.mesh = DioramaModels.bevel_cyl(0.16, 0.16, 0.3, 6, 0.03)
			lamp_glass.material_override = red
			lamp_glass.position = Vector3(base_x + 0.6 * out, 0.9 + 3.05, (width * 0.5 + 0.25) * sz)
			lamp_glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			root.add_child(lamp_glass)
		# La volée : tablier de planches, bandes de fer, garde-corps bas.
		var yaw := Node3D.new()
		yaw.position = Vector3(base_x, 0.9, 0)
		yaw.rotation.y = 0.0 if side == 0 else PI
		root.add_child(yaw)
		var pivot := Node3D.new()
		yaw.add_child(pivot)
		var lf := _f()
		var planks := 7
		for k in planks:
			var x0 := leaf_len * k / planks
			var col := DioramaModels.DOCK_WOOD if k % 2 == 0 else DioramaModels.DOCK_WOOD.darkened(0.12)
			_box(lf, Vector3(leaf_len / planks + 0.01, 0.26, width), col, Vector3(x0 + leaf_len / planks * 0.5, -0.13, 0), 0.03)
		for bx: float in [0.25, leaf_len - 0.2]:
			_box(lf, Vector3(0.14, 0.05, width + 0.04), IRON, Vector3(bx, 0.01, 0), 0.01)
		for sz: float in [-1.0, 1.0]:
			_box(lf, Vector3(leaf_len, 0.22, 0.14), DioramaModels.DOCK_WOOD_DARK, Vector3(leaf_len * 0.5, 0.11, (width * 0.5 - 0.07) * sz), 0.03)
		var leaf_mi := DioramaModels.add(pivot, lf.commit(), DioramaModels.vmat())
		leaf_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		pivots.append(pivot)
		# Chaînes du sommet du portique au bout de la volée (mises à jour à chaque image).
		for sz: float in [-1.0, 1.0]:
			var ch := MeshInstance3D.new()
			var cyl := CylinderMesh.new()
			cyl.top_radius = 0.05
			cyl.bottom_radius = 0.05
			cyl.height = 1.0
			cyl.radial_segments = 5
			ch.mesh = cyl
			ch.material_override = Palette.mat(IRON)
			ch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			root.add_child(ch)
			chains.append([ch, Vector3(base_x + 0.6 * out, 0.9 + 2.75, (width * 0.5 - 0.1) * sz), side, (width * 0.5 - 0.1) * sz])
	root.set_meta("pivots", pivots)
	root.set_meta("chains", chains)
	root.set_meta("lamp", red)
	root.set_meta("span", span)
	root.set_meta("leaf", leaf_len)
	set_drawbridge(root, 1.0, false, false)
	return root


## Levée du pont (1 = levé), lanternes rouges allumées ou non.
static func set_drawbridge(root: Node3D, lift: float, lamps_on: bool, _down: bool) -> void:
	var ang := deg_to_rad(76.0) * smoothstep(0.0, 1.0, lift)
	var span: float = root.get_meta("span")
	var leaf: float = root.get_meta("leaf")
	for p: Node3D in root.get_meta("pivots"):
		p.rotation.z = ang
	for c: Array in root.get_meta("chains"):
		var ch: MeshInstance3D = c[0]
		var top: Vector3 = c[1]
		var tip := Vector3(leaf * cos(ang), 0.9 + leaf * sin(ang) + 0.1, c[3])
		if c[2] == 1:
			tip.x = span - tip.x
		var d := tip - top
		var y := d.normalized()
		var x := y.cross(Vector3.BACK).normalized()
		if x.length() < 0.1:
			x = Vector3.RIGHT
		var z := x.cross(y)
		ch.transform = Transform3D(Basis(x, y * d.length(), z), (top + tip) * 0.5)
	var red: StandardMaterial3D = root.get_meta("lamp")
	red.emission_energy_multiplier = 3.0 if lamps_on else 0.0
	red.albedo_color = Color("ff5a3c") if lamps_on else Color("6e1c16")


## Lanterne de quai : poteau de fer, cage et verre qui luit doucement.
static func lamp(s := 1.0) -> Node3D:
	var root := Node3D.new()
	root.scale = Vector3.ONE * s
	var f := _f()
	DioramaModels.bevel_cyl(0.06, 0.05, 1.5, 6, 0.02, IRON, f)
	DioramaModels.bevel_cyl(0.13, 0.13, 0.06, 6, 0.02, IRON, f, Vector3(0, 1.5, 0))
	DioramaModels.bevel_cyl(0.05, 0.14, 0.12, 6, 0.02, IRON, f, Vector3(0, 1.84, 0))
	DioramaModels.add(root, f.commit(), DioramaModels.vmat())
	var glass := MeshInstance3D.new()
	glass.mesh = DioramaModels.bevel_cyl(0.12, 0.12, 0.28, 6, 0.02)
	var m := StandardMaterial3D.new()
	m.albedo_color = LANTERN
	m.emission_enabled = true
	m.emission = LANTERN
	m.emission_energy_multiplier = 1.4
	glass.material_override = m
	glass.position = Vector3(0, 1.56, 0)
	glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(glass)
	return root


## Faisceau de pieux (duc-d'albe) : des troncs serrés, liés d'une corde.
static func pilings(r: float, seed_value: int) -> Node3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var root := Node3D.new()
	var f := _f()
	var count := 7
	for k in count:
		var a := TAU * k / (count - 1)
		var p := Vector3.ZERO if k == count - 1 else Vector3(cos(a), 0, sin(a)) * r * 0.55
		var h := rng.randf_range(1.3, 1.8) + (0.4 if k == count - 1 else 0.0)
		DioramaModels.bevel_cyl(0.22, 0.2, h + 0.6, 7, 0.04, DioramaModels.DOCK_WOOD_DARK, f, p + Vector3(0, -0.6, 0), rng.randf())
		DioramaModels.bevel_cyl(0.2, 0.12, 0.12, 7, 0.03, DioramaModels.DOCK_WOOD, f, p + Vector3(0, h, 0))
	DioramaModels.add(root, f.commit(), DioramaModels.vmat())
	var rope := TorusMesh.new()
	rope.inner_radius = r * 0.62
	rope.outer_radius = r * 0.62 + 0.1
	rope.rings = 16
	rope.ring_segments = 6
	DioramaModels.add(root, rope, DioramaModels.mat(DioramaModels.ROPE), Vector3(0, 0.95, 0))
	return root


## La Douane : grande maison de pierre à toit d'ardoise, horloge, et son phare
## rayé rouge et blanc. Le repère du port, au milieu du Grand Bassin.
static func customs(size: Vector2) -> Node3D:
	var root := Node3D.new()
	root.add_child(quay(size))
	var f := _f()
	var w := size.x - 3.4
	var d := size.y - 1.8
	var x0 := -size.x * 0.5 + 1.0 + w * 0.5
	var h := 2.2
	_box(f, Vector3(w, h, d), Color("e4d6b8"), Vector3(x0, 0.9 + h * 0.5, 0), 0.06)
	_box(f, Vector3(w + 0.1, 0.3, d + 0.1), QUAY_SIDE, Vector3(x0, 0.9 + 0.15, 0), 0.04)
	_box(f, Vector3(w + 0.14, 0.14, d + 0.14), TIMBER, Vector3(x0, 0.9 + h - 0.07, 0), 0.03)
	# Toit en croupe d'ardoise.
	var o := 0.25
	var top := 0.9 + h
	var rh := 1.3
	var a0 := Vector3(x0 - w * 0.5 - o, top, -d * 0.5 - o)
	var a1 := Vector3(x0 + w * 0.5 + o, top, -d * 0.5 - o)
	var a2 := Vector3(x0 + w * 0.5 + o, top, d * 0.5 + o)
	var a3 := Vector3(x0 - w * 0.5 - o, top, d * 0.5 + o)
	var r0 := Vector3(x0 - w * 0.25, top + rh, 0)
	var r1 := Vector3(x0 + w * 0.25, top + rh, 0)
	var slate := Color("4e5563")
	f.poly([a3, a2, r1, r0], slate, Vector3(0, 1, 1))
	f.poly([a0, a1, r1, r0], slate, Vector3(0, 1, -1))
	f.poly([a0, a3, r0], slate.lightened(0.08), Vector3(-1, 1, 0))
	f.poly([a1, a2, r1], slate.lightened(0.08), Vector3(1, 1, 0))
	# Fenêtres hautes et porte à double battant face au sud.
	for k in 4:
		var x := x0 - w * 0.5 + (k + 0.5) * w / 4.0
		for sgn: float in [-1.0, 1.0]:
			_box(f, Vector3(0.42, 0.7, 0.06), WINDOW_LIT if (k + int(sgn)) % 3 == 0 else WINDOW, Vector3(x, 0.9 + 1.2, (d * 0.5 + 0.03) * sgn), 0.02)
	_box(f, Vector3(0.9, 1.1, 0.1), TIMBER, Vector3(x0, 0.9 + 0.58, d * 0.5 + 0.05), 0.03)
	# Horloge au fronton.
	DioramaModels.add(root, DioramaModels.bevel_cyl(0.42, 0.42, 0.08, 14, 0.02, Color("f4ead2")), DioramaModels.vmat(), Vector3(x0, top + 0.55, d * 0.5 + 0.12), Vector3(PI * 0.5, 0, 0))
	DioramaModels.add(root, DioramaModels.bevel_box(Vector3(0.05, 0.3, 0.03), 0.01, IRON), DioramaModels.vmat(), Vector3(x0, top + 0.65, d * 0.5 + 0.18))
	DioramaModels.add(root, DioramaModels.bevel_box(Vector3(0.22, 0.05, 0.03), 0.01, IRON), DioramaModels.vmat(), Vector3(x0 + 0.08, top + 0.55, d * 0.5 + 0.18))
	# Le phare, à l'est de la Douane.
	var lx := size.x * 0.5 - 1.25
	var y := 0.9
	for k in 5:
		var hh := 0.8
		var rb := lerpf(0.95, 0.72, float(k) / 5.0)
		var rt := lerpf(0.95, 0.72, float(k + 1) / 5.0)
		DioramaModels.bevel_cyl(rb, rt, hh, 12, 0.03, Color("c8443a") if k % 2 == 0 else Color("f1eadb"), f, Vector3(lx, y, 0))
		y += hh
	DioramaModels.bevel_cyl(0.95, 0.95, 0.14, 12, 0.03, IRON, f, Vector3(lx, y, 0))
	DioramaModels.bevel_cyl(0.5, 0.5, 0.06, 12, 0.02, IRON, f, Vector3(lx, y + 0.72, 0))
	DioramaModels.bevel_cyl(0.55, 0.08, 0.45, 12, 0.03, Color("c8443a"), f, Vector3(lx, y + 0.78, 0))
	DioramaModels.add(root, f.commit(), DioramaModels.vmat())
	var glass := MeshInstance3D.new()
	glass.mesh = DioramaModels.bevel_cyl(0.46, 0.46, 0.58, 12, 0.02)
	var m := StandardMaterial3D.new()
	m.albedo_color = LANTERN
	m.emission_enabled = true
	m.emission = LANTERN
	m.emission_energy_multiplier = 2.2
	glass.material_override = m
	glass.position = Vector3(lx, y + 0.14, 0)
	glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(glass)
	return root


## Grue de quai en bois, flèche tournée vers l'eau (+X), avec un filet de marchandises.
static func crane() -> Node3D:
	var root := Node3D.new()
	var f := _f()
	var wood := DioramaModels.DOCK_WOOD
	_box(f, Vector3(1.1, 0.25, 1.1), DioramaModels.DOCK_WOOD_DARK, Vector3(0, 0.12, 0), 0.04)
	_box(f, Vector3(0.3, 3.0, 0.3), wood, Vector3(0, 1.6, 0), 0.04)
	var boom := DioramaModels.bevel_box(Vector3(3.2, 0.22, 0.22), 0.03, wood)
	DioramaModels.add(root, f.commit(), DioramaModels.vmat())
	DioramaModels.add(root, boom, DioramaModels.vmat(), Vector3(1.2, 2.95, 0), Vector3(0, 0, 0.35))
	var line := MeshInstance3D.new()
	line.mesh = DioramaModels.bevel_cyl(0.025, 0.025, 1.6, 5, 0.0)
	line.material_override = DioramaModels.mat(DioramaModels.ROPE)
	line.position = Vector3(2.65, 2.0, 0)
	root.add_child(line)
	DioramaModels.add(root, DioramaModels.bevel_box(Vector3(0.3, 0.12, 0.08), 0.02, IRON), DioramaModels.vmat(), Vector3(2.65, 1.18, 0))
	return root
