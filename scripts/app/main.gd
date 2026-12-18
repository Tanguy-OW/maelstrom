extends Node
## Point d'entrée. Fait tourner la simulation à pas fixe (60 ticks/s), relie
## les manettes, l'affichage, l'interface et la pause.
##
## Options de lancement (après « -- ») :
##   --demo            quatre navires pilotés automatiquement
##   --capture=FICHIER capture d'écran PNG après --frames images, puis quitte
##   --sans-bots       personne ne prend les places libres
##   --arena=NOM       "kraken" (par défaut), "port", "maree" ou "bassin"
##   --chrono=S        durée de la manche en secondes (essais)
##   --mode=NOM        "ffa", "equipes", "colline", "course" ou "drapeau" : lance directement la manche, sans menu
##   --frames=N        nombre d'images avant la capture (300 par défaut)
##   --clip=N          au lieu d'une image : N images successives (FICHIER-0001.png…), pour une vidéo

const CONFIG_PATH := "res://resources/game_config.tres"
const SEED := 20261215

var cfg: GameConfig
var sim: Simulation
var router: InputRouter
var view: WorldView
var hud: Hud
var _sans_hud := false  ## --sans-hud : capture du décor seul (maquettes d'interface).
var paused: bool = false

var _demo: DemoDriver = null
var _capture_path: String = ""
var _capture_frames: int = 300
## Places tenues par l'ordinateur : slot -> BotPilot.
var _bots: Dictionary = {}
var _with_bots: bool = true
## Arène jouée : "kraken" (Baie du Kraken, par défaut) ou "bassin" (Bassin d'essai).
var _arena_id: String = "kraken"
## Pour les essais : passe une fois à la carte suivante dans le menu (--changer-carte).
var _toggle_once: bool = false
## Pour les captures : une scène de démonstration des flammes (--vitrine-feu).
var _vitrine_feu: bool = false
## Pour les captures : un grappin lancé toutes les 3 s au milieu du Bassin (--vitrine-grappin).
var _vitrine_grappin: bool = false
## Pour les captures : une couleuvrine et des boulets ramés tirés toutes les 3 s (--vitrine-canons).
var _vitrine_canons: bool = false
## Pour les captures : montrer aussi aux bots la pastille d'amarrage (--pastilles-bots).
var _pastilles_bots: bool = false
var _clip: int = 0
var _clip_done: int = 0
var _frame_count: int = 0
## Gros plan pour les captures : x, y du bassin et taille de la vue (0 = vue normale).
var _focus: Vector3 = Vector3.ZERO
var _window_size: Vector2i = Vector2i.ZERO
## Mode de la manche ; menu ouvert (la baie tourne derrière avec quatre bots) ; manche finie.
var _mode: String = "ffa"
var _mode_from_args: bool = false
var _in_menu: bool = false
var _ended: bool = false
var _chrono: float = 0.0
## Équipage monté à bord dans le menu (appareils, dans l'ordre des places).
var _crew: Array[String] = []
## Le A (ou Entrée) qui fait passer à la page des modes ne doit pas aussi presser un bouton en le relâchant.
var _eat_accept_release: bool = false
## Essais : page du menu à afficher au lancement ("lobby" ou "modes").
var _ecran: String = "lobby"


func _ready() -> void:
	cfg = load(CONFIG_PATH) as GameConfig
	if cfg == null:
		cfg = GameConfig.new()
	Engine.physics_ticks_per_second = cfg.tick_rate
	_parse_args()
	if _chrono > 0.0:
		cfg.match_time = _chrono
	sim = Simulation.new(cfg, ArenaDef.by_name(_arena_id, cfg), SEED)
	view = WorldView.new()
	add_child(view)
	view.setup(sim)
	hud = Hud.new()
	add_child(hud)
	hud.setup(cfg, sim.arena.name)
	hud.resume_pressed.connect(func() -> void: set_paused(false))
	hud.restart_pressed.connect(restart)
	hud.quit_pressed.connect(func() -> void: get_tree().quit())
	hud.mode_chosen.connect(_start_mode)
	hud.replay_pressed.connect(restart)
	hud.menu_pressed.connect(func() -> void: _open_menu("modes"))
	hud.lobby_pressed.connect(func() -> void: _open_menu("lobby"))
	hud.arena_chosen.connect(_choose_arena)
	router = InputRouter.new()
	add_child(router)
	router.deadzone = cfg.input_deadzone
	router.joined.connect(_on_joined)
	router.pause_requested.connect(func() -> void:
		if not _in_menu and not _ended:
			set_paused(not paused))
	router.device_lost.connect(_on_device_lost)
	router.device_back.connect(_on_device_back)
	if _capture_path != "":
		# Capture : fenêtre sans bord, hors de l'écran, qui ne prend pas la main.
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)
		_hide_capture_window()
	if _window_size != Vector2i.ZERO:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_size(_window_size)
	if _sans_hud:
		hud.visible = false
	if _focus.z > 0.0:
		view.focus_on(Vector2(_focus.x, _focus.y), _focus.z)
		hud.visible = false
	_apply_mode()
	if _demo != null or _mode_from_args:
		# Démonstration, capture ou mode imposé : quatre bots s'affrontent tout de suite.
		if _demo != null:
			for slot in 4:
				_add_bot(slot)
	else:
		var crew := _crew.duplicate()
		_open_menu("lobby")
		_crew = crew
		if _ecran == "modes":
			hud.show_modes(_crew)
		else:
			hud.show_lobby(_crew)
		if _toggle_once:
			_toggle_arena()


func _physics_process(_delta: float) -> void:
	if paused or _ended:
		return
	var commands: Dictionary = router.collect_commands()
	for slot in _bots.keys():
		commands[slot] = _bots[slot].command(sim)
	sim.step(commands)
	if view._sea != null:
		view._sea.bot_slots = {} if _pastilles_bots else _bots
	hud.handle_events(sim.events)
	if _vitrine_feu:
		_stage_fire()
	if _vitrine_grappin:
		_bots.erase(0)
		_bots.erase(1)
	if _vitrine_canons and sim.ships.size() > 3:
		for k in 4:
			_bots.erase(k)
		for f in sim.floaters:
			f.active = false
		if sim.tick % 150 == 100:
			var spots := [Vector2(-8, 4), Vector2(-8, -5), Vector2(8, 4), Vector2(8, -5)]
			for k in 4:
				var sh := sim.ships[k]
				sh.pos = spots[k]; sh.prev_pos = sh.pos; sh.heading = 0.0; sh.prev_heading = 0.0; sh.vel = Vector2.ZERO
				sh.hull = _cfg_ship_hull()
			sim.ships[0].main = "couleuvrine"; sim.ships[0].main_ammo = 6.0; sim.ships[0].cd_left = 0.0
			sim.ships[2].main = "rames"; sim.ships[2].main_ammo = 10.0; sim.ships[2].cd_left = 0.0
			sim._fire_main(sim.ships[0], -1)
			sim._fire_main(sim.ships[2], -1)
	if _vitrine_grappin and sim.ships.size() > 1 and sim.tick % 150 == 140:
		var a := sim.ships[0]
		var b := sim.ships[1]
		a.pos = Vector2(-8, 1); a.prev_pos = a.pos; a.heading = 0.0; a.prev_heading = 0.0; a.vel = Vector2.ZERO
		b.pos = Vector2(4, 1); b.prev_pos = b.pos; b.heading = PI * 0.5; b.prev_heading = b.heading; b.vel = Vector2.ZERO
		b.cc_immune = 0.0
		sim._break_hook(a)
		sim._throw_hook(a)
		print("vitrine grappin : cible ", a.hook_target, " tick ", sim.tick)
	view.handle_events(sim.events)
	if sim.over and not _in_menu and not _ended:
		_ended = true
		router.accept_joins = false
		hud.show_end(sim)


## Vitrine des flammes : navires immobiles au milieu du Bassin, l'un crache du feu
## des deux bords, l'autre brûle, le troisième est en flammes, une nappe de feu grégeois.
func _stage_fire() -> void:
	var spots := [Vector2(-9, -5), Vector2(9, -5), Vector2(-9, 6), Vector2(9, 6)]
	for s in sim.ships:
		if s.slot >= 4:
			continue
		s.pos = spots[s.slot]
		s.prev_pos = s.pos
		s.vel = Vector2.ZERO
		s.heading = -PI * 0.5 if s.slot % 2 == 0 else PI * 0.5
		s.prev_heading = s.heading
		s.hull = sim.cfg.ship_hull
		s.invuln = 0.0
	var ships := sim.ships
	if ships.size() > 0:
		ships[0].jet_left = true
		ships[0].jet_right = true
	if ships.size() > 1:
		ships[1].burn = 2.0
	if ships.size() > 2:
		ships[2].hull = sim.cfg.ship_hull * 0.2
	if sim.tick % 480 == 1:
		sim.zones.clear()
		sim._zone("feu", 3, Vector2(9, 12), sim.cfg.fire_radius, 9.0)
		sim._zone("feu", 3, Vector2(11, 12.5), sim.cfg.fire_radius, 9.0)
		var oil := sim._zone("huile", 3, Vector2(0, 13), sim.cfg.oil_radius, 9.0)
		oil.burning = 8.0


func _process(delta: float) -> void:
	view.sync(Engine.get_physics_interpolation_fraction(), delta)
	hud.refresh(sim, router.slot_device)
	hud.refresh_match(sim, not _in_menu)
	if _capture_path != "":
		_frame_count += 1
		if _clip > 0:
			if _frame_count >= _capture_frames:
				_capture_clip_frame()
		elif _frame_count == _capture_frames:
			_capture()


func _unhandled_input(event: InputEvent) -> void:
	# Plein écran : F11, ou Cmd+F sur Mac.
	if event is InputEventKey and event.pressed and not event.echo:
		# Réglages d'essai pour le test à quatre (comparaisons A/B), au clavier.
		if event.physical_keycode == KEY_F1:
			cfg.ship_respawn_delay = 1.0 if cfg.ship_respawn_delay > 2.0 else 3.0
			hud.note("Essai : retour après naufrage en %d s" % int(cfg.ship_respawn_delay))
			return
		if event.physical_keycode == KEY_F2:
			cfg.kraken_auto = not cfg.kraken_auto
			hud.note("Essai : frappes automatiques du kraken " + ("activées" if cfg.kraken_auto else "coupées (points sensibles seulement)"))
			return
		if event.physical_keycode == KEY_F11 or (event.physical_keycode == KEY_F and event.meta_pressed):
			var mode := DisplayServer.window_get_mode()
			var full := mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)


func set_paused(value: bool, message: String = "") -> void:
	paused = value
	router.accept_joins = not value
	hud.show_pause(value, message)


func restart() -> void:
	sim = Simulation.new(cfg, ArenaDef.by_name(_arena_id, cfg), SEED)
	sim.set_mode(_mode)
	view.reset(sim)
	for slot in router.slot_device.keys():
		sim.add_ship(slot)
	for slot in _bots.keys():
		_bots[slot] = BotPilot.new(slot, SEED + randi() % 1000)
	_ended = false
	hud.hide_end()
	hud.reset_stats()
	set_paused(false)


## Menu : la baie tourne derrière, quatre bots s'y battent.
## page "lobby" : chacun monte à bord ; page "modes" : la carte et le mode.
func _open_menu(page: String = "modes") -> void:
	if not _in_menu:
		_crew = router.humans()
	_in_menu = true
	_ended = false
	paused = false
	hud.show_pause(false)
	hud.hide_end()
	router.accept_joins = false
	router.release_bots()
	_bots.clear()
	_mode = "ffa"
	_apply_mode()
	sim = Simulation.new(cfg, ArenaDef.by_name(_arena_id, cfg), SEED)
	view.reset(sim)
	for slot in 4:
		if not router.slot_device.has(slot):
			_add_bot(slot)
		else:
			sim.add_ship(slot)
	hud.set_arena(_arena_id)
	if page == "lobby":
		hud.show_lobby(_crew)
	else:
		hud.show_modes(_crew)


## Une carte choisie dans le menu : les bots continuent derrière, sur la nouvelle carte.
func _choose_arena(id: String) -> void:
	_arena_id = id
	_open_menu("modes")


## Pour les essais (--changer-carte) : passe à la carte suivante.
func _toggle_arena() -> void:
	var order := ["kraken", "port", "maree", "bassin"]
	_choose_arena(order[(order.find(_arena_id) + 1) % order.size()])
	hud.focus_arena()


## Les manettes et le clavier dans le menu : monter à bord, descendre, passer aux modes, revenir.
func _input(event: InputEvent) -> void:
	if not _in_menu:
		return
	var device := ""
	var accept := false
	var back := false
	var start := false
	var pressed := false
	if event is InputEventJoypadButton:
		device = "pad:%d" % event.device
		pressed = event.pressed
		accept = event.button_index == JOY_BUTTON_A
		back = event.button_index == JOY_BUTTON_B
		start = event.button_index == JOY_BUTTON_START
	elif event is InputEventKey and not event.echo:
		device = InputRouter.KEYBOARD
		pressed = event.pressed
		var k: int = event.physical_keycode
		accept = k in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]
		back = k in [KEY_ESCAPE, KEY_BACKSPACE]
	else:
		return
	if not pressed:
		if accept and _eat_accept_release:
			_eat_accept_release = false
			get_viewport().set_input_as_handled()
		return
	if hud.lobby_visible():
		if accept or start:
			if not _crew.has(device) and _crew.size() < 4 and not start:
				_crew.append(device)
				hud.show_lobby(_crew)
				view.sfx.play("pop", -6.0)
			else:
				if _crew.is_empty():
					_crew.append(device)
				_eat_accept_release = accept
				hud.show_modes(_crew)
			get_viewport().set_input_as_handled()
		elif back and _crew.has(device):
			_crew.erase(device)
			hud.show_lobby(_crew)
			get_viewport().set_input_as_handled()
	elif hud.modes_visible() and back:
		hud.show_lobby(_crew)
		get_viewport().set_input_as_handled()


func _start_mode(mode: String) -> void:
	_mode = mode
	_in_menu = false
	hud.show_menu(false)
	_apply_mode()
	router.release_bots()
	router.release_humans()
	_bots.clear()
	router.accept_joins = true
	restart()
	# L'équipage monte dans l'ordre des places ; sinon celui qui a choisi le mode.
	if _crew.is_empty():
		_crew.append(router.last_device)
	for device in _crew:
		router.join_device(device)
	if _with_bots:
		for free in 4:
			if not router.slot_device.has(free):
				_add_bot(free)


func _apply_mode() -> void:
	Palette.team_mode = _mode == "equipes" or _mode == "drapeau"
	sim.set_mode(_mode)
	hud.set_mode(_mode)


func _on_joined(slot: int) -> void:
	_bots.erase(slot)
	sim.add_ship(slot)
	# Dès qu'un joueur arrive, l'ordinateur prend les places libres.
	if _with_bots:
		for free in 4:
			if not router.slot_device.has(free):
				_add_bot(free)


func _add_bot(slot: int) -> void:
	router.reserve(slot, "bot")
	_bots[slot] = BotPilot.new(slot, SEED)
	sim.add_ship(slot)


func _on_device_lost(slot: int) -> void:
	set_paused(true, "La manette de %s est débranchée.\nRebranchez-la, puis appuyez sur A." % Palette.name_of(slot))


func _on_device_back(_slot: int) -> void:
	if not router.has_orphans():
		set_paused(false)


func _parse_args() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg == "--demo":
			_demo = DemoDriver.new()
		elif arg.begins_with("--capture="):
			_capture_path = arg.substr(10)
		elif arg == "--sans-bots":
			_with_bots = false
		elif arg.begins_with("--chrono="):
			_chrono = float(arg.substr(9))
		elif arg.begins_with("--mode="):
			_mode = arg.substr(7)
			_mode_from_args = true
		elif arg.begins_with("--equipage="):
			# Essais du menu : N appareils déjà montés à bord.
			var devs := ["pad:0", "pad:1", "kb", "pad:2"]
			for i in mini(4, int(arg.substr(11))):
				_crew.append(devs[i])
		elif arg.begins_with("--ecran="):
			_ecran = arg.substr(8)
		elif arg == "--sans-hud":
			_sans_hud = true
		elif arg == "--vitrine-feu":
			_vitrine_feu = true
		elif arg == "--vitrine-canons":
			_vitrine_canons = true
		elif arg == "--vitrine-grappin":
			_vitrine_grappin = true
		elif arg == "--pastilles-bots":
			_pastilles_bots = true
		elif arg.begins_with("--arena="):
			_arena_id = arg.substr(8)
		elif arg == "--changer-carte":
			_toggle_once = true
		elif arg.begins_with("--clip="):
			_clip = int(arg.substr(7))
		elif arg.begins_with("--frames="):
			_capture_frames = int(arg.substr(9))
		elif arg.begins_with("--focus="):
			var parts := arg.substr(8).split(",")
			_focus = Vector3(float(parts[0]), float(parts[1]), float(parts[2]))
		elif arg.begins_with("--window="):
			var wh := arg.substr(9).split("x")
			_window_size = Vector2i(int(wh[0]), int(wh[1]))


func _capture_clip_frame() -> void:
	var img := get_viewport().get_texture().get_image()
	img.resize(1280, int(1280.0 * img.get_height() / img.get_width()), Image.INTERPOLATE_BILINEAR)
	_clip_done += 1
	img.save_png(_capture_path.get_basename() + "-%04d.png" % _clip_done)
	if _clip_done >= _clip:
		print("Clip enregistré : ", _clip_done, " images (", Engine.get_frames_per_second(), " images/s)")
		get_tree().quit()


func _capture() -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(_capture_path)
	print("Capture enregistrée : ", _capture_path, "  (", Engine.get_frames_per_second(), " images/s, ", img.get_width(), "×", img.get_height(), ")")
	get_tree().quit()


## Pendant une capture, la fenêtre ne doit pas gêner : sur un écran secondaire s'il y en a un,
## sinon presque entièrement sortie de l'écran (quelques pixels restent visibles,
## faute de quoi macOS cesse de la dessiner).
func _hide_capture_window() -> void:
	var n := DisplayServer.get_screen_count()
	var main := DisplayServer.get_primary_screen()
	for i in n:
		if i != main:
			var r := DisplayServer.screen_get_usable_rect(i)
			DisplayServer.window_set_position(r.position + r.size - Vector2i(40, 40))
			return
	var r := DisplayServer.screen_get_usable_rect(main)
	DisplayServer.window_set_position(r.position + r.size - Vector2i(6, 6))


func _cfg_ship_hull() -> float:
	return sim.cfg.ship_hull
