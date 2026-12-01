@tool
extends Area2D
## Une zone invisible au toucher (on peut passer dedans) qui DÉTECTE le joueur.
## Quand le joueur entre, le fond change de couleur. C'est notre premier
## petit "effet expérimental" : à toi d'imaginer ce qui pourrait se passer ici !

@export var rayon: float = 60.0:
	set(valeur):
		rayon = valeur
		queue_redraw()
@export var couleur_fond: Color = Color(0.3, 0.1, 0.35)

var _couleur_origine: Color


func _ready() -> void:
	if Engine.is_editor_hint():
		return  # dans l'éditeur, on se contente de dessiner
	# Les "signaux" : la zone PRÉVIENT quand quelque chose entre ou sort.
	# On branche ces signaux sur nos propres fonctions.
	body_entered.connect(_quand_un_corps_entre)
	body_exited.connect(_quand_un_corps_sort)


func _quand_un_corps_entre(corps: Node2D) -> void:
	if corps.is_in_group("joueur"):
		_couleur_origine = RenderingServer.get_default_clear_color()
		RenderingServer.set_default_clear_color(couleur_fond)


func _quand_un_corps_sort(corps: Node2D) -> void:
	if corps.is_in_group("joueur"):
		RenderingServer.set_default_clear_color(_couleur_origine)


func _draw() -> void:
	draw_circle(Vector2.ZERO, rayon, Color(couleur_fond.lightened(0.3), 0.35))
