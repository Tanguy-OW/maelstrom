class_name Geom
extends RefCounted
## Petites fonctions de géométrie plane pour la simulation.


static func closest_on_segment(p: Vector2, a: Vector2, b: Vector2) -> Vector2:
	return a + (b - a) * segment_param(p, a, b)


static func segment_param(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var l2 := ab.length_squared()
	if l2 < 1e-9:
		return 0.0
	return clampf((p - a).dot(ab) / l2, 0.0, 1.0)


## Points les plus proches entre les segments [p1,q1] et [p2,q2].
## Renvoie [point sur le 1er, point sur le 2nd, paramètre s, paramètre t].
static func closest_segments(p1: Vector2, q1: Vector2, p2: Vector2, q2: Vector2) -> Array:
	var d1 := q1 - p1
	var d2 := q2 - p2
	var r := p1 - p2
	var a := d1.dot(d1)
	var e := d2.dot(d2)
	var f := d2.dot(r)
	var s := 0.0
	var t := 0.0
	if a <= 1e-9 and e <= 1e-9:
		return [p1, p2, 0.0, 0.0]
	if a <= 1e-9:
		t = clampf(f / e, 0.0, 1.0)
	else:
		var c := d1.dot(r)
		if e <= 1e-9:
			s = clampf(-c / a, 0.0, 1.0)
		else:
			var b := d1.dot(d2)
			var denom := a * e - b * b
			if absf(denom) > 1e-12:
				s = clampf((b * f - c * e) / denom, 0.0, 1.0)
			t = (b * s + f) / e
			if t < 0.0:
				t = 0.0
				s = clampf(-c / a, 0.0, 1.0)
			elif t > 1.0:
				t = 1.0
				s = clampf((b - c) / a, 0.0, 1.0)
	return [p1 + d1 * s, p2 + d2 * t, s, t]


## Déplacement qui sort un cercle d'un rectangle plein (zéro s'il n'y a pas de contact).
static func circle_out_of_rect(c: Vector2, r: float, rect: Rect2) -> Vector2:
	var closest := Vector2(clampf(c.x, rect.position.x, rect.end.x), clampf(c.y, rect.position.y, rect.end.y))
	var d := c - closest
	var dist2 := d.length_squared()
	if dist2 > 1e-12:
		if dist2 >= r * r:
			return Vector2.ZERO
		var dist := sqrt(dist2)
		return d / dist * (r - dist)
	# Centre à l'intérieur : on sort par le côté le plus proche.
	var to_left := c.x - rect.position.x
	var to_right := rect.end.x - c.x
	var to_top := c.y - rect.position.y
	var to_bottom := rect.end.y - c.y
	var m := minf(minf(to_left, to_right), minf(to_top, to_bottom))
	if m == to_left:
		return Vector2(-(to_left + r), 0.0)
	if m == to_right:
		return Vector2(to_right + r, 0.0)
	if m == to_top:
		return Vector2(0.0, -(to_top + r))
	return Vector2(0.0, to_bottom + r)


## Déplacement qui ramène un cercle à l'intérieur des limites de l'arène.
static func circle_into_bounds(c: Vector2, r: float, bounds: Rect2) -> Vector2:
	var push := Vector2.ZERO
	if c.x - r < bounds.position.x:
		push.x = bounds.position.x - (c.x - r)
	elif c.x + r > bounds.end.x:
		push.x = bounds.end.x - (c.x + r)
	if c.y - r < bounds.position.y:
		push.y = bounds.position.y - (c.y - r)
	elif c.y + r > bounds.end.y:
		push.y = bounds.end.y - (c.y + r)
	return push


## Premier instant (0 à 1) où le segment [a,b] entre dans le rectangle, ou -1.
static func segment_rect_t(a: Vector2, b: Vector2, rect: Rect2) -> float:
	var d := b - a
	var t0 := 0.0
	var t1 := 1.0
	var p: Array[float] = [-d.x, d.x, -d.y, d.y]
	var q: Array[float] = [a.x - rect.position.x, rect.end.x - a.x, a.y - rect.position.y, rect.end.y - a.y]
	for i in 4:
		if absf(p[i]) < 1e-12:
			if q[i] < 0.0:
				return -1.0
		else:
			var t := q[i] / p[i]
			if p[i] < 0.0:
				if t > t1:
					return -1.0
				if t > t0:
					t0 = t
			else:
				if t < t0:
					return -1.0
				if t < t1:
					t1 = t
	return t0


## Déplacement qui sort un cercle (c, r) d'un disque plein (centre, rayon).
static func circle_out_of_circle(c: Vector2, r: float, center: Vector2, radius: float) -> Vector2:
	var d := c - center
	var dist := d.length()
	var min_d := r + radius
	if dist >= min_d:
		return Vector2.ZERO
	if dist < 1e-6:
		return Vector2(min_d, 0.0)
	return d / dist * (min_d - dist)


## Premier instant (0 à 1) où le segment [a,b] touche le disque, ou -1.
static func segment_circle_t(a: Vector2, b: Vector2, center: Vector2, radius: float) -> float:
	var d := b - a
	var f := a - center
	var c := f.dot(f) - radius * radius
	if c <= 0.0:
		return 0.0
	var aa := d.dot(d)
	if aa < 1e-12:
		return -1.0
	var bb := 2.0 * f.dot(d)
	var disc := bb * bb - 4.0 * aa * c
	if disc < 0.0:
		return -1.0
	var t := (-bb - sqrt(disc)) / (2.0 * aa)
	return t if t >= 0.0 and t <= 1.0 else -1.0
