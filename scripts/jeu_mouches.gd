extends Node2D
## Le "chef d'orchestre" du jeu : il compte les points, fait apparaître
## les mouches, et décide quand on a gagné.

# preload = on charge la scène "mouche" une fois, pour en fabriquer des copies.
const SCENE_MOUCHE := preload("res://scenes/mouche.tscn")

@export var objectif: int = 10           # nombre de mouches pour gagner
@export var mouches_a_l_ecran: int = 4   # combien volent en même temps

var score := 0
var temps := 0.0
var fini := false

# @onready = on récupère ces nœuds au moment où la scène démarre.
@onready var perso = $Perso
@onready var conteneur_mouches: Node2D = $Mouches
@onready var texte_score: Label = $Interface/Score
@onready var texte_message: Label = $Interface/Message


func _ready() -> void:
	texte_message.visible = false
	for i in mouches_a_l_ecran:
		_faire_apparaitre_une_mouche()
	_mettre_a_jour_texte()


func _process(delta: float) -> void:
	if fini:
		# Entrée (ou Espace) pour recommencer : on recharge la scène.
		if Input.is_action_just_pressed("ui_accept"):
			get_tree().reload_current_scene()
		return
	temps += delta
	_mettre_a_jour_texte()


func _faire_apparaitre_une_mouche() -> void:
	var mouche = SCENE_MOUCHE.instantiate()  # fabrique une nouvelle mouche
	# Elle arrive par la gauche ou par la droite de l'écran.
	var cote = [-20.0, 1172.0].pick_random()
	mouche.position = Vector2(cote, randf_range(330, 500))
	# On "écoute" son signal : quand elle est attrapée, on appelle notre fonction.
	mouche.attrapee.connect(_quand_une_mouche_est_attrapee)
	conteneur_mouches.add_child(mouche)


func _quand_une_mouche_est_attrapee() -> void:
	if fini:
		return
	score += 1
	perso.manger()
	if score >= objectif:
		_gagner()
	else:
		_faire_apparaitre_une_mouche()  # une de mangée, une de remplacée


func _gagner() -> void:
	fini = true
	perso.actif = false
	texte_message.text = "GAGNÉ !\n%d mouches en %.1f secondes\n\nEntrée pour rejouer" % [score, temps]
	texte_message.visible = true
	_mettre_a_jour_texte()


func _mettre_a_jour_texte() -> void:
	texte_score.text = "Mouches : %d / %d      Temps : %.1f s" % [score, objectif, temps]
