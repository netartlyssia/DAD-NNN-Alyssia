extends CharacterBody2D
## Le personnage que l'on contrôle.
## Un CharacterBody2D est un "corps" qui bouge quand NOUS le décidons
## (contrairement à un objet physique qui tomberait tout seul).

# @export = la variable apparaît dans l'Inspecteur (panneau de droite dans Godot).
# On peut donc changer ces valeurs SANS toucher au code. Essaie !
@export var vitesse_max: float = 250.0     # pixels par seconde
@export var acceleration: float = 1500.0   # à quelle vitesse on démarre
@export var friction: float = 1200.0       # à quelle vitesse on s'arrête
@export var rayon: float = 16.0            # taille du cercle dessiné
@export var couleur: Color = Color(1.0, 0.55, 0.65)


# _physics_process est appelée automatiquement ~60 fois par seconde.
# "delta" = le temps écoulé depuis la dernière fois (environ 0.016 s).
func _physics_process(delta: float) -> void:
	# On lit le clavier : renvoie une direction, ex. (1, 0) = vers la droite.
	# Les noms "gauche", "droite"... sont définis dans
	# Projet > Paramètres du projet > Contrôles (Input Map).
	var direction := Input.get_vector("gauche", "droite", "haut", "bas")

	if direction != Vector2.ZERO:
		# On accélère progressivement vers la vitesse voulue.
		velocity = velocity.move_toward(direction * vitesse_max, acceleration * delta)
	else:
		# Aucune touche : on ralentit doucement jusqu'à l'arrêt.
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)

	# move_and_slide() déplace le personnage et le fait glisser contre les murs.
	move_and_slide()


# _draw permet de dessiner des formes simples sans image.
# Plus tard, on pourra remplacer ça par un vrai dessin (Sprite2D).
func _draw() -> void:
	draw_circle(Vector2.ZERO, rayon, couleur)
