class_name Palette
extends RefCounted
## Couleurs et identités des joueurs : une couleur ET une forme de figure de proue,
## pour que les daltoniens distinguent aussi les navires.

const PLAYER_COLORS: Array[Color] = [Color("d9483b"), Color("3b7dd8"), Color("e8b82e"), Color("3e9a5e")]
const PLAYER_NAMES: Array[String] = ["Rouge", "Bleu", "Jaune", "Vert"]
const FIGUREHEADS: Array[String] = ["boule", "pointe", "cube", "anneau"]

const WOOD := Color("8a5a35")
const WOOD_DARK := Color("5c3a22")
const STONE := Color("5a554d")
const STONE_TOP := Color("7a6d58")
const SAND := Color("a8844a")
const BRASS := Color("d4a643")
const IRON := Color("2b2b2e")


static func color(slot: int) -> Color:
	return PLAYER_COLORS[slot % PLAYER_COLORS.size()]


static func player_label(slot: int) -> String:
	return "%s · %s" % [PLAYER_NAMES[slot], FIGUREHEADS[slot]]


## Peinture commune du port-jouet (voir ToyShader). roughness est gardé pour compatibilité.
static func mat(c: Color, _roughness: float = 0.85) -> Material:
	return ToyShader.paint(c)


static func flat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = c
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m
