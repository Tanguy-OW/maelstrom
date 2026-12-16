class_name ShipView
extends Node3D
## Le navire à l'écran : formes simples, couleur du joueur, figure de proue,
## arcs de tir sur l'eau. Il lit un ShipState et ne décide de rien.
## Repère local : la proue regarde vers +X, bâbord est vers -Z.

const ARC_DEPTH := 3.2

var slot: int = 0
var _cfg: GameConfig
var _body: Node3D
var _ring: MeshInstance3D
var _arc_left: MeshInstance3D
var _arc_right: MeshInstance3D
var _arc_mat_left: StandardMaterial3D
var _arc_mat_right: StandardMaterial3D
var _smoke: CPUParticles3D
var _wake: CPUParticles3D
var _bow: CPUParticles3D
var _fire: CPUParticles3D
var _sail: Node3D
var _pennant: Node3D
var _fill: float = 0.0
var _model: Node3D
var _stage: int = -1
var _sag: float = 0.0
var _pitch: float = 0.0
var _prev_speed: float = 0.0
var _roll: float = 0.0
var _kick: float = 0.0
var _sink_time: float = 0.0
var _time: float = 0.0


func build(p_slot: int, cfg: GameConfig) -> void:
	slot = p_slot
	_cfg = cfg
	var col := Palette.color(slot)
	_body = Node3D.new()
	add_child(_body)
	# Navire-jouet du joueur (voir la planche de style), avec son capitaine à la barre.
	var model := ToyModels.ship(slot)
	_body.add_child(model)
	_model = model
	_sail = model.get_node_or_null("Sail")
	_pennant = model.get_node_or_null("Pennant")
	var cap := ToyModels.captain(slot)
	cap.position = Vector3(-1.05, 0.84, 0)
	cap.scale = Vector3.ONE * 1.15
	_body.add_child(cap)
	# Emblème en laiton au sommet du grand mât : la forme du joueur, visible de dessus.
	var mark := _figurehead(slot)
	mark.position = Vector3(0.15, 3.6, 0.0)
	mark.scale = Vector3.ONE * 1.5
	_body.add_child(mark)
	# Anneau de couleur sur l'eau : on retrouve son navire d'un coup d'œil.
	_ring = MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 2.05
	torus.outer_radius = 2.4
	torus.rings = 32
	_ring.mesh = torus
	_ring.scale = Vector3(1.0, 0.05, 0.62)
	_ring.position.y = 0.05
	_ring.material_override = Palette.flat(Color(col, 0.85))
	_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_ring)
	# Arcs de tir.
	_arc_mat_left = Palette.flat(Color(col, 0.45))
	_arc_mat_right = Palette.flat(Color(col, 0.45))
	_arc_left = _arc(-1.0, _arc_mat_left)
	_arc_right = _arc(1.0, _arc_mat_right)
	add_child(_arc_left)
	add_child(_arc_right)
	_wake = _make_wake()
	add_child(_wake)
	_bow = _make_wake()
	_bow.position = Vector3(1.9, 0.05, 0)
	_bow.amount = 40
	_bow.lifetime = 0.8
	_bow.direction = Vector3(-0.3, 0, 1)
	_bow.spread = 180.0
	_bow.initial_velocity_min = 0.8
	_bow.initial_velocity_max = 1.6
	add_child(_bow)
	_fire = _make_smoke()
	_fire.position = Vector3(0.4, 0.9, 0.2)
	var fire_ramp := Gradient.new()
	fire_ramp.set_color(0, Color(1.0, 0.85, 0.3, 0.95))
	fire_ramp.add_point(0.35, Color(1.0, 0.4, 0.1, 0.85))
	fire_ramp.set_color(fire_ramp.get_point_count() - 1, Color(0.2, 0.2, 0.2, 0.0))
	_fire.color_ramp = fire_ramp
	_fire.lifetime = 0.7
	_fire.amount = 30
	_body.add_child(_fire)
	_smoke = _make_smoke()
	_body.add_child(_smoke)


func sync(s: ShipState, frac: float, delta: float) -> void:
	_time += delta
	var p := s.prev_pos.lerp(s.pos, frac)
	var h := lerp_angle(s.prev_heading, s.heading, frac)
	position = Vector3(p.x, 0.0, p.y)
	rotation.y = -h
	if not s.alive:
		_sink_time += delta
		_body.position.y = -_sink_time * 1.4
		# Le navire pique du nez et se couche avant de disparaître.
		_body.rotation.z = minf(_sink_time * 0.9, 1.1)
		_body.rotation.x = minf(_sink_time * 0.5, 0.6)
		_body.visible = _sink_time < 2.4
		_arc_left.visible = false
		_arc_right.visible = false
		_ring.visible = false
		_wake.emitting = false
		_bow.emitting = false
		_smoke.emitting = false
		_fire.emitting = false
		return
	if _sink_time > 0.0:
		_sink_time = 0.0
		_body.position.y = 0.0
	_ring.visible = true
	var speed := s.vel.length()
	var k := clampf(speed / _cfg.ship_max_speed, 0.0, 1.0)
	# Gîte : on penche vers l'extérieur du virage, d'autant plus qu'on va vite ;
	# plus le recul des canons.
	var turn := wrapf(s.heading - s.prev_heading, -PI, PI) * 60.0
	_roll = lerpf(_roll, clampf(turn * 0.14 * (0.35 + 0.65 * k), -0.28, 0.28), 0.1)
	_kick = lerpf(_kick, 0.0, 0.12)
	# Tangage : la proue se lève quand on accélère, plonge quand on freine.
	var accel := (speed - _prev_speed) / maxf(delta, 0.001)
	_prev_speed = speed
	_pitch = lerpf(_pitch, clampf(accel * 0.012, -0.09, 0.09), 0.08)
	_body.rotation.x = _roll + _kick + sin(_time * 1.7 + slot) * 0.035
	_body.rotation.z = _pitch + sin(_time * 1.3 + slot * 2.0) * 0.025
	# Plus il est abîmé, plus il s'enfonce et donne de la bande.
	var dmg := clampf(1.0 - s.hull / _cfg.ship_hull, 0.0, 1.0)
	_sag = lerpf(_sag, dmg, 0.05)
	_body.rotation.x += _sag * 0.1 * (1.0 if slot % 2 == 0 else -1.0)
	_body.position.y = sin(_time * 2.1 + slot) * 0.04 - _sag * 0.22
	_show_damage(dmg)
	_animate_rigging(k, turn)
	# Clignote pendant la protection de départ.
	_body.visible = s.invuln <= 0.0 or fmod(_time, 0.2) < 0.13
	_update_arc(_arc_left, _arc_mat_left, 1.0 - s.cd_left / _cfg.cannon_cooldown)
	_update_arc(_arc_right, _arc_mat_right, 1.0 - s.cd_right / _cfg.cannon_cooldown)
	_wake.emitting = speed > 1.0
	_bow.emitting = speed > 4.0
	_smoke.emitting = s.hull < _cfg.ship_hull * 0.6
	_fire.emitting = s.hull < _cfg.ship_hull * 0.3


## Paliers de dégâts visibles sur la maquette : brèches, pont brûlé, voile déchirée.
func _show_damage(dmg: float) -> void:
	var stage := int(floor(dmg * 5.0 + 0.0001))
	stage = clampi(stage, 0, 4)
	if stage == _stage or _model == null:
		return
	_stage = stage
	for i in 4:
		var n := _model.get_node_or_null("Dmg%d" % (i + 1))
		if n:
			n.visible = stage > i
	# La coque noircit, palier après palier (suie, brûlures).
	var hull_mi := _model.get_node_or_null("Hull") as MeshInstance3D
	if hull_mi and hull_mi.material_override is ShaderMaterial:
		var soot := Color.WHITE.lerp(Color(0.3, 0.24, 0.21), float(stage) / 4.0 * 0.85)
		(hull_mi.material_override as ShaderMaterial).set_shader_parameter("albedo", soot)
	if _sail:
		# Gréement en vrac : la voile pend de travers aux derniers paliers.
		_sail.rotation.x = [0.0, 0.0, 0.0, 0.16, 0.3][stage]
	if _sail and _sail.has_meta("tears"):
		var tears: Array = _sail.get_meta("tears")
		(_sail as MeshInstance3D).mesh = tears[clampi(stage - 1, 0, 3)] if stage > 0 else tears[0]


## Voile gonflée selon la vitesse, fanion qui flotte vers l'arrière (ou pend à l'arrêt).
func _animate_rigging(k: float, turn: float) -> void:
	_fill = lerpf(_fill, k, 0.06)
	if _sail:
		# À l'arrêt la toile est presque plate et frissonne ; lancée, elle se bombe.
		var flap := sin(_time * 7.0 + slot) * 0.08 * (1.0 - _fill)
		_sail.scale.x = 0.2 + _fill * 1.1 + flap
		# Les vergues s'orientent un peu dans le virage.
		_sail.rotation.y = lerpf(_sail.rotation.y, clampf(-turn * 0.06, -0.3, 0.3), 0.08)
	if _pennant:
		var wave := sin(_time * (4.0 + 8.0 * _fill) + slot * 1.7)
		_pennant.rotation.z = (1.0 - _fill) * 1.15 + wave * 0.05
		_pennant.rotation.y = wave * (0.12 + 0.22 * _fill) + clampf(turn * 0.12, -0.5, 0.5)
		_pennant.rotation.x = sin(_time * 5.3 + slot) * 0.15 * _fill


## side = -1 bâbord, 1 tribord : petit coup de roulis quand on tire.
func kick(side: int) -> void:
	_kick = 0.12 * float(side)


func _update_arc(arc: MeshInstance3D, m: StandardMaterial3D, progress: float) -> void:
	arc.visible = true
	progress = clampf(progress, 0.0, 1.0)
	var ready := progress >= 1.0
	arc.scale = Vector3(1.0, 1.0, maxf(0.08, progress))
	var c := Palette.color(slot)
	if ready:
		m.albedo_color = Color(c.lightened(0.2), 0.42 + 0.1 * sin(_time * 5.0))
	else:
		m.albedo_color = Color(c, 0.16)


func _arc(side: float, m: StandardMaterial3D) -> MeshInstance3D:
	# Trapèze posé sur l'eau, de la coque vers le large. scale.z = progression de la recharge.
	var mi := MeshInstance3D.new()
	mi.mesh = _scaled_arc(side, 1.25, 1.55)
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = Vector3(0, 0.06, side * (_cfg.ship_radius + 0.25))
	return mi


func _scaled_arc(side: float, near: float, far: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var z1 := side * ARC_DEPTH
	var verts: Array[Vector3] = [Vector3(-near, 0, 0), Vector3(near, 0, 0), Vector3(far, 0, z1), Vector3(-near, 0, 0), Vector3(far, 0, z1), Vector3(-far, 0, z1)]
	for v in verts:
		st.set_normal(Vector3.UP)
		st.add_vertex(v)
	return st.commit()


func _figurehead(p_slot: int) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	match p_slot:
		0:
			var m := SphereMesh.new()
			m.radius = 0.28
			m.height = 0.56
			mi.mesh = m
		1:
			var m := CylinderMesh.new()
			m.top_radius = 0.0
			m.bottom_radius = 0.3
			m.height = 0.7
			mi.mesh = m
			mi.rotation.z = -PI * 0.5
		2:
			var m := BoxMesh.new()
			m.size = Vector3(0.45, 0.45, 0.45)
			mi.mesh = m
			mi.rotation.y = PI * 0.25
		_:
			var m := TorusMesh.new()
			m.inner_radius = 0.14
			m.outer_radius = 0.32
			mi.mesh = m
			mi.rotation.z = PI * 0.5
	mi.material_override = ToyModels.paint(ToyModels.BRASS)
	return mi


func _box(parent: Node3D, size: Vector3, pos: Vector3, m: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = m
	mi.position = pos
	parent.add_child(mi)
	return mi


func _make_wake() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = 90
	p.lifetime = 1.8
	p.local_coords = false
	p.position = Vector3(-2.0, 0.05, 0)
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.55
	p.direction = Vector3(-1, 0, 0)
	p.spread = 35.0
	p.initial_velocity_min = 0.4
	p.initial_velocity_max = 1.2
	p.gravity = Vector3.ZERO
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.2
	var curve := Curve.new()
	curve.add_point(Vector2(0, 0.8))
	curve.add_point(Vector2(1, 2.4))
	p.scale_amount_curve = curve
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1, 1, 1, 0.9))
	ramp.set_color(1, Color(1, 1, 1, 0.0))
	p.color_ramp = ramp
	var mesh := SphereMesh.new()
	mesh.radius = 0.24
	mesh.height = 0.08
	mesh.radial_segments = 10
	mesh.rings = 2
	var m := Palette.flat(Color.WHITE)
	m.vertex_color_use_as_albedo = true
	mesh.material = m
	p.mesh = mesh
	p.emitting = false
	return p


func _make_smoke() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = 24
	p.lifetime = 1.6
	p.local_coords = false
	p.position = Vector3(-0.6, 0.8, 0)
	p.direction = Vector3(0, 1, 0)
	p.spread = 20.0
	p.initial_velocity_min = 0.8
	p.initial_velocity_max = 1.4
	p.gravity = Vector3(0, 0.3, 0)
	p.scale_amount_min = 0.5
	p.scale_amount_max = 0.9
	var curve := Curve.new()
	curve.add_point(Vector2(0, 0.5))
	curve.add_point(Vector2(1, 1.8))
	p.scale_amount_curve = curve
	var ramp := Gradient.new()
	ramp.set_color(0, Color(0.25, 0.25, 0.25, 0.7))
	ramp.set_color(1, Color(0.5, 0.5, 0.5, 0.0))
	p.color_ramp = ramp
	var mesh := SphereMesh.new()
	mesh.radius = 0.3
	mesh.height = 0.6
	mesh.radial_segments = 8
	mesh.rings = 4
	var m := Palette.flat(Color.WHITE)
	m.vertex_color_use_as_albedo = true
	mesh.material = m
	p.mesh = mesh
	p.emitting = false
	return p
