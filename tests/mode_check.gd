extends SceneTree
## Une manche complète de bots dans chaque mode, sur chaque arène, sans affichage.
## Godot --headless --path . -s res://tests/mode_check.gd

func _initialize() -> void:
	var cfg := GameConfig.new()
	for arena_id in ["port", "kraken"]:
		for mode in ["ffa", "equipes", "colline", "course", "drapeau"]:
			var sim := Simulation.new(cfg, ArenaDef.by_name(arena_id, cfg), 5)
			sim.set_mode(mode)
			var bots := {}
			for slot in 4:
				sim.add_ship(slot)
				bots[slot] = BotPilot.new(slot, 5)
			var counts := {}
			var slow := 0
			var t := 0
			while not sim.over and t < 60 * 420:
				var cmds := {}
				for slot in bots:
					cmds[slot] = bots[slot].command(sim)
				sim.step(cmds)
				t += 1
				for e in sim.events:
					counts[e["type"]] = counts.get(e["type"], 0) + 1
				for s in sim.ships:
					if s.alive and s.vel.length() < 1.0:
						slow += 1
			var extra := ""
			if mode == "course":
				extra = "portes %s" % [sim.race_passed]
			elif mode == "drapeau":
				extra = "vols %d" % counts.get("flag_take", 0)
			print("%s %-8s fini à %3.0f s, vainqueur %d, scores %s / %s, coulés %d, à l'arrêt %d%% %s" % [arena_id, mode, t / 60.0, sim.winner, sim.scores, sim.team_scores, counts.get("sunk", 0), int(100.0 * slow / (t * 4)), extra])
	quit()
