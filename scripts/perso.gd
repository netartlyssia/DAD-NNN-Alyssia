extends CharacterBody2D
## Le personnage : une petite créature ronde qui mange des mouches.
## Gauche / droite pour bouger (Q/D ou flèches), Z ou flèche haut pour sauter.

@export var vitesse: float = 380.0
@export var acceleration: float = 2500.0
@export var gravite: float = 1600.0       # force qui tire vers le bas
@export var force_saut: float = 650.0
@export var couleur: Color = Color(0.55, 0.8, 0.35)

var actif := true          # passe à false quand la partie est gagnée
var _regard := 1.0         # 1 = regarde à droite, -1 = à gauche
var _pas := 0.0            # sert à animer les jambes
var _bouche := 0.0         # temps restant avec la bouche ouverte


func _physics_process(delta: float) -> void:
	# get_axis renvoie -1 (gauche), 0 (rien) ou 1 (droite).
	var direction: float = Input.get_axis("gauche", "droite") if actif else 0.0
	velocity.x = move_toward(velocity.x, direction * vitesse, acceleration * delta)
	if direction != 0.0:
		_regard = signf(direction)

	# La gravité : si on n'est pas au sol, on tombe de plus en plus vite.
	if not is_on_floor():
		velocity.y += gravite * delta
	elif actif and Input.is_action_just_pressed("haut"):
		velocity.y = -force_saut  # vers le haut = valeur négative en 2D

	move_and_slide()

	# On empêche le perso de sortir de l'écran.
	position.x = clampf(position.x, 30.0, 1122.0)

	_pas += delta * absf(velocity.x) / vitesse * 14.0
	_bouche = maxf(_bouche - delta, 0.0)
	queue_redraw()


## Appelée par le jeu quand une mouche est attrapée : la bouche s'ouvre un instant.
func manger() -> void:
	_bouche = 0.25


func _draw() -> void:
	var sombre := Color(0.15, 0.2, 0.1)

	# Jambes : elles se balancent quand on marche (sinus = mouvement de va-et-vient).
	var balance := sin(_pas) * 7.0 if is_on_floor() else 4.0
	draw_line(Vector2(-10, 20), Vector2(-10 + balance, 35), sombre, 5.0)
	draw_line(Vector2(10, 20), Vector2(10 - balance, 35), sombre, 5.0)

	# Corps : un cercle étiré en hauteur.
	draw_set_transform(Vector2(0, -2), 0.0, Vector2(1.0, 1.15))
	draw_circle(Vector2.ZERO, 28, couleur)
	draw_set_transform(Vector2.ZERO)

	# Yeux : ils se décalent du côté où le perso regarde.
	for x in [-9.0, 9.0]:
		var oeil := Vector2(x + 6.0 * _regard, -12)
		draw_circle(oeil, 7, Color.WHITE)
		draw_circle(oeil + Vector2(2.5 * _regard, 0), 3.5, Color.BLACK)

	# Bouche : un sourire, ou un rond ouvert quand il mange.
	var bouche := Vector2(6.0 * _regard, 6)
	if _bouche > 0.0:
		draw_circle(bouche, 8, Color(0.5, 0.1, 0.15))
	else:
		draw_arc(bouche + Vector2(0, -2), 9, 0.3, PI - 0.3, 12, sombre, 2.5)
