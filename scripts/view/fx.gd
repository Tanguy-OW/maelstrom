class_name Fx
extends Node3D
## Effets visuels courts et lisibles : éclaboussures, impacts, fumée de canon.
## Tous déclenchés par les événements de la simulation.

var _sphere: SphereMesh
var _ring: TorusMesh
var _column: CylinderMesh
## Effets Effekseer (exemples officiels, licence MIT). Si l'extension
## manque, on retombe sur les effets faits maison.
var _efk_hit: Resource
var _efk_water: Resource
## Secousse demandée à la caméra (lue par WorldView).
var shake: float = 0.0


func _ready() -> void:
	_sphere = SphereMesh.new()
	_sphere.radius = 0.5
	_sphere.height = 1.0
	_sphere.radial_segments = 12
	_sphere.rings = 6
	_ring = TorusMesh.new()
	_ring.inner_radius = 0.42
	_ring.outer_radius = 0.5
	_column = CylinderMesh.new()
	_column.top_radius = 0.15
	_column.bottom_radius = 0.35
	_column.height = 1.0
	if ClassDB.class_exists("EffekseerEmitter3D"):
		_efk_hit = load("res://assets/effekseer/ToonHit.efkefc")
		_efk_water = load("res://assets/effekseer/ToonWater.efkefc")


func splash(p: Vector2, size: float = 1.0) -> void:
	var at := Vector3(p.x, 0.08, p.y)
	_puff(_ring, at, Color(1, 1, 1, 0.9), 0.4 * size, 2.2 * size, 0.6, 0.0)
	if _efk_water:
		# Gerbe d'eau cartoon, coupée avant qu'elle ne devienne un geyser.
		_efk(_efk_water, at, 0.45 * minf(size, 1.3), 0.3, 1.6)
	else:
		_puff(_column, at + Vector3(0, 0.4 * size, 0), Color(0.9, 0.97, 1.0, 0.85), 0.6 * size, 1.1 * size, 0.45, 0.6 * size)


func hit(p: Vector2) -> void:
	var at := Vector3(p.x, 0.8, p.y)
	# Éclair et étincelles cartoon (Effekseer), boule de feu, puis fumée.
	if _efk_hit:
		_efk(_efk_hit, at, 0.6)
	else:
		_puff(_sphere, at, Color(1.0, 1.0, 0.9, 1.0), 0.4, 1.4, 0.08, 0.0)
	_puff(_sphere, at, Color(1.0, 0.78, 0.2, 0.95), 0.5, 2.4, 0.3, 0.5)
	_puff(_sphere, at + Vector3(0.3, 0.2, 0.2), Color(1.0, 0.45, 0.12, 0.9), 0.4, 1.9, 0.35, 0.7)
	for i in 3:
		var off := Vector3(randf_range(-0.6, 0.6), 0.3, randf_range(-0.6, 0.6))
		_puff(_sphere, at + off, Color(0.32, 0.3, 0.3, 0.75), 0.5, randf_range(2.0, 2.8), randf_range(0.8, 1.1), 1.6)
	for i in 7:
		_debris(at, Vector3(randf_range(-1, 1), 0.0, randf_range(-1, 1)).normalized())
	shake = maxf(shake, 0.25)


func impact(p: Vector2) -> void:
	var at := Vector3(p.x, 0.8, p.y)
	_puff(_sphere, at, Color(0.75, 0.7, 0.6, 0.8), 0.3, 1.5, 0.5, 0.5)
	if _efk_hit:
		_efk(_efk_hit, at, 0.35)


func muzzle(p: Vector2, dir: Vector2) -> void:
	var d := Vector3(dir.x, 0.0, dir.y)
	for i in 3:
		var at := Vector3(p.x, 0.7, p.y) + d * (1.1 + 0.25 * i)
		_puff(_sphere, at, Color(0.92, 0.92, 0.9, 0.75), 0.3, 1.0 + 0.2 * i, 0.55, 0.4)
	if _efk_hit:
		# Éclair de bouche : la gerbe d'étincelles, petite, au ras du sabord.
		_efk(_efk_hit, Vector3(p.x, 0.7, p.y) + d * 1.0, 0.28, 0.0, 1.4)
	else:
		_puff(_sphere, Vector3(p.x, 0.7, p.y) + d * 1.0, Color(1.0, 0.85, 0.4, 0.9), 0.2, 0.7, 0.1, 0.0)


func sink(p: Vector2) -> void:
	var at := Vector3(p.x, 0.6, p.y)
	splash(p, 2.6)
	_puff(_sphere, at, Color(1.0, 1.0, 0.9, 1.0), 0.8, 3.0, 0.1, 0.0)
	_puff(_sphere, at, Color(1.0, 0.7, 0.18, 0.95), 1.0, 4.6, 0.45, 1.0)
	_puff(_sphere, at + Vector3(0.6, 0.3, -0.4), Color(1.0, 0.4, 0.1, 0.9), 0.8, 3.6, 0.5, 1.2)
	for i in 6:
		var off := Vector3(randf_range(-1.5, 1.5), 0.5, randf_range(-1.5, 1.5))
		_puff(_sphere, at + off, Color(0.28, 0.26, 0.26, 0.8), 0.8, randf_range(3.0, 4.2), randf_range(1.3, 1.8), 3.0)
	for i in 16:
		_debris(at, Vector3(randf_range(-1, 1), 0.0, randf_range(-1, 1)).normalized(), 2.2)
	# Tonneaux et caisses projetés, qui flottent un moment sur l'épave.
	for i in 4:
		_flotsam(p, "barrel" if i % 2 == 0 else "crate")
	shake = maxf(shake, 0.8)


func pop(p: Vector2, c: Color) -> void:
	_puff(_ring, Vector3(p.x, 0.1, p.y), Color(c, 0.9), 0.5, 4.0, 0.6, 0.0)


## Joue un effet Effekseer une fois, puis le libère. stop_after > 0 : au bout de
## ce temps l'effet s'aplatit en 0,15 s puis s'arrête.
func _efk(effect: Resource, at: Vector3, size: float, stop_after: float = 0.0, speed: float = 1.0) -> void:
	var e: Node3D = ClassDB.instantiate("EffekseerEmitter3D")
	e.set("effect", effect)
	e.set("autofree", true)
	e.set("speed", speed)
	add_child(e)
	e.position = at
	e.scale = Vector3.ONE * size
	e.call("play")
	if stop_after > 0.0:
		# L'effet continuerait de grandir : on le fait rentrer dans l'eau, puis on
		# l'arrête net. Le tween appartient à l'émetteur et disparaît avec lui.
		var tw := e.create_tween()
		tw.tween_interval(stop_after)
		tw.tween_property(e, "scale", Vector3(size * 1.1, 0.05, size * 1.1), 0.15).set_ease(Tween.EASE_IN)
		tw.tween_callback(Callable(e, "stop"))
		tw.tween_callback(e.queue_free)


func _puff(mesh: Mesh, at: Vector3, c: Color, from: float, to: float, dur: float, rise: float) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	var m := Palette.flat(c)
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	mi.position = at
	mi.scale = Vector3.ONE * from
	var tw := create_tween().set_parallel(true)
	tw.tween_property(mi, "scale", Vector3.ONE * to, dur).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(m, "albedo_color:a", 0.0, dur).set_ease(Tween.EASE_IN)
	if rise != 0.0:
		tw.tween_property(mi, "position:y", at.y + rise, dur)
	tw.chain().tween_callback(mi.queue_free)


## Planche projetée en cloche, qui retombe dans l'eau avec un petit plouf.
func _debris(at: Vector3, dir: Vector3, power: float = 1.0) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.16, 0.08, randf_range(0.35, 0.7))
	mi.mesh = bm
	mi.material_override = Palette.mat(Palette.WOOD if randf() < 0.7 else Palette.WOOD_DARK)
	add_child(mi)
	mi.position = at
	var dur := randf_range(0.6, 0.9) * sqrt(power)
	var dist := randf_range(1.2, 2.6) * power
	var peak := randf_range(1.2, 2.2) * power
	var target := at + dir * dist
	target.y = 0.0
	var tw := create_tween().set_parallel(true)
	tw.tween_method(func(t: float) -> void:
		var flat := at.lerp(target, t)
		flat.y = lerpf(at.y, 0.0, t) + peak * 4.0 * t * (1.0 - t)
		mi.position = flat, 0.0, 1.0, dur)
	tw.tween_property(mi, "rotation", Vector3(randf() * 9.0, randf() * 9.0, randf() * 9.0), dur)
	tw.chain().tween_callback(func() -> void:
		var pos2 := Vector2(mi.position.x, mi.position.z)
		mi.queue_free()
		_puff(_ring, Vector3(pos2.x, 0.06, pos2.y), Color(1, 1, 1, 0.8), 0.2, 0.9, 0.4, 0.0))


## Tonneau ou caisse projeté qui flotte quelques secondes puis coule.
func _flotsam(p: Vector2, model: String) -> void:
	var node := Kenney.instance(model)
	node.scale = Vector3.ONE * 0.55
	add_child(node)
	var dir := Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized()
	var start := Vector3(p.x, 0.8, p.y)
	var end := Vector3(p.x + dir.x * randf_range(1.5, 3.0), -0.15, p.y + dir.y * randf_range(1.5, 3.0))
	node.position = start
	var tw := create_tween()
	tw.tween_method(func(t: float) -> void:
		var q := start.lerp(end, t)
		q.y = lerpf(start.y, end.y, t) + 2.5 * 4.0 * t * (1.0 - t)
		node.position = q
		node.rotation = Vector3(t * 5.0, t * 3.0, 0), 0.0, 1.0, 0.8)
	tw.tween_property(node, "rotation", Vector3(0.3, randf() * TAU, 0.2), 0.4)
	tw.tween_interval(randf_range(2.5, 4.0))
	tw.tween_property(node, "position:y", -1.2, 1.2).set_ease(Tween.EASE_IN)
	tw.tween_callback(node.queue_free)
