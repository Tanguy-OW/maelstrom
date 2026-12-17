class_name PlayerCard
extends Control
## Cartouche compact d'un joueur, entièrement dessiné : médaillon à sa couleur et à son
## symbole, nom, coque en segments, deux canons qui se remplissent, et les trois places
## d'armes (arrière rouge, flancs jaune, avant bleu) avec leurs munitions.
## Pas de texte de debug : on lit l'état d'un coup d'œil.

const W := 300.0
const H := 84.0
const CREAM := Color("f6ecd2")
const INK := Color("1d2430")

var slot: int = 0
var portrait: Texture2D
var joined: bool = false
var device_note: String = ""
var hull: float = 1.0
var left_ready: float = 1.0
var right_ready: float = 1.0
var alive: bool = true
var respawn_in: int = 0
## Les trois places d'armes ("" = vide), la part de munitions qui reste (0..1),
## et l'arme tenue en action à cet instant.
var rear: String = ""
var main: String = ""
var front: String = ""
var rear_left: float = 0.0
var main_left: float = 0.0
var front_left: float = 0.0
var rear_on: bool = false
var front_on: bool = false
var hooked: bool = false
## Naufrages infligés dans la manche (-1 = pas de manche).
var score: int = -1
var _time: float = 0.0
var _font: Font


func _init(p_slot: int) -> void:
	slot = p_slot
	custom_minimum_size = Vector2(W, H)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	_font = get_theme_default_font()


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var col := Palette.color(slot)
	var a := 1.0 if joined else 0.55
	# Fond : planche sombre arrondie, liseré à la couleur du joueur.
	var body := Rect2(30, 10, W - 34, H - 16)
	draw_style_box(_box(Color(0.07, 0.1, 0.14, 0.88 * a), col if joined else Color(col, 0.5), 3, 16), body)
	# Médaillon : disque à la couleur du joueur, symbole crème au centre.
	var c := Vector2(38, H * 0.5)
	draw_circle(c, 34, Color(INK, a))
	draw_circle(c, 30, Color(col, a))
	draw_circle(c, 26, Color(CREAM.darkened(0.15), a))
	if portrait != null:
		draw_texture_rect(portrait, Rect2(c - Vector2(30, 32), Vector2(60, 60)), false, Color(1, 1, 1, a))
	else:
		_symbol(c, 15.0, Color(CREAM, a))
	draw_arc(c, 30, 0, TAU, 40, Color(col, a), 4.0)
	# Pastille du symbole, pour les daltoniens.
	var b := c + Vector2(22, 22)
	draw_circle(b, 11, Color(INK, a))
	draw_circle(b, 9, Color(col, a))
	_symbol_at(b, 6.0, Color(CREAM, a))
	var x0 := 80.0
	_text(Palette.name_of(slot) + device_note, Vector2(x0, 32), 19, Color(col.lightened(0.3), a))
	if joined and score >= 0:
		# Pastille dorée : naufrages infligés dans la manche.
		var sc := Vector2(62, 18)
		draw_circle(sc, 13, Color(INK, 0.9))
		draw_circle(sc, 11, Color("e8b84a"))
		var st := str(score)
		draw_string(_font, sc + Vector2(-5.5 * st.length(), 6), st, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, INK)
	if not joined:
		_text("A ou Entrée pour jouer", Vector2(x0, 58), 15, Color(CREAM, 0.8))
		return
	if not alive:
		var pulse := 0.75 + 0.25 * sin(_time * 6.0)
		_text("COULÉ !  retour dans %d" % respawn_in, Vector2(x0, 58), 16, Color(1.0, 0.75, 0.4, pulse))
		return
	# Coque : cinq segments, qui virent à l'orange puis au rouge.
	var segs := 5
	var seg_w := 22.0
	var hull_col := col
	if hull < 0.3:
		hull_col = Color("ff5a3c").lerp(Color.WHITE, 0.3 * (0.5 + 0.5 * sin(_time * 10.0)))
	for i in segs:
		var fill := clampf(hull * segs - i, 0.0, 1.0)
		var r := Rect2(x0 + i * (seg_w + 3), 44, seg_w, 12)
		draw_rect(r, Color(1, 1, 1, 0.12))
		if fill > 0.0:
			draw_rect(Rect2(r.position, Vector2(seg_w * fill, 12)), hull_col)
	# Deux canons (gauche, droite) qui se remplissent pendant la recharge,
	# teintés de jaune quand on a une arme de flanc.
	var tint := Color(0, 0, 0, 0)
	if main == "flammes":
		tint = Color("f08a3a")
	_cannon(Vector2(x0 + 4, 64), 1.0 if main == "flammes" else left_ready, true, tint)
	_cannon(Vector2(x0 + 56, 64), 1.0 if main == "flammes" else right_ready, false, tint)
	# Les trois places : arrière, flancs, avant.
	_slot(Vector2(x0 + 122, 62), "arriere", rear, rear_left, rear_on)
	_slot(Vector2(x0 + 158, 62), "flancs", main, main_left, false)
	_slot(Vector2(x0 + 194, 62), "avant", front, front_left, front_on or hooked)


const SLOT_COLORS := {"arriere": Color("d6382c"), "flancs": Color("f2b705"), "avant": Color("2a7fd4")}


## Une place d'arme : case à la couleur de la caisse, symbole de l'arme, jauge de munitions.
func _slot(c: Vector2, place: String, weapon: String, left: float, on: bool) -> void:
	var col: Color = SLOT_COLORS[place]
	var r := Rect2(c - Vector2(15, 15), Vector2(30, 30))
	if weapon == "":
		draw_style_box(_box(Color(col, 0.12), Color(col, 0.45), 2, 6), r)
		return
	var bg := col.darkened(0.35)
	if on:
		bg = col.lerp(Color.WHITE, 0.25 + 0.2 * sin(_time * 12.0))
	draw_style_box(_box(bg, col.lightened(0.2), 2, 6), r)
	WeaponIcons.draw(self, weapon, c, 10.0, CREAM)
	# Munitions : une barre sous la case, qui se vide.
	draw_rect(Rect2(r.position.x, r.end.y + 3, 30, 4), Color(1, 1, 1, 0.15))
	draw_rect(Rect2(r.position.x, r.end.y + 3, 30 * clampf(left, 0.0, 1.0), 4), col.lightened(0.3))

func _cannon(p: Vector2, ready: float, faces_left: bool, tint := Color(0, 0, 0, 0)) -> void:
	var full := ready >= 1.0
	var base := Color(1, 1, 1, 0.18)
	var lit := CREAM if full else Color(CREAM, 0.55)
	if full:
		lit = lit.lerp(Color("ffd27a"), 0.5 + 0.5 * sin(_time * 6.0))
	if tint.a > 0.0:
		lit = tint.lerp(Color("ffd27a"), 0.5 + 0.5 * sin(_time * 14.0))
	var dir := -1.0 if faces_left else 1.0
	var barrel := Rect2(p.x + (0.0 if faces_left else 10.0), p.y - 5, 30, 10)
	draw_rect(barrel, base)
	var fw := 30.0 * clampf(ready, 0.0, 1.0)
	var fx := barrel.position.x + (barrel.size.x - fw if faces_left else 0.0)
	draw_rect(Rect2(fx, barrel.position.y, fw, 10), lit)
	var wheel := Vector2(p.x + (26.0 if faces_left else 14.0), p.y + 6)
	draw_circle(wheel, 6.0, Color(INK, 1.0))
	draw_circle(wheel, 4.5, lit if full else base)
	# Bouche du canon, côté du tir.
	var mouth_x := barrel.position.x if faces_left else barrel.end.x
	draw_rect(Rect2(mouth_x - 2 + dir * 0.0, p.y - 7, 4, 14), lit if full else base)


func _symbol(c: Vector2, r: float, col: Color) -> void:
	_symbol_at(c, r, col)


func _symbol_at(c: Vector2, r: float, col: Color) -> void:
	match slot:
		0:
			draw_circle(c, r * 0.75, col)
		1:
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -r), c + Vector2(r * 0.9, r * 0.7), c + Vector2(-r * 0.9, r * 0.7)]), col)
		2:
			draw_rect(Rect2(c - Vector2(r, r) * 0.7, Vector2(r, r) * 1.4), col)
		_:
			draw_arc(c, r * 0.65, 0, TAU, 24, col, maxf(2.0, r * 0.33))


func _text(t: String, p: Vector2, size: int, col: Color) -> void:
	draw_string(_font, p + Vector2(1, 2), t, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(0, 0, 0, 0.5 * col.a))
	draw_string(_font, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


func _box(bg: Color, border: Color, bw: int, radius: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	return sb
