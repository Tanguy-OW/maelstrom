class_name ArenaDef
extends RefCounted
## Description d'une arène : taille, obstacles, départs, objets. Aucune logique de match ici.
## Les obstacles sont des rectangles (quais, jetées) et des disques (îlots, rochers, épaves),
## ce qui permet des côtes irrégulières tout en gardant des collisions simples et justes.

var name: String = ""
var size: Vector2 = Vector2(64, 36)
## Obstacles rectangulaires alignés (jetées, quais).
var islands: Array[Rect2] = []
## Obstacles ronds : x, y, rayon.
var rocks: Array[Vector3] = []
## Pour l'habillage seulement : la nature de chaque obstacle rond, et de chaque rectangle.
var rock_kinds: Array[String] = []
var rect_kinds: Array[String] = []
var spawns: Array[Vector2] = []
var spawn_headings: Array[float] = []
var target_spots: Array[Vector2] = []


func add_rock(x: float, y: float, radius: float, kind: String, mirrored: bool = true) -> void:
	rocks.append(Vector3(x, y, radius))
	rock_kinds.append(kind)
	if mirrored:
		# Symétrie par rapport au centre : chaque coin a les mêmes chances.
		rocks.append(Vector3(-x, -y, radius))
		rock_kinds.append(kind)


## Le Bassin d'essai (bible, section 8), arène type.
## Un vieux port : fort au nord, plage au sud, deux îlots, deux épaves, des rochers.
## Tout est symétrique par rapport au centre. Courant, barils et bittes arrivent en 1b.
static func bassin_essai(cfg: GameConfig) -> ArenaDef:
	var a := ArenaDef.new()
	a.name = "Bassin d'essai"
	a.size = Vector2(cfg.arena_width, cfg.arena_height)
	var w := a.size.x * 0.5
	var h := a.size.y * 0.5
	# Jetée de pierre du fort (nord) et ponton de bois de la plage (sud).
	a.islands.append(Rect2(-2.0, -h, 4.0, 6.0))
	a.rect_kinds.append("jetee_pierre")
	a.islands.append(Rect2(-2.0, h - 6.0, 4.0, 6.0))
	a.rect_kinds.append("ponton_bois")
	# Îlot de l'ouest (et son reflet à l'est) : quatre disques pour une côte irrégulière.
	a.add_rock(-13.0, -7.0, 3.2, "ilot_tour")
	a.add_rock(-9.5, -6.0, 2.8, "ilot")
	a.add_rock(-11.5, -3.8, 2.2, "ilot")
	a.add_rock(-15.5, -4.5, 1.8, "ilot")
	# Récifs isolés près du centre : de quoi se cacher, sans fermer le bassin.
	a.add_rock(-3.0, 7.0, 1.3, "recif")
	# Épave échouée qui crée un chenal entre le bord et l'îlot.
	a.add_rock(-28.5, 2.0, 2.2, "epave")
	a.add_rock(-26.0, 3.8, 1.5, "epave_poupe")
	# Avancées rocheuses le long des bords.
	a.add_rock(-20.0, 18.5, 2.2, "falaise")
	a.add_rock(-32.5, -9.0, 2.4, "falaise")
	# Côtes irrégulières : des avancées le long des bords cassent le rectangle.
	# Au sud ce sont des dunes, au nord (leur reflet) des bastions du fort,
	# à l'ouest et à l'est des rochers.
	a.add_rock(-10.0, 18.6, 2.0, "cote")
	a.add_rock(8.0, 18.4, 1.8, "cote")
	a.add_rock(22.0, 18.6, 2.2, "cote")
	a.add_rock(-32.5, -2.0, 1.8, "cote")
	a.add_rock(-32.6, 5.8, 2.0, "cote")
	a.add_rock(-32.4, 11.0, 1.6, "cote")
	a.add_rock(-32.7, -15.5, 1.5, "cote")
	a.add_rock(-31.9, 2.0, 1.0, "cote")
	a.add_rock(16.0, 18.7, 1.4, "cote")
	# Départs dans les coins, le long des quais, sans personne dans l'axe des canons.
	a.spawns = [Vector2(-w + 5.0, -h + 5.0), Vector2(w - 5.0, h - 5.0), Vector2(w - 5.0, -h + 5.0), Vector2(-w + 5.0, h - 5.0)]
	a.spawn_headings = [0.0, PI, PI * 0.5, -PI * 0.5]
	# Caisses d'entraînement, par paires symétriques.
	a.target_spots = [Vector2(-8, 1), Vector2(8, -1), Vector2(-20, -3), Vector2(20, 3), Vector2(-14, 11), Vector2(14, -11)]
	return a
