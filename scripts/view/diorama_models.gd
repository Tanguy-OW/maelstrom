class_name DioramaModels
extends RefCounted
## Décor « diorama arcade » fait maison : formes trapues, arêtes chanfreinées qui
## accrochent la lumière, facettes nettes. Fiche : docs/direction-artistique/fiche-objets.md.
## Unité : 1 = 1 mètre ; pivot en bas au centre (y = 0 au niveau de l'eau ou du sol).

const STONE := Color("b5a990")
const STONE_ACCENT := Color("978c76")
const STONE_DARK := Color("8c8270")
const ROCK_DRY := Color("8f877b")
const ROCK_WET := Color("5c5852")
const DOCK_WOOD := Color("8c5835")
const DOCK_WOOD_DARK := Color("6e4428")
const ROPE := Color("d4b483")
const CRATE_WOOD := Color("c98a4b")
const CRATE_WOOD_DARK := Color("a06a35")
const GOLD := Color("f2b705")
const IRON := Color("2c2e33")
const ROTTEN := Color("594332")
const ROTTEN_LIGHT := Color("6e5540")
const TENTACLE := Color("7a286b")
const SUCKER := Color("d98cb3")


# --- Matériaux ---------------------------------------------------------------

static func mat(c: Color) -> Material:
	return ToyShader.paint(c, null, false, 0.0, false)


static func vmat() -> Material:
	return ToyShader.paint(Color.WHITE, null, true, 0.0, false)


# --- Construction à facettes -------------------------------------------------

## Maillage à facettes : chaque face a ses propres sommets, donc une normale franche.
class Facets:
	var st := SurfaceTool.new()
	var center := Vector3.ZERO

	func _init() -> void:
		st.begin(Mesh.PRIMITIVE_TRIANGLES)

	## Polygone convexe, orienté vers l'extérieur par rapport à `center` (ou `out`).
	func poly(pts: Array, col: Color, out := Vector3.ZERO) -> void:
		var c := Vector3.ZERO
		for p in pts:
			c += p
		c /= pts.size()
		var o := out if out != Vector3.ZERO else c - center
		var n: Vector3 = (pts[1] - pts[0]).cross(pts[2] - pts[0])
		var flip: bool = n.dot(o) > 0.0
		for i in range(1, pts.size() - 1):
			var tri := [pts[0], pts[i], pts[i + 1]]
			if flip:
				tri = [pts[0], pts[i + 1], pts[i]]
			for p in tri:
				st.set_color(col)
				st.add_vertex(p)

	func commit() -> ArrayMesh:
		st.generate_normals()
		return st.commit()


static func _node(mesh: Mesh, m: Material, pos := Vector3.ZERO, rot := Vector3.ZERO, sc := Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	mi.position = pos
	mi.rotation = rot
	mi.scale = sc
	return mi


static func add(parent: Node3D, mesh: Mesh, m: Material, pos := Vector3.ZERO, rot := Vector3.ZERO, sc := Vector3.ONE) -> MeshInstance3D:
	var mi := _node(mesh, m, pos, rot, sc)
	parent.add_child(mi)
	return mi


## Boîte chanfreinée (centrée). r = largeur du chanfrein.
static func bevel_box(size: Vector3, r: float = 0.05, col := Color.WHITE, f: Facets = null, at := Vector3.ZERO) -> ArrayMesh:
	var own := f == null
	if own:
		f = Facets.new()
	var h := size * 0.5
	r = minf(r, minf(h.x, minf(h.y, h.z)) * 0.9)
	var i := h - Vector3(r, r, r)
	var saved := f.center
	f.center = at
	# Six faces principales.
	for ax in 3:
		for s in [-1.0, 1.0]:
			var pts := []
			for a in [-1.0, 1.0]:
				for b in ([-1.0, 1.0] if a < 0 else [1.0, -1.0]):
					var p := Vector3.ZERO
					p[ax] = h[ax] * s
					p[(ax + 1) % 3] = i[(ax + 1) % 3] * a
					p[(ax + 2) % 3] = i[(ax + 2) % 3] * b
					pts.append(p + at)
			f.poly(pts, col)
	# Douze chanfreins d'arête.
	for ax in 3:
		var u := (ax + 1) % 3
		var w := (ax + 2) % 3
		for su in [-1.0, 1.0]:
			for sw in [-1.0, 1.0]:
				var pts := []
				for sa in [-1.0, 1.0]:
					var p1 := Vector3.ZERO
					p1[ax] = i[ax] * sa
					p1[u] = h[u] * su
					p1[w] = i[w] * sw
					var p2 := Vector3.ZERO
					p2[ax] = i[ax] * sa
					p2[u] = i[u] * su
					p2[w] = h[w] * sw
					pts.append(p1 + at)
					pts.append(p2 + at)
				f.poly([pts[0], pts[1], pts[3], pts[2]], col)
	# Huit coins.
	for sx in [-1.0, 1.0]:
		for sy in [-1.0, 1.0]:
			for sz in [-1.0, 1.0]:
				f.poly([
					Vector3(h.x * sx, i.y * sy, i.z * sz) + at,
					Vector3(i.x * sx, h.y * sy, i.z * sz) + at,
					Vector3(i.x * sx, i.y * sy, h.z * sz) + at,
				], col)
	f.center = saved
	return f.commit() if own else null


## Fût à pans, évasé, avec un chanfrein en haut et en bas. Pivot en bas.
static func bevel_cyl(r_bottom: float, r_top: float, height: float, sides: int = 10, c: float = 0.05, col := Color.WHITE, f: Facets = null, at := Vector3.ZERO, twist := 0.0) -> ArrayMesh:
	var own := f == null
	if own:
		f = Facets.new()
	var saved := f.center
	f.center = at + Vector3(0, height * 0.5, 0)
	var rings := [
		[r_bottom - c, 0.0],
		[r_bottom, c],
		[r_top, height - c],
		[r_top - c, height],
	]
	var pts: Array = []
	for rg in rings:
		var row := []
		for k in sides:
			var a := TAU * (k + 0.5) / sides + twist
			row.append(Vector3(cos(a) * rg[0], rg[1], sin(a) * rg[0]) + at)
		pts.append(row)
	for j in 3:
		for k in sides:
			var k2 := (k + 1) % sides
			f.poly([pts[j][k], pts[j][k2], pts[j + 1][k2], pts[j + 1][k]], col)
	f.poly(pts[3], col, Vector3.UP)
	f.poly(pts[0], col, Vector3.DOWN)
	f.center = saved
	return f.commit() if own else null


## Bloc de rocher : icosaèdre déformé, à facettes. Pivot au centre de la base.
static func rock_chunk(rng: RandomNumberGenerator, size: Vector3, col_top: Color, col_base: Color, f: Facets, at: Vector3, tilt: Vector3, cap := Color(0, 0, 0, 0)) -> void:
	var t := (1.0 + sqrt(5.0)) * 0.5
	var v := [
		Vector3(-1, t, 0), Vector3(1, t, 0), Vector3(-1, -t, 0), Vector3(1, -t, 0),
		Vector3(0, -1, t), Vector3(0, 1, t), Vector3(0, -1, -t), Vector3(0, 1, -t),
		Vector3(t, 0, -1), Vector3(t, 0, 1), Vector3(-t, 0, -1), Vector3(-t, 0, 1),
	]
	var faces := [
		[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11],
		[1, 5, 9], [5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8],
		[3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9],
		[4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1],
	]
	var basis := Basis.from_euler(tilt)
	var pts: Array = []
	for p in v:
		var q: Vector3 = p.normalized() * rng.randf_range(0.82, 1.08)
		# Sommet aplati : les rochers ont des plateaux qui prennent la lumière.
		if q.y > 0.55:
			q.y = lerpf(q.y, 0.62, 0.7)
		q = Vector3(q.x * size.x * 0.5, (q.y + 0.35) * size.y * 0.6, q.z * size.z * 0.5)
		pts.append(basis * q + at)
	var saved := f.center
	f.center = at + basis * Vector3(0, size.y * 0.3, 0)
	for fc in faces:
		var tri := [pts[fc[0]], pts[fc[1]], pts[fc[2]]]
		var cy: float = (tri[0].y + tri[1].y + tri[2].y) / 3.0
		var col := col_base if cy < 0.25 else col_top
		if cap.a > 0.0:
			# Calotte d'herbe sur les faces tournées vers le ciel.
			var nn: Vector3 = (tri[1] - tri[0]).cross(tri[2] - tri[0]).normalized()
			var mid: Vector3 = (tri[0] + tri[1] + tri[2]) / 3.0
			if nn.dot(mid - f.center) < 0.0:
				nn = -nn
			if nn.y > 0.62:
				col = cap
		var shade := rng.randf_range(0.93, 1.05)
		f.poly(tri, Color(col.r * shade, col.g * shade, col.b * shade))
	f.center = saved


# --- Récif / rocher ----------------------------------------------------------

## Grappe de 3 à 4 blocs inclinés, base large et sombre sous la ligne d'eau.
## `radius` : rayon de l'obstacle au sol.
static func rock_cluster(radius: float, seed_value: int, sandy := false, cap := Color(0, 0, 0, 0), top_col := Color(0, 0, 0, 0)) -> Node3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var f := Facets.new()
	var top := ROCK_DRY
	if sandy:
		top = Color("a48c6c")
	if top_col.a > 0.0:
		top = top_col
	var n := 3 + rng.randi() % 2
	for k in n:
		var a := TAU * k / n + rng.randf_range(-0.4, 0.4)
		var d := 0.0 if k == 0 else radius * rng.randf_range(0.35, 0.55)
		var s := radius * (1.45 if k == 0 else rng.randf_range(0.85, 1.1))
		var hgt := radius * (2.7 if k == 0 else rng.randf_range(1.4, 2.0))
		var at := Vector3(cos(a) * d, -0.35, sin(a) * d)
		rock_chunk(rng, Vector3(s, hgt, s * rng.randf_range(0.8, 1.1)), top, ROCK_WET, f, at,
			Vector3(rng.randf_range(-0.25, 0.25), rng.randf() * TAU, rng.randf_range(-0.25, 0.25)), cap)
	# Petits éclats au pied.
	for k in 3:
		var a := rng.randf() * TAU
		var at := Vector3(cos(a), 0, sin(a)) * radius * rng.randf_range(0.85, 1.1) + Vector3(0, -0.15, 0)
		rock_chunk(rng, Vector3.ONE * radius * 0.35, top, ROCK_WET, f, at, Vector3(0, rng.randf() * TAU, 0))
	var root := Node3D.new()
	add(root, f.commit(), vmat())
	return root


# --- Tour de fortification ---------------------------------------------------

## Tour trapue : fût évasé, bandeau, couronne de 6 créneaux massifs, canon pivotant.
static func tower(scale_h := 1.0) -> Node3D:
	var root := Node3D.new()
	var f := Facets.new()
	var h := 3.2 * scale_h
	bevel_cyl(1.4, 1.15, h * 0.62, 10, 0.08, STONE, f)
	# Bandeau en saillie.
	bevel_cyl(1.24, 1.24, 0.22, 10, 0.05, STONE_ACCENT, f, Vector3(0, h * 0.6, 0))
	bevel_cyl(1.12, 1.08, h * 0.26, 10, 0.06, STONE, f, Vector3(0, h * 0.62 + 0.2, 0))
	var top_y := h * 0.62 + 0.2 + h * 0.26
	# Plate-forme et couronne.
	bevel_cyl(1.32, 1.32, 0.24, 12, 0.06, STONE_ACCENT, f, Vector3(0, top_y - 0.05, 0))
	for k in 6:
		var a := TAU * k / 6.0
		var p := Vector3(cos(a) * 1.08, top_y + 0.19 + 0.27, sin(a) * 1.08)
		var b := bevel_box(Vector3(0.55, 0.55, 0.42), 0.07)
		add(root, b, mat(STONE), p, Vector3(0, -a, 0))
	# Pierres en relief sur le fût, pour casser la silhouette.
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for k in 9:
		var a := rng.randf() * TAU
		var y := rng.randf_range(0.35, h * 0.55)
		var r := lerpf(1.4, 1.15, y / (h * 0.62)) + 0.02
		var b := bevel_box(Vector3(0.12, rng.randf_range(0.18, 0.24), rng.randf_range(0.32, 0.5)), 0.04)
		add(root, b, mat(STONE_ACCENT if k % 2 else STONE_DARK), Vector3(cos(a) * r, y, sin(a) * r), Vector3(0, -a, 0))
	# Porte et meurtrière.
	add(root, bevel_box(Vector3(0.2, 0.8, 0.6), 0.06), mat(DOCK_WOOD_DARK), Vector3(1.34, 0.42, 0), Vector3(0, 0, 0.09))
	add(root, bevel_box(Vector3(0.12, 0.34, 0.14), 0.03), mat(Color("2a2420")), Vector3(0, h * 0.7 + 0.1, 1.1), Vector3(0, PI * 0.5, 0))
	add(root, f.commit(), vmat())
	# Canon pivotant sur la plate-forme.
	var gun := cannon(0.55)
	gun.position = Vector3(0, top_y + 0.19, 0)
	gun.rotation.y = 0.6
	root.add_child(gun)
	return root


## Canon trapu sur affût, tube vers +X. `s` = échelle.
static func cannon(s := 1.0) -> Node3D:
	var root := Node3D.new()
	root.scale = Vector3.ONE * s
	add(root, bevel_box(Vector3(0.9, 0.3, 0.7), 0.06), mat(DOCK_WOOD), Vector3(0, 0.2, 0))
	for z in [-0.36, 0.36]:
		add(root, bevel_cyl(0.17, 0.17, 0.1, 8, 0.03), mat(DOCK_WOOD_DARK), Vector3(0.15, 0.17, z), Vector3(PI * 0.5, 0, 0))
	var tube := Node3D.new()
	tube.position = Vector3(-0.1, 0.48, 0)
	tube.rotation.z = -PI * 0.5 + 0.12
	root.add_child(tube)
	add(tube, bevel_cyl(0.24, 0.17, 1.05, 10, 0.04), mat(IRON))
	add(tube, bevel_cyl(0.21, 0.21, 0.12, 10, 0.03), mat(IRON), Vector3(0, 0.93, 0))
	add(tube, bevel_cyl(0.26, 0.26, 0.09, 10, 0.03), mat(GOLD), Vector3(0, 0.12, 0))
	return root


# --- Ponton / quai -----------------------------------------------------------

## Ponton sur pilotis couvrant un rectangle (taille en mètres), planches inégales.
static func dock(size: Vector2, seed_value: int = 3) -> Node3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var root := Node3D.new()
	var f := Facets.new()
	var deck_y := 0.6
	# Pilotis irréguliers.
	var nx := maxi(2, int(round(size.x / 1.8)) + 1)
	var ny := maxi(2, int(round(size.y / 2.0)) + 1)
	for ix in nx:
		for iy in [0, ny - 1] if ny > 2 else range(ny):
			var p := Vector3(lerpf(-size.x * 0.5 + 0.2, size.x * 0.5 - 0.2, float(ix) / (nx - 1)), -0.6,
				lerpf(-size.y * 0.5 + 0.2, size.y * 0.5 - 0.2, float(iy) / (ny - 1)))
			var r := rng.randf_range(0.15, 0.2)
			bevel_cyl(r, r * 0.92, deck_y + 0.6 + rng.randf_range(0.0, 0.25), 7, 0.04, DOCK_WOOD_DARK, f, p, rng.randf())
	# Longerons.
	for z in [-size.y * 0.5 + 0.2, size.y * 0.5 - 0.2]:
		bevel_box(Vector3(size.x, 0.16, 0.2), 0.04, DOCK_WOOD_DARK, f, Vector3(0, deck_y - 0.2, z))
	# Planches transversales, espacées, d'épaisseurs et de teintes variées.
	var x := -size.x * 0.5 + 0.18
	while x < size.x * 0.5 - 0.1:
		var w := rng.randf_range(0.26, 0.34)
		var th := rng.randf_range(0.1, 0.15)
		var tint := rng.randf_range(0.88, 1.08)
		var c := Color(DOCK_WOOD.r * tint, DOCK_WOOD.g * tint, DOCK_WOOD.b * tint)
		var plen := size.y + rng.randf_range(-0.1, 0.15)
		bevel_box(Vector3(w, th, plen), 0.035, c, f, Vector3(x + w * 0.5, deck_y - 0.05 + th * 0.5, rng.randf_range(-0.06, 0.06)))
		x += w + 0.05
	add(root, f.commit(), vmat())
	# Deux tonneaux et une borne d'amarrage avec sa corde.
	var top := deck_y + 0.12
	var b1 := barrel()
	b1.position = Vector3(-size.x * 0.5 + 0.7, top, -size.y * 0.5 + 0.6)
	root.add_child(b1)
	var b2 := barrel()
	b2.position = Vector3(-size.x * 0.5 + 1.35, top, -size.y * 0.5 + 0.75)
	b2.rotation.y = 0.7
	root.add_child(b2)
	var bol := Vector3(size.x * 0.5 - 0.55, top, size.y * 0.5 - 0.5)
	add(root, bevel_cyl(0.2, 0.16, 0.5, 8, 0.05), mat(DOCK_WOOD_DARK), bol)
	add(root, bevel_cyl(0.24, 0.24, 0.08, 8, 0.03), mat(DOCK_WOOD_DARK), bol + Vector3(0, 0.5, 0))
	var rope := TorusMesh.new()
	rope.inner_radius = 0.17
	rope.outer_radius = 0.27
	rope.rings = 10
	rope.ring_segments = 6
	add(root, rope, mat(ROPE), bol + Vector3(0, 0.22, 0))
	add(root, rope, mat(ROPE), bol + Vector3(0, 0.31, 0), Vector3(0, 0.5, 0))
	return root


## Tonneau trapu à pans, cerclé de fer. Pivot en bas.
static func barrel(s := 1.0) -> Node3D:
	var root := Node3D.new()
	root.scale = Vector3.ONE * s
	var f := Facets.new()
	bevel_cyl(0.26, 0.31, 0.3, 9, 0.03, DOCK_WOOD, f)
	bevel_cyl(0.31, 0.26, 0.3, 9, 0.03, DOCK_WOOD, f, Vector3(0, 0.3, 0))
	add(root, f.commit(), vmat())
	for y in [0.1, 0.5]:
		add(root, bevel_cyl(0.3, 0.3, 0.05, 9, 0.015), mat(IRON), Vector3(0, y, 0))
	return root


# --- Caisse flottante --------------------------------------------------------

## Caisse 0,9 m : cadre en relief sur chaque face, planche en diagonale, coins dorés.
static func crate(edge := 0.9) -> Node3D:
	var root := Node3D.new()
	var f := Facets.new()
	var h := edge * 0.5
	bevel_box(Vector3.ONE * (edge - 0.08), 0.03, CRATE_WOOD, f)
	var bar := 0.13
	var th := 0.06
	for ax in 3:
		for s in [-1.0, 1.0]:
			var u := (ax + 1) % 3
			var w := (ax + 2) % 3
			for side in [-1.0, 1.0]:
				var p := Vector3.ZERO
				p[ax] = (h - th * 0.5) * s
				p[u] = (h - bar * 0.5) * side
				var sz := Vector3.ZERO
				sz[ax] = th
				sz[u] = bar
				sz[w] = edge - 0.02
				bevel_box(sz, 0.025, CRATE_WOOD_DARK, f, p)
	add(root, f.commit(), vmat())
	# Planche en diagonale sur les faces latérales.
	for side in [-1.0, 1.0]:
		add(root, bevel_box(Vector3(edge * 1.1, bar, th), 0.025), mat(CRATE_WOOD_DARK), Vector3(0, 0, side * (h - th * 0.4)), Vector3(0, 0, PI * 0.25))
		add(root, bevel_box(Vector3(th, bar, edge * 1.1), 0.025), mat(CRATE_WOOD_DARK), Vector3(side * (h - th * 0.4), 0, 0), Vector3(-PI * 0.25, 0, 0))
	# Coins en laiton.
	for sx in [-1.0, 1.0]:
		for sy in [-1.0, 1.0]:
			for sz in [-1.0, 1.0]:
				add(root, bevel_box(Vector3.ONE * 0.16, 0.03), mat(GOLD), Vector3(sx, sy, sz) * (h - 0.05))
	return root


# --- Épave et kraken ---------------------------------------------------------

## Épave brisée, inclinée, mât cassé, enserrée par trois tentacules.
## Repère : proue vers +X, longueur ~4 m. Pivot au niveau de l'eau.
static func wreck() -> Node3D:
	var root := Node3D.new()
	var hull_root := Node3D.new()
	hull_root.rotation = Vector3(0.44, 0, 0.12)
	hull_root.position.y = -0.35
	root.add_child(hull_root)
	var f := Facets.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	# Bordages : des planches posées en clin, de longueurs irrégulières (côté brisé à l'arrière).
	for side in [-1.0, 1.0]:
		for row in 4:
			var y := 0.15 + row * 0.24
			var z: float = side * (0.95 - row * 0.02 + 0.06 * row * row * 0.1)
			var plank := 3.6 - rng.randf_range(0.0, 1.2) * (1.0 if side > 0 else 0.4)
			var c := ROTTEN if row % 2 else ROTTEN_LIGHT
			bevel_box(Vector3(plank, 0.22, 0.12), 0.04, c, f, Vector3(0.2 + (3.6 - plank) * 0.5, y, z))
	# Fond, membrures (côtes) apparentes, pont crevé.
	bevel_box(Vector3(3.4, 0.2, 1.7), 0.06, ROTTEN, f, Vector3(0.2, 0.05, 0))
	for k in 5:
		var x := -1.1 + k * 0.6
		for side in [-1.0, 1.0]:
			bevel_box(Vector3(0.12, 1.1, 0.12), 0.03, ROTTEN_LIGHT, f, Vector3(x, 0.6, side * 0.98))
	bevel_box(Vector3(1.6, 0.1, 1.5), 0.03, ROTTEN_LIGHT, f, Vector3(-0.3, 0.9, 0.1))
	# Proue relevée.
	bevel_box(Vector3(0.9, 0.9, 1.1), 0.1, ROTTEN, f, Vector3(1.95, 0.55, 0))
	add(hull_root, f.commit(), vmat())
	# Mât cassé, penché, avec un lambeau de voile.
	var mast := Node3D.new()
	mast.position = Vector3(0.4, 0.9, 0)
	mast.rotation = Vector3(0.0, 0.0, -0.75)
	hull_root.add_child(mast)
	add(mast, bevel_cyl(0.12, 0.1, 1.9, 7, 0.03), mat(ROTTEN_LIGHT))
	add(mast, bevel_box(Vector3(0.08, 0.7, 1.1), 0.02), mat(Color("cfc4ad")), Vector3(0.12, 1.2, 0.2), Vector3(0.3, 0, 0.1))
	# Trois tentacules qui l'enserrent, en spirale, avec ventouses.
	var specs := [
		[Vector3(-1.0, -0.4, 1.4), 1.0, 2.6, 0.0],
		[Vector3(1.1, -0.4, -1.3), -1.0, 2.2, 1.7],
		[Vector3(-0.3, -0.4, -1.5), 1.0, 1.8, 3.4],
	]
	for sp in specs:
		var t := tentacle(sp[2], sp[1])
		t.position = sp[0]
		t.rotation.y = atan2(-sp[0].x, -sp[0].z) - PI * 0.5
		var sw := Sway.new()
		sw.phase = sp[3]
		sw.add_child(t)
		root.add_child(sw)
	return root


## Tentacule : tube conique qui monte en spirale, ventouses roses sur l'intérieur.
static func tentacle(height: float, turn: float) -> Node3D:
	var root := Node3D.new()
	var f := Facets.new()
	var segs := 14
	var sides := 7
	var pts: Array = []
	var centers: Array = []
	for i in segs + 1:
		var t := float(i) / segs
		var r := lerpf(0.34, 0.04, pow(t, 0.9))
		var c := Vector3(sin(t * 2.4) * 0.9 * t + t * 0.6, t * height, turn * (1.0 - cos(t * 2.4)) * 0.6 * t)
		centers.append(c)
		var fwd: Vector3
		if i < segs:
			fwd = Vector3.UP
		var ring := []
		for k in sides:
			var a := TAU * k / sides
			ring.append(c + Vector3(cos(a) * r, 0, sin(a) * r))
		pts.append(ring)
	for i in segs:
		var cm: Vector3 = (centers[i] + centers[i + 1]) * 0.5
		f.center = cm
		for k in sides:
			var k2 := (k + 1) % sides
			f.poly([pts[i][k], pts[i][k2], pts[i + 1][k2], pts[i + 1][k]], TENTACLE)
	f.center = centers[segs]
	f.poly(pts[segs], TENTACLE, Vector3.UP)
	add(root, f.commit(), mat(KRAKEN_SKIN))
	# Ventouses sur la face tournée vers l'épave (-X local).
	var cup := CylinderMesh.new()
	cup.top_radius = 1.0
	cup.bottom_radius = 0.8
	cup.height = 0.4
	cup.radial_segments = 8
	cup.rings = 1
	for i in range(1, segs - 2):
		var t := float(i) / segs
		var r := lerpf(0.34, 0.04, pow(t, 0.9))
		var c: Vector3 = centers[i]
		add(root, cup, mat(SUCKER), c + Vector3(-r * 0.92, 0, 0), Vector3(0, 0, PI * 0.5), Vector3.ONE * r * 0.42)
	return root


# --- Remparts du fort --------------------------------------------------------

## Tronçon de rempart le long de X : mur chaud, créneaux massifs, pierres en relief.
static func rampart(length: float, height := 2.6, seed_value := 9) -> Node3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var root := Node3D.new()
	var f := Facets.new()
	var depth := 1.6
	bevel_box(Vector3(length, height, depth), 0.12, STONE, f, Vector3(0, height * 0.5, 0))
	# Soubassement plus sombre.
	bevel_box(Vector3(length + 0.2, 0.5, depth + 0.3), 0.1, STONE_DARK, f, Vector3(0, 0.25, 0))
	# Créneaux.
	var x := -length * 0.5 + 0.35
	while x < length * 0.5 - 0.3:
		bevel_box(Vector3(0.7, 0.55, depth * 0.45), 0.08, STONE, f, Vector3(x + 0.35, height + 0.27, depth * 0.25))
		x += 1.3
	# Pierres en relief sur la face visible (+Z).
	for k in int(length * 0.8):
		var p := Vector3(rng.randf_range(-length * 0.5 + 0.3, length * 0.5 - 0.3), rng.randf_range(0.7, height - 0.3), depth * 0.5 + 0.03)
		bevel_box(Vector3(rng.randf_range(0.35, 0.6), rng.randf_range(0.2, 0.28), 0.1), 0.035,
			STONE_ACCENT if rng.randf() < 0.6 else STONE_DARK, f, p)
	add(root, f.commit(), vmat())
	return root


## Porte du fort : arche massive en saillie avec herse et vantaux.
static func gate() -> Node3D:
	var root := Node3D.new()
	var f := Facets.new()
	for side in [-1.0, 1.0]:
		bevel_cyl(0.9, 0.8, 3.4, 8, 0.08, STONE, f, Vector3(side * 1.5, 0, 0.3))
		for k in 4:
			var a := TAU * k / 4.0 + 0.4
			bevel_box(Vector3(0.45, 0.45, 0.35), 0.06, STONE, f, Vector3(side * 1.5 + cos(a) * 0.62, 3.6, 0.3 + sin(a) * 0.62))
	bevel_box(Vector3(2.4, 0.8, 1.9), 0.1, STONE_ACCENT, f, Vector3(0, 2.6, 0.2))
	add(root, f.commit(), vmat())
	add(root, bevel_box(Vector3(1.9, 2.2, 0.15), 0.05), mat(DOCK_WOOD_DARK), Vector3(0, 1.1, 1.05))
	for k in 4:
		add(root, bevel_box(Vector3(0.06, 2.1, 0.06), 0.02), mat(IRON), Vector3(-0.66 + k * 0.44, 1.1, 1.14))
	return root


# --- Végétation --------------------------------------------------------------

const LEAF := Color("4a8c3f")
const LEAF_LIGHT := Color("6aa84a")
const LEAF_DARK := Color("356b2e")
const TRUNK := Color("8a5a36")
const TRUNK_RING := Color("6b4428")
const COCONUT := Color("5a3a22")


## Buisson rond : trois à cinq boules facettées dans les verts de la fiche.
static func bush(s := 1.0, seed_value := 1) -> Node3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var f := Facets.new()
	var n := 3 + rng.randi() % 3
	for k in n:
		var a := TAU * k / n + rng.randf_range(-0.5, 0.5)
		var d := 0.0 if k == 0 else s * rng.randf_range(0.35, 0.55)
		var sz := s * (1.0 if k == 0 else rng.randf_range(0.6, 0.85))
		var col := LEAF.lerp(LEAF_LIGHT, rng.randf_range(0.0, 0.6))
		rock_chunk(rng, Vector3(sz, sz * 0.95, sz), col, LEAF_DARK, f,
			Vector3(cos(a) * d, -0.2 * s, sin(a) * d), Vector3(0, rng.randf() * TAU, 0))
	var root := Node3D.new()
	add(root, f.commit(), vmat())
	return root


## Palmier : tronc courbe en anneaux, couronne de palmes pliées, noix de coco.
## `h` : hauteur du tronc. La couronne se balance doucement.
static func palm(h := 2.6, seed_value := 1) -> Node3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var root := Node3D.new()
	var f := Facets.new()
	var segs := 6
	var lean := rng.randf_range(0.5, 0.9) * h * 0.35
	var top := Vector3.ZERO
	for i in segs:
		var t0 := float(i) / segs
		var t1 := float(i + 1) / segs
		var c0 := Vector3(lean * t0 * t0, h * t0, 0)
		var c1 := Vector3(lean * t1 * t1, h * t1, 0)
		var r0 := lerpf(0.2, 0.12, t0)
		var r1 := lerpf(0.2, 0.12, t1)
		var sides := 7
		var ring0 := []
		var ring1 := []
		for k in sides:
			var a := TAU * k / sides + i * 0.3
			ring0.append(c0 + Vector3(cos(a) * r0 * 1.15, 0, sin(a) * r0 * 1.15))
			ring1.append(c1 + Vector3(cos(a) * r1 * 0.9, 0, sin(a) * r1 * 0.9))
		f.center = (c0 + c1) * 0.5
		var col := TRUNK if i % 2 == 0 else TRUNK.lerp(TRUNK_RING, 0.45)
		for k in sides:
			var k2 := (k + 1) % sides
			f.poly([ring0[k], ring0[k2], ring1[k2], ring1[k]], col)
		top = c1
	add(root, f.commit(), vmat())
	# Couronne : palmes en V qui retombent.
	var crown := Sway.new()
	crown.position = top
	crown.amount = 0.05
	crown.speed = 0.9
	crown.phase = rng.randf() * TAU
	root.add_child(crown)
	var g := Facets.new()
	var fronds := 7
	for k in fronds:
		var a := TAU * k / fronds + rng.randf_range(-0.2, 0.2)
		var dir := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-dir.z, 0, dir.x)
		var length := h * rng.randf_range(0.55, 0.7)
		var steps := 4
		var col := LEAF.lerp(LEAF_LIGHT, rng.randf_range(0.0, 0.7))
		var prev_c := Vector3.ZERO
		var prev_l := Vector3.ZERO
		var prev_r := Vector3.ZERO
		for j in steps + 1:
			var t := float(j) / steps
			var c := dir * length * t + Vector3.UP * (0.45 * t - 1.1 * t * t) * length * 0.6
			var w := sin(PI * minf(t * 1.15, 1.0)) * length * 0.2
			var rib := c + Vector3.UP * w * 0.35
			var l := c + side * w
			var r := c - side * w
			if j > 0:
				g.poly([prev_c, prev_l, l, rib], col, Vector3.UP)
				g.poly([prev_c, rib, r, prev_r], col.darkened(0.12), Vector3.UP)
			prev_c = rib
			prev_l = l
			prev_r = r
	add(crown, g.commit(), vmat())
	var nut := SphereMesh.new()
	nut.radius = 0.13
	nut.height = 0.26
	nut.radial_segments = 6
	nut.rings = 3
	for k in 3:
		var a := TAU * k / 3.0
		add(crown, nut, mat(COCONUT), Vector3(cos(a) * 0.16, -0.12, sin(a) * 0.16))
	return root


# --- Le kraken ---------------------------------------------------------------

const KRAKEN_SKIN := Color("5c2852")
const KRAKEN_LIGHT := Color("70385f")
const KRAKEN_BELLY := Color("c08ca3")
const KRAKEN_SPOT := Color("8a4f78")
const EYE_WHITE := Color("f4ead2")


## Arche de tentacule entre deux points posés dans l'eau : on passe dessous.
## a et b en coordonnées du parent (y = hauteur de départ), `h` hauteur au sommet,
## r0 et r1 rayons au départ et à l'arrivée. Ventouses sur le flanc tourné vers la caméra.
static func tentacle_arch(a: Vector3, b: Vector3, h: float, r0: float, r1: float) -> Node3D:
	var root := Node3D.new()
	var f := Facets.new()
	var segs := 18
	var sides := 9
	var flat := Vector3(b.x - a.x, 0, b.z - a.z)
	var side := Vector3.UP.cross(flat.normalized()).normalized()
	if side.z < 0.0:
		side = -side
	var centers: Array = []
	var rings: Array = []
	for i in segs + 1:
		var t := float(i) / segs
		var c := a.lerp(b, t) + Vector3.UP * (h * sin(PI * t) - 0.5 * (1.0 - sin(PI * t)))
		centers.append(c)
	for i in segs + 1:
		var c: Vector3 = centers[i]
		var tan: Vector3 = (centers[mini(i + 1, segs)] - centers[maxi(i - 1, 0)]).normalized()
		var up := tan.cross(side).normalized()
		if up.y < 0.0:
			up = -up
		var r := lerpf(r0, r1, float(i) / segs)
		var ring := []
		for k in sides:
			var ang := TAU * k / sides
			ring.append(c + (side * cos(ang) + up * sin(ang)) * r)
		rings.append(ring)
	# Deux matières unies (peau dessus, ventre rose dessous) : même rendu sur toutes les cibles.
	var belly := Facets.new()
	for i in segs:
		f.center = (centers[i] + centers[i + 1]) * 0.5
		belly.center = f.center
		for k in sides:
			var k2 := (k + 1) % sides
			var ang := TAU * (k + 0.5) / sides
			var quad := [rings[i][k], rings[i][k2], rings[i + 1][k2], rings[i + 1][k]]
			if sin(ang) > -0.35:
				f.poly(quad, Color.WHITE)
			else:
				belly.poly(quad, Color.WHITE)
	add(root, f.commit(), mat(KRAKEN_SKIN))
	add(root, belly.commit(), mat(KRAKEN_BELLY))
	# Ventouses en rang sur le flanc visible.
	var cup := CylinderMesh.new()
	cup.top_radius = 1.0
	cup.bottom_radius = 0.75
	cup.height = 0.35
	cup.radial_segments = 10
	cup.rings = 1
	for i in range(2, segs - 1, 2):
		var c: Vector3 = centers[i]
		var r := lerpf(r0, r1, float(i) / segs)
		var mi := add(root, cup, mat(KRAKEN_BELLY), c + side * r * 0.9 - Vector3.UP * r * 0.25, Vector3.ZERO, Vector3.ONE * r * 0.38)
		var bx := Vector3.UP.cross(side).normalized()
		mi.basis = Basis(bx, side, bx.cross(side).normalized()).scaled(Vector3.ONE * r * 0.38)
	return root


## Tête du kraken : un dôme de chair violette tachetée, deux grands yeux qui suivent
## les navires. Pivot au niveau de l'eau, yeux tournés vers +Z (la caméra).
static func kraken_head() -> Node3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var root := Node3D.new()
	var skin := mat(KRAKEN_SKIN)
	var dome := SphereMesh.new()
	dome.radius = 1.0
	dome.height = 2.0
	dome.radial_segments = 28
	dome.rings = 14
	# Manteau bombé, un peu penché vers l'arrière, et deux bosses au-dessus des yeux.
	add(root, dome, skin, Vector3(0, -0.4, -0.6), Vector3(-0.25, 0, 0), Vector3(6.6, 4.4, 6.0))
	for sx in [-1.0, 1.0]:
		add(root, dome, mat(KRAKEN_LIGHT), Vector3(sx * 2.5, 2.6, 2.0), Vector3.ZERO, Vector3(1.9, 1.5, 1.7))
	# Taches plus claires sur le manteau.
	for k in 10:
		var ang := rng.randf() * TAU
		var d := rng.randf_range(1.0, 4.6)
		var pos := Vector3(cos(ang) * d, 0.0, sin(ang) * d * 0.9 - 0.6)
		var ny := 1.0 - pow(pos.x / 6.6, 2) - pow((pos.z + 0.6) / 6.0, 2)
		pos.y = -0.4 + 4.4 * sqrt(maxf(ny, 0.0)) - 0.15
		add(root, dome, mat(KRAKEN_SPOT), pos, Vector3.ZERO, Vector3(0.7, 0.25, 0.7) * rng.randf_range(0.7, 1.3))
	for sx in [-1.0, 1.0]:
		var eye := KrakenEye.new()
		eye.position = Vector3(sx * 2.5, 2.9, 2.9)
		eye.rest_yaw = sx * 0.25
		# Regard un peu levé : on lit l'iris depuis la caméra.
		eye.rotation.x = -0.55
		root.add_child(eye)
		var ball := SphereMesh.new()
		ball.radius = 1.25
		ball.height = 2.5
		ball.radial_segments = 16
		ball.rings = 8
		add(eye, ball, mat(EYE_WHITE))
		var iris := CylinderMesh.new()
		iris.top_radius = 0.95
		iris.bottom_radius = 0.95
		iris.height = 0.12
		iris.radial_segments = 16
		add(eye, iris, ToyShader.paint(GOLD, null, false, 0.0, false), Vector3(0, 0, 1.12), Vector3(PI * 0.5, 0, 0))
		add(eye, bevel_box(Vector3(0.22, 1.25, 0.08), 0.03), mat(Color("120d10")), Vector3(0, 0, 1.2))
		add(eye, SphereMesh.new(), mat(Color.WHITE), Vector3(0.35, 0.4, 1.15), Vector3.ZERO, Vector3.ONE * 0.18)
	return root


## Récif-ventouse : un anneau rose posé sur une base de roche mouillée.
static func sucker_reef(r: float, seed_value: int) -> Node3D:
	var root := rock_cluster(r * 0.55, seed_value)
	root.scale = Vector3(1.0, 0.45, 1.0)
	var holder := Node3D.new()
	var ring := TorusMesh.new()
	ring.inner_radius = r * 0.55
	ring.outer_radius = r * 1.0
	ring.rings = 20
	ring.ring_segments = 8
	add(holder, ring, mat(KRAKEN_BELLY), Vector3(0, 0.35, 0), Vector3.ZERO, Vector3(1, 1.6, 1))
	var pit := CylinderMesh.new()
	pit.top_radius = r * 0.6
	pit.bottom_radius = r * 0.6
	pit.height = 0.1
	add(holder, pit, mat(KRAKEN_SKIN), Vector3(0, 0.3, 0))
	var out := Node3D.new()
	out.add_child(root)
	out.add_child(holder)
	return out
