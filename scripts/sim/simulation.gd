class_name Simulation
extends RefCounted
## La seule source de vérité du monde. Pas de fixe, pas d'affichage, pas de son :
## elle reçoit des commandes, avance d'un tick et publie des événements.
##
## Ordre de résolution à chaque tick (bible, section 7) :
## 1) commandes et mouvements ; 2) collisions ; 3) tirs, projectiles et dégâts,
## tous appliqués ensemble ; 4) naufrages ; 5) victoire (à partir de l'étape 1d).

var cfg: GameConfig
var arena: ArenaDef
var tick: int = 0
var dt: float = 1.0 / 60.0
var rng := RandomNumberGenerator.new()
var ships: Array[ShipState] = []
var balls: Array[ProjectileState] = []
var floaters: Array[FloaterState] = []
var mines: Array[MineState] = []
var supplies: Array[SupplyState] = []
var shells: Array[ShellState] = []
var zones: Array[ZoneState] = []
## Manche : mode ("ffa" chacun pour soi, "equipes" deux contre deux), scores, chrono.
var mode: String = "ffa"
## Équipe de chaque place : les deux départs du nord (0 et 2) contre ceux du sud (1 et 3).
var teams: Array[int] = [0, 1, 0, 1]
var scores: Array[int] = [0, 0, 0, 0]
var team_scores: Array[int] = [0, 0]
var time_left: float = 0.0
## Pont-levis : levée du tablier (1 = levé, canal ouvert ; 0 = baissé, canal fermé).
var drawbridge_lift: float = 1.0
var drawbridge_down: bool = false
## "up", "warn", "lowering", "down" ou "raising" : pour l'affichage.
var drawbridge_phase: String = "up"
var _drawbridge_clock: float = 0.0
## Obstacles rectangulaires du moment : les îles, plus les ponts-levis baissés.
var solid_rects: Array[Rect2] = []
## Obstacles ronds du moment : les rochers, plus les bancs de sable à marée basse.
var solid_rocks: Array[Vector3] = []
## Marée (Lagon des Marées) : 1 = haute, 0 = basse.
var tide: float = 1.0
## "haute", "alerte", "descend", "basse" ou "monte" : pour l'affichage.
var tide_phase: String = "haute"
var _tide_clock: float = 0.0
var overtime: bool = false
var overtime_left: float = 0.0
var over: bool = false
## Vainqueur : une place (chacun pour soi) ou une équipe ; -1 = personne encore.
var winner: int = -1
## Roi de la colline : place de l'Œil, temps avant qu'il bouge, secondes de présence,
## et qui le tient (-1 personne, -2 disputé).
var hill_index: int = 0
var hill_timer: float = 0.0
var hill_points: Array[float] = [0.0, 0.0, 0.0, 0.0]
var hill_holder: int = -1
## Course : portes passées par chaque place (depuis le départ), et compte à rebours.
var race_passed: Array[int] = [0, 0, 0, 0]
var race_countdown: float = 0.0
## Capture du drapeau : où est chaque coffre, qui le porte (-1 personne),
## et le temps avant qu'un coffre tombé à l'eau rentre seul.
var flag_pos: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]
var flag_carrier: Array[int] = [-1, -1]
var flag_timer: Array[float] = [0.0, 0.0]
## Événements produits pendant le dernier tick.
var events: Array[Dictionary] = []

var _next_id: int = 1
var _next_event_id: int = 1
var _contact_cooldowns: Dictionary = {}
var _pending_damage: Array[Dictionary] = []
var _bounds: Rect2
var _kraken_clock: float = 0.0
## Repos de chaque point sensible du kraken (secondes avant qu'il se réveille à nouveau).
var lure_rest: Array[float] = []


func _init(config: GameConfig, arena_def: ArenaDef, seed_value: int = 1) -> void:
	cfg = config
	arena = arena_def
	dt = 1.0 / float(cfg.tick_rate)
	rng.seed = seed_value
	_bounds = Rect2(-arena.size * 0.5, arena.size)
	time_left = cfg.match_time
	solid_rects = arena.islands.duplicate()
	solid_rocks = arena.rocks.duplicate()
	for spot in arena.target_spots:
		var f := FloaterState.new()
		f.id = _new_id()
		f.home = spot
		f.pos = spot
		f.prev_pos = spot
		f.hp = cfg.target_hp
		floaters.append(f)
	# Deux sortes de caisses seulement (Tanguy, 18 déc.) : l'arme principale (flancs) et
	# l'arme secondaire (d'avant ou d'arrière, au hasard). Plus de caisse de réparation :
	# on se répare dans les ports.
	for spot in arena.pickup_spots:
		_add_crate(spot, "flancs")
	for spot in arena.weapon_spots:
		_add_crate(spot, "secondaire")
	# Aux anciennes places des caisses blanches : des caisses d'armes, une paire symétrique
	# sur deux de chaque sorte (Tanguy : « il manque un tout petit peu de caisses »).
	var n := arena.ammo_spots.size()
	var single := n % 2
	for i in n:
		var kind := "secondaire"
		if i >= single and ((i - single) >> 1) % 2 == 0:
			kind = "flancs"
		_add_crate(arena.ammo_spots[i], kind)


func _add_crate(spot: Vector2, kind: String) -> void:
	var c := SupplyState.new()
	c.id = _new_id()
	c.kind = kind
	c.pos = spot
	supplies.append(c)


# --- Joueurs -----------------------------------------------------------------

func get_ship(slot: int) -> ShipState:
	for s in ships:
		if s.slot == slot:
			return s
	return null


func add_ship(slot: int) -> ShipState:
	var existing := get_ship(slot)
	if existing != null:
		return existing
	var s := ShipState.new()
	s.id = _new_id()
	s.slot = slot
	s.spawn_pos = arena.spawns[slot]
	s.spawn_heading = arena.spawn_headings[slot]
	if mode == "course":
		_race_start(s)
	_respawn(s)
	ships.append(s)
	ships.sort_custom(func(x: ShipState, y: ShipState) -> bool: return x.slot < y.slot)
	_emit("join", {"author": slot, "target": slot, "pos": s.pos})
	return s


func bounds() -> Rect2:
	return _bounds


# --- Tick --------------------------------------------------------------------

func step(commands: Dictionary) -> void:
	events.clear()
	_pending_damage.clear()
	tick += 1
	_tick_drawbridges()
	_tick_tide()
	_tick_kraken()
	if mode == "course" and race_countdown > 0.0:
		# Compte à rebours du départ : personne ne bouge ni ne tire.
		var before := ceili(race_countdown)
		race_countdown = maxf(0.0, race_countdown - dt)
		if ceili(race_countdown) != before:
			_emit("countdown", {"author": -1, "target": ceili(race_countdown), "pos": Vector2.ZERO})
		commands = {}

	# 1) Commandes et mouvements.
	for s in ships:
		s.prev_pos = s.pos
		s.prev_heading = s.heading
		if not s.alive:
			s.respawn_timer -= dt
			if s.respawn_timer <= 0.0 and _spawn_is_free(s):
				_respawn(s)
				_emit("respawn", {"author": s.slot, "target": s.slot, "pos": s.pos})
			continue
		_steer(s, _command_for(commands, s.slot))
		s.cd_left = maxf(0.0, s.cd_left - dt)
		s.cd_right = maxf(0.0, s.cd_right - dt)
		s.rear_cd = maxf(0.0, s.rear_cd - dt)
		s.front_cd = maxf(0.0, s.front_cd - dt)
		s.invuln = maxf(0.0, s.invuln - dt)
		s.slow = maxf(0.0, s.slow - dt)
		s.oil = maxf(0.0, s.oil - dt)
		s.blind = maxf(0.0, s.blind - dt)
		s.cc_immune = maxf(0.0, s.cc_immune - dt)
		var was_cc := s.held > 0.0 or s.stun > 0.0
		s.held = maxf(0.0, s.held - dt)
		s.stun = maxf(0.0, s.stun - dt)
		if was_cc and s.held <= 0.0 and s.stun <= 0.0:
			# Pas d'acharnement : un moment sans grappin ni soufre possible.
			s.cc_immune = cfg.cc_immunity
		if s.burn > 0.0:
			s.burn = maxf(0.0, s.burn - dt)
			_pending_damage.append({"ship": s, "amount": cfg.burn_dps * dt, "author": s.burn_author, "cause": "feu"})
		s.pos += s.vel * dt
	for f in floaters:
		f.prev_pos = f.pos
		if f.active:
			f.vel *= exp(-cfg.target_damping * dt)
			f.pos += f.vel * dt
		else:
			f.respawn_timer -= dt
			if f.respawn_timer <= 0.0 and _spot_is_free(f.home, 3.0):
				f.active = true
				f.pos = f.home
				f.prev_pos = f.home
				f.vel = Vector2.ZERO
				f.hp = cfg.target_hp
				f.fuse = -1.0
				f.last_author = -1
				_emit("target_back", {"author": -1, "target": f.id, "pos": f.pos})

	for m in mines:
		m.prev_pos = m.pos
		m.vel *= exp(-2.0 * dt)
		m.pos += m.vel * dt
		m.arm = maxf(0.0, m.arm - dt)
	for c in supplies:
		if not c.active:
			c.timer -= dt
			if c.timer <= 0.0:
				c.active = true
				_emit("supply_back", {"author": -1, "target": c.id, "pos": c.pos})
	_drift()
	_siphons()
	_tick_docks()
	_update_hooks(commands)

	# 2) Collisions (deux passes pour les empilements).
	for _pass in 2:
		_collide_ships()
		_collide_ships_floaters()
		for s in ships:
			if s.alive:
				_collide_ship_world(s)
		for f in floaters:
			if f.active:
				_collide_floater_world(f)
	for key in _contact_cooldowns.keys():
		_contact_cooldowns[key] -= dt
		if _contact_cooldowns[key] <= 0.0:
			_contact_cooldowns.erase(key)

	# 3) Tirs, projectiles, puis tous les dégâts du tick ensemble.
	for s in ships:
		if not s.alive:
			continue
		var cmd := _command_for(commands, s.slot)
		s.jet_left = false
		s.jet_right = false
		s.rear_on = false
		s.front_on = false
		_use_main(s, cmd)
		# Le porteur d'un coffre garde ses flancs, mais ni l'arrière ni l'avant.
		if not carries_flag(s.slot):
			_use_rear(s, cmd)
			_use_front(s, cmd)
		_collect_supplies(s)
	_move_balls()
	_update_shells()
	_update_mines()
	_update_zones()
	_apply_damage()

	# 4) Barils qui sautent (leurs dégâts comptent dans ce tick), puis naufrages.
	_tick_barrels()
	for s in ships:
		if s.alive and s.hull <= 0.0:
			s.hull = 0.0
			s.alive = false
			s.respawn_timer = cfg.ship_respawn_delay
			_emit("sunk", {"author": _killer_of(s), "target": s.slot, "pos": s.pos})

	# 5) Manche : points, chrono, victoire.
	_tick_match()


## Empreinte de l'état, pour vérifier qu'une partie se rejoue à l'identique.
func state_hash() -> int:
	var parts := PackedStringArray()
	parts.append(str(tick))
	for s in ships:
		parts.append("%d:%.4f:%.4f:%.4f:%.3f:%s" % [s.slot, s.pos.x, s.pos.y, s.heading, s.hull, s.alive])
	for f in floaters:
		parts.append("%d:%.4f:%.4f:%.2f" % [f.id, f.pos.x, f.pos.y, f.hp])
	for b in balls:
		parts.append("%d:%.4f:%.4f" % [b.id, b.pos.x, b.pos.y])
	return "|".join(parts).hash()


# --- Navigation --------------------------------------------------------------

func _steer(s: ShipState, cmd: PlayerCommand) -> void:
	var m := cmd.move
	if s.held > 0.0:
		# Grappin : le navire est retenu, il ne bouge presque plus.
		s.vel *= exp(-6.0 * dt)
		return
	if s.stun > 0.0:
		# Soufre : la barre s'affole. On garde la main, mais le navire zigzague ;
		# sans barre, il part en rond.
		if m.length() > cfg.input_deadzone:
			m = m.rotated(sin(s.stun * 9.0) * 0.9)
		else:
			m = Vector2.from_angle(s.heading + 1.2) * 0.6
	var mag := minf(m.length(), 1.0)
	var fwd := s.forward()
	var v_fwd := s.vel.dot(fwd)
	if mag > cfg.input_deadzone:
		var diff := wrapf(m.angle() - s.heading, -PI, PI)
		var speed_factor := clampf(absf(v_fwd) / cfg.ship_max_speed, 0.0, 1.0)
		var turn_rate := deg_to_rad(cfg.ship_turn_rate_deg) * lerpf(cfg.ship_turn_at_rest, 1.0, speed_factor)
		if s.oil > 0.0:
			turn_rate *= 0.35
		if s.stun > 0.0:
			turn_rate *= 1.8
		var max_turn := turn_rate * dt
		s.heading = wrapf(s.heading + clampf(diff, -max_turn, max_turn), -PI, PI)
	# On redécompose la vitesse dans le nouveau cap : c'est ce qui crée la dérive en virage.
	fwd = s.forward()
	var lft := s.left()
	v_fwd = s.vel.dot(fwd)
	var v_lat := s.vel.dot(lft)
	if mag > cfg.input_deadzone:
		var diff_after := wrapf(m.angle() - s.heading, -PI, PI)
		var align := maxf(0.0, cos(diff_after))
		var boost := 1.0
		if s.front == "belier" and s.front_on:
			boost = cfg.charge_speed
		if s.rear == "mur" and s.rear_on:
			boost *= cfg.wall_speed
		if s.stun > 0.0:
			boost *= 0.8
		if s.slow > 0.0:
			boost *= cfg.chain_slow_factor
		if carries_flag(s.slot):
			boost *= cfg.flag_carrier_speed
		var target_speed := cfg.ship_max_speed * boost * mag * (0.3 + 0.7 * align)
		if v_fwd < target_speed:
			v_fwd = minf(v_fwd + cfg.ship_accel * boost * mag * dt, target_speed)
		else:
			v_fwd = maxf(v_fwd - cfg.ship_decel * dt, target_speed)
	else:
		v_fwd = move_toward(v_fwd, 0.0, cfg.ship_decel * dt)
	v_lat *= exp(-(cfg.ship_lateral_grip * (0.08 if s.oil > 0.0 else 1.0)) * dt)
	s.vel = fwd * v_fwd + lft * v_lat


# --- Tirs --------------------------------------------------------------------

## Tir de flanc selon l'arme : side = -1 pour bâbord (gauche), 1 pour tribord (droite).
func _fire_main(s: ShipState, side: int) -> void:
	var dir := s.left() if side < 0 else -s.left()
	var cd := cfg.cannon_cooldown
	match s.main:
		"":
			_shoot(s, dir, 0.0, "boulet", cfg.base_damage, cfg.cannon_ball_speed, cfg.cannon_range, cfg.cannon_spread_deg)
			cd = cfg.base_cooldown
		"bordees":
			for i in 3:
				var off := lerpf(-cfg.ship_half_length * 0.8, cfg.ship_half_length * 0.8, i / 2.0)
				var fan := deg_to_rad(cfg.bordee_fan_deg) * (i - 1) * float(side)
				_shoot(s, dir.rotated(fan), off, "bordee", cfg.bordee_damage, cfg.cannon_ball_speed, cfg.bordee_range, cfg.cannon_spread_deg * 0.5)
		"javelots":
			_shoot(s, dir, 0.0, "javelot", cfg.javelin_damage, cfg.javelin_speed, cfg.javelin_range, 1.0)
			cd = cfg.javelin_cooldown
		"rames":
			_shoot(s, dir, 0.0, "rame", cfg.chain_damage, cfg.cannon_ball_speed, cfg.cannon_range, cfg.cannon_spread_deg)
			cd = cfg.chain_cooldown
		"couleuvrine":
			_shoot(s, dir, 0.0, "couleuvrine", cfg.culverin_damage, cfg.culverin_speed, cfg.culverin_range, 1.0)
			s.vel -= dir * cfg.culverin_recoil
			cd = cfg.culverin_cooldown
		"mortier":
			var to := s.pos + dir * cfg.mortar_range + s.vel * cfg.mortar_flight * 0.5
			_lob(s, "mortier", s.pos + dir * cfg.ship_radius, to, cfg.mortar_flight, cfg.mortar_flight)
			cd = cfg.mortar_cooldown
	if s.main != "":
		s.main_ammo -= 1.0
	s.vel -= dir * cfg.cannon_recoil
	if side < 0:
		s.cd_left = cd
	else:
		s.cd_right = cd
	_emit("fire", {"author": s.slot, "target": -1, "pos": s.pos, "side": side, "dir": dir, "weapon": s.main})


## Un projectile tiré du navire. offset : place le long de la coque.
func _shoot(s: ShipState, dir: Vector2, offset: float, kind: String, damage: float, speed: float, reach: float, spread_deg: float) -> void:
	var origin := s.pos + s.forward() * offset + dir * (cfg.ship_radius + 0.15)
	if kind == "canon":
		origin = s.bow_point(cfg.ship_half_length) + dir * (cfg.ship_radius + 0.15)
	var spread := spread_deg
	if s.blind > 0.0:
		# Dans la fumée : on ne voit plus sa visée.
		spread += cfg.smoke_spread_deg
	var b := ProjectileState.new()
	b.id = _new_id()
	b.author = s.slot
	b.kind = kind
	b.damage = damage
	b.pos = origin
	b.prev_pos = origin
	b.vel = dir.rotated(deg_to_rad(rng.randf_range(-spread, spread))) * speed + s.vel * cfg.cannon_inherit_velocity
	b.life = reach / speed
	b.max_life = b.life
	balls.append(b)


func _move_balls() -> void:
	var keep: Array[ProjectileState] = []
	for b in balls:
		b.prev_pos = b.pos
		var a := b.pos
		var e := b.pos + b.vel * dt
		var best_t := 2.0
		var hit_kind := ""
		var hit_ship: ShipState = null
		var hit_floater: FloaterState = null
		var hit_rock := Vector2.ZERO
		for s in ships:
			if not s.alive or s.slot == b.author:
				continue
			var res := Geom.closest_segments(a, e, s.stern_point(cfg.ship_half_length), s.bow_point(cfg.ship_half_length))
			var c1: Vector2 = res[0]
			var c2: Vector2 = res[1]
			var t: float = res[2]
			if c1.distance_to(c2) <= cfg.ship_radius + cfg.ball_radius and t < best_t:
				best_t = t
				hit_kind = "ship"
				hit_ship = s
		for f in floaters:
			if not f.active:
				continue
			var t2 := Geom.segment_param(f.pos, a, e)
			if a.lerp(e, t2).distance_to(f.pos) <= cfg.target_radius + cfg.ball_radius and t2 < best_t:
				best_t = t2
				hit_kind = "floater"
				hit_floater = f
		# Un mur dressé derrière un navire arrête les tirs.
		for s in ships:
			if not s.alive or s.slot == b.author or not (s.rear == "mur" and s.rear_on):
				continue
			var w := wall_segment(s)
			var hit = Geometry2D.segment_intersects_segment(a, e, w[0], w[1])
			if hit != null:
				var tw := a.distance_to(hit) / maxf(a.distance_to(e), 0.0001)
				if tw < best_t:
					best_t = tw
					hit_kind = "wall"
		for rect in solid_rects:
			var t3 := Geom.segment_rect_t(a, e, rect.grow(cfg.ball_radius))
			if t3 >= 0.0 and t3 < best_t:
				best_t = t3
				hit_kind = "rock"
		for rock in solid_rocks:
			var t4 := Geom.segment_circle_t(a, e, Vector2(rock.x, rock.y), rock.z + cfg.ball_radius)
			if t4 >= 0.0 and t4 < best_t:
				best_t = t4
				hit_kind = "rock"
				hit_rock = Vector2(rock.x, rock.y)
		if best_t <= 1.0:
			var p := a.lerp(e, best_t)
			match hit_kind:
				"ship":
					_pending_damage.append({"ship": hit_ship, "amount": b.damage, "author": b.author, "cause": b.kind})
					hit_ship.vel += b.vel.normalized() * (cfg.culverin_knockback if b.kind == "couleuvrine" else cfg.ball_knockback)
					if b.kind == "rame":
						hit_ship.slow = cfg.chain_slow_time
					_emit("hit", {"author": b.author, "target": hit_ship.slot, "pos": p, "weapon": b.kind})
				"floater":
					_pending_damage.append({"floater": hit_floater, "amount": b.damage, "author": b.author, "cause": b.kind})
					hit_floater.vel += b.vel.normalized() * cfg.ball_knockback * 4.0
					_emit("hit_target", {"author": b.author, "target": hit_floater.id, "pos": p})
				"rock":
					_emit("impact", {"author": b.author, "target": -1, "pos": p})
					if b.author >= 0:
						_poke_kraken(b.author, hit_rock)
				"wall":
					_emit("impact", {"author": b.author, "target": -1, "pos": p, "wall": true})
			continue
		b.pos = e
		b.life -= dt
		if not _bounds.has_point(b.pos):
			_emit("impact", {"author": b.author, "target": -1, "pos": b.pos.clamp(_bounds.position, _bounds.end)})
			continue
		if b.life <= 0.0:
			_emit("splash", {"author": b.author, "target": -1, "pos": b.pos})
			continue
		keep.append(b)
	balls = keep


func _apply_damage() -> void:
	for d in _pending_damage:
		var amount: float = d["amount"]
		if d.has("ship"):
			var s: ShipState = d["ship"]
			if not s.alive or s.invuln > 0.0:
				continue
			if d["author"] != s.slot and same_team(d["author"], s.slot):
				amount *= cfg.friendly_fire
			s.hull = maxf(0.0, s.hull - amount)
			s.last_damage_author = d["author"]
			if d["author"] >= 0 and is_enemy(d["author"], s.slot) and amount > 0.0:
				s.last_enemy_author = d["author"]
				s.last_enemy_time = tick * dt
			_emit("damage", {"author": d["author"], "target": s.slot, "pos": s.pos, "amount": amount, "cause": d["cause"]})
		elif d.has("floater"):
			var f: FloaterState = d["floater"]
			if f.active:
				f.hp = maxf(0.0, f.hp - amount)
				if d["author"] >= 0 and f.fuse < 0.0:
					f.last_author = d["author"]


# --- Collisions --------------------------------------------------------------

func _collide_ships() -> void:
	var min_d := cfg.ship_radius * 2.0
	var hl := cfg.ship_half_length
	for i in ships.size():
		var a := ships[i]
		if not a.alive:
			continue
		for j in range(i + 1, ships.size()):
			var b := ships[j]
			if not b.alive:
				continue
			var res := Geom.closest_segments(a.stern_point(hl), a.bow_point(hl), b.stern_point(hl), b.bow_point(hl))
			var ca: Vector2 = res[0]
			var cb: Vector2 = res[1]
			var d := ca - cb
			var dist := d.length()
			if dist >= min_d:
				continue
			var n := Vector2.RIGHT
			if dist > 1e-5:
				n = d / dist
			elif a.pos.distance_to(b.pos) > 1e-5:
				n = (a.pos - b.pos).normalized()
			var overlap := min_d - dist
			a.pos += n * overlap * 0.5
			b.pos -= n * overlap * 0.5
			var rel := (a.vel - b.vel).dot(n)
			if rel >= 0.0:
				continue
			var impulse := -(1.0 + cfg.restitution) * rel * 0.5
			a.vel += n * impulse
			b.vel -= n * impulse
			var key := "ship:%d:%d" % [a.slot, b.slot]
			if _contact_cooldowns.has(key):
				continue
			var impact := -rel
			var contact := (ca + cb) * 0.5
			var a_bow := _rams_with_bow(a, contact, -n)
			var b_bow := _rams_with_bow(b, contact, n)
			var a_charge := a_bow and a.front == "belier" and a.front_on
			var b_charge := b_bow and b.front == "belier" and b.front_on
			if impact > cfg.ram_damage_threshold or ((a_charge or b_charge) and impact > 2.0):
				var dmg := clampf((impact - cfg.ram_damage_threshold) * cfg.ram_damage_per_speed, 0.0, cfg.ram_damage_max)
				# L'attaquant est celui dont la proue frappe : il prend moins.
				var dmg_a := dmg
				var dmg_b := dmg
				if a_bow and not b_bow:
					dmg_a = dmg * cfg.ram_attacker_share
				elif b_bow and not a_bow:
					dmg_b = dmg * cfg.ram_attacker_share
				# Bélier en charge : gros dégâts, mais le choc abîme aussi un peu son navire.
				if a_charge:
					dmg_b = maxf(dmg_b, cfg.charge_damage)
					dmg_a = maxf(dmg_a, cfg.charge_damage * cfg.charge_self)
				if b_charge:
					dmg_a = maxf(dmg_a, cfg.charge_damage)
					dmg_b = maxf(dmg_b, cfg.charge_damage * cfg.charge_self)
				# Cause : « belier » quand l'autre chargeait au bélier, « ram » pour un simple choc
				# (séparés pour les statistiques, troisième audit de GPT).
				_pending_damage.append({"ship": a, "amount": dmg_a, "author": b.slot, "cause": "belier" if b_charge else "ram"})
				_pending_damage.append({"ship": b, "amount": dmg_b, "author": a.slot, "cause": "belier" if a_charge else "ram"})
				_contact_cooldowns[key] = cfg.ram_immunity
				_emit("ram", {"author": a.slot, "target": b.slot, "pos": contact, "impact": impact, "amount": maxf(dmg_a, dmg_b), "charge": a_charge or b_charge})
			elif impact > 1.5:
				_contact_cooldowns[key] = 0.3
				_emit("bump", {"author": a.slot, "target": b.slot, "pos": contact, "impact": impact})


func _collide_ships_floaters() -> void:
	var m_f := cfg.target_mass_ratio
	var min_d := cfg.ship_radius + cfg.target_radius
	for s in ships:
		if not s.alive:
			continue
		for f in floaters:
			if not f.active:
				continue
			var c := Geom.closest_on_segment(f.pos, s.stern_point(cfg.ship_half_length), s.bow_point(cfg.ship_half_length))
			var d := f.pos - c
			var dist := d.length()
			if dist >= min_d:
				continue
			var n := d / dist if dist > 1e-5 else Vector2.UP
			var overlap := min_d - dist
			f.pos += n * overlap * (1.0 / (1.0 + m_f))
			s.pos -= n * overlap * (m_f / (1.0 + m_f))
			var rel := (f.vel - s.vel).dot(n)
			if rel < -cfg.barrel_impact_speed and f.vel.length() > s.vel.length() and f.fuse < 0.0:
				# Un baril lancé (au grappin, par une explosion) saute contre la coque.
				# (une mèche déjà allumée garde son auteur : _light_barrel ne la rallume pas)
				if f.fuse < 0.0:
					_light_barrel(f, f.last_author if f.last_author >= 0 else s.slot, 0.08)
				else:
					f.fuse = minf(f.fuse, 0.08)
			elif rel < 0.0 and f.fuse < 0.0:
				f.last_author = s.slot
			if rel < 0.0:
				var j := -(1.0 + cfg.restitution) * rel / (1.0 / m_f + 1.0)
				f.vel += n * j / m_f
				s.vel -= n * j


func _collide_ship_world(s: ShipState) -> void:
	var fwd := s.forward()
	var hl := cfg.ship_half_length
	var points: Array[Vector2] = [s.pos - fwd * hl, s.pos, s.pos + fwd * hl]
	var total := Vector2.ZERO
	for p in points:
		var q := p + total
		var push := Geom.circle_into_bounds(q, cfg.ship_radius, _bounds)
		for rect in solid_rects:
			push += Geom.circle_out_of_rect(q + push, cfg.ship_radius, rect)
		total += push
	for rock in solid_rocks:
		var center := Vector2(rock.x, rock.y)
		var on_axis := Geom.closest_on_segment(center, s.pos + total - fwd * hl, s.pos + total + fwd * hl)
		total += Geom.circle_out_of_circle(on_axis, cfg.ship_radius, center, rock.z)
	if total == Vector2.ZERO:
		return
	s.pos += total
	var n := total.normalized()
	var vn := s.vel.dot(n)
	if vn < 0.0:
		s.vel -= n * vn * (1.0 + cfg.restitution * 0.5)
		var key := "wall:%d" % s.slot
		if -vn > 4.0 and not _contact_cooldowns.has(key):
			_contact_cooldowns[key] = 0.4
			_emit("bump_wall", {"author": s.slot, "target": -1, "pos": s.pos, "impact": -vn})


func _collide_floater_world(f: FloaterState) -> void:
	var push := Geom.circle_into_bounds(f.pos, cfg.target_radius, _bounds)
	for rect in solid_rects:
		push += Geom.circle_out_of_rect(f.pos + push, cfg.target_radius, rect)
	for rock in solid_rocks:
		push += Geom.circle_out_of_circle(f.pos + push, cfg.target_radius, Vector2(rock.x, rock.y), rock.z)
	if push == Vector2.ZERO:
		return
	f.pos += push
	var n := push.normalized()
	var vn := f.vel.dot(n)
	if vn < 0.0:
		f.vel -= n * vn * (1.0 + cfg.restitution)


# --- Outils ------------------------------------------------------------------

func _respawn(s: ShipState) -> void:
	s.pos = s.spawn_pos
	s.prev_pos = s.pos
	s.heading = s.spawn_heading
	s.prev_heading = s.heading
	s.vel = Vector2.ZERO
	s.hull = cfg.ship_hull
	s.cd_left = 0.0
	s.cd_right = 0.0
	s.invuln = cfg.spawn_invulnerability
	s.alive = true
	s.last_damage_author = -1
	s.last_enemy_author = -1
	s.last_enemy_time = -100.0
	s.hook_target = -1
	s.hook_anchor_on = false
	s.hook_floater = -1
	s.moored = false
	s.dock = -1
	s.repair_clock = 0.0
	s.rear = ""
	s.main = ""
	s.front = ""
	s.rear_ammo = 0.0
	s.main_ammo = 0.0
	s.front_ammo = 0.0
	s.rear_cd = 0.0
	s.front_cd = 0.0
	s.held = 0.0
	s.stun = 0.0
	s.cc_immune = 0.0
	s.burn = 0.0
	s.oil = 0.0
	s.blind = 0.0
	s.slow = 0.0


func _spawn_is_free(s: ShipState) -> bool:
	for o in ships:
		if o != s and o.alive and o.pos.distance_to(s.spawn_pos) < 4.0:
			return false
	return true


func _spot_is_free(p: Vector2, radius: float) -> bool:
	for o in ships:
		if o.alive and o.pos.distance_to(p) < radius:
			return false
	return true


func _command_for(commands: Dictionary, slot: int) -> PlayerCommand:
	var c: PlayerCommand = commands.get(slot, null)
	if c == null:
		return PlayerCommand.new()
	# Une seule arme secondaire, un seul bouton : A et B font la même chose, qu'elle
	# soit d'avant ou d'arrière.
	c.front_pressed = c.front_pressed or c.rear_pressed
	c.front_held = c.front_held or c.rear_held
	c.rear_pressed = c.front_pressed
	c.rear_held = c.front_held
	return c


func _new_id() -> int:
	_next_id += 1
	return _next_id - 1


func _emit(type: String, data: Dictionary) -> void:
	data["type"] = type
	data["tick"] = tick
	data["id"] = _next_event_id
	_next_event_id += 1
	events.append(data)


# --- Caisses et armes --------------------------------------------------------

## Les armes que donnent les caisses : 8 en tout (Tanguy, 18 déc. : moins de chaos).
## Chacune a une action franche. Les autres (mur, huile, fumée, boulets ramés, canon de proue,
## soufre, appât) restent dans le code mais ne sortent plus des caisses.
const REAR_WEAPONS := ["mines", "feu"]
const MAIN_WEAPONS := ["javelots", "flammes", "bordees", "rames", "couleuvrine"]
const FRONT_WEAPONS := ["belier", "grappin"]
## Armes qu'on tient : leurs munitions sont des secondes.
const HELD_WEAPONS := ["feu", "mur", "fumee", "flammes", "belier"]


func _random_in(kind: String) -> String:
	var pool: Array = REAR_WEAPONS
	if kind == "flancs":
		pool = MAIN_WEAPONS
	elif kind == "avant":
		pool = FRONT_WEAPONS
	elif kind == "secondaire":
		pool = FRONT_WEAPONS + REAR_WEAPONS
	return pool[rng.randi() % pool.size()]


func ammo_for(weapon: String) -> float:
	if weapon == "couleuvrine":
		return float(cfg.culverin_shots)
	return cfg.weapon_seconds if HELD_WEAPONS.has(weapon) else float(cfg.weapon_shots)


func _collect_supplies(s: ShipState) -> void:
	for c in supplies:
		if not c.active:
			continue
		var on := Geom.closest_on_segment(c.pos, s.stern_point(cfg.ship_half_length), s.bow_point(cfg.ship_half_length))
		if on.distance_to(c.pos) > cfg.ship_radius + cfg.supply_radius:
			continue
		c.active = false
		c.item = ""
		if c.kind == "soin":
			s.hull = minf(cfg.ship_hull, s.hull + cfg.repair_amount)
			c.timer = cfg.repair_respawn
		else:
			# L'arme est tirée au hasard dans la catégorie ; elle remplace l'ancienne.
			c.item = _random_in(c.kind)
			c.timer = cfg.weapon_respawn
			var place := c.kind
			if place == "secondaire":
				# Elle remplace la secondaire d'avant comme celle d'arrière : une seule à la fois.
				place = "avant" if FRONT_WEAPONS.has(c.item) else "arriere"
				if s.hook_target >= 0 or s.hook_anchor_on or s.hook_floater >= 0:
					_break_hook(s)
				s.front = ""
				s.front_ammo = 0.0
				s.rear = ""
				s.rear_ammo = 0.0
			match place:
				"arriere":
					s.rear = c.item
					s.rear_ammo = ammo_for(c.item)
				"flancs":
					s.main = c.item
					s.main_ammo = ammo_for(c.item)
				"avant":
					if s.hook_target >= 0 or s.hook_anchor_on or s.hook_floater >= 0:
						_break_hook(s)
					s.front = c.item
					s.front_ammo = ammo_for(c.item)
		_emit("pickup", {"author": s.slot, "target": c.id, "pos": c.pos, "kind": c.kind, "item": c.item})


## Une place vidée : l'arme disparaît quand ses munitions sont épuisées.
func _spent(s: ShipState, place: String) -> void:
	var was := ""
	match place:
		"arriere":
			was = s.rear
			s.rear = ""
		"flancs":
			was = s.main
			s.main = ""
		"avant":
			was = s.front
			s.front = ""
	_emit("spent", {"author": s.slot, "target": s.slot, "pos": s.pos, "kind": place, "item": was})


func _use_main(s: ShipState, cmd: PlayerCommand) -> void:
	if s.main == "flammes":
		# Flammes : les gâchettes crachent du feu tant qu'on les tient.
		if cmd.fire_left:
			_flame(s, -1)
		if cmd.fire_right:
			_flame(s, 1)
		if cmd.fire_left or cmd.fire_right:
			s.main_ammo -= dt
	else:
		if cmd.fire_left and s.cd_left <= 0.0:
			_fire_main(s, -1)
		if cmd.fire_right and s.cd_right <= 0.0:
			_fire_main(s, 1)
	if s.main != "" and s.main_ammo <= 0.0:
		_spent(s, "flancs")


func _use_rear(s: ShipState, cmd: PlayerCommand) -> void:
	var w := s.rear
	if w == "":
		return
	var stern := s.stern_point(cfg.ship_half_length) - s.forward() * (cfg.ship_radius + 0.4)
	match w:
		"mines":
			if cmd.rear_pressed and s.rear_cd <= 0.0:
				_drop_mine(s)
				s.rear_ammo -= 1.0
				s.rear_cd = cfg.mine_cooldown
		"huile":
			if cmd.rear_pressed and s.rear_cd <= 0.0:
				var z := _zone("huile", s.slot, stern - s.forward() * cfg.oil_radius * 0.6, cfg.oil_radius, cfg.oil_life)
				z.arm = cfg.oil_arm
				_cap_zones("huile", s.slot, cfg.oil_per_player)
				s.rear_ammo -= 1.0
				s.rear_cd = cfg.oil_cooldown
				_emit("oil_drop", {"author": s.slot, "target": z.id, "pos": z.pos})
		"feu", "mur", "fumee":
			if cmd.rear_held:
				s.rear_on = true
				s.rear_ammo -= dt
				if w == "feu" and tick % 10 == 0:
					_zone("feu", s.slot, stern, cfg.fire_radius, cfg.fire_life)
				elif w == "fumee" and tick % 15 == 0:
					_zone("fumee", s.slot, stern - s.forward() * 0.8, cfg.smoke_radius, cfg.smoke_life)
	if s.rear_ammo <= 0.0:
		_spent(s, "arriere")


func _use_front(s: ShipState, cmd: PlayerCommand) -> void:
	var w := s.front
	if w == "":
		# Rien à la proue : A lance une amarre sur la bitte la plus proche.
		if cmd.front_pressed and s.front_cd <= 0.0 and s.hook_target < 0 and not s.hook_anchor_on and s.hook_floater < 0:
			_moor(s)
		return
	var bow := s.bow_point(cfg.ship_half_length)
	var fwd := s.forward()
	match w:
		"belier":
			if cmd.front_held and s.held <= 0.0:
				s.front_on = true
				s.front_ammo -= dt
		"canon":
			if cmd.front_pressed and s.front_cd <= 0.0:
				_shoot(s, fwd, 0.0, "canon", cfg.bow_damage, cfg.cannon_ball_speed, cfg.bow_range, 1.5)
				s.vel -= fwd * cfg.cannon_recoil
				s.front_ammo -= 1.0
				s.front_cd = cfg.bow_cooldown
				_emit("fire", {"author": s.slot, "target": -1, "pos": s.pos, "side": 0, "dir": fwd, "weapon": "canon"})
		"grappin":
			if cmd.front_pressed and s.front_cd <= 0.0 and s.hook_target < 0 and not s.hook_anchor_on and s.hook_floater < 0:
				_throw_hook(s)
				s.front_ammo -= 1.0
				s.front_cd = cfg.hook_cooldown
		"soufre":
			if cmd.front_pressed and s.front_cd <= 0.0:
				_lob(s, "soufre", bow, bow + fwd * cfg.sulfur_range + s.vel * cfg.sulfur_flight * 0.5, cfg.sulfur_flight, cfg.sulfur_flight)
				s.front_ammo -= 1.0
				s.front_cd = cfg.sulfur_cooldown
		"appat":
			if cmd.front_pressed and s.front_cd <= 0.0:
				_lob(s, "appat", bow, bow + fwd * cfg.bait_range + s.vel * cfg.bait_flight * 0.5, cfg.bait_flight, cfg.bait_flight + cfg.bait_delay)
				s.front_ammo -= 1.0
				s.front_cd = cfg.bait_cooldown
	# Le grappin reste accroché jusqu'au bout, même si c'était le dernier lancer.
	if s.front_ammo <= 0.0 and s.hook_target < 0 and not s.hook_anchor_on and s.hook_floater < 0:
		_spent(s, "avant")


## Le mur : un segment dressé en travers, juste derrière la poupe.
func wall_segment(s: ShipState) -> PackedVector2Array:
	var c := s.stern_point(cfg.ship_half_length) - s.forward() * (cfg.ship_radius + 0.55)
	var l := s.left() * cfg.wall_width * 0.5
	return PackedVector2Array([c - l, c + l])


## Jet de feu continu sur un flanc : petits dégâts tant que la cible reste dedans.
func _flame(s: ShipState, side: int) -> void:
	var dir := s.left() if side < 0 else -s.left()
	if side < 0:
		s.jet_left = true
	else:
		s.jet_right = true
	var fwd := s.forward()
	for o in ships:
		if o == s or not o.alive:
			continue
		var rel := o.pos - s.pos
		var out := rel.dot(dir)
		var along := absf(rel.dot(fwd))
		if out > 0.0 and out < cfg.flames_length + cfg.ship_radius and along < cfg.flames_width * 0.5 + cfg.ship_half_length:
			_pending_damage.append({"ship": o, "amount": cfg.flames_dps * dt, "author": s.slot, "cause": "flammes"})
	for f in floaters:
		if not f.active:
			continue
		var rel := f.pos - s.pos
		var out := rel.dot(dir)
		if out > 0.0 and out < cfg.flames_length and absf(rel.dot(fwd)) < cfg.flames_width * 0.5 + cfg.ship_half_length:
			_pending_damage.append({"floater": f, "amount": cfg.flames_dps * dt, "author": s.slot, "cause": "flammes"})
	for m in mines:
		var rel := m.pos - s.pos
		var out := rel.dot(dir)
		if m.arm <= 0.0 and out > 0.0 and out < cfg.flames_length and absf(rel.dot(fwd)) < cfg.flames_width * 0.5 + cfg.ship_half_length:
			m.arm = -1.0
	# Une nappe d'huile dans le jet s'embrase.
	for z in zones:
		var rel := z.pos - s.pos
		var out := rel.dot(dir)
		if z.kind == "huile" and z.burning <= 0.0 and out > 0.0 and out < cfg.flames_length + z.radius and absf(rel.dot(fwd)) < cfg.flames_width * 0.5 + z.radius:
			_ignite(z, s.slot)


func _rams_with_bow(s: ShipState, contact: Vector2, toward: Vector2) -> bool:
	var bow := s.bow_point(cfg.ship_half_length)
	var stern := s.stern_point(cfg.ship_half_length)
	return contact.distance_to(bow) < contact.distance_to(stern) * 0.6 and s.forward().dot(toward) > 0.5


# --- Zones sur l'eau : feu, huile, fumée, soufre ------------------------------

func _zone(kind: String, author: int, at: Vector2, radius: float, life: float) -> ZoneState:
	var z := ZoneState.new()
	z.id = _new_id()
	z.kind = kind
	z.author = author
	z.pos = at
	z.radius = radius
	z.life = life
	z.max_life = life
	zones.append(z)
	return z


## Pas plus de n zones de ce genre par joueur : la plus ancienne disparaît.
func _cap_zones(kind: String, author: int, n: int) -> void:
	var mine_list: Array[ZoneState] = []
	for z in zones:
		if z.kind == kind and z.author == author:
			mine_list.append(z)
	while mine_list.size() > n:
		zones.erase(mine_list.pop_front())


func _ignite(z: ZoneState, author: int) -> void:
	z.burning = cfg.fire_life
	z.life = cfg.fire_life
	z.max_life = cfg.fire_life
	z.author = author
	_emit("oil_fire", {"author": author, "target": z.id, "pos": z.pos})


func _ship_in(s: ShipState, at: Vector2, radius: float) -> bool:
	var on := Geom.closest_on_segment(at, s.stern_point(cfg.ship_half_length), s.bow_point(cfg.ship_half_length))
	return on.distance_to(at) <= radius + cfg.ship_radius * 0.6


func _update_zones() -> void:
	var keep: Array[ZoneState] = []
	# Le feu (traînée ou huile en feu) embrase les nappes qu'il touche.
	for z in zones:
		if z.kind == "feu" or z.burning > 0.0:
			for o in zones:
				if o.kind == "huile" and o.burning <= 0.0 and o.pos.distance_to(z.pos) < o.radius + z.radius * 0.7:
					_ignite(o, z.author)
	for z in zones:
		z.life -= dt
		z.arm -= dt
		if z.burning > 0.0:
			z.burning -= dt
		if z.life <= 0.0:
			continue
		keep.append(z)
		var fire := z.kind == "feu" or z.burning > 0.0
		if fire:
			for f in floaters:
				if f.active and f.fuse < 0.0 and f.pos.distance_to(z.pos) < z.radius + cfg.target_radius * 0.5:
					_light_barrel(f, z.author, cfg.barrel_fire_fuse)
		for s in ships:
			if not s.alive or not _ship_in(s, z.pos, z.radius):
				continue
			if fire:
				# Le poseur du feu grégeois est devant sa traînée : elle ne le brûle pas.
				if z.kind == "feu" and s.slot == z.author:
					continue
				_pending_damage.append({"ship": s, "amount": cfg.fire_dps * dt, "author": z.author, "cause": "feu"})
				s.burn = cfg.burn_time
				s.burn_author = z.author
			elif z.kind == "huile":
				if z.arm <= 0.0:
					if s.oil <= 0.0:
						_emit("slip", {"author": z.author, "target": s.slot, "pos": s.pos})
					s.oil = cfg.oil_time
			elif z.kind == "fumee":
				s.blind = 0.2
			elif z.kind == "soufre":
				if s.stun <= 0.0 and s.held <= 0.0 and s.cc_immune <= 0.0:
					s.stun = cfg.sulfur_time
					_emit("stun", {"author": z.author, "target": s.slot, "pos": s.pos})
	zones = keep


# --- Mines -------------------------------------------------------------------

func _drop_mine(s: ShipState) -> void:
	var m := MineState.new()
	m.id = _new_id()
	m.author = s.slot
	m.pos = s.pos - s.forward() * (cfg.ship_half_length + cfg.ship_radius + cfg.mine_radius + 0.3)
	m.prev_pos = m.pos
	m.vel = s.vel * 0.2
	m.arm = cfg.mine_arm_time
	m.born_tick = tick
	mines.append(m)
	# Pas plus de trois mines par joueur : la plus ancienne disparaît.
	var mine_list: Array[MineState] = []
	for o in mines:
		if o.author == s.slot:
			mine_list.append(o)
	if mine_list.size() > cfg.mines_per_player:
		mines.erase(mine_list[0])
		_emit("mine_gone", {"author": s.slot, "target": mine_list[0].id, "pos": mine_list[0].pos})
	_emit("mine_drop", {"author": s.slot, "target": m.id, "pos": m.pos})


func _update_mines() -> void:
	# Un boulet qui touche une mine la fait sauter ; un navire qui la touche aussi.
	var blow: Array[MineState] = []
	for m in mines:
		if m.arm < 0.0:
			blow.append(m)
			continue
		if m.arm > 0.0:
			continue
		for s in ships:
			if not s.alive:
				continue
			var on := Geom.closest_on_segment(m.pos, s.stern_point(cfg.ship_half_length), s.bow_point(cfg.ship_half_length))
			if on.distance_to(m.pos) <= cfg.ship_radius + cfg.mine_radius:
				blow.append(m)
				break
	for b in balls:
		for m in mines:
			if not blow.has(m) and b.pos.distance_to(m.pos) <= cfg.mine_radius + cfg.ball_radius + 0.2:
				blow.append(m)
				b.life = 0.0
	var i := 0
	while i < blow.size():
		var m := blow[i]
		i += 1
		_emit("mine_blast", {"author": m.author, "target": m.id, "pos": m.pos})
		for s in ships:
			if not s.alive:
				continue
			var d := s.pos.distance_to(m.pos)
			if d <= cfg.mine_blast:
				var k := 1.0 - 0.5 * clampf(d / cfg.mine_blast, 0.0, 1.0)
				_pending_damage.append({"ship": s, "amount": cfg.mine_damage * k, "author": m.author, "cause": "mine"})
				var away := (s.pos - m.pos).normalized() if d > 0.01 else Vector2.RIGHT
				s.vel += away * cfg.mine_knockback * k
		for f in floaters:
			if f.active and f.pos.distance_to(m.pos) <= cfg.mine_blast:
				_pending_damage.append({"floater": f, "amount": cfg.mine_damage, "author": m.author, "cause": "mine"})
		# Réaction en chaîne.
		for o in mines:
			if not blow.has(o) and o.pos.distance_to(m.pos) <= cfg.mine_blast:
				blow.append(o)
	for m in blow:
		mines.erase(m)


# --- Barils de poudre --------------------------------------------------------

func _floater(id: int) -> FloaterState:
	for f in floaters:
		if f.id == id:
			return f
	return null


func _light_barrel(f: FloaterState, author: int, fuse: float) -> void:
	if not f.active or f.fuse >= 0.0:
		return
	f.fuse = fuse
	if author >= 0:
		f.last_author = author
	_emit("barrel_lit", {"author": f.last_author, "target": f.id, "pos": f.pos})


## Mèches qui brûlent, barils qui sautent. Un baril touché s'allume ; l'explosion
## allume ses voisins : les réactions en chaîne se voient, un baril après l'autre.
func _tick_barrels() -> void:
	_pending_damage.clear()
	var blew := false
	for f in floaters:
		if not f.active or f.fuse < 0.0:
			continue
		f.fuse -= dt
		if f.fuse > 0.0:
			continue
		f.active = false
		f.fuse = -1.0
		f.respawn_timer = cfg.target_respawn
		blew = true
		_emit("barrel_blast", {"author": f.last_author, "target": f.id, "pos": f.pos})
		_emit("target_destroyed", {"author": f.last_author, "target": f.id, "pos": f.pos})
		_blast(f.last_author, f.pos, cfg.barrel_blast, cfg.barrel_damage, cfg.barrel_knockback, "baril")
	if blew:
		_apply_damage()
	for f in floaters:
		if f.active and f.hp <= 0.0 and f.fuse < 0.0:
			_light_barrel(f, -1, cfg.barrel_fuse)


# --- Grappin -----------------------------------------------------------------

func _update_hooks(commands: Dictionary) -> void:
	for s in ships:
		if not s.alive:
			if s.hook_target >= 0 or s.hook_anchor_on or s.hook_floater >= 0:
				_break_hook(s)
			continue
		var cmd := _command_for(commands, s.slot)
		var hooked := s.hook_target >= 0 or s.hook_anchor_on or s.hook_floater >= 0
		if not hooked:
			continue
		if cmd.front_pressed:
			# Appuyer à nouveau lâche le câble.
			_break_hook(s)
			continue
		s.hook_time += dt
		if s.moored and s.hook_time > cfg.moor_time:
			_break_hook(s)
			continue
		var end := s.hook_anchor
		var t: ShipState = null
		var fl: FloaterState = null
		if s.hook_target >= 0:
			t = get_ship(s.hook_target)
			if t == null or not t.alive:
				_break_hook(s)
				continue
			end = t.pos
		elif s.hook_floater >= 0:
			fl = _floater(s.hook_floater)
			if fl == null or not fl.active:
				_break_hook(s)
				continue
			end = fl.pos
		var bow := s.bow_point(cfg.ship_half_length)
		var dist := bow.distance_to(end)
		if s.hook_time > cfg.hook_max_time or dist > cfg.hook_break_distance or _cable_blocked(bow, end, s):
			_break_hook(s)
			continue
		if t != null or fl != null:
			# Le câble se raccourcit et tire : la cible garde la barre, c'est un bras de fer.
			s.hook_len = maxf(cfg.hook_min_len, minf(s.hook_len, dist) - cfg.hook_reel_speed * dt)
			if dist > s.hook_len:
				var dir_t := (end - bow) / maxf(dist, 0.001)
				var excess := dist - s.hook_len
				if t != null:
					# Deux câbles sur la même cible se partagent la traction : la cible
					# n'est jamais tirée plus fort qu'avec un seul.
					var cables := 0
					for o in ships:
						if o.alive and o.hook_target == t.slot:
							cables += 1
					var share := 0.7 / maxf(1.0, cables)
					t.pos -= dir_t * excess * share
					s.pos += dir_t * excess * (1.0 - share)
					var rel := (t.vel - s.vel).dot(dir_t)
					if rel > 0.0:
						t.vel -= dir_t * rel * share
						s.vel += dir_t * rel * (1.0 - share)
				else:
					# Un baril est léger : il suit, et garde son élan quand on lâche.
					fl.pos -= dir_t * excess
					var rel_f := (fl.vel - s.vel).dot(dir_t)
					if rel_f > 0.0:
						fl.vel -= dir_t * rel_f
					fl.vel -= dir_t * cfg.hook_reel_speed * 0.8 * dt * 10.0
					if fl.fuse < 0.0:
						fl.last_author = s.slot
		elif s.hook_anchor_on:
			# Point fixe : on pivote autour, le câble ne s'allonge pas.
			var dir := (end - bow) / maxf(dist, 0.001)
			if dist > s.hook_len:
				var outward := -dir
				var vo := s.vel.dot(outward)
				if vo > 0.0:
					s.vel -= outward * vo
				s.pos += dir * (dist - s.hook_len)


func _throw_hook(s: ShipState) -> void:
	var a := s.bow_point(cfg.ship_half_length)
	var e := a + s.forward() * cfg.hook_range
	var best_t := 2.0
	var target: ShipState = null
	var anchor := Vector2.ZERO
	var anchored := false
	var barrel: FloaterState = null
	for o in ships:
		if o == s or not o.alive:
			continue
		var res := Geom.closest_segments(a, e, o.stern_point(cfg.ship_half_length), o.bow_point(cfg.ship_half_length))
		var c1: Vector2 = res[0]
		var c2: Vector2 = res[1]
		var t: float = res[2]
		if c1.distance_to(c2) <= cfg.ship_radius + 0.45 and t < best_t:
			best_t = t
			target = o
			anchored = false
			barrel = null
	for f in floaters:
		if not f.active:
			continue
		var tf := Geom.segment_param(f.pos, a, e)
		if a.lerp(e, tf).distance_to(f.pos) <= cfg.target_radius + 0.45 and tf < best_t:
			best_t = tf
			barrel = f
			target = null
	for i in arena.rocks.size():
		var rock := arena.rocks[i]
		var t4 := Geom.segment_circle_t(a, e, Vector2(rock.x, rock.y), rock.z + 0.3)
		if t4 >= 0.0 and t4 < best_t:
			best_t = t4
			target = null
			barrel = null
			# Les petits rochers et les pieds du kraken servent de points d'ancrage.
			anchored = rock.z <= 2.0
			anchor = a.lerp(e, t4)
	if target != null:
		var count := 0
		for o in ships:
			if o.hook_target == target.slot:
				count += 1
		# Pas d'acharnement : une cible tout juste libérée glisse entre les crocs.
		if count >= cfg.hook_max_on_target or target.cc_immune > 0.0 or target.stun > 0.0 or target.held > 0.0:
			target = null
	if target == null and barrel == null and not anchored:
		_emit("hook_miss", {"author": s.slot, "target": -1, "pos": e if best_t > 1.0 else a.lerp(e, best_t)})
		return
	s.hook_time = 0.0
	if target != null:
		# La cible est tirée vers le tireur ; elle garde la barre et peut résister.
		s.hook_target = target.slot
		s.hook_len = a.distance_to(target.pos)
		_emit("hook", {"author": s.slot, "target": target.slot, "pos": target.pos})
	elif barrel != null:
		# Un baril au bout du câble : on le remorque, on le fait tournoyer, on le lâche.
		s.hook_floater = barrel.id
		s.hook_len = a.distance_to(barrel.pos)
		if barrel.fuse < 0.0:
			barrel.last_author = s.slot
		_emit("hook", {"author": s.slot, "target": -1, "pos": barrel.pos})
	else:
		s.hook_anchor = anchor
		s.hook_anchor_on = true
		s.hook_len = a.distance_to(anchor)
		_emit("hook", {"author": s.slot, "target": -1, "pos": anchor})


func _break_hook(s: ShipState) -> void:
	if s.hook_target >= 0:
		var t := get_ship(s.hook_target)
		if t != null:
			t.cc_immune = cfg.cc_immunity
	s.hook_target = -1
	s.hook_anchor_on = false
	s.hook_floater = -1
	s.moored = false
	s.front_cd = maxf(s.front_cd, 0.4)
	_emit("hook_break", {"author": s.slot, "target": -1, "pos": s.pos})

func _cable_blocked(a: Vector2, b: Vector2, s: ShipState) -> bool:
	# Une bitte est plantée sur le quai : le dernier bout de l'amarre passe au-dessus.
	if s.hook_anchor_on and a.distance_to(b) > 1.2:
		b -= (b - a).normalized() * 1.0
	for rock in solid_rocks:
		var c := Vector2(rock.x, rock.y)
		if s.hook_anchor_on and c.distance_to(s.hook_anchor) <= rock.z + 0.5:
			continue
		var t := Geom.segment_circle_t(a, b, c, rock.z * 0.85)
		if t >= 0.0 and t < 0.97:
			return true
	for rect in solid_rects:
		var t := Geom.segment_rect_t(a, b, rect)
		if t >= 0.0 and t < 0.97:
			return true
	return false


# --- Pont-levis ----------------------------------------------------------------

## Cycle : levé, avertissement, descente, baissé, montée. En course, il reste levé
## (les portes de bouées passent par ce canal).
func _tick_drawbridges() -> void:
	if arena.drawbridges.is_empty():
		return
	var was_down := drawbridge_down
	if mode == "course":
		drawbridge_lift = 1.0
		drawbridge_down = false
		drawbridge_phase = "up"
	else:
		var before := _drawbridge_clock
		_drawbridge_clock += dt
		var o := cfg.drawbridge_open
		var m := cfg.drawbridge_move
		var cycle := o + m + cfg.drawbridge_closed + m
		var t := fmod(_drawbridge_clock, cycle)
		var tb := fmod(before, cycle)
		var warn_at := o - cfg.drawbridge_warn
		if t < o:
			drawbridge_lift = 1.0
			drawbridge_phase = "warn" if t >= warn_at else "up"
		elif t < o + m:
			drawbridge_lift = 1.0 - (t - o) / m
			drawbridge_phase = "lowering"
		elif t < o + m + cfg.drawbridge_closed:
			drawbridge_lift = 0.0
			drawbridge_phase = "down"
		else:
			drawbridge_lift = (t - o - m - cfg.drawbridge_closed) / m
			drawbridge_phase = "raising"
		if tb < warn_at and t >= warn_at:
			_emit("bridge_warn", {"author": -1, "target": -1, "pos": Vector2.ZERO})
		if tb < o + m + cfg.drawbridge_closed and t >= o + m + cfg.drawbridge_closed:
			_emit("bridge_up", {"author": -1, "target": -1, "pos": Vector2.ZERO})
		# Le canal est fermé dès que le tablier est à mi-course.
		drawbridge_down = drawbridge_lift < 0.5
	if drawbridge_down != was_down or solid_rects.size() < arena.islands.size():
		solid_rects = arena.islands.duplicate()
		if drawbridge_down:
			solid_rects.append_array(arena.drawbridge_rects)
			_emit("bridge_down", {"author": -1, "target": -1, "pos": Vector2.ZERO})


## Les rectangles des ponts-levis baissés (pour la navigation des bots).
func closed_drawbridges() -> Array[Rect2]:
	if drawbridge_down:
		return arena.drawbridge_rects
	return []


# --- Tirs en cloche : mortier, soufre, appât ---------------------------------

func _lob(s: ShipState, kind: String, from: Vector2, to: Vector2, land: float, flight: float) -> void:
	var sh := ShellState.new()
	sh.id = _new_id()
	sh.author = s.slot
	sh.kind = kind
	sh.origin = from
	sh.target = to.clamp(_bounds.position, _bounds.end)
	sh.land = land
	sh.flight = flight
	shells.append(sh)
	if kind == "mortier":
		s.vel -= (to - from).normalized() * cfg.cannon_recoil
	_emit("mortar" if kind == "mortier" else "lob", {"author": s.slot, "target": sh.id, "pos": sh.origin, "to": sh.target, "weapon": kind})


func _update_shells() -> void:
	var keep: Array[ShellState] = []
	for sh in shells:
		var before := sh.time
		sh.time += dt
		if sh.kind == "appat" and before < sh.land and sh.time >= sh.land:
			_emit("bait_land", {"author": sh.author, "target": sh.id, "pos": sh.target})
		if sh.time < sh.flight:
			keep.append(sh)
			continue
		match sh.kind:
			"mortier":
				_emit("mortar_blast", {"author": sh.author, "target": sh.id, "pos": sh.target})
				_blast(sh.author, sh.target, cfg.mortar_blast, cfg.mortar_damage, cfg.mine_knockback * 0.8, "mortier")
			"soufre":
				_zone("soufre", sh.author, sh.target, cfg.sulfur_radius, cfg.sulfur_cloud)
				_emit("sulfur", {"author": sh.author, "target": sh.id, "pos": sh.target})
			"appat":
				# Le tentacule frappe tout ce qui est là, son lanceur compris.
				_emit("kraken_strike", {"author": sh.author, "target": sh.id, "pos": sh.target})
				_blast(sh.author, sh.target, cfg.bait_radius, cfg.bait_damage, cfg.mine_knockback, "kraken")
	shells = keep


## Baie du Kraken : il frappe de lui-même, là où les navires sont le plus serrés.
## Bulles et cercle d'abord (kraken_warn secondes), puis le tentacule.
func _tick_kraken() -> void:
	if lure_rest.size() != arena.kraken_lures.size():
		lure_rest.resize(arena.kraken_lures.size())
		lure_rest.fill(0.0)
	for i in lure_rest.size():
		lure_rest[i] = maxf(0.0, lure_rest[i] - dt)
	if arena.name != "Baie du Kraken" or over or (mode == "course" and race_countdown > 0.0):
		return
	_kraken_clock += dt
	var first := _kraken_clock - cfg.kraken_first
	if not cfg.kraken_auto or first < 0.0 or fmod(first, cfg.kraken_period) >= dt:
		return
	var best: ShipState = null
	var best_n := -1.0
	for s in ships:
		if not s.alive or s.invuln > 0.0:
			continue
		var n := rng.randf() * 0.5
		for o in ships:
			if o != s and o.alive and o.pos.distance_to(s.pos) < 10.0:
				n += 1.0
		if n > best_n:
			best_n = n
			best = s
	if best == null:
		return
	var sh := ShellState.new()
	sh.id = _new_id()
	sh.author = -1
	sh.kind = "appat"
	sh.target = (best.pos + best.vel * 0.6).clamp(_bounds.position, _bounds.end)
	sh.origin = sh.target
	sh.land = 0.0
	sh.flight = cfg.kraken_warn
	shells.append(sh)
	_emit("kraken_warn", {"author": -1, "target": sh.id, "pos": sh.target})


## Un tir sur un point sensible : si un ennemi du tireur est près de ce bras, le
## kraken le frappe (alerte plus courte), et le naufrage compte pour le tireur.
func _poke_kraken(author: int, at: Vector2) -> void:
	for i in arena.kraken_lures.size():
		if arena.kraken_lures[i].distance_to(at) > 0.5 or i >= lure_rest.size() or lure_rest[i] > 0.0:
			continue
		var best: ShipState = null
		var best_d := cfg.kraken_lure_range
		for o in ships:
			if not o.alive or o.slot == author or same_team(o.slot, author) or o.invuln > 0.0:
				continue
			var d := o.pos.distance_to(at)
			if d < best_d:
				best_d = d
				best = o
		if best == null:
			_emit("kraken_lure_miss", {"author": author, "target": i, "pos": at})
			return
		lure_rest[i] = cfg.kraken_lure_rest
		var sh := ShellState.new()
		sh.id = _new_id()
		sh.author = author
		sh.kind = "appat"
		sh.target = (best.pos + best.vel * 0.5).clamp(_bounds.position, _bounds.end)
		sh.origin = sh.target
		sh.land = 0.0
		sh.flight = cfg.kraken_lure_warn
		shells.append(sh)
		_emit("kraken_lure", {"author": author, "target": i, "pos": at})
		_emit("kraken_warn", {"author": author, "target": sh.id, "pos": sh.target})
		return


# --- Courants, amarres, ports ------------------------------------------------

## Le courant au point p (vecteur vitesse), nul hors des courants.
## Plein au milieu de la veine, il faiblit vers les bords.
func current_at(p: Vector2) -> Vector2:
	for i in arena.currents.size():
		var pts := arena.currents[i]
		var half := arena.current_width[i] * 0.5
		var best := INF
		var dir := Vector2.ZERO
		for k in pts.size():
			var a := pts[k]
			var b := pts[(k + 1) % pts.size()]
			var d := Geom.closest_on_segment(p, a, b).distance_to(p)
			if d < best:
				best = d
				dir = (b - a).normalized()
		if best < half:
			return dir * arena.current_speed[i] * (1.0 - smoothstep(0.5, 1.0, best / half))
	return Vector2.ZERO


## Tout ce qui flotte dérive avec le courant.
## La marée : haute (avec une alerte à la fin), elle descend, reste basse, remonte.
func _tick_tide() -> void:
	if arena.shoals.is_empty():
		return
	var before_low := tide < 0.5
	var before_phase := tide_phase
	_tide_clock += dt
	var h := cfg.tide_high
	var m := cfg.tide_move
	var cycle := h + m + cfg.tide_low + m
	var t := fmod(_tide_clock, cycle)
	if t < h:
		tide = 1.0
		tide_phase = "alerte" if t >= h - cfg.tide_warn else "haute"
	elif t < h + m:
		tide = 1.0 - (t - h) / m
		tide_phase = "descend"
	elif t < h + m + cfg.tide_low:
		tide = 0.0
		tide_phase = "basse"
	else:
		tide = (t - h - m - cfg.tide_low) / m
		tide_phase = "monte"
	if tide_phase == "descend":
		_slide_off_shoals()
	if tide_phase != before_phase:
		_emit("tide", {"author": -1, "target": -1, "pos": Vector2.ZERO, "phase": tide_phase})
	var low := tide < 0.5
	if low != before_low:
		solid_rocks = arena.rocks.duplicate()
		if low:
			solid_rocks.append_array(arena.shoals)


## Pendant que la mer descend, ce qui flotte au-dessus d'un banc glisse vers l'eau
## profonde : on n'est pas éjecté d'un coup quand le sable sort.
func _slide_off_shoals() -> void:
	var push := cfg.tide_slide * dt
	for s in ships:
		if s.alive:
			s.vel += _off_shoal(s.pos, cfg.ship_radius) * push
	for f in floaters:
		if f.active:
			f.vel += _off_shoal(f.pos, cfg.target_radius) * push
	for m in mines:
		m.vel += _off_shoal(m.pos, 0.6) * push


func _off_shoal(p: Vector2, r: float) -> Vector2:
	var out := Vector2.ZERO
	for sh in arena.shoals:
		var c := Vector2(sh.x, sh.y)
		var d := p.distance_to(c)
		if d < sh.z + r:
			out += (p - c).normalized() * (1.0 - d / (sh.z + r) + 0.3) if d > 0.01 else Vector2.RIGHT
	return out.normalized() if out != Vector2.ZERO else out


## Les siphons sont ouverts quand la mer est basse.
func siphons_open() -> bool:
	return not arena.siphons.is_empty() and tide < 0.5


## Siphons ouverts : ils aspirent ce qui passe près d'eux ; qui atteint le cœur
## ressort par le siphon jumeau, avec son cap et sa vitesse.
func _siphons() -> void:
	if arena.siphons.is_empty():
		return
	for s in ships:
		s.siphon_cd = maxf(0.0, s.siphon_cd - dt)
	for f in floaters:
		f.siphon_cd = maxf(0.0, f.siphon_cd - dt)
	if not siphons_open():
		return
	for i in arena.siphons.size():
		var sp := arena.siphons[i]
		var c := Vector2(sp.x, sp.y)
		var twin := arena.siphons[i ^ 1]
		var out := Vector2(twin.x, twin.y)
		for s in ships:
			if not s.alive or s.siphon_cd > 0.0:
				continue
			var d := s.pos.distance_to(c)
			if d < sp.z * 0.55:
				var fwd := Vector2.RIGHT.rotated(s.heading)
				var from := s.pos
				s.pos = out + fwd * (sp.z * 0.8)
				s.prev_pos = s.pos
				s.siphon_cd = cfg.siphon_cooldown
				if s.hook_target >= 0 or s.hook_anchor_on or s.hook_floater >= 0:
					_break_hook(s)
				for o in ships:
					if o.hook_target == s.slot:
						_break_hook(o)
				_emit("siphon", {"author": s.slot, "target": i ^ 1, "pos": from, "to": s.pos})
			elif d < sp.z * 1.9:
				s.vel += (c - s.pos).normalized() * cfg.siphon_pull * (1.0 - d / (sp.z * 1.9)) * dt
		for f in floaters:
			if not f.active or f.siphon_cd > 0.0:
				continue
			var d := f.pos.distance_to(c)
			if d < sp.z * 0.55:
				var from := f.pos
				var dir := f.vel.normalized() if f.vel.length() > 0.1 else (out - c).normalized()
				f.pos = out + dir * (sp.z * 0.8)
				f.prev_pos = f.pos
				f.siphon_cd = cfg.siphon_cooldown
				for o in ships:
					if o.hook_floater == f.id:
						_break_hook(o)
				_emit("siphon", {"author": -1, "target": i ^ 1, "pos": from, "to": f.pos})
			elif d < sp.z * 1.9:
				f.vel += (c - f.pos).normalized() * cfg.siphon_pull * (1.0 - d / (sp.z * 1.9)) * dt


func _drift() -> void:
	if arena.currents.is_empty():
		return
	for s in ships:
		if s.alive:
			s.pos += current_at(s.pos) * dt
	for f in floaters:
		if f.active:
			f.pos += current_at(f.pos) * dt
	for m in mines:
		m.pos += current_at(m.pos) * dt


## Amarre sur une bitte : le navire pivote autour, comme au grappin, puis elle lâche.
## La bitte où s s'amarrerait en appuyant sur A maintenant (Vector2.INF si aucune).
## Sert aussi à la vue, pour signaler la bitte à portée.
func moor_target(s: ShipState) -> Vector2:
	if not s.alive or s.front != "" or s.rear != "" or s.hook_target >= 0 or s.hook_anchor_on or s.hook_floater >= 0:
		return Vector2.INF
	var bow := s.bow_point(cfg.ship_half_length)
	var best := cfg.moor_range
	var at := Vector2.INF
	for i in arena.rocks.size():
		if arena.rock_kinds[i] != "bitte":
			continue
		var c := Vector2(arena.rocks[i].x, arena.rocks[i].y)
		var d := c.distance_to(s.pos)
		if d < best and not _cable_blocked(bow, c - (c - bow).normalized() * 1.0, s):
			best = d
			at = c
	return at


func _moor(s: ShipState) -> void:
	var bow := s.bow_point(cfg.ship_half_length)
	var at := moor_target(s)
	if at == Vector2.INF:
		return
	s.hook_anchor = at
	s.hook_anchor_on = true
	s.moored = true
	s.hook_time = 0.0
	s.hook_len = maxf(bow.distance_to(at), 2.0)
	s.front_cd = 0.3
	_emit("moor", {"author": s.slot, "target": -1, "pos": at})


## Ports de réparation : presque immobile dedans, on reprend lentement de la coque.
## Un « repair » par point de coque regagné (toutes les quelques dixièmes), pour la vue.
func _tick_docks() -> void:
	for s in ships:
		if not s.alive:
			s.dock = -1
			continue
		var inside := -1
		for i in arena.docks.size():
			var d := arena.docks[i]
			if s.pos.distance_to(Vector2(d.x, d.y)) < d.z:
				inside = i
				break
		if inside != s.dock:
			s.dock = inside
			s.repair_clock = -1.0
		if inside < 0 or s.vel.length() > cfg.dock_max_speed or s.hull >= cfg.ship_hull:
			continue
		if s.repair_clock < 0.0:
			# Annoncé une fois, quand la réparation commence vraiment (pas en passant).
			s.repair_clock = 0.0
			_emit("dock_enter", {"author": s.slot, "target": s.slot, "pos": s.pos})
		s.hull = minf(cfg.ship_hull, s.hull + cfg.dock_repair * dt)
		s.repair_clock += dt
		if s.repair_clock >= 1.0:
			s.repair_clock -= 1.0
			_emit("repair", {"author": s.slot, "target": s.slot, "pos": s.pos})


## Explosion en zone : dégâts plus forts au centre, recul, mines et huile touchées.
func _blast(author: int, at: Vector2, radius: float, damage: float, knock: float, cause: String) -> void:
	for s in ships:
		if not s.alive:
			continue
		var d := s.pos.distance_to(at)
		if d <= radius:
			var k := 1.0 - 0.5 * clampf(d / radius, 0.0, 1.0)
			_pending_damage.append({"ship": s, "amount": damage * k, "author": author, "cause": cause})
			var away := (s.pos - at).normalized() if d > 0.01 else Vector2.RIGHT
			s.vel += away * knock * k
	for f in floaters:
		var df := f.pos.distance_to(at)
		if f.active and df <= radius:
			if cause == "baril":
				# Réaction en chaîne : mèche courte, même si le baril brûlait déjà.
				if f.fuse < 0.0 or f.fuse > cfg.barrel_chain_fuse:
					if f.fuse < 0.0:
						f.last_author = author
					f.fuse = -1.0
					_light_barrel(f, -1, cfg.barrel_chain_fuse)
			else:
				_pending_damage.append({"floater": f, "amount": damage, "author": author, "cause": cause})
			var away_f := (f.pos - at).normalized() if df > 0.01 else Vector2.RIGHT
			f.vel += away_f * knock * 1.4
	for m in mines:
		if m.pos.distance_to(at) <= radius:
			m.arm = -1.0
	for z in zones:
		if z.kind == "huile" and z.burning <= 0.0 and z.pos.distance_to(at) <= radius + z.radius * 0.5:
			_ignite(z, author)


# --- Manche ------------------------------------------------------------------

func set_mode(m: String) -> void:
	mode = m
	hill_index = 0
	hill_timer = cfg.hill_move
	time_left = cfg.match_time
	if mode == "drapeau":
		time_left = cfg.flag_time
		for t in 2:
			_flag_home(t)
	if mode == "course":
		time_left = cfg.race_time
		race_countdown = cfg.race_countdown
		for s in ships:
			_race_start(s)
			_respawn(s)


# --- Capture du drapeau ------------------------------------------------------

func carries_flag(slot: int) -> bool:
	return mode == "drapeau" and (flag_carrier[0] == slot or flag_carrier[1] == slot)


func flag_at_home(t: int) -> bool:
	return flag_carrier[t] < 0 and flag_pos[t] == flag_home(t)


func flag_home(t: int) -> Vector2:
	if arena.flag_homes.size() > t:
		return arena.flag_homes[t]
	return Vector2.ZERO


func _flag_home(t: int) -> void:
	flag_pos[t] = flag_home(t)
	flag_carrier[t] = -1
	flag_timer[t] = 0.0


## Coffres : on vole celui de l'adversaire, on le rapporte au sien ; couler le porteur
## fait tomber le coffre à l'eau ; un équipier qui le touche le renvoie chez lui.
func _tick_flags() -> void:
	for t in 2:
		var c := flag_carrier[t]
		if c >= 0:
			var s := get_ship(c)
			if s == null or not s.alive:
				var at: Vector2 = s.pos if s != null else flag_pos[t]
				flag_carrier[t] = -1
				flag_pos[t] = at
				flag_timer[t] = cfg.flag_return
				_emit("flag_drop", {"author": c, "target": t, "pos": at})
				continue
			flag_pos[t] = s.pos
			# Rapporté à son propre coffre : un point pour l'équipe.
			if s.pos.distance_to(flag_home(teams[c])) <= cfg.flag_touch + 0.6:
				team_scores[teams[c]] += 1
				scores[c] += 1
				_flag_home(t)
				_emit("capture", {"author": c, "target": t, "pos": s.pos})
			continue
		if not flag_at_home(t):
			flag_timer[t] -= dt
			if flag_timer[t] <= 0.0:
				_flag_home(t)
				_emit("flag_return", {"author": -1, "target": t, "pos": flag_pos[t]})
				continue
		for s in ships:
			if not s.alive or s.pos.distance_to(flag_pos[t]) > cfg.flag_touch:
				continue
			if teams[s.slot] == t:
				if not flag_at_home(t):
					_flag_home(t)
					_emit("flag_return", {"author": s.slot, "target": t, "pos": flag_pos[t]})
					break
			elif not carries_flag(s.slot):
				flag_carrier[t] = s.slot
				_emit("flag_take", {"author": s.slot, "target": t, "pos": flag_pos[t]})
				break


# --- Course ------------------------------------------------------------------

## Place sur la grille de départ.
func _race_start(s: ShipState) -> void:
	race_passed[s.slot] = 0
	if arena.race_grid.size() > s.slot:
		s.spawn_pos = arena.race_grid[s.slot]
		s.spawn_heading = arena.race_heading


func gate_center(i: int) -> Vector2:
	var g := arena.race_gates[posmod(i, arena.race_gates.size())]
	return (g[0] + g[1]) * 0.5


## La prochaine porte à passer pour cette place.
func next_gate(slot: int) -> int:
	return (race_passed[slot] + 1) % arena.race_gates.size()


func race_lap(slot: int) -> int:
	return race_passed[slot] / maxi(arena.race_gates.size(), 1)


## Avancement dans la course : portes passées, puis proximité de la porte suivante.
func race_progress(slot: int) -> float:
	var s := get_ship(slot)
	var d := 0.0
	if s != null:
		d = s.pos.distance_to(gate_center(next_gate(slot)))
	return race_passed[slot] * 1000.0 - d


## Rang de chaque place dans la course (1 = en tête).
func race_rank(slot: int) -> int:
	var r := 1
	for o in ships:
		if o.slot != slot and race_progress(o.slot) > race_progress(slot):
			r += 1
	return r


func _tick_race() -> void:
	var n := arena.race_gates.size()
	if n == 0:
		return
	for s in ships:
		if not s.alive or s.pos == s.prev_pos:
			continue
		var gi := next_gate(s.slot)
		var g := arena.race_gates[gi]
		var hit = Geometry2D.segment_intersects_segment(s.prev_pos, s.pos, g[0], g[1])
		if hit == null:
			continue
		# Seulement dans le sens de la course : vers la porte d'après.
		var normal := (g[1] - g[0]).orthogonal()
		if normal.dot(gate_center(gi + 1) - gate_center(gi)) < 0.0:
			normal = -normal
		if (s.pos - s.prev_pos).dot(normal) <= 0.0:
			continue
		race_passed[s.slot] += 1
		# Un navire coulé repart de la dernière porte passée, tourné vers la suivante.
		s.spawn_pos = gate_center(gi)
		s.spawn_heading = (gate_center(gi + 1) - gate_center(gi)).angle()
		var lap := gi == 0
		scores[s.slot] = race_lap(s.slot)
		_emit("lap" if lap else "gate", {"author": s.slot, "target": gi, "pos": gate_center(gi)})


func hill_center() -> Vector2:
	if arena.hill_spots.is_empty():
		return Vector2.ZERO
	return arena.hill_spots[hill_index % arena.hill_spots.size()]


func next_hill_center() -> Vector2:
	if arena.hill_spots.is_empty():
		return Vector2.ZERO
	return arena.hill_spots[(hill_index + 1) % arena.hill_spots.size()]


func _tick_hill() -> void:
	hill_timer -= dt
	if hill_timer <= 0.0:
		hill_index += 1
		hill_timer = cfg.hill_move
		_emit("hill_move", {"author": -1, "target": hill_index, "pos": hill_center()})
	var inside: Array[int] = []
	for s in ships:
		if s.alive and s.pos.distance_to(hill_center()) <= cfg.hill_radius:
			inside.append(s.slot)
	var holder := -1
	if inside.size() == 1:
		holder = inside[0]
	elif inside.size() > 1:
		holder = -2
	if holder != hill_holder:
		hill_holder = holder
		_emit("hill_holder", {"author": holder, "target": -1, "pos": hill_center()})
	if holder >= 0:
		hill_points[holder] += dt
		scores[holder] = floori(hill_points[holder] + 0.0001)


## Modes joués à deux contre deux.
func team_mode() -> bool:
	return mode == "equipes" or mode == "drapeau"


func same_team(a: int, b: int) -> bool:
	return team_mode() and a >= 0 and b >= 0 and teams[a] == teams[b]


func is_enemy(a: int, b: int) -> bool:
	return a != b and not same_team(a, b)


## Qui a coulé s : l'auteur du coup fatal s'il est un adversaire. Sinon (kraken automatique,
## son propre baril, un équipier), le dernier adversaire qui l'a touché dans les
## kill_credit_window secondes. Sinon personne.
func _killer_of(s: ShipState) -> int:
	var a := s.last_damage_author
	if a >= 0 and is_enemy(a, s.slot):
		return a
	if s.last_enemy_author >= 0 and tick * dt - s.last_enemy_time <= cfg.kill_credit_window:
		return s.last_enemy_author
	return a


func _tick_match() -> void:
	if over:
		return
	var changed := false
	if mode == "course":
		if race_countdown > 0.0:
			return
		_tick_race()
		for s in ships:
			if race_lap(s.slot) >= cfg.race_laps:
				_finish(s.slot)
				return
		time_left = maxf(0.0, time_left - dt)
		if time_left <= 0.0 and not ships.is_empty():
			# Temps écoulé : le plus avancé gagne.
			var lead := ships[0].slot
			for s in ships:
				if race_progress(s.slot) > race_progress(lead):
					lead = s.slot
			_finish(lead)
		return
	if mode == "colline":
		var before := scores.duplicate()
		_tick_hill()
		changed = before != scores
	if mode == "drapeau":
		var before_t := team_scores.duplicate()
		_tick_flags()
		changed = before_t != team_scores
	for e in events:
		if e["type"] != "sunk":
			continue
		var a: int = e["author"]
		var t: int = e["target"]
		# Seul compte un naufrage infligé à un adversaire (pas à soi, pas à un équipier).
		if a < 0 or not is_enemy(a, t) or mode == "colline" or mode == "drapeau":
			continue
		scores[a] += 1
		team_scores[teams[a]] += 1
		changed = true
		_emit("score", {"author": a, "target": t, "pos": e["pos"]})
	var target := cfg.team_target if mode == "equipes" else cfg.ffa_target
	if mode == "colline":
		target = cfg.hill_target
	elif mode == "drapeau":
		target = cfg.flag_target
	var best := _leaders()
	if best.size() == 1 and _score_of(best[0]) >= target:
		_finish(best[0])
		return
	if not overtime:
		time_left = maxf(0.0, time_left - dt)
		if time_left <= 0.0:
			if best.size() == 1:
				_finish(best[0])
			else:
				# Égalité : le prochain naufrage départage, 30 s au plus.
				overtime = true
				overtime_left = cfg.overtime_max
				_emit("overtime", {"author": -1, "target": -1, "pos": Vector2.ZERO})
	elif changed and best.size() == 1:
		_finish(best[0])
	else:
		overtime_left -= dt
		if overtime_left <= 0.0:
			# Toujours à égalité : la manche s'arrête là, sans vainqueur.
			_finish(best[0] if best.size() == 1 else -1)


## Les meilleurs (places ou équipes) à égalité.
func _leaders() -> Array[int]:
	var ids: Array[int] = []
	if team_mode():
		ids = [0, 1]
	else:
		for s in ships:
			ids.append(s.slot)
	var best: Array[int] = []
	var top := -1
	for i in ids:
		var v := _score_of(i)
		if v > top:
			top = v
			best = [i]
		elif v == top:
			best.append(i)
	return best


func _score_of(i: int) -> int:
	return team_scores[i] if team_mode() else scores[i]


func _finish(w: int) -> void:
	over = true
	winner = w
	_emit("match_over", {"author": w, "target": -1, "pos": Vector2.ZERO})
