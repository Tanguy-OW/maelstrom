class_name BotNav
extends RefCounted
## Carte des chemins d'une arène, pour les bots : un quadrillage de points d'eau libre,
## reliés quand on passe de l'un à l'autre sans toucher d'obstacle. On cherche le plus
## court chemin, puis on vise le point le plus lointain du chemin qu'on voit déjà.
## Calculée une fois par arène.

const STEP := 4.0

static var _cache: Dictionary = {}

var points: Array[Vector2] = []
var links: Array[PackedInt32Array] = []
var _arena: ArenaDef
var _all_rocks: Array[Vector3] = []
var _pad: float = 1.4


static func of(arena: ArenaDef, cfg: GameConfig, low_tide: bool = false) -> BotNav:
	var key := arena.name + ("|basse" if low_tide and not arena.shoals.is_empty() else "")
	if not _cache.has(key):
		var n := BotNav.new()
		n._build(arena, cfg, low_tide)
		_cache[key] = n
	return _cache[key]


## La carte des chemins qui vaut maintenant : au Lagon des Marées, celle de la mer basse
## dès l'alerte (les bancs vont sortir), celle de la mer haute sinon.
static func for_sim(sim: Simulation) -> BotNav:
	return of(sim.arena, sim.cfg, sim.tide_phase in ["alerte", "descend", "basse"])


func _build(arena: ArenaDef, cfg: GameConfig, low_tide: bool = false) -> void:
	_arena = arena
	_all_rocks = arena.rocks.duplicate()
	if low_tide:
		_all_rocks.append_array(arena.shoals)
	_pad = cfg.ship_radius + 0.7
	var half := arena.size * 0.5 - Vector2(2.0, 2.0)
	var index := {}
	var nx := int(half.x * 2.0 / STEP)
	var ny := int(half.y * 2.0 / STEP)
	for i in nx + 1:
		for j in ny + 1:
			var p := Vector2(-half.x + i * STEP, -half.y + j * STEP)
			if _free_point(p):
				index[Vector2i(i, j)] = points.size()
				points.append(p)
	links.resize(points.size())
	for key: Vector2i in index:
		var a: int = index[key]
		var l := PackedInt32Array()
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1)]:
			var k: Vector2i = key + d
			if index.has(k) and clear(points[a], points[index[k]]):
				l.append(index[k])
		links[a] = l


## Les rochers, plus les bancs de sable : la marée change, les trajets restent sûrs.
func _rocks() -> Array[Vector3]:
	return _all_rocks


func _free_point(p: Vector2) -> bool:
	for r in _rocks():
		if p.distance_to(Vector2(r.x, r.y)) < r.z + _pad:
			return false
	for rect in _arena.islands:
		if rect.grow(_pad).has_point(p):
			return false
	return true


func clear(a: Vector2, b: Vector2, closed: Array[Rect2] = []) -> bool:
	for rect in closed:
		var t := Geom.segment_rect_t(a, b, rect.grow(_pad - 0.3))
		if t >= 0.0 and t <= 1.0:
			return false
	for r in _rocks():
		var t := Geom.segment_circle_t(a, b, Vector2(r.x, r.y), r.z + _pad - 0.3)
		if t >= 0.0 and t <= 1.0:
			return false
	for rect in _arena.islands:
		var t := Geom.segment_rect_t(a, b, rect.grow(_pad - 0.3))
		if t >= 0.0 and t <= 1.0:
			return false
	return true


## Le prochain point à viser pour aller de « from » à « goal ».
## « closed » : obstacles du moment (ponts-levis baissés), qui coupent certains liens.
func next_point(from: Vector2, goal: Vector2, closed: Array[Rect2] = []) -> Vector2:
	if clear(from, goal, closed):
		return goal
	var start := _nearest_visible(from, closed)
	var end := _nearest_visible(goal, closed)
	if start < 0 or end < 0:
		return goal
	# Dijkstra sur une centaine de points : c'est immédiat.
	var dist := {start: 0.0}
	var prev := {}
	var open: Array[int] = [start]
	while not open.is_empty():
		var best := 0
		for k in open.size():
			if dist[open[k]] < dist[open[best]]:
				best = k
		var u: int = open[best]
		open.remove_at(best)
		if u == end:
			break
		for v in links[u]:
			if not closed.is_empty() and not clear(points[u], points[v], closed):
				continue
			var nd: float = dist[u] + points[u].distance_to(points[v])
			if not dist.has(v) or nd < dist[v]:
				if not dist.has(v):
					open.append(v)
				dist[v] = nd
				prev[v] = u
	if not dist.has(end):
		return goal
	var path: Array[Vector2] = [goal]
	var cur := end
	path.push_front(points[cur])
	while prev.has(cur):
		cur = prev[cur]
		path.push_front(points[cur])
	# Le point le plus lointain du chemin déjà en vue.
	for k in range(path.size() - 1, -1, -1):
		if clear(from, path[k], closed):
			return path[k]
	return path[0]


func _nearest_visible(p: Vector2, closed: Array[Rect2] = []) -> int:
	var best := -1
	var best_d := INF
	for k in points.size():
		var d := p.distance_squared_to(points[k])
		if d < best_d and d < 100.0 and clear(p, points[k], closed):
			best_d = d
			best = k
	return best
