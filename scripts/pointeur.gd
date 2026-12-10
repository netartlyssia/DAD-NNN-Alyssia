extends CanvasLayer
## Chargé automatiquement dans toutes les scènes (voir Projet > Paramètres > Autoload).
##
## LE POINTEUR : l'endroit que la main du personnage essaie d'attraper.
##   - à la souris, c'est simplement le curseur ;
##   - à la manette, le stick droit déplace un petit point lumineux.
## Dès qu'on touche la souris, on repasse en mode souris (et inversement).
##
## COMMANDES MANETTE (réglées dans Projet > Paramètres > Contrôles) :
##   stick gauche ou croix : marcher
##   stick droit           : la main
##   A, RB ou RT           : détendre le bras
##   Start                 : pause (et "Jouer" sur l'écran titre)
##   menu pause            : croix / stick gauche pour choisir une larve, A pour cliquer, B pour revenir

## Vitesse du point quand le stick droit est poussé à fond (pixels par seconde).
@export var vitesse: float = 1500.0
## En dessous de cette poussée, le stick est considéré au repos.
@export var zone_morte: float = 0.2

## La position du pointeur, dans l'écran du jeu (1920 x 1080).
var position_pointeur := Vector2(960, 540)
## Vrai quand on joue à la manette.
var manette := false
## Le jeu le met à vrai pendant les salles : le point de la manette n'apparaît que là.
var en_jeu := false
## Vrai pendant le screamer : la flèche de la souris ne doit pas gâcher le visage.
var cacher_souris := false

var _point: Node2D


func _ready() -> void:
	layer = 15  # au-dessus du jeu, en dessous du menu pause
	process_mode = Node.PROCESS_MODE_ALWAYS
	_point = Node2D.new()
	_point.draw.connect(_dessiner_point)
	add_child(_point)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and event.relative.length() > 1.0:
		manette = false
	elif event is InputEventJoypadButton:
		manette = true
	elif event is InputEventJoypadMotion and absf(event.axis_value) > 0.4:
		manette = true


func _process(delta: float) -> void:
	var stick := Vector2.ZERO
	for appareil in Input.get_connected_joypads():
		stick += Vector2(Input.get_joy_axis(appareil, JOY_AXIS_RIGHT_X), Input.get_joy_axis(appareil, JOY_AXIS_RIGHT_Y))
	if stick.length() > zone_morte:
		manette = true
		# Courbe douce : petits gestes = précis, stick à fond = rapide.
		var force := (minf(stick.length(), 1.0) - zone_morte) / (1.0 - zone_morte)
		position_pointeur += stick.normalized() * force * force * vitesse * delta
	elif not manette:
		position_pointeur = get_viewport().get_mouse_position()
	position_pointeur = position_pointeur.clamp(Vector2.ZERO, Vector2(1920, 1080))

	# Le point n'est visible qu'en jouant à la manette, pendant une salle.
	var montrer := manette and en_jeu and not get_tree().paused
	_point.visible = montrer
	_point.position = position_pointeur
	_point.queue_redraw()
	var mode := Input.MOUSE_MODE_HIDDEN if montrer or cacher_souris else Input.MOUSE_MODE_VISIBLE
	if Input.mouse_mode != mode:
		Input.mouse_mode = mode


func _dessiner_point() -> void:
	_point.draw_circle(Vector2.ZERO, 9.0, Color(0, 0, 0, 0.5))
	_point.draw_circle(Vector2.ZERO, 6.0, Color(0.92, 0.88, 0.84, 0.85))
