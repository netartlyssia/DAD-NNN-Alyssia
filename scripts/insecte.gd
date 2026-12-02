extends Node2D
## Une mouche, dessinée d'après le croquis : gros yeux rouges, corps poilu, ailes veinées.
## Elle vole au hasard dans sa zone, et FUIT quand la main approche.

enum Etat { VOLE, TENUE }

@export var vitesse: float = 120.0

var etat := Etat.VOLE
var zone := Rect2(150, 80, 850, 450)  # où elle a le droit de voler
var menace := Vector2(-9999, -9999)   # position de la main (le jeu la met à jour)
var main_suivie: Node2D = null        # la main qui la tient

var _cible := Vector2.ZERO
var _vitesse_actuelle := Vector2.ZERO
var _t := 0.0


func _ready() -> void:
	_t = randf() * 10.0
	_nouvelle_cible()


func est_libre() -> bool:
	return etat == Etat.VOLE


func attraper(main: Node2D) -> void:
	etat = Etat.TENUE
	main_suivie = main


func _nouvelle_cible() -> void:
	_cible = Vector2(randf_range(zone.position.x, zone.end.x), randf_range(zone.position.y, zone.end.y))


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()
	if etat == Etat.TENUE:
		# Elle se débat dans la main.
		if is_instance_valid(main_suivie):
			global_position = main_suivie.global_position + Vector2(sin(_t * 41.0), cos(_t * 37.0)) * 2.5
		return

	var vers_cible := _cible - position
	if vers_cible.length() < 25.0 or randf() < delta * 0.3:
		_nouvelle_cible()
	var voulue := vers_cible.normalized() * vitesse
	voulue += Vector2(sin(_t * 6.3), cos(_t * 8.1)) * 80.0  # zigzag
	# Fuite : plus la main est proche, plus elle s'éloigne vite.
	var fuite := position - menace
	if fuite.length() < 110.0:
		voulue += fuite.normalized() * 180.0 * (1.0 - fuite.length() / 110.0)
	_vitesse_actuelle = _vitesse_actuelle.lerp(voulue, 3.0 * delta)
	position = (position + _vitesse_actuelle * delta).clamp(zone.position, zone.end)


func _draw() -> void:
	var vitesse_ailes := 90.0 if etat == Etat.VOLE else 150.0
	var battement := absf(sin(_t * vitesse_ailes))
	var sens := 1.0 if _vitesse_actuelle.x >= 0.0 else -1.0
	var sombre := Color(0.1, 0.09, 0.08)

	# Ailes : deux ovales transparents avec des nervures.
	for cote in [-1.0, 1.0]:
		var angle: float = (-1.9 - battement * 0.8) * cote if sens > 0 else (-1.2 + battement * 0.8) * cote
		draw_set_transform(Vector2(-1.0 * sens, -3.0), angle, Vector2(1.0, 0.42))
		draw_circle(Vector2(9, 0), 9.0, Color(0.85, 0.9, 0.95, 0.35))
		draw_line(Vector2(0, 0), Vector2(17, 0), Color(0.2, 0.2, 0.2, 0.5), 0.8)
		draw_line(Vector2(4, 0), Vector2(14, 5), Color(0.2, 0.2, 0.2, 0.4), 0.6)
	draw_set_transform(Vector2.ZERO)

	# Pattes.
	for i in 3:
		var x := (i - 1) * 3.0
		draw_line(Vector2(x, 3), Vector2(x - 3.0 * sens, 9 + sin(_t * 20.0 + i) * 1.5), sombre, 1.0)

	# Abdomen rayé + thorax.
	draw_set_transform(Vector2(-5.0 * sens, 1.0), 0.0, Vector2(1.35, 0.95))
	draw_circle(Vector2.ZERO, 6.0, Color(0.2, 0.18, 0.15))
	draw_set_transform(Vector2.ZERO)
	for i in 3:
		var x := (-8.0 + i * 3.0) * sens
		draw_line(Vector2(x, -4), Vector2(x, 5), Color(0.07, 0.06, 0.05), 1.0)
	draw_circle(Vector2(1.0 * sens, 0), 5.0, Color(0.13, 0.12, 0.11))

	# Poils.
	for i in 10:
		var a := i * TAU / 10.0 + 0.3
		draw_line(Vector2.from_angle(a) * 5.0, Vector2.from_angle(a) * 8.5, sombre, 0.7)

	# Tête avec deux énormes yeux composés rouge-brun.
	draw_circle(Vector2(6.0 * sens, -1), 3.5, Color(0.15, 0.1, 0.08))
	draw_circle(Vector2(7.5 * sens, -2.5), 3.4, Color(0.55, 0.13, 0.08))
	draw_circle(Vector2(6.5 * sens, 1.5), 2.6, Color(0.45, 0.1, 0.07))
	draw_circle(Vector2(8.0 * sens, -3.5), 0.9, Color(1, 0.8, 0.7, 0.7))
