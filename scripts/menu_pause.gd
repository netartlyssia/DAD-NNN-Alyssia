extends CanvasLayer
## Le menu pause (touche Échap) : le corps troué (fond_pause.jpg) et 5 larves à cliquer.
##   larve 1 : recommencer (retour à l'écran titre)
##   larve 2 : continuer la partie
##   larve 3 : en savoir plus sur le jeu (texte à droite)
##   larve 4 : crédits (texte à droite)
##   larve 5 : des bruits bizarres
## Quand on clique sur une larve, elle se tortille et un bruit dégoûtant se joue.

## Émis quand le joueur veut recommencer (le jeu retourne à l'écran titre).
signal recommencer

const Textes := preload("res://scripts/textes.gd")

## Les larves sont dessinées pile dans les trous du ventre : leur position est donnée
## en pixels de l'image d'origine (3508 x 2480), comme dans le fichier de dessin.
const LARVES := [
	{"image": "res://assets/images/menu_pause/larve_1_recommencer.png", "position": Vector2(1626, 1220), "nom": "Recommencer"},
	# La larve 2 était dessinée au même endroit que la larve 1 : on l'a mise dans le trou du centre.
	{"image": "res://assets/images/menu_pause/larve_2_continuer.png", "position": Vector2(1675, 1010), "nom": "Continuer"},
	{"image": "res://assets/images/menu_pause/larve_3_en_savoir_plus.png", "position": Vector2(1836, 1380), "nom": "Myiase"},
	{"image": "res://assets/images/menu_pause/larve_4_credits.png", "position": Vector2(1768, 837), "nom": "Crédits"},
	{"image": "res://assets/images/menu_pause/larve_5_bruits.png", "position": Vector2(1337, 1074), "nom": "…"},
]
const TAILLE_IMAGE := Vector2(3508, 2480)

const SON_LARVE := "res://assets/sons/corps/ecraser.mp3"
const BRUITS_BIZARRES := [
	"res://assets/sons/ambiances/bruit_demoniaque.mp3",
	"res://assets/sons/ambiances/bruit_fort.mp3",
	"res://assets/sons/ambiances/son_expiration.mp3",
	"res://assets/sons/ambiances/son_angoissant.mp3",
	"res://assets/sons/cris/cri_homme_1.mp3",
	"res://assets/sons/cris/cri_homme_2.mp3",
	"res://assets/sons/cris/cri_homme_puissant.mp3",
]

const POLICE := preload("res://assets/polices/space_mono/SpaceMono-Regular.ttf")
const POLICE_TITRE := preload("res://assets/polices/space_mono/SpaceMono-Bold.ttf")

## Le jeu met ceci à faux pendant les fondus et les vidéos : pas de pause à ce moment-là.
var autorise := true

var _racine: Control
var _texte: Label
var _survol: Label
var _affichee := -1  # larve dont le texte est affiché : son nom ne s'affiche plus au survol
var _son_larve: AudioStreamPlayer
var _son_bizarre: AudioStreamPlayer
var _larves: Array[TextureButton] = []


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS  # le menu marche même quand le jeu est en pause
	_construire()
	_racine.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if _racine.visible:
			fermer()
		elif autorise:
			ouvrir()
		get_viewport().set_input_as_handled()
	elif _racine.visible and event.is_action_pressed("ui_cancel"):
		fermer()  # bouton B de la manette : on reprend la partie
		get_viewport().set_input_as_handled()


func ouvrir() -> void:
	_texte.text = ""
	_survol.text = ""
	_affichee = -1
	_racine.visible = true
	get_tree().paused = true
	if Pointeur.manette:
		_larves[1].grab_focus()  # à la manette, on commence sur "Continuer"


func fermer() -> void:
	var focus := get_viewport().gui_get_focus_owner()
	if focus:
		focus.release_focus()
	_racine.visible = false
	get_tree().paused = false
	_son_bizarre.stop()


func est_ouvert() -> bool:
	return _racine.visible


# ---------------------------------------------------------------- construction

func _construire() -> void:
	_racine = Control.new()
	_racine.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_racine)

	# Le fond couvre tout l'écran (on coupe un peu en haut et en bas).
	var echelle := maxf(1920.0 / TAILLE_IMAGE.x, 1080.0 / TAILLE_IMAGE.y)
	var decalage := (Vector2(1920, 1080) - TAILLE_IMAGE * echelle) / 2.0
	var fond := TextureRect.new()
	fond.texture = load("res://assets/images/menu_pause/fond_pause.jpg")
	fond.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fond.stretch_mode = TextureRect.STRETCH_SCALE
	fond.position = decalage
	fond.size = TAILLE_IMAGE * echelle
	fond.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_racine.add_child(fond)

	for i in LARVES.size():
		var l: Dictionary = LARVES[i]
		var bouton := TextureButton.new()
		var tex: Texture2D = load(l["image"])
		bouton.texture_normal = tex
		bouton.ignore_texture_size = true
		bouton.stretch_mode = TextureButton.STRETCH_SCALE
		bouton.size = tex.get_size() * echelle
		bouton.position = decalage + (l["position"] as Vector2) * echelle
		bouton.pivot_offset = bouton.size / 2.0
		bouton.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		bouton.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		bouton.pressed.connect(_cliquer.bind(i))
		bouton.mouse_entered.connect(_survoler.bind(i, true))
		bouton.mouse_exited.connect(_survoler.bind(i, false))
		# À la manette : on passe d'une larve à l'autre (croix / stick gauche) et A clique.
		bouton.focus_mode = Control.FOCUS_ALL
		bouton.focus_entered.connect(_survoler.bind(i, true))
		bouton.focus_exited.connect(_survoler.bind(i, false))
		_racine.add_child(bouton)
		_larves.append(bouton)

	# À droite : le nom de la larve survolée, puis le texte.
	_survol = _label(POLICE_TITRE, 30, Color(0.85, 0.8, 0.76, 0.85))
	_survol.position = Vector2(1240, 90)
	_survol.size = Vector2(640, 60)
	_racine.add_child(_survol)
	_texte = _label(POLICE, 19, Color(0.86, 0.82, 0.78))
	_texte.position = Vector2(1240, 160)
	_texte.size = Vector2(640, 890)
	_texte.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_racine.add_child(_texte)

	var titre := _label(POLICE_TITRE, 26, Color(0.75, 0.7, 0.66, 0.7))
	titre.text = "PAUSE"
	titre.position = Vector2(60, 50)
	_racine.add_child(titre)

	_son_larve = AudioStreamPlayer.new()
	_son_larve.stream = load(SON_LARVE)
	add_child(_son_larve)
	_son_bizarre = AudioStreamPlayer.new()
	_son_bizarre.volume_db = -4.0
	add_child(_son_bizarre)


func _label(police: Font, taille: int, couleur: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", police)
	l.add_theme_font_size_override("font_size", taille)
	l.add_theme_color_override("font_color", couleur)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("outline_size", 6)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


# ---------------------------------------------------------------- les larves

func _survoler(i: int, dedans: bool) -> void:
	var bouton := _larves[i]
	bouton.modulate = Color(1.25, 1.2, 1.15) if dedans else Color.WHITE
	if dedans and i != _affichee:
		_survol.text = LARVES[i]["nom"]
	elif _survol.text == LARVES[i]["nom"]:
		_survol.text = ""


func _cliquer(i: int) -> void:
	if not Pointeur.manette:
		_larves[i].release_focus()  # à la souris, la larve ne garde pas la sélection
		if _larves[i].is_hovered():
			_survoler(i, true)
	_tortiller(_larves[i])
	if i == 2 or i == 3:
		# Le texte s'affiche : le nom de la larve disparaît.
		_affichee = i
		_survol.text = ""
	_son_larve.pitch_scale = randf_range(0.85, 1.15)
	_son_larve.play()
	match i:
		0:
			# Petit délai pour voir la larve bouger et entendre le bruit.
			await get_tree().create_timer(0.35, true).timeout
			fermer()
			recommencer.emit()
		1:
			await get_tree().create_timer(0.35, true).timeout
			fermer()
		2:
			_texte.text = Textes.MYIASE
		3:
			_texte.text = Textes.CREDITS
		4:
			_son_bizarre.stream = load(BRUITS_BIZARRES.pick_random())
			_son_bizarre.pitch_scale = randf_range(0.7, 1.3)
			_son_bizarre.play()


## La larve se tortille : elle s'étire, se tord et revient.
func _tortiller(bouton: TextureButton) -> void:
	var anim := create_tween()
	anim.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	anim.set_trans(Tween.TRANS_SINE)
	for k in 3:
		anim.tween_property(bouton, "scale", Vector2(1.18, 0.86), 0.07)
		anim.parallel().tween_property(bouton, "rotation", 0.12, 0.07)
		anim.tween_property(bouton, "scale", Vector2(0.9, 1.12), 0.07)
		anim.parallel().tween_property(bouton, "rotation", -0.12, 0.07)
	anim.tween_property(bouton, "scale", Vector2.ONE, 0.08)
	anim.parallel().tween_property(bouton, "rotation", 0.0, 0.08)
