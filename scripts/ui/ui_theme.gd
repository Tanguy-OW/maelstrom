class_name UiTheme
extends RefCounted
## Habillage commun de l'interface : bois verni, ferrures de laiton, plaques de parchemin.
## Polices : Pirata One pour les titres, Alegreya Sans pour le reste (licence OFL, assets/fonts).

const WOOD_TOP := Color("5a3720")
const WOOD := Color("3a2213")
const WOOD_DARK := Color("24130a")
const BRASS := Color("c9a24a")
const BRASS_LIGHT := Color("ffd77a")
const PARCH := Color("efe0bd")
const PARCH_DARK := Color("d9c393")
const INK := Color("3a2414")
const CREAM := Color("f4e3b5")
const GOLD := Color("ffe3a0")

static var _title: Font
static var _body: Font
static var _bold: Font
static var _heavy: Font
static var _theme: Theme


static func title_font() -> Font:
	if _title == null:
		_title = load("res://assets/fonts/PirataOne-Regular.ttf")
	return _title


static func body_font() -> Font:
	if _body == null:
		_body = load("res://assets/fonts/AlegreyaSans-Regular.ttf")
	return _body


static func bold_font() -> Font:
	if _bold == null:
		_bold = load("res://assets/fonts/AlegreyaSans-Bold.ttf")
	return _bold


static func heavy_font() -> Font:
	if _heavy == null:
		_heavy = load("res://assets/fonts/AlegreyaSans-ExtraBold.ttf")
	return _heavy


## Planche de bois sombre cerclée de laiton.
static func wood(border: Color = BRASS, radius: int = 14, bw: int = 3, alpha: float = 0.96) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(WOOD, alpha)
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.shadow_color = Color(0, 0, 0, 0.45)
	sb.shadow_size = 10
	sb.shadow_offset = Vector2(0, 5)
	sb.set_content_margin_all(12)
	sb.anti_aliasing = true
	return sb


## Plaque de parchemin.
static func parch(radius: int = 8, border: Color = Color(0.47, 0.31, 0.12, 0.45), bw: int = 2) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = PARCH
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.shadow_color = Color(0, 0, 0, 0.4)
	sb.shadow_size = 6
	sb.shadow_offset = Vector2(0, 3)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 5
	sb.content_margin_bottom = 6
	return sb


## Bouton doré : l'élément sélectionné.
static func brass_button() -> StyleBoxFlat:
	var sb := wood(Color("fff1c0"), 12, 3, 1.0)
	sb.bg_color = Color("dcaa48")
	sb.shadow_color = Color(1.0, 0.78, 0.4, 0.45)
	sb.shadow_size = 16
	sb.shadow_offset = Vector2.ZERO
	return sb


## Thème des menus : boutons en bois, sélection dorée, texte en Alegreya Sans.
static func theme() -> Theme:
	if _theme != null:
		return _theme
	var t := Theme.new()
	t.default_font = bold_font()
	t.default_font_size = 20
	var normal := wood(Color(BRASS, 0.75), 12, 3, 0.94)
	normal.set_content_margin_all(10)
	var focus := brass_button()
	focus.set_content_margin_all(10)
	var hover := wood(BRASS_LIGHT, 12, 3, 0.98)
	hover.set_content_margin_all(10)
	t.set_stylebox("normal", "Button", normal)
	t.set_stylebox("hover", "Button", hover)
	t.set_stylebox("pressed", "Button", focus)
	t.set_stylebox("focus", "Button", focus)
	t.set_stylebox("hover_pressed", "Button", focus)
	t.set_color("font_color", "Button", CREAM)
	t.set_color("font_hover_color", "Button", Color.WHITE)
	t.set_color("font_focus_color", "Button", Color("2c1a08"))
	t.set_color("font_pressed_color", "Button", Color("2c1a08"))
	t.set_color("font_hover_pressed_color", "Button", Color("2c1a08"))
	t.set_font("font", "Button", heavy_font())
	t.set_font_size("font_size", "Button", 22)
	t.set_color("font_color", "Label", CREAM)
	_theme = t
	return t


## Texte posé sur le décor : ombre portée sombre et contour léger.
static func label(text: String, size: int, col: Color = CREAM, font: Font = null) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font if font != null else bold_font())
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.65))
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_offset_y", maxi(2, size / 14))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## Titre en Pirata One, bord brun comme une enseigne peinte.
static func title(text: String, size: int, col: Color = CREAM) -> Label:
	var l := label(text, size, col, title_font())
	l.add_theme_color_override("font_shadow_color", Color("5c3a22"))
	l.add_theme_constant_override("shadow_offset_y", maxi(2, size / 18))
	l.add_theme_constant_override("outline_size", maxi(4, size / 10))
	l.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.02, 0.55))
	return l


## Texte sombre pour une plaque de parchemin.
static func ink(text: String, size: int, font: Font = null) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font if font != null else bold_font())
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", INK)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## Pastille de bouton de manette (A vert, B rouge, Start gris), dessinée.
static func key_badge(key: String) -> Control:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = {"A": Color("3e9a5e"), "B": Color("c8402f"), "X": Color("3b7dd8"), "Y": Color("d9a52a")}.get(key, Color("4a4f58"))
	sb.set_corner_radius_all(14 if key.length() == 1 else 6)
	sb.content_margin_left = 8 if key.length() == 1 else 7
	sb.content_margin_right = 8 if key.length() == 1 else 7
	sb.content_margin_top = 1
	sb.content_margin_bottom = 2
	p.add_theme_stylebox_override("panel", sb)
	var l := Label.new()
	l.text = key
	l.add_theme_font_override("font", heavy_font())
	l.add_theme_font_size_override("font_size", 16)
	l.add_theme_color_override("font_color", Color.WHITE)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p.add_child(l)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p


## Ligne d'aide : [A] monter à bord   [B] descendre ...
static func hints(pairs: Array) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 30)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for pair in pairs:
		var item := HBoxContainer.new()
		item.add_theme_constant_override("separation", 8)
		item.add_child(key_badge(pair[0]))
		item.add_child(label(pair[1], 19))
		h.add_child(item)
	return h


const WEAPON_NAMES := {
	"mines": "Mines", "feu": "Feu grégeois", "mur": "Mur", "huile": "Huile", "fumee": "Fumée",
	"javelots": "Javelots", "flammes": "Lance-flammes", "bordees": "Bordées", "rames": "Boulets ramés", "couleuvrine": "Couleuvrine", "mortier": "Mortier",
	"belier": "Bélier", "canon": "Canon de proue", "grappin": "Grappin", "soufre": "Soufre", "appat": "Appât à kraken",
}

## Cause d'un dégât (simulation) -> icône d'arme.
const CAUSE_ICON := {
	"boulet": "bordees", "bordee": "bordees", "javelot": "javelots", "rame": "rames", "couleuvrine": "couleuvrine", "canon": "canon", "ram": "belier", "belier": "belier",
	"flammes": "flammes", "feu": "feu", "mine": "mines", "mortier": "mortier", "kraken": "appat",
	"baril": "baril",
}

## Cause -> titre de fin de partie pour celui qui a le plus coulé avec.
const CAUSE_TITLE := {
	"boulet": "Canonnier en chef", "javelot": "Lanceur de javelots", "rame": "Roi des boulets ramés", "couleuvrine": "Maître de la couleuvrine",
	"canon": "Tireur de proue", "ram": "Roi de l'abordage", "belier": "Roi de l'éperon", "bordee": "Maître des bordées", "flammes": "Roi du lance-flammes",
	"feu": "Maître du feu grégeois", "mine": "Poseur de mines", "mortier": "Artilleur du mortier", "kraken": "Ami du kraken",
	"baril": "Artificier",
}
