extends Node2D
## Le chef d'orchestre du jeu.
##
## LE DÉROULEMENT :
##   salle 1 → (3 mouches avalées) → fondu au noir → vidéo de transition 1 → fondu au noir
##   → salle 2 → … → salle 5 → fondu au noir → vidéo de fin → fondu au noir → écran titre.
##   À chaque salle, un nouveau personnage : on se transforme petit à petit en mouche.

const Mouche := preload("res://scripts/mouche.gd")
const MenuPause := preload("res://scripts/menu_pause.gd")
const POLICE := preload("res://assets/polices/barlow_condensed/BarlowCondensed-Regular.ttf")

## Les salles, dans l'ordre. Chaque ligne = une salle.
##   fond      : l'image de fond
##   perso     : le personnage (pantin fabriqué par outils/generer_persos.gd)
##   ambiances : les sons de fond qui tournent en boucle pendant la salle
##
## Un son peut être écrit simplement ("res://…mp3"), ou avec des réglages :
##   {"son": "res://…mp3", "volume": -20.0, "hauteur": 0.8}
##   volume  : en décibels (0 = normal, -6 = deux fois moins fort, -20 = très bas)
##   hauteur : 1.0 = normal, plus petit = plus grave (et un peu plus lent)
const SALLES := [
	{"fond": "res://assets/images/decors/salle_1.jpg", "perso": "res://scenes/persos/perso_1.tscn",
		"ambiances": ["res://assets/sons/ambiances/respiration.mp3", "res://assets/sons/mouches/mouche_fond.mp3"]},
	{"fond": "res://assets/images/decors/salle_2.jpg", "perso": "res://scenes/persos/perso_2.tscn",
		"ambiances": ["res://assets/sons/ambiances/bruit_angoissant_fond.mp3"]},
	{"fond": "res://assets/images/decors/salle_3.jpg", "perso": "res://scenes/persos/perso_3.tscn",
		"ambiances": ["res://assets/sons/mouches/mouche_nuee_1.mp3"]},
	{"fond": "res://assets/images/decors/salle_4.jpg", "perso": "res://scenes/persos/perso_4.tscn",
		"ambiances": ["res://assets/sons/ambiances/bruit_blanc_croissant.mp3", "res://assets/sons/corps/bruit_bouche_1.mp3"]},
	{"fond": "res://assets/images/decors/salle_5.jpg", "perso": "res://scenes/persos/perso_5.tscn",
		"ambiances": ["res://assets/sons/mouches/mouche_nuee_2.mp3", {"son": "res://assets/sons/cris/gemissement_femme.mp3", "volume": -24.0}]},
]

## Entre deux salles : la vidéo (muette) et les sons de la transformation.
const TRANSITIONS := [
	{"video": "res://assets/videos/transition_1.ogv",
		"sons": ["res://assets/sons/corps/craquement.mp3", {"son": "res://assets/sons/cris/cri_1.mp3", "volume": -14.0, "hauteur": 0.8}]},
	{"video": "res://assets/videos/transition_2.ogv",
		"sons": ["res://assets/sons/corps/os_1.mp3", {"son": "res://assets/sons/cris/cri_femme.mp3", "volume": -14.0, "hauteur": 0.8}]},
	{"video": "res://assets/videos/transition_3.ogv",
		"sons": ["res://assets/sons/corps/bruit_peau.mp3", "res://assets/sons/corps/douleur_bizarre.mp3"]},
	{"video": "res://assets/videos/transition_4.ogv",
		"sons": ["res://assets/sons/corps/os_2.mp3", "res://assets/sons/cris/cri_horrifie.mp3"]},
]
const VIDEO_FIN := "res://assets/videos/fin.ogv"
const SCENE_TITRE := "res://scenes/titre.tscn"

## Un bourdonnement différent pour chacune des 3 mouches.
const SONS_MOUCHES := [
	"res://assets/sons/mouches/mouche_1.mp3",
	"res://assets/sons/mouches/mouche_2.mp3",
	"res://assets/sons/mouches/mouche_3.mp3",
]
const SON_ATTRAPER := "res://assets/sons/mouches/mouche_ecraser.mp3"
const SONS_AVALER := [
	"res://assets/sons/corps/ecraser.mp3",
	"res://assets/sons/corps/bruit_bouche_2.mp3",
	"res://assets/sons/corps/bruit_bouche_3.mp3",
]

## Hauteur des pieds à l'écran, et jusqu'où on peut marcher.
const SOL := 1045.0
const LIMITES := Vector2(180, 1740)
## Où volent les mouches.
const ZONE_MOUCHES := Rect2(220, 160, 1480, 560)

@export var mouches_par_salle: int = 3
## Distance (en pixels) à laquelle la main attrape une mouche.
@export var rayon_capture: float = 55.0
## Durées des fondus au noir (en secondes).
@export var duree_fondu: float = 1.0

enum Etat { ENTREE, JEU, SORTIE }

var salle := 0
var mangees := 0
var etat := Etat.ENTREE

var _perso: Node2D = null
var _mouche_en_main: Node2D = null
var _secousse := 0.0
var _ambiances: Array[AudioStreamPlayer] = []

var _fond: Sprite2D
var _mouches: Node2D
var _compteur: Label
var _aide: Label
var _video: VideoStreamPlayer
var _noir: ColorRect
var _menu: CanvasLayer
var _effets: AudioStreamPlayer


func _ready() -> void:
	get_tree().paused = false
	_construire()
	_noir.modulate.a = 1.0
	_charger_salle(0)
	_entrer()


# ---------------------------------------------------------------- construction

func _construire() -> void:
	_fond = Sprite2D.new()
	_fond.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(_fond)
	_mouches = Node2D.new()
	add_child(_mouches)

	var interface := CanvasLayer.new()
	interface.layer = 1
	add_child(interface)
	_compteur = _label(30, Color(0.85, 0.8, 0.76, 0.75))
	_compteur.position = Vector2(40, 28)
	interface.add_child(_compteur)
	_aide = _label(28, Color(0.85, 0.8, 0.76, 0.8))
	_aide.text = "Q / D : marcher      Souris : la main      Clic : détendre le bras      Échap : pause"
	_aide.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_aide.position = Vector2(0, 1010)
	_aide.size = Vector2(1920, 50)
	interface.add_child(_aide)

	# La couche des vidéos et du noir, au-dessus de tout (sauf le menu pause).
	var couche := CanvasLayer.new()
	couche.layer = 10
	add_child(couche)
	_video = VideoStreamPlayer.new()
	_video.expand = true
	_video.position = Vector2.ZERO
	_video.size = Vector2(1920, 1080)
	_video.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_video.visible = false
	couche.add_child(_video)
	_noir = ColorRect.new()
	_noir.color = Color.BLACK
	_noir.position = Vector2.ZERO
	_noir.size = Vector2(1920, 1080)
	_noir.mouse_filter = Control.MOUSE_FILTER_IGNORE
	couche.add_child(_noir)

	_menu = MenuPause.new()
	_menu.recommencer.connect(_retour_titre)
	add_child(_menu)

	_effets = AudioStreamPlayer.new()
	add_child(_effets)


func _label(taille: int, couleur: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", POLICE)
	l.add_theme_font_size_override("font_size", taille)
	l.add_theme_color_override("font_color", couleur)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("outline_size", 6)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


# ---------------------------------------------------------------- les salles

func _charger_salle(numero: int) -> void:
	salle = numero
	mangees = 0
	var s: Dictionary = SALLES[numero]

	# Le fond remplit tout l'écran (on coupe un peu en haut et en bas si besoin).
	var texture: Texture2D = load(s["fond"])
	var taille_image := texture.get_size()
	var echelle := maxf(1920.0 / taille_image.x, 1080.0 / taille_image.y)
	_fond.texture = texture
	_fond.scale = Vector2(echelle, echelle)
	_fond.position = Vector2(960, 540)

	# Le nouveau personnage prend la place de l'ancien, au même endroit.
	var x := 960.0
	if _perso:
		x = _perso.position.x
		_perso.queue_free()
	_perso = (load(s["perso"]) as PackedScene).instantiate()
	_perso.position = Vector2(clampf(x, LIMITES.x, LIMITES.y), SOL)
	_perso.limite_gauche = LIMITES.x
	_perso.limite_droite = LIMITES.y
	_perso.actif = false
	add_child(_perso)
	move_child(_perso, _mouches.get_index())  # derrière les mouches
	_perso.bouchee.connect(_quand_bouchee)

	for ancienne in _mouches.get_children():
		ancienne.queue_free()
	_mouche_en_main = null
	for i in mouches_par_salle:
		var mouche = Mouche.new()
		mouche.zone = ZONE_MOUCHES
		mouche.position = Vector2(randf_range(ZONE_MOUCHES.position.x, ZONE_MOUCHES.end.x),
			randf_range(ZONE_MOUCHES.position.y, ZONE_MOUCHES.end.y))
		mouche.bourdonnement = _boucle(SONS_MOUCHES[i % SONS_MOUCHES.size()])
		_mouches.add_child(mouche)

	_aide.visible = numero == 0
	_mettre_a_jour_compteur()


func _entrer() -> void:
	etat = Etat.ENTREE
	_menu.autorise = false
	_lancer_ambiances(SALLES[salle]["ambiances"])
	var anim := create_tween()
	anim.tween_property(_noir, "modulate:a", 0.0, duree_fondu)
	await anim.finished
	etat = Etat.JEU
	_perso.actif = true
	_menu.autorise = true
	if salle == 0:
		# La ligne d'aide disparaît doucement après quelques secondes.
		var aide := create_tween()
		aide.tween_interval(8.0)
		aide.tween_property(_aide, "modulate:a", 0.0, 2.0)


func _process(delta: float) -> void:
	# Petite secousse de l'écran quand on avale.
	_secousse = maxf(_secousse - delta * 3.0, 0.0)
	position = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _secousse * 8.0

	if etat != Etat.JEU:
		return
	var main: Node2D = _perso.main_active()
	var p := main.global_position

	# Les mouches : elles fuient la main ; si la main en touche une, on l'attrape.
	for mouche in _mouches.get_children():
		if mouche.is_queued_for_deletion() or not mouche.est_libre():
			continue
		mouche.menace = p
		if _mouche_en_main == null and not _perso.occupe() and mouche.global_position.distance_to(p) < rayon_capture:
			mouche.attraper(main)
			_mouche_en_main = mouche
			_perso.porter_a_la_bouche()
			_jouer(SON_ATTRAPER)


func _quand_bouchee() -> void:
	if is_instance_valid(_mouche_en_main):
		_mouche_en_main.queue_free()
	_mouche_en_main = null
	mangees += 1
	_secousse = 1.0
	_jouer_extrait(SONS_AVALER.pick_random(), 1.8)
	_mettre_a_jour_compteur()
	if mangees >= mouches_par_salle:
		_sortir()


## La salle est finie : fondu au noir, puis la vidéo de transition (ou la fin).
func _sortir() -> void:
	etat = Etat.SORTIE
	_menu.autorise = false
	_perso.actif = false
	await get_tree().create_timer(0.7, false).timeout

	var derniere := salle + 1 >= SALLES.size()
	var sons_transfo: Array[AudioStreamPlayer] = []
	if not derniere:
		for entree in TRANSITIONS[salle]["sons"]:
			var r := _reglage(entree, -4.0)
			var lecteur := _jouer(r["son"], r["volume"])
			lecteur.pitch_scale = r["hauteur"]
			sons_transfo.append(lecteur)
	_couper_ambiances(duree_fondu)
	var anim := create_tween()
	anim.tween_property(_noir, "modulate:a", 1.0, duree_fondu)
	await anim.finished

	if derniere:
		await _passer_video(VIDEO_FIN, 1.0)
		_retour_titre()
		return

	await _passer_video(TRANSITIONS[salle]["video"], 0.5)
	for son in sons_transfo:
		if is_instance_valid(son):  # un son court a pu se terminer tout seul
			_eteindre(son, 0.8)
	_charger_salle(salle + 1)
	_entrer()


## Joue une vidéo en plein écran : elle apparaît, puis disparaît dans un fondu au noir.
func _passer_video(chemin: String, fondu_sortie: float) -> void:
	_video.stream = load(chemin)
	_video.visible = true
	_video.play()
	var apparition := create_tween()
	apparition.tween_property(_noir, "modulate:a", 0.0, 0.3)
	var duree := _video.get_stream_length()
	if duree <= 0.0:
		duree = 3.0
	await get_tree().create_timer(maxf(duree - fondu_sortie - 0.05, 0.1), false).timeout
	var anim := create_tween()
	anim.tween_property(_noir, "modulate:a", 1.0, fondu_sortie)
	await anim.finished
	_video.stop()
	_video.visible = false


func _retour_titre() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(SCENE_TITRE)


func _mettre_a_jour_compteur() -> void:
	_compteur.text = "Salle %d / %d      Mouches avalées : %d / %d" % [salle + 1, SALLES.size(), mangees, mouches_par_salle]


# ---------------------------------------------------------------- les sons

## Charge un son et le fait tourner en boucle.
func _boucle(chemin: String) -> AudioStream:
	var flux: AudioStream = load(chemin)
	if flux is AudioStreamMP3:
		flux.loop = true
	return flux


## Lit un son de la liste : soit un simple chemin, soit {"son", "volume", "hauteur"}.
func _reglage(entree, volume_par_defaut: float) -> Dictionary:
	if entree is Dictionary:
		return {"son": entree["son"], "volume": entree.get("volume", volume_par_defaut),
			"hauteur": entree.get("hauteur", 1.0)}
	return {"son": entree, "volume": volume_par_defaut, "hauteur": 1.0}


func _lancer_ambiances(entrees: Array) -> void:
	for entree in entrees:
		var r := _reglage(entree, -10.0)
		var lecteur := AudioStreamPlayer.new()
		lecteur.stream = _boucle(r["son"])
		lecteur.pitch_scale = r["hauteur"]
		lecteur.volume_db = -80.0
		add_child(lecteur)
		lecteur.play()
		lecteur.create_tween().tween_property(lecteur, "volume_db", r["volume"], 2.0)
		_ambiances.append(lecteur)


func _couper_ambiances(duree: float) -> void:
	for lecteur in _ambiances:
		if is_instance_valid(lecteur):
			_eteindre(lecteur, duree)
	_ambiances.clear()


## Baisse doucement un son puis le supprime.
func _eteindre(lecteur: AudioStreamPlayer, duree: float) -> void:
	# Le fondu appartient au lecteur : si le son se termine avant, le fondu s'arrête avec lui.
	var anim := lecteur.create_tween()
	anim.tween_property(lecteur, "volume_db", -60.0, duree)
	anim.tween_callback(lecteur.queue_free)


## Joue un son une fois (le lecteur disparaît tout seul à la fin).
func _jouer(chemin: String, volume: float = 0.0) -> AudioStreamPlayer:
	var lecteur := AudioStreamPlayer.new()
	var flux: AudioStream = load(chemin)
	if flux is AudioStreamMP3:
		flux.loop = false
	lecteur.stream = flux
	lecteur.volume_db = volume
	add_child(lecteur)
	lecteur.finished.connect(lecteur.queue_free)
	lecteur.play()
	return lecteur


## Joue seulement le début d'un son (certains bruits de bouche sont très longs).
func _jouer_extrait(chemin: String, duree: float) -> void:
	var lecteur := _jouer(chemin)
	var anim := lecteur.create_tween()
	anim.tween_interval(duree)
	anim.tween_property(lecteur, "volume_db", -60.0, 0.4)
	anim.tween_callback(lecteur.queue_free)
