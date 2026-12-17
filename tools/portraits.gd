## Rend les quatre capitaines en PNG transparents (maquettes d'interface).
## Godot --path . --windowed --position 30000,30000 -s res://tools/portraits.gd -- --out=/dossier
extends SceneTree

func _init() -> void:
	var out := "/tmp"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.substr(6)
	var vps: Array[SubViewport] = []
	for slot in 4:
		var vp := SubViewport.new()
		vp.size = Vector2i(512, 512)
		vp.own_world_3d = true
		vp.transparent_bg = true
		vp.msaa_3d = Viewport.MSAA_8X
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(vp)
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
		vps.append(vp)
	for i in 10:
		await process_frame
	for slot in 4:
		vps[slot].get_texture().get_image().save_png("%s/capitaine-%d.png" % [out, slot])
	quit()
