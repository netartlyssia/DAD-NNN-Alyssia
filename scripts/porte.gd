extends Node2D
## Le trou au fond de la salle. Quand une clé est sortie, il "respire"
## (des anneaux rouges) pour montrer qu'il faut y apporter la clé.

var active := false
var rayon := 70.0

var _t := 0.0


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	if not active:
		return
	for i in 3:
		var f := fmod(_t * 0.6 + i / 3.0, 1.0)
		draw_arc(Vector2.ZERO, rayon * (0.4 + f * 0.8), 0.0, TAU, 48, Color(0.9, 0.3, 0.35, (1.0 - f) * 0.6), 3.0)
