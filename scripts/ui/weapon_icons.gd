class_name WeaponIcons
extends RefCounted
## Symboles des 15 armes, dessinés en quelques traits : on reconnaît l'arme sans texte.


static func draw(ci: CanvasItem, weapon: String, c: Vector2, r: float, col: Color) -> void:
	var w := maxf(1.5, r * 0.22)
	match weapon:
		"mines":
			ci.draw_circle(c, r * 0.55, col)
			for i in 4:
				var d := Vector2.from_angle(TAU * i / 4.0 + PI * 0.25)
				ci.draw_line(c + d * r * 0.5, c + d * r * 0.95, col, w)
		"feu", "flammes":
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -r), c + Vector2(r * 0.6, r * 0.1),
				c + Vector2(r * 0.4, r * 0.8), c + Vector2(-r * 0.4, r * 0.8), c + Vector2(-r * 0.6, r * 0.1)]), col)
			if weapon == "flammes":
				ci.draw_line(c + Vector2(-r, r * 0.95), c + Vector2(r, r * 0.95), col, w)
		"mur":
			for i in 3:
				ci.draw_rect(Rect2(c + Vector2(-r * 0.85 + i * r * 0.6, -r * 0.8), Vector2(r * 0.45, r * 1.6)), col)
		"huile":
			ci.draw_circle(c + Vector2(0, r * 0.25), r * 0.55, col)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -r), c + Vector2(r * 0.5, r * 0.05), c + Vector2(-r * 0.5, r * 0.05)]), col)
		"fumee":
			ci.draw_circle(c + Vector2(-r * 0.4, r * 0.2), r * 0.45, col)
			ci.draw_circle(c + Vector2(r * 0.35, r * 0.25), r * 0.4, col)
			ci.draw_circle(c + Vector2(0, -r * 0.3), r * 0.5, col)
		"javelots":
			ci.draw_line(c + Vector2(-r, r * 0.6), c + Vector2(r * 0.5, -r * 0.3), col, w)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(r, -r * 0.6), c + Vector2(r * 0.25, -r * 0.55), c + Vector2(r * 0.6, 0)]), col)
		"bordees":
			for i in 3:
				ci.draw_circle(c + Vector2((i - 1) * r * 0.7, 0), r * 0.3, col)
		"rames":
			ci.draw_circle(c + Vector2(-r * 0.55, r * 0.4), r * 0.35, col)
			ci.draw_circle(c + Vector2(r * 0.55, -r * 0.4), r * 0.35, col)
			ci.draw_line(c + Vector2(-r * 0.55, r * 0.4), c + Vector2(r * 0.55, -r * 0.4), col, w * 0.7)
		"couleuvrine":
			# Un long fût sur son affût, et le gros boulet devant.
			ci.draw_line(c + Vector2(-r, r * 0.35), c + Vector2(r * 0.35, -r * 0.2), col, w * 2.2)
			ci.draw_circle(c + Vector2(-r * 0.55, r * 0.6), r * 0.28, col)
			ci.draw_circle(c + Vector2(r * 0.72, -r * 0.55), r * 0.3, col)
		"mortier":
			ci.draw_circle(c + Vector2(-r * 0.1, r * 0.35), r * 0.55, col)
			ci.draw_line(c + Vector2(r * 0.15, -r * 0.1), c + Vector2(r * 0.6, -r * 0.85), col, w * 1.4)
		"belier":
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(r, 0), c + Vector2(-r * 0.6, -r * 0.7), c + Vector2(-r * 0.6, r * 0.7)]), col)
			ci.draw_line(c + Vector2(-r, -r * 0.4), c + Vector2(-r * 0.75, -r * 0.4), col, w)
			ci.draw_line(c + Vector2(-r, r * 0.4), c + Vector2(-r * 0.75, r * 0.4), col, w)
		"canon":
			ci.draw_rect(Rect2(c + Vector2(-r * 0.6, -r * 0.3), Vector2(r * 1.5, r * 0.6)), col)
			ci.draw_circle(c + Vector2(-r * 0.4, r * 0.45), r * 0.38, col)
		"grappin":
			ci.draw_line(c + Vector2(0, -r * 0.9), c + Vector2(0, r * 0.3), col, w)
			ci.draw_arc(c + Vector2(-r * 0.4, r * 0.3), r * 0.4, 0.0, PI, 10, col, w)
			ci.draw_arc(c + Vector2(r * 0.4, r * 0.3), r * 0.4, 0.0, PI, 10, col, w)
		"soufre":
			ci.draw_rect(Rect2(c + Vector2(-r * 0.55, -r * 0.8), Vector2(r * 1.1, r * 1.6)), col)
			ci.draw_line(c + Vector2(-r * 0.55, -r * 0.3), c + Vector2(r * 0.55, -r * 0.3), Color(0, 0, 0, 0.45), w * 0.7)
			ci.draw_line(c + Vector2(-r * 0.55, r * 0.3), c + Vector2(r * 0.55, r * 0.3), Color(0, 0, 0, 0.45), w * 0.7)
		"appat":
			ci.draw_arc(c + Vector2(r * 0.2, 0), r * 0.7, PI * 0.5, PI * 1.7, 12, col, w * 1.3)
			ci.draw_circle(c + Vector2(r * 0.2, r * 0.7), r * 0.22, col)
