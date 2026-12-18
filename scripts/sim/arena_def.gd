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
## Caisses de boulets et caisses d'objets : positions fixes, symétriques.
var ammo_spots: Array[Vector2] = []
var pickup_spots: Array[Vector2] = []
var weapon_spots: Array[Vector2] = []
## Places successives de l'Œil du kraken (roi de la colline).
var hill_spots: Array[Vector2] = []
## Course : portes de bouées, chacune deux points (les bouées), à passer dans l'ordre.
## La porte 0 est la ligne d'arrivée ; on part juste avant, sur la grille de départ.
var race_gates: Array[PackedVector2Array] = []
var race_grid: Array[Vector2] = []
var race_heading: float = 0.0
## Capture du drapeau : le coffre de chaque équipe (0 = nord, 1 = sud).
var flag_homes: Array[Vector2] = []
## Univers visuel : "" (port du Bassin d'essai), "kraken" ou "port" (Port de contrebande).
var theme: String = ""
## Pour l'habillage seulement : les bras du kraken, chacun une suite de points
## (racine dans la tête, puis les pieds posés dans l'eau). On passe sous les arches.
var arms: Array[PackedVector2Array] = []
## Baie du Kraken : les points sensibles, au bout des bras (un tir dessus réveille le kraken).
var kraken_lures: Array[Vector2] = []
## Pour l'habillage seulement : les ponts, chacun deux points (ses deux appuis). On passe dessous.
var bridges: Array[PackedVector2Array] = []
## Ponts-levis : le tablier pivote autour de a et se pose sur b. Baissé, il ferme le canal
## (rectangle drawbridge_rects). Toujours par paires symétriques.
var drawbridges: Array[PackedVector2Array] = []
var drawbridge_rects: Array[Rect2] = []
## Courants marins : des boucles fermées (le courant suit l'ordre des points), leur largeur
## et leur vitesse. Tout ce qui flotte dérive : navires, barils, mines.
var currents: Array[PackedVector2Array] = []
var current_width: Array[float] = []
var current_speed: Array[float] = []
## Ports de réparation : (x, y, rayon). On y reprend de la coque, lentement.
var docks: Array[Vector3] = []
## Lagon des Marées : bancs de sable (x, y, rayon), obstacles à marée basse seulement.
var shoals: Array[Vector3] = []
## Siphons (x, y, rayon), par paires : le 2k et le 2k+1 sont jumeaux.
var siphons: Array[Vector3] = []


## L'arène demandée par son nom court : "kraken" (par défaut), "port" ou "bassin".
static func by_name(id: String, cfg: GameConfig) -> ArenaDef:
	var a: ArenaDef
	if id == "bassin":
		a = bassin_essai(cfg)
	elif id == "maree":
		a = lagon_marees(cfg)
	elif id == "port":
		a = port_contrebande(cfg)
	else:
		a = baie_kraken(cfg)
	a.scale_by(cfg.arena_scale)
	return a


## Agrandit toute la carte autour de son centre. Les navires ne changent pas : la mer, les
## îles, les quais et les canaux grandissent ; les bittes et les ports gardent leur taille
## (ils sont à l'échelle des navires).
func scale_by(k: float) -> void:
	if is_equal_approx(k, 1.0):
		return
	size *= k
	for i in islands.size():
		islands[i] = Rect2(islands[i].position * k, islands[i].size * k)
	for i in rocks.size():
		var r := rocks[i]
		rocks[i] = Vector3(r.x * k, r.y * k, r.z if rock_kinds[i] == "bitte" else r.z * k)
	spawns = _scaled(spawns, k)
	target_spots = _scaled(target_spots, k)
	ammo_spots = _scaled(ammo_spots, k)
	pickup_spots = _scaled(pickup_spots, k)
	weapon_spots = _scaled(weapon_spots, k)
	hill_spots = _scaled(hill_spots, k)
	race_grid = _scaled(race_grid, k)
	flag_homes = _scaled(flag_homes, k)
	kraken_lures = _scaled(kraken_lures, k)
	for i in race_gates.size():
		race_gates[i] = _scaled_p(race_gates[i], k)
	for i in arms.size():
		arms[i] = _scaled_p(arms[i], k)
	for i in bridges.size():
		bridges[i] = _scaled_p(bridges[i], k)
	for i in drawbridges.size():
		drawbridges[i] = _scaled_p(drawbridges[i], k)
	for i in drawbridge_rects.size():
		drawbridge_rects[i] = Rect2(drawbridge_rects[i].position * k, drawbridge_rects[i].size * k)
	for i in currents.size():
		currents[i] = _scaled_p(currents[i], k)
		current_width[i] *= k
	for i in docks.size():
		docks[i] = Vector3(docks[i].x * k, docks[i].y * k, docks[i].z)
	for i in shoals.size():
		shoals[i] = Vector3(shoals[i].x * k, shoals[i].y * k, shoals[i].z * k)
	for i in siphons.size():
		siphons[i] = Vector3(siphons[i].x * k, siphons[i].y * k, siphons[i].z)


static func _scaled(pts: Array[Vector2], k: float) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for p in pts:
		out.append(p * k)
	return out


static func _scaled_p(pts: PackedVector2Array, k: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in pts:
		out.append(p * k)
	return out


## Un courant en boucle elliptique, centré en c, tourné de rot (radians).
## Parcouru dans le sens des aiguilles d'une montre vu d'en haut.
func add_loop_current(c: Vector2, rx: float, ry: float, rot: float, width: float, speed: float, n := 36) -> void:
	var pts := PackedVector2Array()
	for i in n:
		var t := TAU * i / n
		pts.append(c + Vector2(cos(t) * rx, sin(t) * ry).rotated(rot))
	currents.append(pts)
	current_width.append(width)
	current_speed.append(speed)


## Un courant qui suit un circuit fermé de points (dans leur ordre).
func add_path_current(pts: PackedVector2Array, width: float, speed: float) -> void:
	currents.append(pts)
	current_width.append(width)
	current_speed.append(speed)


## Une bitte d'amarrage (et son reflet).
func add_bollard(x: float, y: float, mirrored := true) -> void:
	add_rock(x, y, 0.45, "bitte", mirrored)


## Un port de réparation (et son reflet).
func add_dock(x: float, y: float, r: float, mirrored := true) -> void:
	docks.append(Vector3(x, y, r))
	if mirrored:
		docks.append(Vector3(-x, -y, r))


## Un banc de sable (et son reflet), qui sort à marée basse.
func add_shoal(x: float, y: float, r: float) -> void:
	shoals.append(Vector3(x, y, r))
	shoals.append(Vector3(-x, -y, r))


## Ajoute un rectangle et, sauf demande contraire, son reflet par rapport au centre.
func add_block(x0: float, y0: float, x1: float, y1: float, kind: String, mirrored: bool = true) -> void:
	islands.append(Rect2(x0, y0, x1 - x0, y1 - y0))
	rect_kinds.append(kind)
	if mirrored:
		islands.append(Rect2(-x1, -y1, x1 - x0, y1 - y0))
		rect_kinds.append(kind)


func add_drawbridge(a: Vector2, b: Vector2, thick := 1.4) -> void:
	for sgn: float in [1.0, -1.0]:
		var pa := a * sgn
		var pb := b * sgn
		drawbridges.append(PackedVector2Array([pa, pb]))
		var r := Rect2(pa, Vector2.ZERO).expand(pb)
		drawbridge_rects.append(r.grow_individual(
			thick * 0.5 if r.size.x < 0.01 else 0.0, thick * 0.5 if r.size.y < 0.01 else 0.0,
			thick * 0.5 if r.size.x < 0.01 else 0.0, thick * 0.5 if r.size.y < 0.01 else 0.0))


func add_bridge(a: Vector2, b: Vector2) -> void:
	bridges.append(PackedVector2Array([a, b]))
	bridges.append(PackedVector2Array([-a, -b]))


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
	a.ammo_spots = [Vector2(0, 0), Vector2(-22, 10), Vector2(22, -10)]
	a.pickup_spots = [Vector2(-6, -9), Vector2(6, 9)]
	a.weapon_spots = [Vector2(-14, 6), Vector2(14, -6)]
	a.hill_spots = [Vector2(0, -10), Vector2(-20, 6), Vector2(0, 10), Vector2(20, -6)]
	# Course : un tour du bassin, dans le sens des aiguilles d'une montre.
	a.race_gates = [
		PackedVector2Array([Vector2(0, -11.5), Vector2(0, -5.0)]),
		PackedVector2Array([Vector2(22, -17.0), Vector2(22, -6.0)]),
		PackedVector2Array([Vector2(18, 4.0), Vector2(30, 4.0)]),
		PackedVector2Array([Vector2(0, 11.5), Vector2(0, 5.0)]),
		PackedVector2Array([Vector2(-22, 17.0), Vector2(-22, 6.0)]),
		PackedVector2Array([Vector2(-18, -4.0), Vector2(-30, -4.0)]),
	]
	a.flag_homes = [Vector2(-20, -13), Vector2(20, 13)]
	a.race_grid = [Vector2(-5, -10.0), Vector2(-5, -6.5), Vector2(-8.5, -10.0), Vector2(-8.5, -6.5)]
	a.race_heading = 0.0
	# Courant en diagonale au milieu du bassin, en boucle allongée ; quatre bittes pour pivoter ;
	# un port de réparation au pied de chaque jetée.
	a.add_loop_current(Vector2.ZERO, 15.0, 3.4, -0.42, 4.5, 2.0)
	a.add_bollard(-6.5, -13.0)
	a.add_bollard(-21.0, -9.5)
	a.add_dock(5.6, -14.0, 2.8)
	return a


## La Baie du Kraken : un lagon trois fois plus grand que le Bassin d'essai, au milieu
## duquel dort un kraken géant. Sa tête est une île ; ses bras sortent de l'eau en arches
## sous lesquelles on passe : seuls les pieds des arches bloquent. Symétrie centrale.
static func baie_kraken(_cfg: GameConfig) -> ArenaDef:
	var a := ArenaDef.new()
	a.name = "Baie du Kraken"
	a.theme = "kraken"
	a.size = Vector2(110, 62)
	var w := a.size.x * 0.5
	var h := a.size.y * 0.5
	# La tête, au centre.
	a.add_rock(0.0, 0.0, 5.0, "tete", false)
	a.add_rock(3.6, -1.8, 3.4, "tete")
	a.add_rock(-3.0, -2.4, 3.2, "tete")
	# Les bras : racine dans la tête, puis deux pieds dans l'eau. Chaque bras a son reflet.
	var half_arms := [
		PackedVector2Array([Vector2(5.5, -3.0), Vector2(15.0, -8.0), Vector2(23.0, -13.5)]),
		PackedVector2Array([Vector2(-5.0, -4.5), Vector2(-13.5, -11.5), Vector2(-19.5, -20.0)]),
		PackedVector2Array([Vector2(6.5, 2.0), Vector2(17.0, 3.5), Vector2(27.0, 1.0)]),
	]
	for arm in half_arms:
		var mirror := PackedVector2Array()
		for q in arm:
			mirror.append(-q)
		a.arms.append(arm)
		a.arms.append(mirror)
		for k in range(1, arm.size()):
			a.add_rock(arm[k].x, arm[k].y, 1.5 if k == 1 else 1.15, "pied")
		a.kraken_lures.append(arm[arm.size() - 1])
		a.kraken_lures.append(mirror[mirror.size() - 1])
	# Récifs-ventouses : anneaux roses posés sur l'eau.
	a.add_rock(-14.0, 7.0, 1.4, "ventouse")
	a.add_rock(34.0, -5.0, 1.6, "ventouse")
	a.add_rock(36.0, -25.0, 1.2, "ventouse")
	# Îles de sable, l'une avec sa tour de guet.
	a.add_rock(-30.0, -18.0, 3.2, "ilot_tour")
	a.add_rock(-26.8, -16.2, 2.6, "ilot")
	a.add_rock(-31.5, -14.6, 2.2, "ilot")
	a.add_rock(-10.0, 21.0, 2.6, "ilot")
	a.add_rock(-7.4, 22.6, 2.0, "ilot")
	# Épave prise dans un bras, contre la côte ouest (et son reflet à l'est).
	a.add_rock(-44.0, 6.0, 2.4, "epave")
	a.add_rock(-41.5, 8.0, 1.6, "epave_poupe")
	# Côte découpée : criques et avancées, coins arrondis.
	for c in [Vector3(-40.0, 31.6, 4.0), Vector3(-22.0, 31.2, 3.0), Vector3(-4.0, 32.2, 5.0), Vector3(14.0, 31.4, 2.6),
			Vector3(-55.0, -19.0, 4.2), Vector3(-55.6, -5.0, 3.4), Vector3(-55.2, 13.0, 5.0), Vector3(-54.6, 23.5, 3.0),
			Vector3(-55.0, -31.0, 8.0), Vector3(-55.0, 31.0, 6.0)]:
		a.add_rock(c.x, c.y, c.z, "cote")
	# Recoins.
	# 1) Quatre criques de contrebandiers : deux jetées de roche qui partent de la côte,
	#    la plus longue se recourbe et ne laisse qu'une passe étroite. Une crique près de
	#    chaque départ, sa caisse de boulets au fond : on s'y abrite pour recharger.
	for cx: float in [-24.0, 24.0]:
		for sy: float in [-1.0, 1.0]:
			var curl: float = signf(cx)
			for k in 4:
				var y: float = sy * (29.5 - k * 1.9)
				a.add_rock(cx - 4.6, y, 1.35, "recif", false)
				a.add_rock(cx + 4.6, y, 1.35 if k < 3 else 1.1, "recif", false)
			# Le bout de la jetée se recourbe vers l'intérieur.
			a.add_rock(cx - 4.6 * curl + 1.9 * curl, sy * 21.6, 1.25, "recif", false)
			a.ammo_spots.append(Vector2(cx, sy * 26.6))
	# 2) Deux chenaux étroits entre deux murs de récifs, entre l'épave et les îles :
	#    on s'y faufile pour semer un poursuivant (ou y poser une mine).
	#    Quatre chenaux (un par coin), chacun avec sa caisse d'armes au milieu.
	for sx: float in [-1.0, 1.0]:
		for k in 4:
			a.add_rock(sx * (-40.0 + k * 1.9), -8.0 - k * 1.0, 1.2, "recif")
			a.add_rock(sx * (-41.9 + k * 1.9), -14.8 - k * 1.0, 1.2, "recif")
		a.weapon_spots.append(Vector2(sx * -38.8, -12.6))
		a.weapon_spots.append(Vector2(sx * 38.8, 12.6))
	# 3) Objets à ramasser au creux des bras du kraken, là où l'on risque gros.
	a.pickup_spots = [Vector2(0, -13.5), Vector2(0, 13.5), Vector2(19.0, -3.5), Vector2(-19.0, 3.5)]
	# 4) L'Œil du kraken : six places, chacune avec son reflet (même distance pour tous les départs).
	a.hill_spots = [Vector2(0, 20), Vector2(-30, 5), Vector2(20, 10), Vector2(0, -20), Vector2(30, -5), Vector2(-20, -10)]
	# 5) Le tour du kraken : huit portes de bouées autour de la tête, dans le sens des
	#    aiguilles d'une montre vu d'en haut. Deux portes passent sous les arches des bras.
	#    Le circuit est symétrique par rapport au centre (porte i+4 = reflet de la porte i).
	var half_gates := [
		[Vector2(0, -27.0), Vector2(0, -16.0)],
		[Vector2(16.6, -9.4), Vector2(21.6, -12.7)],
		[Vector2(31.0, 0.0), Vector2(45.0, 0.0)],
		[Vector2(14.9, 13.4), Vector2(18.3, 18.4)],
	]
	for g in half_gates:
		a.race_gates.append(PackedVector2Array([g[0], g[1]]))
	for g in half_gates:
		a.race_gates.append(PackedVector2Array([-g[0], -g[1]]))
	# 6) Capture du drapeau : chaque coffre au fond d'une crique, du côté de son équipe.
	a.flag_homes = [Vector2(-24.0, -24.4), Vector2(24.0, 24.4)]
	a.race_grid = [Vector2(-6.0, -19.0), Vector2(-6.0, -23.5), Vector2(-10.0, -19.0), Vector2(-10.0, -23.5)]
	a.race_heading = 0.0
	a.spawns = [Vector2(-w + 11.0, -h + 9.0), Vector2(w - 11.0, h - 9.0), Vector2(w - 11.0, -h + 9.0), Vector2(-w + 11.0, h - 9.0)]
	a.spawn_headings = [0.0, PI, PI * 0.5, -PI * 0.5]
	a.target_spots = [Vector2(-27, 7.5), Vector2(27, -7.5), Vector2(-31, -3), Vector2(31, 3), Vector2(-12, -16),
		Vector2(12, 16), Vector2(-40, 0.5), Vector2(40, -0.5)]
	# Le maelström : un grand tourbillon autour du kraken. Il emporte navires et barils.
	a.add_loop_current(Vector2.ZERO, 21.0, 12.5, 0.0, 6.0, 2.6)
	# Bittes d'amarrage pour sortir du tourbillon en pivotant, ou surprendre un poursuivant.
	a.add_bollard(8.5, 8.5)
	a.add_bollard(27.0, 9.5)
	a.add_bollard(-34.0, 21.0)
	# Ports de réparation sur les côtes ouest et est.
	a.add_dock(-49.0, -1.0, 3.2)
	return a


## Le Port de contrebande : une ville de pierre et de bois serrée autour de ses canaux.
## Tout l'inverse de la Baie du Kraken : pas de grand large, des rues d'eau étroites entre
## les pâtés de maisons, des culs-de-sac où l'on se cache, des ponts sous lesquels on passe,
## et au milieu le Grand Bassin, seule vraie place, avec la Douane et son phare.
## Symétrie centrale : chaque pâté du nord a son reflet au sud.
## Le Lagon des Marées : mer haute, un grand lagon ouvert. Mer basse, de grandes étendues
## de sable sortent et le coupent en quatre bassins reliés par six chenaux étroits ; deux
## paires de siphons s'ouvrent, qui relient les bassins opposés en diagonale. Symétrie centrale.
static func lagon_marees(_cfg: GameConfig) -> ArenaDef:
	var a := ArenaDef.new()
	a.name = "Lagon des Marées"
	a.theme = "maree"
	a.size = Vector2(96, 56)
	# À marée basse, le lagon se coupe en quatre bassins, reliés par six chenaux étroits.
	# La grande barre, du nord au sud : large au milieu, un chenal au nord et un au sud.
	for y in [-9.0, -6.0, -3.0, 0.0, 3.0, 6.0, 9.0]:
		a.shoals.append(Vector3(0.0, y, 3.6))
	a.add_shoal(0.0, -27.0, 3.2)
	a.add_shoal(0.0, -23.8, 3.0)
	# Les barres d'ouest et d'est, d'un bord à l'île : deux chenaux de chaque côté.
	a.add_shoal(-47.0, 0.0, 3.2)
	a.add_shoal(-43.5, 0.5, 3.0)
	a.add_shoal(-40.5, 0.0, 2.6)
	# L'île à tour est entourée d'une grande plage qui sort à marée basse.
	a.add_shoal(-27.0, 1.0, 5.6)
	a.add_shoal(-23.0, -0.5, 3.4)
	# Une langue de sable descend de la côte nord-ouest ; une autre sort au sud-ouest.
	a.add_shoal(-24.0, -27.5, 3.0)
	a.add_shoal(-24.0, -24.5, 2.8)
	a.add_shoal(-23.0, -21.8, 2.5)
	a.add_shoal(-31.0, 12.0, 2.8)
	a.add_shoal(-27.5, 14.0, 2.6)
	# Siphons jumeaux : chacun a son jumeau de l'autre côté de la barre.
	a.siphons = [Vector3(-14.0, -9.0, 2.3), Vector3(14.0, 9.0, 2.3), Vector3(-14.0, 9.0, 2.3), Vector3(14.0, -9.0, 2.3)]
	# Deux îles à tour (et leurs reflets), des récifs isolés.
	a.add_rock(-27.0, 1.0, 3.3, "ilot_tour")
	a.add_rock(-24.0, 3.6, 2.3, "ilot")
	a.add_rock(-29.8, -1.8, 2.0, "ilot")
	a.add_rock(-8.0, -21.0, 1.3, "recif")
	a.add_rock(-38.0, 9.0, 1.5, "recif")
	a.add_rock(-6.5, 4.0, 1.1, "recif")
	# Côtes irrégulières.
	a.add_rock(-30.0, 27.8, 2.0, "cote")
	a.add_rock(-12.0, 27.9, 1.6, "cote")
	a.add_rock(20.0, 27.8, 1.8, "cote")
	a.add_rock(-47.8, 3.0, 2.0, "cote")
	a.add_rock(-47.9, 15.0, 1.6, "cote")
	a.add_rock(-47.8, -14.0, 1.7, "cote")
	# Départs dans les coins, loin de la barre.
	a.spawns = [Vector2(-42, -22), Vector2(42, 22), Vector2(42, -22), Vector2(-42, 22)]
	a.spawn_headings = [0.0, PI, PI, 0.0]
	a.target_spots = [Vector2(-20, -7), Vector2(20, 7), Vector2(-34, 18), Vector2(34, -18), Vector2(-6, -12), Vector2(6, 12)]
	a.ammo_spots = [Vector2(0, -16.5), Vector2(0, 16.5), Vector2(-35, -1), Vector2(35, 1)]
	a.pickup_spots = [Vector2(-19, -16), Vector2(19, 16), Vector2(-20, 13), Vector2(20, -13)]
	a.weapon_spots = [Vector2(-9, -2), Vector2(9, 2), Vector2(-28, -20), Vector2(28, 20)]
	a.hill_spots = [Vector2(-10, 0), Vector2(-16, -18), Vector2(16, -18), Vector2(10, 0), Vector2(16, 18), Vector2(-16, 18)]
	a.flag_homes = [Vector2(-42, -10), Vector2(42, 10)]
	# Course : le tour du lagon par les deux passes, dans le sens des aiguilles d'une montre.
	a.race_gates = [
		PackedVector2Array([Vector2(0, -13.2), Vector2(0, -20.6)]),
		PackedVector2Array([Vector2(32.9, 0.0), Vector2(37.6, 0.0)]),
		PackedVector2Array([Vector2(0, 13.2), Vector2(0, 20.6)]),
		PackedVector2Array([Vector2(-32.9, 0.0), Vector2(-37.6, 0.0)]),
	]
	a.race_grid = [Vector2(-7, -18.5), Vector2(-7, -15.2), Vector2(-10.5, -18.5), Vector2(-10.5, -15.2)]
	a.race_heading = 0.0
	# Bittes au pied des îles et près des passes ; un port dans chaque anse.
	a.add_bollard(-17.5, -4.5)
	a.add_bollard(-6.0, -17.5)
	a.add_dock(-38.0, -25.0, 2.6)
	return a


static func port_contrebande(_cfg: GameConfig) -> ArenaDef:
	var a := ArenaDef.new()
	a.name = "Port de contrebande"
	a.theme = "port"
	a.size = Vector2(100, 58)
	# Rangée du nord, adossée aux remparts : quatre culs-de-sac entre les pâtés.
	a.add_block(-50, -29, -40, -19.5, "pate")
	a.add_block(-33, -29, -15, -19.5, "pate")
	a.add_block(-9, -29, -2, -19.5, "pate")
	a.add_block(5, -29, 20, -19.5, "pate")
	a.add_block(27, -29, 50, -19.5, "pate")
	# Bande du milieu, à l'ouest (le reflet donne l'est) : quatre pâtés autour d'un carrefour.
	a.add_block(-50, -13, -42, -4.5, "pate")
	a.add_block(-50, 4.5, -42, 13, "pate")
	a.add_block(-35, -13, -22, -4, "pate")
	a.add_block(-35, 4, -22, 13, "pate")
	# Le Grand Bassin : la Douane au milieu (une seule, au centre), deux pontons de bois.
	a.add_block(-4.5, -3.0, 4.5, 3.0, "douane", false)
	a.add_block(-22, -10.5, -17, -8.8, "ponton_bois")
	# Ducs-d'albe (faisceaux de pieux) où l'on s'abrite dans le Bassin.
	a.add_rock(-12.0, 8.0, 1.0, "pieux")
	a.add_rock(-15.5, -3.0, 0.8, "pieux")
	# Ponts de pierre : on passe dessous.
	a.add_bridge(Vector2(-28, -19.5), Vector2(-28, -13))
	a.add_bridge(Vector2(28, -19.5), Vector2(28, -13))
	# Pont-levis sur les canaux de l'ouest et de l'est : il ferme le passage nord-sud.
	a.add_drawbridge(Vector2(-35, -9), Vector2(-42, -9))
	a.add_bridge(Vector2(-2, -23), Vector2(5, -23))
	a.add_bridge(Vector2(-40, -22), Vector2(-33, -22))
	# Caisses : boulets au fond de deux culs-de-sac, armes au fond des deux autres
	# et au bout des canaux de l'ouest et de l'est, objets dans le Bassin et les canaux.
	a.ammo_spots = [Vector2(1.5, -25.5), Vector2(-1.5, 25.5), Vector2(23.5, -25.5), Vector2(-23.5, 25.5)]
	a.weapon_spots = [Vector2(-12.0, -25.5), Vector2(12.0, 25.5), Vector2(-47.0, 0.0), Vector2(47.0, 0.0)]
	a.pickup_spots = [Vector2(-11.0, 0.0), Vector2(11.0, 0.0), Vector2(14.0, -16.2), Vector2(-14.0, 16.2)]
	a.target_spots = [Vector2(-15, -7), Vector2(15, 7), Vector2(-8, 10), Vector2(8, -10)]
	# L'Œil : trois places et leurs reflets.
	a.hill_spots = [Vector2(0, -9), Vector2(-38.5, 0), Vector2(14, 8), Vector2(0, 9), Vector2(38.5, 0), Vector2(-14, -8)]
	# Coffres : au fond d'un cul-de-sac sous un pont, dans deux coins opposés.
	a.flag_homes = [Vector2(-36.5, -25.5), Vector2(36.5, 25.5)]
	# Course : le tour des canaux, dans le sens des aiguilles d'une montre vu d'en haut.
	# Chaque porte ferme un canal d'un quai à l'autre ; l'arrivée est juste après un pont.
	var half_gates := [
		[Vector2(-25, -19.5), Vector2(-25, -13.0)],
		[Vector2(30, -19.5), Vector2(30, -13.0)],
		[Vector2(35, -8.0), Vector2(42, -8.0)],
		[Vector2(35, 8.0), Vector2(42, 8.0)],
	]
	for g in half_gates:
		a.race_gates.append(PackedVector2Array([g[0], g[1]]))
	for g in half_gates:
		a.race_gates.append(PackedVector2Array([-g[0], -g[1]]))
	a.race_grid = [Vector2(-30.5, -17.6), Vector2(-30.5, -14.9), Vector2(-34.0, -17.6), Vector2(-34.0, -14.9)]
	a.race_heading = 0.0
	# Départs : dans les canaux du nord et du sud, loin les uns des autres.
	a.spawns = [Vector2(-37, -16.2), Vector2(37, 16.2), Vector2(37, -16.2), Vector2(-37, 16.2)]
	a.spawn_headings = [0.0, PI, PI, 0.0]
	# Le courant fait le tour des canaux, comme la course : il pousse les retardataires
	# et emporte les barils de canal en canal.
	a.add_path_current(PackedVector2Array([Vector2(-38.5, -16.2), Vector2(38.5, -16.2), Vector2(38.5, 16.2),
		Vector2(-38.5, 16.2)]), 4.5, 1.8)
	# Bittes sur les angles des quais, là où les canaux se croisent ; deux aux coins de la Douane.
	a.add_bollard(-34.5, -12.5)
	a.add_bollard(-34.5, 12.5)
	a.add_bollard(4.1, -2.6)
	# Ports de réparation contre les pontons du Grand Bassin : au milieu de la bataille.
	a.add_dock(-19.5, -6.8, 2.6)
	return a
