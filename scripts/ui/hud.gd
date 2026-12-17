class_name Hud
extends CanvasLayer
## Cartouches des joueurs en bas d'écran, aide en haut, menu de pause.

signal resume_pressed
signal restart_pressed
signal quit_pressed
signal mode_chosen(mode: String)
signal replay_pressed
signal menu_pressed
signal arena_toggled

const MODE_NAMES := {"ffa": "Chacun pour soi", "equipes": "Équipes 2 contre 2", "colline": "L'Œil du kraken", "course": "Le tour du kraken", "drapeau": "Coffres volés"}

var _cards: Array[PlayerCard] = []
var _pause_root: Control
var _pause_message: Label
var _resume_button: Button
var _cfg: GameConfig
var _title: Label
var _arena_name: String = ""
var _portrait_team: bool = false
var _playing: bool = false
var _center: Label
var _count: Label
var _news: Label
var _menu_root: Control
var _menu_first: Button
var _arena_button: Button
var _end_root: Control
var _end_title: Label
var _end_list: VBoxContainer
var _end_first: Button


func setup(cfg: GameConfig, arena_name: String = "Bassin d'essai") -> void:
	_cfg = cfg
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	# Bandeau sombre derrière le titre et l'aide (ils passent au-dessus des remparts).
	var band := ColorRect.new()
	band.color = Color(0.05, 0.07, 0.09, 0.55)
	band.set_anchors_preset(Control.PRESET_TOP_WIDE)
	band.custom_minimum_size = Vector2(0, 40)
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(band)
	# Titre et aide
	_arena_name = arena_name
	_title = _label(arena_name.to_upper() + "  ·  entraînement libre", 18, Color("f4ead2"))
	_title.position = Vector2(20, 9)
	root.add_child(_title)
	# Chrono et score, au centre du bandeau.
	_center = _label("", 22, Color("f4ead2"))
	_center.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_center.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_center.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_center.offset_top = 5
	root.add_child(_center)
	# Nouvelles de la manche (qui porte un coffre), juste sous le bandeau.
	_news = _label("", 20, Color("ffd27a"))
	_news.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_news.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_news.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_news.offset_top = 46
	_news.add_theme_constant_override("outline_size", 8)
	_news.add_theme_color_override("font_outline_color", Color(0.05, 0.07, 0.09, 0.85))
	root.add_child(_news)
	# Compte à rebours du départ de la course, en grand au milieu de l'écran.
	_count = _label("", 120, Color("ffd27a"))
	_count.set_anchors_preset(Control.PRESET_CENTER)
	_count.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_count.grow_vertical = Control.GROW_DIRECTION_BOTH
	_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_count.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_count.offset_top = -160
	_count.add_theme_constant_override("outline_size", 14)
	_count.add_theme_color_override("font_outline_color", Color(0.05, 0.07, 0.09, 0.8))
	root.add_child(_count)
	var help := _label("Gâchettes (J L) : flancs    A (K) : arme d'avant    B (I) : arme d'arrière", 16, Color(1, 1, 1, 0.8))
	help.set_anchors_preset(Control.PRESET_TOP_WIDE)
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	help.offset_right = -24
	help.offset_top = 10
	root.add_child(help)
	# Bande des cartouches
	var bar := HBoxContainer.new()
	bar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	bar.grow_horizontal = Control.GROW_DIRECTION_BOTH
	bar.grow_vertical = Control.GROW_DIRECTION_BEGIN
	bar.position.y = -6
	bar.add_theme_constant_override("separation", 26)
	bar.alignment = BoxContainer.ALIGNMENT_CENTER
	root.add_child(bar)
	for slot in 4:
		var card := PlayerCard.new(slot)
		card.portrait = _portrait(slot)
		bar.add_child(card)
		_cards.append(card)
	_build_pause(root)
	_build_menu(root)
	_build_end(root)


func refresh(sim: Simulation, slot_devices: Dictionary) -> void:
	for slot in 4:
		var card := _cards[slot]
		var s := sim.get_ship(slot)
		card.joined = s != null
		if s == null:
			card.device_note = ""
			continue
		var device: String = slot_devices.get(slot, "")
		card.device_note = "  · clavier" if device == "kb" else ("  · ordinateur" if device.begins_with("bot") else "")
		if device == "":
			card.device_note = "  · manette débranchée"
		card.hull = s.hull / _cfg.ship_hull
		card.alive = s.alive
		card.score = sim.scores[slot] if _playing else -1
		if _playing and sim.mode == "course":
			card.score = sim.race_rank(slot)
		var c_main := _cfg.base_cooldown if s.main == "" else (_cfg.javelin_cooldown if s.main == "javelots" else (_cfg.chain_cooldown if s.main == "rames" else (_cfg.mortar_cooldown if s.main == "mortier" else _cfg.cannon_cooldown)))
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


## Bandeau du haut : chrono, score, et l'annonce des ponts-levis par-dessus.
func refresh_match(sim: Simulation, playing: bool) -> void:
	_refresh_match(sim, playing)
	if not playing or sim.arena.drawbridges.is_empty():
		return
	match sim.drawbridge_phase:
		"warn":
			_news.text = "La cloche sonne : les ponts-levis vont se baisser !"
		"lowering":
			_news.text = "Les ponts-levis se baissent : canaux de l'est et de l'ouest fermés"
		"raising":
			_news.text = "Les ponts-levis se lèvent"


func _refresh_match(sim: Simulation, playing: bool) -> void:
	_playing = playing
	_count.text = ""
	_news.text = ""
	if not playing:
		_center.text = ""
		return
	var t := ceili(sim.time_left)
	var clock := "%d:%02d" % [t / 60, t % 60]
	if sim.overtime:
		clock = "PROLONGATION : le prochain coffre gagne" if sim.mode == "drapeau" else "PROLONGATION : le prochain naufrage gagne"
	if sim.mode == "course":
		if sim.race_countdown > 0.0:
			_count.text = str(ceili(sim.race_countdown))
		elif sim.tick * sim.dt < _cfg.race_countdown + 1.0:
			_count.text = "PARTEZ !"
		var lead := -1
		for s in sim.ships:
			if sim.race_rank(s.slot) == 1:
				lead = s.slot
		var lap := 1
		if lead >= 0:
			lap = mini(sim.race_lap(lead) + 1, _cfg.race_laps)
		var who := (Palette.name_of(lead) + " en tête") if lead >= 0 else ""
		_center.text = "%s   ·   %s   ·   tour %d / %d" % [clock, who, lap, _cfg.race_laps]
	elif sim.mode == "colline":
		var who := "personne ne tient l'Œil"
		if sim.hill_holder >= 0:
			who = Palette.name_of(sim.hill_holder) + " tient l'Œil"
		elif sim.hill_holder == -2:
			who = "l'Œil est disputé"
		_center.text = "%s   ·   %s   ·   il bouge dans %d s" % [clock, who, ceili(sim.hill_timer)]
	elif sim.mode == "drapeau":
		var news := "premiers à %d coffres" % _cfg.flag_target
		for team in 2:
			var c := sim.flag_carrier[team]
			if c >= 0:
				news = "%s porte le coffre %s" % [Palette.name_of(c), "rouge" if team == 0 else "bleu"]
			elif not sim.flag_at_home(team):
				news = "le coffre %s est à l'eau" % ("rouge" if team == 0 else "bleu")
		_center.text = "ROUGE %d   ·   %s   ·   %d BLEU" % [sim.team_scores[0], clock, sim.team_scores[1]]
		_news.text = news
	elif sim.mode == "equipes":
		_center.text = "ROUGE %d   ·   %s   ·   %d BLEU" % [sim.team_scores[0], clock, sim.team_scores[1]]
	else:
		_center.text = clock + "   ·   premier à %d naufrages" % _cfg.ffa_target


func set_mode(mode: String) -> void:
	_title.text = _arena_name.to_upper() + "  ·  " + MODE_NAMES.get(mode, "entraînement libre")
	# Les capitaines changent de couleur en équipes : on refait les portraits.
	if _portrait_team != Palette.team_mode:
		_portrait_team = Palette.team_mode
		for slot in 4:
			_cards[slot].portrait = _portrait(slot)


## Nouvelle carte choisie dans le menu.
func set_arena(arena_name: String) -> void:
	_arena_name = arena_name
	_show_arena_name()


func _show_arena_name() -> void:
	if _arena_button != null:
		_arena_button.text = "◂   Carte : %s   ▸" % _arena_name


func focus_arena() -> void:
	_arena_button.grab_focus()


func show_menu(visible_state: bool) -> void:
	_menu_root.visible = visible_state
	if visible_state:
		_end_root.visible = false
		_pause_root.visible = false
		_menu_first.grab_focus()


func show_end(sim: Simulation) -> void:
	_end_root.visible = true
	for c in _end_list.get_children():
		c.queue_free()
	if sim.team_mode():
		_end_title.text = Palette.TEAM_NAMES[sim.winner].to_upper() + " GAGNE !"
		_end_title.add_theme_color_override("font_color", Palette.TEAM_MAIN[sim.winner].lightened(0.25))
		for team in [sim.winner, 1 - sim.winner]:
			var names: Array[String] = []
			for s in sim.ships:
				if sim.teams[s.slot] == team:
					names.append("%s %d" % [Palette.name_of(s.slot), sim.scores[s.slot]])
			var what_t := _sinks(sim.team_scores[team])
			if sim.mode == "drapeau":
				what_t = "%d coffre%s rapporté%s" % [sim.team_scores[team], "s" if sim.team_scores[team] > 1 else "", "s" if sim.team_scores[team] > 1 else ""]
			var row := _label("%s : %s   (%s)" % [Palette.TEAM_NAMES[team], what_t, ", ".join(names)], 24, Palette.TEAM_MAIN[team].lightened(0.3))
			row.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			_end_list.add_child(row)
	else:
		_end_title.text = Palette.name_of(sim.winner).to_upper() + " GAGNE !"
		_end_title.add_theme_color_override("font_color", Palette.color(sim.winner).lightened(0.25))
		var order: Array[ShipState] = sim.ships.duplicate()
		if sim.mode == "course":
			order.sort_custom(func(a: ShipState, b: ShipState) -> bool: return sim.race_progress(a.slot) > sim.race_progress(b.slot))
		else:
			order.sort_custom(func(a: ShipState, b: ShipState) -> bool: return sim.scores[a.slot] > sim.scores[b.slot])
		for s in order:
			var what := ("%d s dans l'Œil" % sim.scores[s.slot]) if sim.mode == "colline" else _sinks(sim.scores[s.slot])
			if sim.mode == "course":
				what = _race_line(sim, s.slot)
			var row := _label("%s : %s" % [Palette.name_of(s.slot), what], 24, Palette.color(s.slot).lightened(0.3))
			row.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			_end_list.add_child(row)
	_end_first.grab_focus()


func _race_line(sim: Simulation, slot: int) -> String:
	var laps := sim.race_lap(slot)
	if laps >= _cfg.race_laps:
		return "arrivé"
	var n := sim.arena.race_gates.size()
	var gates := sim.race_passed[slot] % n
	return "%d tour%s et %d porte%s sur %d" % [laps, "s" if laps > 1 else "", gates, "s" if gates > 1 else "", n]


func _sinks(n: int) -> String:
	return "%d naufrage%s" % [n, "s" if n > 1 else ""]


func hide_end() -> void:
	_end_root.visible = false


func show_pause(visible_state: bool, message: String = "") -> void:
	_pause_root.visible = visible_state
	_pause_message.text = message
	_pause_message.visible = message != ""
	if visible_state:
		_resume_button.grab_focus()


func _label(text: String, size: int, col: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	l.add_theme_constant_override("shadow_offset_x", 1)
	l.add_theme_constant_override("shadow_offset_y", 2)
	return l


func _build_pause(root: Control) -> void:
	_pause_root = ColorRect.new()
	(_pause_root as ColorRect).color = Color(0, 0, 0, 0.6)
	_pause_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pause_root.visible = false
	root.add_child(_pause_root)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pause_root.add_child(center)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(v)
	var title := _label("Pause", 48, Color("f4ead2"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(title)
	_pause_message = _label("", 22, Color("ffd27a"))
	_pause_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_pause_message)
	_resume_button = _button("Reprendre", v)
	_resume_button.pressed.connect(func() -> void: resume_pressed.emit())
	_button("Recommencer", v).pressed.connect(func() -> void: restart_pressed.emit())
	_button("Changer de mode", v).pressed.connect(func() -> void: menu_pressed.emit())
	_button("Quitter le jeu", v).pressed.connect(func() -> void: quit_pressed.emit())


func _overlay(root: Control, alpha: float) -> Array:
	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.05, 0.08, alpha)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.visible = false
	root.add_child(bg)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.add_child(center)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(v)
	return [bg, v]


func _build_menu(root: Control) -> void:
	var o := _overlay(root, 0.72)
	_menu_root = o[0]
	var v: VBoxContainer = o[1]
	var title := _label("MAELSTROM", 64, Color("f4ead2"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(title)
	var sub := _label("Choisis la carte et le mode  (flèches ou stick, puis A ou Entrée)", 20, Color("ffd27a"))
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(sub)
	# La carte : un bouton qui passe de l'une à l'autre ; la baie change derrière le menu.
	_arena_button = _button("", v)
	_arena_button.custom_minimum_size = Vector2(560, 44)
	_arena_button.pressed.connect(func() -> void: arena_toggled.emit())
	_show_arena_name()
	_menu_first = _mode_button(v, "Chacun pour soi", "premier à %d naufrages, ou le meilleur au bout de 3 minutes" % _cfg.ffa_target, "ffa")
	_mode_button(v, "Équipes 2 contre 2", "le nord contre le sud, premier camp à %d naufrages" % _cfg.team_target, "equipes")
	_mode_button(v, "L'Œil du kraken  (roi de la colline)", "reste seul dans le cercle doré ; il change de place toutes les 30 s ; premier à %d s" % _cfg.hill_target, "colline")
	_mode_button(v, "Le tour du kraken  (course)", "%d tours en passant les portes de bouées dans l'ordre ; les armes restent" % _cfg.race_laps, "course")
	_mode_button(v, "Coffres volés  (capture du drapeau)", "rouges contre bleus : vole le coffre adverse dans son repaire et rapporte-le au tien ; premiers à %d" % _cfg.flag_target, "drapeau")
	_button("Quitter le jeu", v).pressed.connect(func() -> void: quit_pressed.emit())


func _mode_button(v: Control, text: String, hint: String, mode: String) -> Button:
	var b := _button(text, v)
	b.custom_minimum_size = Vector2(560, 50)
	b.tooltip_text = hint
	var h := _label(hint, 15, Color(1, 1, 1, 0.7))
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(h)
	b.pressed.connect(func() -> void: mode_chosen.emit(mode))
	return b


func _build_end(root: Control) -> void:
	var o := _overlay(root, 0.55)
	_end_root = o[0]
	var v: VBoxContainer = o[1]
	_end_title = _label("", 60, Color("f4ead2"))
	_end_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_end_title)
	_end_list = VBoxContainer.new()
	_end_list.add_theme_constant_override("separation", 6)
	v.add_child(_end_list)
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 16)
	v.add_child(gap)
	_end_first = _button("Rejouer", v)
	_end_first.pressed.connect(func() -> void: replay_pressed.emit())
	_button("Changer de mode", v).pressed.connect(func() -> void: menu_pressed.emit())
	_button("Quitter le jeu", v).pressed.connect(func() -> void: quit_pressed.emit())


func _button(text: String, parent: Control) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(320, 56)
	b.add_theme_font_size_override("font_size", 24)
	parent.add_child(b)
	return b


## Portrait du capitaine : la figurine filmée de trois quarts dans un petit studio à part.
func _portrait(slot: int) -> Texture2D:
	var vp := SubViewport.new()
	vp.size = Vector2i(160, 160)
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
	return vp.get_texture()
