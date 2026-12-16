class_name Hud
extends CanvasLayer
## Cartouches des joueurs en bas d'écran, aide en haut, menu de pause.

signal resume_pressed
signal restart_pressed
signal quit_pressed

var _cards: Array[PlayerCard] = []
var _pause_root: Control
var _pause_message: Label
var _resume_button: Button
var _cfg: GameConfig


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
	var title := _label(arena_name.to_upper() + "  ·  entraînement libre", 18, Color("f4ead2"))
	title.position = Vector2(20, 9)
	root.add_child(title)
	var help := _label("Gâchettes (J L) : tirer    A (K) : grappin    B (I) : mine    X (O) : objet", 16, Color(1, 1, 1, 0.8))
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
		card.left_ready = 1.0 - s.cd_left / _cfg.cannon_cooldown
		card.right_ready = 1.0 - s.cd_right / _cfg.cannon_cooldown
		card.alive = s.alive
		card.ammo = s.ammo
		card.ammo_max = _cfg.ammo_max
		card.hooked = s.hook_target >= 0 or s.hook_anchor_on
		card.hook_ready = 1.0 - s.hook_cd / _cfg.hook_cooldown
		card.item = s.item
		card.item_charges = s.item_charges
		card.effect = s.effect
		var dur := {"chaine": _cfg.chain_time, "flammes": _cfg.flames_time, "vitesse": _cfg.boost_time, "bouclier": _cfg.shield_time}
		card.effect_left = s.effect_time / dur.get(s.effect, 1.0)
		card.respawn_in = ceili(maxf(0.0, s.respawn_timer))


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
