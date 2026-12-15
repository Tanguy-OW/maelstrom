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
## Événements produits pendant le dernier tick.
var events: Array[Dictionary] = []

var _next_id: int = 1
var _next_event_id: int = 1
var _contact_cooldowns: Dictionary = {}
var _pending_damage: Array[Dictionary] = []
var _bounds: Rect2


func _init(config: GameConfig, arena_def: ArenaDef, seed_value: int = 1) -> void:
	cfg = config
	arena = arena_def
	dt = 1.0 / float(cfg.tick_rate)
	rng.seed = seed_value
	_bounds = Rect2(-arena.size * 0.5, arena.size)
	for spot in arena.target_spots:
		var f := FloaterState.new()
		f.id = _new_id()
		f.home = spot
		f.pos = spot
		f.prev_pos = spot
		f.hp = cfg.target_hp
		floaters.append(f)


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
		s.invuln = maxf(0.0, s.invuln - dt)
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
				_emit("target_back", {"author": -1, "target": f.id, "pos": f.pos})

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
		if cmd.fire_left and s.cd_left <= 0.0:
			_fire(s, -1)
		if cmd.fire_right and s.cd_right <= 0.0:
			_fire(s, 1)
	_move_balls()
	_apply_damage()

	# 4) Naufrages et cibles détruites.
	for s in ships:
		if s.alive and s.hull <= 0.0:
			s.hull = 0.0
			s.alive = false
			s.respawn_timer = cfg.ship_respawn_delay
			_emit("sunk", {"author": s.last_damage_author, "target": s.slot, "pos": s.pos})
	for f in floaters:
		if f.active and f.hp <= 0.0:
			f.active = false
			f.respawn_timer = cfg.target_respawn
			_emit("target_destroyed", {"author": -1, "target": f.id, "pos": f.pos})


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
	var mag := minf(m.length(), 1.0)
	var fwd := s.forward()
	var v_fwd := s.vel.dot(fwd)
	if mag > cfg.input_deadzone:
		var diff := wrapf(m.angle() - s.heading, -PI, PI)
		var speed_factor := clampf(absf(v_fwd) / cfg.ship_max_speed, 0.0, 1.0)
		var turn_rate := deg_to_rad(cfg.ship_turn_rate_deg) * lerpf(cfg.ship_turn_at_rest, 1.0, speed_factor)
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
		var target_speed := cfg.ship_max_speed * mag * (0.3 + 0.7 * align)
		if v_fwd < target_speed:
			v_fwd = minf(v_fwd + cfg.ship_accel * mag * dt, target_speed)
		else:
			v_fwd = maxf(v_fwd - cfg.ship_decel * dt, target_speed)
	else:
		v_fwd = move_toward(v_fwd, 0.0, cfg.ship_decel * dt)
	v_lat *= exp(-cfg.ship_lateral_grip * dt)
	s.vel = fwd * v_fwd + lft * v_lat


# --- Tirs --------------------------------------------------------------------

## side = -1 pour bâbord (gauche), 1 pour tribord (droite).
func _fire(s: ShipState, side: int) -> void:
	var dir := s.left() if side < 0 else -s.left()
	var n := maxi(1, cfg.cannon_balls)
	var life := cfg.cannon_range / cfg.cannon_ball_speed
	for i in n:
		var offset := 0.0
		if n > 1:
			offset = lerpf(-cfg.ship_half_length * 0.8, cfg.ship_half_length * 0.8, float(i) / float(n - 1))
		var origin := s.pos + s.forward() * offset + dir * (cfg.ship_radius + 0.15)
		var spread := deg_to_rad(rng.randf_range(-cfg.cannon_spread_deg, cfg.cannon_spread_deg))
		var b := ProjectileState.new()
		b.id = _new_id()
		b.author = s.slot
		b.pos = origin
		b.prev_pos = origin
		b.vel = dir.rotated(spread) * cfg.cannon_ball_speed + s.vel * cfg.cannon_inherit_velocity
		b.life = life
		b.max_life = life
		balls.append(b)
	s.vel -= dir * cfg.cannon_recoil
	if side < 0:
		s.cd_left = cfg.cannon_cooldown
	else:
		s.cd_right = cfg.cannon_cooldown
	_emit("fire", {"author": s.slot, "target": -1, "pos": s.pos, "side": side, "dir": dir})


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
		for rect in arena.islands:
			var t3 := Geom.segment_rect_t(a, e, rect.grow(cfg.ball_radius))
			if t3 >= 0.0 and t3 < best_t:
				best_t = t3
				hit_kind = "rock"
		for rock in arena.rocks:
			var t4 := Geom.segment_circle_t(a, e, Vector2(rock.x, rock.y), rock.z + cfg.ball_radius)
			if t4 >= 0.0 and t4 < best_t:
				best_t = t4
				hit_kind = "rock"
		if best_t <= 1.0:
			var p := a.lerp(e, best_t)
			match hit_kind:
				"ship":
					_pending_damage.append({"ship": hit_ship, "amount": cfg.cannon_ball_damage, "author": b.author, "cause": "ball"})
					hit_ship.vel += b.vel.normalized() * cfg.ball_knockback
					_emit("hit", {"author": b.author, "target": hit_ship.slot, "pos": p})
				"floater":
					_pending_damage.append({"floater": hit_floater, "amount": cfg.cannon_ball_damage, "author": b.author, "cause": "ball"})
					hit_floater.vel += b.vel.normalized() * cfg.ball_knockback * 4.0
					_emit("hit_target", {"author": b.author, "target": hit_floater.id, "pos": p})
				"rock":
					_emit("impact", {"author": b.author, "target": -1, "pos": p})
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
			s.hull = maxf(0.0, s.hull - amount)
			s.last_damage_author = d["author"]
			_emit("damage", {"author": d["author"], "target": s.slot, "pos": s.pos, "amount": amount, "cause": d["cause"]})
		elif d.has("floater"):
			var f: FloaterState = d["floater"]
			if f.active:
				f.hp = maxf(0.0, f.hp - amount)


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
			if impact > cfg.ram_damage_threshold:
				var dmg := minf(cfg.ram_damage_max, (impact - cfg.ram_damage_threshold) * cfg.ram_damage_per_speed)
				_pending_damage.append({"ship": a, "amount": dmg, "author": b.slot, "cause": "ram"})
				_pending_damage.append({"ship": b, "amount": dmg, "author": a.slot, "cause": "ram"})
				_contact_cooldowns[key] = cfg.ram_immunity
				_emit("ram", {"author": a.slot, "target": b.slot, "pos": contact, "impact": impact, "amount": dmg})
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
		for rect in arena.islands:
			push += Geom.circle_out_of_rect(q + push, cfg.ship_radius, rect)
		total += push
	for rock in arena.rocks:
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
	for rect in arena.islands:
		push += Geom.circle_out_of_rect(f.pos + push, cfg.target_radius, rect)
	for rock in arena.rocks:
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
	return c if c != null else PlayerCommand.new()


func _new_id() -> int:
	_next_id += 1
	return _next_id - 1


func _emit(type: String, data: Dictionary) -> void:
	data["type"] = type
	data["tick"] = tick
	data["id"] = _next_event_id
	_next_event_id += 1
	events.append(data)
