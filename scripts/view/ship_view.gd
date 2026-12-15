class_name ShipView
extends Node3D
## Le navire à l'écran : formes simples, couleur du joueur, figure de proue,
## arcs de tir sur l'eau. Il lit un ShipState et ne décide de rien.
## Repère local : la proue regarde vers +X, bâbord est vers -Z.

const ARC_DEPTH := 3.2
const MODEL_SCALE := Vector3(0.43, 0.44, 0.37)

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
	# Navire du pack Kenney, proue tournée vers +X, voiles aux couleurs du joueur.
	var model := Kenney.instance("ship-medium")
	model.rotation.y = PI * 0.5
	model.scale = MODEL_SCALE
	model.position.y = -0.25
	Kenney.tint_sails(model, col)
	_body.add_child(model)
	# Marque de laiton en haut du mât : la forme du joueur, visible de dessus.
	var mark := _figurehead(slot)
	mark.position = Vector3(0.0, 4.6, 0.0)
	mark.scale = Vector3.ONE * 1.9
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
	# Roulis : on penche vers l'extérieur du virage, plus le recul des canons.
	var turn := wrapf(s.heading - s.prev_heading, -PI, PI) * 60.0
	_roll = lerpf(_roll, clampf(turn * 0.1, -0.22, 0.22), 0.12)
	_kick = lerpf(_kick, 0.0, 0.12)
	_body.rotation.x = _roll + _kick + sin(_time * 1.7 + slot) * 0.035
	_body.rotation.z = sin(_time * 1.3 + slot * 2.0) * 0.025
	_body.position.y = sin(_time * 2.1 + slot) * 0.04
	# Clignote pendant la protection de départ.
	_body.visible = s.invuln <= 0.0 or fmod(_time, 0.2) < 0.13
	_update_arc(_arc_left, _arc_mat_left, 1.0 - s.cd_left / _cfg.cannon_cooldown)
	_update_arc(_arc_right, _arc_mat_right, 1.0 - s.cd_right / _cfg.cannon_cooldown)
	var speed := s.vel.length()
	_wake.emitting = speed > 1.0
	_bow.emitting = speed > 4.0
	_smoke.emitting = s.hull < _cfg.ship_hull * 0.6
	_fire.emitting = s.hull < _cfg.ship_hull * 0.3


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
	mi.material_override = Palette.mat(Palette.BRASS, 0.35)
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
