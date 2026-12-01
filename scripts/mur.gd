@tool
extends StaticBody2D
## Un mur : un objet immobile qui bloque le joueur.
## "@tool" (tout en haut) veut dire que ce script tourne AUSSI dans l'éditeur,
## donc quand tu changes la taille dans l'Inspecteur, tu la vois tout de suite.

@export var taille: Vector2 = Vector2(64, 64):
	set(valeur):
		taille = valeur
		_mettre_a_jour()

@export var couleur: Color = Color(0.35, 0.38, 0.5):
	set(valeur):
		couleur = valeur
		queue_redraw()  # "redessine-moi"

var _forme: CollisionShape2D


func _ready() -> void:
	_mettre_a_jour()


func _mettre_a_jour() -> void:
	if not is_inside_tree():
		return
	# La "forme de collision" est invisible : c'est elle qui bloque réellement.
	if _forme == null:
		_forme = CollisionShape2D.new()
		add_child(_forme)
	var rectangle := RectangleShape2D.new()
	rectangle.size = taille
	_forme.shape = rectangle
	queue_redraw()


func _draw() -> void:
	# Le dessin, lui, est ce qu'on VOIT. On le cale sur la même taille.
	draw_rect(Rect2(-taille / 2.0, taille), couleur)
