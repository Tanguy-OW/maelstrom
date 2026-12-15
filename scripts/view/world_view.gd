class_name WorldView
extends Node3D
## Tout ce qui s'affiche dans l'arène. Lit la simulation et ses événements,
## ne modifie jamais l'état du jeu.

const WATER_SHADER := """
shader_type spatial;
uniform vec3 deep : source_color = vec3(0.02, 0.22, 0.33);
uniform vec3 shallow : source_color = vec3(0.07, 0.45, 0.52);
varying vec3 wpos;
void vertex() { wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float a = sin(wpos.x * 0.33 + TIME * 0.7) * 0.5 + 0.5;
	float b = sin(wpos.z * 0.47 - TIME * 0.55 + wpos.x * 0.21) * 0.5 + 0.5;
	float c = sin((wpos.x + wpos.z) * 0.9 + TIME * 1.3) * 0.5 + 0.5;
	float n = a * b;
	vec3 col = mix(deep, shallow, 0.38 + 0.28 * n + 0.06 * c);
	col += vec3(0.16) * smoothstep(0.9, 1.0, n * (0.8 + 0.2 * c));
	ALBEDO = col;
	ROUGHNESS = 0.3;
	SPECULAR = 0.35;
}
"""

var sim: Simulation
var camera: Camera3D
var fx: Fx
var sfx: Sfx
var _ships: Dictionary = {}
var _balls: Dictionary = {}
var _floaters: Dictionary = {}
var _ball_mesh: SphereMesh
var _ball_mat: StandardMaterial3D
var _arena_root: Node3D


func setup(p_sim: Simulation) -> void:
	sim = p_sim
	_build_environment()
	_build_arena()
	fx = Fx.new()
	add_child(fx)
	sfx = Sfx.new()
	add_child(sfx)
	_ball_mesh = SphereMesh.new()
	_ball_mesh.radius = 0.24
	_ball_mesh.height = 0.48
	_ball_mesh.radial_segments = 10
	_ball_mesh.rings = 5
	_ball_mat = Palette.mat(Palette.IRON, 0.4)
	get_viewport().size_changed.connect(_fit_camera)
	_fit_camera()


## Nouvelle simulation (recommencer) : on vide les objets dynamiques.
func reset(p_sim: Simulation) -> void:
	sim = p_sim
	for d in [_ships, _balls, _floaters]:
		for k in d.keys():
			d[k].queue_free()
		d.clear()


func sync(frac: float, delta: float) -> void:
	# Navires
	var seen := {}
	for s in sim.ships:
		seen[s.id] = true
		if not _ships.has(s.id):
			var v := ShipView.new()
			add_child(v)
			v.build(s.slot, sim.cfg)
			_ships[s.id] = v
		(_ships[s.id] as ShipView).sync(s, frac, delta)
	_prune(_ships, seen)
	# Boulets, avec une petite courbe en cloche pour l'effet de tir en cloche.
	seen = {}
	for b in sim.balls:
		seen[b.id] = true
		var mi: MeshInstance3D = _balls.get(b.id, null)
		if mi == null:
			mi = MeshInstance3D.new()
			mi.mesh = _ball_mesh
			mi.material_override = _ball_mat
			add_child(mi)
			_balls[b.id] = mi
		var p := b.prev_pos.lerp(b.pos, frac)
		var t := 1.0 - b.life / b.max_life
		mi.position = Vector3(p.x, 0.65 + 1.4 * 4.0 * t * (1.0 - t), p.y)
	_prune(_balls, seen)
	# Cibles d'entraînement
	for f in sim.floaters:
		var node: Node3D = _floaters.get(f.id, null)
		if node == null:
			node = _make_buoy()
			add_child(node)
			_floaters[f.id] = node
		node.visible = f.active
		var fp := f.prev_pos.lerp(f.pos, frac)
		var bob := sin(Time.get_ticks_msec() * 0.003 + f.id) * 0.06
		node.position = Vector3(fp.x, bob, fp.y)
		var dmg := 1.0 - f.hp / sim.cfg.target_hp
		node.rotation.z = dmg * 0.35


func handle_events(events: Array[Dictionary]) -> void:
	for e in events:
		var p: Vector2 = e.get("pos", Vector2.ZERO)
		match e["type"]:
			"fire":
				fx.muzzle(p, e["dir"])
				sfx.play("cannon", -4.0)
				var shooter := sim.get_ship(e["author"])
				if shooter != null and _ships.has(shooter.id):
					(_ships[shooter.id] as ShipView).kick(e["side"])
			"hit", "hit_target":
				fx.hit(p)
				sfx.play("hit", -3.0)
			"impact":
				fx.impact(p)
				sfx.play("thud", -8.0)
			"splash":
				fx.splash(p, 0.7)
				sfx.play("splash", -14.0)
			"ram":
				fx.splash(p, 1.2)
				fx.hit(p)
				sfx.play("ram", -2.0)
			"bump", "bump_wall":
				fx.splash(p, 0.8)
				sfx.play("thud", -10.0)
			"sunk":
				fx.sink(p)
				sfx.play("sink", 0.0)
			"target_destroyed":
				fx.sink(p)
				sfx.play("hit", 0.0)
			"respawn", "join":
				fx.pop(p, Palette.color(e["target"]))
				sfx.play("pop", -6.0)
			"target_back":
				fx.splash(p, 0.8)


func _prune(d: Dictionary, seen: Dictionary) -> void:
	for k in d.keys():
		if not seen.has(k):
			d[k].queue_free()
			d.erase(k)


# --- Décor -------------------------------------------------------------------

func _build_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("2f4b52")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("cfe6ea")
	env.ambient_light_energy = 0.3
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-58, -32, 0)
	sun.light_energy = 0.85
	sun.light_color = Color("fff3dc")
	sun.shadow_enabled = true
	add_child(sun)
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.near = 1.0
	camera.far = 200.0
	add_child(camera)
	camera.look_at_from_position(Vector3(0, 60.0 * sin(deg_to_rad(60.0)), 60.0 * cos(deg_to_rad(60.0))), Vector3.ZERO)
	camera.current = true


## Cadre toute l'arène, quai compris, en laissant une bande en bas pour les cartouches.
func _fit_camera() -> void:
	var vp := get_viewport().get_visible_rect().size
	if vp.y <= 0.0:
		return
	var aspect := vp.x / vp.y
	var hud_share := 0.16
	var depth_on_screen := (sim.arena.size.y + 5.0) * sin(deg_to_rad(60.0)) + 2.0
	var needed_v := depth_on_screen / (1.0 - hud_share)
	var needed_h := (sim.arena.size.x + 5.0) / aspect
	camera.size = maxf(needed_v, needed_h)
	camera.v_offset = -camera.size * hud_share * 0.5


func _build_arena() -> void:
	_arena_root = Node3D.new()
	add_child(_arena_root)
	var size := sim.arena.size
	# Eau
	var water := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = size + Vector2(30, 30)
	pm.subdivide_width = 1
	pm.subdivide_depth = 1
	water.mesh = pm
	var sm := ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = WATER_SHADER
	sm.shader = sh
	water.material_override = sm
	_arena_root.add_child(water)
	# Quais tout autour
	var t := 14.0
	var hw := size.x * 0.5
	var hh := size.y * 0.5
	var quay := Palette.mat(Palette.STONE)
	var top := Palette.mat(Palette.STONE_TOP)
	for r in [Rect2(-hw - t, -hh - t, size.x + 2 * t, t), Rect2(-hw - t, hh, size.x + 2 * t, t), Rect2(-hw - t, -hh, t, size.y), Rect2(hw, -hh, t, size.y)]:
		_block(r, 1.0, quay, top)
	# Îlots et jetées
	for i in sim.arena.islands.size():
		var rect := sim.arena.islands[i]
		if i < 2:
			_block(rect, 1.4, Palette.mat(Palette.STONE), Palette.mat(Palette.SAND))
			_decorate_island(rect)
		else:
			_block(rect, 0.9, Palette.mat(Palette.WOOD_DARK), Palette.mat(Palette.WOOD))


func _block(r: Rect2, height: float, side_mat: Material, top_mat: Material) -> void:
	var c := r.get_center()
	var body := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(r.size.x, height, r.size.y)
	body.mesh = bm
	body.material_override = side_mat
	body.position = Vector3(c.x, height * 0.5 - 0.3, c.y)
	_arena_root.add_child(body)
	var cap := MeshInstance3D.new()
	var cm := BoxMesh.new()
	cm.size = Vector3(r.size.x - 0.3, 0.12, r.size.y - 0.3)
	cap.mesh = cm
	cap.material_override = top_mat
	cap.position = Vector3(c.x, height - 0.24, c.y)
	_arena_root.add_child(cap)


func _decorate_island(r: Rect2) -> void:
	var c := r.get_center()
	var crate := Palette.mat(Palette.WOOD)
	var offsets: Array[Vector2] = [Vector2(-2.5, -1.0), Vector2(-1.7, -1.3), Vector2(2.6, 1.2), Vector2(1.5, 0.6)]
	for o in offsets:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.8, 0.8, 0.8)
		mi.mesh = bm
		mi.material_override = crate
		mi.position = Vector3(c.x + o.x, 1.5, c.y + o.y)
		mi.rotation.y = o.x * 0.7
		_arena_root.add_child(mi)
	# Une grue tordue, pour le vieux port.
	var pole := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.15
	cyl.bottom_radius = 0.2
	cyl.height = 3.0
	pole.mesh = cyl
	pole.material_override = Palette.mat(Color("6d4a2c"))
	pole.position = Vector3(c.x, 2.6, c.y)
	pole.rotation.z = 0.12
	_arena_root.add_child(pole)
	var arm := MeshInstance3D.new()
	var am := BoxMesh.new()
	am.size = Vector3(3.2, 0.2, 0.2)
	arm.mesh = am
	arm.material_override = Palette.mat(Color("6d4a2c"))
	arm.position = Vector3(c.x + 1.2, 4.0, c.y)
	_arena_root.add_child(arm)


func _make_buoy() -> Node3D:
	var root := Node3D.new()
	var base := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.55
	cm.bottom_radius = 0.85
	cm.height = 0.9
	base.mesh = cm
	base.material_override = Palette.mat(Color("f2efe6"))
	base.position.y = 0.3
	root.add_child(base)
	var band := MeshInstance3D.new()
	var bm := CylinderMesh.new()
	bm.top_radius = 0.62
	bm.bottom_radius = 0.72
	bm.height = 0.3
	band.mesh = bm
	band.material_override = Palette.mat(Color("d9534f"))
	band.position.y = 0.35
	root.add_child(band)
	var mast := MeshInstance3D.new()
	var mm := CylinderMesh.new()
	mm.top_radius = 0.05
	mm.bottom_radius = 0.05
	mm.height = 1.2
	mast.mesh = mm
	mast.material_override = Palette.mat(Palette.IRON)
	mast.position.y = 1.3
	root.add_child(mast)
	var flag := MeshInstance3D.new()
	var fm := BoxMesh.new()
	fm.size = Vector3(0.5, 0.35, 0.04)
	flag.mesh = fm
	flag.material_override = Palette.mat(Color("d9534f"))
	flag.position = Vector3(0.27, 1.7, 0)
	root.add_child(flag)
	return root
