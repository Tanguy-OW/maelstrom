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
## - il se sert de toutes les armes : grappin sur une proie droit devant, mine quand
##   on le colle, objets ramassés, flammes au plus près, éperon quand il est à sec ;
## - il va chercher boulets et objets quand ils sont sur sa route ou qu'il en manque.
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
var _hill_goal := Vector2.INF
var _race_goal := Vector2.INF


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
	var dry := s.ammo < cfg.broadside_cost and s.effect != "flammes"
	var supply := _wanted_supply(sim, s, dry)
	if supply != null and (target == null or dry or s.pos.distance_to(supply.pos) < 9.0):
		# Détour par une caisse : boulets quand on est à sec, objet quand on a la main vide.
		goal = supply.pos
		want = (goal - s.pos).normalized()
		target = null if dry and s.pos.distance_to(supply.pos) < 30.0 else target
	if want != Vector2.ZERO:
		pass
	elif target == null:
		# Personne à chasser : il croise dans la baie.
		if _wander == Vector2.ZERO or s.pos.distance_to(_wander) < 4.0:
			var pts := BotNav.of(sim.arena, cfg).points
			_wander = pts[rng.randi() % pts.size()]
		want = (_wander - s.pos).normalized()
		goal = _wander
	else:
		var to := target.pos - s.pos
		goal = target.pos
		var dist := to.length()
		var dir := to / maxf(dist, 0.001)
		var ideal := cfg.cannon_range * 0.6
		if s.effect == "flammes":
			ideal = cfg.flames_length * 0.55
		if dry:
			# À sec : il éperonne, proue droit sur la proie.
			var lead_r := target.pos + target.vel * clampf(dist / cfg.ship_max_speed, 0.0, 1.2) * 0.5
			want = (lead_r - s.pos).normalized()
		elif dist > maxf(cfg.cannon_range * 0.95, ideal * 1.6):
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
		if s.effect == "flammes":
			# Jets de feu : on garde la gâchette tant que la proie est dans le jet.
			if dist < cfg.flames_length + 0.5:
				c.fire_left = side > 0.6
				c.fire_right = side < -0.6
		elif dist < cfg.cannon_range * 0.95 and not _mate_in_line(sim, s, aim, dist):
			if side > need and s.cd_left <= 0.0:
				c.fire_left = true
			elif side < -need and s.cd_right <= 0.0:
				c.fire_right = true
		# Grappin : la proie droit devant, ni trop près ni trop loin ; on lâche quand
		# elle passe sur un flanc (on vient de la mettre dans sa bordée).
		var ahead := dir.dot(s.forward())
		var hooked := s.hook_target >= 0 or s.hook_anchor_on
		if hooked:
			if absf(side) > 0.85 and _hook_wait <= 0.0:
				c.action_pressed = true
		elif s.hook_cd <= 0.0 and ahead > 0.96 and dist > 4.0 and dist < cfg.hook_range * 0.9 and _hook_wait <= 0.0:
			if rng.randf() < 0.08:
				c.action_pressed = true
				_hook_wait = 0.8
		# Objets gardés : vitesse pour rattraper, bouclier quand ça chauffe.
		if s.item == "vitesse" and dist > cfg.cannon_range * 1.2:
			c.item_pressed = true
		elif s.item == "bouclier" and (dist < cfg.cannon_range * 0.7 or s.hull < cfg.ship_hull * 0.4):
			c.item_pressed = true
		elif s.item == "flammes" and dist < cfg.flames_length + 2.0:
			c.item_pressed = true
		elif s.item == "chaine" and dist < cfg.cannon_range * 0.8:
			c.item_pressed = true
		elif s.item == "mortier" and s.item_cd <= 0.0 and dist > cfg.mortar_range * 0.7 and dist < cfg.mortar_range * 1.25:
			# Le mortier tombe droit devant, là où la proie sera.
			var will := target.pos + target.vel * cfg.mortar_flight
			var land := s.pos + s.forward() * cfg.mortar_range
			if land.distance_to(will) < cfg.mortar_blast * 0.9:
				c.item_pressed = true
	# Mine : un adversaire nous colle au train.
	if _mine_wait <= 0.0 and s.ammo >= cfg.mine_cost + cfg.broadside_cost:
		for o in sim.ships:
			if not o.alive or not sim.is_enemy(s.slot, o.slot):
				continue
			var rel := o.pos - s.pos
			if rel.length() < 8.0 and rel.normalized().dot(s.forward()) < -0.75:
				c.mine_pressed = true
				_mine_wait = rng.randf_range(3.0, 6.0)
				break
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
		if s.item == "vitesse" and want.dot(s.forward()) > 0.9:
			c.item_pressed = true
	if goal != Vector2.INF and want != Vector2.ZERO and not BotNav.of(sim.arena, cfg).clear(s.pos, goal):
		want = (_route(sim, s, goal) - s.pos).normalized()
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
		_route_point = BotNav.of(sim.arena, sim.cfg).next_point(s.pos, goal)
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
	for rock in sim.arena.rocks:
		var t := Geom.segment_circle_t(a, b, Vector2(rock.x, rock.y), rock.z + sim.cfg.ship_radius + 0.3)
		if t >= 0.0 and t <= 1.0:
			return true
	return false


## Caisse intéressante : boulets si on en manque, objet si on n'en a pas.
func _wanted_supply(sim: Simulation, s: ShipState, dry: bool) -> SupplyState:
	var best: SupplyState = null
	var best_d := INF
	for c in sim.supplies:
		if not c.active:
			continue
		var useful := false
		if c.kind == "boulets":
			useful = s.ammo <= sim.cfg.ammo_max / 2
		else:
			useful = s.item == "" and not dry
		if not useful:
			continue
		var d := s.pos.distance_to(c.pos)
		var reach := 40.0 if (dry and c.kind == "boulets") else 14.0
		if d < reach and d < best_d:
			best_d = d
			best = c
	return best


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
	for rock in sim.arena.rocks:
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
	for rect in sim.arena.islands:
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
	var half := sim.arena.size * 0.5 - Vector2(pad, pad)
	return absf(b.x) < half.x and absf(b.y) < half.y
