class_name Hud
extends CanvasLayer
## Cartouches des joueurs en bas d'écran, aide en haut, menu de pause.

signal resume_pressed
signal restart_pressed
signal quit_pressed

var _cards: Array[Dictionary] = []
var _pause_root: Control
var _pause_message: Label
var _resume_button: Button
var _cfg: GameConfig


func setup(cfg: GameConfig) -> void:
	_cfg = cfg
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	# Bandeau sombre derrière le titre et l'aide (ils passent au-dessus des remparts).
	var band := ColorRect.new()
	band.color = Color(0.05, 0.07, 0.09, 0.55)
	band.set_anchors_preset(Control.PRESET_TOP_WIDE)
	band.custom_minimum_size = Vector2(0, 52)
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(band)
	# Titre et aide
	var title := _label("BASSIN D'ESSAI  ·  entraînement libre", 22, Color("f4ead2"))
	title.position = Vector2(24, 14)
	root.add_child(title)
	var help := _label("Stick : naviguer    Gâchettes : tirer à gauche / à droite    Start : pause", 18, Color(1, 1, 1, 0.8))
	help.set_anchors_preset(Control.PRESET_TOP_WIDE)
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	help.offset_right = -24
	help.offset_top = 16
	root.add_child(help)
	# Bande des cartouches
	var bar := HBoxContainer.new()
	bar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	bar.grow_horizontal = Control.GROW_DIRECTION_BOTH
	bar.grow_vertical = Control.GROW_DIRECTION_BEGIN
	bar.position.y = -14
	bar.add_theme_constant_override("separation", 18)
	bar.alignment = BoxContainer.ALIGNMENT_CENTER
	root.add_child(bar)
	for slot in 4:
		_cards.append(_make_card(bar, slot))
	_build_pause(root)


func refresh(sim: Simulation, slot_devices: Dictionary) -> void:
	for slot in 4:
		var card := _cards[slot]
		var s := sim.get_ship(slot)
		var joined := s != null
		(card["bars"] as Control).visible = joined
		var status: Label = card["status"]
		var name_label: Label = card["name"]
		var panel: PanelContainer = card["panel"]
		panel.modulate = Color(1, 1, 1, 1.0 if joined else 0.55)
		if not joined:
			name_label.text = Palette.player_label(slot)
			status.text = "Appuyez sur A pour rejoindre"
			continue
		var device: String = slot_devices.get(slot, "")
		var suffix := "  (clavier)" if device == "kb" else ""
		if device == "":
			suffix = "  (manette débranchée)"
		name_label.text = Palette.player_label(slot) + suffix
		(card["hull"] as ProgressBar).value = s.hull / _cfg.ship_hull * 100.0
		(card["left"] as ProgressBar).value = (1.0 - s.cd_left / _cfg.cannon_cooldown) * 100.0
		(card["right"] as ProgressBar).value = (1.0 - s.cd_right / _cfg.cannon_cooldown) * 100.0
		if not s.alive:
			status.text = "Coulé ! Retour dans %d s" % ceili(maxf(0.0, s.respawn_timer))
		else:
			status.text = "Grappin : à l'étape 1b"


func show_pause(visible_state: bool, message: String = "") -> void:
	_pause_root.visible = visible_state
	_pause_message.text = message
	_pause_message.visible = message != ""
	if visible_state:
		_resume_button.grab_focus()


func _make_card(parent: Control, slot: int) -> Dictionary:
	var col := Palette.color(slot)
	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.09, 0.11, 0.78)
	sb.border_color = col
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(12)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 8
	sb.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", sb)
	panel.custom_minimum_size = Vector2(300, 0)
	parent.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 5)
	panel.add_child(v)
	var name_label := _label(Palette.player_label(slot), 21, col.lightened(0.25))
	v.add_child(name_label)
	var bars := VBoxContainer.new()
	bars.add_theme_constant_override("separation", 4)
	v.add_child(bars)
	var hull := _bar(col, 16)
	bars.add_child(_row("Coque", hull))
	var cannons := HBoxContainer.new()
	cannons.add_theme_constant_override("separation", 8)
	var left := _bar(Color("f4ead2"), 10)
	var right := _bar(Color("f4ead2"), 10)
	left.fill_mode = ProgressBar.FILL_END_TO_BEGIN
	cannons.add_child(_label("<", 18, Color(1, 1, 1, 0.8)))
	cannons.add_child(left)
	cannons.add_child(right)
	cannons.add_child(_label(">", 18, Color(1, 1, 1, 0.8)))
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bars.add_child(cannons)
	var status := _label("", 15, Color(1, 1, 1, 0.65))
	v.add_child(status)
	return {"panel": panel, "name": name_label, "bars": bars, "hull": hull, "left": left, "right": right, "status": status}


func _row(text: String, bar: ProgressBar) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	var l := _label(text, 15, Color(1, 1, 1, 0.75))
	l.custom_minimum_size = Vector2(56, 0)
	h.add_child(l)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(bar)
	return h


func _bar(fill: Color, height: float) -> ProgressBar:
	var b := ProgressBar.new()
	b.show_percentage = false
	b.custom_minimum_size = Vector2(60, height)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(1, 1, 1, 0.12)
	bg.set_corner_radius_all(4)
	var fg := StyleBoxFlat.new()
	fg.bg_color = fill
	fg.set_corner_radius_all(4)
	b.add_theme_stylebox_override("background", bg)
	b.add_theme_stylebox_override("fill", fg)
	b.value = 100.0
	return b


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
	_button("Quitter le jeu", v).pressed.connect(func() -> void: quit_pressed.emit())


func _button(text: String, parent: Control) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(320, 56)
	b.add_theme_font_size_override("font_size", 24)
	parent.add_child(b)
	return b
