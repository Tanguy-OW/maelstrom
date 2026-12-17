class_name FlameFx
extends RefCounted
## Flammes du jeu : des langues de feu en petites facettes, comme le reste du diorama.
## Un cœur blanc-jaune qui brille (il dépasse le seuil du halo), puis jaune, orange,
## rouge sombre, et une fumée brune qui s'efface. Utilisé par le lance-flammes, le feu
## grégeois, l'huile qui brûle et les navires en feu.

static var _puff_mesh: Mesh
static var _tongue_mesh: Mesh
static var _streak_mesh: Mesh
static var _ramp_hot: Gradient
static var _ramp_body: Gradient


## Matériau des particules : sans ombrage, couleur et transparence venues de la rampe.
static func _mat() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


## Boule à facettes (icosphère grossière) : la flamme reste lisible de loin.
static func puff_mesh() -> Mesh:
	if _puff_mesh == null:
		var s := SphereMesh.new()
		s.radius = 0.32
		s.height = 0.64
		s.radial_segments = 7
		s.rings = 4
		s.material = _mat()
		_puff_mesh = s
	return _puff_mesh


## Trait de feu pour le jet : boule à facettes étirée, alignée sur sa vitesse.
static func streak_mesh() -> Mesh:
	if _streak_mesh == null:
		var s := SphereMesh.new()
		s.radius = 0.26
		s.height = 1.25
		s.radial_segments = 6
		s.rings = 4
		s.material = _mat()
		_streak_mesh = s
	return _streak_mesh


## Langue de feu : pointe en haut, ventre rond en bas.
static func tongue_mesh() -> Mesh:
	if _tongue_mesh == null:
		var c := CylinderMesh.new()
		c.top_radius = 0.0
		c.bottom_radius = 0.26
		c.height = 0.9
		c.radial_segments = 6
		c.rings = 2
		c.material = _mat()
		_tongue_mesh = c
	return _tongue_mesh


## Rampe du corps de la flamme, du plus chaud au plus froid.
static func body_ramp() -> Gradient:
	if _ramp_body == null:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.12, 0.32, 0.55, 0.78, 1.0])
		g.colors = PackedColorArray([
			Color(1.9, 1.45, 0.55, 1.0),
			Color(1.7, 0.85, 0.16, 1.0),
			Color(1.35, 0.4, 0.07, 0.95),
			Color(0.75, 0.14, 0.04, 0.85),
			Color(0.25, 0.1, 0.07, 0.55),
			Color(0.16, 0.13, 0.12, 0.0),
		])
		_ramp_body = g
	return _ramp_body


## Rampe du cœur : très chaud, il s'éteint avant de virer au rouge.
static func hot_ramp() -> Gradient:
	if _ramp_hot == null:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.4, 0.75, 1.0])
		g.colors = PackedColorArray([
			Color(2.3, 2.0, 1.1, 1.0),
			Color(2.1, 1.4, 0.35, 0.95),
			Color(1.7, 0.7, 0.12, 0.6),
			Color(1.2, 0.4, 0.1, 0.0),
		])
		_ramp_hot = g
	return _ramp_hot


static func _grow_curve(start: float, peak: float, end: float) -> Curve:
	var c := Curve.new()
	c.max_value = 3.0
	c.add_point(Vector2(0.0, start))
	c.add_point(Vector2(0.3, peak))
	c.add_point(Vector2(1.0, end))
	return c


static func _base(amount: int, lifetime: float, mesh: Mesh, ramp: Gradient) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = amount
	p.lifetime = lifetime
	p.mesh = mesh
	p.color_ramp = ramp
	p.local_coords = false
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.angle_min = 0.0
	p.angle_max = 360.0
	p.particle_flag_rotate_y = true
	return p


## Jet de lance-flammes le long de +X, sur « length » de long et « width » de large.
## Deux couches : le corps (orange, qui gonfle et vire à la fumée) et le cœur (blanc-jaune).
static func jet(length: float, width: float) -> Node3D:
	var root := Node3D.new()
	var speed := length / 0.42
	var spread := rad_to_deg(atan(width * 0.42 / length))
	var body := _base(90, 0.5, streak_mesh(), body_ramp())
	body.name = "Body"
	body.particle_flag_rotate_y = false
	body.particle_flag_align_y = true
	body.angle_max = 0.0
	body.direction = Vector3(1, 0.06, 0)
	body.spread = spread
	body.flatness = 0.55
	body.initial_velocity_min = speed * 0.85
	body.initial_velocity_max = speed * 1.1
	body.damping_min = speed * 0.6
	body.damping_max = speed * 0.9
	body.gravity = Vector3(0, 2.2, 0)
	body.scale_amount_min = 0.8
	body.scale_amount_max = 1.3
	body.scale_amount_curve = _grow_curve(0.5, 1.7, 2.1)
	body.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	body.emission_sphere_radius = 0.15
	root.add_child(body)
	var core := _base(50, 0.26, streak_mesh(), hot_ramp())
	core.name = "Core"
	core.particle_flag_rotate_y = false
	core.particle_flag_align_y = true
	core.angle_max = 0.0
	core.direction = Vector3(1, 0, 0)
	core.spread = spread * 0.45
	core.initial_velocity_min = speed * 0.9
	core.initial_velocity_max = speed * 1.05
	core.damping_min = speed * 0.5
	core.damping_max = speed * 0.7
	core.scale_amount_min = 0.5
	core.scale_amount_max = 0.8
	core.scale_amount_curve = _grow_curve(0.5, 1.2, 0.6)
	root.add_child(core)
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
	return root


## Brasier posé sur l'eau ou sur un pont : langues qui montent, cœur qui brille, fumée.
## « radius » : rayon de la zone à couvrir.
static func blaze(radius: float, density := 1.0, size := 1.0) -> Node3D:
	var root := Node3D.new()
	var area := maxf(radius * radius, 0.4)
	var body := _base(int(clampf(18.0 * area * density, 10.0, 70.0)), 0.8, tongue_mesh(), body_ramp())
	body.name = "Body"
	body.direction = Vector3(0, 1, 0)
	body.spread = 12.0
	body.initial_velocity_min = 1.4
	body.initial_velocity_max = 2.6
	body.damping_min = 0.8
	body.damping_max = 1.5
	body.gravity = Vector3(0, 0.6, 0)
	body.scale_amount_min = 0.9 * size
	body.scale_amount_max = 1.6 * size
	body.scale_amount_curve = _grow_curve(0.6, 1.4, 0.35)
	body.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	body.emission_sphere_radius = radius
	body.angle_min = 0.0
	body.angle_max = 0.0
	root.add_child(body)
	var core := _base(int(clampf(10.0 * area * density, 6.0, 40.0)), 0.45, tongue_mesh(), hot_ramp())
	core.name = "Core"
	core.direction = Vector3(0, 1, 0)
	core.spread = 8.0
	core.initial_velocity_min = 1.0
	core.initial_velocity_max = 1.8
	core.scale_amount_min = 0.6 * size
	core.scale_amount_max = 1.0 * size
	core.scale_amount_curve = _grow_curve(0.7, 1.1, 0.3)
	core.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	core.emission_sphere_radius = radius * 0.7
	core.angle_min = 0.0
	core.angle_max = 0.0
	root.add_child(core)
	# Fumée brune qui monte au-dessus.
	var smoke := _base(int(clampf(5.0 * area * density, 4.0, 22.0)), 1.8, puff_mesh(), smoke_ramp())
	smoke.name = "Smoke"
	smoke.direction = Vector3(0, 1, 0)
	smoke.spread = 18.0
	smoke.initial_velocity_min = 1.2
	smoke.initial_velocity_max = 1.8
	smoke.gravity = Vector3(0.3, 0.4, 0)
	smoke.scale_amount_min = 0.9
	smoke.scale_amount_max = 1.4
	smoke.scale_amount_curve = _grow_curve(0.5, 1.3, 2.4)
	smoke.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	smoke.emission_sphere_radius = radius * 0.6
	smoke.position.y = 1.0
	root.add_child(smoke)
	return root


static func smoke_ramp() -> Gradient:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.25, 1.0])
	g.colors = PackedColorArray([Color(0.3, 0.22, 0.17, 0.0), Color(0.24, 0.2, 0.18, 0.55), Color(0.4, 0.38, 0.36, 0.0)])
	return g


## Rayon du brasier (à changer quand la zone grandit ou rétrécit).
static func set_blaze_radius(root: Node3D, radius: float) -> void:
	for n in ["Body", "Core", "Smoke"]:
		var p := root.get_node_or_null(n) as CPUParticles3D
		if p != null:
			p.emission_sphere_radius = radius * (1.0 if n == "Body" else 0.7 if n == "Core" else 0.6)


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
		l.light_energy = base * (0.8 + 0.14 * sin(t * 23.0 + seed_value) + 0.08 * sin(t * 37.0 + seed_value * 2.0))


## Allume ou éteint un feu (les particules finissent leur vie en douceur).
static func set_on(root: Node3D, on: bool) -> void:
	for c in root.get_children():
		if c is CPUParticles3D:
			(c as CPUParticles3D).emitting = on
	var l := root.get_node_or_null("Light") as OmniLight3D
	if l != null:
		l.visible = on
