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
## - il se sert des quinze armes : à l'arrière quand on le colle, à l'avant quand
##   la proie est droit devant, sur les flancs à la bonne distance pour l'arme ;
## - il va chercher les caisses des places vides, et la caisse blanche quand il est abîmé.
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
var _mine_wait := 0.0
var _hook_wait := 0.0
var _route_wait := 0.0
var _route_goal := Vector2.INF
var _route_point := Vector2.ZERO
## Certains bots aiment foncer proue en avant quand ils ont une arme d'avant.
var _bow_mood := true
var _hill_goal := Vector2.INF
var _race_goal := Vector2.INF


func _init(p_slot: int, seed_value: int = 1) -> void:
	slot = p_slot
	rng.seed = seed_value * 97 + p_slot
	_orbit = 1.0 if rng.randf() < 0.5 else -1.0
	_aim_slack = rng.randf_range(0.0, 0.08)
	_bow_mood = rng.randf() < 0.7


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
	if sim.mode == "drapeau":
		# Notre coffre est volé : on prend son porteur pour proie.
		var thief := sim.flag_carrier[sim.teams[slot]]
		if thief >= 0 and sim.get_ship(thief) != null:
			_target = thief
			target = sim.get_ship(thief)
	_mine_wait -= dt
	_hook_wait -= dt
	var want := Vector2.ZERO
	# Le point qu'on cherche à rejoindre : s'il est caché derrière un quai ou une île,
	# on suit le chemin à travers les canaux au lieu de foncer droit dessus.
	var goal := Vector2.INF
	var dry := s.hull < cfg.ship_hull * 0.35
	var supply := _wanted_supply(sim, s, dry)
	if supply != null and (target == null or dry or s.pos.distance_to(supply.pos) < 9.0):
		# Détour par une caisse : une place vide à remplir, ou du soin quand on est abîmé.
		goal = supply.pos
		want = (goal - s.pos).normalized()
		target = null if dry and s.pos.distance_to(supply.pos) < 30.0 else target
	# Port de réparation : abîmé, il y file et s'y tient tranquille, sauf si on l'y attaque.
	var dock := _wanted_dock(sim, s, dry, supply)
	var docked := false
	if dock != Vector2.INF:
		goal = dock
		want = (dock - s.pos).normalized()
		target = null
		if s.pos.distance_to(dock) < 1.6:
			want = Vector2.ZERO
			docked = true
	if want != Vector2.ZERO or docked:
		pass
	elif target == null:
		# Personne à chasser : il croise dans la baie.
		if _wander == Vector2.ZERO or s.pos.distance_to(_wander) < 4.0:
			var pts := BotNav.for_sim(sim).points
			_wander = pts[rng.randi() % pts.size()]
		want = (_wander - s.pos).normalized()
		goal = _wander
	else:
		var to := target.pos - s.pos
		goal = target.pos
		var dist := to.length()
		var dir := to / maxf(dist, 0.001)
		var reach := _main_reach(cfg, s.main)
		var ideal := reach * 0.6
		if s.main == "flammes":
			ideal = cfg.flames_length * 0.55
		elif s.main == "mortier":
			ideal = cfg.mortar_range
		if (s.front == "belier" or s.front == "canon") and dist < 16.0 and _bow_mood:
			# Arme d'avant : proue droit sur la proie, en anticipant.
			var lead_r := target.pos + target.vel * clampf(dist / cfg.ship_max_speed, 0.0, 1.2) * 0.5
			want = (lead_r - s.pos).normalized()
		elif dist > maxf(reach * 0.95, ideal * 1.6):
			# Approche, en visant un peu à côté pour arriver de flanc.
			want = dir.rotated(0.35 * _orbit)
		else:
			# Tourne autour : la proie reste sur le flanc, on garde la bonne distance.
			var tangent := dir.rotated(PI * 0.5 * _orbit)
			var radial := clampf((dist - ideal) / ideal, -1.0, 1.0)
			want = (tangent + dir * radial * 1.2).normalized()
		# Tir : la proie (et sa position un peu plus tard) dans l'axe d'un flanc.
		var speed := cfg.javelin_speed if s.main == "javelots" else (cfg.culverin_speed if s.main == "couleuvrine" else cfg.cannon_ball_speed)
		var lead := target.pos + target.vel * (dist / speed) * 0.7
		var aim := (lead - s.pos).normalized()
		var side := aim.dot(s.left())
		var need := 0.9 + _aim_slack
		if s.main == "flammes":
			# Jets de feu : on garde la gâchette tant que la proie est dans le jet.
			if dist < cfg.flames_length + 0.5:
				c.fire_left = side > 0.6
				c.fire_right = side < -0.6
		elif s.main == "mortier":
			# Le mortier tombe sur le flanc, à distance fixe : on attend que la proie y soit.
			var will := target.pos + target.vel * cfg.mortar_flight
			for sd in [-1, 1]:
				var dir2 := s.left() if sd < 0 else -s.left()
				var land := s.pos + dir2 * cfg.mortar_range + s.vel * cfg.mortar_flight * 0.5
				if land.distance_to(will) < cfg.mortar_blast * 0.9:
					if sd < 0:
						c.fire_left = true
					else:
						c.fire_right = true
		elif dist < reach * 0.95 and not _mate_in_line(sim, s, aim, dist):
			if side > need and s.cd_left <= 0.0:
				c.fire_left = true
			elif side < -need and s.cd_right <= 0.0:
				c.fire_right = true
		if not c.fire_left and not c.fire_right and s.main != "flammes" and s.main != "mortier":
			_shoot_barrel(sim, s, c, reach)
		_use_front(sim, s, c, target, dist, dir, side)
	_use_rear(sim, s, c)
	if sim.mode == "colline" and not (dry and supply != null):
		want = _hill_course(sim, s, want)
		goal = _hill_goal
	if sim.mode == "drapeau" and not (dry and supply != null):
		want = _flag_course(sim, s, want)
		goal = Vector2.INF
	if sim.mode == "course":
		# Course : la route d'abord ; on ne fait un détour que pour une caisse toute proche.
		if not (supply != null and s.pos.distance_to(supply.pos) < 7.0):
			want = _race_course(sim, s)
			goal = _race_goal
		if s.front == "belier" and want.dot(s.forward()) > 0.95:
			c.front_held = true
	if goal != Vector2.INF and want != Vector2.ZERO and not BotNav.for_sim(sim).clear(s.pos, goal, sim.closed_drawbridges()):
		want = (_route(sim, s, goal) - s.pos).normalized()
	# Un baril allumé tout près : on s'éloigne d'abord (il saute à la fin de sa mèche).
	for f in sim.floaters:
		if f.active and f.fuse >= 0.0 and f.pos.distance_to(s.pos) < cfg.barrel_blast + 1.5:
			var away := (s.pos - f.pos).normalized()
			want = away if want == Vector2.ZERO else (want.normalized() * 0.3 + away).normalized()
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


## Roi de la colline : rejoindre l'Œil, puis y tourner en rond en gardant les flancs
## vers les intrus. Si l'Œil va bientôt bouger, on part déjà vers la place suivante.
func _hill_course(sim: Simulation, s: ShipState, fight: Vector2) -> Vector2:
	var c := sim.hill_center()
	if sim.hill_timer < 4.0 and s.pos.distance_to(c) > sim.cfg.hill_radius * 1.5:
		c = sim.next_hill_center()
	_hill_goal = c
	var to := c - s.pos
	var r := sim.cfg.hill_radius
	if to.length() > r * 0.7:
		return to.normalized()
	var tangent := to.normalized().rotated(PI * 0.5 * _orbit)
	var pull := (to.length() - r * 0.4) / r
	var orbit := (tangent + to.normalized() * pull).normalized()
	# Un intrus dans l'Œil : on se bat, sans sortir du cercle.
	if fight != Vector2.ZERO and sim.hill_holder == -2:
		return (orbit * 0.6 + fight.normalized() * 0.4).normalized()
	return orbit


## Capture du drapeau. Les places 0 et 1 attaquent, les places 2 et 3 gardent le coffre.
## Le porteur file droit chez lui ; on court après celui qui a volé notre coffre ;
## on ramène notre coffre tombé à l'eau ; sinon l'attaquant va voler, le gardien patrouille.
func _flag_course(sim: Simulation, s: ShipState, fight: Vector2) -> Vector2:
	var t: int = sim.teams[slot]
	var e := 1 - t
	var attacker := slot < 2
	var goal := Vector2.INF
	var calm := false
	if sim.carries_flag(slot):
		goal = sim.flag_home(t)
		fight = Vector2.ZERO
	elif sim.flag_carrier[t] >= 0:
		var thief := sim.get_ship(sim.flag_carrier[t])
		goal = thief.pos if thief != null else sim.flag_pos[t]
	elif not sim.flag_at_home(t) and (not attacker or s.pos.distance_to(sim.flag_pos[t]) < 25.0):
		goal = sim.flag_pos[t]
	elif attacker:
		if sim.flag_carrier[e] >= 0 and sim.flag_carrier[e] != slot:
			# Un équipier porte le coffre : on l'escorte.
			var mate := sim.get_ship(sim.flag_carrier[e])
			goal = mate.pos + mate.vel * 0.6 if mate != null else sim.flag_pos[e]
		else:
			goal = sim.flag_pos[e]
	else:
		# Gardien : il reste devant l'entrée de sa crique et chasse les intrus.
		var home := sim.flag_home(t)
		var door := _cove_door(home)
		var intruder := false
		for o in sim.ships:
			if o.alive and sim.is_enemy(slot, o.slot) and o.pos.distance_to(home) < 20.0:
				intruder = true
		if intruder and fight != Vector2.ZERO:
			return fight
		goal = door
		calm = true
	var aim := _route(sim, s, goal)
	var to := aim - s.pos
	if calm and to.length() < 5.0:
		# Il tourne en rond devant la crique.
		return (to.normalized().rotated(PI * 0.5 * _orbit) + to.normalized() * 0.3).normalized()
	var dir := to.normalized()
	if fight != Vector2.ZERO and to.length() > 8.0:
		return (dir * 0.65 + fight.normalized() * 0.35).normalized()
	return dir


## Chemin à travers la baie (recalculé deux fois par seconde, ou si le but a bougé).
func _route(sim: Simulation, s: ShipState, goal: Vector2) -> Vector2:
	_route_wait -= sim.dt
	if _route_wait <= 0.0 or goal.distance_to(_route_goal) > 4.0 or s.pos.distance_to(_route_point) < 1.5:
		_route_goal = goal
		_route_point = BotNav.for_sim(sim).next_point(s.pos, goal, sim.closed_drawbridges())
		_route_wait = 0.5
	return _route_point


## L'entrée d'une crique : un peu vers le large, par où l'on passe.
func _cove_door(p: Vector2) -> Vector2:
	return p + Vector2(0.0, -signf(p.y) * 7.5)


## Course : viser un point de la porte suivante, du côté qui coupe vers la porte d'après.
func _race_course(sim: Simulation, s: ShipState) -> Vector2:
	var gi := sim.next_gate(s.slot)
	var g := sim.arena.race_gates[gi]
	var along := (g[1] - g[0])
	var inset := minf(2.0, along.length() * 0.3)
	var a := g[0] + along.normalized() * inset
	var b := g[1] - along.normalized() * inset
	var after := sim.gate_center(gi + 1)
	var aim := Geometry2D.get_closest_point_to_segment((s.pos + after) * 0.5, a, b)
	# Tout près de la porte : on vise un peu au-delà pour la franchir franchement.
	var normal := along.orthogonal().normalized()
	if normal.dot(after - sim.gate_center(gi)) < 0.0:
		normal = -normal
	if s.pos.distance_to(aim) < 4.0:
		aim += normal * 4.0
	_race_goal = aim
	return (aim - s.pos).normalized()


## Un équipier entre nous et la proie : on retient sa bordée.
func _mate_in_line(sim: Simulation, s: ShipState, aim: Vector2, dist: float) -> bool:
	if not sim.team_mode():
		return false
	for o in sim.ships:
		if o == s or not o.alive or not sim.same_team(s.slot, o.slot):
			continue
		var rel := o.pos - s.pos
		var along := rel.dot(aim)
		if along > 0.0 and along < dist + 2.0 and absf(rel.cross(aim)) < 3.0:
			return true
	return false


func _blocked(sim: Simulation, a: Vector2, b: Vector2) -> bool:
	for rock in sim.solid_rocks:
		var t := Geom.segment_circle_t(a, b, Vector2(rock.x, rock.y), rock.z + sim.cfg.ship_radius + 0.3)
		if t >= 0.0 and t <= 1.0:
			return true
	return false


## Caisse intéressante : une place vide à remplir, ou la caisse blanche si on est abîmé.
func _wanted_supply(sim: Simulation, s: ShipState, hurt: bool) -> SupplyState:
	var best: SupplyState = null
	var best_d := INF
	for c in sim.supplies:
		if not c.active:
			continue
		var useful := false
		match c.kind:
			"soin": useful = s.hull < sim.cfg.ship_hull * 0.6
			"arriere": useful = s.rear == ""
			"flancs": useful = s.main == ""
			"avant": useful = s.front == ""
			"secondaire": useful = s.front == "" and s.rear == ""
		if not useful:
			continue
		var d := s.pos.distance_to(c.pos)
		var reach := 40.0 if (hurt and c.kind == "soin") else (24.0 if c.kind == "flancs" else 16.0)
		if d < reach and d < best_d:
			best_d = d
			best = c
	return best


## Portée utile de l'arme de flanc.
func _main_reach(cfg: GameConfig, w: String) -> float:
	match w:
		"bordees": return cfg.bordee_range
		"javelots": return cfg.javelin_range
		"flammes": return cfg.flames_length
		"mortier": return cfg.mortar_range * 1.2
		"couleuvrine": return cfg.culverin_range
	return cfg.cannon_range


## Le port où aller se réparer, ou INF : abîmé, port plus proche que la caisse de soin,
## personne tout près ; une fois dedans, il y reste jusqu'aux trois quarts de la coque.
func _wanted_dock(sim: Simulation, s: ShipState, dry: bool, supply: SupplyState) -> Vector2:
	if sim.arena.docks.is_empty() or sim.mode == "course" or carries_flag_of(sim, s):
		return Vector2.INF
	var staying := s.dock >= 0 and s.hull < sim.cfg.ship_hull * 0.75
	if not dry and not staying:
		return Vector2.INF
	var best := Vector2.INF
	for d in sim.arena.docks:
		var c := Vector2(d.x, d.y)
		if best == Vector2.INF or s.pos.distance_to(c) < s.pos.distance_to(best):
			best = c
	if supply != null and supply.kind == "soin" and s.pos.distance_to(supply.pos) < s.pos.distance_to(best) and not staying:
		return Vector2.INF
	for o in sim.ships:
		if o.alive and sim.is_enemy(o.slot, s.slot) and o.pos.distance_to(s.pos) < 8.0:
			return Vector2.INF
	return best


func carries_flag_of(sim: Simulation, s: ShipState) -> bool:
	return sim.carries_flag(s.slot)


## Un baril sur un flanc, un ennemi tout près de lui, et nous assez loin : feu.
## Pareil pour un point sensible du kraken éveillé, si un ennemi rôde près du bras.
func _shoot_barrel(sim: Simulation, s: ShipState, c: PlayerCommand, reach: float) -> void:
	var cfg := sim.cfg
	for i in sim.arena.kraken_lures.size():
		if i >= sim.lure_rest.size() or sim.lure_rest[i] > 0.0:
			continue
		var lp := sim.arena.kraken_lures[i]
		var lto := lp - s.pos
		var ld := lto.length()
		if ld > reach * 0.9 or ld < 4.0:
			continue
		var prey := false
		for o in sim.ships:
			if o.alive and o.slot != s.slot and not sim.same_team(o.slot, s.slot) and o.pos.distance_to(lp) < cfg.kraken_lure_range * 0.6 and o.pos.distance_to(s.pos) > cfg.bait_radius + 1.0:
				prey = true
				break
		if not prey:
			continue
		var lside := (lto / ld).dot(s.left())
		if lside > 0.95 and s.cd_left <= 0.0:
			c.fire_left = true
			return
		if lside < -0.95 and s.cd_right <= 0.0:
			c.fire_right = true
			return
	for f in sim.floaters:
		if not f.active or f.fuse >= 0.0:
			continue
		var to := f.pos - s.pos
		var d := to.length()
		if d > reach * 0.9 or d < cfg.barrel_blast + 1.5:
			continue
		var near := false
		for o in sim.ships:
			if o.alive and o.slot != s.slot and not sim.same_team(o.slot, s.slot) and o.pos.distance_to(f.pos) < cfg.barrel_blast * 0.9:
				near = true
				break
		if not near:
			continue
		var side := (to / d).dot(s.left())
		if side > 0.93 and s.cd_left <= 0.0:
			c.fire_left = true
			return
		if side < -0.93 and s.cd_right <= 0.0:
			c.fire_right = true
			return


## Armes d'avant : chacune a sa bonne situation.
func _use_front(sim: Simulation, s: ShipState, c: PlayerCommand, target: ShipState, dist: float, dir: Vector2, side: float) -> void:
	var cfg := sim.cfg
	var ahead := dir.dot(s.forward())
	match s.front:
		"":
			# Une bitte tout près et la proie droit devant ou derrière : on pivote pour
			# lui présenter le flanc.
			if absf(side) < 0.5 and dist < 14.0 and s.front_cd <= 0.0 and _hook_wait <= 0.0 and not s.hook_anchor_on:
				for i in sim.arena.rocks.size():
					if sim.arena.rock_kinds[i] == "bitte" and Vector2(sim.arena.rocks[i].x, sim.arena.rocks[i].y).distance_to(s.pos) < cfg.moor_range * 0.7:
						if rng.randf() < 0.1:
							c.front_pressed = true
							_hook_wait = 3.0
						break
		"belier":
			if ahead > 0.9 and dist < 10.0:
				c.front_held = true
		"canon":
			if ahead > 0.97 - _aim_slack * 0.3 and dist < cfg.bow_range * 0.9 and s.front_cd <= 0.0 and rng.randf() < 0.3:
				c.front_pressed = true
		"grappin":
			# On tire la proie à soi, puis on lâche quand elle passe sur un flanc armé ;
			# un baril, on le remorque jusqu'à elle ; un rocher, on pivote pour lui faire face.
			var hooked := s.hook_target >= 0 or s.hook_anchor_on or s.hook_floater >= 0
			var gun_ready := (side > 0.0 and s.cd_left <= 0.0) or (side < 0.0 and s.cd_right <= 0.0)
			if hooked:
				if s.hook_target >= 0:
					if s.hook_time > 1.2 and absf(side) > 0.8 and gun_ready:
						c.front_pressed = true
				elif s.hook_floater >= 0:
					var fl := sim._floater(s.hook_floater)
					if fl == null or fl.pos.distance_to(target.pos) < cfg.barrel_blast * 0.8 or s.hook_time > 2.2:
						c.front_pressed = true
				elif not s.moored:
					if s.hook_time > 0.6 and absf(side) > 0.85 and gun_ready:
						c.front_pressed = true
			elif s.front_cd <= 0.0 and ahead > 0.93 and dist > 4.0 and dist < cfg.hook_range * 0.95 and _hook_wait <= 0.0 and target.cc_immune <= 0.0:
				if rng.randf() < 0.12:
					c.front_pressed = true
					_hook_wait = 0.8
		"soufre":
			var will := target.pos + target.vel * cfg.sulfur_flight
			var land := s.bow_point(cfg.ship_half_length) + s.forward() * cfg.sulfur_range
			if s.front_cd <= 0.0 and target.cc_immune <= 0.0 and target.stun <= 0.0 and land.distance_to(will) < cfg.sulfur_radius * 0.8:
				c.front_pressed = true
		"appat":
			var will2 := target.pos + target.vel * (cfg.bait_flight + cfg.bait_delay)
			var land2 := s.bow_point(cfg.ship_half_length) + s.forward() * cfg.bait_range
			if s.front_cd <= 0.0 and land2.distance_to(will2) < cfg.bait_radius * 0.7:
				c.front_pressed = true


## Armes d'arrière : quand un adversaire nous suit de près.
func _use_rear(sim: Simulation, s: ShipState, c: PlayerCommand) -> void:
	if s.rear == "":
		return
	var chaser := 99.0
	for o in sim.ships:
		if not o.alive or not sim.is_enemy(s.slot, o.slot):
			continue
		var rel := o.pos - s.pos
		if rel.normalized().dot(s.forward()) < -0.7:
			chaser = minf(chaser, rel.length())
	match s.rear:
		"mines", "huile":
			if chaser < 8.0 and _mine_wait <= 0.0:
				c.rear_pressed = true
				_mine_wait = rng.randf_range(1.5, 3.5)
		"feu", "fumee":
			c.rear_held = chaser < 9.0
		"mur":
			c.rear_held = chaser < 15.0 and (s.hull < sim.cfg.ship_hull * 0.7 or chaser < 10.0)


func _nearest_enemy(sim: Simulation, s: ShipState) -> int:
	var best := -1
	var best_d := INF
	for o in sim.ships:
		if not o.alive or not sim.is_enemy(s.slot, o.slot):
			continue
		var d := o.pos.distance_squared_to(s.pos)
		if d < best_d:
			best_d = d
			best = o.slot
	return best


## Évitement : on essaie la direction voulue, puis des caps de plus en plus écartés,
## et on garde le premier qui est dégagé sur quelques longueurs de navire.
func _avoid(sim: Simulation, s: ShipState, want: Vector2) -> Vector2:
	if want == Vector2.ZERO:
		return want
	var w := want.normalized()
	var look := 4.0 + s.vel.length() * 0.35
	if _free(sim, s, w, look):
		return w
	for step in [0.35, 0.7, 1.05, 1.4, 1.8, 2.3]:
		for sgn in [_orbit, -_orbit]:
			var d := w.rotated(step * sgn)
			if _free(sim, s, d, look):
				return d
	return (-s.forward()).rotated(0.8 * _orbit)


func _free(sim: Simulation, s: ShipState, d: Vector2, dist: float) -> bool:
	var a := s.pos
	var b := s.pos + d * dist
	var pad := sim.cfg.ship_radius + 0.45
	for rock in sim.solid_rocks:
		var c := Vector2(rock.x, rock.y)
		if c.distance_to(a) > dist + rock.z + pad:
			continue
		if c.distance_to(a) < rock.z + pad:
			# Déjà collé au rocher : seules les directions qui s'en éloignent sont libres.
			if d.dot(c - a) > 0.0:
				return false
			continue
		var t := Geom.segment_circle_t(a, b, c, rock.z + pad)
		if t >= 0.0 and t <= 1.0:
			return false
	for rect in sim.solid_rects:
		var g := rect.grow(pad)
		if g.has_point(a):
			if d.dot(g.get_center() - a) > 0.0:
				return false
			continue
		var t := Geom.segment_rect_t(a, b, g)
		if t >= 0.0 and t <= 1.0:
			return false
	for m in sim.mines:
		if m.arm <= 0.3:
			var t := Geom.segment_circle_t(a, b, m.pos, sim.cfg.mine_radius + pad + 0.5)
			if t >= 0.0 and t <= 1.0:
				return false
	# Il évite le feu et l'huile sur l'eau.
	for z in sim.zones:
		if z.kind == "fumee" or z.kind == "soufre":
			continue
		var tz := Geom.segment_circle_t(a, b, z.pos, z.radius + pad * 0.6)
		if tz >= 0.0 and tz <= 1.0 and z.pos.distance_to(a) > z.radius:
			return false
	var half := sim.arena.size * 0.5 - Vector2(pad, pad)
	return absf(b.x) < half.x and absf(b.y) < half.y
