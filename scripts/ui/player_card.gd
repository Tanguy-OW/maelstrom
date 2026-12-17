class_name PlayerCard
extends Control
## Cartouche compact d'un joueur, entièrement dessiné : médaillon à sa couleur et à son
## symbole, nom, coque en segments, deux canons qui se remplissent, grappin.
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
## Réserve de boulets (0 à ammo_max), grappin (0..1 prêt, accroché), objet gardé et effet en cours.
var ammo: int = 15
var ammo_max: int = 15
var hook_ready: float = 1.0
var hooked: bool = false
var item: String = ""
var item_charges: int = 0
## Naufrages infligés dans la manche (-1 = pas de manche).
var score: int = -1
var effect: String = ""
var effect_left: float = 0.0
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
	# Deux canons (gauche, droite) qui se remplissent pendant la recharge ;
	# éteints quand la réserve ne permet plus une bordée.
	var dry := ammo < 3
	if effect == "flammes":
		_cannon(Vector2(x0 + 4, 64), 1.0, true, Color("f08a3a"))
		_cannon(Vector2(x0 + 56, 64), 1.0, false, Color("f08a3a"))
	else:
		_cannon(Vector2(x0 + 4, 64), 0.0 if dry else left_ready, true)
		_cannon(Vector2(x0 + 56, 64), 0.0 if dry else right_ready, false)
	# Réserve de boulets : une rangée de petits boulets qui se vide.
	for i in ammo_max:
		var bp := Vector2(x0 + 106 + (i % 5) * 8.5, 56 + (i / 5) * 8.5)
		draw_circle(bp, 3.2, Color(CREAM, 0.95) if i < ammo else Color(1, 1, 1, 0.13))
	# Grappin : clair quand il est prêt, doré quand il est accroché.
	var hc := Color("ffd27a") if hooked else (Color(CREAM, 1.0) if hook_ready >= 1.0 else Color(1, 1, 1, 0.12 + 0.3 * hook_ready))
	_hook(Vector2(W - 64, 62), hc)
	# Objet gardé (bouton X) ou effet en cours.
	var shown := effect if effect != "" else item
	if shown != "":
		var ic := Vector2(W - 28, 56)
		var icol: Color = ITEM_COLORS.get(shown, CREAM)
		draw_circle(ic, 14, Color(INK, 0.9))
		draw_circle(ic, 12, icol)
		_item_icon(ic, shown)
		if effect != "":
			draw_arc(ic, 16, -PI * 0.5, -PI * 0.5 + TAU * clampf(effect_left, 0.0, 1.0), 24, CREAM, 3.0)
		else:
			var lbl := "X" if item_charges <= 1 else "X ×%d" % item_charges
			_text(lbl, ic + Vector2(-5, 30), 12, Color(CREAM, 0.7 + 0.3 * sin(_time * 5.0)))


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


func _hook(p: Vector2, c: Color) -> void:
	draw_line(p + Vector2(0, -14), p + Vector2(0, 4), c, 3.0)
	draw_arc(p + Vector2(-6, 4), 6, 0.0, PI, 10, c, 3.0)
	draw_arc(p + Vector2(6, 4), 6, 0.0, PI, 10, c, 3.0)
	draw_circle(p + Vector2(0, -16), 3, c)


const ITEM_COLORS := {
	"flammes": Color("e0602a"),
	"reparation": Color("4f9a58"),
	"vitesse": Color("3f86c9"),
	"bouclier": Color("9fa9b4"),
	"mortier": Color("6f7580"),
	"chaine": Color("b8862f"),
}


func _item_icon(c: Vector2, it: String) -> void:
	match it:
		"flammes":
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -8), c + Vector2(6, 4), c + Vector2(0, 7), c + Vector2(-6, 4)]), CREAM)
		"reparation":
			draw_rect(Rect2(c - Vector2(7, 2.5), Vector2(14, 5)), CREAM)
			draw_rect(Rect2(c - Vector2(2.5, 7), Vector2(5, 14)), CREAM)
		"vitesse":
			for dx in [-4.0, 3.0]:
				draw_polyline(PackedVector2Array([c + Vector2(dx - 3, -6), c + Vector2(dx + 3, 0), c + Vector2(dx - 3, 6)]), CREAM, 2.5)
		"bouclier":
			draw_arc(c, 7, 0, TAU, 20, CREAM, 2.5)
		"mortier":
			draw_circle(c + Vector2(-1, 2), 6, CREAM)
			draw_line(c + Vector2(2, -3), c + Vector2(6, -8), CREAM, 2.0)
		"chaine":
			draw_circle(c + Vector2(-5, 4), 3.5, CREAM)
			draw_circle(c + Vector2(5, -4), 3.5, CREAM)
			draw_line(c + Vector2(-5, 4), c + Vector2(5, -4), CREAM, 2.0)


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
