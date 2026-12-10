extends CanvasLayer
## Le screamer de la fin : le visage surgit avec un cri assourdissant, puis il reste
## là à respirer lourdement en fixant le joueur. Ses pupilles suivent la personne
## devant l'écran grâce à la webcam (scripts/suivi_camera.gd), ou la souris sans webcam.
##
## Les 3 images ont la même taille et se superposent exactement :
##   visage  : le visage complet
##   blanc   : le blanc des yeux, posé par-dessus
##   pupille : les deux pupilles, qui bougent mais restent à l'intérieur du blanc

signal fini

const VISAGE := "res://assets/images/screamer/visage.png"
const BLANC := "res://assets/images/screamer/blanc.png"
const PUPILLE := "res://assets/images/screamer/pupille.png"

## Le cri : plusieurs cris superposés, très forts et plus graves (même écriture que dans jeu.gd).
const CRIS := [
	{"son": "res://assets/sons/cris/cri_homme_puissant.mp3", "volume": 6.0, "hauteur": 0.8},
	{"son": "res://assets/sons/cris/cri_horrifie.mp3", "volume": 4.0, "hauteur": 0.85},
	{"son": "res://assets/sons/cris/cri_1.mp3", "volume": 2.0, "hauteur": 0.7},
]
const RESPIRATION := "res://assets/sons/ambiances/respiration_screamer.mp3"

## Combien de temps le visage fixe le joueur (en secondes) avant le fondu au noir.
const DUREE_REGARD := 12.0
## Durée du cri avant qu'il s'éteigne et que la respiration prenne le relais.
const DUREE_CRI := 2.2
## Taille du visage à l'écran (1.0 = taille du dessin, 0.6 = le buste va jusqu'en bas).
const ECHELLE := 0.6
## Hauteur des yeux à l'écran (0 = en haut, 1080 = en bas).
const HAUTEUR_YEUX := 500.0
## Jusqu'où les pupilles peuvent aller (en pixels du dessin), à gauche/droite et en haut/bas.
const DEPLACEMENT_MAX := Vector2(42, 16)

var suivi: Node = null  # le suivi caméra (donné par jeu.gd), ou rien

var _tete: Node2D
var _pupille: Sprite2D
var _noir: ColorRect
var _secousse := 0.0
var _regard := Vector2(0.5, 0.45)
var _sons: Array[AudioStreamPlayer] = []


func _ready() -> void:
	layer = 30
	process_mode = Node.PROCESS_MODE_ALWAYS
	var fond := ColorRect.new()
	fond.color = Color.BLACK
	fond.size = Vector2(1920, 1080)
	add_child(fond)

	var tex_blanc: Texture2D = load(BLANC)
	var centre_yeux := Vector2(tex_blanc.get_image().get_used_rect().get_center())
	_tete = Node2D.new()
	_tete.position = Vector2(960, HAUTEUR_YEUX)
	_tete.scale = Vector2.ONE * ECHELLE
	add_child(_tete)
	_tete.add_child(_calque(VISAGE, centre_yeux))
	var blanc := _calque(BLANC, centre_yeux)
	blanc.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW  # les pupilles ne dépassent pas du blanc
	_tete.add_child(blanc)
	_pupille = _calque(PUPILLE, centre_yeux)
	blanc.add_child(_pupille)

	_noir = ColorRect.new()
	_noir.color = Color.BLACK
	_noir.size = Vector2(1920, 1080)
	_noir.modulate.a = 0.0
	add_child(_noir)
	visible = false


func _calque(chemin: String, centre: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(chemin)
	s.centered = false
	s.offset = -centre
	return s


## Le visage surgit. Le signal `fini` est émis une fois revenu au noir.
func lancer() -> void:
	visible = true
	_secousse = 1.0
	# Il surgit un peu trop près, puis recule à peine… et s'approche lentement pendant qu'il fixe.
	_tete.scale = Vector2.ONE * ECHELLE * 1.4
	var zoom := create_tween()
	zoom.tween_property(_tete, "scale", Vector2.ONE * ECHELLE, 0.12).set_trans(Tween.TRANS_EXPO)
	zoom.tween_property(_tete, "scale", Vector2.ONE * ECHELLE * 1.12, DUREE_REGARD)

	var bus := _bus_cri()
	var cris: Array[AudioStreamPlayer] = []
	for c in CRIS:
		var l := _son(load(c["son"]), c["volume"], bus)
		l.pitch_scale = c["hauteur"]
		cris.append(l)

	await get_tree().create_timer(DUREE_CRI * 0.75).timeout
	var flux: AudioStream = load(RESPIRATION)
	if flux is AudioStreamMP3:
		flux.loop = true
	var souffle := _son(flux, -30.0)
	souffle.create_tween().tween_property(souffle, "volume_db", 0.0, 0.8)

	await get_tree().create_timer(DUREE_CRI * 0.25).timeout
	for l in cris:
		if is_instance_valid(l):
			l.create_tween().tween_property(l, "volume_db", -60.0, 1.0)

	await get_tree().create_timer(DUREE_REGARD - DUREE_CRI).timeout
	var fondu := create_tween()
	fondu.tween_property(_noir, "modulate:a", 1.0, 1.5)
	souffle.create_tween().tween_property(souffle, "volume_db", -60.0, 1.5)
	await fondu.finished
	for l in _sons:
		if is_instance_valid(l):
			l.stop()
	fini.emit()


func _process(delta: float) -> void:
	if not visible:
		return
	# Où regarder : la personne vue par la webcam, sinon la souris (ou le pointeur manette).
	var cible: Vector2
	if suivi and is_instance_valid(suivi) and suivi.actif:
		cible = suivi.cible
	else:
		cible = get_node("/root/Pointeur").position_pointeur / Vector2(1920, 1080)
	_regard = _regard.lerp(cible, 1.0 - exp(-8.0 * delta))
	var d := (_regard - Vector2(0.5, 0.45)) * 2.0
	_pupille.position = Vector2(clampf(d.x, -1, 1), clampf(d.y, -1, 1)) * DEPLACEMENT_MAX

	# La secousse du surgissement.
	_secousse = maxf(_secousse - delta * 0.8, 0.0)
	var force := _secousse * _secousse * 45.0
	_tete.position = Vector2(960, HAUTEUR_YEUX) + Vector2(randf_range(-force, force), randf_range(-force, force))


func _son(flux: AudioStream, volume: float, bus: String = "Master") -> AudioStreamPlayer:
	var l := AudioStreamPlayer.new()
	l.stream = flux
	l.volume_db = volume
	l.bus = bus
	add_child(l)
	l.play()
	_sons.append(l)
	return l


## Un canal audio qui sature le cri (pour qu'il soit vraiment assourdissant).
func _bus_cri() -> String:
	const NOM := "Cri screamer"
	if AudioServer.get_bus_index(NOM) == -1:
		AudioServer.add_bus()
		var i := AudioServer.bus_count - 1
		AudioServer.set_bus_name(i, NOM)
		var saturation := AudioEffectDistortion.new()
		saturation.mode = AudioEffectDistortion.MODE_OVERDRIVE
		saturation.drive = 0.55
		AudioServer.add_bus_effect(i, saturation)
		var limite := AudioEffectHardLimiter.new()
		limite.ceiling_db = -0.5
		AudioServer.add_bus_effect(i, limite)
	return NOM
