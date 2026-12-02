extends Node2D
## Le chef d'orchestre du jeu.
##
## LE CONCEPT (d'après le journal de bord) :
##   on mange des insectes -> on se transforme petit à petit en insecte.
##   La dernière mouche d'une salle donne une CLÉ ; la clé ouvre le trou (la porte)
##   vers la salle suivante. Les salles deviennent des organes de plus en plus
##   étroits, et la créature rapetisse. À chaque passage, une PHOTO est prise :
##   à la fin, on voit l'album de la transformation.

const Insecte := preload("res://scripts/insecte.gd")

## Les salles, dans l'ordre. Chaque ligne = une salle.
##  fond    : l'image de fond
##  taille  : taille de la créature (elle rapetisse)
##  sol     : hauteur des pieds à l'écran
##  limites : jusqu'où on peut marcher (gauche, droite)
##  masque  : taille du trou ovale (plus petit = salle plus étroite)
##  zone    : où volent les mouches
const SALLES := [
	{"fond": "res://assets/images/decors/salle_1_meuble.png", "taille": 1.0, "sol": 612.0,
		"limites": Vector2(110, 1040), "masque": 1.6, "zone": Rect2(130, 120, 890, 400)},
	{"fond": "res://assets/images/decors/salle_2_tunnel_sombre.jpg", "taille": 0.82, "sol": 590.0,
		"limites": Vector2(150, 1000), "masque": 1.15, "zone": Rect2(180, 140, 790, 380)},
	{"fond": "res://assets/images/decors/salle_3_tunnel_rouge.jpg", "taille": 0.66, "sol": 560.0,
		"limites": Vector2(240, 910), "masque": 0.95, "zone": Rect2(240, 190, 670, 320)},
	{"fond": "res://assets/images/decors/salle_4_tunnel_pale.jpg", "taille": 0.52, "sol": 530.0,
		"limites": Vector2(310, 840), "masque": 0.8, "zone": Rect2(300, 220, 550, 270)},
]
## Où se trouve le trou noir dans les images de fond (en pixels de l'image).
const PORTE_DANS_IMAGE := Vector2(1560, 830)

@export var mouches_par_salle: int = 3
## Distance (en pixels) à laquelle la main attrape une mouche.
@export var rayon_capture: float = 32.0

var salle := 0
var mangees := 0
var en_transition := false
var fini := false
var photos: Array[Texture2D] = []

var _insecte_en_main: Node2D = null
var _secousse := 0.0

@onready var fond: Sprite2D = $Fond
@onready var porte: Node2D = $Porte
@onready var perso = $Perso
@onready var insectes: Node2D = $Insectes
@onready var cle = $Cle
@onready var masque: ColorRect = $Masque
@onready var consigne: Label = $Interface/Consigne
@onready var flash: ColorRect = $Interface/Flash
@onready var ecran_fin: Control = $Interface/Fin
@onready var album: HBoxContainer = $Interface/Fin/Colonne/Album


func _ready() -> void:
	perso.bouchee.connect(_quand_bouchee)
	ecran_fin.visible = false
	flash.modulate.a = 0.0
	_charger_salle(0)


func _charger_salle(numero: int) -> void:
	salle = numero
	mangees = 0
	var s: Dictionary = SALLES[numero]

	# Le fond remplit tout l'écran (on coupe un peu en haut et en bas si besoin).
	var texture: Texture2D = load(s["fond"])
	var taille_image := texture.get_size()
	var echelle := maxf(1152.0 / taille_image.x, 648.0 / taille_image.y)
	fond.texture = texture
	fond.scale = Vector2(echelle, echelle)
	fond.position = Vector2(576, 324)
	porte.position = fond.position + (PORTE_DANS_IMAGE - taille_image / 2.0) * echelle
	porte.active = false

	masque.material.set_shader_parameter("rayon", s["masque"])

	var limites: Vector2 = s["limites"]
	perso.scale = Vector2.ONE * s["taille"]
	perso.limite_gauche = limites.x
	perso.limite_droite = limites.y
	perso.position = Vector2(clampf(perso.position.x, limites.x, limites.y), s["sol"])

	cle.cacher()
	for ancien in insectes.get_children():
		ancien.queue_free()
	_insecte_en_main = null
	for i in mouches_par_salle:
		_ajouter_insecte(s["zone"])
	_mettre_a_jour_consigne()


func _ajouter_insecte(zone: Rect2) -> void:
	var mouche = Insecte.new()
	mouche.zone = zone
	mouche.position = Vector2(randf_range(zone.position.x, zone.end.x), randf_range(zone.position.y, zone.end.y))
	# Les mouches gardent leur taille... alors que la créature rapetisse.
	mouche.scale = Vector2.ONE * 1.8
	insectes.add_child(mouche)


## Pendant un enregistrement vidéo (Movie Maker), Godot calcule les images aussi vite
## qu'il peut : le jeu irait en accéléré pour la personne qui joue.
## On attend donc un peu à chaque image pour rester à la vitesse réelle.
var _horloge_film := 0


func _rythme_film(delta: float) -> void:
	if not OS.has_feature("movie"):
		return
	# En enregistrement, "delta" = durée exacte d'une image de la vidéo.
	var duree_image := int(delta * 1000000.0)
	var maintenant := Time.get_ticks_usec()
	if _horloge_film == 0:
		_horloge_film = maintenant
	_horloge_film += duree_image
	if _horloge_film > maintenant:
		OS.delay_usec(_horloge_film - maintenant)
	else:
		_horloge_film = maintenant  # on a pris du retard : on repart d'ici


func _process(delta: float) -> void:
	_rythme_film(delta)
	if fini:
		if Input.is_action_just_pressed("ui_accept"):
			get_tree().reload_current_scene()
		return

	# Petite secousse de l'écran quand on avale.
	_secousse = maxf(_secousse - delta * 3.0, 0.0)
	position = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _secousse * 6.0

	if en_transition:
		return
	var main: Node2D = perso.main_active()
	var p := main.global_position

	# Les mouches : elles fuient la main ; si la main en touche une, on l'attrape.
	for mouche in insectes.get_children():
		if not mouche.est_libre():
			continue
		mouche.menace = p
		if _insecte_en_main == null and not perso.occupe() and mouche.global_position.distance_to(p) < rayon_capture:
			mouche.attraper(main)
			_insecte_en_main = mouche
			perso.porter_a_la_bouche()

	# La clé : on l'attrape avec la main, puis on l'apporte dans le trou.
	if cle.peut_etre_prise() and cle.global_position.distance_to(p) < 32.0:
		cle.prendre(main)
		_mettre_a_jour_consigne()
	if cle.est_tenue() and cle.global_position.distance_to(porte.global_position) < porte.rayon:
		_passer_la_porte()


func _quand_bouchee() -> void:
	if is_instance_valid(_insecte_en_main):
		_insecte_en_main.queue_free()
	_insecte_en_main = null
	mangees += 1
	_secousse = 1.0
	var total := SALLES.size() * mouches_par_salle
	perso.mutation = float(salle * mouches_par_salle + mangees) / float(total)
	if mangees >= mouches_par_salle:
		# Dernière mouche de la salle : une clé sort de la bouche.
		cle.lancer(perso.position_bouche(), SALLES[salle]["sol"] - 6.0)
		porte.active = true
	_mettre_a_jour_consigne()


func _passer_la_porte() -> void:
	en_transition = true
	# On prend une "photo" de l'écran pour l'album de fin.
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	if image != null and not image.is_empty():
		photos.append(ImageTexture.create_from_image(image))
	# Flash blanc, comme un appareil photo.
	var anim := create_tween()
	anim.tween_property(flash, "modulate:a", 1.0, 0.08)
	await anim.finished
	if salle + 1 < SALLES.size():
		_charger_salle(salle + 1)
	else:
		_fin()
	anim = create_tween()
	anim.tween_property(flash, "modulate:a", 0.0, 0.7)
	en_transition = false


func _fin() -> void:
	fini = true
	perso.actif = false
	cle.cacher()
	consigne.text = ""
	for photo in photos:
		var cadre := TextureRect.new()
		cadre.texture = photo
		cadre.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		cadre.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		cadre.custom_minimum_size = Vector2(250, 141)
		album.add_child(cadre)
	ecran_fin.visible = true


func _mettre_a_jour_consigne() -> void:
	var texte := "Salle %d / %d      Mouches avalées : %d / %d" % [salle + 1, SALLES.size(), mangees, mouches_par_salle]
	if cle.est_tenue():
		texte += "\nApporte la clé dans le trou..."
	elif cle.visible:
		texte += "\nUne clé est sortie. Attrape-la avec la main."
	else:
		texte += "\nSouris : la main      Clic : détente      Q / D : marcher"
	consigne.text = texte
