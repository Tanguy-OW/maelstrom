extends SceneTree
## Contrôle des bots : quatre bots, 90 secondes simulées, sans affichage.
## Godot --headless --path . -s res://tests/bot_check.gd

func _initialize() -> void:
	var cfg := GameConfig.new()
	for arena_id in ["kraken", "bassin", "port"]:
		var sim := Simulation.new(cfg, ArenaDef.by_name(arena_id, cfg), 3)
		var bots := {}
		for slot in 4:
			sim.add_ship(slot)
			bots[slot] = BotPilot.new(slot, 3)
		var fires := 0
		var hits := 0
		var sinks := 0
		var counts := {}
		var dmg := {}
		var slow := {0: 0, 1: 0, 2: 0, 3: 0}
		var ticks := int(90.0 / sim.dt)
		for t in ticks:
			var cmds := {}
			for slot in bots:
				cmds[slot] = bots[slot].command(sim)
			sim.step(cmds)
			for e in sim.events:
				counts[e["type"]] = counts.get(e["type"], 0) + 1
				if e["type"] == "damage":
					dmg[e["cause"]] = dmg.get(e["cause"], 0.0) + float(e["amount"])
				match e["type"]:
					"fire": fires += 1
					"hit": hits += 1
					"sunk": sinks += 1
			for s in sim.ships:
				if s.alive and s.vel.length() < 1.0:
					slow[s.slot] += 1
		var slow_pct := []
		for k in slow:
			slow_pct.append("%d%%" % int(100.0 * slow[k] / ticks))
		var extra := []
		for k in ["mine_drop", "mine_blast", "hook", "hook_miss", "pickup", "spent", "mortar", "mortar_blast", "lob", "stun", "slip", "kraken_strike", "oil_fire", "ram"]:
			extra.append("%s %d" % [k, counts.get(k, 0)])
		print("   " + ", ".join(extra))
		var parts := []
		for k in dmg:
			parts.append("%s %d" % [k, int(dmg[k])])
		print("   dégâts : " + ", ".join(parts))
		print("%s : %d bordées, %d touches, %d navires coulés en 90 s ; temps quasi à l'arrêt par bot : %s" % [arena_id, fires, hits, sinks, ", ".join(slow_pct)])
	quit()
	return
