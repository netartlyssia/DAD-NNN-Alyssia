extends Node2D
## La bouche qui s'ouvre en grand quand le personnage avale une mouche
## (seulement les persos 1, 2 et 3 : ensuite, le visage est trop transformé).
##
## Ce calque est posé sur la tête par outils/generer_persos.gd.
## Ses coordonnées sont en pixels du dessin d'origine.

## Le centre des lèvres sur le dessin.
@export var centre := Vector2(1200, 465)

## 0 = fermée, 1 = grande ouverte. Le personnage la met à 1 en avalant,
## puis elle se referme toute seule.
var ouverture := 0.0:
	set(valeur):
		ouverture = clampf(valeur, 0.0, 1.0)
		queue_redraw()


func _process(delta: float) -> void:
	if ouverture > 0.0:
		ouverture = move_toward(ouverture, 0.0, delta * 1.5)


func _draw() -> void:
	if ouverture <= 0.01:
		return
	draw_set_transform(centre, 0.0, Vector2(1.0, 0.2 + ouverture))
	draw_circle(Vector2.ZERO, 42.0 + ouverture * 18.0, Color(0.12, 0.02, 0.03))
	draw_set_transform(Vector2.ZERO)
