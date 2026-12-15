class_name Palette
extends RefCounted
## Couleurs et identités des joueurs : une couleur ET une forme de figure de proue,
## pour que les daltoniens distinguent aussi les navires.

const PLAYER_COLORS: Array[Color] = [Color("e5484d"), Color("3e8ef7"), Color("f5c518"), Color("30a46c")]
const PLAYER_NAMES: Array[String] = ["Rouge", "Bleu", "Jaune", "Vert"]
const FIGUREHEADS: Array[String] = ["boule", "pointe", "cube", "anneau"]
const FIGUREHEAD_SYMBOLS: Array[String] = ["●", "▲", "■", "◯"]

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
	return "%s %s" % [PLAYER_NAMES[slot], FIGUREHEAD_SYMBOLS[slot]]


static func mat(c: Color, roughness: float = 0.85) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = roughness
	return m


static func flat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = c
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m
