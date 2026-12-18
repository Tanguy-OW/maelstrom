class_name PlayerCard
extends Control
## Cartouche d'un joueur, en bois verni et laiton, entièrement dessiné : médaillon à sa couleur et à son
## symbole, nom, coque en segments, deux canons qui se remplissent, et les trois places
## d'armes (arrière rouge, flancs jaune, avant bleu) avec leurs munitions.
## Pas de texte de debug : on lit l'état d'un coup d'œil.

const W := 340.0
const H := 92.0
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
var _title: Font


func _init(p_slot: int) -> void:
	slot = p_slot
	custom_minimum_size = Vector2(W, H)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	_font = UiTheme.heavy_font()
	_title = UiTheme.title_font()


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var col := Palette.color(slot)
	var a := 1.0 if joined else 0.6
	# Planche de bois verni, liseré à la couleur du joueur.
	var body := Rect2(36, 20, W - 40, H - 24)
	var sb := UiTheme.wood(Color(col, a), 12, 3, 0.94 * a)
	sb.shadow_size = 6
	draw_style_box(sb, body)
	draw_rect(Rect2(body.position + Vector2(5, 5), body.size - Vector2(10, 10)), Color(UiTheme.BRASS, 0.18 * a), false, 1.0)
	# Médaillon : laiton, anneau de couleur, capitaine sur fond crème.
	var c := Vector2(44, 50)
	draw_circle(c, 41, Color(0, 0, 0, 0.35 * a))
	draw_circle(c, 40, Color(UiTheme.BRASS, a))
	draw_circle(c, 37, Color(col, a))
	draw_circle(c, 33, Color("e9d5a8") if joined else Color("6b5a44"))
	if portrait != null:
		draw_texture_rect(portrait, Rect2(c - Vector2(34, 37), Vector2(68, 68)), false, Color(1, 1, 1, 1) if joined else Color(0.35, 0.35, 0.35, 0.8))
	draw_arc(c, 35, 0, TAU, 48, Color(col, a), 5.0)
	# Petit symbole de la couleur, pour les daltoniens.
	var b := c + Vector2(-27, 26)
	draw_circle(b, 10, Color(INK, a))
	draw_circle(b, 8, Color(col, a))
	_symbol_at(b, 5.5, Color(CREAM, a))
	var x0 := 96.0
	if joined and score >= 0:
		# Pièce d'or : le score de la manche (ou le rang en course).
		# Plus grosse qu'avant (deuxième audit de GPT) : le score se lit depuis le canapé.
		var sc := Vector2(80, 16)
		draw_circle(sc + Vector2(0, 2), 21, Color(0, 0, 0, 0.45))
		draw_circle(sc, 21, Color("8a5d16"))
		draw_circle(sc, 18.5, Color("d9a23a"))
		draw_circle(sc + Vector2(-4, -4), 11, Color("f3c766"))
		var st := str(score)
		var sw := _title.get_string_size(st, HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x
		draw_string(_title, sc + Vector2(-sw * 0.5, 11), st, HORIZONTAL_ALIGNMENT_LEFT, -1, 32, Color("3a2006"))
	if not joined:
		_text_t("Place libre", Vector2(x0, 50), 24, Color(UiTheme.CREAM, 0.7))
		_text("A ou Entrée pour jouer", Vector2(x0, 74), 15, Color(CREAM, 0.7))
		return
	_text_t(Palette.name_of(slot), Vector2(x0, 50), 26, UiTheme.CREAM)
	if device_note != "":
		# Sous la coque, après les deux boulets : discret, sans toucher aux armes.
		var warn := device_note.contains("débranchée")
		_text(device_note, Vector2(x0 + 38, 87), 13, Color("ff8a5a") if warn else Color(CREAM, 0.5))
	if not alive:
		var pulse := 0.75 + 0.25 * sin(_time * 6.0)
		_text("Coulé !  retour dans %d" % respawn_in, Vector2(x0, 76), 17, Color(1.0, 0.78, 0.45, pulse))
		_slots()
		return
	# Coque : cinq planches, qui virent au rouge quand elle va céder.
	var segs := 5
	var seg_w := 17.0
	var hull_col := col
	if hull < 0.3:
		hull_col = Color("ff5a3c").lerp(Color.WHITE, 0.3 * (0.5 + 0.5 * sin(_time * 10.0)))
	for i in segs:
		var fill := clampf(hull * segs - i, 0.0, 1.0)
		var r := Rect2(x0 + i * (seg_w + 3), 58, seg_w, 14)
		draw_rect(r, Color(0, 0, 0, 0.45))
		if fill > 0.0:
			draw_rect(Rect2(r.position, Vector2(seg_w * fill, 14)), hull_col)
			draw_rect(Rect2(r.position + Vector2(0, 10), Vector2(seg_w * fill, 4)), Color(0, 0, 0, 0.22))
	# Deux boulets (flanc gauche, flanc droit) : pleins quand le canon est prêt.
	var flame := main == "flammes"
	_ball(Vector2(x0 + 8, 83), 1.0 if flame else left_ready, flame)
	_ball(Vector2(x0 + 28, 83), 1.0 if flame else right_ready, flame)
	_slots()


func _slots() -> void:
	# Deux cases : l'arme principale, puis la secondaire (d'avant ou d'arrière).
	var xs := W - 83.0
	_slot(Vector2(xs, 55), "flancs", main, main_left, false)
	if front != "":
		_slot(Vector2(xs + 41, 55), "secondaire", front, front_left, front_on or hooked)
	else:
		_slot(Vector2(xs + 41, 55), "secondaire", rear, rear_left, rear_on)


func _ball(c: Vector2, ready: float, flame: bool) -> void:
	draw_circle(c, 8.0, Color(0, 0, 0, 0.45))
	if ready >= 1.0:
		var lit := Color("2b2b2e").lerp(Color("ffd27a"), 0.25 + 0.2 * sin(_time * 6.0))
		if flame:
			lit = Color("f08a3a").lerp(Color("ffd27a"), 0.5 + 0.5 * sin(_time * 14.0))
		draw_circle(c, 7.0, lit)
		draw_circle(c + Vector2(-2.0, -2.0), 2.2, Color(1, 1, 1, 0.5))
	else:
		draw_arc(c, 5.5, -PI * 0.5, -PI * 0.5 + TAU * clampf(ready, 0.0, 1.0), 16, Color(CREAM, 0.6), 2.0)


const SLOT_COLORS := {"flancs": Color("f3e7c9"), "secondaire": Color("9a6ae0")}


## Une place d'arme : tuile de parchemin, bandeau à la couleur de la caisse, symbole, munitions.
func _slot(c: Vector2, place: String, weapon: String, left: float, on: bool) -> void:
	var col: Color = SLOT_COLORS[place]
	var r := Rect2(c - Vector2(19, 19), Vector2(38, 38))
	if weapon == "":
		draw_style_box(_box(Color(0, 0, 0, 0.3), Color(col, 0.45), 2, 6), r)
		return
	var bg := UiTheme.PARCH
	if on:
		bg = UiTheme.PARCH.lerp(Color("fff6c8"), 0.5 + 0.5 * sin(_time * 12.0))
	draw_style_box(_box(bg, col, 2, 6), r)
	WeaponIcons.draw(self, weapon, c + Vector2(0, -2), 12.5, UiTheme.INK)
	# Munitions : une barre au pied de la tuile, qui se vide.
	var mb := Rect2(r.position.x + 4, r.end.y - 6, 30, 3)
	draw_rect(mb, Color(0, 0, 0, 0.18))
	draw_rect(Rect2(mb.position, Vector2(30 * clampf(left, 0.0, 1.0), 3)), col.darkened(0.15))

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


func _text_t(t: String, p: Vector2, size: int, col: Color) -> void:
	draw_string(_title, p + Vector2(0, 2), t, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(0.36, 0.23, 0.13, col.a))
	draw_string(_title, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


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
