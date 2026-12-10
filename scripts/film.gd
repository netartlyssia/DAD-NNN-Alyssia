extends Node
## Chargé automatiquement dans toutes les scènes (voir Projet > Paramètres > Autoload).
##
## Pendant un enregistrement vidéo (Movie Maker), Godot calcule les images aussi vite
## qu'il peut : le jeu irait en accéléré pour la personne qui joue.
## On attend donc un peu à chaque image pour rester à la vitesse réelle.

var _horloge := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(OS.has_feature("movie"))


func _process(delta: float) -> void:
	# En enregistrement, "delta" = durée exacte d'une image de la vidéo.
	var duree_image := int(delta * 1000000.0)
	var maintenant := Time.get_ticks_usec()
	if _horloge == 0:
		_horloge = maintenant
	_horloge += duree_image
	if _horloge > maintenant:
		OS.delay_usec(_horloge - maintenant)
	else:
		_horloge = maintenant  # on a pris du retard : on repart d'ici
