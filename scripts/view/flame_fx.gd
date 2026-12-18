class_name FlameFx
extends RefCounted
## Flammes du jeu, en aplats de dessin animé comme le reste du diorama : des langues de feu
## à trois tons (cœur blanc-jaune qui brille, orange, bord rouge) qui ondulent et se
## déchirent en montant, une fumée sombre et cotonneuse, des étincelles. Le dessin est
## fait par flame.gdshader ; ici on règle les émetteurs. Utilisé par le lance-flammes,
## le feu grégeois, l'huile qui brûle et les navires en feu.

const FLAME_SHADER := preload("res://scripts/view/flame.gdshader")
const POOL_SHADER := preload("res://scripts/view/fire_pool.gdshader")
const SHEET_SHADER := preload("res://scripts/view/flame_sheet.gdshader")
const GLOW_SHADER := preload("res://scripts/view/fire_glow.gdshader")

static var _noise: NoiseTexture2D
static var _meshes: Dictionary = {}


## Bruit partagé par tous les feux (bords qui ondulent, fissures de braise).
static func noise() -> NoiseTexture2D:
	if _noise == null:
		var fn := FastNoiseLite.new()
		fn.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		fn.frequency = 0.035
		fn.fractal_octaves = 3
		_noise = NoiseTexture2D.new()
		_noise.width = 128
		_noise.height = 128
		_noise.seamless = true
		_noise.noise = fn
	return _noise


## Carré face à la caméra, avec son dessin : 0 langue, 1 boule de feu, 2 fumée, 3 étincelle.
static func _quad(shape: int) -> Mesh:
	if _meshes.has(shape):
		return _meshes[shape]
	var q := QuadMesh.new()
	match shape:
		0:
			q.size = Vector2(1.0, 1.3)
			q.center_offset = Vector3(0, 0.5, 0)
		1:
			q.size = Vector2(0.85, 0.85)
		2:
			q.size = Vector2(1.1, 1.1)
		_:
			q.size = Vector2(0.13, 0.13)
	var m := ShaderMaterial.new()
	m.shader = FLAME_SHADER
	m.set_shader_parameter("noise_tex", noise())
	m.set_shader_parameter("shape", shape)
	m.render_priority = 2 if shape == 2 else 3
	q.material = m
	_meshes[shape] = q
	return q


## Opacité au fil de la vie : apparaît vite, tient, s'efface.
static func _fade(in_t: float, out_t: float, peak := 1.0) -> Gradient:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, in_t, out_t, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, 0.0), Color(1, 1, 1, peak), Color(1, 1, 1, peak), Color(1, 1, 1, 0.0)])
	return g


static func smoke_ramp() -> Gradient:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.15, 0.6, 1.0])
	g.colors = PackedColorArray([
		Color(0.15, 0.12, 0.11, 0.0),
		Color(0.1, 0.085, 0.08, 0.9),
		Color(0.16, 0.15, 0.145, 0.72),
		Color(0.34, 0.32, 0.31, 0.0),
	])
	return g


static func _grow_curve(start: float, peak: float, end: float, at := 0.3) -> Curve:
	var c := Curve.new()
	c.max_value = 4.0
	c.add_point(Vector2(0.0, start))
	c.add_point(Vector2(at, peak))
	c.add_point(Vector2(1.0, end))
	return c


static func _base(amount: int, lifetime: float, shape: int, ramp: Gradient) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = amount
	p.lifetime = lifetime
	p.mesh = _quad(shape)
	p.color_ramp = ramp
	p.local_coords = false
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.randomness = 0.6
	return p


## Jet de lance-flammes le long de +X, sur « length » de long et « width » de large :
## boules de feu qui gonflent et noircissent au bout, cœur brillant, étincelles.
static func jet(length: float, width: float) -> Node3D:
	var root := Node3D.new()
	var speed := length / 0.42
	var spread := rad_to_deg(atan(width * 0.42 / length))
	var body := _base(64, 0.6, 1, _fade(0.04, 0.72))
	body.name = "Body"
	body.direction = Vector3(1, 0.06, 0)
	body.spread = spread
	body.flatness = 0.5
	body.initial_velocity_min = speed * 0.85
	body.initial_velocity_max = speed * 1.1
	body.damping_min = speed * 0.6
	body.damping_max = speed * 0.9
	body.gravity = Vector3(0, 2.6, 0)
	body.scale_amount_min = 0.6
	body.scale_amount_max = 1.6
	body.scale_amount_curve = _grow_curve(0.22, 1.1, 2.7, 0.4)
	body.tangential_accel_min = -6.0
	body.tangential_accel_max = 6.0
	body.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	body.emission_sphere_radius = 0.12
	root.add_child(body)
	var core := _base(24, 0.24, 1, _fade(0.05, 0.6))
	core.name = "Core"
	core.direction = Vector3(1, 0, 0)
	core.spread = spread * 0.4
	core.initial_velocity_min = speed * 0.9
	core.initial_velocity_max = speed * 1.05
	core.damping_min = speed * 0.5
	core.damping_max = speed * 0.7
	core.scale_amount_min = 0.35
	core.scale_amount_max = 0.6
	core.scale_amount_curve = _grow_curve(0.35, 0.9, 1.1)
	root.add_child(core)
	var sparks := _sparks(16, 0.15, 1.0)
	sparks.direction = Vector3(1, 0.4, 0)
	sparks.spread = spread * 1.5
	sparks.initial_velocity_min = speed * 0.5
	sparks.initial_velocity_max = speed * 0.9
	sparks.damping_min = speed * 0.4
	sparks.damping_max = speed * 0.6
	root.add_child(sparks)
	# Bouche de la buse, qui rougeoie.
	var nozzle := MeshInstance3D.new()
	nozzle.mesh = ToyModels.cyl(0.14, 0.2, 0.36, 8)
	nozzle.material_override = DioramaModels.mat(Palette.IRON)
	nozzle.rotation.z = -PI * 0.5
	nozzle.position = Vector3(-0.1, 0, 0)
	root.add_child(nozzle)
	var glow := MeshInstance3D.new()
	glow.name = "Glow"
	glow.mesh = ToyModels.sph(0.16, 8)
	glow.material_override = Palette.flat(Color(2.4, 1.6, 0.6))
	glow.position = Vector3(0.1, 0, 0)
	glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(glow)
	root.add_child(light(4.5, 2.2))
	for k in [0.25, 0.6]:
		var halo := _glow(width * 2.2 + 1.2, 0.35, k * 7.0)
		halo.position = Vector3(length * k, 0.2, 0)
		root.add_child(halo)
	return root


## Grande flamme continue (dessinée par flame_sheet.gdshader), pied à l'origine.
static func _sheet(seed_value: float, w: float, h: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(w, h)
	q.center_offset = Vector3(0, h * 0.5, 0)
	mi.mesh = q
	var m := ShaderMaterial.new()
	m.shader = SHEET_SHADER
	m.set_shader_parameter("noise_tex", noise())
	m.set_shader_parameter("seed", seed_value)
	m.set_shader_parameter("speed", 0.9 + fmod(seed_value * 0.37, 0.4))
	m.render_priority = 3
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


## Halo lumineux doux, ajouté à l'image (diamètre « d »).
static func _glow(d: float, power: float, seed_value: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = "Halo"
	var q := QuadMesh.new()
	q.size = Vector2(d, d)
	mi.mesh = q
	var m := ShaderMaterial.new()
	m.shader = GLOW_SHADER
	m.set_shader_parameter("power", power)
	m.set_shader_parameter("seed", seed_value)
	m.render_priority = 4
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


## Étincelles qui montent en tournoyant.
static func _sparks(amount: int, radius: float, size: float) -> CPUParticles3D:
	var s := _base(amount, 1.3, 3, _fade(0.05, 0.55))
	s.name = "Sparks"
	s.direction = Vector3(0, 1, 0)
	s.spread = 35.0
	s.initial_velocity_min = 1.6
	s.initial_velocity_max = 3.4
	s.damping_min = 0.8
	s.damping_max = 1.6
	s.gravity = Vector3(0.4, 0.6, 0)
	s.tangential_accel_min = -2.0
	s.tangential_accel_max = 2.0
	s.scale_amount_min = 0.7 * size
	s.scale_amount_max = 1.4 * size
	s.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	s.emission_sphere_radius = radius
	return s


## Brasier posé sur l'eau ou sur un pont : grandes langues lentes, petites langues vives,
## étincelles et (si « smoke ») une colonne de fumée. « radius » : rayon de la zone.
static func blaze(radius: float, density := 1.0, size := 1.0, smoke := true) -> Node3D:
	var root := Node3D.new()
	var area := maxf(radius * radius, 0.35)
	# Grandes flammes : une au centre, les autres en couronne, de tailles différentes.
	var sheets := Node3D.new()
	sheets.name = "Sheets"
	sheets.set_meta("r0", radius)
	root.add_child(sheets)
	var n := clampi(int(round(radius * 3.2 * sqrt(density))), 1, 6)
	for i in n:
		var a := TAU * float(i) / maxf(n - 1, 1) + radius * 3.1
		var ring := 0.0 if i == 0 else radius * (0.55 + 0.25 * fmod(i * 0.618, 1.0))
		var big := (1.0 if i == 0 else 0.7 + 0.25 * fmod(i * 0.381, 1.0)) * size
		var sh := _sheet(float(i) * 1.7 + radius * 5.0, 1.4 * big, 2.0 * big)
		sh.position = Vector3(cos(a) * ring, 0.0, sin(a) * ring)
		sheets.add_child(sh)
	var halo := _glow(radius * 3.2 + 2.2 * size, 0.55, radius * 9.0)
	halo.position.y = 0.7 * size
	root.add_child(halo)
	var body := _base(int(clampf(7.0 * area * density, 4.0, 24.0)), 0.85, 0, _fade(0.08, 0.7))
	body.name = "Body"
	body.direction = Vector3(0, 1, 0)
	body.spread = 8.0
	body.initial_velocity_min = 0.3
	body.initial_velocity_max = 0.8
	body.gravity = Vector3(0, 0.4, 0)
	body.scale_amount_min = 1.0 * size
	body.scale_amount_max = 1.7 * size
	body.scale_amount_curve = _grow_curve(0.35, 1.0, 0.45, 0.35)
	body.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	body.emission_sphere_radius = radius
	root.add_child(body)
	var lick := _base(int(clampf(7.0 * area * density, 4.0, 24.0)), 0.5, 0, _fade(0.08, 0.6))
	lick.name = "Lick"
	lick.direction = Vector3(0, 1, 0)
	lick.spread = 15.0
	lick.initial_velocity_min = 1.0
	lick.initial_velocity_max = 1.8
	lick.scale_amount_min = 0.55 * size
	lick.scale_amount_max = 0.9 * size
	lick.scale_amount_curve = _grow_curve(0.4, 1.0, 0.3)
	lick.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	lick.emission_sphere_radius = radius * 0.8
	root.add_child(lick)
	root.add_child(_sparks(int(clampf(6.0 * area * density, 4.0, 24.0)), radius * 0.7, size))
	if smoke:
		root.add_child(_smoke(area * density, radius * 0.6, size))
	return root


## Fumée sombre qui monte, gonfle et traîne derrière ce qui bouge.
static func _smoke(amount_k: float, radius: float, size: float) -> CPUParticles3D:
	var sm := _base(int(clampf(4.0 * amount_k, 4.0, 16.0)), 2.2, 2, smoke_ramp())
	sm.name = "Smoke"
	sm.direction = Vector3(0, 1, 0)
	sm.spread = 14.0
	sm.initial_velocity_min = 1.3
	sm.initial_velocity_max = 2.0
	sm.damping_min = 0.3
	sm.damping_max = 0.6
	sm.gravity = Vector3(0.35, 0.3, 0.1)
	sm.scale_amount_min = 0.75 * size
	sm.scale_amount_max = 1.15 * size
	sm.scale_amount_curve = _grow_curve(0.4, 1.3, 2.4)
	sm.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	sm.emission_sphere_radius = radius
	sm.position.y = 0.9 * size
	return sm


## Navire en feu : trois foyers répartis sur le pont (château arrière, flanc, avant),
## une colonne de fumée et des étincelles. Repère du navire : proue vers +X.
static func ship_fire(size := 1.0) -> Node3D:
	var root := Node3D.new()
	var spots := [Vector3(-1.0, 0.9, 0.3), Vector3(-0.1, 0.55, -0.45), Vector3(0.95, 0.7, 0.25)]
	for i in spots.size():
		var b := blaze(0.22 * size, 1.4, 0.8 * size, false)
		b.name = "Spot%d" % i
		b.position = spots[i]
		root.add_child(b)
	var sm := _smoke(2.5 * size, 0.4 * size, 0.85 * size)
	sm.position = Vector3(-0.3, 1.9, 0)
	root.add_child(sm)
	return root


## Nappe de feu sur l'eau : disque carbonisé à fissures de braise et halo orange (rayon 1).
static func pool(seed_value: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(2.6, 2.6)
	q.orientation = PlaneMesh.FACE_Y
	mi.mesh = q
	var m := ShaderMaterial.new()
	m.shader = POOL_SHADER
	m.set_shader_parameter("noise_tex", noise())
	m.set_shader_parameter("seed", seed_value)
	m.render_priority = 1
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


## Rayon du brasier (à changer quand la zone grandit ou rétrécit).
static func set_blaze_radius(root: Node3D, radius: float) -> void:
	var sheets := root.get_node_or_null("Sheets") as Node3D
	if sheets != null:
		var k := clampf(radius / maxf(sheets.get_meta("r0", radius), 0.01), 0.3, 1.6)
		sheets.scale = Vector3.ONE * k
		var halo := root.get_node_or_null("Halo") as Node3D
		if halo != null:
			halo.scale = Vector3.ONE * k
	var k := {"Body": 1.0, "Lick": 0.8, "Sparks": 0.7, "Smoke": 0.6}
	for n in k:
		var p := root.get_node_or_null(n) as CPUParticles3D
		if p != null:
			p.emission_sphere_radius = radius * k[n]


## Lumière orange qui vacille, pour que le feu éclaire l'eau et les coques autour.
static func light(range_m: float, energy: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.name = "Light"
	l.light_color = Color(1.0, 0.55, 0.2)
	l.light_energy = energy
	l.omni_range = range_m
	l.omni_attenuation = 1.4
	l.shadow_enabled = false
	l.position = Vector3(0.6, 0.8, 0)
	l.set_meta("base", energy)
	return l


## À appeler à chaque image : la lumière vacille.
static func flicker(root: Node3D, t: float, seed_value: float) -> void:
	var l := root.get_node_or_null("Light") as OmniLight3D
	if l != null:
		var base: float = l.get_meta("base")
		l.light_energy = base * (0.78 + 0.16 * sin(t * 23.0 + seed_value) + 0.1 * sin(t * 37.0 + seed_value * 2.0))


## Allume ou éteint un feu (les particules finissent leur vie en douceur).
static func set_on(root: Node3D, on: bool) -> void:
	root.set_meta("on", on)
	for c in root.find_children("*", "CPUParticles3D", true, false):
		(c as CPUParticles3D).emitting = on
	# Les grandes flammes et les halos s'allument et s'éteignent d'un coup.
	for n in ["Sheets*", "Halo*"]:
		for c in root.find_children(n, "Node3D", true, false):
			(c as Node3D).visible = on
	var l := root.get_node_or_null("Light") as OmniLight3D
	if l != null:
		l.visible = on


static func is_on(root: Node3D) -> bool:
	return root.get_meta("on", true)
