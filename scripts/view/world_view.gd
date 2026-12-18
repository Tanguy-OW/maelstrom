class_name WorldView
extends Node3D
## Tout ce qui s'affiche dans l'arène. Lit la simulation et ses événements,
## ne modifie jamais l'état du jeu.

const WATER_SHADER := """
shader_type spatial;
render_mode specular_schlick_ggx;
uniform vec3 deep : source_color = vec3(0.01, 0.17, 0.27);
uniform vec3 mid : source_color = vec3(0.016, 0.27, 0.36);
uniform vec3 lagoon : source_color = vec3(0.03, 0.45, 0.47);
uniform vec3 sand_floor : source_color = vec3(0.52, 0.62, 0.52);
uniform sampler2D shore : filter_linear, repeat_disable;
uniform vec4 shore_rect;
uniform float shore_range = 6.0;
varying vec3 wpos;

uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
// Bruit lu dans une texture précalculée : léger, même sur une petite machine.
float fbm(vec2 p) { return texture(noise_tex, p * 0.12).r; }
float noise(vec2 p) { return texture(noise_tex, p * 0.31 + vec2(0.37, 0.71)).r; }

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = wpos.xz;
	vec2 suv = (p - shore_rect.xy) / shore_rect.zw;
	float d = texture(shore, suv).r * shore_range;
	// Grandes nappes de couleur qui dérivent lentement.
	float big = fbm(p * 0.07 + vec2(TIME * 0.015, -TIME * 0.01));
	vec3 col = mix(deep, mid, smoothstep(0.25, 0.75, big));
	// Lagon turquoise près des côtes, fond de sable au ras du rivage.
	float lag = 1.0 - smoothstep(0.0, 3.5, d + (big - 0.5) * 1.5);
	col = mix(col, lagoon, lag * 0.55);
	col = mix(col, sand_floor, (1.0 - smoothstep(0.0, 0.9, d)) * 0.4);
	// Petites vagues stylisées : des crêtes claires qui avancent.
	vec2 q = p * vec2(0.55, 0.9) + vec2(TIME * 0.35, TIME * 0.12);
	float w = fbm(q + fbm(p * 0.2 + TIME * 0.05) * 1.2);
	float crest = smoothstep(0.7, 0.74, w) * (1.0 - smoothstep(0.74, 0.8, w));
	col = mix(col, vec3(0.62, 0.74, 0.76), crest * 0.06 * (1.0 - lag * 0.8));
	// Écume irrégulière autour des côtes, qui respire.
	float foam_n = fbm(p * 0.9 + vec2(TIME * 0.2, TIME * 0.13));
	float foam_line = 1.0 - smoothstep(0.0, 0.12 + foam_n * 0.3 + 0.06 * sin(TIME * 1.6 + foam_n * 6.0), d);
	float foam_bits = smoothstep(0.7, 0.76, foam_n) * (1.0 - smoothstep(0.2, 0.8 + foam_n * 0.5, d));
	float foam = clamp(foam_line + foam_bits * 0.2, 0.0, 1.0);
	col = mix(col, vec3(0.957, 0.98, 0.988), foam * 0.9);
	// Reflets du soleil, scintillants.
	float sp = noise(p * 3.0 + vec2(TIME * 0.9, TIME * 0.4)) * noise(p * 2.3 - vec2(TIME * 0.6, 0.0));
	col += vec3(1.0, 0.96, 0.85) * smoothstep(0.6, 0.8, sp) * 0.07 * (1.0 - lag);
	ALBEDO = col;
	ROUGHNESS = 0.35;
	SPECULAR = 0.3;
	// Relief des vagues dans la lumière.
	float e = 0.15;
	float hx = fbm(q + vec2(e, 0.0)) - w;
	float hz = fbm(q + vec2(0.0, e)) - w;
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(vec3(-hx * 0.9, 1.0, -hz * 0.9)), 0.0)).xyz);
}
"""

var sim: Simulation
var camera: Camera3D
var fx: Fx
var sfx: Sfx
var _ships: Dictionary = {}
var _balls: Dictionary = {}
var _floaters: Dictionary = {}
var _sea: SeaFeatures
var _ball_mesh: SphereMesh
var _ball_mat: Material
var _arena_root: Node3D
var weapons: WeaponsView
const CAMERA_PITCH := 53.0
const CAM_FOV := 32.0
const CAM_DIST := 60.0
const HUD_SHARE := 0.105
const TOP_SHARE := 0.09
## Caméra vivante : largeur de vue minimale (en unités) et marge autour des joueurs.
const CAM_MIN_WIDTH := 64.0
const CAM_MARGIN := 7.0
var _full_size: float = 0.0
var _cam_size: float = 0.0
var _cam_center: Vector2 = Vector2.ZERO
var _cam_ready: bool = false
var _sun: DirectionalLight3D
var _env: Environment
var _sky_mat: ProceduralSkyMaterial
var _water_mat: ShaderMaterial
var _arena_name: String = ""


func setup(p_sim: Simulation) -> void:
	sim = p_sim
	_build_environment()
	_build_arena()
	fx = Fx.new()
	add_child(fx)
	sfx = Sfx.new()
	add_child(sfx)
	weapons = WeaponsView.new()
	add_child(weapons)
	weapons.reset(sim)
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
	# Autre carte : on refait le décor et le cadrage.
	if sim.arena.name != _arena_name:
		_arena_root.queue_free()
		_build_arena()
		_cam_ready = false
		_fit_camera()
	weapons.reset(sim)
	_sea._sim = sim
	for d in [_ships, _balls, _floaters]:
		for k in d.keys():
			d[k].queue_free()
		d.clear()


var _base_h_offset: float = 0.0
var _shake_time: float = 0.0


func _process(delta: float) -> void:
	if fx == null or camera == null:
		return
	# Secousse de caméra : courte, qui s'éteint vite.
	_shake_time += delta
	fx.shake = maxf(0.0, fx.shake - delta * 2.5)
	var k := fx.shake * fx.shake
	_follow(delta)
	camera.h_offset = _base_h_offset + sin(_shake_time * 47.0) * k * 0.5
	camera.rotation.z = sin(_shake_time * 39.0) * k * 0.012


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
		var sv := _ships[s.id] as ShipView
		sv.sync(s, frac, delta)
		if s.alive:
			var p := s.prev_pos.lerp(s.pos, frac)
			sv.set_hidden_amount(1.0 if _hidden_from_camera(p) else 0.0, delta)
	_prune(_ships, seen)
	_sync_drawbridges()
	# Boulets, avec une petite courbe en cloche pour l'effet de tir en cloche.
	seen = {}
	for b in sim.balls:
		seen[b.id] = true
		var mi: MeshInstance3D = _balls.get(b.id, null)
		if mi == null:
			mi = MeshInstance3D.new()
			mi.mesh = _ball_mesh
			mi.material_override = _ball_mat
			if b.kind == "rame":
				# Boulet ramé : deux boulets reliés par une chaîne, qui tournoient.
				mi.position = Vector3.ZERO
				var twin := MeshInstance3D.new()
				twin.mesh = _ball_mesh
				twin.material_override = _ball_mat
				twin.position = Vector3(1.4, 0, 0)
				mi.add_child(twin)
				var link := MeshInstance3D.new()
				link.mesh = ToyModels.cyl(0.09, 0.09, 1.4, 6)
				link.material_override = DioramaModels.mat(Color("e0b24a"))
				link.position = Vector3(0.7, 0, 0)
				link.rotation.z = PI * 0.5
				mi.add_child(link)
			elif b.kind == "couleuvrine":
				# Couleuvrine : un boulet deux fois plus gros.
				mi.scale = Vector3.ONE * 2.1
			elif b.kind == "javelot":
				# Javelot : une hampe de bois et une pointe de fer, dans l'axe du tir.
				mi.mesh = null
				var shaft := MeshInstance3D.new()
				shaft.mesh = ToyModels.cyl(0.05, 0.05, 1.5, 5)
				shaft.material_override = DioramaModels.mat(Color("c79a5b"))
				shaft.rotation.z = PI * 0.5
				mi.add_child(shaft)
				var tip := MeshInstance3D.new()
				tip.mesh = ToyModels.cyl(0.0, 0.12, 0.35, 6)
				tip.material_override = _ball_mat
				tip.position = Vector3(0.9, 0, 0)
				tip.rotation.z = -PI * 0.5
				mi.add_child(tip)
				mi.rotation.y = -b.vel.angle()
			add_child(mi)
			_balls[b.id] = mi
		var p := b.prev_pos.lerp(b.pos, frac)
		var t := 1.0 - b.life / b.max_life
		var arc := 0.4 if b.kind == "javelot" else 1.4
		mi.position = Vector3(p.x, 0.65 + arc * 4.0 * t * (1.0 - t), p.y)
		if b.kind == "rame":
			mi.rotation.y = Time.get_ticks_msec() * 0.025
	_prune(_balls, seen)
	# Barils de poudre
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
		node.rotation.z = sin(Time.get_ticks_msec() * 0.002 + f.id * 1.7) * 0.06
		# Mèche allumée : l'étincelle grossit et clignote, le baril tremble.
		var spark: Node3D = node.get_node("Spark")
		var danger: MeshInstance3D = node.get_node("Danger")
		spark.visible = f.fuse >= 0.0
		danger.visible = spark.visible
		if spark.visible:
			# Mèche : l'étincelle clignote de plus en plus vite, le baril tremble, et un cercle
			# rouge montre jusqu'où l'explosion portera, de plus en plus net.
			var left := clampf(f.fuse / sim.cfg.barrel_fuse, 0.0, 1.0)
			var rate := lerpf(0.06, 0.02, left)
			var flick := 0.8 + 0.6 * absf(sin(Time.get_ticks_msec() * rate + f.id))
			spark.scale = Vector3.ONE * flick
			node.rotation.x = sin(Time.get_ticks_msec() * 0.07) * lerpf(0.16, 0.05, left)
			var r := sim.cfg.barrel_blast
			danger.scale = Vector3(r, 1.0, r)
			var dm: StandardMaterial3D = danger.material_override
			dm.albedo_color = Color(0.85, 0.18, 0.1, lerpf(0.9, 0.35, left) * (0.75 + 0.25 * flick))
			# Le disque rouge s'étend du baril jusqu'au cercle : quand il le touche, ça saute.
			var fill: MeshInstance3D = node.get_node("DangerFill")
			fill.visible = true
			var fr := r * (1.0 - left)
			fill.scale = Vector3(fr, 1.0, fr)
		else:
			node.get_node("DangerFill").visible = false
	weapons.sync(frac, delta)


func handle_events(events: Array[Dictionary]) -> void:
	for e in events:
		var p: Vector2 = e.get("pos", Vector2.ZERO)
		match e["type"]:
			"fire":
				fx.muzzle(p, e["dir"])
				if e.get("weapon", "") == "couleuvrine":
					fx.muzzle(p, e["dir"] * 1.3)
					fx.splash(p, 0.9)
					sfx.play("cannon", 1.0)
				else:
					sfx.play("cannon", -4.0)
				var shooter := sim.get_ship(e["author"])
				if shooter != null and _ships.has(shooter.id):
					(_ships[shooter.id] as ShipView).kick(e["side"])
			"hit", "hit_target":
				fx.hit(p)
				if e.get("weapon", "") == "couleuvrine":
					fx.hit(p)
					fx.splash(p, 1.4)
					sfx.play("ram", 0.0)
				elif e.get("weapon", "") == "rame":
					fx.splash(p, 1.1)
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
			"respawn", "join":
				fx.pop(p, Palette.color(e["target"]))
				sfx.play("pop", -6.0)
			"target_back", "supply_back":
				fx.splash(p, 0.8)
			"mine_drop":
				fx.splash(p, 0.6)
				sfx.play("splash", -10.0)
			"mine_gone":
				fx.splash(p, 0.5)
			"mine_blast":
				fx.sink(p)
				sfx.play("sink", -2.0)
			"pickup":
				fx.pop(p, WeaponsView.CRATE_COLORS.get(e["kind"], Color.WHITE))
				sfx.play("pop", -4.0)
			"spent":
				sfx.play("thud", -14.0)
			"oil_drop":
				fx.splash(p, 0.5)
				sfx.play("splash", -12.0)
			"oil_fire":
				fx.hit(p)
				sfx.play("cannon", -10.0)
			"slip":
				fx.splash(p, 0.6)
			"stun":
				fx.pop(p, Color("ffe35a"))
				sfx.play("pop", -8.0)
			"lob":
				sfx.play("thud", -8.0)
			"sulfur":
				fx.pop(p, Color("e8d23a"))
				sfx.play("thud", -4.0)
			"bait_land":
				fx.splash(p, 0.5)
				sfx.play("splash", -10.0)
			"kraken_strike":
				weapons.strike(p)
				fx.splash(p, 1.3)
				sfx.play("ram", 0.0)
			"hook":
				fx.splash(p, 0.7)
				sfx.play("thud", -6.0)
			"mortar":
				fx.muzzle(p, (e["to"] - p).normalized())
				sfx.play("cannon", -2.0)
			"barrel_blast":
				fx.sink(p)
				fx.hit(p)
				fx.splash(p, 1.8)
				sfx.play("sink", 0.0)
				sfx.play("ram", -4.0)
			"barrel_lit":
				sfx.play("pop", -6.0)
			"moor":
				fx.splash(p, 0.5)
				sfx.play("thud", -10.0)
			"repair":
				fx.pop(p, SeaFeatures.REPAIR_GREEN.lightened(0.3))
			"kraken_warn":
				fx.splash(p, 1.0)
				sfx.play("splash", -4.0)
			"siphon":
				fx.splash(p, 1.2)
				fx.splash(e["to"], 1.2)
				sfx.play("splash", -3.0)
			"kraken_lure":
				fx.pop(p + Vector2(0, 0), SeaFeatures.LURE_GOLD)
				sfx.play("thud", -4.0)
			"mortar_blast":
				fx.sink(p)
				sfx.play("sink", -3.0)
			"hook_miss":
				fx.splash(p, 0.5)
				sfx.play("splash", -12.0)
			"gate":
				fx.pop(p, Palette.color(e["author"]))
				sfx.play("pop", -8.0)
			"lap":
				fx.pop(p, Palette.color(e["author"]))
				fx.splash(p, 1.2)
				sfx.play("pop", -2.0)
			"flag_take":
				fx.pop(p, Palette.TEAM_MAIN[e["target"]])
				sfx.play("pop", -2.0)
			"capture":
				fx.pop(p, Palette.color(e["author"]))
				fx.splash(p, 1.5)
				sfx.play("cannon", -2.0)
			"bridge_warn":
				sfx.play("bell", -6.0)
			"bridge_down", "bridge_up":
				sfx.play("creak", -4.0)
			"flag_drop":
				fx.splash(p, 1.0)
				sfx.play("splash", -6.0)
			"flag_return":
				fx.pop(p, Palette.TEAM_MAIN[e["target"]])
				sfx.play("pop", -6.0)
			"countdown":
				sfx.play("thud", -2.0 if e["target"] == 0 else -8.0)


func _prune(d: Dictionary, seen: Dictionary) -> void:
	for k in d.keys():
		if not seen.has(k):
			d[k].queue_free()
			d.erase(k)


# --- Décor -------------------------------------------------------------------

func _build_environment() -> void:
	# Lumière de fin d'après-midi : soleil chaud et rasant, ombres bleutées.
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("33454a")
	# Lumière du ciel : ombres bleu-violet, jamais grises ni noires.
	var sky_mat := ProceduralSkyMaterial.new()
	_sky_mat = sky_mat
	_env = env
	sky_mat.sky_top_color = Color("7ec8e3")
	sky_mat.sky_horizon_color = Color("a9d6e5")
	sky_mat.ground_horizon_color = Color("3d6470")
	sky_mat.ground_bottom_color = Color("2b4c59")
	var sky := Sky.new()
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.55
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 0.85
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.05
	env.adjustment_contrast = 1.08
	# Rendu complet (ordinateur) : ombre douce dans les creux, halo des explosions.
	# La version web, en rendu léger, ignore ces réglages sans erreur.
	env.ssao_enabled = true
	env.ssao_radius = 1.4
	env.ssao_intensity = 2.2
	env.ssao_power = 1.6
	env.ssao_detail = 0.6
	env.ssao_light_affect = 0.15
	# Lueur franche mais douce : seuls les éclats vraiment lumineux (étincelles,
	# éclairs de canon) rayonnent ; les gerbes d'eau n'éblouissent pas.
	env.glow_enabled = true
	env.glow_intensity = 0.7
	env.glow_strength = 1.0
	env.glow_bloom = 0.0
	env.glow_hdr_threshold = 1.0
	env.glow_hdr_scale = 1.8
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.set_glow_level(1, 1.0)
	env.set_glow_level(3, 0.6)
	env.set_glow_level(5, 0.25)
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	_sun = sun
	sun.rotation_degrees = Vector3(-56, -45, 0)
	sun.light_energy = 1.2
	sun.light_color = Color("fff2d6")
	sun.shadow_enabled = true
	sun.shadow_opacity = 0.8
	sun.shadow_blur = 0.8
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 130.0
	add_child(sun)
	camera = Camera3D.new()
	# Perspective à objectif serré : effet maquette, sans déformation.
	camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	camera.fov = CAM_FOV
	camera.near = 2.0
	camera.far = 400.0
	add_child(camera)
	camera.look_at_from_position(Vector3(0, 60.0 * sin(deg_to_rad(CAMERA_PITCH)), 60.0 * cos(deg_to_rad(CAMERA_PITCH))), Vector3.ZERO)
	camera.current = true
	# Effet maquette : flou léger vers le haut et le bas de l'écran, comme une photo de miniature.
	var attrs := CameraAttributesPractical.new()
	attrs.dof_blur_far_enabled = true
	attrs.dof_blur_far_distance = CAM_DIST + 6.0
	attrs.dof_blur_far_transition = 12.0
	attrs.dof_blur_near_enabled = true
	attrs.dof_blur_near_distance = CAM_DIST - 9.0
	attrs.dof_blur_near_transition = 8.0
	attrs.dof_blur_amount = 0.1
	camera.attributes = attrs


## Cadre toute l'arène, quai compris, en laissant une bande en bas pour les cartouches.
## Gros plan (captures) : centre la caméra sur un point du bassin.
var _focus_size: float = 0.0
var _focus_point: Vector2 = Vector2.ZERO


func focus_on(p: Vector2, view_size: float) -> void:
	_focus_point = p
	_focus_size = view_size
	_fit_camera()


func _fit_camera() -> void:
	if _focus_size > 0.0:
		_cam_center = _focus_point
		_cam_size = _focus_size
		_full_size = _focus_size
		_place_camera()
		camera.v_offset = 0.0
		return
	var vp := get_viewport().get_visible_rect().size
	if vp.y <= 0.0:
		return
	var aspect := vp.x / vp.y
	# Vue d'ensemble : le bassin au plus près, la terre ne sert que de bordure.
	var depth_on_screen := (sim.arena.size.y + 3.0) * sin(deg_to_rad(CAMERA_PITCH)) + 3.0
	var needed_v := depth_on_screen / (1.0 - HUD_SHARE - TOP_SHARE)
	var needed_h := (sim.arena.size.x + 2.0) / aspect
	_full_size = maxf(needed_v, needed_h)
	if not _cam_ready:
		_cam_size = _full_size
		_cam_center = Vector2.ZERO
		_cam_ready = true
	_place_camera()


## Caméra vivante : elle cadre les navires en jeu, se rapproche quand ils se regroupent
## et recule quand ils s'écartent, sans jamais sortir de la vue d'ensemble.
func _follow(delta: float) -> void:
	if _focus_size > 0.0 or not _cam_ready or sim == null:
		return
	var vp := get_viewport().get_visible_rect().size
	if vp.y <= 0.0:
		return
	var aspect := vp.x / vp.y
	var want_size := _full_size
	var want_center := Vector2.ZERO
	var box := Rect2()
	var n := 0
	for s in sim.ships:
		box = Rect2(s.pos, Vector2.ZERO) if n == 0 else box.expand(s.pos)
		n += 1
	if n > 0:
		box = box.grow(CAM_MARGIN)
		var ground_share := (1.0 - HUD_SHARE - TOP_SHARE) / sin(deg_to_rad(CAMERA_PITCH))
		var size_w := maxf(box.size.x, CAM_MIN_WIDTH) / aspect
		var size_d := box.size.y / ground_share
		want_size = clampf(maxf(size_w, size_d), 0.0, _full_size)
		# Le centre reste dans la vue d'ensemble : on ne montre jamais au-delà.
		var full_half := Vector2(_full_size * aspect, _full_size * ground_share) * 0.5
		var half := Vector2(want_size * aspect, want_size * ground_share) * 0.5
		var lim := full_half - half
		var c := box.get_center()
		want_center = Vector2(clampf(c.x, -lim.x, lim.x), clampf(c.y, -lim.y, lim.y))
	var k := 1.0 - exp(-delta * 1.6)
	_cam_size = lerpf(_cam_size, want_size, k)
	_cam_center = _cam_center.lerp(want_center, k)
	_place_camera()


func _place_camera() -> void:
	# On raisonne en « hauteur de vue » (comme une caméra orthogonale), convertie en distance.
	var dist := _cam_size * 0.5 / tan(deg_to_rad(CAM_FOV) * 0.5)
	var target := Vector3(_cam_center.x, 0.0, _cam_center.y)
	var up := Vector3(0, dist * sin(deg_to_rad(CAMERA_PITCH)), dist * cos(deg_to_rad(CAMERA_PITCH)))
	camera.look_at_from_position(target + up, target)
	camera.size = _cam_size
	camera.v_offset = -_cam_size * (HUD_SHARE - TOP_SHARE) * 0.5 - 0.6 * _cam_size / maxf(_full_size, 1.0)
	# Flou maquette calé sur la distance de la caméra.
	var attrs := camera.attributes as CameraAttributesPractical
	if attrs != null:
		var k := dist / CAM_DIST
		attrs.dof_blur_far_distance = dist + 7.0 * k
		attrs.dof_blur_far_transition = 14.0 * k
		attrs.dof_blur_near_distance = maxf(dist - 10.0 * k, 1.0)
		attrs.dof_blur_near_transition = 8.0 * k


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
	var nt := NoiseTexture2D.new()
	var fnl := FastNoiseLite.new()
	fnl.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	fnl.frequency = 0.012
	fnl.fractal_octaves = 4
	nt.noise = fnl
	nt.width = 256
	nt.height = 256
	nt.seamless = true
	nt.generate_mipmaps = true
	nt.normalize = true
	sm.set_shader_parameter("noise_tex", nt)
	water.material_override = sm
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_arena_root.add_child(water)
	_water_mat = sm
	_arena_name = sim.arena.name
	ArenaDressing.build(_arena_root, sim.arena)
	_sea = SeaFeatures.new()
	_arena_root.add_child(_sea)
	_sea.setup(sim)
	_apply_theme()


## Les ponts-levis suivent la simulation ; leurs lanternes rouges clignotent pendant
## l'avertissement et la manœuvre.
func _sync_drawbridges() -> void:
	if sim.arena.drawbridges.is_empty():
		return
	var alarm := sim.drawbridge_phase in ["warn", "lowering", "raising"]
	var blink := alarm and fmod(_shake_time, 0.6) < 0.32
	for n in get_tree().get_nodes_in_group("drawbridge"):
		PortModels.set_drawbridge(n as Node3D, sim.drawbridge_lift, blink, sim.drawbridge_down)


## Le navire en p est-il caché par un pâté de maisons ou un pont ? La caméra regarde
## vers le nord (−Z) avec une plongée fixe : ce qui masque un navire se trouve juste au sud.
func _hidden_from_camera(p: Vector2) -> bool:
	var arena := sim.arena
	for t: float in [0.4, 1.2, 2.0, 2.8]:
		var q := p + Vector2(0.0, t)
		if arena.theme == "port":
			for i in arena.islands.size():
				var kind := arena.rect_kinds[i]
				if (kind == "pate" or kind == "douane") and arena.islands[i].has_point(q):
					return true
		if t <= 2.0:
			var spans: Array[PackedVector2Array] = arena.bridges.duplicate()
			if sim.drawbridge_lift < 0.9:
				spans.append_array(arena.drawbridges)
			for b in spans:
				if q.distance_to(Geometry2D.get_closest_point_to_segment(q, b[0], b[1])) < 1.3:
					return true
	return false


## Lumière et couleur de l'eau propres à chaque carte. Le Port de contrebande est pris
## à l'heure dorée : soleil bas et chaud, ciel ambré, eau de port vert sombre.
func _apply_theme() -> void:
	var port := sim.arena.theme == "port"
	_sun.rotation_degrees = Vector3(-42, -58, 0) if port else Vector3(-56, -45, 0)
	_sun.light_color = Color("ffe3bd") if port else Color("fff2d6")
	_sun.light_energy = 1.15 if port else 1.2
	_sky_mat.sky_top_color = Color("8fb4c9") if port else Color("7ec8e3")
	_sky_mat.sky_horizon_color = Color("e8c49a") if port else Color("a9d6e5")
	_sky_mat.ground_horizon_color = Color("5a5248") if port else Color("3d6470")
	_sky_mat.ground_bottom_color = Color("3a3a3a") if port else Color("2b4c59")
	_env.ambient_light_energy = 0.5 if port else 0.55
	if port:
		_water_mat.set_shader_parameter("deep", Color(0.03, 0.2, 0.23))
		_water_mat.set_shader_parameter("mid", Color(0.05, 0.29, 0.3))
		_water_mat.set_shader_parameter("lagoon", Color(0.09, 0.38, 0.36))
		_water_mat.set_shader_parameter("sand_floor", Color(0.36, 0.4, 0.34))


func _make_buoy() -> Node3D:
	var root := Node3D.new()
	# Baril de poudre : bois sombre, cerclage rouge, mèche sur le couvercle.
	var keg := DioramaModels.barrel(2.5)
	keg.position.y = -0.15
	root.add_child(keg)
	DioramaModels.add(root, ToyModels.cyl(0.79, 0.79, 0.16, 12), DioramaModels.mat(Color("b23a28")), Vector3(0, 0.6, 0))
	DioramaModels.add(root, ToyModels.cyl(0.05, 0.05, 0.36, 5), DioramaModels.mat(Color("efe0bd")), Vector3(0.18, 1.45, 0))
	var spark := Node3D.new()
	spark.name = "Spark"
	spark.position = Vector3(0.18, 1.68, 0)
	var glow := DioramaModels.add(spark, ToyModels.sph(0.16, 8), Palette.flat(Color(1.0, 0.75, 0.25)))
	glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var halo := DioramaModels.add(spark, ToyModels.sph(0.3, 8), Palette.flat(Color(1.0, 0.45, 0.1, 0.45)))
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	spark.visible = false
	root.add_child(spark)
	# Le cercle de danger, posé sur l'eau (rayon 1, mis à l'échelle de l'explosion).
	var danger := MeshInstance3D.new()
	danger.name = "Danger"
	var tm := TorusMesh.new()
	tm.inner_radius = 0.94
	tm.outer_radius = 1.0
	danger.mesh = tm
	danger.position.y = 0.08
	var dm := StandardMaterial3D.new()
	dm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	danger.material_override = dm
	danger.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	danger.visible = false
	root.add_child(danger)
	var fill := MeshInstance3D.new()
	fill.name = "DangerFill"
	var cm := CylinderMesh.new()
	cm.top_radius = 1.0
	cm.bottom_radius = 1.0
	cm.height = 0.01
	cm.radial_segments = 32
	fill.mesh = cm
	fill.position.y = 0.06
	var fm := StandardMaterial3D.new()
	fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	fm.albedo_color = Color(0.85, 0.15, 0.08, 0.28)
	fill.material_override = fm
	fill.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fill.visible = false
	root.add_child(fill)
	return root
