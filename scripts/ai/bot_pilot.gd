class_name BotPilot
extends RefCounted
## Adversaire piloté par l'ordinateur. Il produit exactement les commandes d'un joueur
## (stick + deux gâchettes), sans aucune règle spéciale ni information cachée.
##
## Sa façon de jouer, simple et lisible :
## - il choisit une proie (le navire le plus proche, qu'il garde quelques secondes) ;
## - de loin, il fonce vers elle ; à portée, il tourne autour pour la mettre sur un flanc ;
## - il tire quand la proie est dans l'axe d'un flanc chargé ;
## - il contourne les îles, les bras du kraken et les bords ;
## - coincé contre un obstacle, il recule en braquant.
## Il hésite et vise un peu à côté : on doit pouvoir le battre.

var slot: int = 0
var rng := RandomNumberGenerator.new()
var _target: int = -1
var _retarget := 0.0
var _orbit := 1.0
var _stuck := 0.0
var _unstick := 0.0
var _unstick_dir := Vector2.ZERO
var _aim_slack := 0.0
var _wander := Vector2.ZERO


func _init(p_slot: int, seed_value: int = 1) -> void:
	slot = p_slot
	rng.seed = seed_value * 97 + p_slot
	_orbit = 1.0 if rng.randf() < 0.5 else -1.0
	_aim_slack = rng.randf_range(0.0, 0.08)


func command(sim: Simulation) -> PlayerCommand:
	var c := PlayerCommand.new()
	var s := sim.get_ship(slot)
	if s == null or not s.alive:
		return c
	var dt := sim.dt
	var cfg := sim.cfg
	# Choix de la proie.
	_retarget -= dt
	var target := sim.get_ship(_target) if _target >= 0 else null
	if _retarget <= 0.0 or target == null or not target.alive:
		_target = _nearest_enemy(sim, s)
		target = sim.get_ship(_target) if _target >= 0 else null
		_retarget = rng.randf_range(3.0, 6.0)
		if rng.randf() < 0.3:
			_orbit = -_orbit
	var want := Vector2.ZERO
	if target == null:
		# Personne à chasser : il croise dans la baie.
		if _wander == Vector2.ZERO or s.pos.distance_to(_wander) < 4.0:
			var half := sim.arena.size * 0.4
			_wander = Vector2(rng.randf_range(-half.x, half.x), rng.randf_range(-half.y, half.y))
		want = (_wander - s.pos).normalized()
	else:
		var to := target.pos - s.pos
		var dist := to.length()
		var dir := to / maxf(dist, 0.001)
		var ideal := cfg.cannon_range * 0.6
		if dist > cfg.cannon_range * 0.95:
			# Approche, en visant un peu à côté pour arriver de flanc.
			want = dir.rotated(0.35 * _orbit)
		else:
			# Tourne autour : la proie reste sur le flanc, on garde la bonne distance.
			var tangent := dir.rotated(PI * 0.5 * _orbit)
			var radial := clampf((dist - ideal) / ideal, -1.0, 1.0)
			want = (tangent + dir * radial * 1.2).normalized()
		# Tir : la proie (et sa position un peu plus tard) dans l'axe d'un flanc.
		var lead := target.pos + target.vel * (dist / cfg.cannon_ball_speed) * 0.7
		var aim := (lead - s.pos).normalized()
		var side := aim.dot(s.left())
		var need := 0.9 + _aim_slack
		if dist < cfg.cannon_range * 0.95:
			if side > need and s.cd_left <= 0.0:
				c.fire_left = true
			elif side < -need and s.cd_right <= 0.0:
				c.fire_right = true
	want = _avoid(sim, s, want)
	# Coincé : il recule en braquant pendant un instant.
	if want != Vector2.ZERO and s.vel.length() < 1.2:
		_stuck += dt
	else:
		_stuck = maxf(_stuck - dt * 2.0, 0.0)
	if _stuck > 1.2 and _unstick <= 0.0:
		_unstick = 1.0
		_unstick_dir = (-s.forward()).rotated(rng.randf_range(-1.2, 1.2))
		_stuck = 0.0
	if _unstick > 0.0:
		_unstick -= dt
		want = _unstick_dir
	c.move = want
	return c


func _nearest_enemy(sim: Simulation, s: ShipState) -> int:
	var best := -1
	var best_d := INF
	for o in sim.ships:
		if o == s or not o.alive:
			continue
		var d := o.pos.distance_squared_to(s.pos)
		if d < best_d:
			best_d = d
			best = o.slot
	return best


## Évitement : on regarde devant soi ; un obstacle proche repousse la direction voulue.
func _avoid(sim: Simulation, s: ShipState, want: Vector2) -> Vector2:
	if want == Vector2.ZERO:
		return want
	var push := Vector2.ZERO
	var look := s.forward() * 0.5 + want.normalized() * 0.5
	var probes: Array[Vector2] = [s.pos + look * 3.0, s.pos + look * 6.0]
	var margin := sim.cfg.ship_radius + 1.6
	for p in probes:
		for rock in sim.arena.rocks:
			var c := Vector2(rock.x, rock.y)
			var d := p.distance_to(c) - rock.z
			if d < margin:
				var away := (p - c).normalized()
				push += away * (margin - d) / margin * 2.0
		for rect in sim.arena.islands:
			var q := Vector2(clampf(p.x, rect.position.x, rect.end.x), clampf(p.y, rect.position.y, rect.end.y))
			var d := p.distance_to(q)
			if d < margin:
				push += (p - q).normalized() * (margin - d) / margin * 2.0
		var half := sim.arena.size * 0.5 - Vector2(margin, margin)
		if absf(p.x) > half.x:
			push.x -= signf(p.x) * 1.5
		if absf(p.y) > half.y:
			push.y -= signf(p.y) * 1.5
	if push == Vector2.ZERO:
		return want
	return (want + push).normalized()
