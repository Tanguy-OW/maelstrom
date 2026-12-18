class_name ArenaTerrain
extends RefCounted
## Terrain modelé autour du bassin et des îles, calculé à partir des obstacles de l'arène.
## Le rivage (hauteur 0) suit exactement les collisions : ce qu'on voit est ce qui bloque.
## Chaque zone a son profil : plages en pente douce, falaises abruptes, îles bombées.

const STEP := 0.5
const SEA_LEVEL_OFFSET := -0.06

const WET_SAND := Color("c2955b")
const SAND := Color("dcb377")
const DRY_SAND := Color("d6ad70")
const GRASS := Color("437f39")
const GRASS_DARK := Color("35692f")
const ROCK := Color("9e9589")
const ROCK_DARK := Color("5c5852")
const SEABED := Color(0.36, 0.42, 0.38)

static var _noise: FastNoiseLite
## Demi-hauteur du bassin, pour adoucir les falaises vers la plage.
static var _hh: float = 18.0
## Univers de l'arène en cours : la roche du kraken est mauve.
static var _theme: String = ""
const KRAKEN_ROCK := Color("8c7a86")
const KRAKEN_ROCK_DARK := Color("4f4152")


static func _n(p: Vector2) -> float:
	if _noise == null:
		_noise = FastNoiseLite.new()
		_noise.seed = 11
		_noise.frequency = 0.09
		_noise.fractal_octaves = 3
	return _noise.get_noise_2d(p.x, p.y)


## Distance signée au rivage (négative sur la terre) et nature de la terre la plus proche.
static func sample(arena: ArenaDef, p: Vector2) -> Array:
	var hw := arena.size.x * 0.5
	var hh := arena.size.y * 0.5
	# Terre extérieure : tout ce qui sort du rectangle du bassin.
	var out := maxf(absf(p.x) - hw, absf(p.y) - hh)
	var best := -out
	var kind := "falaise"
	if arena.theme == "port":
		kind = "quai"
	elif p.y > hh:
		kind = "plage"
	elif p.y < -hh:
		kind = "falaise" if arena.theme in ["kraken", "maree"] else "quai"
	for i in arena.islands.size():
		var r := arena.islands[i]
		var c := r.get_center()
		var q := (p - c).abs() - r.size * 0.5
		var d := Vector2(maxf(q.x, 0), maxf(q.y, 0)).length() + minf(maxf(q.x, q.y), 0.0)
		if d < best:
			best = d
			kind = arena.rect_kinds[i]
	for i in arena.rocks.size():
		var rock := arena.rocks[i]
		var d := p.distance_to(Vector2(rock.x, rock.y)) - rock.z
		if d < best:
			best = d
			kind = arena.rock_kinds[i]
			if kind == "cote":
				if absf(rock.x) >= hw - 0.1:
					kind = "falaise"
				elif rock.y > 0:
					kind = "plage"
				else:
					kind = "falaise" if arena.theme in ["kraken", "maree"] else "quai"
	return [best, kind]


## Hauteur du sol au point p.
static func height(arena: ArenaDef, p: Vector2) -> float:
	_hh = arena.size.y * 0.5
	_theme = arena.theme
	var s: Array = sample(arena, p)
	return _profile(-float(s[0]), s[1], p)


static func _profile(depth: float, kind: String, p: Vector2) -> float:
	var n := _n(p)
	if depth < 0.0:
		# Fond marin : descend vite sous l'eau (l'eau est opaque au large).
		return SEA_LEVEL_OFFSET + maxf(depth * 0.6, -2.0)
	match kind:
		"plage":
			return SEA_LEVEL_OFFSET + 0.5 * smoothstep(0.0, 3.0, depth) + 0.35 * smoothstep(4.0, 9.0, depth) + n * 0.25 * smoothstep(2.0, 5.0, depth)
		"ilot", "ilot_tour":
			return SEA_LEVEL_OFFSET + 0.45 * smoothstep(0.0, 1.2, depth) + 0.45 * smoothstep(1.0, 2.8, depth) + n * 0.15 * smoothstep(0.8, 2.0, depth)
		"falaise", "recif":
			var top := 2.2 if kind == "falaise" else 0.9
			# Les falaises s'abaissent en approchant de la plage du sud.
			top *= 1.0 - 0.8 * smoothstep(_hh - 8.0, _hh + 1.0, p.y)
			if _theme in ["kraken", "maree"] and kind == "falaise":
				top *= 1.5
			return SEA_LEVEL_OFFSET + 0.2 * smoothstep(0.0, 0.35, depth) + top * smoothstep(0.35, 1.5, depth) + n * 0.5 * smoothstep(1.0, 3.0, depth)
		"epave", "epave_poupe":
			return SEA_LEVEL_OFFSET + 0.25 * smoothstep(0.0, 1.0, depth)
		"ponton_bois":
			return -0.8
		_:
			# Quai, jetée et bastions : maçonnerie dessinée à part, le sol reste sous l'eau.
			return -0.8


static func _color(depth: float, kind: String, h: float, slope: float, p: Vector2) -> Color:
	var n := _n(p * 2.3)
	var c: Color
	if depth < 0.0:
		c = SEABED
	elif slope > 0.9:
		c = _rock_dark().lerp(_rock(), 0.5 + 0.5 * n)
	else:
		match kind:
			"falaise", "recif":
				c = _rock() if depth < 0.6 else GRASS_DARK.lerp(GRASS, 0.5 + 0.5 * n)
			"plage":
				if depth < 0.8:
					c = WET_SAND
				elif depth < 6.0:
					c = SAND.lerp(DRY_SAND, smoothstep(1.0, 5.0, depth))
				else:
					c = DRY_SAND.lerp(GRASS, smoothstep(6.0, 9.0, depth + n * 2.0))
			"ilot", "ilot_tour":
				c = WET_SAND if depth < 0.5 else SAND.lerp(GRASS, smoothstep(1.4, 2.6, depth + n * 0.8))
			_:
				c = WET_SAND
	return c * (0.95 + 0.08 * n)


static func _rock() -> Color:
	return KRAKEN_ROCK if _theme in ["kraken", "maree"] else ROCK


static func _rock_dark() -> Color:
	return KRAKEN_ROCK_DARK if _theme in ["kraken", "maree"] else ROCK_DARK


## Construit le maillage du terrain sur la zone visible.
static func build(root: Node3D, arena: ArenaDef) -> MeshInstance3D:
	var hw := arena.size.x * 0.5
	var hh := arena.size.y * 0.5
	_hh = hh
	_theme = arena.theme
	var origin := Vector2(-hw - 14.0, -hh - 1.0)
	var span := Vector2(arena.size.x + 28.0, arena.size.y + 16.0)
	var nx := int(span.x / STEP) + 1
	var ny := int(span.y / STEP) + 1
	var heights := PackedFloat32Array()
	var depths := PackedFloat32Array()
	var kinds: Array[String] = []
	heights.resize(nx * ny)
	depths.resize(nx * ny)
	kinds.resize(nx * ny)
	for j in ny:
		for i in nx:
			var p := origin + Vector2(i, j) * STEP
			var s: Array = sample(arena, p)
			var depth := -float(s[0])
			var k := i + j * nx
			depths[k] = depth
			kinds[k] = s[1]
			heights[k] = _profile(depth, s[1], p)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in ny:
		for i in nx:
			var k := i + j * nx
			var p := origin + Vector2(i, j) * STEP
			var hx := heights[mini(i + 1, nx - 1) + j * nx] - heights[maxi(i - 1, 0) + j * nx]
			var hz := heights[i + mini(j + 1, ny - 1) * nx] - heights[i + maxi(j - 1, 0) * nx]
			var slope := Vector2(hx, hz).length() / (2.0 * STEP)
			st.set_color(_color(depths[k], kinds[k], heights[k], slope, p))
			st.add_vertex(Vector3(p.x, heights[k], p.y))
	for j in ny - 1:
		for i in nx - 1:
			var a := i + j * nx
			var b := a + 1
			var c := a + nx
			var d := c + 1
			st.add_index(a)
			st.add_index(b)
			st.add_index(c)
			st.add_index(b)
			st.add_index(d)
			st.add_index(c)
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = ToyShader.paint(Color.WHITE, null, true, 0.0, false)
	root.add_child(mi)
	return mi
