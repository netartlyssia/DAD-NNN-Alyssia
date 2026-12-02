extends Node2D
## Dessine par-dessus le visage : la bouche qui s'ouvre pour avaler,
## et la transformation en insecte (yeux noirs qui grossissent, antennes qui poussent),
## d'après le croquis "visages insecte".
## Les coordonnées ci-dessous sont en pixels de l'image d'origine.

const OEIL_G := Vector2(1120, 318)
const OEIL_D := Vector2(1290, 322)
const BOUCHE := Vector2(1198, 470)
const RACINE_G := Vector2(1150, 120)
const RACINE_D := Vector2(1250, 120)

var mutation := 0.0:
	set(valeur):
		mutation = valeur
		queue_redraw()
var ouverture := 0.0

var _t := 0.0


func _process(delta: float) -> void:
	_t += delta
	if mutation > 0.0 or ouverture > 0.0:
		queue_redraw()


func _draw() -> void:
	# 1. Les yeux deviennent deux grandes billes noires.
	if mutation > 0.05:
		var rayon := lerpf(12.0, 64.0, mutation)
		var opacite := minf(1.0, mutation * 3.0)
		for oeil in [OEIL_G, OEIL_D]:
			draw_set_transform(oeil, 0.0, Vector2(1.0, 1.25))
			draw_circle(Vector2.ZERO, rayon, Color(0.02, 0.02, 0.02, opacite))
			draw_circle(Vector2(-rayon * 0.3, -rayon * 0.35), rayon * 0.16, Color(1, 1, 1, 0.45 * opacite))
		draw_set_transform(Vector2.ZERO)

	# 2. Deux antennes qui poussent et ondulent.
	if mutation > 0.15:
		var longueur := lerpf(0.0, 560.0, (mutation - 0.15) / 0.85)
		for i in 2:
			var racine := RACINE_G if i == 0 else RACINE_D
			var sens := -1.0 if i == 0 else 1.0
			var points := PackedVector2Array()
			for k in 13:
				var f := k / 12.0
				var ondulation := sin(_t * 3.0 + f * 4.0 + i * 1.7) * 45.0 * f
				points.append(racine + Vector2(sens * (f * longueur * 0.5 + ondulation), -f * longueur + f * f * longueur * 0.3))
			draw_polyline(points, Color(0.08, 0.06, 0.05), 12.0, true)

	# 3. La bouche s'ouvre en grand quand on avale.
	if ouverture > 0.01:
		draw_set_transform(BOUCHE, 0.0, Vector2(1.0, 0.2 + ouverture))
		draw_circle(Vector2.ZERO, 42.0 + ouverture * 18.0, Color(0.12, 0.02, 0.03))
		draw_set_transform(Vector2.ZERO)
