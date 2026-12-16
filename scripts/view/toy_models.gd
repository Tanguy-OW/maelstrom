class_name ToyModels
extends RefCounted
## Modèles du « port-jouet », construits dans le jeu à partir de formes simples :
## navire-jouet, capitaines figurines. Voir docs/direction-artistique/planche.html.
## Repère du navire : proue vers +X, bâbord vers -Z, ligne de flottaison à y = 0.

const WOOD := Color("7a4b2a")
const WOOD_LIGHT := Color("a66e44")
const WOOD_DARK := Color("4e2f1a")
const HULL_LOW := Color("5a361e")
const IRON := Color("2c2e33")
const BRASS := Color("d4a643")
const SKIN := Color("e8c79c")
const CREAM := Color("f3ead6")
const INK := Color("1e1a17")
const OUTLINE_GROW := 0.025

static var _sail_tex: Dictionary = {}


# --- Matériaux ---------------------------------------------------------------

## Peinture mate en aplats, avec le fin contour sombre commun à tout le jeu.
static func paint(c: Color, outlined: bool = true) -> Material:
	return ToyShader.paint(c, null, false, 0.0, outlined)


static func vertex_paint() -> Material:
	return ToyShader.paint(Color.WHITE, null, true)


# --- Petits outils de forme --------------------------------------------------

static func part(parent: Node3D, mesh: Mesh, pos: Vector3, mat: Material, sc: Vector3 = Vector3.ONE, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.scale = sc
	mi.rotation = rot
	parent.add_child(mi)
	return mi


static func sph(r: float, seg: int = 16) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = r
	m.height = r * 2.0
	m.radial_segments = seg
	m.rings = maxi(4, seg / 2)
	return m


static func cyl(top: float, bottom: float, h: float, seg: int = 16) -> CylinderMesh:
	var m := CylinderMesh.new()
	m.top_radius = top
	m.bottom_radius = bottom
	m.height = h
	m.radial_segments = seg
	m.rings = 1
	return m


static func box(size: Vector3) -> BoxMesh:
	var m := BoxMesh.new()
	m.size = size
	return m


static func torus(inner: float, outer: float) -> TorusMesh:
	var m := TorusMesh.new()
	m.inner_radius = inner
	m.outer_radius = outer
	m.rings = 24
	m.ring_segments = 10
	return m


## Maillage à partir de sommets partagés ; chaque triangle est orienté vers l'extérieur
## d'après une direction de référence, pour des normales et des contours justes.
class Builder:
	var verts: Array[Vector3] = []
	var cols: Array[Color] = []
	var idx: Array[int] = []

	func v(p: Vector3, c: Color) -> int:
		verts.append(p)
		cols.append(c)
		return verts.size() - 1

	func tri(a: int, b: int, c: int, out_dir: Vector3) -> void:
		var pa := verts[a]
		var n := (verts[c] - pa).cross(verts[b] - pa)
		if n.dot(out_dir) < 0.0:
			idx.append_array([a, c, b])
		else:
			idx.append_array([a, b, c])

	func quad(a: int, b: int, c: int, d: int, out_dir: Vector3) -> void:
		tri(a, b, c, out_dir)
		tri(a, c, d, out_dir)

	func commit() -> ArrayMesh:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in verts.size():
			st.set_color(cols[i])
			st.add_vertex(verts[i])
		for i in idx:
			st.add_index(i)
		st.generate_normals()
		return st.commit()


# --- Navire-jouet -------------------------------------------------------------

const BOW := 1.95
const STERN := 1.7
const BEAM := 0.98
const KEEL := 0.32


static func _half_width(x: float) -> float:
	if x >= 0.0:
		var u := clampf(x / BOW, 0.0, 1.0)
		return BEAM * pow(maxf(0.0, 1.0 - pow(u, 2.2)), 0.5)
	var w := clampf(-x / STERN, 0.0, 1.0)
	return BEAM * pow(maxf(0.0, 1.0 - pow(w, 3.5)), 0.28)


static func _gunwale(x: float) -> float:
	var u := clampf(x / BOW, 0.0, 1.0)
	var w := clampf(-x / STERN, 0.0, 1.0)
	return 0.5 + 0.32 * u * u + 0.22 * w * w


## Coque de jouet de bain : courte, large, bord épais, liseré à la couleur du joueur.
static func hull(col: Color) -> ArrayMesh:
	var b := Builder.new()
	var n_len := 28
	var n_sec := 16
	var outer: Array = []
	var inner_top: Array = []
	var inner_deck: Array = []
	var deck_mid: Array[int] = []
	for i in n_len + 1:
		var t := float(i) / n_len
		var x := lerpf(-STERN, BOW, t)
		var hw := _half_width(x)
		var gh := _gunwale(x)
		var ring: Array[int] = []
		for k in n_sec + 1:
			var a := PI * float(k) / n_sec
			var ca := cos(a)
			var z := hw * signf(ca) * pow(absf(ca), 0.45)
			var y := gh - (gh + KEEL) * pow(sin(a), 0.8)
			var c := WOOD
			if y > gh - 0.08:
				c = WOOD_LIGHT
			elif y > gh - 0.42:
				c = col
			elif y < 0.05:
				c = HULL_LOW
			ring.append(b.v(Vector3(x, y, z), c))
		outer.append(ring)
		var hi := maxf(hw - 0.17, 0.0)
		var deck := gh - 0.2
		inner_top.append([b.v(Vector3(x, gh, -hi), WOOD_LIGHT), b.v(Vector3(x, gh, hi), WOOD_LIGHT)])
		inner_deck.append([b.v(Vector3(x, deck, -hi), WOOD_DARK), b.v(Vector3(x, deck, hi), WOOD_DARK)])
		deck_mid.append(b.v(Vector3(x, deck, 0.0), WOOD))
	for i in n_len:
		var x := lerpf(-STERN, BOW, (i + 0.5) / n_len)
		var r0: Array = outer[i]
		var r1: Array = outer[i + 1]
		for k in n_sec:
			var mid := (b.verts[r0[k]] + b.verts[r1[k + 1]]) * 0.5
			b.quad(r0[k], r0[k + 1], r1[k + 1], r1[k], mid - Vector3(mid.x, 0.15, 0.0))
		# Plat-bord (de la coque extérieure au bord intérieur), murs intérieurs, pont.
		for s in 2:
			var o0: int = r0[0] if s == 1 else r0[n_sec]
			var o1: int = r1[0] if s == 1 else r1[n_sec]
			var t0: int = inner_top[i][s]
			var t1: int = inner_top[i + 1][s]
			var d0: int = inner_deck[i][s]
			var d1: int = inner_deck[i + 1][s]
			b.quad(o0, o1, t1, t0, Vector3.UP)
			var side := -1.0 if s == 0 else 1.0
			b.quad(t0, t1, d1, d0, Vector3(0, 0, -side))
			b.quad(d0, d1, deck_mid[i + 1], deck_mid[i], Vector3.UP)
	return b.commit()


## Texture de voile : bandes verticales couleur du joueur et crème, pièce ronde
## crème au centre avec l'emblème du joueur, bord cousu.
static func sail_texture(slot: int) -> ImageTexture:
	if _sail_tex.has(slot):
		return _sail_tex[slot]
	var col := Palette.color(slot)
	var sail_cream := Color("f5efe6")
	var s := 128
	var img := Image.create(s, s, false, Image.FORMAT_RGBA8)
	var c := Vector2(s, s) * 0.5
	for y in s:
		for x in s:
			var p := Vector2(x, y) + Vector2(0.5, 0.5)
			var stripe := int(floor(float(x) / s * 5.0))
			var k := col if stripe % 2 == 0 else sail_cream
			var edge := mini(mini(x, y), mini(s - 1 - x, s - 1 - y))
			if edge < 4:
				k = col.darkened(0.3)
			var d := p - c
			if d.length() < 36.0:
				k = sail_cream
				if d.length() > 33.0:
					k = col.darkened(0.3)
			var r := 24.0
			var inside := false
			match slot:
				0:
					inside = d.length() < r
				1:
					var q := d / r
					inside = q.y < 0.75 and q.y > -0.9 and absf(q.x) < (q.y + 0.9) * 0.62
				2:
					inside = absf(d.x) < r * 0.8 and absf(d.y) < r * 0.8
				_:
					inside = d.length() < r and d.length() > r * 0.55
			if inside:
				k = col
			img.set_pixel(x, y, k)
	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	_sail_tex[slot] = tex
	return tex


## Voile gonflée vers l'avant (+X), tendue en travers du navire.
static func sail_mesh(w: float, h: float, belly: float, tears: int = 0, seed_value: int = 1) -> ArrayMesh:
	# Déchirures : on retire des carreaux de toile, de plus en plus nombreux,
	# et le bas de la voile s'effiloche.
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var gone := {}
	for t in tears:
		var ci := rng.randi_range(1, 6)
		var cj := rng.randi_range(1, 4)
		gone[Vector2i(ci, cj)] = true
		var d: Vector2i = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)][rng.randi() % 4]
		gone[Vector2i(ci, cj) + d] = true
	if tears >= 3:
		for i in 8:
			if rng.randf() < 0.45:
				gone[Vector2i(i, 5)] = true
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nu := 8
	var nv := 6
	var pts: Array = []
	for j in nv + 1:
		var row: Array = []
		for i in nu + 1:
			var u := float(i) / nu
			var v := float(j) / nv
			var bx := sin(PI * u) * (0.35 + 0.65 * sin(PI * clampf(v * 0.9 + 0.1, 0.0, 1.0))) * belly
			row.append([Vector3(bx, h * (1.0 - v), (u - 0.5) * w * (1.0 - 0.12 * v)), Vector2(u, v)])
		pts.append(row)
	for j in nv:
		for i in nu:
			if gone.has(Vector2i(i, j)):
				continue
			var q := [pts[j][i], pts[j][i + 1], pts[j + 1][i + 1], pts[j][i], pts[j + 1][i + 1], pts[j + 1][i]]
			for e in q:
				st.set_uv(e[1])
				st.add_vertex(e[0])
	st.generate_normals()
	return st.commit()


## Le navire complet d'un joueur : galion miniature trapu, un grand mât, voile bombée.
static func ship(slot: int) -> Node3D:
	var col := Palette.color(slot)
	var root := Node3D.new()
	var h := MeshInstance3D.new()
	h.name = "Hull"
	h.mesh = hull(col)
	# Matériau propre à ce navire : ShipView le noircit quand il prend des coups.
	h.material_override = vertex_paint().duplicate()
	root.add_child(h)
	var D := DioramaModels
	# Château arrière surélevé : le pont du capitaine, toit à la couleur du joueur.
	D.add(root, D.bevel_box(Vector3(0.95, 0.44, 1.5), 0.07), paint(WOOD, false), Vector3(-1.0, 0.62, 0))
	D.add(root, D.bevel_box(Vector3(1.02, 0.08, 1.6), 0.03), paint(col, false), Vector3(-1.0, 0.84, 0))
	for side in [-1.0, 1.0]:
		D.add(root, D.bevel_box(Vector3(0.06, 0.18, 0.28), 0.02), paint(Color("f2c14e"), false), Vector3(-0.51, 0.62, side * 0.4))
	# Lanterne dorée à la poupe.
	D.add(root, D.bevel_cyl(0.09, 0.11, 0.24, 6, 0.03), paint(DioramaModels.GOLD, false), Vector3(-1.55, 0.88, 0))
	D.add(root, D.bevel_cyl(0.13, 0.03, 0.12, 6, 0.02), paint(DioramaModels.GOLD, false), Vector3(-1.55, 1.12, 0))
	# Canons surdimensionnés : trois par flanc, qui dépassent pour qu'on lise le tir.
	for side in [-1.0, 1.0]:
		for i in 3:
			var x := -0.45 + i * 0.55
			var hw := _half_width(x)
			var c := Node3D.new()
			c.position = Vector3(x, 0.5, side * (hw - 0.12))
			c.rotation = Vector3(PI * 0.5 * side, 0, 0)
			root.add_child(c)
			D.add(c, D.bevel_cyl(0.2, 0.15, 0.62, 10, 0.035), paint(IRON, false))
			D.add(c, D.bevel_cyl(0.18, 0.18, 0.08, 10, 0.02), paint(IRON, false), Vector3(0, 0.55, 0))
			D.add(c, D.bevel_cyl(0.22, 0.22, 0.07, 10, 0.02), paint(DioramaModels.GOLD, false), Vector3(0, 0.08, 0))
	# Grand mât épais, hune, vergues, grande voile gonflée vers l'avant.
	var mx := 0.1
	var mh := 3.0
	D.add(root, D.bevel_cyl(0.12, 0.09, mh, 8, 0.03), paint(WOOD_DARK, false), Vector3(mx, 0.35, 0))
	D.add(root, D.bevel_cyl(0.3, 0.36, 0.22, 8, 0.04), paint(WOOD, false), Vector3(mx, 0.35 + mh * 0.82, 0))
	var yard_top := 0.35 + mh * 0.78
	var sw := 2.3
	var sh := 1.75
	D.add(root, D.bevel_box(Vector3(0.11, 0.11, sw + 0.3), 0.03), paint(WOOD_DARK, false), Vector3(mx + 0.1, yard_top, 0))
	D.add(root, D.bevel_box(Vector3(0.09, 0.09, sw * 0.92), 0.025), paint(WOOD_DARK, false), Vector3(mx + 0.1, yard_top - sh, 0))
	var sail := MeshInstance3D.new()
	sail.name = "Sail"
	sail.mesh = sail_mesh(sw, sh, 0.55)
	sail.material_override = ToyShader.paint(Color.WHITE, sail_texture(slot), false, 0.0, false, true)
	sail.position = Vector3(mx + 0.12, yard_top - sh, 0)
	root.add_child(sail)
	# Voiles de rechange, de plus en plus déchirées : ShipView les échange selon la coque.
	sail.set_meta("tears", [sail.mesh, sail_mesh(sw, sh, 0.55, 1, 11 + slot), sail_mesh(sw, sh, 0.55, 3, 11 + slot), sail_mesh(sw, sh, 0.55, 5, 11 + slot)])
	_damage_stages(root)
	# Beaupré épais et petite voile d'étai triangulaire.
	var bow_tip := Vector3(BOW + 0.75, 1.3, 0)
	var sprit := Node3D.new()
	sprit.position = Vector3(BOW - 0.2, 0.85, 0)
	sprit.rotation.z = -PI * 0.5 + 0.55
	root.add_child(sprit)
	D.add(sprit, D.bevel_cyl(0.08, 0.05, 1.15, 7, 0.02), paint(WOOD_DARK, false))
	var jib := SurfaceTool.new()
	jib.begin(Mesh.PRIMITIVE_TRIANGLES)
	var j0 := bow_tip
	var j1 := Vector3(mx + 0.15, yard_top + 0.05, 0)
	var j2 := Vector3(mx + 0.6, 1.0, 0)
	var bulge := Vector3(0, 0, 0.12)
	for tri in [[j0, j1, (j0 + j1 + j2) / 3.0 + bulge], [j1, j2, (j0 + j1 + j2) / 3.0 + bulge], [j2, j0, (j0 + j1 + j2) / 3.0 + bulge]]:
		for v in tri:
			jib.add_vertex(v)
	jib.generate_normals()
	D.add(root, jib.commit(), ToyShader.paint(col, null, false, 0.0, false, true))
	# Figure de proue dorée.
	D.add(root, D.bevel_box(Vector3(0.22, 0.3, 0.2), 0.05), paint(DioramaModels.GOLD, false), Vector3(BOW - 0.05, 0.86, 0))
	# Fanion : longue flamme à la couleur du joueur en tête de mât.
	# Le pivot est en tête de mât : ShipView le fait flotter selon la vitesse.
	var pennant := Node3D.new()
	pennant.name = "Pennant"
	pennant.position = Vector3(mx, 0.35 + mh + 0.05, 0)
	root.add_child(pennant)
	var pm := PrismMesh.new()
	pm.size = Vector3(0.45, 1.6, 0.03)
	part(pennant, pm, Vector3(-0.8, 0, 0), paint(col, false), Vector3.ONE, Vector3(0, 0, PI * 0.5))
	return root


## Quatre paliers de dégâts, cachés au départ (« Dmg1 » à « Dmg4 ») : brèches noires
## aux flancs avec planches arrachées, brûlures et planches cassées sur le pont.
static func _damage_stages(root: Node3D) -> void:
	var D := DioramaModels
	var spots := [[0.75, 1.0], [-0.55, -1.0], [0.15, 1.0], [-0.15, -1.0]]
	var burnt := Color("2a1c14")
	for st in 4:
		var n := Node3D.new()
		n.name = "Dmg%d" % (st + 1)
		n.visible = false
		root.add_child(n)
		var x: float = spots[st][0]
		var side: float = spots[st][1]
		var hw := _half_width(x)
		var gh := _gunwale(x)
		# Brèche au flanc, juste sous le plat-bord.
		# Brèche : un morceau de plat-bord arraché, noir, visible d'en haut.
		D.add(n, D.bevel_box(Vector3(0.6, 0.34, 0.16), 0.04), paint(INK, false),
			Vector3(x, gh - 0.14, side * (hw - 0.04)))
		# Échardes claires qui sortent de la brèche.
		for k in 3:
			var sp := D.add(n, D.bevel_box(Vector3(0.42, 0.07, 0.09), 0.02), paint(WOOD_LIGHT, false),
				Vector3(x - 0.22 + k * 0.22, gh + 0.02 + (k % 2) * 0.06, side * (hw + 0.04)))
			sp.rotation = Vector3(side * (0.6 + k * 0.25), 0.3 * (k - 1), 0.5 - k * 0.4)
		# Brûlure et planche cassée sur le pont : ce qu'on voit d'en haut.
		var deck_x := x * 0.7
		var burn := D.add(n, D.bevel_cyl(0.32, 0.3, 0.03, 7, 0.01), paint(burnt, false),
			Vector3(deck_x, _gunwale(deck_x) - 0.19, side * 0.25))
		burn.scale = Vector3(1.0, 1.0, 0.75)
		var plank := D.add(n, D.bevel_box(Vector3(0.55, 0.05, 0.13), 0.015), paint(WOOD_LIGHT, false),
			Vector3(deck_x + 0.1, _gunwale(deck_x) - 0.1, side * 0.3))
		plank.rotation = Vector3(0.25 * side, 0.7, 0.3)


# --- Capitaines figurines ----------------------------------------------------

## Une figurine en bois tournée : corps à la couleur du joueur, grosse tête, trait de caractère.
## Hauteur ~0.8, regard vers +X.
static func captain(slot: int) -> Node3D:
	var col := Palette.color(slot)
	var n := Node3D.new()
	part(n, cyl(0.15, 0.2, 0.42, 16), Vector3(0, 0.21, 0), paint(col))
	part(n, sph(0.2), Vector3(0, 0.04, 0), paint(col), Vector3(1, 0.35, 1))
	var head := Node3D.new()
	head.position = Vector3(0, 0.6, 0)
	n.add_child(head)
	part(head, sph(0.18), Vector3.ZERO, paint(SKIN))
	part(head, sph(0.035, 8), Vector3(0.17, -0.01, 0), paint(SKIN.darkened(0.08)))
	for z in [-0.065, 0.065]:
		part(head, sph(0.022, 8), Vector3(0.155, 0.04, z), paint(INK, false))
	match slot:
		0:
			# Rouge : moustache démesurée, tricorne à tête de mort.
			for z in [-1.0, 1.0]:
				part(head, sph(0.06, 10), Vector3(0.16, -0.06, z * 0.09), paint(INK), Vector3(0.6, 0.5, 1.6), Vector3(z * 0.35, 0, 0))
			part(head, cyl(0.3, 0.3, 0.07, 3), Vector3(0, 0.15, 0), paint(INK), Vector3.ONE, Vector3(0, PI / 6.0, 0))
			part(head, cyl(0.12, 0.15, 0.14, 12), Vector3(0, 0.24, 0), paint(INK))
			part(head, sph(0.035, 8), Vector3(0.14, 0.24, 0), paint(CREAM, false))
		1:
			# Bleu : bandeau sur l'œil, grand bicorne à plume.
			part(head, torus(0.17, 0.19), Vector3(0, 0.05, 0), paint(INK, false), Vector3.ONE, Vector3(0, 0, -0.35))
			part(head, cyl(0.045, 0.045, 0.02, 10), Vector3(0.165, 0.045, 0.065), paint(INK, false), Vector3.ONE, Vector3(0, 0, PI * 0.5))
			part(head, sph(0.2), Vector3(0, 0.2, 0), paint(Color("23324f")), Vector3(0.55, 0.6, 1.55))
			part(head, sph(0.08, 10), Vector3(-0.04, 0.34, 0.1), paint(CREAM), Vector3(0.5, 1.8, 0.6), Vector3(0.4, 0, 0.3))
		2:
			# Jaune : sourire édenté, bandana à pois, boucle d'oreille.
			part(head, box(Vector3(0.03, 0.05, 0.14)), Vector3(0.165, -0.075, 0), paint(INK, false))
			part(head, box(Vector3(0.032, 0.035, 0.04)), Vector3(0.168, -0.06, -0.03), paint(CREAM, false))
			part(head, sph(0.185), Vector3(0, 0.05, 0), paint(col), Vector3(1.02, 0.7, 1.02))
			for d in [Vector3(0.1, 0.15, 0.06), Vector3(0.02, 0.17, -0.09), Vector3(-0.08, 0.15, 0.08), Vector3(0.13, 0.08, -0.1)]:
				part(head, sph(0.025, 8), d, paint(CREAM, false))
			part(head, sph(0.05, 8), Vector3(-0.19, 0.06, 0), paint(col), Vector3(1.4, 0.6, 1.2))
			part(head, torus(0.025, 0.04), Vector3(0, -0.05, 0.19), paint(BRASS, false))
		_:
			# Vert : monocle et perroquet sur la casquette.
			part(head, torus(0.035, 0.05), Vector3(0.16, 0.04, 0.065), paint(BRASS, false), Vector3.ONE, Vector3(0, 0, PI * 0.5))
			part(head, cyl(0.16, 0.19, 0.12, 16), Vector3(0, 0.15, 0), paint(col))
			part(head, cyl(0.12, 0.12, 0.02, 16), Vector3(0.12, 0.1, 0), paint(col.darkened(0.2)), Vector3(1.2, 1, 1))
			var parrot := Node3D.new()
			parrot.position = Vector3(-0.02, 0.25, 0)
			head.add_child(parrot)
			part(parrot, sph(0.06, 10), Vector3(0, 0.04, 0), paint(Color("d9483b")), Vector3(1, 1.3, 0.9))
			part(parrot, sph(0.045, 10), Vector3(0.03, 0.12, 0), paint(Color("d9483b")))
			part(parrot, cyl(0.0, 0.02, 0.05, 6), Vector3(0.08, 0.12, 0), paint(Color("e8b82e")), Vector3.ONE, Vector3(0, 0, -PI * 0.5))
			part(parrot, sph(0.035, 8), Vector3(-0.07, 0.0, 0), paint(Color("3b7dd8")), Vector3(1.6, 0.6, 0.8))
	return n
