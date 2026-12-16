extends Node
## Point d'entrée. Fait tourner la simulation à pas fixe (60 ticks/s), relie
## les manettes, l'affichage, l'interface et la pause.
##
## Options de lancement (après « -- ») :
##   --demo            quatre navires pilotés automatiquement
##   --capture=FICHIER capture d'écran PNG après --frames images, puis quitte
##   --sans-bots       personne ne prend les places libres
##   --arena=NOM       "kraken" (par défaut) ou "bassin"
##   --frames=N        nombre d'images avant la capture (300 par défaut)
##   --clip=N          au lieu d'une image : N images successives (FICHIER-0001.png…), pour une vidéo

const CONFIG_PATH := "res://resources/game_config.tres"
const SEED := 20261215

var cfg: GameConfig
var sim: Simulation
var router: InputRouter
var view: WorldView
var hud: Hud
var paused: bool = false

var _demo: DemoDriver = null
var _capture_path: String = ""
var _capture_frames: int = 300
## Places tenues par l'ordinateur : slot -> BotPilot.
var _bots: Dictionary = {}
var _with_bots: bool = true
## Arène jouée : "kraken" (Baie du Kraken, par défaut) ou "bassin" (Bassin d'essai).
var _arena_id: String = "kraken"
var _clip: int = 0
var _clip_done: int = 0
var _frame_count: int = 0
## Gros plan pour les captures : x, y du bassin et taille de la vue (0 = vue normale).
var _focus: Vector3 = Vector3.ZERO
var _window_size: Vector2i = Vector2i.ZERO


func _ready() -> void:
	cfg = load(CONFIG_PATH) as GameConfig
	if cfg == null:
		cfg = GameConfig.new()
	Engine.physics_ticks_per_second = cfg.tick_rate
	_parse_args()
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
	router = InputRouter.new()
	add_child(router)
	router.deadzone = cfg.input_deadzone
	router.joined.connect(_on_joined)
	router.pause_requested.connect(func() -> void: set_paused(not paused))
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
	if _focus.z > 0.0:
		view.focus_on(Vector2(_focus.x, _focus.y), _focus.z)
		hud.visible = false
	if _demo != null:
		# Démonstration : quatre bots s'affrontent.
		for slot in 4:
			_add_bot(slot)


func _physics_process(_delta: float) -> void:
	if paused:
		return
	var commands: Dictionary = router.collect_commands()
	for slot in _bots.keys():
		commands[slot] = _bots[slot].command(sim)
	sim.step(commands)
	view.handle_events(sim.events)


func _process(delta: float) -> void:
	view.sync(Engine.get_physics_interpolation_fraction(), delta)
	hud.refresh(sim, router.slot_device)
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
	view.reset(sim)
	for slot in router.slot_device.keys():
		sim.add_ship(slot)
	set_paused(false)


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
	set_paused(true, "La manette de %s est débranchée.\nRebranchez-la, puis appuyez sur A." % Palette.PLAYER_NAMES[slot])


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
		elif arg.begins_with("--arena="):
			_arena_id = arg.substr(8)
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
