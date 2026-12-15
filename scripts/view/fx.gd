class_name Fx
extends Node3D
## Effets visuels courts et lisibles : éclaboussures, impacts, fumée de canon.
## Tous déclenchés par les événements de la simulation.

var _sphere: SphereMesh
var _ring: TorusMesh
var _column: CylinderMesh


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


func splash(p: Vector2, size: float = 1.0) -> void:
	var at := Vector3(p.x, 0.08, p.y)
	_puff(_ring, at, Color(1, 1, 1, 0.9), 0.4 * size, 2.2 * size, 0.6, 0.0)
	_puff(_column, at + Vector3(0, 0.4 * size, 0), Color(0.9, 0.97, 1.0, 0.85), 0.6 * size, 1.1 * size, 0.45, 0.6 * size)


func hit(p: Vector2) -> void:
	var at := Vector3(p.x, 0.7, p.y)
	_puff(_sphere, at, Color(1.0, 0.72, 0.25, 0.95), 0.3, 1.6, 0.25, 0.3)
	_puff(_sphere, at, Color(0.35, 0.3, 0.28, 0.7), 0.5, 2.2, 0.7, 1.2)
	for i in 4:
		var dir := Vector3(randf_range(-1, 1), 0.0, randf_range(-1, 1)).normalized()
		_debris(at, dir)


func impact(p: Vector2) -> void:
	var at := Vector3(p.x, 0.8, p.y)
	_puff(_sphere, at, Color(0.75, 0.7, 0.6, 0.8), 0.3, 1.5, 0.5, 0.5)


func muzzle(p: Vector2, dir: Vector2) -> void:
	var d := Vector3(dir.x, 0.0, dir.y)
	for i in 3:
		var at := Vector3(p.x, 0.7, p.y) + d * (1.1 + 0.25 * i)
		_puff(_sphere, at, Color(0.92, 0.92, 0.9, 0.75), 0.3, 1.0 + 0.2 * i, 0.55, 0.4)
	_puff(_sphere, Vector3(p.x, 0.7, p.y) + d * 1.0, Color(1.0, 0.85, 0.4, 0.9), 0.2, 0.7, 0.1, 0.0)


func sink(p: Vector2) -> void:
	splash(p, 2.0)
	_puff(_sphere, Vector3(p.x, 0.5, p.y), Color(1.0, 0.6, 0.2, 0.9), 0.5, 3.0, 0.35, 0.5)
	_puff(_sphere, Vector3(p.x, 1.0, p.y), Color(0.3, 0.28, 0.27, 0.8), 1.0, 3.5, 1.2, 2.0)


func pop(p: Vector2, c: Color) -> void:
	_puff(_ring, Vector3(p.x, 0.1, p.y), Color(c, 0.9), 0.5, 4.0, 0.6, 0.0)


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


func _debris(at: Vector3, dir: Vector3) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.18, 0.08, 0.3)
	mi.mesh = bm
	mi.material_override = Palette.mat(Palette.WOOD)
	add_child(mi)
	mi.position = at
	var dur := 0.6
	var tw := create_tween().set_parallel(true)
	tw.tween_property(mi, "position", at + dir * 1.6 + Vector3(0, -0.6, 0), dur).set_ease(Tween.EASE_OUT)
	tw.tween_property(mi, "rotation", Vector3(randf() * 6.0, randf() * 6.0, 0), dur)
	tw.chain().tween_callback(mi.queue_free)
