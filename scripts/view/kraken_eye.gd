class_name KrakenEye
extends Node3D
## Œil du kraken : il suit le navire le plus proche et cligne de temps en temps.
## Purement visuel ; les navires affichés sont dans le groupe "ships".

var rest_yaw := 0.0
var _blink := 0.0
var _next_blink := 3.0
var _time := 0.0


func _process(delta: float) -> void:
	_time += delta
	var best: Node3D = null
	var best_d := INF
	for n in get_tree().get_nodes_in_group("ships"):
		var s := n as Node3D
		if s == null or not s.is_visible_in_tree():
			continue
		var d := s.global_position.distance_to(global_position)
		if d < best_d:
			best_d = d
			best = s
	var want_yaw := rest_yaw
	if best:
		var to := best.global_position - global_position
		want_yaw = atan2(to.x, to.z)
	# On ne se dévisse pas les yeux : la rotation reste dans un cône devant la tête.
	var dy := clampf(wrapf(want_yaw - rest_yaw, -PI, PI), -1.1, 1.1)
	rotation.y = lerp_angle(rotation.y, rest_yaw + dy, 1.0 - exp(-delta * 3.0))
	# Clignement.
	_next_blink -= delta
	if _next_blink <= 0.0:
		_blink = 0.25
		_next_blink = randf_range(2.5, 6.0)
	_blink = maxf(_blink - delta, 0.0)
	scale.y = 0.15 if _blink > 0.12 else 1.0
