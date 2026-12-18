class_name SeaFeatures
extends Node3D
## Ce que la mer ajoute au décor : les traînées d'écume qui suivent les courants,
## les bittes d'amarrage et les ports de réparation. Tout est lu dans l'ArenaDef.

const FOAM := Color(0.93, 0.97, 1.0)
const ROPE := Color("c9a66b")
const REPAIR_GREEN := Color("3e9a5e")
const STREAK_GAP := 2.3
## Une traînée de courant : un ruban fin aux bouts fondus, d'un bleu d'écume pâle
## (plus doux que du blanc pur, pour ne pas se confondre avec les sillages).
const STREAK_SHADER := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
void fragment() {
	float ends = sin(UV.x * 3.14159);
	float edge = 1.0 - abs(UV.y * 2.0 - 1.0);
	ALBEDO = COLOR.rgb;
	ALPHA = COLOR.a * ends * ends * smoothstep(0.0, 0.6, edge);
}
"""
const STREAK_TINT := Color(0.78, 0.92, 0.96)
const LURE_GOLD := Color("ffb43a")
const LURE_SLEEP := Color("5b2f57")
## Siphons : chaque paire a sa couleur (ni rouge, ni bleu, ni jaune, ni vert : pas de joueur).
const SIPHON_PAIRS := [Color("ff9ec4"), Color("7af0d8")]
const SIPHON_SHADER := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform float open = 0.0;
uniform float spin = 0.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x);
	float spiral = sin(a * 3.0 + r * 11.0 - spin);
	float arms = smoothstep(0.1, 0.9, spiral) * (1.0 - r);
	float core = 1.0 - smoothstep(0.0, 0.38, r);
	vec3 col = mix(vec3(0.05, 0.32, 0.42), vec3(0.88, 0.97, 1.0), arms * 0.85);
	col = mix(col, vec3(0.01, 0.06, 0.1), core);
	ALBEDO = col;
	ALPHA = (1.0 - smoothstep(0.72, 1.0, r)) * mix(0.16, 0.95, open);
}
"""
const SHOAL_HINT_SHADER := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform float alpha = 0.2;
void fragment() {
	// Haut-fond : du sable au centre, du turquoise au bord, comme de l'eau peu profonde.
	float r = length(UV * 2.0 - 1.0);
	ALBEDO = mix(vec3(0.86, 0.8, 0.6), vec3(0.3, 0.8, 0.78), smoothstep(0.15, 0.85, r));
	ALPHA = alpha * (1.0 - smoothstep(0.65, 1.0, r)) * (0.75 + 0.25 * (1.0 - r));
}
"""

var arena: ArenaDef
var _sim: Simulation
## Une entrée par courant : [MultiMesh, points, longueurs cumulées, longueur totale,
## vitesse, largeur, positions des traînées le long du circuit, écarts latéraux].
var _flows: Array = []
var _rings: Array[MeshInstance3D] = []
## Points sensibles du kraken : [bulbe, anneau sur l'eau] par bras.
var _lures: Array = []
## Bittes : position → pastille « A » qui s'allume quand un joueur humain peut s'y amarrer.
var _moor_badges: Dictionary = {}
## Places tenues par l'ordinateur (pas de pastille pour elles). Renseigné par main.
var bot_slots: Dictionary = {}
## Bancs de sable : [dôme de sable, tache claire du haut-fond] par banc.
var _shoals: Array = []
## Siphons : [disque tourbillon, anneau de couleur] par siphon.
var _siphons: Array = []
var _time := 0.0


func setup(sim: Simulation) -> void:
	_sim = sim
	arena = sim.arena
	for i in arena.currents.size():
		_build_current(i)
	for i in arena.rocks.size():
		if arena.rock_kinds[i] == "bitte":
			var bp := Vector2(arena.rocks[i].x, arena.rocks[i].y)
			_build_bollard(bp)
			_moor_badges[bp] = _make_moor_badge(bp)
	for d in arena.docks:
		_build_dock(Vector2(d.x, d.y), d.z)
	for p in arena.kraken_lures:
		_build_lure(p)
	for sh in arena.shoals:
		_build_shoal(sh)
	for i in arena.siphons.size():
		_build_siphon(arena.siphons[i], SIPHON_PAIRS[(i / 2) % SIPHON_PAIRS.size()], (i / 2) % 2)


func _process(delta: float) -> void:
	_time += delta
	for f in _flows:
		_move_streaks(f, delta)
	# Bittes à portée d'un joueur sans arme d'avant : une pastille « A » à sa couleur.
	for b in _moor_badges.values():
		b.visible = false
	if _sim != null:
		for s in _sim.ships:
			if bot_slots.has(s.slot):
				continue
			var at := _sim.moor_target(s)
			if at != Vector2.INF and _moor_badges.has(at):
				var badge: Label3D = _moor_badges[at]
				badge.visible = true
				badge.modulate = Palette.color(s.slot).lightened(0.25)
				var rmat: StandardMaterial3D = badge.get_node("Ring").material_override
				rmat.albedo_color = Color(Palette.color(s.slot).lightened(0.2), 0.8)
				badge.position.y = badge.get_meta("y0") + sin(_time * 5.0) * 0.08
	# Les points sensibles : un bulbe doré qui palpite, un anneau sur l'eau ; endormis, ils s'éteignent.
	for i in _lures.size():
		var awake := _sim == null or i >= _sim.lure_rest.size() or _sim.lure_rest[i] <= 0.0
		var bulb: MeshInstance3D = _lures[i][0]
		var lring: MeshInstance3D = _lures[i][1]
		var bm: StandardMaterial3D = bulb.material_override
		var beat := 0.5 + 0.5 * sin(_time * 4.0 + i)
		bm.albedo_color = LURE_GOLD if awake else LURE_SLEEP
		bm.emission = LURE_GOLD if awake else LURE_SLEEP
		bm.emission_energy_multiplier = (1.2 + 1.6 * beat) if awake else 0.0
		bulb.scale = Vector3.ONE * ((1.0 + 0.12 * beat) if awake else 0.7)
		lring.visible = awake
		var k2 := 1.0 + 0.08 * beat
		lring.scale = Vector3(k2, 0.15, k2)
	# La marée : les bancs montent avec la mer basse ; avant, le haut-fond clignote.
	if _sim != null and not _shoals.is_empty():
		var low := 1.0 - _sim.tide
		var warn := _sim.tide_phase == "alerte"
		for e in _shoals:
			var dome: MeshInstance3D = e[0]
			var hint: MeshInstance3D = e[1]
			dome.position.y = lerpf(-0.75, 0.0, low)
			var hm: ShaderMaterial = hint.material_override
			var a := 0.3
			if warn:
				a = 0.3 + 0.3 * (0.5 + 0.5 * sin(_time * 9.0))
			hm.set_shader_parameter("alpha", a * (1.0 - low))
	# Les siphons tournent ; fermés à marée haute, on n'en voit qu'un remous pâle.
	if _sim != null:
		var openness := 1.0 - _sim.tide
		for e in _siphons:
			var disc: MeshInstance3D = e[0]
			var sm: ShaderMaterial = disc.material_override
			sm.set_shader_parameter("open", openness)
			sm.set_shader_parameter("spin", _time * lerpf(1.5, 7.0, openness))
			var ring: MeshInstance3D = e[1]
			var rm: StandardMaterial3D = ring.material_override
			rm.albedo_color.a = lerpf(0.25, 0.9, openness)
			var k3 := 1.0 + 0.05 * sin(_time * 4.0) * openness
			ring.scale = Vector3(k3, 0.15, k3)
	# Les ports : l'anneau respire doucement, plus fort quand quelqu'un s'y répare.
	for i in _rings.size():
		var busy := false
		if _sim != null:
			for s in _sim.ships:
				if s.alive and s.dock == i:
					busy = true
		var ring := _rings[i]
		var k := 1.0 + 0.04 * sin(_time * (5.0 if busy else 1.6))
		ring.scale = Vector3(k, 0.15, k)
		var m: StandardMaterial3D = ring.material_override
		m.albedo_color.a = 0.85 if busy else 0.6


# --- Courants ----------------------------------------------------------------

func _build_current(i: int) -> void:
	var pts := arena.currents[i]
	var width := arena.current_width[i]
	var cum: Array[float] = [0.0]
	for k in pts.size():
		cum.append(cum[k] + pts[k].distance_to(pts[(k + 1) % pts.size()]))
	var total: float = cum[cum.size() - 1]
	var rng := RandomNumberGenerator.new()
	rng.seed = 77 + i
	var along: Array[float] = []
	var side: Array[float] = []
	var lanes := 2
	var count := int(total / STREAK_GAP)
	for n in count:
		for l in lanes:
			along.append(n * STREAK_GAP + rng.randf_range(0.0, STREAK_GAP))
			side.append((float(l) / (lanes - 1) - 0.5) * width * 0.5 + rng.randf_range(-0.4, 0.4))
	var mesh := PlaneMesh.new()
	mesh.size = Vector2(1.0, 0.16)
	var mat := ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = STREAK_SHADER
	mat.shader = sh
	mesh.material = mat
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = along.size()
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	_flows.append([mm, pts, cum, total, arena.current_speed[i], width, along, side])


func _move_streaks(f: Array, delta: float) -> void:
	var mm: MultiMesh = f[0]
	var pts: PackedVector2Array = f[1]
	var cum: Array[float] = f[2]
	var total: float = f[3]
	var speed: float = f[4]
	var along: Array[float] = f[6]
	var side: Array[float] = f[7]
	var seg := 0
	for n in along.size():
		along[n] = fmod(along[n] + speed * 1.1 * delta, total)
	for n in along.size():
		var s := along[n]
		seg = _segment_at(cum, s)
		var a := pts[seg]
		var b := pts[(seg + 1) % pts.size()]
		var dir := (b - a).normalized()
		var t := (s - cum[seg]) / maxf(cum[seg + 1] - cum[seg], 0.001)
		var p := a.lerp(b, t) + dir.orthogonal() * side[n]
		# Chaque traînée naît, s'étire et s'efface : on lit le sens sans voir de flèches.
		var life := fmod(s / 6.0 + n * 0.37, 1.0)
		var fade := sin(life * PI)
		var basis := Basis(Vector3.UP, -dir.angle()).scaled(Vector3(1.2 + 1.6 * fade, 1.0, 1.0))
		mm.set_instance_transform(n, Transform3D(basis, Vector3(p.x, 0.05, p.y)))
		mm.set_instance_color(n, Color(STREAK_TINT, 0.7 * fade))


func _segment_at(cum: Array[float], s: float) -> int:
	var lo := 0
	var hi := cum.size() - 2
	while lo < hi:
		var mid := (lo + hi + 1) >> 1
		if cum[mid] <= s:
			lo = mid
		else:
			hi = mid - 1
	return lo


# --- Bittes d'amarrage -------------------------------------------------------

func _on_quay(p: Vector2) -> bool:
	for r in arena.islands:
		if r.has_point(p):
			return true
	return false


# --- Marée et siphons ---------------------------------------------------------

## Un banc de sable : un dôme sous l'eau qui émerge à marée basse, et à marée haute une
## tache plus claire à la surface (le haut-fond), qui clignote quand la mer va descendre.
func _build_shoal(sh: Vector3) -> void:
	var dome := MeshInstance3D.new()
	dome.mesh = ToyModels.sph(1.0, 18)
	dome.scale = Vector3(sh.z * 1.08, 0.55, sh.z * 1.08)
	dome.material_override = DioramaModels.mat(ArenaTerrain.SAND)
	dome.position = Vector3(sh.x, -0.75, sh.y)
	add_child(dome)
	# Une ceinture de sable mouillé, plus large, au ras de l'eau.
	var wet := MeshInstance3D.new()
	wet.mesh = ToyModels.cyl(1.0, 1.15, 0.5, 18)
	wet.material_override = DioramaModels.mat(ArenaTerrain.WET_SAND)
	wet.scale = Vector3(1.0, 1.0 / 0.55, 1.0)
	wet.position.y = -0.05 / 0.55
	dome.add_child(wet)
	var hint := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(sh.z * 2.5, sh.z * 2.5)
	hint.mesh = pm
	var m := ShaderMaterial.new()
	var sd := Shader.new()
	sd.code = SHOAL_HINT_SHADER
	m.shader = sd
	hint.material_override = m
	hint.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hint.position = Vector3(sh.x, 0.06, sh.y)
	add_child(hint)
	_shoals.append([dome, hint])


## Un siphon : un tourbillon (disque en spirale) cerclé de la couleur de sa paire.
func _build_siphon(sp: Vector3, col: Color, pair: int) -> void:
	var disc := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(sp.z * 3.8, sp.z * 3.8)
	disc.mesh = pm
	var m := ShaderMaterial.new()
	var sd := Shader.new()
	sd.code = SIPHON_SHADER
	m.shader = sd
	disc.material_override = m
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	disc.position = Vector3(sp.x, 0.07, sp.y)
	add_child(disc)
	var ring := MeshInstance3D.new()
	ring.mesh = ToyModels.torus(sp.z * 1.85, sp.z * 2.0)
	ring.material_override = Palette.flat(Color(col, 0.6))
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ring.position = Vector3(sp.x, 0.08, sp.y)
	add_child(ring)
	# Un symbole par paire, pour qui ne distingue pas les couleurs : quatre carrés sur
	# l'anneau pour la première paire, quatre ronds pour la seconde.
	for k in 4:
		var mark := MeshInstance3D.new()
		if pair == 0:
			var bm := BoxMesh.new()
			bm.size = Vector3(0.55, 0.12, 0.55)
			mark.mesh = bm
			mark.rotation.y = PI * 0.25
		else:
			mark.mesh = ToyModels.cyl(0.32, 0.32, 0.12, 14)
		mark.material_override = Palette.flat(col.lightened(0.15))
		mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var ang := k * PI * 0.5 + PI * 0.25
		mark.position = Vector3(cos(ang), 0.05, sin(ang)) * sp.z * 1.93
		ring.add_child(mark)
	_siphons.append([disc, ring])


func _build_bollard(p: Vector2) -> void:
	var root := Node3D.new()
	var base_y := PortDressing.QUAY_H if _on_quay(p) else 0.35
	root.position = Vector3(p.x, base_y, p.y)
	add_child(root)
	if base_y < 0.5:
		# En pleine eau : un gros pieu de bois cerclé, la bitte posée dessus.
		DioramaModels.add(root, ToyModels.cyl(0.42, 0.46, 1.4, 10), DioramaModels.mat(DioramaModels.DOCK_WOOD_DARK), Vector3(0, -0.6, 0))
		DioramaModels.add(root, ToyModels.cyl(0.47, 0.47, 0.08, 10), DioramaModels.mat(DioramaModels.IRON), Vector3(0, -0.05, 0))
	var iron := DioramaModels.mat(Color("34363c"))
	DioramaModels.add(root, ToyModels.cyl(0.2, 0.24, 0.55, 10), iron, Vector3(0, 0.3, 0))
	DioramaModels.add(root, ToyModels.cyl(0.32, 0.2, 0.14, 10), iron, Vector3(0, 0.62, 0))
	DioramaModels.add(root, ToyModels.cyl(0.25, 0.32, 0.06, 10), iron, Vector3(0, 0.72, 0))
	# Un tour d'amarre en attente, couleur chanvre : on voit que c'est fait pour s'y attacher.
	var rope := TorusMesh.new()
	rope.inner_radius = 0.2
	rope.outer_radius = 0.3
	DioramaModels.add(root, rope, DioramaModels.mat(ROPE), Vector3(0, 0.22, 0))


# --- Ports de réparation -----------------------------------------------------

func _build_dock(p: Vector2, r: float) -> void:
	var root := Node3D.new()
	root.position = Vector3(p.x, 0.0, p.y)
	add_child(root)
	# L'ouverture du port regarde vers le large (le centre de la carte).
	var open := (-p).normalized() if p.length() > 0.1 else Vector2.RIGHT
	var wood := DioramaModels.mat(DioramaModels.DOCK_WOOD)
	var dark := DioramaModels.mat(DioramaModels.DOCK_WOOD_DARK)
	var posts := 7
	var prev := Vector2.INF
	var front := Vector2(0, -INF)
	for k in posts:
		var ang := open.angle() + deg_to_rad(65.0) + deg_to_rad(230.0) * k / (posts - 1)
		var q := Vector2.from_angle(ang) * (r + 0.35)
		DioramaModels.add(root, ToyModels.cyl(0.16, 0.18, 1.5, 8), dark, Vector3(q.x, 0.3, q.y))
		if q.y > front.y:
			front = q
		if prev != Vector2.INF:
			# Passerelle de planches entre deux pieux, à l'extérieur de l'anneau.
			var mid := (prev + q) * 0.5 * 1.12
			var plank := DioramaModels.add(root, ToyModels.box(Vector3(prev.distance_to(q) + 0.3, 0.1, 0.7)), wood,
				Vector3(mid.x, 0.55, mid.y))
			plank.rotation.y = -(q - prev).angle()
		prev = q
	# Le mât du chantier : un fanion vert à croix blanche, sur le pieu le plus proche de la
	# caméra pour qu'aucun toit ne le cache.
	var back := -open * (r + 0.9)
	var mast := front * 1.08
	DioramaModels.add(root, ToyModels.cyl(0.08, 0.09, 3.6, 6), dark, Vector3(mast.x, 1.8, mast.y))
	var flag := Node3D.new()
	flag.position = Vector3(mast.x, 3.2, mast.y)
	root.add_child(flag)
	DioramaModels.add(flag, ToyModels.box(Vector3(1.1, 0.7, 0.05)), Palette.flat(REPAIR_GREEN), Vector3(0.6, 0, 0))
	DioramaModels.add(flag, ToyModels.box(Vector3(0.7, 0.16, 0.06)), Palette.flat(Color("f4ead2")), Vector3(0.6, 0, 0.05))
	DioramaModels.add(flag, ToyModels.box(Vector3(0.16, 0.5, 0.06)), Palette.flat(Color("f4ead2")), Vector3(0.6, 0, 0.05))
	# Planches et tonneau de goudron sur la passerelle du fond.
	var side := back.orthogonal().normalized()
	var stack := back + side * 1.2
	for n in 3:
		DioramaModels.add(root, ToyModels.box(Vector3(1.3, 0.1, 0.3)), wood, Vector3(stack.x, 0.66 + n * 0.11, stack.y + n * 0.05))
	var keg := DioramaModels.barrel(1.0)
	keg.position = Vector3(back.x - side.x * 1.1, 0.6, back.y - side.y * 1.1)
	root.add_child(keg)
	# L'anneau sur l'eau : la place où l'on se répare.
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = r - 0.12
	tm.outer_radius = r + 0.08
	ring.mesh = tm
	ring.scale = Vector3(1, 0.15, 1)
	ring.position = Vector3(0, 0.05, 0)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(Color("bfe8b0"), 0.4)
	ring.material_override = m
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(ring)
	_rings.append(ring)


# --- Points sensibles du kraken ---------------------------------------------

func _build_lure(p: Vector2) -> void:
	var root := Node3D.new()
	root.position = Vector3(p.x, 0.0, p.y)
	add_child(root)
	var bulb := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.55
	sm.height = 1.0
	bulb.mesh = sm
	bulb.position = Vector3(0.0, 1.3, 0.0)
	var bm := StandardMaterial3D.new()
	bm.emission_enabled = true
	bm.roughness = 0.35
	bulb.material_override = bm
	root.add_child(bulb)
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 1.75
	tm.outer_radius = 1.95
	ring.mesh = tm
	ring.position.y = 0.06
	var rm := StandardMaterial3D.new()
	rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rm.albedo_color = Color(LURE_GOLD, 0.7)
	ring.material_override = rm
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(ring)
	_lures.append([bulb, ring])


## La pastille d'amarrage : la lettre A cerclée, au-dessus de la bitte, toujours face à la caméra.
func _make_moor_badge(p: Vector2) -> Label3D:
	var l := Label3D.new()
	l.text = "A"
	l.font = UiTheme.heavy_font()
	l.font_size = 110
	l.pixel_size = 0.017
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.outline_size = 18
	l.outline_modulate = Color(0.08, 0.06, 0.05, 0.9)
	var y := (PortDressing.QUAY_H if _on_quay(p) else 0.35) + 1.9
	l.position = Vector3(p.x, y, p.y)
	l.set_meta("y0", y)
	l.visible = false
	add_child(l)
	# Un anneau sur l'eau autour de la bitte, à la couleur du joueur, enfant de la pastille
	# (il s'allume et s'éteint avec elle).
	var ring := MeshInstance3D.new()
	ring.name = "Ring"
	var tm := TorusMesh.new()
	tm.inner_radius = 1.0
	tm.outer_radius = 1.15
	ring.mesh = tm
	ring.scale = Vector3(1.0, 0.15, 1.0)
	var rm := StandardMaterial3D.new()
	rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rm.albedo_color = Color(1, 1, 1, 0.75)
	ring.material_override = rm
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ring.top_level = true
	ring.position = Vector3(p.x, y - 1.9 + 0.08, p.y)
	l.add_child(ring)
	return l
