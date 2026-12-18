class_name Hud
extends CanvasLayer
## Toute l'interface, en bois verni, laiton et parchemin (voir UiTheme) :
## - en partie : médaillon du chrono, annonces, fil des naufrages, bulles au-dessus des navires,
##   cartouches des joueurs ;
## - menu en deux pages : « Monter à bord » (chacun rejoint avec sa manette), puis carte et mode ;
## - écran de fin : podium des capitaines et titres de la partie ;
## - pause.

signal resume_pressed
signal restart_pressed
signal quit_pressed
signal mode_chosen(mode: String)
signal replay_pressed
## Retour au choix de la carte et du mode.
signal menu_pressed
## Retour à l'écran « Monter à bord ».
signal lobby_pressed
## Choix d'une carte dans le menu ("kraken" ou "port").
signal arena_chosen(id: String)

const MODE_NAMES := {"ffa": "Chacun pour soi", "equipes": "Équipes 2 contre 2", "colline": "L'Œil du kraken", "course": "Le tour du kraken", "drapeau": "Coffres volés"}
const MODE_SHORT := {"ffa": "Chacun pour soi", "equipes": "Équipes", "colline": "L'Œil du kraken", "course": "Course", "drapeau": "Coffres volés"}
const MODES := ["ffa", "equipes", "colline", "course", "drapeau"]
const ARENAS := [
	["kraken", "Baie du Kraken", "Grand large, récifs, un kraken endormi", "res://assets/ui/carte-kraken.jpg"],
	["port", "Port de contrebande", "Canaux étroits, ponts-levis, la Douane", "res://assets/ui/carte-port.jpg"],
	["maree", "Lagon des Marées", "La mer descend, une barre de sable sort ; des siphons jumeaux", "res://assets/ui/carte-maree.jpg"],
	["bassin", "Bassin d'essai", "Petit, serré : on se croise sans cesse", "res://assets/ui/carte-bassin.jpg"],
]
const FEED_LIFE := 6.0
const POP_LIFE := 1.8
const HELP_TIME := 8.0

var _cfg: GameConfig
var _sim: Simulation
var _cards: Array[PlayerCard] = []
var _portraits: Array[Texture2D] = []
var _portrait_vps: Array[SubViewport] = []
var _portrait_team: bool = false
var _playing: bool = false
var _mode: String = "ffa"
var _arena_id: String = "kraken"

# En partie
var _game_root: Control
var _clock_panel: PanelContainer
var _clock: Label
var _clock_sub: Label
var _team_l: Label
var _team_r: Label
var _news_panel: PanelContainer
var _news: Label
## Une annonce brève qui passe devant les autres (réglages d'essai F1, F2).
var _note := ""
var _note_left := 0.0


func note(text: String, seconds: float = 3.0) -> void:
	_note = text
	_note_left = seconds
var _count: Label
var _help: Control
var _feed: VBoxContainer
var _pops_root: Control
var _pops: Array[Dictionary] = []

# Menu
var _lobby_root: Control
var _berths: Array[Dictionary] = []
var _modes_root: Control
var _map_buttons: Dictionary = {}
var _mode_buttons: Dictionary = {}
var _rule: Label
var _crew_row: HBoxContainer

# Fin, pause
var _end_root: Control
var _end_title: Label
var _podium: HBoxContainer
var _titles: HBoxContainer
var _end_first: Button
var _pause_root: Control
var _pause_message: Label
var _resume_button: Button

# Statistiques de la manche, pour les titres de fin.
var _kills_by: Dictionary = {}
var _deaths: Dictionary = {}
var _pickups: Dictionary = {}
var _last_cause: Dictionary = {}


func setup(cfg: GameConfig, _arena_name: String = "") -> void:
	_cfg = cfg
	_make_portraits()
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = UiTheme.theme()
	add_child(root)
	_build_game(root)
	_build_lobby(root)
	_build_modes(root)
	_build_end(root)
	_build_pause(root)


# --- En partie ---------------------------------------------------------------

func _build_game(root: Control) -> void:
	_game_root = _full(root)
	# Médaillon du chrono : planche de bois accrochée au bord du haut.
	_clock_panel = PanelContainer.new()
	var sb := UiTheme.wood(UiTheme.BRASS, 22, 3, 0.95)
	sb.corner_radius_top_left = 0
	sb.corner_radius_top_right = 0
	sb.border_width_top = 0
	sb.content_margin_left = 34
	sb.content_margin_right = 34
	sb.content_margin_top = 2
	sb.content_margin_bottom = 8
	_clock_panel.add_theme_stylebox_override("panel", sb)
	_clock_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_clock_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_clock_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_game_root.add_child(_clock_panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", -6)
	_clock_panel.add_child(v)
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 22)
	v.add_child(h)
	_team_l = UiTheme.title("", 40, Palette.TEAM_MAIN[0].lightened(0.25))
	_clock = UiTheme.title("", 46, UiTheme.GOLD)
	_team_r = UiTheme.title("", 40, Palette.TEAM_MAIN[1].lightened(0.3))
	for l in [_team_l, _clock, _team_r]:
		h.add_child(l)
	_clock_sub = UiTheme.label("", 17, Color(UiTheme.CREAM, 0.85))
	_clock_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_clock_sub)
	# Annonce de la manche : plaque de parchemin sous le médaillon.
	_news_panel = PanelContainer.new()
	_news_panel.add_theme_stylebox_override("panel", UiTheme.parch(8))
	_news_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_news_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_news_panel.offset_top = 104
	_news_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_game_root.add_child(_news_panel)
	_news = UiTheme.ink("", 21, UiTheme.heavy_font())
	_news.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_news_panel.add_child(_news)
	# Fil des naufrages, en haut à droite.
	_feed = VBoxContainer.new()
	_feed.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_feed.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_feed.offset_right = -20
	_feed.offset_top = 16
	_feed.add_theme_constant_override("separation", 6)
	_feed.alignment = BoxContainer.ALIGNMENT_BEGIN
	_feed.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_game_root.add_child(_feed)
	# Bulles au-dessus des navires.
	_pops_root = _full(_game_root)
	# Compte à rebours de la course.
	_count = UiTheme.title("", 170, UiTheme.GOLD)
	_count.set_anchors_preset(Control.PRESET_CENTER)
	_count.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_count.grow_vertical = Control.GROW_DIRECTION_BOTH
	_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_count.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_count.offset_top = -170
	_game_root.add_child(_count)
	# Rappel des commandes, seulement au début de la manche.
	var help := PanelContainer.new()
	help.add_theme_stylebox_override("panel", UiTheme.wood(Color(UiTheme.BRASS, 0.8), 12, 2, 0.88))
	help.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	help.grow_horizontal = Control.GROW_DIRECTION_BOTH
	help.grow_vertical = Control.GROW_DIRECTION_BEGIN
	help.offset_bottom = -128
	help.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hv := VBoxContainer.new()
	hv.add_theme_constant_override("separation", 4)
	help.add_child(hv)
	hv.add_child(UiTheme.hints([["LT RT", "arme principale (flancs)"], ["A", "arme secondaire (sans arme : amarre)"]]))
	var kb := UiTheme.label("Au clavier : Z Q S D pour naviguer, J et L pour les flancs, K pour l'arme secondaire", 15, Color(UiTheme.CREAM, 0.7), UiTheme.body_font())
	kb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hv.add_child(kb)
	_help = help
	_game_root.add_child(help)
	# Cartouches des joueurs.
	var bar := HBoxContainer.new()
	bar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	bar.grow_horizontal = Control.GROW_DIRECTION_BOTH
	bar.grow_vertical = Control.GROW_DIRECTION_BEGIN
	bar.offset_bottom = -8
	bar.add_theme_constant_override("separation", 22)
	bar.alignment = BoxContainer.ALIGNMENT_CENTER
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_game_root.add_child(bar)
	for slot in 4:
		var card := PlayerCard.new(slot)
		card.portrait = _portraits[slot]
		bar.add_child(card)
		_cards.append(card)


func refresh(sim: Simulation, slot_devices: Dictionary) -> void:
	_sim = sim
	for slot in 4:
		var card := _cards[slot]
		var s := sim.get_ship(slot)
		card.joined = s != null
		if s == null:
			card.device_note = ""
			continue
		var device: String = slot_devices.get(slot, "")
		card.device_note = "ordinateur" if device.begins_with("bot") else ""
		if device == "":
			card.device_note = "manette débranchée"
		card.hull = s.hull / _cfg.ship_hull
		card.alive = s.alive
		card.score = sim.scores[slot] if _playing else -1
		if _playing and sim.mode == "course":
			card.score = sim.race_rank(slot)
		var c_main := _cfg.base_cooldown if s.main == "" else (_cfg.javelin_cooldown if s.main == "javelots" else (_cfg.chain_cooldown if s.main == "rames" else (_cfg.culverin_cooldown if s.main == "couleuvrine" else (_cfg.mortar_cooldown if s.main == "mortier" else _cfg.cannon_cooldown))))
		card.left_ready = 1.0 - s.cd_left / c_main
		card.right_ready = 1.0 - s.cd_right / c_main
		card.rear = s.rear
		card.main = s.main
		card.front = s.front
		card.rear_left = s.rear_ammo / sim.ammo_for(s.rear) if s.rear != "" else 0.0
		card.main_left = s.main_ammo / sim.ammo_for(s.main) if s.main != "" else 0.0
		card.front_left = s.front_ammo / sim.ammo_for(s.front) if s.front != "" else 0.0
		card.rear_on = s.rear_on
		card.front_on = s.front_on
		card.hooked = s.hook_target >= 0 or s.hook_anchor_on
		card.respawn_in = ceili(maxf(0.0, s.respawn_timer))


## Médaillon du haut : chrono, scores des camps, et l'annonce de la manche.
func refresh_match(sim: Simulation, playing: bool) -> void:
	_sim = sim
	_playing = playing
	_game_root.visible = playing and not _end_root.visible
	_count.text = ""
	var news := ""
	if not playing:
		return
	var t := ceili(sim.time_left)
	_clock.text = "%d:%02d" % [t / 60, t % 60]
	_team_l.text = ""
	_team_r.text = ""
	var sub := ""
	match sim.mode:
		"course":
			if sim.race_countdown > 0.0:
				_count.text = str(ceili(sim.race_countdown))
			elif sim.tick * sim.dt < _cfg.race_countdown + 1.0:
				_count.text = "Partez !"
			var lead := -1
			for s in sim.ships:
				if sim.race_rank(s.slot) == 1:
					lead = s.slot
			var lap := 1
			if lead >= 0:
				lap = mini(sim.race_lap(lead) + 1, _cfg.race_laps)
			sub = ("%s en tête  ·  " % Palette.name_of(lead) if lead >= 0 else "") + "tour %d / %d" % [lap, _cfg.race_laps]
		"colline":
			var who := "personne ne tient l'Œil"
			if sim.hill_holder >= 0:
				who = Palette.name_of(sim.hill_holder) + " tient l'Œil"
			elif sim.hill_holder == -2:
				who = "l'Œil est disputé"
			sub = "%s  ·  il bouge dans %d s" % [who, ceili(sim.hill_timer)]
		"drapeau":
			_team_l.text = str(sim.team_scores[0])
			_team_r.text = str(sim.team_scores[1])
			sub = "premiers à %d coffres" % _cfg.flag_target
			for team in 2:
				var c := sim.flag_carrier[team]
				if c >= 0:
					news = "%s porte le coffre %s" % [Palette.name_of(c), "rouge" if team == 0 else "bleu"]
				elif not sim.flag_at_home(team):
					news = "Le coffre %s est à l'eau" % ("rouge" if team == 0 else "bleu")
		"equipes":
			_team_l.text = str(sim.team_scores[0])
			_team_r.text = str(sim.team_scores[1])
			sub = "premier camp à %d naufrages" % _cfg.team_target
		_:
			sub = "premier à %d naufrages" % _cfg.ffa_target
	if sim.overtime:
		_clock.text = "Prolongation %d" % ceili(maxf(0.0, sim.overtime_left))
		sub = "le prochain coffre gagne" if sim.mode == "drapeau" else "le prochain naufrage gagne"
	_clock_sub.text = sub
	if not sim.arena.drawbridges.is_empty():
		match sim.drawbridge_phase:
			"warn":
				news = "La cloche sonne : les ponts-levis vont se baisser !"
			"lowering":
				news = "Les ponts-levis se baissent : canaux de l'est et de l'ouest fermés"
			"raising":
				news = "Les ponts-levis se lèvent"
	if _note_left > 0.0:
		_note_left -= get_process_delta_time()
		news = _note
	_news.text = news
	_news_panel.visible = news != ""
	var elapsed := sim.tick * sim.dt
	_help.visible = elapsed < HELP_TIME
	_help.modulate.a = clampf((HELP_TIME - elapsed) / 1.0, 0.0, 1.0)


func _process(delta: float) -> void:
	# Fil des naufrages : chaque ligne s'efface au bout de quelques secondes.
	for row in _feed.get_children():
		var age: float = row.get_meta("age", 0.0) + delta
		row.set_meta("age", age)
		row.modulate.a = clampf((FEED_LIFE - age) / 0.8, 0.0, 1.0) * (1.0 if row.get_index() == 0 else 0.85)
		if age > FEED_LIFE:
			row.queue_free()
	# Bulles : elles suivent leur navire en montant, puis s'effacent.
	var cam := get_viewport().get_camera_3d()
	for i in range(_pops.size() - 1, -1, -1):
		var p: Dictionary = _pops[i]
		p["age"] = p["age"] + delta
		var node: Control = p["node"]
		var age: float = p["age"]
		if age > POP_LIFE or _sim == null or cam == null:
			node.queue_free()
			_pops.remove_at(i)
			continue
		var at: Vector2 = p["pos"]
		var ship := _sim.get_ship(p["slot"])
		if ship != null and ship.alive:
			at = ship.pos
			p["pos"] = at
		var world := Vector3(at.x, 3.0, at.y)
		if cam.is_position_behind(world):
			continue
		var screen := cam.unproject_position(world)
		var k := age / POP_LIFE
		node.position = screen - node.size * 0.5 - Vector2(0, 30.0 + 40.0 * k)
		node.modulate.a = clampf(minf(age / 0.15, (POP_LIFE - age) / 0.5), 0.0, 1.0)
		var grow := 1.0 + 0.25 * maxf(0.0, 1.0 - age / 0.2)
		node.scale = Vector2(grow, grow)
		node.pivot_offset = node.size * 0.5


## Événements de la simulation : fil des naufrages, bulles, statistiques de fin.
func handle_events(events: Array) -> void:
	if not _playing:
		return
	for e in events:
		match e["type"]:
			"damage":
				_last_cause[e["target"]] = [e["author"], e["cause"]]
			"sunk":
				var target: int = e["target"]
				var author: int = e["author"]
				var cause := ""
				var last: Array = _last_cause.get(target, [])
				if not last.is_empty() and last[0] == author:
					cause = last[1]
				_deaths[target] = _deaths.get(target, 0) + 1
				if author >= 0 and author != target:
					var by: Dictionary = _kills_by.get(author, {})
					by[cause] = by.get(cause, 0) + 1
					_kills_by[author] = by
					_pop_plus(author, e["pos"])
				_feed_row(author, target, cause)
				_last_cause.erase(target)
			"dock_enter":
				_pop_text(e["author"], e["pos"], "Réparation au port")
			"kraken_lure":
				_pop_text(e["author"], e["pos"], "Le kraken se réveille !")
			"tide":
				match e.get("phase", ""):
					"alerte":
						note("La mer va descendre : la barre de sable va sortir !", 3.5)
					"basse":
						note("Mer basse : les siphons sont ouverts", 3.0)
					"monte":
						note("La mer remonte", 2.5)
			"siphon":
				if e["author"] >= 0:
					_pop_text(e["author"], e["to"], "Siphon !")
			"kraken_lure_miss":
				_pop_text(e["author"], e["pos"], "Personne à portée")
			"pickup":
				var who: int = e["author"]
				_pickups[who] = _pickups.get(who, 0) + 1
				var item: String = e.get("item", "")
				if item != "":
					_pop_item(who, e["pos"], item)
				elif e.get("kind", "") == "soin":
					_pop_text(who, e["pos"], "Coque réparée")


func reset_stats() -> void:
	_kills_by.clear()
	_deaths.clear()
	_pickups.clear()
	_last_cause.clear()
	for c in _feed.get_children():
		c.queue_free()
	for p in _pops:
		p["node"].queue_free()
	_pops.clear()


func _feed_row(author: int, target: int, cause: String) -> void:
	var row := PanelContainer.new()
	var sb := UiTheme.parch(6)
	sb.content_margin_top = 3
	sb.content_margin_bottom = 4
	row.add_theme_stylebox_override("panel", sb)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	row.add_child(h)
	if author >= 0 and author != target:
		h.add_child(_name_chip(author))
		h.add_child(WeaponIcon.new(UiTheme.CAUSE_ICON.get(cause, "bordees"), 26))
		h.add_child(_name_chip(target))
	elif author < 0 and cause == "kraken":
		var k := UiTheme.ink("Le kraken", 19, UiTheme.heavy_font())
		k.add_theme_color_override("font_color", Color("5a3a6b"))
		h.add_child(k)
		h.add_child(WeaponIcon.new("appat", 26))
		h.add_child(_name_chip(target))
	else:
		h.add_child(_name_chip(target))
		h.add_child(UiTheme.ink("a sombré", 18))
	_feed.add_child(row)
	_feed.move_child(row, 0)
	while _feed.get_child_count() > 4:
		var last := _feed.get_child(_feed.get_child_count() - 1)
		_feed.remove_child(last)
		last.queue_free()


func _name_chip(slot: int) -> Label:
	var l := UiTheme.ink(Palette.name_of(slot), 19, UiTheme.heavy_font())
	l.add_theme_color_override("font_color", Palette.color(slot).darkened(0.25))
	return l


func _pop_plus(slot: int, pos: Vector2) -> void:
	var l := UiTheme.title("+1", 58, Color("ffd25a"))
	l.add_theme_color_override("font_shadow_color", Color("6b3d12"))
	_add_pop(l, slot, pos)


func _pop_item(slot: int, pos: Vector2, item: String) -> void:
	var p := PanelContainer.new()
	var sb := UiTheme.parch(8, Palette.color(slot), 3)
	sb.content_margin_left = 8
	p.add_theme_stylebox_override("panel", sb)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	p.add_child(h)
	h.add_child(WeaponIcon.new(item, 28))
	h.add_child(UiTheme.ink(UiTheme.WEAPON_NAMES.get(item, item), 21, UiTheme.heavy_font()))
	_add_pop(p, slot, pos)


func _pop_text(slot: int, pos: Vector2, text: String) -> void:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UiTheme.parch(8, Palette.color(slot), 3))
	p.add_child(UiTheme.ink(text, 21, UiTheme.heavy_font()))
	_add_pop(p, slot, pos)


func _add_pop(node: Control, slot: int, pos: Vector2) -> void:
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.modulate.a = 0.0
	_pops_root.add_child(node)
	_pops.append({"node": node, "slot": slot, "pos": pos, "age": 0.0})


func set_mode(mode: String) -> void:
	_mode = mode
	# Les capitaines changent de couleur en équipes : on refait les portraits.
	if _portrait_team != Palette.team_mode:
		_portrait_team = Palette.team_mode
		_make_portraits()
		for slot in 4:
			_cards[slot].portrait = _portraits[slot]


# --- Menu, page 1 : monter à bord --------------------------------------------

func _build_lobby(root: Control) -> void:
	_lobby_root = _shade(root, 0.6)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 14)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lobby_root.add_child(v)
	var logo := UiTheme.title("Maelstrom", 128, UiTheme.CREAM)
	logo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	logo.add_theme_constant_override("shadow_offset_y", 7)
	v.add_child(logo)
	var tag := HBoxContainer.new()
	tag.alignment = BoxContainer.ALIGNMENT_CENTER
	tag.add_theme_constant_override("separation", 10)
	tag.add_child(UiTheme.label("Appuie sur", 28, UiTheme.CREAM, UiTheme.heavy_font()))
	tag.add_child(UiTheme.key_badge("A"))
	tag.add_child(UiTheme.label("pour monter à bord", 28, UiTheme.CREAM, UiTheme.heavy_font()))
	v.add_child(tag)
	_gap(v, 18)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 28)
	v.add_child(row)
	for slot in 4:
		var panel := PanelContainer.new()
		panel.custom_minimum_size = Vector2(250, 330)
		panel.add_theme_stylebox_override("panel", UiTheme.wood(UiTheme.BRASS, 16, 3, 0.95))
		row.add_child(panel)
		var bv := VBoxContainer.new()
		bv.alignment = BoxContainer.ALIGNMENT_BEGIN
		bv.add_theme_constant_override("separation", 2)
		panel.add_child(bv)
		_gap(bv, 6)
		var med := Medallion.new()
		med.custom_minimum_size = Vector2(160, 160)
		med.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		med.col = Palette.PLAYER_COLORS[slot]
		bv.add_child(med)
		_gap(bv, 6)
		var name_l := UiTheme.title("", 40)
		name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		bv.add_child(name_l)
		var dev := UiTheme.label("", 19, Color(UiTheme.CREAM, 0.8), UiTheme.body_font())
		dev.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		bv.add_child(dev)
		var fill := Control.new()
		fill.size_flags_vertical = Control.SIZE_EXPAND_FILL
		bv.add_child(fill)
		var stamp := PanelContainer.new()
		var ssb := StyleBoxFlat.new()
		ssb.bg_color = Palette.PLAYER_COLORS[slot]
		ssb.set_corner_radius_all(6)
		ssb.content_margin_left = 20
		ssb.content_margin_right = 20
		ssb.content_margin_top = 2
		ssb.content_margin_bottom = 4
		ssb.shadow_color = Color(0, 0, 0, 0.4)
		ssb.shadow_size = 4
		stamp.add_theme_stylebox_override("panel", ssb)
		stamp.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		stamp.rotation_degrees = -4.0
		stamp.add_child(UiTheme.label("Prêt !", 24, Color.WHITE, UiTheme.heavy_font()))
		bv.add_child(stamp)
		var bot := UiTheme.label("sinon : l'ordinateur", 17, Color(UiTheme.CREAM, 0.6), UiTheme.body_font())
		bot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		bv.add_child(bot)
		_gap(bv, 10)
		_berths.append({"panel": panel, "med": med, "name": name_l, "dev": dev, "stamp": stamp, "bot": bot})
	_gap(v, 26)
	v.add_child(UiTheme.hints([["A", "monter à bord"], ["B", "descendre"], ["Start", "choisir la carte"]]))
	var kb := UiTheme.label("Au clavier : Entrée pour monter à bord, encore Entrée pour choisir la carte", 16, Color(UiTheme.CREAM, 0.6), UiTheme.body_font())
	kb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(kb)


## Affiche l'équipage : crew = appareils montés à bord, dans l'ordre des places.
func show_lobby(crew: Array) -> void:
	_hide_menus()
	_lobby_root.visible = true
	for slot in 4:
		var b: Dictionary = _berths[slot]
		var on := slot < crew.size()
		var med: Medallion = b["med"]
		med.tex = _portraits[slot]
		med.empty = not on
		med.queue_redraw()
		(b["name"] as Label).text = Palette.PLAYER_NAMES[slot] if on else "Place libre"
		(b["name"] as Label).modulate = Color.WHITE if on else Color(0.8, 0.72, 0.58)
		(b["dev"] as Label).text = _device_name(crew[slot]) if on else ""
		(b["stamp"] as Control).visible = on
		(b["bot"] as Control).visible = not on
		var panel: PanelContainer = b["panel"]
		panel.add_theme_stylebox_override("panel", UiTheme.wood(Palette.PLAYER_COLORS[slot] if on else Color(UiTheme.BRASS, 0.6), 16, 4 if on else 3, 0.95))
		panel.modulate = Color.WHITE if on else Color(1, 1, 1, 0.85)


func _device_name(device: String) -> String:
	if device == InputRouter.KEYBOARD:
		return "Clavier"
	if device.begins_with("pad:"):
		return "Manette %d" % (int(device.substr(4)) + 1)
	return ""


# --- Menu, page 2 : carte et mode --------------------------------------------

func _build_modes(root: Control) -> void:
	_modes_root = _shade(root, 0.62)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 16)
	_modes_root.add_child(v)
	var title := UiTheme.title("Où se bat-on ?", 64, UiTheme.CREAM)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(title)
	# Les trois cartes, en grandes images.
	var maps := HBoxContainer.new()
	maps.alignment = BoxContainer.ALIGNMENT_CENTER
	maps.add_theme_constant_override("separation", 28)
	v.add_child(maps)
	for a in ARENAS:
		var b := Button.new()
		b.custom_minimum_size = Vector2(440, 300)
		var mv := VBoxContainer.new()
		mv.set_anchors_preset(Control.PRESET_FULL_RECT)
		mv.offset_left = 14
		mv.offset_right = -14
		mv.offset_top = 14
		mv.offset_bottom = -12
		mv.add_theme_constant_override("separation", 2)
		mv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(mv)
		var pic := TextureRect.new()
		pic.texture = load(a[3])
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		pic.size_flags_vertical = Control.SIZE_EXPAND_FILL
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mv.add_child(pic)
		var name_l := UiTheme.title(a[1], 38, UiTheme.CREAM)
		mv.add_child(name_l)
		var desc := UiTheme.label(a[2], 18, Color(UiTheme.CREAM, 0.85), UiTheme.body_font())
		mv.add_child(desc)
		b.set_meta("name", name_l)
		b.set_meta("desc", desc)
		var id: String = a[0]
		b.pressed.connect(func() -> void:
			if id != _arena_id:
				arena_chosen.emit(id)
			_mode_buttons[_mode if _mode_buttons.has(_mode) else "ffa"].grab_focus())
		b.focus_entered.connect(_refresh_maps)
		b.focus_exited.connect(_refresh_maps)
		maps.add_child(b)
		_map_buttons[id] = b
	_gap(v, 4)
	# Les cinq modes, une icône chacun.
	var modes := HBoxContainer.new()
	modes.alignment = BoxContainer.ALIGNMENT_CENTER
	modes.add_theme_constant_override("separation", 18)
	v.add_child(modes)
	for m: String in MODES:
		var b := Button.new()
		b.custom_minimum_size = Vector2(196, 128)
		var mv := VBoxContainer.new()
		mv.set_anchors_preset(Control.PRESET_FULL_RECT)
		mv.offset_top = 12
		mv.offset_bottom = -12
		mv.alignment = BoxContainer.ALIGNMENT_CENTER
		mv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(mv)
		var icon := ModeIcon.new()
		icon.mode = m
		icon.custom_minimum_size = Vector2(64, 64)
		icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		mv.add_child(icon)
		var l := UiTheme.label(MODE_SHORT[m], 20, UiTheme.CREAM, UiTheme.heavy_font())
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		mv.add_child(l)
		b.set_meta("label", l)
		b.pressed.connect(func() -> void: mode_chosen.emit(m))
		b.focus_entered.connect(func() -> void: _show_rule(m))
		modes.add_child(b)
		_mode_buttons[m] = b
	# La règle du mode sélectionné, sur un parchemin.
	var rule_panel := PanelContainer.new()
	var rsb := UiTheme.parch(10)
	rsb.content_margin_left = 26
	rsb.content_margin_right = 26
	rsb.content_margin_top = 8
	rsb.content_margin_bottom = 10
	rule_panel.add_theme_stylebox_override("panel", rsb)
	rule_panel.custom_minimum_size = Vector2(1060, 0)
	rule_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(rule_panel)
	_rule = UiTheme.ink("", 21)
	_rule.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_rule.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rule_panel.add_child(_rule)
	_gap(v, 6)
	v.add_child(UiTheme.hints([["A", "larguer les amarres"], ["B", "retour à l'équipage"]]))
	# Qui est à bord, en haut à droite.
	_crew_row = HBoxContainer.new()
	_crew_row.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_crew_row.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_crew_row.offset_right = -28
	_crew_row.offset_top = 24
	_crew_row.add_theme_constant_override("separation", 8)
	_crew_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_modes_root.add_child(_crew_row)
	# Quitter, discret, en bas à droite.
	var quit := Button.new()
	quit.text = "Quitter le jeu"
	quit.add_theme_font_size_override("font_size", 17)
	quit.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	quit.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	quit.grow_vertical = Control.GROW_DIRECTION_BEGIN
	quit.offset_right = -24
	quit.offset_bottom = -20
	quit.pressed.connect(func() -> void: quit_pressed.emit())
	_modes_root.add_child(quit)


func _show_rule(m: String) -> void:
	var rules := {
		"ffa": "Le premier à %d naufrages gagne, ou le meilleur au bout de 3 minutes." % _cfg.ffa_target,
		"equipes": "Le nord contre le sud, deux contre deux. Le premier camp à %d naufrages gagne." % _cfg.team_target,
		"colline": "Reste seul dans le cercle doré pour marquer. Il change de place toutes les 30 s. Premier à %d secondes." % _cfg.hill_target,
		"course": "%d tours en passant les portes de bouées dans l'ordre. Les armes restent permises." % _cfg.race_laps,
		"drapeau": "Rouges contre bleus : vole le coffre adverse dans son repaire et rapporte-le au tien. Premiers à %d." % _cfg.flag_target,
	}
	_rule.text = "%s  ·  %s" % [MODE_NAMES[m], rules[m]]
	for k in _mode_buttons:
		var b: Button = _mode_buttons[k]
		(b.get_meta("label") as Label).add_theme_color_override("font_color", Color("2c1a08") if k == m else UiTheme.CREAM)


## Page carte et mode. crew : appareils à bord ; focus_map : la sélection part de la carte.
func show_modes(crew: Array, focus_map: bool = false) -> void:
	_hide_menus()
	_modes_root.visible = true
	for c in _crew_row.get_children():
		c.queue_free()
	for slot in 4:
		var med := Medallion.new()
		med.custom_minimum_size = Vector2(62, 62)
		med.tex = _portraits[slot]
		med.col = Palette.PLAYER_COLORS[slot]
		med.small = true
		med.empty = slot >= crew.size()
		_crew_row.add_child(med)
	_refresh_maps()
	if focus_map:
		_map_buttons[_arena_id].grab_focus()
	else:
		_mode_buttons["ffa"].grab_focus()
		_show_rule("ffa")


func _refresh_maps() -> void:
	for id in _map_buttons:
		var b: Button = _map_buttons[id]
		var chosen: bool = id == _arena_id
		b.modulate = Color.WHITE if chosen or b.has_focus() else Color(1, 1, 1, 0.55)
		var sb := UiTheme.wood(Color("ffd77a") if chosen else Color(UiTheme.BRASS, 0.7), 14, 4 if chosen else 3, 0.96)
		if chosen:
			sb.shadow_color = Color(1.0, 0.8, 0.4, 0.35)
			sb.shadow_size = 18
			sb.shadow_offset = Vector2.ZERO
		b.add_theme_stylebox_override("normal", sb)
		b.add_theme_stylebox_override("hover", sb)
		var focus_sb := sb.duplicate() as StyleBoxFlat
		focus_sb.border_color = Color("fff6d8")
		focus_sb.set_border_width_all(5)
		b.add_theme_stylebox_override("focus", focus_sb)
		b.add_theme_stylebox_override("pressed", focus_sb)


## Nouvelle carte choisie dans le menu.
func set_arena(arena_id: String) -> void:
	_arena_id = arena_id
	_refresh_maps()


## Vieux nom gardé pour les appels existants : la sélection revient sur la carte.
func focus_arena() -> void:
	_map_buttons[_arena_id].grab_focus()


func lobby_visible() -> bool:
	return _lobby_root.visible


func modes_visible() -> bool:
	return _modes_root.visible


func show_menu(visible_state: bool) -> void:
	if not visible_state:
		_hide_menus()


func _hide_menus() -> void:
	_lobby_root.visible = false
	_modes_root.visible = false
	_end_root.visible = false
	_pause_root.visible = false


# --- Fin de la manche ----------------------------------------------------------

func _build_end(root: Control) -> void:
	_end_root = _shade(root, 0.62)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 18)
	_end_root.add_child(v)
	_end_title = UiTheme.title("", 96)
	_end_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_end_title)
	_podium = HBoxContainer.new()
	_podium.alignment = BoxContainer.ALIGNMENT_CENTER
	_podium.add_theme_constant_override("separation", 14)
	v.add_child(_podium)
	_titles = HBoxContainer.new()
	_titles.alignment = BoxContainer.ALIGNMENT_CENTER
	_titles.add_theme_constant_override("separation", 22)
	v.add_child(_titles)
	_gap(v, 4)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 22)
	v.add_child(buttons)
	_end_first = _button("Rejouer", buttons)
	_end_first.pressed.connect(func() -> void: replay_pressed.emit())
	_button("Changer de carte", buttons).pressed.connect(func() -> void: menu_pressed.emit())
	_button("Menu", buttons).pressed.connect(func() -> void: lobby_pressed.emit())


func show_end(sim: Simulation) -> void:
	_hide_menus()
	_end_root.visible = true
	_game_root.visible = false
	for c in _podium.get_children() + _titles.get_children():
		c.queue_free()
	# Le titre : qui l'emporte (ou personne, après une prolongation sans départage).
	if sim.winner < 0:
		_end_title.text = "Égalité !"
		_end_title.add_theme_color_override("font_color", UiTheme.CREAM)
	elif sim.team_mode():
		_end_title.text = ("Les rouges" if sim.winner == 0 else "Les bleus") + " l'emportent !"
		_end_title.add_theme_color_override("font_color", Palette.TEAM_MAIN[sim.winner].lightened(0.35))
	else:
		_end_title.text = Palette.name_of(sim.winner) + " l'emporte !"
		_end_title.add_theme_color_override("font_color", Palette.color(sim.winner).lightened(0.35))
	# Le classement des capitaines.
	var order: Array[ShipState] = sim.ships.duplicate()
	if sim.mode == "course":
		order.sort_custom(func(a: ShipState, b: ShipState) -> bool: return sim.race_progress(a.slot) > sim.race_progress(b.slot))
	elif sim.team_mode():
		order.sort_custom(func(a: ShipState, b: ShipState) -> bool:
			var wa := sim.teams[a.slot] == sim.winner
			var wb := sim.teams[b.slot] == sim.winner
			if wa != wb:
				return wa
			return sim.scores[a.slot] > sim.scores[b.slot])
	else:
		order.sort_custom(func(a: ShipState, b: ShipState) -> bool: return sim.scores[a.slot] > sim.scores[b.slot])
	# Podium : 2e à gauche, 1er au milieu, 3e à droite ; le 4e plus bas, à part.
	var places := [1, 0, 2, 3]
	var heights := [190, 140, 105, 70]
	for p in places:
		if p >= order.size():
			continue
		var s := order[p]
		var col := Palette.color(s.slot)
		var step := VBoxContainer.new()
		step.alignment = BoxContainer.ALIGNMENT_END
		step.add_theme_constant_override("separation", -14)
		step.size_flags_vertical = Control.SIZE_SHRINK_END
		var pic := TextureRect.new()
		pic.texture = _portraits[s.slot]
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var px := 190 if p == 0 else (150 if p < 3 else 110)
		pic.custom_minimum_size = Vector2(px, px)
		step.add_child(pic)
		var block := PanelContainer.new()
		var sb := UiTheme.wood(col, 12, 4, 0.97)
		sb.corner_radius_bottom_left = 0
		sb.corner_radius_bottom_right = 0
		block.add_theme_stylebox_override("panel", sb)
		block.custom_minimum_size = Vector2(230 if p < 3 else 180, heights[p])
		var bv := VBoxContainer.new()
		bv.alignment = BoxContainer.ALIGNMENT_BEGIN
		bv.add_theme_constant_override("separation", -4)
		block.add_child(bv)
		var rank := UiTheme.title(str(p + 1), 64 if p < 3 else 44, UiTheme.GOLD)
		rank.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		bv.add_child(rank)
		var what := UiTheme.label("%s · %s" % [Palette.name_of(s.slot), _what(sim, s.slot)], 19, UiTheme.CREAM, UiTheme.heavy_font())
		what.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		bv.add_child(what)
		step.add_child(block)
		_podium.add_child(step)
	# Les titres de la partie.
	for t in _match_titles():
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", UiTheme.parch(10))
		card.custom_minimum_size = Vector2(330, 0)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 12)
		card.add_child(h)
		h.add_child(WeaponIcon.new(t[0], 44))
		var tv := VBoxContainer.new()
		tv.add_theme_constant_override("separation", -4)
		h.add_child(tv)
		tv.add_child(UiTheme.ink(t[1], 23, UiTheme.heavy_font()))
		tv.add_child(UiTheme.ink(t[2], 18, UiTheme.body_font()))
		_titles.add_child(card)
	_end_first.grab_focus()


func _what(sim: Simulation, slot: int) -> String:
	match sim.mode:
		"colline":
			return "%d s" % sim.scores[slot]
		"course":
			var laps := sim.race_lap(slot)
			if laps >= _cfg.race_laps:
				return "arrivé"
			return "%d tour%s" % [laps, "s" if laps > 1 else ""]
	return str(sim.scores[slot])


## Trois titres tirés de la manche : [icône, titre, détail].
func _match_titles() -> Array:
	var out := []
	# 1. L'arme qui a le plus coulé, et qui la maniait.
	var best_n := 0
	var best_slot := -1
	var best_cause := ""
	for slot in _kills_by:
		var by: Dictionary = _kills_by[slot]
		for cause in by:
			var n: int = by[cause]
			# Une arme spéciale passe devant la bordée de base à égalité.
			if n > best_n or (n == best_n and cause != "boulet" and best_cause == "boulet"):
				best_n = n
				best_slot = slot
				best_cause = cause
	if best_slot >= 0 and best_cause != "":
		out.append([UiTheme.CAUSE_ICON.get(best_cause, "bordees"), UiTheme.CAUSE_TITLE.get(best_cause, "Canonnier en chef"),
			"%s · %d navire%s coulé%s" % [Palette.name_of(best_slot), best_n, "s" if best_n > 1 else "", "s" if best_n > 1 else ""]])
	# 2. Celui qui a ouvert le plus de caisses.
	var top := _top(_pickups)
	if top[0] >= 0:
		out.append(["caisse", "Pilleur d'épaves", "%s · %d caisse%s ouverte%s" % [Palette.name_of(top[0]), top[1], "s" if top[1] > 1 else "", "s" if top[1] > 1 else ""]])
	# 3. Celui qui a coulé le plus souvent.
	top = _top(_deaths)
	if top[0] >= 0:
		out.append(["naufrage", "Toujours à l'eau", "%s · coulé %d fois" % [Palette.name_of(top[0]), top[1]]])
	return out


func _top(d: Dictionary) -> Array:
	var who := -1
	var n := 0
	for k in d:
		if d[k] > n:
			n = d[k]
			who = k
	return [who, n]


func hide_end() -> void:
	_end_root.visible = false


# --- Pause ---------------------------------------------------------------------

func _build_pause(root: Control) -> void:
	_pause_root = _shade(root, 0.6)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pause_root.add_child(center)
	var panel := PanelContainer.new()
	var sb := UiTheme.wood(UiTheme.BRASS, 18, 4, 0.97)
	sb.set_content_margin_all(34)
	panel.add_theme_stylebox_override("panel", sb)
	center.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(v)
	var title := UiTheme.title("Pause", 72, UiTheme.CREAM)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(title)
	_pause_message = UiTheme.label("", 22, Color("ffd27a"))
	_pause_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_pause_message)
	_resume_button = _button("Reprendre", v)
	_resume_button.pressed.connect(func() -> void: resume_pressed.emit())
	_button("Recommencer", v).pressed.connect(func() -> void: restart_pressed.emit())
	_button("Changer de carte ou de mode", v).pressed.connect(func() -> void: menu_pressed.emit())
	_button("Quitter le jeu", v).pressed.connect(func() -> void: quit_pressed.emit())
	_gap(v, 8)
	v.add_child(UiTheme.hints([["LT RT", "principale"], ["A", "secondaire"]]))
	var kb := UiTheme.label("Clavier : Z Q S D, J et L flancs, K avant, I arrière", 16, Color(UiTheme.CREAM, 0.7), UiTheme.body_font())
	kb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(kb)


func show_pause(visible_state: bool, message: String = "") -> void:
	_pause_root.visible = visible_state
	_pause_message.text = message
	_pause_message.visible = message != ""
	if visible_state:
		_resume_button.grab_focus()


# --- Outils ----------------------------------------------------------------------

func _full(parent: Control) -> Control:
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(c)
	return c


## Voile sombre plein écran, plus dense sur les bords.
func _shade(parent: Control, alpha: float) -> Control:
	var bg := TextureRect.new()
	var g := GradientTexture2D.new()
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.5, 0.45)
	g.fill_to = Vector2(1.1, 1.1)
	var grad := Gradient.new()
	grad.set_color(0, Color(0.02, 0.09, 0.12, alpha * 0.65))
	grad.set_color(1, Color(0.01, 0.04, 0.07, minf(1.0, alpha * 1.4)))
	g.gradient = grad
	g.width = 256
	g.height = 256
	bg.texture = g
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.visible = false
	parent.add_child(bg)
	return bg


func _gap(parent: Control, h: float) -> void:
	var g := Control.new()
	g.custom_minimum_size = Vector2(0, h)
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(g)


func _button(text: String, parent: Control) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(300, 58)
	b.add_theme_font_size_override("font_size", 24)
	parent.add_child(b)
	return b


## Portraits des capitaines : chaque figurine filmée de trois quarts dans un petit studio,
## rendue une fois (on refait les portraits quand les couleurs changent en équipes).
func _make_portraits() -> void:
	for vp in _portrait_vps:
		vp.queue_free()
	_portrait_vps.clear()
	_portraits.clear()
	for slot in 4:
		var vp := SubViewport.new()
		vp.size = Vector2i(256, 256)
		vp.own_world_3d = true
		vp.transparent_bg = true
		vp.msaa_3d = Viewport.MSAA_4X
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(vp)
		var cap := ToyModels.captain(slot)
		cap.rotation.y = -0.45
		vp.add_child(cap)
		var cam := Camera3D.new()
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		cam.size = 0.62
		vp.add_child(cam)
		cam.look_at_from_position(Vector3(2.0, 0.85, 0.0), Vector3(0, 0.6, 0))
		var sun := DirectionalLight3D.new()
		sun.light_color = Color("ffe2b8")
		sun.light_energy = 1.1
		sun.rotation_degrees = Vector3(-35, 50, 0)
		vp.add_child(sun)
		var env := Environment.new()
		env.background_mode = Environment.BG_CLEAR_COLOR
		env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color = Color("8fa9c4")
		env.ambient_light_energy = 0.6
		var we := WorldEnvironment.new()
		we.environment = env
		vp.add_child(we)
		_portrait_vps.append(vp)
		_portraits.append(vp.get_texture())
	# Les figurines ne bougent pas : quelques images suffisent, ensuite on arrête de les filmer.
	get_tree().create_timer(0.5).timeout.connect(func() -> void:
		for vp in _portrait_vps:
			if is_instance_valid(vp):
				vp.render_target_update_mode = SubViewport.UPDATE_DISABLED)


# --- Petits éléments dessinés -------------------------------------------------------

## Médaillon d'un capitaine : laiton, anneau de couleur, figurine sur fond crème.
class Medallion extends Control:
	var tex: Texture2D
	var col: Color = Color.WHITE
	var empty: bool = false
	var small: bool = false

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var r := minf(size.x, size.y) * 0.5
		var c := size * 0.5
		var ring := col if not empty else Color("6b5a44")
		draw_circle(c + Vector2(0, r * 0.06), r, Color(0, 0, 0, 0.4))
		draw_circle(c, r, UiTheme.BRASS)
		draw_circle(c, r * 0.93, ring)
		draw_circle(c, r * 0.82, Color("e9d5a8") if not empty else Color("4a3d2e"))
		if tex != null:
			var k := r * 0.86
			draw_texture_rect(tex, Rect2(c - Vector2(k, k * 1.05), Vector2(k, k) * 2.0), false,
				Color.WHITE if not empty else Color(0.3, 0.3, 0.3, 0.85))
		draw_arc(c, r * 0.87, 0, TAU, 64, ring, r * 0.1)


## Symbole d'une arme, dans une case de la taille voulue.
class WeaponIcon extends Control:
	var weapon: String

	func _init(p_weapon: String, px: float) -> void:
		weapon = p_weapon
		custom_minimum_size = Vector2(px, px)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var col := UiTheme.INK
		match weapon:
			"flammes", "feu":
				col = Color("d8541f")
			"mines", "mortier":
				col = Color("2b2b2e")
			"appat":
				col = Color("5a2a6a")
			"caisse":
				# Une caisse de bois cerclée.
				var r := size.x * 0.36
				var c := size * 0.5
				draw_rect(Rect2(c - Vector2(r, r), Vector2(r, r) * 2.0), Color("b07a3c"))
				draw_rect(Rect2(c - Vector2(r, r), Vector2(r, r) * 2.0), Color("5c3a22"), false, r * 0.18)
				draw_line(c - Vector2(r, r), c + Vector2(r, r), Color("5c3a22"), r * 0.18)
				draw_line(c + Vector2(-r, r), c + Vector2(r, -r), Color("5c3a22"), r * 0.18)
				return
			"baril":
				# Un baril de poudre, cerclé de rouge, mèche allumée.
				var c := size * 0.5
				var r := size.x * 0.36
				draw_rect(Rect2(c + Vector2(-r * 0.7, -r * 0.6), Vector2(r * 1.4, r * 1.5)), Color("7a4a26"))
				draw_line(c + Vector2(-r * 0.7, -r * 0.1), c + Vector2(r * 0.7, -r * 0.1), Color("b23a28"), r * 0.26)
				draw_line(c + Vector2(-r * 0.7, r * 0.55), c + Vector2(r * 0.7, r * 0.55), Color("3a2414"), r * 0.14)
				draw_line(c + Vector2(r * 0.15, -r * 0.6), c + Vector2(r * 0.4, -r * 1.0), Color("3a2414"), r * 0.12)
				draw_circle(c + Vector2(r * 0.45, -r * 1.05), r * 0.2, Color("f2a23a"))
				return
			"naufrage":
				# Un mât qui s'enfonce, des bulles.
				var c := size * 0.5
				var r := size.x * 0.4
				draw_line(c + Vector2(-r * 0.2, -r), c + Vector2(r * 0.1, r * 0.45), Color("5c3a22"), r * 0.14)
				draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.15, -r * 0.85), c + Vector2(r * 0.6, -r * 0.45), c + Vector2(-r * 0.05, -r * 0.1)]), Color("f4ead2"))
				draw_line(c + Vector2(-r, r * 0.5), c + Vector2(r, r * 0.5), Color("2f6f8a"), r * 0.16)
				draw_arc(c + Vector2(r * 0.55, r * 0.05), r * 0.13, 0, TAU, 12, Color("2f6f8a"), r * 0.07)
				draw_arc(c + Vector2(r * 0.75, -r * 0.3), r * 0.09, 0, TAU, 12, Color("2f6f8a"), r * 0.06)
				return
		WeaponIcons.draw(self, weapon, size * 0.5, size.x * 0.4, col)


## Icône d'un mode de jeu, dessinée : épées, drapeaux, œil, damier, coffre.
class ModeIcon extends Control:
	var mode: String = "ffa"

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var s := minf(size.x, size.y) * 0.5
		var c := size * 0.5
		var bone := Color("e9dcc0")
		match mode:
			"ffa":
				draw_line(c + Vector2(-s, -s) * 0.8, c + Vector2(s, s) * 0.55, bone, s * 0.16)
				draw_line(c + Vector2(s, -s) * 0.8, c + Vector2(-s, s) * 0.55, bone, s * 0.16)
				draw_line(c + Vector2(s * 0.25, s * 0.85), c + Vector2(s * 0.85, s * 0.25), UiTheme.BRASS, s * 0.2)
				draw_line(c + Vector2(-s * 0.25, s * 0.85), c + Vector2(-s * 0.85, s * 0.25), UiTheme.BRASS, s * 0.2)
			"equipes":
				draw_line(c + Vector2(-s * 0.6, -s * 0.9), c + Vector2(-s * 0.6, s), bone, s * 0.1)
				draw_colored_polygon(PackedVector2Array([c + Vector2(-s * 0.55, -s * 0.85), c + Vector2(s * 0.45, -s * 0.85), c + Vector2(s * 0.2, -s * 0.5), c + Vector2(s * 0.45, -s * 0.15), c + Vector2(-s * 0.55, -s * 0.15)]), Palette.TEAM_MAIN[0])
				draw_line(c + Vector2(s * 0.7, -s * 0.5), c + Vector2(s * 0.7, s), bone, s * 0.1)
				draw_colored_polygon(PackedVector2Array([c + Vector2(s * 0.65, -s * 0.45), c + Vector2(-s * 0.3, -s * 0.45), c + Vector2(-s * 0.05, -s * 0.1), c + Vector2(-s * 0.3, s * 0.25), c + Vector2(s * 0.65, s * 0.25)]), Palette.TEAM_MAIN[1])
			"colline":
				var pts := PackedVector2Array()
				for i in 17:
					var t := float(i) / 16.0
					pts.append(c + Vector2(lerpf(-s, s, t), -sin(t * PI) * s * 0.6))
				for i in range(15, 0, -1):
					var t := float(i) / 16.0
					pts.append(c + Vector2(lerpf(-s, s, t), sin(t * PI) * s * 0.6))
				draw_colored_polygon(pts, Color("e8b82e"))
				draw_circle(c, s * 0.36, Color("3a1d3f"))
				draw_line(c + Vector2(0, -s * 0.3), c + Vector2(0, s * 0.3), Color("e8b82e"), s * 0.1)
			"course":
				draw_line(c + Vector2(-s * 0.75, -s * 0.9), c + Vector2(-s * 0.75, s), bone, s * 0.12)
				var cell := s * 0.38
				for row in 3:
					for k in 4:
						var p := c + Vector2(-s * 0.68 + k * cell, -s * 0.85 + row * cell)
						draw_rect(Rect2(p, Vector2(cell, cell)), Color("2b2b2e") if (row + k) % 2 == 0 else Color("f4ead2"))
			"drapeau":
				var body := Rect2(c + Vector2(-s * 0.85, -s * 0.2), Vector2(s * 1.7, s * 1.0))
				draw_rect(body, Color("8a5a35"))
				draw_circle(c + Vector2(0, -s * 0.2), s * 0.85, Color("8a5a35"), true)
				draw_rect(Rect2(c + Vector2(-s * 0.9, -s * 0.2), Vector2(s * 1.8, s * 1.1)), Color("8a5a35"))
				draw_rect(Rect2(c + Vector2(-s * 0.9, -s * 1.1), Vector2(s * 1.8, s * 0.6)), Color(0, 0, 0, 0))
				draw_line(c + Vector2(-s * 0.9, -s * 0.15), c + Vector2(s * 0.9, -s * 0.15), UiTheme.BRASS, s * 0.12)
				draw_line(c + Vector2(-s * 0.45, -s * 0.9), c + Vector2(-s * 0.45, s * 0.9), UiTheme.BRASS, s * 0.12)
				draw_line(c + Vector2(s * 0.45, -s * 0.9), c + Vector2(s * 0.45, s * 0.9), UiTheme.BRASS, s * 0.12)
				draw_rect(Rect2(c + Vector2(-s * 0.13, -s * 0.05), Vector2(s * 0.26, s * 0.32)), UiTheme.BRASS)
