class_name ArenaDef
extends RefCounted
## Description d'une arène : taille, obstacles, départs, objets. Aucune logique de match ici.

var name: String = ""
var size: Vector2 = Vector2(64, 36)
## Obstacles pleins (îlots, quais) en rectangles alignés.
var islands: Array[Rect2] = []
var spawns: Array[Vector2] = []
var spawn_headings: Array[float] = []
var target_spots: Array[Vector2] = []


## Le Bassin d'essai (bible, section 8), version 1a : îlots, jetées et cibles.
## Courant, barils et bittes d'amarrage arrivent à l'étape 1b.
static func bassin_essai(cfg: GameConfig) -> ArenaDef:
	var a := ArenaDef.new()
	a.name = "Bassin d'essai"
	a.size = Vector2(cfg.arena_width, cfg.arena_height)
	var w := a.size.x * 0.5
	var h := a.size.y * 0.5
	# Deux îlots (quais en ruine), symétriques par rapport au centre.
	a.islands.append(Rect2(-16.0, -10.0, 10.0, 6.0))
	a.islands.append(Rect2(6.0, 4.0, 10.0, 6.0))
	# Deux jetées qui partent des quais nord et sud.
	a.islands.append(Rect2(-2.0, -h, 4.0, 6.0))
	a.islands.append(Rect2(-2.0, h - 6.0, 4.0, 6.0))
	# Départs dans les coins, le long des quais, sans personne dans l'axe des canons.
	a.spawns = [Vector2(-w + 5.0, -h + 5.0), Vector2(w - 5.0, h - 5.0), Vector2(w - 5.0, -h + 5.0), Vector2(-w + 5.0, h - 5.0)]
	a.spawn_headings = [0.0, PI, PI * 0.5, -PI * 0.5]
	# Cibles d'entraînement, symétriques.
	a.target_spots = [Vector2(-8, 6), Vector2(8, -6), Vector2(-21, 7), Vector2(21, -7), Vector2(-9, -1), Vector2(9, 1)]
	return a
