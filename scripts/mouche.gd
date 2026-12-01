extends Area2D
## Une mouche qui vole de façon imprévisible.
## C'est une Area2D : elle ne bloque rien, mais elle DÉTECTE quand le perso la touche.

## Un "signal" : un message que la mouche envoie pour dire "on m'a attrapée !".
## Le jeu écoute ce message pour augmenter le score.
signal attrapee

@export var vitesse: float = 140.0
@export var zigzag: float = 90.0  # plus c'est grand, plus elle vole de travers

var _cible := Vector2.ZERO
var _vitesse_actuelle := Vector2.ZERO
var _temps := 0.0
var _deja_attrapee := false


func _ready() -> void:
	_temps = randf() * 10.0  # pour que toutes les mouches ne bougent pas pareil
	_choisir_nouvelle_cible()
	body_entered.connect(_quand_un_corps_touche)


func _choisir_nouvelle_cible() -> void:
	# Un point au hasard dans la partie basse du ciel, à portée du perso.
	_cible = Vector2(randf_range(40, 1112), randf_range(330, 540))


func _process(delta: float) -> void:
	if _deja_attrapee:
		return
	_temps += delta

	var vers_cible := _cible - position
	if vers_cible.length() < 20.0:
		_choisir_nouvelle_cible()

	# Direction voulue = vers la cible + un zigzag (sinus/cosinus qui oscillent).
	var voulue := vers_cible.normalized() * vitesse
	voulue += Vector2(sin(_temps * 7.0), cos(_temps * 9.0)) * zigzag
	# lerp = on se rapproche petit à petit de la direction voulue (vol plus fluide).
	_vitesse_actuelle = _vitesse_actuelle.lerp(voulue, 3.0 * delta)
	position += _vitesse_actuelle * delta
	queue_redraw()


func _quand_un_corps_touche(corps: Node2D) -> void:
	if _deja_attrapee or not corps.is_in_group("joueur"):
		return
	_deja_attrapee = true
	attrapee.emit()
	set_deferred("monitoring", false)
	# Petite animation (un "tween") : la mouche grossit puis disparaît.
	var anim := create_tween()
	anim.tween_property(self, "scale", Vector2(1.8, 1.8), 0.08)
	anim.tween_property(self, "scale", Vector2.ZERO, 0.15)
	anim.tween_callback(queue_free)  # queue_free = supprimer l'objet


func _draw() -> void:
	# Les ailes battent très vite (sinus avec une grande fréquence).
	var battement := absf(sin(_temps * 50.0)) * 3.0
	var aile := Color(0.85, 0.95, 1.0, 0.65)
	draw_circle(Vector2(-4, -5 - battement), 5, aile)
	draw_circle(Vector2(4, -5 - battement), 5, aile)
	draw_circle(Vector2.ZERO, 5, Color(0.12, 0.12, 0.15))   # corps
	draw_circle(Vector2(3, -1), 1.8, Color(0.8, 0.15, 0.15))  # œil
