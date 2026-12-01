@tool
extends Node2D
## Le décor : ciel, soleil, nuages, collines, herbe.
## Tout est dessiné avec du code (pas d'images), donc facile à modifier.
## "@tool" = on le voit aussi dans l'éditeur, sans lancer le jeu.

const LARGEUR := 1152.0
const HAUTEUR := 648.0
const SOL := 560.0  # hauteur (en pixels) où commence le sol

@export var couleur_ciel_haut: Color = Color(0.45, 0.7, 0.95)
@export var couleur_ciel_bas: Color = Color(0.95, 0.85, 0.75)
@export var couleur_colline_loin: Color = Color(0.55, 0.75, 0.6)
@export var couleur_colline_pres: Color = Color(0.4, 0.65, 0.4)

var _nuages: Array = []
var _brins_herbe: Array = []
var _temps := 0.0


func _ready() -> void:
	# On prépare une seule fois des nuages et des brins d'herbe au hasard.
	for i in 5:
		_nuages.append({
			"pos": Vector2(randf_range(0, LARGEUR), randf_range(40, 220)),
			"taille": randf_range(0.7, 1.4),
			"vitesse": randf_range(8, 22),
		})
	for i in 160:
		_brins_herbe.append(Vector2(randf_range(0, LARGEUR), randf_range(6, 16)))


func _process(delta: float) -> void:
	_temps += delta
	# Les nuages avancent ; quand ils sortent à droite, ils reviennent à gauche.
	for n in _nuages:
		var p: Vector2 = n.pos
		p.x += n.vitesse * delta
		if p.x > LARGEUR + 120:
			p.x = -120
		n.pos = p
	queue_redraw()


func _draw() -> void:
	# 1. Le ciel : un rectangle avec un dégradé (une couleur en haut, une en bas).
	draw_polygon(
		PackedVector2Array([Vector2(0, 0), Vector2(LARGEUR, 0), Vector2(LARGEUR, SOL), Vector2(0, SOL)]),
		PackedColorArray([couleur_ciel_haut, couleur_ciel_haut, couleur_ciel_bas, couleur_ciel_bas])
	)

	# 2. Le soleil, avec un halo (des cercles transparents de plus en plus grands).
	var soleil := Vector2(950, 120)
	for i in range(4, 0, -1):
		draw_circle(soleil, 45 + i * 18, Color(1, 0.95, 0.6, 0.08))
	draw_circle(soleil, 45, Color(1, 0.92, 0.55))

	# 3. Les nuages : chacun = 3 cercles blancs collés.
	for n in _nuages:
		var t: float = n.taille
		var c := Color(1, 1, 1, 0.9)
		draw_circle(n.pos, 28 * t, c)
		draw_circle(n.pos + Vector2(-30, 8) * t, 20 * t, c)
		draw_circle(n.pos + Vector2(32, 6) * t, 22 * t, c)

	# 4. Deux rangées de collines : celle du fond est plus claire (impression de distance).
	_dessiner_colline(470, 90, 0.006, 1.0, couleur_colline_loin)
	_dessiner_colline(520, 60, 0.011, 4.0, couleur_colline_pres)

	# 5. Le sol : de la terre, avec une bande d'herbe au-dessus.
	draw_rect(Rect2(0, SOL, LARGEUR, HAUTEUR - SOL), Color(0.4, 0.28, 0.18))
	draw_rect(Rect2(0, SOL, LARGEUR, 12), Color(0.35, 0.6, 0.3))

	# 6. Les brins d'herbe, qui se balancent un peu avec le temps (le "vent").
	for b in _brins_herbe:
		var balancement := sin(_temps * 2.0 + b.x * 0.05) * 3.0
		draw_line(Vector2(b.x, SOL + 2), Vector2(b.x + balancement, SOL - b.y), Color(0.3, 0.55, 0.25), 2.0)


func _dessiner_colline(base_y: float, amplitude: float, frequence: float, decalage: float, couleur: Color) -> void:
	# Une colline = une forme dont le bord du haut suit une vague (fonction sinus).
	var points := PackedVector2Array()
	points.append(Vector2(0, SOL))
	var x := 0.0
	while x <= LARGEUR:
		points.append(Vector2(x, base_y - amplitude * (0.5 + 0.5 * sin(x * frequence + decalage))))
		x += 16.0
	points.append(Vector2(LARGEUR, SOL))
	draw_colored_polygon(points, couleur)
