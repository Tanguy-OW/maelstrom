extends SceneTree
## Tests automatiques de la simulation, sans affichage.
## Lancement : Godot --headless --path . -s res://tests/run_tests.gd

var _failures: int = 0
var _passed: int = 0
var cfg: GameConfig


func _init() -> void:
	cfg = load("res://resources/game_config.tres") as GameConfig
	_test_arena_layout()
	_test_speed_is_bounded()
	_test_cannon_cooldown()
	_test_hull_never_negative_and_single_sink()
	_test_fuzz_stays_in_arena()
	_test_determinism()
	_test_island_blocks_balls()
	_test_rams_do_not_stick()
	_test_wall_escape()
	_test_ram_damage_threshold_and_immunity()
	_test_targets_respawn()
	_test_barrels()
	_test_kraken_strikes()
	_test_kraken_lures()
	_test_tide()
	_test_sea()
	_test_match_rules()
	_test_hill()
	_test_race()
	_test_flags()
	_test_drawbridge()
	_test_weapons()
	_test_culverin()
	print("")
	print("RÉSULTAT : %d réussis, %d échoués" % [_passed, _failures])
	quit(1 if _failures > 0 else 0)


## Contrôle silencieux dans une boucle : ne compte qu'un échec.
func _check_quiet(cond: bool) -> void:
	if not cond:
		_failures += 1
		print("  ÉCHEC contrôle en boucle")


func _check(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
		print("  ok    ", label)
	else:
		_failures += 1
		print("  ÉCHEC ", label)


func _new_sim(seed_value: int = 1) -> Simulation:
	return Simulation.new(cfg, ArenaDef.bassin_essai(cfg), seed_value)


func _cmd(move: Vector2, left := false, right := false) -> PlayerCommand:
	var c := PlayerCommand.new()
	c.move = move
	c.fire_left = left
	c.fire_right = right
	return c


func _place(s: ShipState, p: Vector2, heading: float) -> void:
	s.pos = p
	s.prev_pos = p
	s.heading = heading
	s.vel = Vector2.ZERO
	s.invuln = 0.0


func _events(sim: Simulation, type: String) -> int:
	var n := 0
	for e in sim.events:
		if e["type"] == type:
			n += 1
	return n


func _test_speed_is_bounded() -> void:
	print("Vitesse")
	var sim := _new_sim()
	var s := sim.add_ship(0)
	# Couloir dégagé (aucune cible, aucun îlot) pour mesurer la propulsion seule.
	_place(s, Vector2(-28, -15), 0.0)
	var max_speed := 0.0
	var reached := -1
	for i in 90:
		sim.step({0: _cmd(Vector2.RIGHT)})
		max_speed = maxf(max_speed, s.vel.length())
		if reached < 0 and s.vel.length() >= cfg.ship_max_speed * 0.95:
			reached = i
	_check(max_speed <= cfg.ship_max_speed * 1.001, "vitesse jamais au-dessus du maximum (%.2f)" % max_speed)
	_check(reached > 0 and reached < 60, "vitesse de pointe atteinte en moins d'une seconde (%d ticks)" % reached)
	for i in 120:
		sim.step({})
	_check(s.vel.length() < 0.05, "le navire s'arrête seul sans commande")


func _test_cannon_cooldown() -> void:
	print("Recharge de la bordée de base (sans arme de flanc)")
	var sim := _new_sim()
	var s := sim.add_ship(0)
	_place(s, Vector2(0, -12), 0.0)
	var shots := 0
	var last_tick := -1000
	var min_gap := 100000
	for i in 600:
		sim.step({0: _cmd(Vector2.ZERO, true, false)})
		for e in sim.events:
			if e["type"] == "fire":
				shots += 1
				if last_tick > -1000:
					min_gap = mini(min_gap, int(e["tick"]) - last_tick)
				last_tick = int(e["tick"])
	var expected := int(ceil(600.0 / (cfg.base_cooldown * 60.0)))
	_check(shots == expected or shots == expected + 1, "nombre de tirs en 10 s cohérent avec la recharge (%d)" % shots)
	_check(min_gap >= int(cfg.base_cooldown * 60.0) - 1, "jamais deux tirs plus rapprochés que la recharge (%d ticks)" % min_gap)
	_check(s.main == "", "la bordée de base ne s'épuise jamais")


func _test_hull_never_negative_and_single_sink() -> void:
	print("Coque et naufrage")
	var sim := _new_sim()
	var shooter := sim.add_ship(0)
	var target := sim.add_ship(1)
	# Le tireur regarde vers l'est : son flanc bâbord vise le nord, où attend la cible.
	_place(shooter, Vector2(0, 2), 0.0)
	_place(target, Vector2(0, -4), 0.0)
	var negative := false
	var sinks := 0
	var damage_after_sink := false
	for i in 900:
		_place(shooter, Vector2(0, 2), 0.0)
		_equip(sim, shooter, "flancs", "bordees")
		if target.alive:
			_place(target, Vector2(0, -4), 0.0)
		sim.step({0: _cmd(Vector2.ZERO, true, false)})
		if target.hull < 0.0:
			negative = true
		var sunk_now := _events(sim, "sunk")
		sinks += sunk_now
		if sinks > 0 and sunk_now == 0 and not target.alive:
			for e in sim.events:
				if e["type"] == "damage" and e["target"] == 1:
					damage_after_sink = true
		if sinks > 0 and target.alive:
			break
	_check(not negative, "la coque n'est jamais négative")
	_check(sinks == 1, "un seul naufrage par vie (%d)" % sinks)
	_check(not damage_after_sink, "aucun dégât sur un navire déjà coulé")
	_check(target.alive and target.hull == cfg.ship_hull, "retour au départ avec la coque pleine")


func _fuzz_commands(rng: RandomNumberGenerator, slots: int) -> Dictionary:
	var out := {}
	for slot in slots:
		var c := PlayerCommand.new()
		c.move = Vector2(rng.randf_range(-1, 1), rng.randf_range(-1, 1))
		c.fire_left = rng.randf() < 0.3
		c.fire_right = rng.randf() < 0.3
		out[slot] = c
	return out


func _test_fuzz_stays_in_arena() -> void:
	print("Quatre navires au hasard pendant 5 minutes")
	var sim := _new_sim(7)
	for slot in 4:
		sim.add_ship(slot)
	var rng := RandomNumberGenerator.new()
	rng.seed = 99
	var held := {}
	var outside := 0
	var inside_rock := 0
	var b := sim.bounds()
	for i in 18000:
		if i % 30 == 0:
			held = _fuzz_commands(rng, 4)
		sim.step(held)
		for s in sim.ships:
			if not s.alive:
				continue
			for p in [s.stern_point(cfg.ship_half_length), s.pos, s.bow_point(cfg.ship_half_length)]:
				if not b.grow(0.05).has_point(p):
					outside += 1
				for rect in sim.arena.islands:
					if rect.grow(-0.3).has_point(p):
						inside_rock += 1
				for rock in sim.arena.rocks:
					if p.distance_to(Vector2(rock.x, rock.y)) < rock.z - 0.3:
						inside_rock += 1
	_check(outside == 0, "aucun navire hors de l'arène (%d)" % outside)
	_check(inside_rock == 0, "aucun navire enfoncé dans un îlot (%d)" % inside_rock)
	_check(sim.balls.size() < 60, "nombre de boulets borné (%d)" % sim.balls.size())


func _run_fuzz(seed_value: int, ticks: int) -> int:
	var sim := _new_sim(seed_value)
	for slot in 4:
		sim.add_ship(slot)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1234
	var held := {}
	for i in ticks:
		if i % 20 == 0:
			held = _fuzz_commands(rng, 4)
		sim.step(held)
	return sim.state_hash()


func _test_determinism() -> void:
	print("Reproductibilité")
	var h1 := _run_fuzz(42, 3600)
	var h2 := _run_fuzz(42, 3600)
	var h3 := _run_fuzz(43, 3600)
	_check(h1 == h2, "même graine et mêmes commandes : même partie")
	_check(h1 != h3, "autre graine : dispersion des tirs différente")


func _test_island_blocks_balls() -> void:
	print("Les îlots arrêtent les boulets")
	var sim := _new_sim()
	var shooter := sim.add_ship(0)
	var target := sim.add_ship(1)
	# L'îlot de l'ouest est entre le tireur (au sud) et la cible (au nord), à portée.
	for i in 300:
		_place(shooter, Vector2(-11, 0.5), 0.0)
		_place(target, Vector2(-11, -11.2), 0.0)
		sim.step({0: _cmd(Vector2.ZERO, true, false)})
	_check(target.hull == cfg.ship_hull, "aucun dégât à travers l'îlot (coque %.0f)" % target.hull)
	# Contrôle : même distance, sans obstacle, la cible est touchée.
	sim = _new_sim()
	shooter = sim.add_ship(0)
	target = sim.add_ship(1)
	for i in 300:
		_place(shooter, Vector2(-22, 10.0), 0.0)
		_place(target, Vector2(-22, -1.7), 0.0)
		sim.step({0: _cmd(Vector2.ZERO, true, false)})
	_check(target.hull < cfg.ship_hull, "à la même distance sans obstacle, la cible est touchée (coque %.0f)" % target.hull)


func _test_rams_do_not_stick() -> void:
	print("Collisions sans blocage")
	var sim := _new_sim()
	var a := sim.add_ship(0)
	var b := sim.add_ship(1)
	_place(a, Vector2(-8, 0), 0.0)
	_place(b, Vector2(8, 0), PI)
	for i in 180:
		sim.step({0: _cmd(Vector2.RIGHT), 1: _cmd(Vector2.LEFT)})
	var stuck_dist := a.pos.distance_to(b.pos)
	_check(stuck_dist >= cfg.ship_radius * 2.0 - 0.05, "les coques ne se traversent pas (%.2f)" % stuck_dist)
	for i in 120:
		sim.step({0: _cmd(Vector2.UP), 1: _cmd(Vector2.DOWN)})
	_check(a.pos.distance_to(b.pos) > 8.0, "ils se séparent dès qu'ils changent de cap (%.1f)" % a.pos.distance_to(b.pos))


func _test_wall_escape() -> void:
	print("Sortir d'un coin")
	var sim := _new_sim()
	var s := sim.add_ship(0)
	_place(s, Vector2(-29, -15), PI * 1.25)
	for i in 120:
		sim.step({0: _cmd(Vector2(-1, -1).normalized())})
	var corner := s.pos
	for i in 180:
		sim.step({0: _cmd(Vector2(1, 1).normalized())})
	_check(s.pos.distance_to(corner) > 10.0, "on quitte un coin en moins de 3 s (%.1f)" % s.pos.distance_to(corner))


func _test_ram_damage_threshold_and_immunity() -> void:
	print("Éperonnage")
	var sim := _new_sim()
	var a := sim.add_ship(0)
	var b := sim.add_ship(1)
	# Contact lent : aucun dégât.
	_place(a, Vector2(-3, 0), 0.0)
	_place(b, Vector2(3, 0), PI)
	a.vel = Vector2(1.5, 0)
	b.vel = Vector2(-1.5, 0)
	for i in 90:
		sim.step({})
	_check(a.hull == cfg.ship_hull and b.hull == cfg.ship_hull, "un contact lent ne fait aucun dégât")
	# Choc frontal à pleine vitesse : dégâts plafonnés, une seule fois.
	sim = _new_sim()
	a = sim.add_ship(0)
	b = sim.add_ship(1)
	_place(a, Vector2(-3, 0), 0.0)
	_place(b, Vector2(3, 0), PI)
	a.vel = Vector2(10, 0)
	b.vel = Vector2(-10, 0)
	var rams := 0
	for i in 30:
		sim.step({0: _cmd(Vector2.RIGHT), 1: _cmd(Vector2.LEFT)})
		rams += _events(sim, "ram")
	var lost := cfg.ship_hull - a.hull
	_check(lost > 0.0 and lost <= cfg.ram_damage_max * 1.001, "choc violent : dégâts entre 0 et %d (%.1f)" % [int(cfg.ram_damage_max), lost])
	_check(rams == 1, "un seul éperonnage compté pendant la protection (%d)" % rams)


func _test_barrels() -> void:
	print("Barils de poudre")
	var sim := _open_sim()
	var a := sim.add_ship(0)
	var b := sim.add_ship(1)
	_place(a, Vector2(-14, 0), 0.0)
	var k1 := _keg(sim, Vector2(0, 0))
	var k2 := _keg(sim, Vector2(2.6, 0))
	_place(b, Vector2(1.3, 2.6), 0.0)
	# Un baril touché par un tir de a.
	sim._pending_damage.append({"floater": k1, "amount": 99.0, "author": 0, "cause": "boulet"})
	sim._apply_damage()
	var blasts := 0
	var sunk_by := -2
	_check(k1.fuse < 0.0, "touché, le baril ne saute pas tout de suite")
	sim.step({})
	_check(absf(k1.fuse - cfg.barrel_fuse) < 0.05, "sa mèche brûle %.0f s" % cfg.barrel_fuse)
	for i in int((cfg.barrel_fuse + cfg.barrel_chain_fuse + 0.4) * cfg.tick_rate):
		sim.step({})
		blasts += _events(sim, "barrel_blast")
		for e in sim.events:
			if e["type"] == "damage" and e["target"] == 1 and sunk_by == -2:
				sunk_by = e["author"]
	_check(blasts == 2, "un baril touché saute, et fait sauter son voisin (%d explosions)" % blasts)
	_check(b.hull < cfg.ship_hull - cfg.barrel_damage * 0.5, "le navire à côté est durement touché (coque %.0f)" % b.hull)
	_check(sunk_by == 0, "les dégâts sont comptés au tireur du premier baril")
	_check(not k1.active and not k2.active, "les barils ont disparu")
	_run(sim, cfg.target_respawn + 0.5)
	_check(k1.active and k1.pos == k1.home, "puis un baril neuf revient à sa place")
	# Dans le feu, la mèche est longue.
	sim = _open_sim()
	var k := _keg(sim, Vector2(0, 0))
	var z := ZoneState.new()
	z.kind = "feu"
	z.pos = k.pos
	z.radius = 2.0
	z.life = 5.0
	z.author = 2
	sim.zones.append(z)
	sim.step({})
	_check(k.fuse >= 1.5 and k.last_author == 2, "dans le feu, la mèche s'allume et laisse le temps de fuir")
	# Une mèche allumée garde son auteur, même si un autre pousse le baril.
	sim = _open_sim()
	var b2 := sim.add_ship(1)
	var k3 := _keg(sim, Vector2(0, 0))
	sim._pending_damage.append({"floater": k3, "amount": 99.0, "author": 0, "cause": "boulet"})
	sim._apply_damage()
	sim.step({})
	_place(b2, Vector2(-1.6, 0), 0.0)
	b2.vel = Vector2(3, 0)
	_run(sim, 0.3, {1: _cmd(Vector2.RIGHT)})
	_check(k3.last_author == 0, "pousser un baril allumé ne change pas qui l'a allumé")


func _test_kraken_lures() -> void:
	print("— Points sensibles du kraken")
	var sim := Simulation.new(cfg, ArenaDef.by_name("kraken", cfg), 4)
	var a := sim.add_ship(0)
	var b := sim.add_ship(1)
	var lp: Vector2 = sim.arena.kraken_lures[0]
	_place(b, lp + Vector2(0, 6), 0.0)
	b.invuln = 0.0
	_place(a, Vector2(-40, 0), 0.0)
	sim.step({})
	sim._poke_kraken(0, lp)
	var sh: ShellState = null
	for x in sim.shells:
		if x.kind == "appat" and x.author == 0:
			sh = x
	_check(sh != null and sh.target.distance_to(b.pos) < 3.0, "un tir sur un point sensible : le kraken vise l'ennemi le plus proche du bras")
	_check(sim.lure_rest[0] > 19.0, "puis ce bras se rendort 20 s")
	var n := sim.shells.size()
	sim._poke_kraken(0, lp)
	_check(sim.shells.size() == n, "endormi, il ne répond plus")
	var hull := b.hull
	_run(sim, cfg.kraken_lure_warn + 0.1, {})
	_check(b.hull < hull or not b.alive, "la frappe touche la proie (%.0f → %.0f)" % [hull, b.hull])


func _test_tide() -> void:
	print("— Lagon des Marées : marée, bancs de sable, siphons")
	var sim := Simulation.new(cfg, ArenaDef.by_name("maree", cfg), 5)
	var a := sim.add_ship(0)
	var sh: Vector3 = sim.arena.shoals[3]
	var on_shoal := Vector2(sh.x, sh.y)
	_place(a, on_shoal, 0.0)
	_run(sim, 1.0, {})
	_check(a.pos.distance_to(on_shoal) < 1.0, "mer haute : on passe sur le banc de sable")
	_check(not sim.siphons_open(), "mer haute : les siphons sont fermés")
	_run(sim, cfg.tide_high + cfg.tide_move + 1.0, {})
	_check(sim.tide_phase == "basse", "puis la mer descend (%s)" % sim.tide_phase)
	_check(a.pos.distance_to(on_shoal) > sh.z, "le banc sort de l'eau et repousse le navire")
	_check(sim.siphons_open(), "mer basse : les siphons s'ouvrent")
	var sp: Vector3 = sim.arena.siphons[0]
	var twin: Vector3 = sim.arena.siphons[1]
	_place(a, Vector2(sp.x, sp.y), 0.0)
	sim.step({})
	_check(a.pos.distance_to(Vector2(twin.x, twin.y)) < twin.z * 1.5, "un navire qui plonge dans un siphon ressort par son jumeau")
	var back := a.pos
	_place(a, Vector2(twin.x, twin.y), 0.0)
	sim.step({})
	_check(a.pos.distance_to(Vector2(twin.x, twin.y)) < 2.0, "pas d'aller-retour immédiat : il faut attendre un peu")
	_run(sim, cfg.tide_low, {})
	_check(sim.tide > 0.5 and not sim.siphons_open(), "la mer remonte et referme les siphons")


func _test_kraken_strikes() -> void:
	print("Le kraken de la baie")
	var sim := Simulation.new(cfg, ArenaDef.by_name("kraken", cfg), 3)
	sim.set_mode("ffa")
	for i in 4:
		sim.add_ship(i)
	var warns := 0
	var strikes := 0
	for i in int((cfg.kraken_first + cfg.kraken_period + cfg.kraken_warn + 0.5) * cfg.tick_rate):
		sim.step({})
		warns += _events(sim, "kraken_warn")
		strikes += _events(sim, "kraken_strike")
	_check(warns == 2 and strikes == 2, "il frappe de lui-même, annoncé par des bulles (%d annonces, %d coups)" % [warns, strikes])
	var calm := Simulation.new(cfg, ArenaDef.by_name("port", cfg), 3)
	calm.add_ship(0)
	var any := 0
	for i in int((cfg.kraken_first + 1.0) * cfg.tick_rate):
		calm.step({})
		any += _events(calm, "kraken_warn")
	_check(any == 0, "pas de kraken dans le port")


func _test_sea() -> void:
	print("Courant, amarres, ports")
	# Courant : un navire sans barre et un baril dérivent dans le sens de la veine.
	var sim := _open_sim()
	sim.arena.add_path_current(PackedVector2Array([Vector2(-20, 0), Vector2(20, 0), Vector2(20, 8), Vector2(-20, 8)]), 4.0, 2.0)
	var a := sim.add_ship(0)
	_place(a, Vector2(-10, 0), PI * 0.5)
	var k := _keg(sim, Vector2(0, 0))
	_run(sim, 2.0)
	_check(a.pos.x > -7.0 and k.pos.x > 3.0, "le courant emporte navire et baril (%.1f, %.1f)" % [a.pos.x + 10.0, k.pos.x])
	_check(sim.current_at(Vector2(0, 5)) == Vector2.ZERO, "hors de la veine, pas de courant")
	# Amarre : sans arme à la proue, A près d'une bitte fait pivoter le navire.
	sim = _open_sim()
	sim.arena.add_bollard(0.0, -6.0, false)
	a = sim.add_ship(0)
	_place(a, Vector2(-3, -1), 0.0)
	a.vel = Vector2(8, 0)
	sim.step({0: _press(true)})
	_check(a.hook_anchor_on and a.moored, "A près d'une bitte : l'amarre est lancée")
	var h0 := a.heading
	_run(sim, 1.2, {0: _cmd(Vector2.RIGHT)})
	var d := a.bow_point(cfg.ship_half_length).distance_to(Vector2(0, -6))
	_check(d < a.hook_len + 0.3 and a.pos.y < -2.0, "le navire tourne autour de la bitte au lieu de filer tout droit (y %.1f)" % a.pos.y)
	_run(sim, cfg.moor_time)
	_check(not a.hook_anchor_on, "l'amarre lâche d'elle-même")
	# Port : immobile, on reprend de la coque ; en passant vite, rien.
	sim = _open_sim()
	sim.arena.add_dock(0.0, 0.0, 3.0, false)
	a = sim.add_ship(0)
	_place(a, Vector2.ZERO, 0.0)
	a.hull = 40.0
	_run(sim, 4.0)
	_check(absf(a.hull - (40.0 + cfg.dock_repair * 4.0)) < 1.0, "au port, la coque remonte lentement (%.1f)" % a.hull)
	a.hull = 40.0
	_place(a, Vector2(-2.5, 0), 0.0)
	a.vel = Vector2(9, 0)
	a.hull = 40.0
	sim.step({0: _cmd(Vector2.RIGHT)})
	sim.step({0: _cmd(Vector2.RIGHT)})
	_check(a.hull <= 40.0, "en passant à toute vitesse, on ne répare pas")


func _test_targets_respawn() -> void:
	print("Cibles d'entraînement")
	var sim := _new_sim()
	var shooter := sim.add_ship(0)
	var destroyed := 0
	var back := 0
	for i in 900:
		_place(shooter, Vector2(-8, 10), 0.0)
		_equip(sim, shooter, "flancs", "bordees")
		sim.step({0: _cmd(Vector2.ZERO, true, false)})
		destroyed += _events(sim, "target_destroyed")
		back += _events(sim, "target_back")
	_check(destroyed >= 1, "une cible touchée finit détruite (%d)" % destroyed)
	_check(back >= 1, "elle revient à sa place (%d)" % back)


func _blocked(arena: ArenaDef, p: Vector2, clearance: float) -> bool:
	for rect in arena.islands:
		if rect.grow(clearance).has_point(p):
			return true
	for rock in arena.rocks:
		if p.distance_to(Vector2(rock.x, rock.y)) < rock.z + clearance:
			return true
	var half := arena.size * 0.5
	return absf(p.x) > half.x - clearance or absf(p.y) > half.y - clearance


func _test_arena_layout() -> void:
	print("Plan de l'arène")
	var arena := ArenaDef.bassin_essai(cfg)
	var bad_spawns := 0
	for p in arena.spawns:
		if _blocked(arena, p, 3.0):
			bad_spawns += 1
	_check(bad_spawns == 0, "départs dégagés sur 3 unités")
	var bad_targets := 0
	for p in arena.target_spots:
		if _blocked(arena, p, cfg.target_radius + 0.8):
			bad_targets += 1
	_check(bad_targets == 0, "caisses posées en eau libre")
	var sym := true
	for rock in arena.rocks:
		var found := false
		for other in arena.rocks:
			if Vector2(other.x, other.y).distance_to(Vector2(-rock.x, -rock.y)) < 0.01 and absf(other.z - rock.z) < 0.01:
				found = true
		sym = sym and found
	_check(sym, "obstacles symétriques par rapport au centre")


func _sink(sim: Simulation, victim: ShipState, author: int) -> void:
	sim._respawn(victim)
	victim.invuln = 0.0
	victim.hull = 0.0
	victim.last_damage_author = author
	sim.step({})


func _test_match_rules() -> void:
	print("Manches et équipes")
	var sim := _new_sim()
	var a := sim.add_ship(0)
	var b := sim.add_ship(1)
	for i in cfg.ffa_target - 1:
		_sink(sim, b, 0)
	_check(sim.scores[0] == cfg.ffa_target - 1 and not sim.over, "chacun pour soi : un point par naufrage infligé")
	_sink(sim, a, 0)
	_check(sim.scores[0] == cfg.ffa_target - 1, "se couler soi-même ne rapporte rien")
	_sink(sim, b, 0)
	_check(sim.over and sim.winner == 0, "premier à %d naufrages gagne" % cfg.ffa_target)
	# Égalité au bout du temps : prolongation, puis le prochain naufrage gagne.
	sim = _new_sim()
	a = sim.add_ship(0)
	b = sim.add_ship(1)
	_sink(sim, b, 0)
	_sink(sim, a, 1)
	sim.time_left = sim.dt * 0.5
	sim.step({})
	_check(sim.overtime and not sim.over, "égalité au temps : prolongation")
	_sink(sim, a, 1)
	_check(sim.over and sim.winner == 1, "en prolongation, le prochain naufrage gagne")
	# Prolongation bornée : 30 s sans départage, et la manche s'arrête sur une égalité.
	sim = _new_sim()
	a = sim.add_ship(0)
	b = sim.add_ship(1)
	_sink(sim, b, 0)
	_sink(sim, a, 1)
	sim.time_left = sim.dt * 0.5
	sim.step({})
	_run(sim, cfg.overtime_max + 0.5, {})
	_check(sim.over and sim.winner == -1, "prolongation de %.0f s au plus, puis égalité" % cfg.overtime_max)
	# Naufrage sans auteur adverse : il compte pour le dernier adversaire qui a touché, dans les 5 s.
	sim = _new_sim()
	a = sim.add_ship(0)
	b = sim.add_ship(1)
	sim.step({})
	b.invuln = 0.0
	sim._pending_damage.append({"ship": b, "amount": 10.0, "author": 0, "cause": "boulet"})
	sim._apply_damage()
	_run(sim, 2.0, {})
	sim._pending_damage.append({"ship": b, "amount": 999.0, "author": -1, "cause": "kraken"})
	sim._apply_damage()
	sim.step({})
	_check(sim.scores[0] == 1, "coulé par le kraken 2 s après un tir : le point va au tireur")
	_run(sim, cfg.ship_respawn_delay + 2.5, {})
	b.invuln = 0.0
	sim._pending_damage.append({"ship": b, "amount": 10.0, "author": 0, "cause": "boulet"})
	sim._apply_damage()
	_run(sim, cfg.kill_credit_window + 1.0, {})
	sim._pending_damage.append({"ship": b, "amount": 999.0, "author": -1, "cause": "kraken"})
	sim._apply_damage()
	sim.step({})
	_check(sim.scores[0] == 1, "plus de %.0f s après : le kraken seul, personne ne marque" % cfg.kill_credit_window)
	# Équipes : pas de point pour un équipier coulé, dégâts amis réduits.
	sim = _new_sim()
	sim.set_mode("equipes")
	var red1 := sim.add_ship(0)
	var blue := sim.add_ship(1)
	sim.add_ship(2)
	_sink(sim, red1, 2)
	_check(sim.team_scores[0] == 0 and sim.team_scores[1] == 0, "couler un équipier ne rapporte rien")
	_sink(sim, blue, 2)
	_check(sim.team_scores[0] == 1 and sim.scores[2] == 1, "le point va au joueur et à son équipe")
	sim._respawn(red1)
	red1.invuln = 0.0
	sim._pending_damage.append({"ship": red1, "amount": 20.0, "author": 2, "cause": "ball"})
	sim._apply_damage()
	_check(is_equal_approx(red1.hull, cfg.ship_hull - 20.0 * cfg.friendly_fire), "un tir ami fait %d %% des dégâts" % int(cfg.friendly_fire * 100))


func _test_hill() -> void:
	print("Roi de la colline")
	var sim := Simulation.new(cfg, ArenaDef.by_name("kraken", cfg), 1)
	sim.set_mode("colline")
	var a := sim.add_ship(0)
	var b := sim.add_ship(1)
	var c := sim.hill_center()
	_place(a, c, 0.0)
	_place(b, c + Vector2(30, 0), 0.0)
	for i in 120:
		_place(a, c, 0.0)
		_place(b, c + Vector2(30, 0), 0.0)
		sim.step({})
	_check(sim.scores[0] == 2 and sim.scores[1] == 0, "seul dans l'Œil : un point par seconde (%d)" % sim.scores[0])
	for i in 120:
		_place(a, c + Vector2(1, 0), 0.0)
		_place(b, c - Vector2(2, 0), PI)
		sim.step({})
	_check(sim.scores[0] == 2 and sim.hill_holder == -2, "à deux dans l'Œil : personne ne marque")
	sim.hill_timer = sim.dt * 0.5
	sim.step({})
	_check(sim.hill_center() != c, "l'Œil change de place quand le temps est écoulé")


## Fait franchir à un navire la porte i, dans le sens voulu ou à rebours.
func _cross(sim: Simulation, s: ShipState, i: int, forward: bool = true) -> void:
	var c := sim.gate_center(i)
	var g := sim.arena.race_gates[i]
	var n := (g[1] - g[0]).orthogonal().normalized()
	if n.dot(sim.gate_center(i + 1) - c) < 0.0:
		n = -n
	if not forward:
		n = -n
	_place(s, c - n * 0.3, n.angle())
	s.vel = n * 40.0
	sim.step({})
	_place(s, s.pos, n.angle())


func _test_race() -> void:
	print("Course")
	var sim := Simulation.new(cfg, ArenaDef.by_name("kraken", cfg), 1)
	sim.set_mode("course")
	var a := sim.add_ship(0)
	var b := sim.add_ship(1)
	var start := a.pos
	for i in 60:
		sim.step({0: _cmd(Vector2(1, 0))})
	_check(a.pos == start and sim.race_countdown > 0.0, "pendant le compte à rebours, personne ne bouge")
	sim.race_countdown = 0.0
	var n := sim.arena.race_gates.size()
	_cross(sim, a, 2)
	_check(sim.race_passed[0] == 0, "une porte passée hors de l'ordre ne compte pas")
	_cross(sim, a, 1, false)
	_check(sim.race_passed[0] == 0, "une porte passée à rebours ne compte pas")
	_cross(sim, a, 1)
	_check(sim.race_passed[0] == 1 and sim.next_gate(0) == 2, "une porte passée dans l'ordre compte")
	_check(a.spawn_pos == sim.gate_center(1), "un navire coulé repartira de la dernière porte passée")
	_check(sim.race_rank(0) == 1 and sim.race_rank(1) == 2, "classement : le plus avancé est premier")
	for lap in cfg.race_laps:
		for k in n:
			_cross(sim, a, (sim.race_passed[0] + 1) % n)
	_check(sim.over and sim.winner == 0, "%d tours bouclés : la course est gagnée (%d portes)" % [cfg.race_laps, sim.race_passed[0]])


func _test_drawbridge() -> void:
	print("Pont-levis")
	var sim := Simulation.new(cfg, ArenaDef.by_name("port", cfg), 1)
	sim.set_mode("ffa")
	var a := sim.add_ship(0)
	_check(sim.arena.drawbridges.size() == 2 and sim.drawbridge_lift == 1.0 and not sim.drawbridge_down, "deux ponts-levis, levés au début")
	var warned := false
	var downed := false
	var steps := int((cfg.drawbridge_open + cfg.drawbridge_move + 1.0) * cfg.tick_rate)
	for i in steps:
		sim.step({})
		for e in sim.events:
			warned = warned or e["type"] == "bridge_warn"
			downed = downed or e["type"] == "bridge_down"
	_check(warned and downed and sim.drawbridge_down and sim.drawbridge_lift == 0.0, "avertissement, puis le pont se baisse")
	_check(sim.solid_rects.size() == sim.arena.islands.size() + 2, "baissé, il devient un obstacle")
	# Un navire qui fonce vers le pont baissé ne le traverse pas.
	var r := sim.arena.drawbridge_rects[0]
	_place(a, Vector2(r.get_center().x, r.position.y - 4.0), PI * 0.5)
	var cmd := PlayerCommand.new()
	cmd.move = Vector2(0, 1)
	for i in 180:
		sim.step({0: cmd})
	_check(a.pos.y < r.position.y, "le pont baissé ferme le canal")
	var nav := BotNav.of(sim.arena, cfg)
	_check(not nav.clear(Vector2(r.get_center().x, r.position.y - 3.0), Vector2(r.get_center().x, r.end.y + 3.0), sim.closed_drawbridges()), "les bots savent que le canal est fermé")
	for i in int((cfg.drawbridge_closed + cfg.drawbridge_move) * cfg.tick_rate):
		sim.step({})
	_check(not sim.drawbridge_down and sim.drawbridge_lift == 1.0 and sim.solid_rects.size() == sim.arena.islands.size(), "puis il se relève")
	var race := Simulation.new(cfg, ArenaDef.by_name("port", cfg), 1)
	race.set_mode("course")
	for i in int((cfg.drawbridge_open + cfg.drawbridge_move + 2.0) * cfg.tick_rate):
		race.step({})
	_check(not race.drawbridge_down, "en course, il reste levé")


func _test_flags() -> void:
	print("Capture du drapeau")
	var sim := Simulation.new(cfg, ArenaDef.by_name("kraken", cfg), 1)
	sim.set_mode("drapeau")
	var a := sim.add_ship(0)
	var b := sim.add_ship(1)
	_check(sim.teams[0] == 0 and sim.teams[1] == 1 and sim.is_enemy(0, 1), "rouges contre bleus")
	var far := Vector2(0, 14)
	_place(a, far, 0.0)
	_place(b, sim.flag_home(0), 0.0)
	sim.step({})
	_check(sim.flag_carrier[0] == 1, "toucher le coffre adverse : on l'emporte")
	b.front = "canon"
	b.front_ammo = 10.0
	var cmd := PlayerCommand.new()
	cmd.front_pressed = true
	cmd.front_held = true
	sim.step({1: cmd})
	_check(b.front_ammo == 10.0, "le porteur ne peut pas se servir de ses armes d'avant et d'arrière")
	_place(b, Vector2(20, 0), 0.0)
	sim.step({})
	_check(sim.flag_pos[0] == b.pos, "le coffre suit son porteur")
	_place(b, sim.flag_home(1), 0.0)
	sim.step({})
	_check(sim.team_scores[1] == 1 and sim.flag_at_home(0), "rapporté chez soi : un point, le coffre rentre")
	_place(b, sim.flag_home(0), 0.0)
	sim.step({})
	_place(b, Vector2(20, 0), 0.0)
	b.hull = 0.0
	b.last_damage_author = 0
	sim.step({})
	_check(sim.flag_carrier[0] == -1 and sim.flag_pos[0].distance_to(Vector2(20, 0)) < 1.0, "porteur coulé : le coffre tombe à l'eau")
	_check(sim.scores[0] == 0, "en capture du drapeau, couler ne rapporte rien")
	_place(a, sim.flag_pos[0], 0.0)
	sim.step({})
	_check(sim.flag_at_home(0), "un équipier touche son coffre tombé : il rentre chez lui")
	sim.flag_pos[0] = Vector2(0, -14)
	sim.flag_timer[0] = cfg.flag_return
	_place(a, far, 0.0)
	for i in int(cfg.flag_return / sim.dt) + 2:
		sim.step({})
	_check(sim.flag_at_home(0), "un coffre laissé à l'eau rentre seul au bout de %d s" % int(cfg.flag_return))


func _equip(sim: Simulation, s: ShipState, place: String, w: String) -> void:
	match place:
		"arriere":
			s.rear = w
			s.rear_ammo = sim.ammo_for(w)
		"flancs":
			s.main = w
			s.main_ammo = sim.ammo_for(w)
		"avant":
			s.front = w
			s.front_ammo = sim.ammo_for(w)


func _press(front := false, rear := false, hold := false) -> PlayerCommand:
	var c := PlayerCommand.new()
	c.front_pressed = front
	c.front_held = front or (hold and not rear)
	c.rear_pressed = rear
	c.rear_held = rear or (hold and not front)
	return c


func _run(sim: Simulation, seconds: float, cmds: Dictionary = {}) -> void:
	for i in int(seconds / sim.dt):
		sim.step(cmds)


func _test_weapons() -> void:
	print("Caisses et armes")
	# Caisses : couleur = catégorie, arme au hasard, qui remplace l'ancienne.
	var sim := _new_sim()
	var a := sim.add_ship(0)
	var kinds := {}
	for c in sim.supplies:
		kinds[c.kind] = kinds.get(c.kind, 0) + 1
	_check(kinds.size() == 2 and kinds.get("flancs", 0) > 0 and kinds.get("secondaire", 0) > 0, "deux sortes de caisses seulement : principale et secondaire")
	var yellow: SupplyState = null
	for c in sim.supplies:
		if c.kind == "flancs":
			yellow = c
	_place(a, yellow.pos, 0.0)
	sim.step({})
	_check(Simulation.MAIN_WEAPONS.has(a.main) and a.main_ammo == sim.ammo_for(a.main), "caisse jaune : une arme de flanc au hasard, munitions pleines (%s)" % a.main)
	_check(not yellow.active, "la caisse ramassée disparaît")
	var seen := {}
	for i in 60:
		yellow.active = true
		sim.step({})
		seen[a.main] = true
	_check(seen.size() == Simulation.MAIN_WEAPONS.size(), "les %d armes principales sortent des caisses (%d)" % [Simulation.MAIN_WEAPONS.size(), seen.size()])
	_check(sim.ammo_for("feu") == cfg.weapon_seconds and sim.ammo_for("mines") == cfg.weapon_shots, "%d coups, ou %d s pour les armes qu'on tient" % [cfg.weapon_shots, int(cfg.weapon_seconds)])

	# Munitions : vide, la place se libère et on retrouve la bordée de base.
	sim = _open_sim()
	a = sim.add_ship(0)
	_place(a, Vector2(0, -14), 0.0)
	_equip(sim, a, "flancs", "javelots")
	var shots := 0
	for i in 900:
		sim.step({0: _cmd(Vector2.ZERO, true, false)})
		for e in sim.events:
			if e["type"] == "fire" and e["weapon"] == "javelots":
				shots += 1
	_check(shots == cfg.weapon_shots and a.main == "", "javelots : %d tirs puis la place se libère (%d)" % [cfg.weapon_shots, shots])

	# Mines : trois au plus sur l'eau ; gros dégâts sur qui passe dessus.
	sim = _open_sim()
	a = sim.add_ship(0)
	var b := sim.add_ship(1)
	_place(a, Vector2(0, -12), 0.0)
	_place(b, Vector2(-20, -15), 0.0)
	_equip(sim, a, "arriere", "mines")
	for i in 4:
		sim.step({0: _press(false, true)})
		_run(sim, 0.6, {0: _cmd(Vector2.RIGHT)})
	_check(sim.mines.size() == cfg.mines_per_player, "pas plus de %d mines sur l'eau (%d)" % [cfg.mines_per_player, sim.mines.size()])
	_run(sim, 1.2)
	var m := sim.mines[0]
	_place(b, m.pos - Vector2(4, 0), 0.0)
	var hull_b := b.hull
	_run(sim, 1.0, {1: _cmd(Vector2.RIGHT)})
	_check(hull_b - b.hull > 15.0, "passer sur une mine : gros dégâts (%.0f)" % (hull_b - b.hull))

	# Mur : il arrête les tirs qui viennent de l'arrière.
	for wall in [true, false]:
		sim = _open_sim()
		a = sim.add_ship(0)
		b = sim.add_ship(1)
		_place(a, Vector2(0, -12), 0.0)
		_place(b, Vector2(-7, -12), -PI * 0.5)
		_equip(sim, a, "arriere", "mur")
		var cmds := {1: _cmd(Vector2.ZERO, false, true)}
		if wall:
			cmds[0] = _press(false, false, true)
		_run(sim, 1.0, cmds)
		if wall:
			_check(a.hull == cfg.ship_hull, "mur dressé : la bordée tirée par-derrière s'y écrase (coque %.0f)" % a.hull)
		else:
			_check(a.hull < cfg.ship_hull, "sans mur, le même tir touche (coque %.0f)" % a.hull)

	# Grappin : le câble tire la cible vers le tireur ; elle garde la barre. Puis protégée.
	sim = _open_sim()
	a = sim.add_ship(0)
	b = sim.add_ship(1)
	_place(a, Vector2(-8, -12), 0.0)
	_place(b, Vector2(1, -12), PI * 0.5)
	_equip(sim, a, "avant", "grappin")
	sim.step({0: _press(true)})
	_check(a.hook_target == 1 and b.held <= 0.0, "grappin : la cible est accrochée, sans être figée")
	var d0 := a.pos.distance_to(b.pos)
	_run(sim, 1.0)
	_check(a.pos.distance_to(b.pos) < d0 - 2.0, "le câble la ramène vers le tireur (%.1f -> %.1f)" % [d0, a.pos.distance_to(b.pos)])
	var h_b := b.heading
	_run(sim, 0.5, {1: _cmd(Vector2.RIGHT)})
	_check(absf(wrapf(b.heading - h_b, -PI, PI)) > 0.3, "accrochée, elle tourne encore à la barre")
	_run(sim, cfg.hook_max_time)
	_check(a.hook_target < 0 and b.cc_immune > 0.0, "au bout de %d s le câble lâche, et elle est protégée un moment" % int(cfg.hook_max_time))

	# Grappin sur un baril : on le remorque, et lâché, il garde son élan.
	sim = _open_sim()
	a = sim.add_ship(0)
	_place(a, Vector2(-8, -12), 0.0)
	var keg := _keg(sim, Vector2(-1, -12))
	_equip(sim, a, "avant", "grappin")
	sim.step({0: _press(true)})
	_check(a.hook_floater == keg.id, "grappin : il accroche un baril")
	var k0 := keg.pos
	_run(sim, 1.0, {0: _cmd(Vector2.UP)})
	_check(keg.pos.distance_to(k0) > 2.0 and keg.active, "le baril suit le navire au bout du câble (%.1f)" % keg.pos.distance_to(k0))

	# Soufre : la cible tourne en rond ; protégée, elle n'y est plus sensible.
	sim = _open_sim()
	a = sim.add_ship(0)
	b = sim.add_ship(1)
	_place(a, Vector2(-10, -12), 0.0)
	_place(b, a.bow_point(cfg.ship_half_length) + Vector2(cfg.sulfur_range, 0), PI * 0.5)
	_equip(sim, a, "avant", "soufre")
	sim.step({0: _press(true)})
	_run(sim, cfg.sulfur_flight + 0.1)
	_check(b.stun > 0.0, "soufre : la barre de la cible s'affole")
	var h0 := b.heading
	var zig := 0.0
	for i in 60:
		sim.step({1: _cmd(Vector2.DOWN)})
		zig = maxf(zig, absf(wrapf(b.heading - h0, -PI, PI)))
	_check(zig > 0.3 and absf(wrapf(b.heading - h0, -PI, PI)) < 1.2, "elle zigzague, mais garde à peu près son cap (écart max %.2f)" % zig)
	_run(sim, cfg.sulfur_time)
	_check(b.stun <= 0.0 and b.cc_immune > 0.0, "après %d s elle reprend la main, protégée" % int(cfg.sulfur_time))
	a.front_cd = 0.0
	_place(b, a.bow_point(cfg.ship_half_length) + Vector2(cfg.sulfur_range, 0), PI * 0.5)
	sim.step({0: _press(true)})
	_run(sim, cfg.sulfur_flight + 0.1)
	_check(b.stun <= 0.0, "pas d'acharnement : un second baril tout de suite ne prend pas")

	# Appât à kraken : le tentacule frappe tout le monde, son lanceur compris.
	sim = _open_sim()
	a = sim.add_ship(0)
	b = sim.add_ship(1)
	_place(a, Vector2(-10, -12), 0.0)
	_equip(sim, a, "avant", "appat")
	sim.step({0: _press(true)})
	var spot := sim.shells[0].target
	_place(b, spot + Vector2(0.5, 0), PI * 0.5)
	_place(a, spot - Vector2(1.0, 0), 0.0)
	_run(sim, cfg.bait_flight + cfg.bait_delay)
	_check(b.hull < cfg.ship_hull - 15.0 and a.hull < cfg.ship_hull - 10.0, "appât : forts dégâts pour tous ceux qui sont là (%.0f, lanceur %.0f)" % [b.hull, a.hull])

	# Huile : on glisse ; le feu l'embrase.
	sim = _open_sim()
	a = sim.add_ship(0)
	b = sim.add_ship(1)
	_place(a, Vector2(0, -12), 0.0)
	_place(b, Vector2(-20, -16), 0.0)
	_equip(sim, a, "arriere", "huile")
	sim.step({0: _press(false, true)})
	var oil := sim.zones[0]
	_run(sim, 1.0, {0: _cmd(Vector2.RIGHT)})
	_place(b, oil.pos, 0.0)
	sim.step({})
	_check(b.oil > 0.0, "nappe d'huile : on glisse")
	_place(b, oil.pos + Vector2(0, -3.5), 0.0)
	_equip(sim, b, "flancs", "flammes")
	_run(sim, 0.3, {1: _cmd(Vector2.ZERO, false, true)})
	_check(oil.burning > 0.0, "une flamme embrase la nappe")

	# Feu grégeois : la traînée brûle le poursuivant, pas son poseur.
	sim = _open_sim()
	a = sim.add_ship(0)
	b = sim.add_ship(1)
	_place(a, Vector2(-8, -12), 0.0)
	_place(b, Vector2(-14, -12), 0.0)
	_equip(sim, a, "arriere", "feu")
	var both := {0: _press(false, false, true), 1: _cmd(Vector2.RIGHT)}
	both[0].move = Vector2.RIGHT
	_run(sim, 1.5, both)
	_check(b.hull < cfg.ship_hull and a.hull == cfg.ship_hull, "feu grégeois : le poursuivant brûle, pas le poseur (%.0f)" % b.hull)
	_check(a.rear_ammo < cfg.weapon_seconds - 1.0, "il se consomme tant qu'on le tient")

	# Fumée : ceux qui sont dedans tirent au hasard.
	sim = _open_sim()
	a = sim.add_ship(0)
	b = sim.add_ship(1)
	_place(a, Vector2(0, -12), 0.0)
	_equip(sim, a, "arriere", "fumee")
	_run(sim, 0.3, {0: _press(false, false, true)})
	_place(b, sim.zones[0].pos, 0.0)
	sim.step({})
	_check(b.blind > 0.0, "fumée : le navire dedans ne voit plus sa visée")

	# Bélier : en charge, la proue frappe fort ; le choc abîme un peu le chargeur.
	sim = _open_sim()
	a = sim.add_ship(0)
	b = sim.add_ship(1)
	_place(a, Vector2(-8, -12), 0.0)
	_place(b, Vector2(-1, -12), PI * 0.5)
	_equip(sim, a, "avant", "belier")
	var charge := _press(false, false, true)
	charge.move = Vector2.RIGHT
	_run(sim, 1.2, {0: charge})
	_check(cfg.ship_hull - b.hull >= cfg.charge_damage - 0.1, "bélier en charge : gros dégâts (%.0f)" % (cfg.ship_hull - b.hull))
	_check(a.hull < cfg.ship_hull and cfg.ship_hull - a.hull < cfg.ship_hull - b.hull, "le chargeur s'abîme un peu (%.0f)" % (cfg.ship_hull - a.hull))

	# Caisse secondaire : une arme d'avant ou d'arrière, qui remplace l'autre.
	sim = _new_sim()
	a = sim.add_ship(0)
	var violet: SupplyState = null
	for c in sim.supplies:
		if c.kind == "secondaire":
			violet = c
	var fronts := 0
	var rears := 0
	for i in 40:
		violet.active = true
		_place(a, violet.pos, 0.0)
		sim.step({})
		_check_quiet(not (a.front != "" and a.rear != ""))
		if a.front != "":
			fronts += 1
		if a.rear != "":
			rears += 1
	_check(fronts > 0 and rears > 0 and fronts + rears == 40, "caisse secondaire : tantôt d'avant (%d), tantôt d'arrière (%d), jamais les deux" % [fronts, rears])
	# Un seul bouton : B déclenche aussi une arme d'avant, A une arme d'arrière.
	var c2 := PlayerCommand.new()
	c2.rear_pressed = true
	var got := sim._command_for({0: c2}, 0)
	_check(got.front_pressed and got.rear_pressed, "A et B déclenchent la même arme secondaire")
	var pool := {}
	for i in 200:
		violet.active = true
		_place(a, violet.pos, 0.0)
		sim.step({})
		pool[a.front + a.rear] = true
	_check(pool.size() == 4 and not pool.has("soufre") and not pool.has("fumee"), "la caisse violette ne donne que bélier, grappin, mines ou feu grégeois (%s)" % ", ".join(pool.keys()))


## Une mer libre, sans îlot ni caisse : pour essayer les armes sans obstacle.
## Un baril de poudre posé à la main.
func _keg(sim: Simulation, p: Vector2) -> FloaterState:
	var f := FloaterState.new()
	f.id = sim._new_id()
	f.home = p
	f.pos = p
	f.prev_pos = p
	f.hp = cfg.target_hp
	sim.floaters.append(f)
	return f


func _open_sim() -> Simulation:
	var a := ArenaDef.new()
	a.size = Vector2(cfg.arena_width, cfg.arena_height)
	var w := a.size.x * 0.5 - 5.0
	var h := a.size.y * 0.5 - 5.0
	a.spawns = [Vector2(-w, -h), Vector2(w, h), Vector2(w, -h), Vector2(-w, h)]
	a.spawn_headings = [0.0, PI, PI * 0.5, -PI * 0.5]
	return Simulation.new(cfg, a, 1)


func _test_culverin() -> void:
	print("Couleuvrine : un gros boulet qui fait mal et repousse")
	var sim := _new_sim()
	var a := sim.add_ship(0)
	var b := sim.add_ship(1)
	_place(a, Vector2(-14, 4), 0.0)
	_place(b, a.pos + a.left() * 8.0, 0.0)
	a.main = "couleuvrine"
	a.main_ammo = sim.ammo_for("couleuvrine")
	_check(a.main_ammo == float(cfg.culverin_shots), "%d coups par caisse" % cfg.culverin_shots)
	var hull0 := b.hull
	var hit := false
	var recoil := 0.0
	for i in 60:
		sim.step({0: _cmd(Vector2.ZERO, i == 0, false)})
		if i == 0:
			recoil = a.vel.dot(-a.left())
		for e in sim.events:
			if e["type"] == "hit" and e.get("weapon", "") == "couleuvrine":
				hit = true
		if hit:
			break
	_check(hit, "le boulet touche")
	_check(is_equal_approx(hull0 - b.hull, cfg.culverin_damage), "dégâts lourds (%.0f)" % (hull0 - b.hull))
	_check(b.vel.dot(a.left()) > cfg.culverin_knockback * 0.7, "la cible est repoussée")
	_check(recoil > cfg.culverin_recoil * 0.5, "le tireur recule")
	_check(a.main_ammo == float(cfg.culverin_shots - 1), "un coup dépensé")
	_check(cfg.hill_target == 30, "l'Œil du kraken se gagne à 30 s de contrôle")
