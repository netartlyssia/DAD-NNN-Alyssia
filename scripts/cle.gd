extends Node2D
## La clé qui sort de la bouche après la dernière mouche de la salle.
## Elle tombe, rebondit, puis la main peut l'attraper.

enum Etat { CACHEE, TOMBE, AU_SOL, TENUE }

var etat := Etat.CACHEE
var sol_y := 600.0
var main_suivie: Node2D = null

var _vx := 0.0
var _vy := 0.0
var _t := 0.0


func lancer(depart: Vector2, sol: float) -> void:
	global_position = depart
	sol_y = sol
	_vx = randf_range(-120.0, 120.0)
	_vy = -320.0
	rotation = 0.0
	etat = Etat.TOMBE
	visible = true


func cacher() -> void:
	etat = Etat.CACHEE
	visible = false
	main_suivie = null


func peut_etre_prise() -> bool:
	return etat == Etat.TOMBE or etat == Etat.AU_SOL


func prendre(main: Node2D) -> void:
	etat = Etat.TENUE
	main_suivie = main


func est_tenue() -> bool:
	return etat == Etat.TENUE


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()
	match etat:
		Etat.TOMBE:
			_vy += 900.0 * delta  # gravité
			position += Vector2(_vx, _vy) * delta
			rotation += _vx * 0.03 * delta
			if position.y >= sol_y:
				position.y = sol_y
				if _vy > 150.0:
					_vy = -_vy * 0.4  # rebond
					_vx *= 0.6
				else:
					etat = Etat.AU_SOL
		Etat.TENUE:
			if is_instance_valid(main_suivie):
				global_position = main_suivie.global_position
				rotation = lerp_angle(rotation, 0.9, 8.0 * delta)


func _draw() -> void:
	var laiton := Color(0.72, 0.6, 0.36)
	var ombre := Color(0.35, 0.27, 0.15)
	if etat == Etat.AU_SOL:
		# Halo qui pulse pour qu'on la remarque.
		draw_circle(Vector2.ZERO, 22.0 + sin(_t * 4.0) * 4.0, Color(1.0, 0.85, 0.5, 0.15))
	draw_arc(Vector2(-10, 0), 7.0, 0.0, TAU, 20, laiton, 3.0)       # anneau
	draw_line(Vector2(-3, 0), Vector2(16, 0), laiton, 3.0)          # tige
	draw_line(Vector2(11, 0), Vector2(11, 6), laiton, 3.0)          # dents
	draw_line(Vector2(15, 0), Vector2(15, 5), laiton, 3.0)
	draw_line(Vector2(-3, 1.5), Vector2(16, 1.5), ombre, 1.0)
