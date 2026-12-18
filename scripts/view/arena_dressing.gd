class_name ArenaDressing
extends RefCounted
## Habillage d'une arène : terre autour du bassin, îlots, épaves, rochers, accessoires.
## Purement visuel : les collisions viennent de ArenaDef. Les formes visibles suivent
## exactement les obstacles, pour que ce qu'on voit soit ce qui bloque.
## Ton visé : un port de pirates miniature, comme un jouet, avec des touches d'humour.

const PX_PER_UNIT := 2.5
const SHORE_RANGE := 6.0

const PAVING := Color("b3a78e")
const PAVING_SIDE := Color("8c8270")
const BEACH := Color("d9b277")
const BEACH_WET := Color("a88d5f")
const GRASS := Color("56683f")
const GRASS_DARK := Color("4f8a3a")
const CLIFF := Color("8c7a66")

static var _arena: ArenaDef


## Pose un modèle sur le terrain, à la hauteur du sol (plus un éventuel décalage).
static func _on(root: Node3D, model: String, p: Vector2, sc: float = 1.0, rot: float = 0.0, lift: float = 0.0) -> Node3D:
	return Kenney.place(root, model, p, sc, rot, ArenaTerrain.height(_arena, p) + lift)


static func build(root: Node3D, arena: ArenaDef) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	_arena = arena
	ArenaTerrain.build(root, arena)
	if arena.theme == "port":
		PortDressing.build(root, arena)
		return
	if arena.theme in ["kraken", "maree"]:
		_build_kraken_land(root, arena, rng)
	else:
		_build_land(root, arena, rng)
	for i in arena.islands.size():
		var kind := arena.rect_kinds[i] if i < arena.rect_kinds.size() else ""
		_build_rect(root, arena.islands[i], kind)
	for i in arena.rocks.size():
		_build_rock(root, arena, i, rng)
	if arena.theme == "kraken":
		_build_kraken(root, arena, rng)


# --- Terre autour du bassin --------------------------------------------------

static func _build_land(root: Node3D, arena: ArenaDef, rng: RandomNumberGenerator) -> void:
	var hw := arena.size.x * 0.5
	var hh := arena.size.y * 0.5
	var depth := 40.0
	# Nord : quai pavé du fort, remparts variés, tours à drapeau pirate.
	_slab(root, Rect2(-hw - depth, -hh - depth, arena.size.x + 2 * depth, depth), 0.9, PAVING_SIDE, PAVING)
	# Remparts faits maison, en deux tronçons de part et d'autre de la porte.
	var wall_len := hw + 6.0 - 2.4
	_put(root, DioramaModels.rampart(wall_len, 2.6, 9), Vector2(-2.4 - wall_len * 0.5, -hh - 4.4), 0.0, 0.85)
	_put(root, DioramaModels.rampart(wall_len, 2.6, 21), Vector2(2.4 + wall_len * 0.5, -hh - 4.4), 0.0, 0.85)
	_put(root, DioramaModels.gate(), Vector2(0, -hh - 4.6), 0.0, 0.85)
	for tx in [-hw + 2.0, -hw * 0.5, hw * 0.5, hw - 2.0]:
		var big := absf(tx) < hw * 0.6
		var t := _put(root, DioramaModels.tower(1.25 if big else 1.0), Vector2(tx, -hh - 4.6), rng.randf() * TAU, 0.85)
		t.scale = Vector3.ONE * (0.95 if big else 0.8)
		Kenney.place(root, "flag-pirate-high", Vector2(tx + 0.6, -hh - 4.6), 0.8, 0.0, 0.85 + (4.6 if big else 3.0))
	# Canons du quai tournés vers le bassin, munitions, tonneaux.
	for cx in [-24.0, -12.0, 12.0, 24.0]:
		_put(root, DioramaModels.cannon(1.15), Vector2(cx, -hh - 1.3), -PI * 0.5, 0.9)
		Kenney.place(root, "cannon-ball", Vector2(cx + 1.2, -hh - 1.6), 0.5, 0.0, 0.9)
		Kenney.place(root, "cannon-ball", Vector2(cx + 1.5, -hh - 1.3), 0.5, 0.0, 0.9)
	for p in [Vector2(-28, -hh - 1.4), Vector2(-27.2, -hh - 1.8), Vector2(5, -hh - 1.4), Vector2(18, -hh - 1.5)]:
		_put(root, DioramaModels.barrel(1.1), p, rng.randf() * TAU, 0.9)
	for p in [Vector2(-7, -hh - 1.5), Vector2(-6.2, -hh - 1.3), Vector2(29, -hh - 1.5)]:
		Kenney.place(root, "crate-bottles" if rng.randf() < 0.5 else "crate", p, 0.75, rng.randf() * TAU, 0.9)

	# Sud : plage de sable, taverne, navire mis au sec, chasse au trésor, canard géant.
	var x := -hw - 6.0
	while x <= hw + 6.0:
		if absf(x) > 5.0:
			_tree(root, rng, Vector2(x + rng.randf_range(-1, 1), hh + 6.5 + rng.randf_range(0, 2.5)), 1.0)
			_shrub(root, rng, Vector2(x + rng.randf_range(-2, 2), hh + 5.0 + rng.randf_range(0, 2)), 0.8)
		x += rng.randf_range(3.5, 5.0)
	# Taverne de plage.
	var tav := Vector2(-27.0, hh + 4.4)
	_on(root, "q:Environment_House3", tav + Vector2(0, 1.0), 0.6, 0.0)
	_pirate(root, "q:Characters_Captain_Barbarossa", tav + Vector2(3.6, 0.4), 0.85, -0.4, "Idle")
	_on(root, "q:Prop_Barrel", tav + Vector2(2.2, -0.9), 0.7, 0.3)
	_on(root, "q:Prop_Barrel", tav + Vector2(2.9, -0.2), 0.7, 1.3)
	_on(root, "crate-bottles", tav + Vector2(-1.9, -0.4), 0.7, 0.5)
	_on(root, "bottle-large", tav + Vector2(1.6, -1.6), 0.8, 0.0)
	# Navire pirate mis au sec, couché sur le flanc.
	var careen := _on(root, "q:Ship_Large", Vector2(22.0, hh + 3.8), 0.32, 0.15, -0.3)
	careen.rotation.x = 0.28
	_pirate(root, "q:Characters_Henry", Vector2(17.5, hh + 2.6), 0.85, 0.5, "Idle")
	# Chasse au trésor : trou, pelle, coffre, drapeau.
	var dig := Vector2(12.0, hh + 2.6)
	_on(root, "hole", dig, 0.6, 0.0)
	_on(root, "q:Prop_Chest_Gold", dig + Vector2(1.4, 0.2), 0.55, 0.6)
	var shovel := _on(root, "tool-shovel", dig + Vector2(-1.0, -0.3), 0.6, 0.4)
	shovel.rotation.z = 0.5
	_on(root, "flag-pirate", dig + Vector2(0.3, 1.2), 0.6, 0.0)
	_pirate(root, "q:Characters_Anne", dig + Vector2(-2.0, 0.4), 0.85, 0.3, "Idle")
	# Squelette de baleine et crâne de rocher : le coin qui fait peur aux enfants.
	_on(root, "q:Environment_LargeBones", Vector2(-18.5, hh + 4.4), 0.55, 0.7, -0.1)
	_pirate(root, "q:Characters_Skeleton", Vector2(-15.4, hh + 2.8), 0.8, -0.3, "Idle")
	_on(root, "q:Environment_Skulls", Vector2(29.5, hh + 4.0), 0.5, -0.4, -0.2)
	# Barques échouées.
	_on(root, "boat-row-small", Vector2(-10, hh + 1.8), 0.7, 0.4)
	_on(root, "boat-row-large", Vector2(-30, hh + 2.2), 0.6, -0.5)
	# Le canard géant du port : la mascotte du bassin.
	_duck(root, Vector2(5.0, hh + 2.6), 1.1, ArenaTerrain.height(arena, Vector2(5.0, hh + 2.6)))

	# Au-delà du terrain modelé : un sol simple, pour les écrans très hauts ou très larges.
	var far_grass := ArenaTerrain.GRASS_DARK.darkened(0.12)
	_slab(root, Rect2(-hw - 60.0, hh + 14.5, arena.size.x + 120.0, 60.0), 0.75, far_grass, far_grass)
	_slab(root, Rect2(-hw - 60.0, -hh, 46.5, arena.size.y + 15.0), 1.9, far_grass, far_grass)
	_slab(root, Rect2(hw + 13.5, -hh, 46.5, arena.size.y + 15.0), 1.9, far_grass, far_grass)
	# Est et ouest : falaises herbeuses, gros rochers, palmiers.
	for side in [-1.0, 1.0]:
		var y := -hh + 1.5
		while y <= hh - 1.5:
			_cliff(root, rng, Vector2(side * (hw + 2.4 + rng.randf_range(0.0, 0.8)), y), rng.randf_range(1.5, 1.9))
			y += rng.randf_range(3.2, 4.2)
		# Buissons épars : l'herbe n'est plus un aplat.
		for k in 14:
			_shrub(root, rng, Vector2(side * (hw + 5.0 + rng.randf_range(0, 7)), rng.randf_range(-hh + 1, hh + 4)), rng.randf_range(0.5, 0.9))
		for k in 6:
			var p := Vector2(side * (hw + 4.0 + rng.randf_range(0, 6)), rng.randf_range(-hh + 2, hh - 2))
			if rng.randf() < 0.5:
				_shrub(root, rng, p, rng.randf_range(0.8, 1.1))
			_tree(root, rng, p + Vector2(0.8, 0.4), rng.randf_range(0.9, 1.1))


# --- Baie du Kraken ----------------------------------------------------------

## Côtes de la baie : falaises mauves au nord, à l'est et à l'ouest, plage au sud ;
## de grands tentacules sortent de la terre tout autour, comme si le kraken enlaçait la baie.
static func _build_kraken_land(root: Node3D, arena: ArenaDef, rng: RandomNumberGenerator) -> void:
	var hw := arena.size.x * 0.5
	var hh := arena.size.y * 0.5
	var far_grass := ArenaTerrain.GRASS_DARK.darkened(0.12)
	_slab(root, Rect2(-hw - 60.0, hh + 14.5, arena.size.x + 120.0, 60.0), 0.75, far_grass, far_grass)
	_slab(root, Rect2(-hw - 60.0, -hh - 60.0, arena.size.x + 120.0, 61.0), 3.0, far_grass, far_grass)
	_slab(root, Rect2(-hw - 60.0, -hh, 46.5, arena.size.y + 15.0), 3.0, far_grass, far_grass)
	_slab(root, Rect2(hw + 13.5, -hh, 46.5, arena.size.y + 15.0), 3.0, far_grass, far_grass)
	# Falaises au nord.
	var x := -hw - 4.0
	while x <= hw + 4.0:
		_cliff(root, rng, Vector2(x, -hh - 2.2 - rng.randf_range(0.0, 1.0)), rng.randf_range(1.7, 2.3))
		if rng.randf() < 0.6:
			_tree(root, rng, Vector2(x + rng.randf_range(-1, 1), -hh - 6.0 - rng.randf_range(0, 4)), rng.randf_range(0.9, 1.15))
		_shrub(root, rng, Vector2(x + rng.randf_range(-2, 2), -hh - 5.0 - rng.randf_range(0, 6)), rng.randf_range(0.6, 1.0))
		x += rng.randf_range(3.4, 4.4)
	# Falaises à l'est et à l'ouest.
	for side in [-1.0, 1.0]:
		var y := -hh + 2.0
		while y <= hh - 1.0:
			_cliff(root, rng, Vector2(side * (hw + 2.4 + rng.randf_range(0.0, 0.8)), y), rng.randf_range(1.6, 2.1))
			y += rng.randf_range(3.2, 4.2)
		for k in 16:
			var p := Vector2(side * (hw + 5.0 + rng.randf_range(0, 7)), rng.randf_range(-hh + 1, hh + 4))
			_shrub(root, rng, p, rng.randf_range(0.5, 0.9))
			if k % 2 == 0:
				_tree(root, rng, p + Vector2(0.8, 0.4), rng.randf_range(0.9, 1.1))
	# Plage du sud : palmiers, buissons, barques tirées au sec.
	x = -hw - 6.0
	while x <= hw + 6.0:
		_tree(root, rng, Vector2(x + rng.randf_range(-1, 1), hh + 6.0 + rng.randf_range(0, 3.0)), rng.randf_range(0.95, 1.15))
		_shrub(root, rng, Vector2(x + rng.randf_range(-2, 2), hh + 4.5 + rng.randf_range(0, 2)), rng.randf_range(0.6, 0.9))
		x += rng.randf_range(3.5, 5.0)
	_on(root, "boat-row-small", Vector2(-18, hh + 2.0), 0.8, 0.4)
	_on(root, "boat-row-large", Vector2(26, hh + 2.4), 0.7, -0.5)
	for p in [Vector2(-16.5, hh + 3.2), Vector2(27.5, hh + 3.8)]:
		_put(root, DioramaModels.barrel(1.0), p, rng.randf() * TAU, ArenaTerrain.height(arena, p))
	# Grands tentacules qui sortent de la terre au nord et sur les côtés (loin du jeu).
	# Pas au Lagon des Marées : il n'y a pas de kraken.
	var giants: Array = [] if arena.theme != "kraken" else [Vector3(-34.0, -hh - 8.0, 1.0), Vector3(-6.0, -hh - 10.0, -1.0), Vector3(30.0, -hh - 7.5, 1.0),
			Vector3(-hw - 9.0, -4.0, -1.0), Vector3(hw + 9.0, 8.0, 1.0)]
	for g in giants:
		var sw := Sway.new()
		sw.amount = 0.05
		sw.speed = 0.5
		sw.phase = rng.randf() * TAU
		sw.position = Vector3(g.x, ArenaTerrain.height(arena, Vector2(g.x, g.y)) - 0.5, g.y)
		sw.rotation.y = rng.randf() * TAU
		root.add_child(sw)
		var t := DioramaModels.tentacle(4.8, g.z)
		t.scale = Vector3.ONE * 2.6
		sw.add_child(t)


## Bras du kraken : arches de la tête au premier pied, puis au second, et la pointe
## qui se dresse en spirale au bout.
static func _build_kraken(root: Node3D, arena: ArenaDef, rng: RandomNumberGenerator) -> void:
	for arm in arena.arms:
		var n := arm.size()
		for k in range(1, n):
			var a := Vector3(arm[k - 1].x, 1.2 if k == 1 else -0.2, arm[k - 1].y)
			var b := Vector3(arm[k].x, -0.2, arm[k].y)
			var h := 3.6 if k == 1 else 2.7
			var r0 := 0.95 if k == 1 else 0.72
			var r1 := 0.75 if k == 1 else 0.52
			root.add_child(DioramaModels.tentacle_arch(a, b, h, r0, r1))
		var tip := arm[n - 1]
		var sw := Sway.new()
		sw.amount = 0.09
		sw.speed = 0.8
		sw.phase = rng.randf() * TAU
		sw.position = Vector3(tip.x, -0.3, tip.y)
		sw.rotation.y = atan2(-(tip - arm[n - 2]).y, (tip - arm[n - 2]).x)
		root.add_child(sw)
		var t := DioramaModels.tentacle(3.0, 1.0)
		t.scale = Vector3.ONE * 1.7
		sw.add_child(t)


static func _build_rect(root: Node3D, r: Rect2, kind: String) -> void:
	var c := r.get_center()
	match kind:
		"ponton_bois":
			# Ponton sur pilotis : des plates-formes de 2 × 2 qui couvrent le rectangle.
			# Les planches courent en travers du ponton (dans sa longueur la plus courte).
			var long_y := r.size.y >= r.size.x
			var sz := Vector2(r.size.y, r.size.x) if long_y else r.size
			_put(root, DioramaModels.dock(sz, 3), c, PI * 0.5 if long_y else 0.0, 0.0)
		_:
			# Jetée du fort, avec au bout la statue du Capitaine (bien trop fier de lui).
			_slab(root, r, 0.9, PAVING_SIDE, PAVING)
			var tip := Vector2(c.x, r.end.y - 1.7 if r.position.y < 0 else r.position.y + 1.7)
			_captain_statue(root, tip, 0.95)
			_put(root, DioramaModels.barrel(0.9), Vector2(c.x - 1.1, c.y - 1.2), 0.5, 0.9)


static func _build_rock(root: Node3D, arena: ArenaDef, i: int, rng: RandomNumberGenerator) -> void:
	var rock := arena.rocks[i]
	var p := Vector2(rock.x, rock.y)
	var r := rock.z
	var kind := arena.rock_kinds[i]
	var hw := arena.size.x * 0.5
	match kind:
		"ilot", "ilot_tour":
			for k in 3:
				_shrub(root, rng, p + Vector2(rng.randf_range(-r, r), rng.randf_range(-r, r)) * 0.45, 0.55)
			if kind == "ilot_tour":
				var t := _put(root, DioramaModels.tower(), p, rng.randf() * TAU, ArenaTerrain.height(arena, p) - 0.1)
				t.scale = Vector3.ONE * 0.8
				_on(root, "flag-pirate-high", p + Vector2(1.3, 0.6), 0.6, 0.0, 0.0)
			elif r > 2.5:
				_tree(root, rng, p + Vector2(rng.randf_range(-0.6, 0.6), rng.randf_range(-0.6, 0.6)), 0.95)
				_on(root, "q:Prop_Chest_Closed", p + Vector2(0.9, 0.9), 0.45, rng.randf() * TAU, 0.0)
			else:
				_put(root, DioramaModels.rock_cluster(r * 0.62, 100 + i, true), p, rng.randf() * TAU, ArenaTerrain.height(arena, p))
		"recif" when arena.theme in ["kraken", "maree"]:
			_cliff(root, rng, p, r * 0.95)
		"recif":
			_put(root, DioramaModels.rock_cluster(r * 0.95, 200 + i), p, rng.randf() * TAU, 0.0)
		"falaise":
			_put(root, DioramaModels.rock_cluster(r * 0.95, 300 + i, true), p, rng.randf() * TAU, 0.0)
		"tete":
			if p == Vector2.ZERO:
				_put(root, DioramaModels.kraken_head(), p, 0.0, 0.0)
		"pied":
			pass
		"ventouse":
			_put(root, DioramaModels.sucker_reef(r, 400 + i), p, rng.randf() * TAU, 0.0)
		"cote" when arena.theme in ["kraken", "maree"]:
			if p.y > 0.0 and absf(p.x) < hw - 0.1:
				_tree(root, rng, p + Vector2(0.0, 1.0), 1.0)
				_shrub(root, rng, p + Vector2(1.2, 0.4), 0.8)
			else:
				_cliff(root, rng, p, r * 0.75)
		"cote":
			if absf(p.x) >= hw - 0.1:
				# Est et ouest : avancée rocheuse de la falaise.
				_cliff(root, rng, p, r * 0.9)
			elif p.y > 0.0:
				# Sud : dune de sable avec un palmier.
				_tree(root, rng, p + Vector2(0.0, 0.6), 0.9)
			else:
				# Nord : bastion du fort, avec son canon.
				_mound(root, p, r, PAVING_SIDE, 0.9, PAVING)
				_put(root, DioramaModels.cannon(1.2), p, -PI * 0.5, 0.9)
				Kenney.place(root, "flag-pirate", p + Vector2(0.9, -0.6), 0.6, 0.0, 0.9)
		"epave":
			# L'épave couvre ce disque et sa poupe (le disque « epave_poupe » le plus proche).
			var stern := p
			var best := INF
			for j in arena.rocks.size():
				if arena.rock_kinds[j] == "epave_poupe":
					var q := Vector2(arena.rocks[j].x, arena.rocks[j].y)
					if q.distance_to(p) < best:
						best = q.distance_to(p)
						stern = q
			var axis := (stern - p).normalized()
			var mid := p.lerp(stern, 0.45)
			# Épave faite maison, enserrée par le kraken qui l'a coulée. Proue vers l'avant.
			var w := _put(root, DioramaModels.wreck(), mid, atan2(-(p - stern).y, (p - stern).x), 0.0)
			w.scale = Vector3.ONE * clampf((stern.distance_to(p) + r * 1.6) / 4.2, 0.7, 1.4)
		_:
			pass


## Palmier fait maison posé sur le terrain.
static func _tree(root: Node3D, rng: RandomNumberGenerator, p: Vector2, s: float) -> void:
	var t := _put(root, DioramaModels.palm(2.6, rng.randi()), p, rng.randf() * TAU, ArenaTerrain.height(_arena, p) - 0.05)
	t.scale = Vector3.ONE * s


## Buisson fait maison posé sur le terrain.
static func _shrub(root: Node3D, rng: RandomNumberGenerator, p: Vector2, s: float) -> void:
	_put(root, DioramaModels.bush(s, rng.randi()), p, rng.randf() * TAU, ArenaTerrain.height(_arena, p))


## Bloc de falaise fait maison : rochers chauds coiffés d'herbe.
static func _cliff(root: Node3D, rng: RandomNumberGenerator, p: Vector2, r: float) -> void:
	var stone := ArenaTerrain.KRAKEN_ROCK if _arena.theme in ["kraken", "maree"] else CLIFF
	_put(root, DioramaModels.rock_cluster(r, rng.randi(), false, ArenaTerrain.GRASS_DARK, stone), p, rng.randf() * TAU, ArenaTerrain.height(_arena, p) - 0.3)


## Pose un modèle fait maison : position au sol, rotation autour de la verticale.
static func _put(root: Node3D, node: Node3D, p: Vector2, rot: float, y: float) -> Node3D:
	node.position = Vector3(p.x, y, p.y)
	node.rotation.y = rot
	root.add_child(node)
	return node


## Un personnage animé du Pirate Kit, posé au sol, qui joue son animation en boucle.
static func _pirate(root: Node3D, model: String, p: Vector2, sc: float, rot: float, anim: String) -> Node3D:
	var n := _on(root, model, p, sc, rot)
	var players := n.find_children("*", "AnimationPlayer", true, false)
	if players.size() > 0:
		var ap := players[0] as AnimationPlayer
		if ap.has_animation(anim):
			ap.get_animation(anim).loop_mode = Animation.LOOP_LINEAR
			ap.play(anim)
			ap.seek(randf() * 2.0, true)
	return n


# --- Personnages en pierre et en plastique ----------------------------------

## Statue du Capitaine : un pirate en pierre, sabre levé, bien trop fier de lui.
static func _captain_statue(root: Node3D, p: Vector2, s: float) -> void:
	var stone := Palette.mat(Color("a0875a"), 0.45)
	var dark := Palette.mat(Color("3a3530"))
	var n := Node3D.new()
	n.position = Vector3(p.x, 0.9, p.y)
	n.scale = Vector3.ONE * s
	root.add_child(n)
	_prim(n, _cyl(0.75, 0.85, 0.5), Vector3(0, 0.25, 0), stone)
	_prim(n, _cyl(0.38, 0.5, 1.1), Vector3(0, 1.05, 0), stone)
	_prim(n, _sph(0.62), Vector3(0, 1.32, 0.12), stone, Vector3(1, 0.8, 1))
	_prim(n, _sph(0.36), Vector3(0, 1.85, 0), stone)
	_prim(n, _cyl(0.55, 0.55, 0.08), Vector3(0, 2.1, 0), dark)
	_prim(n, _cyl(0.28, 0.4, 0.35), Vector3(0, 2.3, 0), dark)
	_prim(n, _sph(0.1), Vector3(0.14, 1.9, 0.33), dark)
	var arm := _prim(n, _cyl(0.1, 0.12, 0.8), Vector3(0.45, 1.75, 0), stone)
	arm.rotation.z = -0.9
	var sword := _prim(n, BoxMesh.new(), Vector3(0.9, 2.35, 0), Palette.mat(Color("d8d8d8"), 0.3), Vector3(0.08, 0.9, 0.04))
	sword.rotation.z = -0.35


## Le canard géant du port, en plastique jaune, avec un chapeau de pirate.
static func _duck(root: Node3D, p: Vector2, s: float, ground: float = 0.0) -> void:
	var yellow := Palette.mat(Color("ffd23f"), 0.35)
	var orange := Palette.mat(Color("ff8a1f"), 0.4)
	var black := Palette.mat(Color("202020"), 0.5)
	var n := Node3D.new()
	n.position = Vector3(p.x, ground - 0.1, p.y)
	n.scale = Vector3.ONE * s
	n.rotation.y = 0.5
	root.add_child(n)
	_prim(n, _sph(1.0), Vector3(0, 0.75, 0), yellow, Vector3(1.35, 0.85, 1.0))
	_prim(n, _sph(0.4), Vector3(-1.25, 1.05, 0), yellow, Vector3(1.2, 0.8, 0.9))
	_prim(n, _sph(0.62), Vector3(0.75, 1.75, 0), yellow)
	_prim(n, _sph(0.3), Vector3(1.35, 1.62, 0), orange, Vector3(1.3, 0.45, 1.1))
	_prim(n, _sph(0.09), Vector3(1.15, 1.95, 0.32), black)
	_prim(n, _cyl(0.32, 0.32, 0.06), Vector3(1.1, 1.92, -0.3), black)
	_prim(n, _cyl(0.7, 0.7, 0.06), Vector3(0.75, 2.3, 0), black)
	_prim(n, _cyl(0.35, 0.5, 0.4), Vector3(0.75, 2.5, 0), black)
	_prim(n, _sph(0.1), Vector3(0.75, 2.55, 0.48), Palette.mat(Color.WHITE))


static func _prim(parent: Node3D, mesh: Mesh, pos: Vector3, m: Material, sc: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	mi.position = pos
	mi.scale = sc
	parent.add_child(mi)
	return mi


static func _sph(r: float) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = r
	m.height = r * 2.0
	m.radial_segments = 16
	m.rings = 8
	return m


static func _cyl(top: float, bottom: float, h: float) -> CylinderMesh:
	var m := CylinderMesh.new()
	m.top_radius = top
	m.bottom_radius = bottom
	m.height = h
	m.radial_segments = 16
	return m


# --- Formes simples ----------------------------------------------------------

static func _slab(root: Node3D, r: Rect2, height: float, side: Color, top: Color) -> void:
	var c := r.get_center()
	var body := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(r.size.x, height + 1.0, r.size.y)
	body.mesh = bm
	body.material_override = Palette.mat(side)
	body.position = Vector3(c.x, (height - 1.0) * 0.5, c.y)
	root.add_child(body)
	var cap := MeshInstance3D.new()
	var cm := BoxMesh.new()
	cm.size = Vector3(r.size.x - 0.2, 0.1, r.size.y - 0.2)
	cap.mesh = cm
	cap.material_override = Palette.mat(top)
	cap.position = Vector3(c.x, height + 0.01, c.y)
	root.add_child(cap)


static func _mound(root: Node3D, p: Vector2, r: float, col: Color, height: float, top: Color = Color(0, 0, 0, 0)) -> void:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.bottom_radius = r + 0.15
	cm.top_radius = maxf(0.2, r - 0.35)
	cm.height = height + 0.6
	cm.radial_segments = 20
	mi.mesh = cm
	mi.material_override = Palette.mat(col)
	mi.position = Vector3(p.x, (height - 0.6) * 0.5, p.y)
	root.add_child(mi)
	if top.a > 0.0:
		var cap := MeshInstance3D.new()
		var tm := CylinderMesh.new()
		tm.top_radius = maxf(0.2, r - 0.45)
		tm.bottom_radius = tm.top_radius
		tm.height = 0.05
		tm.radial_segments = 20
		cap.mesh = tm
		cap.material_override = Palette.mat(top)
		cap.position = Vector3(p.x, height + 0.02, p.y)
		root.add_child(cap)


# --- Écume des côtes ---------------------------------------------------------

## Carte de distance à la côte la plus proche (0 = rivage, 1 = SHORE_RANGE ou plus),
## utilisée par l'eau pour l'écume et les hauts-fonds. Renvoie [texture, rectangle couvert].
static func shore_field(arena: ArenaDef) -> Array:
	var half := arena.size * 0.5
	var area := Rect2(-half - Vector2(2, 2), arena.size + Vector2(4, 4))
	var w := int(area.size.x * PX_PER_UNIT)
	var h := int(area.size.y * PX_PER_UNIT)
	var img := Image.create(w, h, false, Image.FORMAT_L8)
	for py in h:
		for px in w:
			var p := area.position + Vector2((px + 0.5) / PX_PER_UNIT, (py + 0.5) / PX_PER_UNIT)
			var d := minf(half.x - absf(p.x), half.y - absf(p.y))
			for r in arena.islands:
				var q := Vector2(clampf(p.x, r.position.x, r.end.x), clampf(p.y, r.position.y, r.end.y))
				d = minf(d, p.distance_to(q))
			for rock in arena.rocks:
				d = minf(d, p.distance_to(Vector2(rock.x, rock.y)) - rock.z)
			var v := clampf(d / SHORE_RANGE, 0.0, 1.0)
			img.set_pixel(px, py, Color(v, v, v))
	return [ImageTexture.create_from_image(img), area]
