class_name DemoDriver
extends RefCounted
## Pilote automatique très simple, pour les démonstrations et les tests.
## Ce n'est pas encore le bot de l'étape 1e : il tourne autour du bassin et tire
## quand un adversaire passe dans l'axe d'un de ses flancs. Il produit les mêmes
## commandes qu'un joueur, sans aucune règle spéciale.


func commands(sim: Simulation) -> Dictionary:
	var out := {}
	var t := float(sim.tick) * sim.dt
	for s in sim.ships:
		var c := PlayerCommand.new()
		if s.alive:
			var ang := t * 0.35 + float(s.slot) * PI * 0.5
			var goal := Vector2(cos(ang) * sim.arena.size.x * 0.34, sin(ang) * sim.arena.size.y * 0.31)
			c.move = (goal - s.pos).normalized()
			for o in sim.ships:
				if o == s or not o.alive:
					continue
				var d := o.pos - s.pos
				if d.length() > sim.cfg.cannon_range * 0.9:
					continue
				var side := d.normalized().dot(s.left())
				if side > 0.8:
					c.fire_left = true
				elif side < -0.8:
					c.fire_right = true
		out[s.slot] = c
	return out
