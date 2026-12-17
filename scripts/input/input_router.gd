class_name InputRouter
extends Node
## Relie chaque manette (et au plus un clavier) à une place de joueur, et
## transforme leur état en PlayerCommand à chaque tick.

signal joined(slot: int)
signal pause_requested
signal device_lost(slot: int)
signal device_back(slot: int)

const MAX_PLAYERS := 4
const KEYBOARD := "kb"

## Les nouvelles manettes peuvent-elles rejoindre ? (non pendant une pause)
var accept_joins: bool = true
var deadzone: float = 0.2
## place -> appareil ("pad:N" ou "kb")
var slot_device: Dictionary = {}
var _device_slot: Dictionary = {}
var _orphans: Array[int] = []
var _action_was_down: Dictionary = {}
## Dernier appareil qui a appuyé sur quelque chose (pour faire entrer celui qui choisit le mode).
var last_device: String = KEYBOARD


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Input.joy_connection_changed.connect(_on_joy_connection_changed)


func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton and event.pressed:
		last_device = "pad:%d" % event.device
	elif event is InputEventKey and event.pressed:
		last_device = KEYBOARD
	if event is InputEventJoypadButton and event.pressed:
		var key := "pad:%d" % event.device
		if event.button_index == JOY_BUTTON_START:
			if _device_slot.has(key):
				pause_requested.emit()
			return
		if event.button_index == JOY_BUTTON_A and not _device_slot.has(key):
			# Une manette rebranchée reprend sa place, même pendant la pause.
			if not _orphans.is_empty():
				_claim(key, _orphans.pop_front(), true)
			elif accept_joins:
				_join(key)
	elif event is InputEventKey and event.pressed and not event.echo:
		var k: int = event.physical_keycode
		if k == KEY_ESCAPE:
			pause_requested.emit()
		elif k in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE] and not _device_slot.has(KEYBOARD) and accept_joins:
			_join(KEYBOARD)


## Utilisé par le mode démonstration et les tests : occupe une place sans appareil.
func reserve(slot: int, device: String) -> void:
	_claim(device, slot, false)


func collect_commands() -> Dictionary:
	var out := {}
	for slot in slot_device.keys():
		var device: String = slot_device[slot]
		if device.begins_with("bot"):
			continue
		var c := PlayerCommand.new()
		var action_down := false
		var mine_down := false
		if device == KEYBOARD:
			c.move = _keyboard_move()
			c.fire_left = Input.is_physical_key_pressed(KEY_J)
			c.fire_right = Input.is_physical_key_pressed(KEY_L)
			action_down = Input.is_physical_key_pressed(KEY_K)
			mine_down = Input.is_physical_key_pressed(KEY_I)
		elif device.begins_with("pad:"):
			var id := int(device.substr(4))
			c.move = _pad_move(id)
			c.fire_left = Input.get_joy_axis(id, JOY_AXIS_TRIGGER_LEFT) > 0.4 or Input.is_joy_button_pressed(id, JOY_BUTTON_LEFT_SHOULDER)
			c.fire_right = Input.get_joy_axis(id, JOY_AXIS_TRIGGER_RIGHT) > 0.4 or Input.is_joy_button_pressed(id, JOY_BUTTON_RIGHT_SHOULDER)
			action_down = Input.is_joy_button_pressed(id, JOY_BUTTON_A)
			mine_down = Input.is_joy_button_pressed(id, JOY_BUTTON_B)
		# A : arme d'avant ; B : arme d'arrière (appuyer, ou tenir pour le feu, le mur...).
		c.front_pressed = action_down and not _action_was_down.get(slot, false)
		c.front_held = action_down
		_action_was_down[slot] = action_down
		c.rear_pressed = mine_down and not _action_was_down.get(slot + 10, false)
		c.rear_held = mine_down
		_action_was_down[slot + 10] = mine_down
		out[slot] = c
	return out


func _pad_move(id: int) -> Vector2:
	var v := Vector2(Input.get_joy_axis(id, JOY_AXIS_LEFT_X), Input.get_joy_axis(id, JOY_AXIS_LEFT_Y))
	if v.length() < deadzone:
		v = Vector2.ZERO
	else:
		# Zone morte radiale : on repart de 0 au bord de la zone morte.
		v = v.normalized() * clampf((v.length() - deadzone) / (1.0 - deadzone), 0.0, 1.0)
	var dpad := Vector2(
		float(Input.is_joy_button_pressed(id, JOY_BUTTON_DPAD_RIGHT)) - float(Input.is_joy_button_pressed(id, JOY_BUTTON_DPAD_LEFT)),
		float(Input.is_joy_button_pressed(id, JOY_BUTTON_DPAD_DOWN)) - float(Input.is_joy_button_pressed(id, JOY_BUTTON_DPAD_UP)))
	if dpad != Vector2.ZERO:
		v = dpad.normalized()
	return v


## ZQSD sur un clavier AZERTY (touches physiques W A S D), ou les flèches.
func _keyboard_move() -> Vector2:
	var v := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		v.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		v.y += 1.0
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		v.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		v.x += 1.0
	return v.normalized() if v != Vector2.ZERO else v


func _join(device: String) -> void:
	for slot in MAX_PLAYERS:
		if not slot_device.has(slot):
			_claim(device, slot, false)
			joined.emit(slot)
			return
	# Toutes les places sont prises : le nouveau joueur remplace un bot.
	for slot in MAX_PLAYERS:
		if is_bot(slot):
			_device_slot.erase(slot_device[slot])
			_claim(device, slot, false)
			joined.emit(slot)
			return


## Fait entrer un appareil précis (celui qui vient de choisir le mode).
func join_device(device: String) -> void:
	if not _device_slot.has(device):
		_join(device)


## Appareils des joueurs humains, dans l'ordre de leurs places.
func humans() -> Array[String]:
	var out: Array[String] = []
	var slots := slot_device.keys()
	slots.sort()
	for slot in slots:
		var d: String = slot_device[slot]
		if d != "" and not d.begins_with("bot"):
			out.append(d)
	return out


## Rend toutes les places des joueurs humains (l'équipage est refait au menu).
func release_humans() -> void:
	for slot in slot_device.keys():
		if not is_bot(slot):
			_device_slot.erase(slot_device[slot])
			slot_device.erase(slot)
	_orphans.clear()


## Rend toutes les places tenues par l'ordinateur.
func release_bots() -> void:
	for slot in slot_device.keys():
		if is_bot(slot):
			slot_device.erase(slot)
	_device_slot.erase("bot")


## Une place tenue par l'ordinateur.
func is_bot(slot: int) -> bool:
	return String(slot_device.get(slot, "")).begins_with("bot")


func _claim(device: String, slot: int, returning: bool) -> void:
	slot_device[slot] = device
	_device_slot[device] = slot
	if returning:
		device_back.emit(slot)


func _on_joy_connection_changed(device: int, connected: bool) -> void:
	var key := "pad:%d" % device
	if connected or not _device_slot.has(key):
		return
	var slot: int = _device_slot[key]
	_device_slot.erase(key)
	slot_device[slot] = ""
	_orphans.append(slot)
	device_lost.emit(slot)


func has_orphans() -> bool:
	return not _orphans.is_empty()
