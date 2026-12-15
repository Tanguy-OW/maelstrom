class_name WorldView
extends Node3D
## Tout ce qui s'affiche dans l'arène. Lit la simulation et ses événements,
## ne modifie jamais l'état du jeu.

const WATER_SHADER := """
shader_type spatial;
uniform vec3 deep : source_color = vec3(0.02, 0.24, 0.36);
uniform vec3 mid : source_color = vec3(0.05, 0.42, 0.52);
uniform vec3 shallow : source_color = vec3(0.16, 0.56, 0.58);
uniform sampler2D shore : filter_linear, repeat_disable;
uniform vec4 shore_rect;
uniform float shore_range = 6.0;
varying vec3 wpos;
void vertex() { wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 suv = (wpos.xz - shore_rect.xy) / shore_rect.zw;
	float d = texture(shore, suv).r * shore_range;
	float a = sin(wpos.x * 0.33 + TIME * 0.7) * 0.5 + 0.5;
	float b = sin(wpos.z * 0.47 - TIME * 0.55 + wpos.x * 0.21) * 0.5 + 0.5;
	float c = sin((wpos.x - wpos.z) * 0.9 + TIME * 1.3) * 0.5 + 0.5;
	float n = a * b;
	vec3 col = mix(deep, mid, 0.45 + 0.4 * n + 0.08 * c);
	// Hauts-fonds clairs le long des côtes.
	float near_k = 1.0 - smoothstep(0.0, 2.6, d);
	col = mix(col, shallow, near_k * near_k * 0.55);
	// Écume : un liseré au ras de la côte et des vaguelettes qui s'en éloignent.
	float edge = 1.0 - smoothstep(0.02, 0.32, d);
	float rip = smoothstep(0.7, 1.0, sin(d * 6.0 - TIME * 2.0 + n * 2.0) * 0.5 + 0.5) * (1.0 - smoothstep(0.3, 1.6, d));
	// Reflets au large.
	float glint = smoothstep(0.92, 1.0, n * (0.8 + 0.2 * c)) * (1.0 - near_k);
	col = mix(col, vec3(0.97, 0.98, 1.0), clamp(edge * 0.8 + rip * 0.25 + glint * 0.25, 0.0, 1.0));
	ALBEDO = col;
	ROUGHNESS = 0.25;
	SPECULAR = 0.4;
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
const CAMERA_PITCH := 50.0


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
	env.background_color = Color("2b3f45")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("d8ecf0")
	env.ambient_light_energy = 0.28
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 0.95
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -38, 0)
	sun.light_energy = 0.72
	sun.light_color = Color("fff3dc")
	sun.shadow_enabled = true
	sun.shadow_opacity = 0.75
	sun.directional_shadow_max_distance = 120.0
	add_child(sun)
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.near = 1.0
	camera.far = 200.0
	add_child(camera)
	camera.look_at_from_position(Vector3(0, 60.0 * sin(deg_to_rad(CAMERA_PITCH)), 60.0 * cos(deg_to_rad(CAMERA_PITCH))), Vector3.ZERO)
	camera.current = true


## Cadre toute l'arène, quai compris, en laissant une bande en bas pour les cartouches.
func _fit_camera() -> void:
	var vp := get_viewport().get_visible_rect().size
	if vp.y <= 0.0:
		return
	var aspect := vp.x / vp.y
	var hud_share := 0.16
	var top_share := 0.06
	# Profondeur visible : le bassin, plus les remparts du fort au nord.
	var depth_on_screen := (sim.arena.size.y + 6.0) * sin(deg_to_rad(CAMERA_PITCH)) + 4.0
	var needed_v := depth_on_screen / (1.0 - hud_share - top_share)
	var needed_h := (sim.arena.size.x + 5.0) / aspect
	camera.size = maxf(needed_v, needed_h)
	camera.v_offset = -camera.size * (hud_share - top_share) * 0.5 - 1.2


func _build_arena() -> void:
	_arena_root = Node3D.new()
	add_child(_arena_root)
	var size := sim.arena.size
	var water := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = size + Vector2(40, 40)
	water.mesh = pm
	var sm := ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = WATER_SHADER
	sm.shader = sh
	var field := ArenaDressing.shore_field(sim.arena)
	var area: Rect2 = field[1]
	sm.set_shader_parameter("shore", field[0])
	sm.set_shader_parameter("shore_rect", Vector4(area.position.x, area.position.y, area.size.x, area.size.y))
	sm.set_shader_parameter("shore_range", ArenaDressing.SHORE_RANGE)
	water.material_override = sm
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_arena_root.add_child(water)
	ArenaDressing.build(_arena_root, sim.arena)


func _make_buoy() -> Node3D:
	var root := Node3D.new()
	var crate := Kenney.instance("crate")
	crate.scale = Vector3.ONE * 1.35
	crate.position.y = -0.25
	root.add_child(crate)
	return root
