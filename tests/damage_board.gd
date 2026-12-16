extends SceneTree
## Planche de contrôle : cinq navires, de neuf à presque coulé.
## Godot --path . --position 30000,30000 -s res://tests/damage_board.gd -- --out=fichier.png

var _views: Array = []
var _states: Array = []
var _frames := 0
var _out := "captures/apercu/degats.png"


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			_out = a.substr(6)
	var cfg := GameConfig.new()
	var root := Node3D.new()
	get_root().add_child(root)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("0b5d7a")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("7ec8e3")
	env.ambient_light_energy = 0.6
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new()
	we.environment = env
	root.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-56, -45, 0)
	sun.light_color = Color("fff2d6")
	sun.light_energy = 1.2
	sun.shadow_enabled = true
	root.add_child(sun)
	var water := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(80, 40)
	water.mesh = pm
	var wm := StandardMaterial3D.new()
	wm.albedo_color = Color("0e6a86")
	water.material_override = wm
	root.add_child(water)
	for i in 5:
		var s := ShipState.new()
		s.slot = i % 4
		s.hull = [100.0, 79.0, 59.0, 39.0, 15.0][i]
		s.pos = Vector2(-12.0 + i * 6.0, 0.0)
		s.prev_pos = s.pos
		s.heading = 0.0
		s.prev_heading = s.heading
		var v := ShipView.new()
		root.add_child(v)
		v.build(s.slot, cfg)
		_views.append(v)
		_states.append(s)
	var cam := Camera3D.new()
	cam.fov = 32
	cam.rotation_degrees = Vector3(-53, 0, 0)
	cam.position = Vector3(0, 34.0 * sin(deg_to_rad(53)), 34.0 * cos(deg_to_rad(53)))
	root.add_child(cam)
	cam.make_current()


func _process(delta: float) -> bool:
	for i in _views.size():
		_views[i].sync(_states[i], 1.0, delta)
	_frames += 1
	if _frames == 90:
		var img := get_root().get_texture().get_image()
		img.save_png(_out)
		print("Planche : ", _out)
		return true
	return false
