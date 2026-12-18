class_name ShipView
extends Node3D
## Le navire à l'écran : formes simples, couleur du joueur, figure de proue,
## anneau de couleur sur l'eau. Il lit un ShipState et ne décide de rien.
## Repère local : la proue regarde vers +X, bâbord est vers -Z.

var slot: int = 0
var _cfg: GameConfig
var _body: Node3D
var _ring: MeshInstance3D
var _smoke: CPUParticles3D
var _wake: CPUParticles3D
var _bow: CPUParticles3D
var _fire: Node3D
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
## Silhouette vue « à travers » les maisons et les ponts, et nom affiché au départ.
var _ghost: Array[MeshInstance3D] = []
const GHOST_SHADER := preload("res://scripts/view/ghost.gdshader")
const MARK_SHADER := preload("res://scripts/view/ship_mark.gdshader")
const VISUAL_SCALE := 1.15
var _marks: Array[MeshInstance3D] = []
var _ghost_flat: StandardMaterial3D
var _ghost_mat: ShaderMaterial
var _ghost_amount: float = 0.0
var _tag: Label3D
var _tag_time: float = 0.0


func build(p_slot: int, cfg: GameConfig) -> void:
	slot = p_slot
	add_to_group("ships")
	_cfg = cfg
	var col := Palette.color(slot)
	_body = Node3D.new()
	# Un peu plus grand que sa coque de collision : on le lit mieux en vue d'ensemble.
	_body.scale = Vector3.ONE * VISUAL_SCALE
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
	_ring.scale = Vector3(1.08, 0.05, 0.68)
	_ring.position.y = 0.05
	_ring.material_override = Palette.flat(Color(col, 0.85))
	_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_ring)
	_build_ghost(col)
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
	# Incendie à bord quand la coque est presque perdue.
	_fire = FlameFx.ship_fire(0.85)
	var glow := FlameFx.light(3.5, 1.1)
	glow.position = Vector3(0, 1.2, 0)
	_fire.add_child(glow)
	FlameFx.set_on(_fire, false)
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
		_ring.visible = false
		_tag_time = 0.0
		_set_ghost(0.0)
		_tag.visible = false
		_wake.emitting = false
		_bow.emitting = false
		_smoke.emitting = false
		FlameFx.set_on(_fire, false)
		return
	if _sink_time > 0.0:
		_sink_time = 0.0
		_body.position.y = 0.0
	_ring.visible = true
	_update_tag(delta)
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
	_wake.emitting = speed > 1.0
	_bow.emitting = speed > 4.0
	_smoke.emitting = s.hull < _cfg.ship_hull * 0.6
	var burning := s.hull < _cfg.ship_hull * 0.3
	if FlameFx.is_on(_fire) != burning:
		FlameFx.set_on(_fire, burning)
	if burning:
		FlameFx.flicker(_fire, _time, slot)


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
	var soot := Color.WHITE.lerp(Color(0.3, 0.24, 0.21), float(stage) / 4.0 * 0.85)
	for pair in _model.get_meta("soot", []):
		(pair[0] as ShaderMaterial).set_shader_parameter("albedo", (pair[1] as Color) * soot)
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


## Silhouette : la coque et le cercle redessinés par-dessus tout, en couleur du joueur,
## et seulement quand le navire passe derrière une rangée de maisons ou sous un pont.
func _build_ghost(col: Color) -> void:
	# Rendu du navigateur (Compatibilité) : pas de stencil. On dessine alors seulement le
	# cercle, par-dessus tout, tant que le navire est caché.
	if RenderingServer.get_current_rendering_method() == "gl_compatibility":
		var flat := StandardMaterial3D.new()
		flat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		flat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		flat.no_depth_test = true
		flat.render_priority = 20
		flat.albedo_color = Color(col.lightened(0.2), 0.0)
		_ghost_flat = flat
		_add_ghost(_ring, flat)
	else:
		# Test de profondeur inversé : la silhouette ne se dessine que là où quelque chose
		# passe devant le navire ; le stencil évite que le navire se masque lui-même.
		_ghost_mat = ShaderMaterial.new()
		_ghost_mat.shader = GHOST_SHADER
		_ghost_mat.render_priority = 20
		_ghost_mat.set_shader_parameter("col", Color(col.lightened(0.2), 1.0))
		var mark_mat := ShaderMaterial.new()
		mark_mat.shader = MARK_SHADER
		mark_mat.render_priority = 10
		for n in _body.find_children("*", "MeshInstance3D", true, false):
			var src_m := n as MeshInstance3D
			if src_m.mesh == null:
				continue
			var m := MeshInstance3D.new()
			m.mesh = src_m.mesh
			m.material_override = mark_mat
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			m.visible = false
			src_m.add_child(m)
			_marks.append(m)
		var hull := _model.get_node_or_null("Hull") as MeshInstance3D
		if hull != null:
			_add_ghost(hull, _ghost_mat)
		_add_ghost(_ring, _ghost_mat)
	# Le nom du joueur, au-dessus du mât, les premières secondes après l'entrée en jeu.
	_tag = Label3D.new()
	_tag.text = Palette.name_of(slot)
	_tag.font_size = 48
	_tag.pixel_size = 0.034
	_tag.outline_size = 14
	_tag.modulate = col.lightened(0.25)
	_tag.outline_modulate = Color(0.05, 0.04, 0.03, 0.9)
	_tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_tag.no_depth_test = true
	_tag.render_priority = 21
	_tag.position.y = 5.4
	add_child(_tag)


## 0 = navire bien visible, 1 = navire caché : la silhouette apparaît en douceur.
func _add_ghost(src: MeshInstance3D, m: Material) -> void:
	var g := MeshInstance3D.new()
	g.mesh = src.mesh
	g.material_override = m
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.visible = false
	src.add_child(g)
	_ghost.append(g)


func set_hidden_amount(target: float, delta: float) -> void:
	_ghost_amount = move_toward(_ghost_amount, target, delta * 5.0)
	_set_ghost(_ghost_amount)


func _set_ghost(a: float) -> void:
	if _ghost_mat != null:
		_ghost_mat.set_shader_parameter("alpha", 0.7 * a)
	else:
		_ghost_flat.albedo_color.a = 0.8 * a
	for g in _ghost:
		g.visible = a > 0.01
	for m in _marks:
		m.visible = a > 0.01


func _update_tag(delta: float) -> void:
	_tag_time += delta
	var a := clampf(3.5 - _tag_time, 0.0, 1.0)
	_tag.visible = a > 0.0
	_tag.modulate.a = a
	_tag.outline_modulate.a = 0.9 * a
